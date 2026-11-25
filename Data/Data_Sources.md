# Data Sources

Three spreadsheets exported from the **WHOOP app** (device confirmed by the team, 2026-11-24). Unchanged copies live in `data/raw/`. Counts come from `outputs/audit/audit_log.txt`.

---

## The three files

| File | Rows x columns | One row is | Used for |
|---|---|---|---|
| `physiological_cycles.xlsx` | 1,065 x 26 | One WHOOP cycle | **Main table.** RHR (outcome), HRV, main sleep hours, Day Strain |
| `sleep.xlsx` | 1,116 x 18 | One sleep episode (999 main, 117 naps) | Cross-check of the main sleep values (all 999 match). Naps kept separate |
| `workouts.xlsx` | 806 x 17 | One logged workout session | Builds the **day type** for the ANOVA |

```mermaid
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
flowchart LR
    whoop["<b>WHOOP wearable + app</b><br/>records heart rate, sleep,<br/>logged workouts"]
    phys["<b>physiological_cycles.xlsx</b><br/>1,065 cycles"]
    sleep["<b>sleep.xlsx</b><br/>999 main sleeps + 117 naps"]
    wk["<b>workouts.xlsx</b><br/>806 sessions in 498 cycles"]
    table["<b>cycles_prepared</b><br/>one row per cycle"]

    whoop --> phys
    whoop --> sleep
    whoop --> wk
    phys -->|"outcome + predictors"| table
    sleep -->|"check only, naps summarised"| table
    wk -->|"summarised to one row per cycle,<br/>then day type"| table

    style whoop fill:#999,color:#fff,stroke:#888
    style phys fill:#438DD5,color:#fff,stroke:#3579B8
    style sleep fill:#85BBF0,color:#000,stroke:#5D9FD6
    style wk fill:#438DD5,color:#fff,stroke:#3579B8
    style table fill:#1168BD,color:#fff,stroke:#0E5CA4
```

### Legend

- **Gray** = external source (WHOOP)
- **Blue** = files that feed the analysis directly
- **Light blue** = file used only as a check
- **Dark blue** = the prepared analysis table

---

## Coverage

- Cycle starts: **2023-01-09 to 2026-11-11**. The last cycle was still in progress at export.
- **Not continuous:** 20 gaps, 17.7 hours to about 235 days (median 48.7 hours). See `outputs/audit/coverage_gaps.csv`.
- Six UTC offsets: UTC-07:00 (494 cycles), UTC-08:00 (292), UTC-05:00 (218), UTC-06:00 (25), UTC-10:00 (19), UTC-04:00 (17).

| Year | Cycles | Regression-ready |
|---|---:|---:|
| 2023 | 292 | 260 |
| 2024 | 164 | 149 |
| 2025 | 299 | 283 |
| 2026 | 310 | 300 |

## Logged activities

| Activity | Sessions |
|---|---:|
| Volleyball | 584 |
| Weightlifting | 121 |
| "Activity" (generic, 2023-03 to 2023-09) | 33 |
| Functional Fitness | 18 |
| Sprint Training | 8 |
| 18 others (cycling, hiking, running, ...) | 1 to 5 each |

**No soccer sessions were logged.** Some generic "Activity" sessions might be soccer, but that is unconfirmed. Unlogged activity still raises Day Strain (to verify in WHOOP docs).

## Still unconfirmed

- Participant identity and count (assumed one athlete)
- WHOOP hardware generation and any device changes
- Collection protocol, and the reason for the gaps
- WHOOP's exact definitions of Strain, HRV and Recovery (verify in WHOOP documentation before citing)

---

## Related Notes

- [Preparation_Pipeline](Preparation_Pipeline.md)
- [Variables](Variables.md)
- [Decisions_Log](../Project/Decisions_Log.md)
