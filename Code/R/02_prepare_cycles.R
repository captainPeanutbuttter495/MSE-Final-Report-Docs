# 02_prepare_cycles.R -- build one-row-per-cycle analysis table.
# Reads data/raw/*.xlsx (never modified). Writes:
#   data/processed/cycles_prepared.csv / .rds
#   outputs/tables/data_dictionary.csv
#   outputs/tables/inclusion_counts.csv
#   outputs/tables/link_reasons.csv
#   outputs/tables/training_groups.csv
#   outputs/audit/prepare_log.txt
# No rows are dropped, no values imputed; problems are flagged.
# No statistical tests are run here.
#
# Run from project root:  Rscript R/02_prepare_cycles.R

source("R/00_helpers.R")
dir.create(PROC_DIR, recursive = TRUE, showWarnings = FALSE)
dir.create(TAB_DIR,  recursive = TRUE, showWarnings = FALSE)
dir.create(AUDIT_DIR, recursive = TRUE, showWarnings = FALSE)

sink(file.path(AUDIT_DIR, "prepare_log.txt"), split = TRUE)
on.exit(sink(), add = TRUE)

phys  <- read_raw("physiology")
sleep <- read_raw("sleep")
wk    <- read_raw("workouts")

fmt <- function(x) format(x, "%Y-%m-%d %H:%M:%S", tz = "UTC")

# ---- 1. Physiology: one row per cycle with absolute times -------------------
cyc <- phys %>%
  transmute(
    cycle_key       = cycle_key(as_local(`Cycle start time`), `Cycle timezone`),
    cycle_tz        = `Cycle timezone`,
    offset_min      = parse_offset(`Cycle timezone`),
    start_local     = as_local(`Cycle start time`),
    end_local       = as_local(`Cycle end time`),
    start_utc       = to_utc(start_local, offset_min),
    end_utc         = to_utc(end_local, offset_min),
    sleep_onset_local = as_local(`Sleep onset`),
    wake_onset_local  = as_local(`Wake onset`),
    rhr_bpm         = `Resting heart rate (bpm)`,
    hrv_ms          = `Heart rate variability (ms)`,
    recovery_pct    = `Recovery score %`,
    day_strain      = `Day Strain`,
    sleep_main_min  = `Asleep duration (min)`,
    sleep_main_h    = `Asleep duration (min)` / 60,
    sleep_efficiency_pct = `Sleep efficiency %`,
    resp_rate_rpm   = `Respiratory rate (rpm)`
  ) %>%
  arrange(start_utc) %>%
  mutate(cycle_len_h = as.numeric(difftime(end_utc, start_utc, units = "hours")))
stopifnot(!anyDuplicated(cyc$cycle_key))
n_cycles <- nrow(cyc)

# ---- 2. Workouts aggregated to one row per cycle BEFORE joining -------------
wk_cyc <- wk %>%
  mutate(cycle_key = cycle_key(as_local(`Cycle start time`), `Cycle timezone`),
         act = `Activity name`) %>%
  group_by(cycle_key) %>%
  summarise(
    n_workouts        = n(),
    workout_min_total = sum(`Duration (min)`),
    has_volleyball    = any(act == "Volleyball"),
    has_weightlifting = any(act == "Weightlifting"),
    has_other         = any(!act %in% c("Volleyball", "Weightlifting")),
    other_activities  = paste(sort(unique(act[!act %in% c("Volleyball", "Weightlifting")])),
                              collapse = "; "),
    .groups = "drop"
  )

naps <- sleep %>%
  filter(Nap) %>%
  mutate(cycle_key = cycle_key(as_local(`Cycle start time`), `Cycle timezone`)) %>%
  group_by(cycle_key) %>%
  summarise(n_naps = n(), nap_min_total = sum(`Asleep duration (min)`), .groups = "drop")

# main-sleep record from sleep.xlsx, used only for a consistency flag
main_sl <- sleep %>%
  filter(!Nap) %>%
  transmute(cycle_key = cycle_key(as_local(`Cycle start time`), `Cycle timezone`),
            sleeptab_onset_local = as_local(`Sleep onset`))

