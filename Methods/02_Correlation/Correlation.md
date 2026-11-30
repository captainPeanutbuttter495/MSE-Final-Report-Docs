# Correlation

**Status: planned, not run.**

---

## What question does it ask?

> Is each predictor, on its own, linked to resting heart rate, and how strongly?

Two planned pairs:

| Pair | Sample | Expected direction to test (not assumed) |
|---|---:|---|
| Main sleep hours vs RHR (same cycle, the sleep happens first) | 999 | Does more sleep go with lower RHR? |
| Preceding-cycle Day Strain vs RHR | 992 | Does a harder previous day go with higher RHR? |

Optional: HRV vs the same predictors.

## What can it answer?

- **Direction**: positive or negative.
- **Strength**: r from -1 to 1. r squared is the share of variation in common.
- Whether the association is distinguishable from zero.

What it **cannot** answer:
- Causation.
- The effect of one predictor **holding the other fixed**. That is [Regression](../04_Regression/Regression.md).
- Curved relationships (Pearson only measures straight-line strength).

---

## Hypotheses

- **H0:** rho = 0 (no linear association in the population of cycles)
- **H1:** rho is not 0 (two-sided)

## Assumptions and checks

| Assumption | Check | If violated |
|---|---|---|
| Roughly linear relationship | Scatterplot with a smooth line | Report Spearman, or describe the curve |
| No extreme outliers driving r | Scatterplot | Report Spearman as well; never delete points to change r |
| Independent observations | [Serial_Dependence](../05_Serial_Dependence/Serial_Dependence.md) | Treat the p-value as optimistic, use a time-aware check |

## R tools (planned)

```r
cor.test(s$sleep_main_h, s$rhr_bpm, method = "pearson")    # r, 95% CI, p
cor.test(s$sleep_main_h, s$rhr_bpm, method = "spearman")   # robust check
cor.test(s$prev_day_strain, s$rhr_bpm, method = "pearson")
ggplot(s, aes(sleep_main_h, rhr_bpm, colour = prev_day_type)) +
  geom_point(alpha = 0.4) + geom_smooth(method = "lm")
```

## How to read the output

| Output | Meaning |
|---|---|
| `estimate` (r) | Strength and direction |
| `conf.int` | Plausible range for r. If it excludes 0, the result is significant at 5% |
| `p-value` | Evidence against rho = 0, assuming independence |
| r squared | Share of RHR variation shared with the predictor |

Rough guide for |r|: 0.1 small, 0.3 moderate, 0.5 large. **But** with about 1,000 cycles, even r = 0.1 can be significant. Say what it means in bpm: the regression slope gives that.

**Example sentence template (fill only after running):** "Cycles with more main sleep had [lower / higher] resting heart rate (r = __, 95% CI __ to __, n = 992). The association is [weak / moderate], sleep accounting for about __% of the variation."

## Limitations to state

- Association only. Sleep and RHR could both respond to something else (illness, travel, stress).
- Repeated measures of one person, so the p-value may be too small.

<details>
<summary>Check yourself: r = -0.15 with p < 0.001. Is that a strong finding?</summary>

It is statistically significant but weak: sleep shares about 2% of RHR's variation. Report it as a weak association and translate it into bpm with the regression slope.

</details>

<details>
<summary>Check yourself: why is the sleep-vs-RHR pair same-cycle, but strain-vs-RHR previous-cycle?</summary>

The cycle's sleep happens before the RHR is measured, so same-cycle sleep comes first. The cycle's strain happens after, so only the previous cycle's strain comes before the RHR.

</details>

---

## Related Notes

- [00_Methods_Overview](../00_Methods_Overview.md)
- [Regression](../04_Regression/Regression.md)
- [Serial_Dependence](../05_Serial_Dependence/Serial_Dependence.md)
