# 00_helpers.R -- shared helpers for import, audit and preparation.
# Sourced by 01_import_audit.R and 02_prepare_cycles.R. Run scripts from the
# project root, e.g.  Rscript R/01_import_audit.R

suppressPackageStartupMessages({
  library(readxl)
  library(dplyr)
  library(tidyr)
  library(readr)
})

RAW_DIR  <- "data/raw"
PROC_DIR <- "data/processed"
AUDIT_DIR <- "outputs/audit"
TAB_DIR  <- "outputs/tables"

RAW_FILES <- c(
  physiology = file.path(RAW_DIR, "physiological_cycles.xlsx"),
  sleep      = file.path(RAW_DIR, "sleep.xlsx"),
  workouts   = file.path(RAW_DIR, "workouts.xlsx")
)

stopifnot(all(file.exists(RAW_FILES)))  # fails if not run from project root

# readxl returns Excel date cells as POSIXct labelled "UTC", but the values are
# the LOCAL wall-clock times shown in the spreadsheet. We keep them as
# "local wall clock" and never treat them as true UTC. Round to whole seconds
# so floating-point serials do not break equality joins.
as_local <- function(x) {
  as.POSIXct(round(as.numeric(x)), origin = "1970-01-01", tz = "UTC")
}

# "UTC-08:00" -> -480 (minutes east of UTC). NA if unparseable.
parse_offset <- function(tz_string) {
  m <- regmatches(tz_string, regexec("^UTC([+-])(\\d{2}):(\\d{2})$", tz_string))
  vapply(m, function(p) {
    if (length(p) != 4) return(NA_real_)
    sgn <- ifelse(p[2] == "-", -1, 1)
    sgn * (as.numeric(p[3]) * 60 + as.numeric(p[4]))
  }, numeric(1))
}

# Absolute (true UTC) instant = local wall clock - offset.
# e.g. 21:00 local at UTC-08:00 -> 05:00 UTC next day.
to_utc <- function(local, offset_min) local - offset_min * 60

# Join key for a cycle: local start (whole seconds) + timezone string.
cycle_key <- function(local_start, tz_string) {
  paste(format(local_start, "%Y-%m-%d %H:%M:%S", tz = "UTC"), tz_string)
}

read_raw <- function(name) read_excel(RAW_FILES[[name]])

# Print a claim check line: R value vs earlier (Python) claim.
check <- function(label, r_value, claim) {
  flag <- if (isTRUE(all.equal(r_value, claim, check.attributes = FALSE))) "MATCH" else "DIFF"
  cat(sprintf("[%-5s] %-55s R = %-12s prior claim = %s\n",
              flag, label, format(r_value), format(claim)))
  invisible(data.frame(check = label, r_value = format(r_value),
                       prior_claim = format(claim), flag = flag))
}

# Documented thresholds for flagging unusual cycle lengths (hours).
# Chosen a priori as clearly outside a normal sleep-to-sleep day; they are
# audit flags, not exclusion rules tuned to results.
CYCLE_MIN_H <- 12
CYCLE_MAX_H <- 36
LINK_TOL_SEC <- 60