cyc <- cyc %>%
  left_join(wk_cyc,  by = "cycle_key") %>%
  left_join(naps,    by = "cycle_key") %>%
  left_join(main_sl, by = "cycle_key") %>%
  mutate(
    n_workouts = coalesce(n_workouts, 0L),
    n_naps     = coalesce(n_naps, 0L),
    # workout_min_total / nap_min_total stay NA when nothing was recorded:
    # "no record" is not evidence of zero activity or rest.
    train_group = case_when(
      n_workouts == 0                       ~ "No_workout_recorded",
      has_volleyball & !has_weightlifting   ~ "VB_noWL",
      has_weightlifting & !has_volleyball   ~ "WL_noVB",
      has_volleyball & has_weightlifting    ~ "Both",
      TRUE                                  ~ "Other_only"
    ),
    # ANOVA grouping chosen by the team on 2026-11-24, BEFORE any tests
    # (Option B). "No workout logged" is not "rest": unlogged activity still
    # contributes to Day Strain.
    day_type = case_when(
      n_workouts == 0  ~ "No workout logged",
      has_volleyball   ~ "Volleyball logged",
      TRUE             ~ "Other workout, no volleyball"
    )
  )
stopifnot(nrow(cyc) == n_cycles)  # joins did not multiply rows

# ---- 3. Flags ---------------------------------------------------------------
cyc <- cyc %>% mutate(
  flag_in_progress   = is.na(end_utc),
  flag_long_cycle    = !is.na(cycle_len_h) & cycle_len_h > CYCLE_MAX_H,
  flag_short_cycle   = !is.na(cycle_len_h) & cycle_len_h < CYCLE_MIN_H,
  flag_midnight_start = format(start_local, "%H:%M:%S") == "00:00:00",
  flag_sleep_onset_mismatch = !is.na(sleeptab_onset_local) &
    sleeptab_onset_local != sleep_onset_local
)

# ---- 4. Verified preceding-cycle link ---------------------------------------
cyc <- cyc %>% mutate(
  p_end_utc   = lag(end_utc),
  p_bad       = lag(flag_long_cycle | flag_short_cycle | flag_in_progress),
  boundary_diff_sec = as.numeric(difftime(start_utc, p_end_utc, units = "secs")),
  link_reason = case_when(
    row_number() == 1                         ~ "first_record",
    is.na(p_end_utc)                          ~ "prev_missing_end",
    abs(boundary_diff_sec) > LINK_TOL_SEC     ~ "gap",
    p_bad                                     ~ "prev_flagged_length",
    TRUE                                      ~ "linked"
  ),
  prev_linked            = link_reason == "linked",
  prev_cycle_key         = if_else(prev_linked, lag(cycle_key), NA_character_),
  prev_day_strain        = if_else(prev_linked, lag(day_strain), NA_real_),
  prev_train_group       = if_else(prev_linked, lag(train_group), NA_character_),
  prev_day_type          = if_else(prev_linked, lag(day_type), NA_character_),
  prev_workout_min_total = if_else(prev_linked, lag(workout_min_total), NA_real_),
  prev_has_other         = if_else(prev_linked, lag(has_other), NA)
) %>% select(-p_end_utc, -p_bad)

# ---- 5. Write prepared data -------------------------------------------------
out <- cyc %>%
  mutate(across(c(start_local, end_local, start_utc, end_utc,
                  sleep_onset_local, wake_onset_local, sleeptab_onset_local), fmt))
write_csv(out, file.path(PROC_DIR, "cycles_prepared.csv"), na = "")
saveRDS(cyc, file.path(PROC_DIR, "cycles_prepared.rds"))

# ---- 6. Report tables -------------------------------------------------------
cat("Preparation log\n===============\n\n")
cat(sprintf("Cycles in prepared table: %d (one per physiology row)\n\n", nrow(cyc)))

flags <- cyc %>% summarise(across(starts_with("flag_"), sum))
cat("Flag counts:\n"); print(as.data.frame(flags), row.names = FALSE); cat("\n")
cat("Cycles flagged for sleep-onset mismatch between files:\n")
print(as.data.frame(cyc %>% filter(flag_sleep_onset_mismatch) %>%
  transmute(cycle_key, physiology_onset = fmt(sleep_onset_local),
            sleeptable_onset = fmt(sleeptab_onset_local))), row.names = FALSE)
cat("\n")

