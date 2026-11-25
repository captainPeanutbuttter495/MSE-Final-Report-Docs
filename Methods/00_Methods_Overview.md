# Methods Overview

Every method uses the **same outcome**, resting heart rate (RHR), and asks the research question from a different angle. Each method has its own folder with a note covering the question it asks, what it can answer, hypotheses, assumptions, R code and interpretation.

**Status: none of these analyses has been run yet.**

---

## How the methods fit together

```mermaid
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
flowchart TD
    q["<b>Research question</b><br/>How are sleep and training load<br/>associated with next resting HR?"]

    eda["<b>01 EDA</b><br/>What do the data look like?<br/>Distributions, trends, groups"]
    cor["<b>02 Correlation</b><br/>Is each predictor alone<br/>linked to RHR?"]
    anova["<b>03 ANOVA</b><br/>Does the kind of day before<br/>shift average RHR?"]
    reg["<b>04 Regression</b><br/>Together, how much does each<br/>predictor matter?"]
    dep["<b>05 Serial dependence</b><br/>Are consecutive days independent?<br/>Can we trust the p-values?"]
    report["<b>Results and discussion</b><br/>Plain language, practical vs<br/>statistical significance"]

    q --> eda
    eda --> cor
    eda --> anova
    cor --> reg
    anova -->|"day type as an optional<br/>extra predictor"| reg
    reg --> dep
    cor -.-> dep
    anova -.-> dep
    dep --> report

    style q fill:#1168BD,color:#fff,stroke:#0E5CA4
    style eda fill:#438DD5,color:#fff,stroke:#3579B8
    style cor fill:#438DD5,color:#fff,stroke:#3579B8
    style anova fill:#438DD5,color:#fff,stroke:#3579B8
    style reg fill:#438DD5,color:#fff,stroke:#3579B8
    style dep fill:#85BBF0,color:#000,stroke:#5D9FD6
    style report fill:#08427B,color:#fff,stroke:#073B6F
```

### Legend

- **Dark blue (top)** = the research question
- **Blue** = the required methods
- **Light blue** = the cross-cutting check every method depends on
- **Navy (bottom)** = what the team writes and presents
- Dashed arrows = the check also applies to these methods

---

## One-line summary of each method

| Method | Question it asks | Predictor(s) | Sample | Answer looks like |
|---|---|---|---:|---|
| [EDA](01_EDA/EDA.md) | What do RHR, sleep and strain look like, over time and by group? | all | 992 to 1,065 | Tables and plots, no p-values |
| [Correlation](02_Correlation/Correlation.md) | Is more sleep linked to lower RHR? Is a harder previous day linked to higher RHR? | one at a time | 999 / 992 | r with CI, scatterplot |
| [ANOVA](03_ANOVA/ANOVA.md) | Does mean RHR differ by preceding day type? | `prev_day_type` | 992 | F test, eta squared, pairwise differences in bpm |
| [Regression](04_Regression/Regression.md) | Holding the other fixed, how much does each predictor shift RHR? | sleep + prior strain (+ trend, + day type) | 992 | Coefficients in bpm with CIs, R2, adjusted R2 |
| [Serial_Dependence](05_Serial_Dependence/Serial_Dependence.md) | Are consecutive cycles too similar for ordinary tests? | residuals | 992 | ACF plot, Durbin-Watson, adjusted model |

## Why three methods and not one

- **Correlation** is the simplest view, but it looks at one predictor at a time and cannot separate sleep from strain.
- **ANOVA** compares groups, which is natural for categories like day type, but it says nothing about sleep.
- **Regression** combines predictors and separates their effects. Adding day type answers whether the kind of day matters **beyond** how hard it was.

## Order of work

1. EDA (find problems early)
2. Correlation
3. ANOVA
4. Regression
5. Serial dependence checks on each, then interpretation

---

## Related Notes

- [Research_Question](../Project/Research_Question.md)
- [Inclusion_Counts](../Data/Inclusion_Counts.md)
- [Glossary](../Project/Glossary.md)
