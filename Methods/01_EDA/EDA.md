# Exploratory Data Analysis (EDA)

**Status: hand-off part run (2026-11-29).** Script: `R/03_eda.R` (§1–§5; two fresh runs give identical outputs). Still to add: summary table, by-group tables, boxplot, coverage chart (P2 steps 4–7).

---

## What question does it ask?

> What do resting HR, sleep and strain look like, how do they change over time, and how do they differ by day type?

EDA tests no hypothesis. It describes the data and finds problems (skew, outliers, trends, gaps) **before** any test, so the later methods are chosen and read correctly.

## What can it answer?

- Typical values and spread of RHR, sleep hours and strain.
- Whether RHR drifts over the four years, which decides whether the regression needs a time trend.
- Whether day types differ in average strain, which shows how tangled day type and effort are.
- Whether any values look implausible (they are flagged, not deleted).

What it **cannot** answer: whether a pattern is larger than chance. That is the job of the next methods.

---

## Results so far (from `R/03_eda.R`)

All on the **992-cycle analysis sample** (Volleyball 411 / Other workout 64 / No workout 517), checked by `stopifnot()` in §2.

### Shapes (§3) → for Damian

| Variable | Median | Skewness | Shape | Figure |
|---|---|---|---|---|
| Resting HR (`rhr_bpm`) | 41 bpm | **+1.58** | Strong right tail: 26 cycles > 50 bpm, max 64 | `eda_hist_rhr.png` |
| Main sleep (`sleep_main_h`) | 6.68 h | −0.32 | Slight left tail (69 nights < 4 h) | `eda_hist_sleep.png` |
| Previous-day strain | 12.4 | −0.06 | **Two humps** (~4–6 and ~13–16) plus a pile-up at 20–21. Not a bell curve, despite near-zero skewness | `eda_hist_strain.png` |

Table: `outputs/tables/eda_skewness.csv` (skewness = moment formula, `skew()` in §3).

**What it means:** RHR is skewed with outliers and strain is two-humped, so the correlation should be reported as **Pearson and Spearman**. If they agree, the result doesn't hinge on a few extreme cycles.

### RHR over time (§4) → for Alonso

| Year | Cycles | Months covered | Mean RHR |
|---|---|---|---|
| 2023 | 260 | 11 (no August) | 43.1 |
| 2024 | 149 | 7 (Jan–Jul only) | 40.6 |
| 2025 | 283 | 10 | 40.9 |
| 2026 | 300 | 11 | 39.4 |

- **Drift:** about **−1 bpm per year** (−0.97 in the trend-only and trend + month models).
- **Season:** low in **Jul 38.4 / Aug 36.9**, high in **Sep 42.1 / Oct 43.8**. Volleyball is seasonal too: **69%** of September cycles follow a volleyball day, against 16% in December.
- **Caution:** the yearly means mix drift with *which months each year contains*, so don't compare years directly. Use the trend term.

Figure: `eda_rhr_time.png`. Tables: `eda_rhr_by_year.csv`, `eda_rhr_by_month.csv`.

### Time terms for the regression (§5) → decision P3

| Option (time terms only) | Terms | Adj R² | AIC | BIC | Trend (bpm/yr) |
|---|---|---|---|---|---|
| A: trend | 1 | 0.088 | 5430.8 | 5445.5 | −0.97 |
| **B: trend + month (chosen)** | 12 | **0.248** | **5250.3** | **5318.9** | −0.97 |
| C: trend + one yearly wave | 3 | 0.150 | 5362.6 | 5387.1 | −1.07 |

Figure: `eda_season_fit.png`. Table: `eda_time_models.csv`. Full reasoning: [P3_Time_Trend_Decision](../../Matthew_Work/P3_Time_Trend_Decision.md) and the [Decisions_Log](../../Project/Decisions_Log.md).

*Figures: copies in [`_Attachments/`](../../_Attachments/) (`eda_*.png`). Script: [`Code/R/03_eda.R`](../../Code/R/03_eda.R) (how to run: [Code README](../../Code/README.md)). The CSV tables aren't in this repo (data files are git-ignored); they're made in `outputs/tables/` when you run the script.*

## Output checklist

| Output | Variables | Why | Status |
|---|---|---|---|
| Histograms + skewness | RHR, sleep, strain | Shape, skew, outliers | ✅ §3 |
| Time plot of RHR with trend line; means by year and month | `start_utc`, `start_local` | Trends, seasons, gaps | ✅ §4 |
| Time-term comparison A/B/C + season-fit plot | time only | Regression time terms (P3) | ✅ §5 |
| Summary table: n, mean, SD, median, min, max | `rhr_bpm`, `sleep_main_h`, `prev_day_strain`, `hrv_ms` | Required summary statistics | ⏳ P2 step 4 |
| RHR summary and mean strain by `prev_day_type` | RHR, strain x 3 groups | Sets up the ANOVA; shows how much day type and effort overlap | ⏳ P2 step 5 |
| Boxplot of RHR by day type | RHR x group | The ANOVA picture | ⏳ P2 step 6 |
| Coverage chart: usable cycles per month | counts | Where data are dense or missing | ⏳ later |

## How to read it

- A **time trend** in RHR means sleep or strain could appear related to RHR only because all three drift together. The fix is a time term in the regression.
- If volleyball days have **much higher strain**, an ANOVA difference may really be a strain effect. The regression with both predictors checks this.
- **Skew or outliers** affect Pearson correlation more than Spearman.

## Limitations to state

- One athlete, one device. Patterns describe these records only.
- Gaps mean some seasons or years are under-represented: 2024 has the fewest cycles (149, Jan–Jul only), and the largest gap is 2024-07-10 → 2025-03-02 (~235 days).
- Fall 2023 has a cluster of high RHR (14 of the 26 cycles > 50 bpm fall in Sep–Nov 2023). Flagged, not removed; cause unknown.

<details>
<summary>Check yourself: why do EDA before the tests?</summary>

To see the data's shape and problems first. A trend, outlier or skew changes which test is appropriate and how to read it. Choosing the test after seeing p-values is not allowed; choosing it after seeing the plots is good practice.

</details>

<details>
<summary>Check yourself: what would a strong upward drift in RHR over the years mean for the regression?</summary>

Any predictor that also drifts would look related to RHR. Including a time term separates the drift from the day-to-day effects of sleep and strain.

</details>

---

## Related Notes

- [00_Methods_Overview](../00_Methods_Overview.md)
- [Correlation](../02_Correlation/Correlation.md)
- [ANOVA](../03_ANOVA/ANOVA.md)
