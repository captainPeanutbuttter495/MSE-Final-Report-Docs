# Multiple Linear Regression

**Status: planned, not run. Time terms decided 2026-11-28 (before fitting): linear trend + calendar month. See [P3_Time_Trend_Decision](../../Matthew_Work/P3_Time_Trend_Decision.md).**

---

## What question does it ask?

> Holding the other predictor fixed, how much does each of sleep and preceding strain shift resting heart rate, and how much of RHR's variation do they explain together?

## Models

**Main model (meets the two-predictor requirement):**

```
rhr_bpm = b0 + b1 * sleep_main_h + b2 * prev_day_strain + b3 * time_years + [11 month terms] + error
```

`time_years` captures the slow drift (about −1 bpm/year in the EDA); the month terms capture the yearly pattern (low July–August, high September–October). **Sensitivity model:** the same model without month; report both.

**Extension (links back to the ANOVA):**

```
rhr_bpm = b0 + b1 * sleep_main_h + b2 * prev_day_strain + b3 * time_years + [month terms]
        + b4 * [volleyball vs none] + b5 * [other workout vs none] + error
```

Day type enters as two 0/1 dummy variables, with "No workout logged" as the baseline. Sample: **992 cycles**, the same as the ANOVA.

## What can it answer?

- b1: change in RHR (bpm) per extra hour of sleep, **with strain held fixed**.
- b2: change in RHR per extra strain point, with sleep held fixed.
- R squared / adjusted R squared: how much of RHR's variation the model explains.
- From the extension: **does the kind of day matter beyond how hard it was?** If the volleyball dummy shrinks toward 0 once strain is in, the ANOVA difference was about effort, not the sport.

What it **cannot** answer: causation, or what would happen if the athlete changed their sleep.

---

## Hypotheses

For each coefficient, separately:

- **H0:** bj = 0 (no association with RHR, holding the other terms fixed)
- **H1:** bj is not 0

Overall F test: H0 says all slopes are 0.

## Assumptions and checks

| Assumption | Check | If violated |
|---|---|---|
| Linearity | Residuals vs fitted, residuals vs each predictor | Consider a transformation or a curve term, and say so |
| Constant variance | Residuals vs fitted (no funnel) | Robust (sandwich) standard errors |
| Normal residuals | Q-Q plot | Large n makes this mild; note it |
| Independence | Durbin-Watson, ACF of residuals, see [Serial_Dependence](../05_Serial_Dependence/Serial_Dependence.md) | GLS with AR(1) errors as a sensitivity model |
| No strong multicollinearity | VIF (worry above about 5) | Explain the overlap; do not drop predictors to chase significance |
| No single cycle driving the fit | Cook's distance, leverage | Report with and without, never silently delete |

## R tools (planned)

```r
s$time_years <- as.numeric(difftime(s$start_utc, min(s$start_utc), units = "days")) / 365.25
s$month <- factor(format(s$start_local, "%m"))   # local calendar month, January = reference
m1 <- lm(rhr_bpm ~ sleep_main_h + prev_day_strain + time_years + month, data = s)
m1_nomonth <- update(m1, . ~ . - month)          # sensitivity check
summary(m1)        # coefficients, t tests, R2, adjusted R2, overall F
confint(m1)        # 95% CIs
par(mfrow = c(2, 2)); plot(m1)    # diagnostics
cooks.distance(m1)
# car::vif(m1)                    # needs install.packages("car")
m2 <- update(m1, . ~ . + relevel(factor(prev_day_type), ref = "No workout logged"))
anova(m1, m2)      # does day type add anything?
```

## How to read the output

| Output | Meaning |
|---|---|
| Estimate | bpm change per unit, others held fixed |
| Std. Error, t, p | Precision and test of bj = 0 (assumes independent errors) |
| CI | Plausible range for the effect in bpm |
| R squared | Share of RHR variation explained |
| Adjusted R squared | Same, penalised for extra terms. Use it to compare m1 and m2 |
| `anova(m1, m2)` | Whether day type explains extra variation |

**Template (fill only after running):** "Holding preceding strain and the time trend fixed, each extra hour of main sleep was associated with a __ bpm [lower / higher] resting HR (95% CI __ to __). Each extra strain point was associated with __ bpm (95% CI __ to __). The model explained __% of the variation (adjusted R squared __)."

## Limitations to state

- R squared will probably be modest, because RHR depends on many unmeasured things (illness, stress, travel, alcohol, heat).
- Association, not causation.
- Device-defined strain; definition to verify.

<details>
<summary>Check yourself: the correlation of sleep with RHR and the sleep coefficient in the regression differ. Why?</summary>

The correlation ignores strain. The regression holds strain fixed. If sleep and strain are related, part of the raw association belongs to strain.

</details>

<details>
<summary>Check yourself: why use adjusted R squared to compare models?</summary>

R squared never goes down when you add a predictor, even a useless one. Adjusted R squared only rises if the new term explains more than chance.

</details>

<details>
<summary>Check yourself: what is the intercept here?</summary>

Predicted RHR at 0 sleep, 0 strain and time 0. It is not meaningful in itself (nobody sleeps 0 hours). It just anchors the line.

</details>

---

## Related Notes

- [00_Methods_Overview](../00_Methods_Overview.md)
- [Correlation](../02_Correlation/Correlation.md)
- [ANOVA](../03_ANOVA/ANOVA.md)
- [Serial_Dependence](../05_Serial_Dependence/Serial_Dependence.md)
