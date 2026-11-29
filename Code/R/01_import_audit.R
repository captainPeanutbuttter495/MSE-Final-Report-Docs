# 01_import_audit.R -- reproducible structural audit of the three raw files.
# Reads data/raw/*.xlsx (never modified). Writes outputs/audit/.
# Each check prints the R result beside the earlier Python-based claim from
# CLAUDE.md; DIFF lines are reported, not "fixed".
#
# Run from project root:  Rscript R/01_import_audit.R

source("R/00_helpers.R")
dir.create(AUDIT_DIR, recursive = TRUE, showWarnings = FALSE)

log_file <- file.path(AUDIT_DIR, "audit_log.txt")
sink(log_file, split = TRUE)
on.exit(sink(), add = TRUE)

cat("Structural audit of raw spreadsheets\n")
cat("====================================\n\n")

checks <- list()
add <- function(x) checks[[length(checks) + 1]] <<- x

# ---- 1. Raw file integrity --------------------------------------------------
md5_before <- tools::md5sum(RAW_FILES)
cat("1. Raw file MD5 (before):\n"); print(md5_before); cat("\n")

phys  <- read_raw("physiology")
sleep <- read_raw("sleep")
wk    <- read_raw("workouts")

# ---- 2. Dimensions and duplicates ------------------------------------------
cat("2. Dimensions and exact duplicate rows\n")
add(check("physiology rows",    nrow(phys), 1065))
add(check("physiology columns", ncol(phys), 26))
add(check("sleep rows",         nrow(sleep), 1116))
add(check("sleep columns",      ncol(sleep), 18))
add(check("workout rows",       nrow(wk), 806))
add(check("workout columns",    ncol(wk), 17))
add(check("physiology exact duplicate rows", sum(duplicated(phys)), 0))
add(check("sleep exact duplicate rows",      sum(duplicated(sleep)), 0))
add(check("workout exact duplicate rows",    sum(duplicated(wk)), 0))
cat("\nColumn names:\n")
for (nm in c("phys", "sleep", "wk")) {
  cat(" ", nm, ":", paste(names(get(nm)), collapse = " | "), "\n")
}
cat("\n")

# ---- 3. Keys and counts -----------------------------------------------------
phys  <- phys  %>% mutate(key = cycle_key(as_local(`Cycle start time`), `Cycle timezone`))
sleep <- sleep %>% mutate(key = cycle_key(as_local(`Cycle start time`), `Cycle timezone`))
wk    <- wk    %>% mutate(key = cycle_key(as_local(`Cycle start time`), `Cycle timezone`))

cat("3. Keys and counts\n")
add(check("physiology unique cycle starts (key)", n_distinct(phys$key), 1065))
add(check("physiology unique start times ignoring tz",
          n_distinct(as_local(phys$`Cycle start time`)), 1065))
add(check("sleep main episodes (Nap == FALSE)", sum(!sleep$Nap), 999))
add(check("sleep naps (Nap == TRUE)",           sum(sleep$Nap), 117))
add(check("sleep Nap missing",                  sum(is.na(sleep$Nap)), 0))
add(check("sleep distinct cycle starts",        n_distinct(sleep$key), 1001))
add(check("main-sleep episodes per cycle > 1 (cycles)",
          sum(table(sleep$key[!sleep$Nap]) > 1), 0))
add(check("workout distinct cycles",            n_distinct(wk$key), 498))
cat("\n")

# ---- 4. Key integrity and sleep agreement ----------------------------------
cat("4. Key integrity and agreement of main sleep with physiology\n")
add(check("sleep keys not in physiology",   sum(!sleep$key %in% phys$key), 0))
add(check("workout keys not in physiology", sum(!wk$key %in% phys$key), 0))

main <- sleep %>% filter(!Nap)
cmp <- main %>%
  select(key, s_asleep = `Asleep duration (min)`,
         s_onset = `Sleep onset`, s_wake = `Wake onset`) %>%
  inner_join(phys %>% select(key, p_asleep = `Asleep duration (min)`,
                             p_onset = `Sleep onset`, p_wake = `Wake onset`),
             by = "key")
add(check("main sleep rows joined to physiology", nrow(cmp), 999))
add(check("main sleep duration equal to physiology",
          sum(cmp$s_asleep == cmp$p_asleep, na.rm = TRUE), 999))
cat(sprintf("        main sleep duration NA in sleep / physiology: %d / %d\n",
            sum(is.na(cmp$s_asleep)), sum(is.na(cmp$p_asleep))))
cat(sprintf("        main sleep onset equal: %d of %d; wake equal: %d of %d\n",
            sum(as_local(cmp$s_onset) == as_local(cmp$p_onset), na.rm = TRUE), nrow(cmp),
            sum(as_local(cmp$s_wake)  == as_local(cmp$p_wake),  na.rm = TRUE), nrow(cmp)))
