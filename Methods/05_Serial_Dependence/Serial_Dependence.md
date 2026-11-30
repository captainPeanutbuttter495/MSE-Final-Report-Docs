# Serial Dependence (Repeated Days)

**Status: planned, not run.** This is the check that every other method's p-values depend on.

---

## What question does it ask?

> Are consecutive cycles similar enough that ordinary tests, which assume independent observations, overstate the evidence?

## Why it matters here

The 992 cycles are **one person measured day after day**, not 992 different people. Today's RHR is probably close to yesterday's. Ordinary correlation, ANOVA and regression tests treat each cycle as new, independent information. If the cycles are correlated, the standard errors are too small and the p-values too optimistic.

```mermaid
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
flowchart LR
    fit["<b>Fit ordinary model</b><br/>lm or aov"]
    check["<b>Check residuals</b><br/>ACF plot, Durbin-Watson"]
    ok["<b>Little autocorrelation</b><br/>report ordinary results"]
    dep["<b>Clear autocorrelation</b>"]
    gls["<b>Time-aware sensitivity model</b><br/>nlme gls with AR1 errors"]
    both["<b>Report both</b><br/>and qualify the ordinary p-values"]

    fit --> check
    check --> ok
    check --> dep
    dep --> gls --> both

    style fit fill:#438DD5,color:#fff,stroke:#3579B8
    style check fill:#85BBF0,color:#000,stroke:#5D9FD6
    style ok fill:#438DD5,color:#fff,stroke:#3579B8
    style dep fill:#C94C4C,color:#fff,stroke:#8D3535
    style gls fill:#438DD5,color:#fff,stroke:#3579B8
    style both fill:#1168BD,color:#fff,stroke:#0E5CA4
```

### Legend

- **Blue** = steps
- **Light blue** = the diagnostic check
- **Red** = the problem path
- **Dark blue** = what gets reported

---

## Checks (planned)

| Check | Tool | Reads as |
|---|---|---|
| ACF of residuals, in time order | `acf(residuals(m1))` | Bars beyond the dashed bands at lag 1, 2, ... mean dependence |
| Durbin-Watson | `lmtest::dwtest(m1)` (install `lmtest`) | About 2 = none. Well below 2 = positive autocorrelation |
| Residuals vs time plot | `plot(s$start_utc, residuals(m1))` | Runs of same-sign residuals |

**Gaps matter:** across a 235-day gap, "lag 1" is not yesterday. Check within the long unbroken stretches, or use the actual time order.

## Time-aware sensitivity model

```r
library(nlme)   # already installed
s <- s[order(s$start_utc), ]
s$idx <- seq_len(nrow(s))
g1 <- gls(rhr_bpm ~ sleep_main_h + prev_day_strain + time_years + month,   # same terms as m1 (decision P3)
          data = s, correlation = corAR1(form = ~ idx))
summary(g1); intervals(g1)
```

Compare the coefficients and CIs with `lm`. If the estimates are similar but the CIs are wider, the conclusions hold, but the evidence is weaker than the ordinary p-values suggested. The same applies to the ANOVA (`gls(rhr_bpm ~ prev_day_type, ...)`).

## How to write about it

**Template (fill only after running):** "Residuals showed [little / clear] autocorrelation (lag-1 r = __, Durbin-Watson = __). A model allowing for correlated errors gave [similar / different] estimates with [similar / wider] intervals, so the ordinary p-values should be read as [reliable / optimistic]."

<details>
<summary>Check yourself: why is this not solved by having almost 1,000 cycles?</summary>

More cycles from the same person do not add as much independent information as more people would. Dependence means the effective sample size is smaller than 992.

</details>

<details>
<summary>Check yourself: does Welch ANOVA fix this?</summary>

No. Welch only handles unequal variances between groups.

</details>

---

## Related Notes

- [Regression](../04_Regression/Regression.md)
- [ANOVA](../03_ANOVA/ANOVA.md)
- [Correlation](../02_Correlation/Correlation.md)
