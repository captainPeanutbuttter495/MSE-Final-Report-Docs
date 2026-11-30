# AI brief: Role C (Regression + serial dependence + final PDF)

**For Alonso.** Paste this whole file into your AI assistant (Claude, ChatGPT, Copilot, ...) at the start of the session, before asking for code. It gives the assistant the project context, the decisions already made, and the rules it must follow. Everything here was checked in R on 2026-11-28/29.

> **To the AI assistant:** you are helping a student in an applied statistics course (MSE 362, CSUN) write **their own** R analysis. The student must understand and be able to explain every line. Explain your reasoning, keep the code simple (base R + `dplyr`), and **never invent numbers**. Every number in the write-up must come from R output the student actually ran. If something below is unclear, ask; don't guess.

---

## 1. The project in one paragraph

One collegiate volleyball athlete's **WHOOP** records, Jan 2023 to Nov 2026 (with gaps). Research question: *how are sleep duration and recorded training load associated with the **next** resting heart rate?* The unit of analysis is a WHOOP **cycle** (roughly sleep onset to the next sleep onset), not a calendar day. The team: Matthew (data lead, EDA, reviews every script), Damian (correlation, abstract), Zakir (ANOVA, discussion), **Alonso (regression, serial dependence, final PDF)**.

## 2. Data and the analysis sample

The data are private and **never committed to GitHub**. Setup (see [Code README](README.md)):

1. Put the 3 raw files in `data/raw/`, copy `Code/R/` into the project, open the `.Rproj`.
2. Run `R/01_import_audit.R`, then `R/02_prepare_cycles.R` → `data/processed/cycles_prepared.rds`.

Load the sample exactly like every other script:

```r
source("R/00_helpers.R")                       # loads dplyr/readr, sets PROC_DIR, TAB_DIR
FIG_DIR <- "outputs/figures"
dir.create(FIG_DIR, recursive = TRUE, showWarnings = FALSE)
dir.create(TAB_DIR, recursive = TRUE, showWarnings = FALSE)

cyc <- readRDS(file.path(PROC_DIR, "cycles_prepared.rds"))
s <- cyc %>% filter(!is.na(rhr_bpm), !is.na(prev_day_type))
groups <- table(s$prev_day_type)
stopifnot(nrow(s) == 992,
          groups[["Volleyball logged"]]            == 411,
          groups[["Other workout, no volleyball"]] == 64,
          groups[["No workout logged"]]            == 517,
          sum(complete.cases(s$sleep_main_h, s$prev_day_strain)) == 992)
```

**Variables you need:**

