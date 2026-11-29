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

- [ ] **Step 0: R setup.** Open the project in RStudio and run one line. *(See "R in 10 minutes" below.)*
- [ ] **Step 1 (hand-off): load and check the sample.** Read `cycles_prepared.rds`, keep cycles with `rhr_bpm` and `prev_day_type`, and check that n = 992 with groups 411 / 64 / 517.
- [ ] **Step 2 (hand-off): histograms + skewness** of RHR, sleep hours and previous-day strain → for Damian.
- [ ] **Step 3 (hand-off): RHR over time** (time plot with gaps visible) + cycles-per-month coverage → for Alonso.
- [ ] **Step 4: summary table** (n, mean, SD, median, min, max) for RHR, sleep, strain and HRV.
- [ ] **Step 5: by-group tables**: RHR and strain by `prev_day_type`.
- [ ] **Step 6: boxplot** of RHR by day type → also useful for Zakir.
- [ ] **Step 7: run the whole script fresh twice**; outputs identical.

## Decisions

*(none yet)*

## Results

*(filled only from script output, with the source file)*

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