links <- cyc %>% count(link_reason, name = "cycles")
write_csv(links, file.path(TAB_DIR, "link_reasons.csv"))
cat("Preceding-cycle link outcome:\n"); print(as.data.frame(links), row.names = FALSE); cat("\n")

groups <- cyc %>%
  count(train_group, has_other, name = "cycles") %>%
  mutate(has_other = ifelse(is.na(has_other), "n/a", ifelse(has_other, "yes", "no"))) %>%
  arrange(train_group, has_other)
write_csv(groups, file.path(TAB_DIR, "training_groups.csv"))
cat("Same-cycle training group by presence of other activities:\n")
print(as.data.frame(groups), row.names = FALSE)
gtot <- table(cyc$train_group)
cat("\n")
check("VB_noWL cycles",    as.integer(gtot[["VB_noWL"]]), 335)
check("WL_noVB cycles",    as.integer(gtot[["WL_noVB"]]), 23)
check("Both cycles",       as.integer(gtot[["Both"]]), 98)
check("Other_only cycles", as.integer(gtot[["Other_only"]]), 42)
cat("\nOther activities co-occurring in the three candidate groups:\n")
print(as.data.frame(cyc %>% filter(train_group %in% c("VB_noWL", "WL_noVB", "Both"), has_other) %>%
  count(train_group, other_activities, name = "cycles")), row.names = FALSE)
cat("\n")

# Complete-case counts for each planned analysis. COUNTS ONLY -- no tests.
three <- c("VB_noWL", "WL_noVB", "Both")
cc <- function(...) sum(complete.cases(...))
incl <- tibble::tribble(
  ~analysis, ~variables, ~n_complete,
  "Correlation: main sleep vs RHR (same cycle; sleep precedes RHR measurement)",
    "rhr_bpm, sleep_main_h", cc(cyc$rhr_bpm, cyc$sleep_main_h),
  "Correlation: preceding strain vs RHR",
    "rhr_bpm, prev_day_strain", cc(cyc$rhr_bpm, cyc$prev_day_strain),
  "Regression: RHR ~ sleep + preceding strain",
    "rhr_bpm, sleep_main_h, prev_day_strain", cc(cyc$rhr_bpm, cyc$sleep_main_h, cyc$prev_day_strain),
  "ANOVA: RHR by preceding training group (3 groups, other activities allowed)",
    "rhr_bpm, prev_train_group in {VB_noWL, WL_noVB, Both}",
    sum(!is.na(cyc$rhr_bpm) & cyc$prev_train_group %in% three),
  "ANOVA sensitivity: same, excluding preceding cycles with other activities",
    "as above & prev_has_other == FALSE",
    sum(!is.na(cyc$rhr_bpm) & cyc$prev_train_group %in% three & !cyc$prev_has_other, na.rm = TRUE),
  "Secondary: HRV ~ sleep + preceding strain",
    "hrv_ms, sleep_main_h, prev_day_strain", cc(cyc$hrv_ms, cyc$sleep_main_h, cyc$prev_day_strain)
)
by_group <- cyc %>% filter(!is.na(rhr_bpm), prev_train_group %in% three) %>%
  count(prev_train_group, name = "n_complete") %>%
  mutate(analysis = paste0("ANOVA group size: ", prev_train_group),
         variables = "rhr_bpm, prev_train_group") %>%
  select(analysis, variables, n_complete)
by_group_strict <- cyc %>%
  filter(!is.na(rhr_bpm), prev_train_group %in% three, prev_has_other == FALSE) %>%
  count(prev_train_group, name = "n_complete") %>%
  mutate(analysis = paste0("ANOVA sensitivity group size: ", prev_train_group),
         variables = "rhr_bpm, prev_train_group, no other activity") %>%
  select(analysis, variables, n_complete)
by_daytype <- cyc %>% filter(!is.na(rhr_bpm), !is.na(prev_day_type)) %>%
  count(prev_day_type, name = "n_complete") %>%
  mutate(analysis = paste0("ANOVA (primary, Option B) group size: ", prev_day_type),
         variables = "rhr_bpm, prev_day_type") %>%
  select(analysis, variables, n_complete)
incl <- bind_rows(
  tibble::tibble(analysis = "ANOVA (primary, Option B): RHR by preceding day type",
                 variables = "rhr_bpm, prev_day_type",
                 n_complete = sum(!is.na(cyc$rhr_bpm) & !is.na(cyc$prev_day_type))),
  by_daytype, incl, by_group, by_group_strict)
