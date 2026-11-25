# ANOVA: Resting HR by Preceding Day Type

**Status: groups fixed (2026-11-24, before any test). Analysis not run.**

---

## What question does it ask?

> Does average resting heart rate differ depending on what kind of day came before?

| Group (`prev_day_type`) | Meaning | Cycles |
|---|---|---:|
| Volleyball logged | Yesterday had at least one volleyball session (other sessions allowed) | 411 |
| Other workout, no volleyball | Yesterday had a logged workout, none of it volleyball (mostly weightlifting and generic "Activity") | 64 |
| No workout logged | Nothing logged yesterday. **Not** "rest": unlogged activity still raises strain | 517 |

## What can it answer?

- Whether at least one group's mean RHR differs from the others.
- Which pairs differ, and by how many bpm (post hoc).
- How much of RHR variation the day type explains (eta squared).

What it **cannot** answer:
- **Why** the groups differ. Volleyball days may simply be harder days. [Regression](../04_Regression/Regression.md) with strain added checks this.
- Causation, or anything about athletes in general.

---

## Hypotheses

- **H0:** mu(volleyball) = mu(other workout) = mu(no workout logged)
- **H1:** at least one mean differs

## Steps

```mermaid
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
flowchart TD
    desc["<b>1. Describe</b><br/>n, mean, SD per group, boxplot"]
    var["<b>2. Equal variances?</b><br/>Levene or Fligner test, SD ratio"]
    classic["<b>3a. Classic one-way ANOVA</b><br/>aov"]
    welch["<b>3b. Welch ANOVA</b><br/>oneway.test var.equal FALSE"]
    sig["<b>4. Omnibus significant?</b>"]
    tukey["<b>5a. Tukey HSD</b>"]
    gh["<b>5b. Games-Howell</b>"]
    stop["<b>5c. No post hoc</b><br/>report the null result and effect size"]
    eff["<b>6. Effect size and meaning</b><br/>eta squared, differences in bpm with CIs"]
    resid["<b>7. Residual checks</b><br/>Q-Q plot, autocorrelation"]

    desc --> var
    var -->|"similar"| classic
    var -->|"different"| welch
    classic --> sig
    welch --> sig
    sig -->|"yes, after classic"| tukey
    sig -->|"yes, after Welch"| gh
    sig -->|"no"| stop
    tukey --> eff
    gh --> eff
    stop --> eff
    eff --> resid

    style desc fill:#438DD5,color:#fff,stroke:#3579B8
    style var fill:#85BBF0,color:#000,stroke:#5D9FD6
    style sig fill:#85BBF0,color:#000,stroke:#5D9FD6
    style classic fill:#438DD5,color:#fff,stroke:#3579B8
    style welch fill:#438DD5,color:#fff,stroke:#3579B8
    style tukey fill:#438DD5,color:#fff,stroke:#3579B8
    style gh fill:#438DD5,color:#fff,stroke:#3579B8
    style stop fill:#438DD5,color:#fff,stroke:#3579B8
    style eff fill:#1168BD,color:#fff,stroke:#0E5CA4
    style resid fill:#1168BD,color:#fff,stroke:#0E5CA4
```

### Legend

- **Blue** = analysis steps
- **Light blue** = decision points
- **Dark blue** = what must be reported whatever the result

## Assumptions and checks

| Assumption | Check | If violated |
|---|---|---|
| Normal residuals within groups | Q-Q plot of residuals | With n of 64 to 517 per group, mild departures are fine. Note it |
| Equal variances | Levene / Fligner test, ratio of largest to smallest SD | Welch ANOVA + Games-Howell. **Likely needed:** group sizes are very unequal |
| Independence | [Serial_Dependence](../05_Serial_Dependence/Serial_Dependence.md) | Qualify p-values. Welch fixes unequal variance, **not** dependence |

## R tools (planned)

```r
s$prev_day_type <- factor(s$prev_day_type)
fligner.test(rhr_bpm ~ prev_day_type, data = s)              # base R variance check
# car::leveneTest(rhr_bpm ~ prev_day_type, data = s)         # needs install.packages("car")
fit <- aov(rhr_bpm ~ prev_day_type, data = s); summary(fit)
oneway.test(rhr_bpm ~ prev_day_type, data = s, var.equal = FALSE)   # Welch
TukeyHSD(fit)
ss <- summary(fit)[[1]][["Sum Sq"]]; eta_sq <- ss[1] / sum(ss)
qqnorm(residuals(fit)); qqline(residuals(fit))
```

## How to read the output

| Output | Meaning |
|---|---|
| F and p | Whether the group means are further apart than chance would explain |
| Tukey / Games-Howell rows | Each pair's difference in bpm, CI and adjusted p |
| eta squared | Share of RHR variation explained by day type (0.01 small, 0.06 medium, 0.14 large as rough guides) |

**Template (fill only after running):** "Mean resting HR was __ bpm after volleyball days, __ after other workouts, and __ after days with no logged workout (Welch F(__, __) = __, p = __, eta squared = __). The largest difference, __ bpm, is [small / meaningful] relative to typical night-to-night variation of __ bpm."

## Limitations to state

- "No workout logged" is not rest.
- "Other workout" mixes weightlifting, generic sessions and more; only 64 cycles.
- Day type and strain overlap, so a difference may reflect effort, not the sport.
- Repeated days of one person.

<details>
<summary>Check yourself: why not run three t-tests instead?</summary>

Three tests at 5% each raise the chance of at least one false positive to about 14%. ANOVA tests all groups at once, and the post hoc tests adjust for multiple comparisons.

</details>

<details>
<summary>Check yourself: the ANOVA is significant but eta squared = 0.01. What do you report?</summary>

That day type explains about 1% of RHR variation. The groups differ statistically, but the difference is small in practice. Give it in bpm.

</details>

<details>
<summary>Check yourself: what does Welch's ANOVA fix, and what does it not?</summary>

It fixes unequal group variances. It does not fix dependence between consecutive days.

</details>

---

## Related Notes

- [00_Methods_Overview](../00_Methods_Overview.md)
- [Regression](../04_Regression/Regression.md)
- [Decisions_Log](../../Project/Decisions_Log.md)