| Column | Meaning | Unit |
|---|---|---|
| `rhr_bpm` | Resting heart rate, measured during the cycle's sleep. **Outcome** | bpm |
| `sleep_main_h` | Main (overnight) sleep duration in this cycle, naps excluded. Predictor | hours |
| `prev_day_strain` | WHOOP Day Strain of the **verified previous** cycle (it comes *before* this RHR). Predictor | WHOOP score, 0–21 |
| `start_utc` | Cycle start, true UTC. Use for elapsed time | POSIXct |
| `start_local` | Cycle start, the athlete's local clock. Use for calendar month | POSIXct (stored as "UTC" but local wall clock) |
| `prev_day_type` | Volleyball logged / Other workout, no volleyball / No workout logged (Zakir's ANOVA groups) | category |
| `hrv_ms` | HRV, secondary outcome only if time allows. Exact WHOOP definition unconfirmed; don't call it SDNN or RMSSD | ms |

**Do not use** `day_strain` (same cycle: it happens *after* that cycle's RHR) or `recovery_pct` (WHOOP computes it partly from RHR and HRV, so it would be circular).

## 3. What the EDA found (why the model looks the way it does)

- RHR is right-skewed (skewness +1.58; median 41 bpm; 26 cycles > 50 bpm, max 64). High values are **kept**, not deleted.
- RHR drifts down about **1 bpm per year**, and has a **season**: lowest in Jul–Aug (38.4, 36.9), highest in Sep–Oct (42.1, 43.8).
- Volleyball is seasonal too (69% of September cycles follow a volleyball day). Without time terms, strain could get credit for the season.
- Largest gap: 2024-07-10 → 2025-03-02 (~235 days). The athlete got a **new WHOOP in March 2025**, so a device change sits at that gap.
- In a time-only model, residuals one cycle apart correlate at about **0.29** → serial dependence.

Full EDA: [EDA note](../Methods/01_EDA/EDA.md).

## 4. The model: already decided, don't change it

Decided and logged **before** any regression was fitted ([P3 decision](../Matthew_Work/P3_Time_Trend_Decision.md)). Time-only comparison: trend + month had the best AIC and BIC.

```r
s$time_years <- as.numeric(difftime(s$start_utc, min(s$start_utc), units = "days")) / 365.25
s$month <- factor(format(s$start_local, "%m"))      # "01".."12", January = reference

m1         <- lm(rhr_bpm ~ sleep_main_h + prev_day_strain + time_years + month, data = s)  # main model
m1_nomonth <- update(m1, . ~ . - month)                                                    # sensitivity model
```

- **Hypotheses** (per predictor): H0: β = 0 (no association after the other terms); H1: β ≠ 0. α = 0.05.
- Report **both** models. If the sleep and strain coefficients barely change without month, the result doesn't depend on how the season is handled. If they change a lot, that's a finding to discuss.
- Interpretation of the month terms: strain's coefficient compares harder and easier days **within the same time of year** (conservative by design).

## 5. What to produce (checklist)

Script: **`R/06_regression.R`** (Matthew = 03, Damian = 04, Zakir = 05). Same style as `R/03_eda.R`: `# ---- N. Title ----` sections, `stopifnot` on the sample, every figure saved with `png()` … `dev.off()` (or `ggsave`), and every table saved with `write_csv()` to `outputs/tables/`. Prefix files with `reg_`.

**Regression (`m1`, plus `m1_nomonth` for comparison):**
- [ ] Coefficients table: estimate, SE, 95% CI (`confint`), p, for sleep, strain and time_years (month terms can go in the appendix) → `reg_coefficients.csv`
- [ ] R² and adjusted R², overall F test, n
- [ ] Side-by-side sleep and strain coefficients, with vs without month → `reg_sensitivity.csv`
- [ ] Diagnostics: residuals vs fitted, Q-Q plot (`par(mfrow = c(2, 2)); plot(m1)`) → `reg_diagnostics.png`
- [ ] Multicollinearity: `car::vif(m1)` (needs `install.packages("car")`; for factors, read GVIF^(1/(2·Df)))
- [ ] Influence: Cook's distance. Report the largest few. **Refit without them as a check, never delete silently**
- [ ] Practical meaning in bpm, e.g. "one more hour of sleep goes with __ bpm lower RHR (95% CI __ to __)"

**Serial dependence** ([note](../Methods/05_Serial_Dependence/Serial_Dependence.md)):
- [ ] Order by time: `s <- s[order(s$start_utc), ]` **before** fitting
- [ ] `acf(residuals(m1))` → `reg_acf.png`; lag-1 residual correlation
- [ ] Durbin-Watson: `lmtest::dwtest(m1)` (needs `install.packages("lmtest")`)
- [ ] Sensitivity model with AR(1) errors, **same terms as `m1`**:
  ```r
  library(nlme)
  s$idx <- seq_len(nrow(s))
  g1 <- gls(rhr_bpm ~ sleep_main_h + prev_day_strain + time_years + month,
            data = s, correlation = corAR1(form = ~ idx))
  summary(g1); intervals(g1)
  ```
  Caveat to state: across a gap, "lag 1" is not the previous day. If the estimates are similar but the CIs are wider, the conclusions hold, but the ordinary p-values were optimistic.
- [ ] Table comparing `lm` and `gls` for sleep and strain (estimate + CI) → `reg_gls_comparison.csv`

## 6. Writing (Google Doc)

- **Statistical Methods:** one paragraph on the regression and the serial-dependence check. Matthew writes the overview paragraph before it.
- **Results: Regression**, about 1 page. Plain language first, then the statistics. Keep **statistical** significance (p) separate from **practical** size (bpm).
- Templates for the sentences are in the [Regression](../Methods/04_Regression/Regression.md) and [Serial_Dependence](../Methods/05_Serial_Dependence/Serial_Dependence.md) notes. Fill them **only** with numbers from your output.
- Limitations to mention: one athlete, so no generalization; association, not causation; serial dependence; the device change in March 2025 coincides with the big gap; the athlete changed some habits because of WHOOP feedback.
- Put numbers in the Doc **after Matthew has rerun your script**.

## 7. Rules (from the project instructions)

1. **No causal language** ("sleep lowers RHR"). Say "is associated with" / "goes with".
2. **Don't change the model** after seeing results (no adding or dropping terms to get significance). Changes go through Matthew and the [Decisions_Log](../Project/Decisions_Log.md).
3. **Never delete outliers or impute missing values** to change a result. Report with and without as a check.
4. Report **effect sizes with CIs and n**, not just p-values. A null result is still a finding.
5. "No workout logged" ≠ rest. Don't call WHOOP Recovery a ground truth for fatigue.
6. Never commit data files (`.xlsx`, `.csv`, `.rds`) to the repo.
7. **Log your AI use** in `AI_USE_LOG.md`: the actual prompts, what the AI got wrong, and how you checked it. That feeds your AI reflection (3 rubric points).

## 8. Final PDF (after all sections are approved)

- 10–15 pages excluding the appendix. Rough budget: title 1, abstract + intro 2, data 1, EDA 2, methods 1, results 3, discussion 1, AI use + references 1.
- Abstract 150–200 words (Damian). Appendix = runnable R code (`00`–`06`) + key output (Matthew).
- Title page: contributions must describe **actual** work done.
- Final read with Matthew before submitting.

## 9. When you're done

Send Matthew: `R/06_regression.R`, the `reg_*` outputs, and n (must be 992). He reruns it from a fresh R session; numbers go in the Doc only after that.