write_csv(incl, file.path(TAB_DIR, "inclusion_counts.csv"))
cat("Complete-case counts per planned analysis (counts only):\n")
print(as.data.frame(incl), row.names = FALSE)
cat("\nFor comparison only: earlier naive local-time check gave 948 for the regression set.\n")
cat(sprintf("R (absolute-time link, flagged preceding cycles excluded): %d\n\n",
            incl$n_complete[incl$analysis == "Regression: RHR ~ sleep + preceding strain"]))

# ---- 7. Data dictionary -----------------------------------------------------
dict <- tibble::tribble(
  ~field, ~source, ~unit, ~derivation, ~role,
  "cycle_key", "physiology: Cycle start time + Cycle timezone", "text", "local start (whole seconds) + offset string", "join key",
  "cycle_tz", "Cycle timezone", "UTC offset", "as recorded", "time handling",
  "offset_min", "Cycle timezone", "minutes", "parsed from 'UTC-hh:mm'", "time handling",
  "start_local / end_local", "Cycle start/end time", "local wall clock", "rounded to seconds", "chronology",
  "start_utc / end_utc", "derived", "UTC", "local - offset", "chronology, linking",
  "cycle_len_h", "derived", "hours", "end_utc - start_utc", "flagging",
  "sleep_onset_local / wake_onset_local", "physiology: Sleep onset / Wake onset", "local wall clock", "rounded to seconds", "chronology",
  "rhr_bpm", "Resting heart rate (bpm)", "beats per minute", "as recorded", "primary outcome",
  "hrv_ms", "Heart rate variability (ms)", "milliseconds (statistic unconfirmed)", "as recorded", "secondary outcome",
  "recovery_pct", "Recovery score %", "percent (device score)", "as recorded", "descriptive only; not an outcome",
  "day_strain", "Day Strain", "unitless device score", "as recorded (same cycle; occurs after the cycle's RHR)", "source for prev_day_strain",
  "sleep_main_min / sleep_main_h", "physiology: Asleep duration (min)", "minutes / hours", "hours = min / 60; main sleep only", "primary predictor",
  "sleep_efficiency_pct", "Sleep efficiency %", "percent", "as recorded", "descriptive",
  "resp_rate_rpm", "Respiratory rate (rpm)", "breaths per minute", "as recorded", "descriptive",
  "n_workouts", "workouts", "count", "sessions per cycle; 0 if none recorded", "descriptive",
  "workout_min_total", "workouts: Duration (min)", "minutes", "sum per cycle; NA if none recorded", "descriptive",
  "has_volleyball / has_weightlifting / has_other", "workouts: Activity name", "logical", "any session of that kind in cycle", "group construction",
  "other_activities", "workouts: Activity name", "text", "non-VB/WL activity names in cycle", "disclosure",
  "train_group", "derived", "category", "VB_noWL, WL_noVB, Both, Other_only, No_workout_recorded", "same-cycle grouping (earlier option A, kept for reference)",
  "day_type / prev_day_type", "derived", "category", "Volleyball logged; Other workout, no volleyball; No workout logged", "ANOVA grouping (Option B, primary)",
  "n_naps / nap_min_total", "sleep (Nap == TRUE)", "count / minutes", "per cycle; kept separate from main sleep", "descriptive",
  "sleeptab_onset_local", "sleep (Nap == FALSE): Sleep onset", "local wall clock", "for cross-file consistency check", "audit",
  "flag_*", "derived", "logical", "in_progress, long (>36 h), short (<12 h), midnight_start, sleep_onset_mismatch", "audit flags",
  "boundary_diff_sec", "derived", "seconds", "start_utc - previous end_utc", "linking audit",
  "link_reason", "derived", "category", "linked, gap, prev_flagged_length, prev_missing_end, first_record", "linking audit",
  "prev_day_strain / prev_train_group / prev_workout_min_total / prev_has_other", "previous cycle", "as source", "only when link_reason == 'linked'", "preceding-cycle predictors"
)
write_csv(dict, file.path(TAB_DIR, "data_dictionary.csv"))
cat("Wrote data_dictionary.csv with", nrow(dict), "entries.\n")