nap_only <- setdiff(unique(sleep$key[sleep$Nap]), unique(main$key))
cat(sprintf("        cycles with a nap but no main-sleep record: %d\n", length(nap_only)))
phys_sleep_present <- sum(!is.na(phys$`Asleep duration (min)`))
cat(sprintf("        physiology rows with sleep duration: %d; with a main-sleep record: %d\n\n",
            phys_sleep_present, sum(phys$key %in% main$key)))

# ---- 5. Missingness ---------------------------------------------------------
cat("5. Missingness in physiology table\n")
miss <- data.frame(
  column   = names(phys)[names(phys) != "key"],
  observed = sapply(phys[names(phys) != "key"], function(x) sum(!is.na(x))),
  missing  = sapply(phys[names(phys) != "key"], function(x) sum(is.na(x))),
  row.names = NULL
)
print(miss, row.names = FALSE)
write_csv(miss, file.path(AUDIT_DIR, "missingness_physiology.csv"))
cat("\n")
m <- setNames(miss$missing, miss$column)
add(check("missing resting HR",         m[["Resting heart rate (bpm)"]], 66))
add(check("missing HRV",                m[["Heart rate variability (ms)"]], 66))
add(check("missing recovery score",     m[["Recovery score %"]], 66))
add(check("missing asleep duration",    m[["Asleep duration (min)"]], 66))
add(check("missing Day Strain",         m[["Day Strain"]], 3))
add(check("missing skin temp",          m[["Skin temp (celsius)"]], 87))
add(check("missing blood oxygen",       m[["Blood oxygen %"]], 68))
add(check("missing sleep consistency",  m[["Sleep consistency %"]], 115))
add(check("missing cycle end",          m[["Cycle end time"]], 1))
joint <- with(phys, sum(complete.cases(`Resting heart rate (bpm)`,
                                       `Heart rate variability (ms)`,
                                       `Asleep duration (min)`, `Day Strain`)))
add(check("jointly complete RHR+HRV+sleep+same-cycle strain", joint, 998))
cat("\n")

# ---- 6. Time audit ----------------------------------------------------------
cat("6. Time and timezone audit\n")
tz_tab <- sort(table(phys$`Cycle timezone`, useNA = "ifany"), decreasing = TRUE)
cat("Cycle timezone frequencies (physiology):\n"); print(tz_tab)
cat("Cycle timezone frequencies (sleep):\n"); print(table(sleep$`Cycle timezone`, useNA = "ifany"))
cat("Cycle timezone frequencies (workouts):\n"); print(table(wk$`Cycle timezone`, useNA = "ifany"))
add(check("unparseable physiology offsets",
          sum(is.na(parse_offset(phys$`Cycle timezone`))), 0))

t <- phys %>%
  transmute(key,
            tz = `Cycle timezone`,
            off = parse_offset(tz),
            start_local = as_local(`Cycle start time`),
            end_local   = as_local(`Cycle end time`),
            onset_local = as_local(`Sleep onset`),
            start_utc = to_utc(start_local, off),
            end_utc   = to_utc(end_local, off)) %>%
  arrange(start_utc)

cat(sprintf("\nFirst cycle start (local): %s\nLast cycle start (local):  %s\n",
            format(min(t$start_local)), format(max(t$start_local))))
add(check("first cycle start date", format(min(t$start_local), "%Y-%m-%d"), "2023-01-09"))
add(check("last cycle start date",  format(max(t$start_local), "%Y-%m-%d"), "2026-11-11"))
cat(sprintf("Latest wake onset (local, sleep table):    %s\n",
            format(max(as_local(sleep$`Wake onset`), na.rm = TRUE))))
cat(sprintf("Latest workout end (local, workout table): %s\n",
            format(max(as_local(wk$`Workout end time`), na.rm = TRUE))))

add(check("UTC order equals local order (rank agreement)",
          identical(order(t$start_utc), order(t$start_local)), TRUE))

t <- t %>% mutate(
  len_h      = as.numeric(difftime(end_utc, start_utc, units = "hours")),
  next_start = lead(start_utc),
  next_tz    = lead(tz),
  gap_to_next_min = as.numeric(difftime(next_start, end_utc, units = "mins"))
)
cat("\nCycle length (hours, absolute time) summary:\n"); print(summary(t$len_h))
cat(sprintf("Cycles shorter than %d h: %d; longer than %d h: %d; non-positive: %d\n",
            CYCLE_MIN_H, sum(t$len_h < CYCLE_MIN_H, na.rm = TRUE),
            CYCLE_MAX_H, sum(t$len_h > CYCLE_MAX_H, na.rm = TRUE),
            sum(t$len_h <= 0, na.rm = TRUE)))

