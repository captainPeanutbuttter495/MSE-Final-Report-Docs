# P2: EDA Script (`R/03_eda.R`)

**Status: in progress (started 2026-11-28).** Back to [Matthew_Work_Plan](00_Matthew_Work_Plan.md). Method background: [EDA](../Methods/01_EDA/EDA.md).

---

## Goal

Write and run `R/03_eda.R`. It describes the 992-cycle sample: typical values, shapes and trends over time, and the differences by day type. Then hand the key findings to Damian and Alonso (P3).

## Why it matters

- The EDA section of the report (about 2 pages) and the summary-statistics requirement both come from this script.
- **Damian** needs the histograms. If RHR or strain is skewed or has outliers, he should use Spearman correlation as well as Pearson.
- **Alonso** needs the RHR time plot. If RHR drifts over the four years, his regression needs a time term.

## Priority for the hand-off

The steps marked **(hand-off)** below unblock teammates, and they come first. The others feed your write-up (P4) and can follow later today.

---

## Steps

- [x] **Step 0: R setup.** Opened `MSE_Final_Report.Rproj` in RStudio; `nrow(d)` printed 1065 (2026-11-28). *Tip: if double-click doesn't offer RStudio, use Open with → `C:\Users\mbg91918\AppData\Local\Programs\RStudio\rstudio.exe` → Always.*
- [x] **Step 1 (hand-off): load and check the sample.** n = 992; groups 517 / 64 / 411. Matches the locked sample (2026-11-28). See [Step 1 details](#step-1-details).
- [x] **Step 2 (hand-off): histograms + skewness** of RHR, sleep hours and previous-day strain → for Damian. Done in the Console 2026-11-28; goes into `03_eda.R` later. See [Q_and_A_Log](Q_and_A_Log.md) Q7, Q8, Q10, Q11.
- [x] **Step 3 (hand-off): RHR over time** → for Alonso. Time plot done 2026-11-28 (see Q13, Q14). *The cycles-per-month coverage chart moves into the script stage (counts are in the Q14 table).*
- **Script `R/03_eda.R` (started 2026-11-28/29):** [x] §1 Setup · [x] §2 Sample (`stopifnot` passes; break test done) · [x] §3 Histograms + skewness (1.58 / −0.32 / −0.06 reproduced; `eda_hist_*.png`, `eda_skewness.csv`) · [x] §4 Time plot + year/month means (43.1/40.6/40.9/39.4; Jul 38.4, Aug 36.9, Oct 43.8 reproduced; `eda_rhr_time.png`, `eda_rhr_by_year.csv`, `eda_rhr_by_month.csv`) · [x] §5 A/B/C comparison (P3 numbers reproduced; `eda_time_models.csv`, `eda_season_fit.png`) · [x] §6 Run fresh twice (2026-11-29: restart + 2 sources; md5 of all 4 `eda_*.csv` identical → TRUE)
- [ ] **Step 4: summary table** (n, mean, SD, median, min, max) for RHR, sleep, strain and HRV.
- [ ] **Step 5: by-group tables**: RHR and strain by `prev_day_type`.
- [ ] **Step 6: boxplot** of RHR by day type → also useful for Zakir.
- [ ] **Step 7: run the whole script fresh twice**; outputs identical.

## Step 1 details

### The code, line by line

```r
d <- readRDS("data/processed/cycles_prepared.rds"); nrow(d)
sum(is.na(d$rhr_bpm))
sum(is.na(d$prev_day_type))
s <- subset(d, !is.na(rhr_bpm) & !is.na(prev_day_type))
nrow(s)
table(s$prev_day_type)
```

| Line | What it does | Output |
|---|---|---|
| `d <- readRDS(...)` | Loads the prepared table (made by `02_prepare_cycles.R`) and stores it as `d`. `.rds` is R's own file format, so the column types (dates, numbers) are kept. | |
| `nrow(d)` | Counts the rows: every cycle in the record. | **1065** |
| `sum(is.na(d$rhr_bpm))` | `d$rhr_bpm` takes the resting-HR column. `is.na()` gives TRUE for each missing value, and `sum()` counts the TRUEs (TRUE counts as 1). So this counts cycles with **no resting HR**. | **66** |
| `sum(is.na(d$prev_day_type))` | The same count for cycles with **no verified previous cycle**, so no day type for "yesterday". | **35** |
| `s <- subset(d, !is.na(rhr_bpm) & !is.na(prev_day_type))` | Keeps only the rows where resting HR is *not* missing (`!`) **and** (`&`) the day type is *not* missing. The result is stored as `s`, the analysis sample. | |
| `nrow(s)` | Counts the rows left. | **992** |
| `table(s$prev_day_type)` | Counts how many cycles fall in each day type. | **No workout 517, Other workout 64, Volleyball 411** |

### Why 66 + 35 ≠ 73

1,065 − 992 = **73 cycles dropped**, but 66 + 35 = 101. The difference (101 − 73 = **28**) is cycles missing **both** values, which are counted once in each line. Checked in R: `sum(is.na(d$rhr_bpm) & is.na(d$prev_day_type))` = 28. So 66 + 35 − 28 = 73.

### Why values are missing

- **No resting HR (66):** no sleep was recorded at the start of the cycle, so WHOOP had nothing to measure resting HR from. 24 of these are midnight placeholder cycles with no sleep data. The device not being worn, or not being worn overnight, is a likely cause, but **we can't confirm that** from the data.
- **No previous-day type (35):** this is about *linking* to the previous cycle, not about the device:
  - 20: the cycle comes right after a **gap** in the record, so there is no "yesterday" to link to.
  - 14: the previous cycle exists, but it was **unusually long or short** (over 36 h or under 12 h), so it doesn't count as a normal "yesterday".
  - 1: the very **first** cycle in the record.

## Hand-off checklist (reviewed 2026-11-28)

| # | Needed for the hand-off | For | Status |
|---|---|---|---|
| 1 | Sample confirmed: 992 cycles, 411 / 64 / 517 | Everyone | ✅ Done |
| 2 | Shapes of RHR, sleep, strain → Pearson **and** Spearman | Damian | ✅ Found |
| 3 | RHR over time: drift + seasonal wave | Alonso | ✅ Found |
| 4 | **Time-trend decision** (A / B / C) | Alonso | ✅ Option B (2026-11-28) |
| 5 | Logged in [Decisions_Log](../Project/Decisions_Log.md) **before** Alonso runs his model | Alonso, graders | ✅ Done |
| 6 | Results reproducible: `R/03_eda.R` exists, saves the figures/tables, and reruns | Everyone, report | ✅ Done 2026-11-29 (§1–§6; two fresh runs identical) |
| 7 | [EDA](../Methods/01_EDA/EDA.md) method note updated from "planned" to the real findings | Teammates read the vault | ✅ Done 2026-11-29 |
| 8 | Hand-off message sent (Damian, Alonso; Zakir FYI) | Teammates | ❌ Not done |
| — | Boxplot of RHR by day type | Zakir (nice to have) | Later (Step 6) |

**Order to finish:** #4 + #5 (decide and log) → #6 (hand-off part of `03_eda.R`: sample, 3 histograms, time plot) → #7 → #8.

## Decisions

*(none yet)*

## Results

| Result | Value | Source |
|---|---|---|
| Analysis sample | 992 cycles | console check, 2026-11-28 (goes into `03_eda.R`) |
| Groups | Volleyball 411 / Other workout 64 / No workout 517 | same |
| Dropped | 73 (66 no RHR, 35 no previous day, 28 both) | same |
| RHR shape | median 41 bpm, middle half 39–43, range 32–64, skewness +1.58 (right-skewed); 26 cycles > 50 bpm | `hist(s$rhr_bpm)` + R check, 2026-11-28 |
| Sleep shape | median 6.7 h, mean 6.5 h, peak bin 6.5–7 h, skewness −0.32 (slight left tail); 69 nights < 4 h, 14 > 10 h | `hist(s$sleep_main_h)` + R check, 2026-11-28 |
| Strain shape | **two humps** (~4–6 and ~12–16), median 12.4, skewness −0.06; 5 zeros; pile-up at 20–21. Median by prev day type: none 7.3 / other 12.7 / volleyball 15.7 | `hist(s$prev_day_strain)` + R check, 2026-11-28 |
| RHR trend | yearly means 43.1 / 40.6 / 40.9 / 39.4 (2023–26); linear slope about −1 bpm/yr. Caution: 2024 covers Jan–Jul only | R check, 2026-11-28 |
| RHR season | monthly means low Jul 38.4 / Aug 36.9, high Sep 42.1 / Oct 43.8. Volleyball share lowest in summer, peaks Sep 69% | R check, 2026-11-28 |
| Gaps | largest 2024-07-10 → 2025-03-02 (~235 days); next 2023-07-26 → 2023-09-06 | `outputs/audit/coverage_gaps.csv` |
| Fall 2023 | 14 of 26 cycles > 50 bpm fall in Sep–Nov 2023. Flagged, cause unknown | R check, 2026-11-28 |

---

## R in 10 minutes

| Idea | What it means |
|---|---|
| **RStudio** | The program you write R in. Script top-left, Console bottom-left, plots and files on the right. |
| **Project (`.Rproj`)** | Double-click `MSE_Final_Report.Rproj` to open RStudio *in the project folder*, so paths like `data/processed/...` work. |
| **Run a line** | Put the cursor on a line and press **Ctrl+Enter**. The result shows in the Console. |
| **Run the whole script** | **Ctrl+Shift+S** (Source). |
| `x <- 5` | Store a value under a name (assignment). |
| `d$rhr_bpm` | The `rhr_bpm` column of the table `d`. |
| `nrow(d)`, `table(d$x)` | Count rows; count each category. |
| `subset(d, cond)` | Keep only the rows where `cond` is TRUE. |
| `NA` | Missing value. `is.na(x)` is TRUE where it is missing; `!` means "not". |
| `stopifnot(...)` | Stop with an error if a check is false. We use it to assert counts. |

## Check yourself

<details>
<summary>Why look at the data (EDA) before running any test?</summary>

To see its shape and problems first. Skew, outliers or a trend change which test fits and how to read it. Choosing a test after seeing the plots is good practice; choosing it after seeing p-values is not.

</details>

<details>
<summary>Why does a time trend in RHR matter for Alonso's regression?</summary>

If RHR and sleep (or strain) both drift over the years, they can look related only because they share the drift. A time term in the model separates the slow drift from day-to-day effects.

</details>
