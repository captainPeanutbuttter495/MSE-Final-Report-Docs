# Exploratory Data Analysis (EDA)

**Status: planned, not run.**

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

## Planned outputs

| Output | Variables | Why |
|---|---|---|
| Summary table: n, mean, SD, median, min, max | `rhr_bpm`, `sleep_main_h`, `prev_day_strain`, `hrv_ms` | Required summary statistics |
| Same RHR summary by `prev_day_type` | RHR x 3 groups | Sets up the ANOVA |
| Mean `prev_day_strain` by `prev_day_type` | strain x 3 groups | Shows how much day type and effort overlap |
| Time plot of RHR (and sleep) by date, with gaps visible | `start_utc` | Trends, seasons, the gaps |
| Histograms | RHR, sleep, strain | Shape, skew, outliers |
| Boxplot of RHR by day type | RHR x group | The ANOVA picture |
| Coverage chart: usable cycles per month | counts | Shows where data are dense or missing |

## R tools (planned)

```r
d <- readRDS("data/processed/cycles_prepared.rds")
s <- subset(d, !is.na(rhr_bpm) & !is.na(prev_day_type))   # the 992-cycle sample
summary(s[, c("rhr_bpm", "sleep_main_h", "prev_day_strain")])
aggregate(rhr_bpm ~ prev_day_type, data = s, FUN = function(x) c(n = length(x), mean = mean(x), sd = sd(x)))
library(ggplot2)
ggplot(s, aes(start_utc, rhr_bpm)) + geom_point(alpha = 0.4) + geom_smooth()
ggplot(s, aes(prev_day_type, rhr_bpm)) + geom_boxplot()
```

## How to read it

- A **time trend** in RHR means sleep or strain could appear related to RHR only because all three drift together. The fix is a time term in the regression.
- If volleyball days have **much higher strain**, an ANOVA difference may really be a strain effect. The regression with both predictors checks this.
- **Skew or outliers** affect Pearson correlation more than Spearman.

## Limitations to state

- One athlete, one device. Patterns describe these records only.
- Gaps mean some seasons or years are under-represented (2024 has the fewest cycles).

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
