# Glossary

Plain-language definitions of every term used in the project. Statistical terms first, then data terms.

---

## Statistics

| Term | Meaning |
|---|---|
| **Outcome** (response, dependent variable) | What we try to explain. Here: resting heart rate |
| **Predictor** (explanatory variable) | What we use to explain the outcome. Here: sleep hours, preceding strain, day type |
| **Null hypothesis (H0)** | The "nothing is going on" claim, for example "the correlation is zero" |
| **p-value** | If H0 were true, the chance of data at least this extreme. Small means the data are hard to explain under H0. It is **not** the chance H0 is true |
| **Statistical significance** | p below a cutoff chosen in advance, usually 0.05 |
| **Practical significance** | Whether the size of the effect matters in real life. With about 1,000 cycles, tiny effects can be "significant" |
| **Effect size** | How big the relationship is: r, eta squared, a coefficient in bpm |
| **Confidence interval (CI)** | A range of plausible values for an effect. A 95% CI from a method that captures the true value 95% of the time |
| **Pearson r** | Strength of a straight-line relationship, from -1 to 1 |
| **Spearman rho** | The same idea using ranks. Robust to outliers and curves |
| **ANOVA** | Tests whether 3+ group means are all equal |
| **Welch's ANOVA** | ANOVA that does not assume equal group variances |
| **Post hoc test** (Tukey, Games-Howell) | After a significant ANOVA, finds which pairs of groups differ |
| **Eta squared** | Share of outcome variation explained by the groups |
| **Multiple regression** | Predicts the outcome from 2+ predictors at once |
| **Coefficient** | Change in the outcome for one unit of a predictor, holding the others fixed |
| **R squared** | Share of outcome variation the model explains |
| **Adjusted R squared** | R squared penalised for the number of predictors |
| **Residual** | Observed minus predicted value |
| **VIF** | Variance inflation factor. Checks whether predictors overlap too much (multicollinearity) |
| **Cook's distance** | Flags single observations that change the fit a lot |
| **Autocorrelation** | Consecutive observations being similar. Breaks the independence assumption |
| **Confounding** | A third factor that drives both predictor and outcome |

## Data

| Term | Meaning |
|---|---|
| **WHOOP** | The wearable and app the data came from (confirmed by the team) |
| **Cycle** | WHOOP's "day". Starts at sleep onset and runs to the next sleep, median 24.0 h |
| **Day Strain** | WHOOP's daily load score, unitless. Scale and definition **to verify** in WHOOP docs |
| **Resting heart rate (RHR)** | Heart rate at rest during sleep, in bpm |
| **HRV** | Heart rate variability in ms. Exact statistic **to verify** in WHOOP docs |
| **Recovery score** | WHOOP composite score. Not used as an outcome (circular) |
| **Main sleep** | The cycle's primary sleep (`Nap = FALSE`) |
| **Linked cycle** | A cycle whose preceding cycle ends exactly where it starts, so "yesterday" is known |
| **Gap** | Missing time between cycles (20 gaps, 17.7 h to about 235 days) |
| **Complete case** | A cycle with every variable a given analysis needs |
| **Day type** | Volleyball logged / Other workout, no volleyball / No workout logged |
| **UTC offset** | Time zone shift such as UTC-08:00. Six occur in the data |

---

## Related Notes

- [Research_Question](Research_Question.md)
- [00_Methods_Overview](../Methods/00_Methods_Overview.md)
