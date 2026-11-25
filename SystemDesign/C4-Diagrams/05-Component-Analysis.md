# C4 Model - Level 3b: Component - Analysis Scripts (planned)

The analysis scripts that will produce the statistical results. **None of these exist yet.** Script names are suggestions.

## Diagram

```mermaid
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
flowchart TD
    rds["<b>cycles_prepared.rds</b><br/>1,065 cycles"]
    sample["<b>Analysis sample</b><br/>992 cycles with RHR, sleep,<br/>prev strain, prev day type"]

    eda["<b>03_eda.R</b><br/>summaries, time plots,<br/>boxplots, coverage"]
    cor["<b>04_correlation.R</b><br/>cor.test Pearson + Spearman,<br/>scatterplots"]
    anova["<b>05_anova.R</b><br/>variance check, aov or Welch,<br/>Tukey or Games-Howell, eta sq"]
    reg["<b>06_regression.R</b><br/>lm sleep + strain + time,<br/>diagnostics, VIF, Cook"]
    dep["<b>07_dependence.R</b><br/>ACF, Durbin-Watson,<br/>gls with AR1"]
    out["<b>outputs/figures + tables</b><br/>for the report"]

    rds --> sample
    sample -.-> eda
    sample -.-> cor
    sample -.-> anova
    sample -.-> reg
    reg -.-> dep
    anova -.-> dep
    eda -.-> out
    cor -.-> out
    anova -.-> out
    reg -.-> out
    dep -.-> out

    style rds fill:#85BBF0,color:#000,stroke:#5D9FD6
    style sample fill:#438DD5,color:#fff,stroke:#3579B8
    style eda fill:#999,color:#fff,stroke:#888,stroke-dasharray: 5 5
    style cor fill:#999,color:#fff,stroke:#888,stroke-dasharray: 5 5
    style anova fill:#999,color:#fff,stroke:#888,stroke-dasharray: 5 5
    style reg fill:#999,color:#fff,stroke:#888,stroke-dasharray: 5 5
    style dep fill:#999,color:#fff,stroke:#888,stroke-dasharray: 5 5
    style out fill:#999,color:#fff,stroke:#888,stroke-dasharray: 5 5
```

### Legend

- **Light blue** = existing prepared data
- **Blue** = the shared 992-cycle sample (defined, counts verified)
- **Dashed gray** = planned scripts and outputs

## Components

| Script | Method note | Packages |
|--------|-------------|----------|
| `03_eda.R` | [EDA](../../Methods/01_EDA/EDA.md) | base R, ggplot2 |
| `04_correlation.R` | [Correlation](../../Methods/02_Correlation/Correlation.md) | base R (`cor.test`), ggplot2 |
| `05_anova.R` | [ANOVA](../../Methods/03_ANOVA/ANOVA.md) | base R (`aov`, `oneway.test`, `TukeyHSD`, `fligner.test`), optionally `car` |
| `06_regression.R` | [Regression](../../Methods/04_Regression/Regression.md) | base R (`lm`, `confint`), optionally `car` for VIF |
| `07_dependence.R` | [Serial_Dependence](../../Methods/05_Serial_Dependence/Serial_Dependence.md) | `nlme` (installed), optionally `lmtest` |

Every script should read the same prepared file, use the same 992-cycle sample unless a note says otherwise, and write its tables and figures to `outputs/`.

---

## Related Notes

- [03-Container](03-Container.md)
- [00_Methods_Overview](../../Methods/00_Methods_Overview.md)
