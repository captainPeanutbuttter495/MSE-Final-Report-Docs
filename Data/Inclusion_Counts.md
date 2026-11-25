# Inclusion Counts

How many cycles each planned analysis can use. These are **complete cases**: cycles with every variable that analysis needs. Source: `outputs/tables/inclusion_counts.csv`. They are counts only; no test has been run.

---

## From 1,065 cycles to the analysis samples

```mermaid
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
flowchart TD
    all["<b>All cycles</b><br/>1,065"]
    rhr["<b>Have resting HR + main sleep</b><br/>999"]
    nolink["<b>No RHR or sleep</b><br/>66 cycles, incl. 24 midnight placeholders"]
    linked["<b>Also have a verified preceding cycle</b><br/>with strain and day type: 992"]
    unlinked["<b>No verified yesterday</b><br/>7 cycles after a gap, a long cycle,<br/>or missing strain"]

    all --> rhr
    all --> nolink
    rhr --> linked
    rhr --> unlinked

    style all fill:#1168BD,color:#fff,stroke:#0E5CA4
    style rhr fill:#438DD5,color:#fff,stroke:#3579B8
    style linked fill:#438DD5,color:#fff,stroke:#3579B8
    style nolink fill:#999,color:#fff,stroke:#888
    style unlinked fill:#999,color:#fff,stroke:#888
```

### Legend

- **Dark blue** = full record
- **Blue** = cycles that enter analyses
- **Gray** = cycles left out of a given analysis (still in the table, flagged)

---

## Samples per analysis

| Planned analysis | Needs | Cycles |
|---|---|---:|
| Correlation: sleep vs RHR | `rhr_bpm`, `sleep_main_h` | 999 |
| Correlation: preceding strain vs RHR | `rhr_bpm`, `prev_day_strain` | 992 |
| Regression: RHR ~ sleep + preceding strain | all three | 992 |
| ANOVA: RHR by preceding day type | `rhr_bpm`, `prev_day_type` | 992 |
| Secondary: HRV ~ sleep + preceding strain | `hrv_ms`, ... | 992 |

ANOVA groups: **Volleyball logged 411, Other workout no volleyball 64, No workout logged 517.**

The regression and the ANOVA use the **same 992 cycles**, so their results can be compared directly.

## Why not one month?

The best single month has 32 usable cycles, and no month has at least 5 cycles in each group of the original Option A. See [Decisions_Log](../Project/Decisions_Log.md).

<details>
<summary>Check yourself: why did the earlier Python check say 948, but R says 992?</summary>

The Python check compared local clock times, so the links broke at the 60 timezone changes. Absolute-time linking recovers those, and 49 of the 992 cycles depend on them.

</details>

---

## Related Notes

- [Preparation_Pipeline](Preparation_Pipeline.md)
- [00_Methods_Overview](../Methods/00_Methods_Overview.md)
