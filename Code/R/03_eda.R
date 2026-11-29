# 03_eda.R -- exploratory data analysis (EDA) of the 992-cycle analysis sample.
# Reads data/processed/cycles_prepared.rds (made by 02_prepare_cycles.R). Writes:
#   outputs/figures/eda_*.png   histograms, RHR time plot, season fit
#   outputs/tables/eda_*.csv    skewness, RHR by year/month, time-model comparison
# Describes the data and compares time terms.
# No hypothesis tests (p-values) are run here.
#
# Run from project root:  Rscript R/03_eda.R

# ---- 1. Setup ---------------------------------------------------------------
source("R/00_helpers.R")
FIG_DIR <- "outputs/figures"
dir.create(FIG_DIR, recursive = TRUE, showWarnings = FALSE)
dir.create(TAB_DIR, recursive = TRUE, showWarnings = FALSE)

# ---- 2. Analysis sample -----------------------------------------------------
cyc <- readRDS(file.path(PROC_DIR, "cycles_prepared.rds"))
s <- cyc %>% filter(!is.na(rhr_bpm), !is.na(prev_day_type))

groups <- table(s$prev_day_type)
print(groups)
stopifnot(nrow(cyc) == 1065,
          nrow(s)   == 992,
          groups[["Volleyball logged"]]            == 411,
          groups[["Other workout, no volleyball"]] == 64,
          groups[["No workout logged"]]            == 517)
cat(sprintf("Analysis sample: %d of %d cycles\n", nrow(s), nrow(cyc)))

# ---- 3. Histograms and skewness ---------------------------------------------
# Skewness: 0 = symmetric, + = long right tail, - = long left tail.
skew <- function(x) {
  x <- x[!is.na(x)]
  m <- mean(x)
  mean((x - m)^3) / mean((x - m)^2)^1.5
}

save_hist <- function(x, file, main, xlab) {
  png(file.path(FIG_DIR, file), width = 1600, height = 1200, res = 200)
  hist(x, breaks = 30, main = main, xlab = xlab, col = "grey80", border = "white")
  abline(v = median(x, na.rm = TRUE), lty = 2)   # dashed line at the median
  invisible(dev.off())
}
save_hist(s$rhr_bpm,         "eda_hist_rhr.png",    "Resting HR (n = 992)",          "bpm")
save_hist(s$sleep_main_h,    "eda_hist_sleep.png",  "Main sleep (n = 992)",          "hours")
save_hist(s$prev_day_strain, "eda_hist_strain.png", "Previous-day strain (n = 992)", "WHOOP Day Strain")

skew_tab <- tibble::tibble(
  variable = c("rhr_bpm", "sleep_main_h", "prev_day_strain"),
  median   = round(c(median(s$rhr_bpm), median(s$sleep_main_h), median(s$prev_day_strain)), 2),
  skewness = round(c(skew(s$rhr_bpm), skew(s$sleep_main_h), skew(s$prev_day_strain)), 2)
)
print(skew_tab)
write_csv(skew_tab, file.path(TAB_DIR, "eda_skewness.csv"))

# ---- 4. Resting HR over time ------------------------------------------------
s <- s %>% mutate(year  = as.integer(format(start_local, "%Y")),
                  month = format(start_local, "%m"))

png(file.path(FIG_DIR, "eda_rhr_time.png"), width = 2000, height = 1000, res = 200)
plot(s$start_utc, s$rhr_bpm, pch = 16, cex = 0.4, col = "grey40",
     xlab = "Date", ylab = "Resting HR (bpm)", main = "Resting HR over time (n = 992)")
abline(lm(rhr_bpm ~ start_utc, data = s), lty = 2)   # straight-line trend
invisible(dev.off())

rhr_year <- s %>% group_by(year) %>%
  summarise(n = n(), months_covered = n_distinct(month),
            mean_rhr = round(mean(rhr_bpm), 1))
rhr_month <- s %>% group_by(month) %>%
  summarise(n = n(), mean_rhr = round(mean(rhr_bpm), 1),
            pct_after_volleyball = round(100 * mean(prev_day_type == "Volleyball logged")))
print(rhr_year)
print(rhr_month, n = 12)
write_csv(rhr_year,  file.path(TAB_DIR, "eda_rhr_by_year.csv"))
write_csv(rhr_month, file.path(TAB_DIR, "eda_rhr_by_month.csv"))

# ---- 5. Time terms: compare options A, B, C (decision P3) -------------------
# Time terms only (no sleep or strain), so the choice can't be tuned to them.
s <- s %>% mutate(
  time_years = as.numeric(difftime(start_utc, min(start_utc), units = "days")) / 365.25,
  month      = factor(month),                        # "01".."12"; January = reference
  doy        = as.numeric(format(start_local, "%j"))  # day of year, 1..366
)
m_A <- lm(rhr_bpm ~ time_years, data = s)
m_B <- lm(rhr_bpm ~ time_years + month, data = s)
m_C <- lm(rhr_bpm ~ time_years + sin(2 * pi * doy / 365.25) + cos(2 * pi * doy / 365.25),
          data = s)

models <- list(m_A, m_B, m_C)
time_models <- tibble::tibble(
  option   = c("A: trend", "B: trend + month", "C: trend + one wave"),
  k_terms  = sapply(models, function(m) length(coef(m)) - 1),
  adj_r2   = round(sapply(models, function(m) summary(m)$adj.r.squared), 3),
  AIC      = round(sapply(models, AIC), 1),
  BIC      = round(sapply(models, BIC), 1),
  trend_bpm_per_year = round(sapply(models, function(m) coef(m)[["time_years"]]), 2)
)
print(time_models)
write_csv(time_models, file.path(TAB_DIR, "eda_time_models.csv"))

# Season-fit plot: monthly means of observed RHR and of each model's predictions
season <- s %>%
  mutate(fit_B = fitted(m_B), fit_C = fitted(m_C)) %>%
  group_by(month) %>%
  summarise(observed = mean(rhr_bpm), option_B = mean(fit_B), option_C = mean(fit_C))

png(file.path(FIG_DIR, "eda_season_fit.png"), width = 1600, height = 1100, res = 200)
plot(1:12, season$observed, type = "b", pch = 16, lwd = 2,
     ylim = range(season[, -1]) + c(-0.5, 0.5), xaxt = "n",
     xlab = "Month", ylab = "Mean resting HR (bpm)",
     main = "Monthly RHR: observed vs time-only models")
axis(1, at = 1:12, labels = month.abb)
lines(1:12, season$option_B, type = "b", col = "blue", lty = 2, pch = 1)
lines(1:12, season$option_C, type = "b", col = "red",  lty = 3, pch = 2)
legend("topleft", c("Observed", "B: trend + month", "C: trend + one wave"),
       col = c("black", "blue", "red"), lty = c(1, 2, 3), pch = c(16, 1, 2), bty = "n")
invisible(dev.off())