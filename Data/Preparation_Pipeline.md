# Preparation Pipeline

What `R/00_helpers.R`, `R/01_import_audit.R` and `R/02_prepare_cycles.R` do, and **why** each step exists. Run from the project root:I 

```
Rscript R/01_import_audit.R
Rscript R/02_prepare_cycles.R
```

Packages: `readxl`, `dplyr`, `tidyr`, `readr` (`ggplot2` is installed for later). R 4.6.1.

---

## Pipeline at a glance

```mermaid
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
flowchart TD
    raw["<b>data/raw</b><br/>3 WHOOP xlsx files<br/>never modified"]
    audit["<b>01_import_audit.R</b><br/>38 checks vs earlier counts,<br/>missingness, time audit"]
    prep["<b>02_prepare_cycles.R</b><br/>one row per cycle, links,<br/>flags, day type"]
    aout["<b>outputs/audit</b><br/>audit_log.txt, claim_checks.csv,<br/>missingness, gaps, activities"]
    pdata["<b>data/processed</b><br/>cycles_prepared.csv + .rds"]
    tabs["<b>outputs/tables</b><br/>data_dictionary, inclusion_counts,<br/>link_reasons, training_groups"]

    raw --> audit --> aout
    raw --> prep
    prep --> pdata
    prep --> tabs

    style raw fill:#999,color:#fff,stroke:#888
    style audit fill:#438DD5,color:#fff,stroke:#3579B8
    style prep fill:#438DD5,color:#fff,stroke:#3579B8
    style aout fill:#85BBF0,color:#000,stroke:#5D9FD6
    style pdata fill:#85BBF0,color:#000,stroke:#5D9FD6
    style tabs fill:#85BBF0,color:#000,stroke:#5D9FD6
```

### Legend

- **Gray** = raw inputs (read-only)
- **Blue** = R scripts
- **Light blue** = outputs

---

## Step 1: Audit (`01_import_audit.R`)

Re-checks, in R, every count from the earlier Python inspection and prints MATCH or DIFF. **Result: 38 of 38 MATCH.**

| Check | Result |
|---|---|
| Rows / columns of each file | 1,065x26, 1,116x18, 806x17 |
| Exact duplicate rows | 0 in every file |
| Every sleep and workout row matches a physiology cycle | Yes |
| Main sleep durations equal physiology values | 999 of 999 |
| Missing RHR / HRV / sleep / recovery | 66 each (the same cycles) |
| Raw files unchanged (MD5 before = after) | Yes |

## Step 2: Prepare (`02_prepare_cycles.R`)

1. **Time.** Convert each local time to absolute time with that cycle's own offset. *Why:* at 60 offset changes, the previous end and next start are written in different zones. 55 of 60 line up only after conversion; the other 5 are real gaps.
2. **Workouts to one row per cycle**, before joining. *Why:* joining sessions directly would duplicate cycles and inflate the sample.
3. **Sleep.** Main sleep in hours. Naps summarised separately. *Why:* a nap is not the sleep before the RHR measurement.
4. **Day type.** Volleyball logged / Other workout, no volleyball / No workout logged. *Why:* see [Decisions_Log](../Project/Decisions_Log.md).
5. **Preceding-cycle link.** Copy yesterday's strain and day type only if yesterday ends within 60 s of today's start and was not over 36 h, under 12 h, or unfinished. *Why:* a simple row shift would treat a cycle after a 235-day gap as "yesterday".
6. **Flags, never drops.**

| Link outcome | Cycles |
|---|---:|
| Linked | 1,030 |
| After a gap | 20 |
| After a flagged long cycle | 14 |
| First record | 1 |

| Flag | Cycles | Meaning |
|---|---:|---|
| `flag_long_cycle` | 14 | Over 36 h, probably merged days |
| `flag_midnight_start` | 24 | Starts at 00:00, no sleep or RHR, placeholder-like |
| `flag_sleep_onset_mismatch` | 1 | 2023-02-09 sleep row written in the previous offset |
| `flag_in_progress` | 1 | Last cycle, no end time |

## Reproducibility

Two fresh runs gave byte-identical outputs. The raw files' MD5 checksums never changed.

<details>
<summary>Check yourself: why not just sort by date and use the previous row's strain?</summary>

Because there are 20 gaps. After a gap, the previous row can be days or months earlier, so it is not "yesterday". The script links only when the boundaries meet.

</details>

<details>
<summary>Check yourself: why does the timezone matter for linking?</summary>

When the athlete travels, one cycle's end is written in the old zone and the next start in the new zone. Comparing the local clock times would show a fake gap or overlap of several hours. Converting both to absolute time shows they meet.

</details>

---

## Related Notes

- [Data_Sources](Data_Sources.md)
- [Variables](Variables.md)
- [Inclusion_Counts](Inclusion_Counts.md)
- [04-Component-Pipeline](../SystemDesign/C4-Diagrams/04-Component-Pipeline.md)