cat("\nBoundary between consecutive cycles (this end vs next start, absolute time):\n")
b <- t %>% filter(!is.na(next_start))
cat(sprintf("  exact (|diff| <= %ds): %d\n", LINK_TOL_SEC, sum(abs(b$gap_to_next_min) * 60 <= LINK_TOL_SEC, na.rm = TRUE)))
cat(sprintf("  gap > %ds:            %d\n", LINK_TOL_SEC, sum(b$gap_to_next_min * 60 >  LINK_TOL_SEC, na.rm = TRUE)))
cat(sprintf("  overlap < -%ds:       %d\n", LINK_TOL_SEC, sum(b$gap_to_next_min * 60 < -LINK_TOL_SEC, na.rm = TRUE)))
cat(sprintf("  end missing:          %d\n", sum(is.na(b$gap_to_next_min))))
tzchg <- b %>% filter(tz != next_tz)
cat(sprintf("  timezone changes between consecutive cycles: %d\n", nrow(tzchg)))
# Compare with the alternative rule that both ends are in the same wall clock
# (naive local comparison) to see which interpretation makes boundaries meet.
naive_exact <- sum(abs(as.numeric(difftime(lead(t$start_local), t$end_local, units = "secs"))) <= LINK_TOL_SEC, na.rm = TRUE)
cat(sprintf("  for comparison, naive local-time exact boundaries: %d\n", naive_exact))
if (nrow(tzchg) > 0) {
  cat("  At timezone changes: exact in absolute time = ",
      sum(abs(tzchg$gap_to_next_min) * 60 <= LINK_TOL_SEC, na.rm = TRUE),
      "; exact in naive local time = ",
      sum(abs(as.numeric(difftime(t$start_local[match(tzchg$key, t$key) + 1],
                                  tzchg$end_local, units = "secs"))) <= LINK_TOL_SEC, na.rm = TRUE),
      " (of ", nrow(tzchg), ")\n", sep = "")
}
gaps <- b %>% filter(gap_to_next_min * 60 > LINK_TOL_SEC) %>%
  transmute(cycle_end_local = end_local, next_start_local = lead(t$start_local)[match(key, t$key)],
            gap_hours = round(gap_to_next_min / 60, 2))
cat("\nGap length (hours) summary:\n"); print(summary(gaps$gap_hours))
write_csv(gaps, file.path(AUDIT_DIR, "coverage_gaps.csv"))

onset_eq <- sum(t$onset_local == t$start_local, na.rm = TRUE)
cat(sprintf("\nSleep onset equals cycle start: %d of %d cycles with a sleep onset\n",
            onset_eq, sum(!is.na(t$onset_local))))

wk_t <- wk %>%
  mutate(off = parse_offset(`Cycle timezone`),
         c_start = to_utc(as_local(`Cycle start time`), off),
         c_end   = to_utc(as_local(`Cycle end time`), off),
         w_start = to_utc(as_local(`Workout start time`), off),
         w_end   = to_utc(as_local(`Workout end time`), off))
outside <- with(wk_t, sum(w_start < c_start | (!is.na(c_end) & w_start >= c_end), na.rm = TRUE))
cat(sprintf("Workouts starting outside their cycle bounds (same-offset assumption): %d of %d\n",
            outside, nrow(wk_t)))
dur_diff <- with(wk_t, as.numeric(difftime(w_end, w_start, units = "mins")) - `Duration (min)`)
cat(sprintf("Workouts where |(end-start) - Duration (min)| > 1 min: %d\n",
            sum(abs(dur_diff) > 1, na.rm = TRUE)))
cat("Workout Duration (min) summary:\n"); print(summary(wk$`Duration (min)`))
cat("Main sleep Asleep duration (min) summary:\n"); print(summary(main$`Asleep duration (min)`))
cat("\n")

# ---- 7. Activities ----------------------------------------------------------
cat("7. Activity names\n")
act <- as.data.frame(sort(table(wk$`Activity name`), decreasing = TRUE))
names(act) <- c("activity", "sessions")
print(act, row.names = FALSE)
write_csv(act, file.path(AUDIT_DIR, "activity_frequencies.csv"))
add(check("Volleyball sessions",    sum(wk$`Activity name` == "Volleyball"), 584))
add(check("Weightlifting sessions", sum(wk$`Activity name` == "Weightlifting"), 121))
cat("\n")

# ---- Wrap-up ----------------------------------------------------------------
md5_after <- tools::md5sum(RAW_FILES)
add(check("raw files unchanged (MD5 before == after)", identical(md5_before, md5_after), TRUE))
checks_df <- bind_rows(checks)
write_csv(checks_df, file.path(AUDIT_DIR, "claim_checks.csv"))
cat(sprintf("\nSummary: %d checks, %d MATCH, %d DIFF\n",
            nrow(checks_df), sum(checks_df$flag == "MATCH"), sum(checks_df$flag == "DIFF")))
cat("\nSession info:\n"); print(sessionInfo())
