# C4 Model - Level 2: Container

Zooming into the analysis pipeline: the folders and scripts in the project, and what each reads and writes.

## Diagram

```mermaid
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
flowchart TD
    team["<b>Team member</b>"]

    subgraph system["Analysis Pipeline (project folder)"]
        raw["<b>data/raw</b><br/>3 WHOOP xlsx files<br/>read-only"]
        scripts["<b>R/</b><br/>00_helpers, 01_import_audit,<br/>02_prepare_cycles"]
        analysis["<b>R/ analysis scripts</b><br/>EDA, correlation, ANOVA,<br/>regression, dependence"]
        processed["<b>data/processed</b><br/>cycles_prepared csv + rds"]
        outputs["<b>outputs/</b><br/>audit/ and tables/"]
        draft["<b>report/opening_sections.md</b><br/>checked draft text"]
        ailog["<b>AI_USE_LOG.md</b><br/>prompts, checks, corrections"]
        pdfbuild["<b>Quarto / R Markdown build</b><br/>reproducible PDF"]
    end

    gdoc["<b>Google Doc</b><br/>Team Draft"]

    team -->|"Rscript"| scripts
    scripts -->|"read_excel"| raw
    scripts -->|"write csv, rds"| processed
    scripts -->|"write logs, tables"| outputs
    analysis -.->|"readRDS"| processed
    analysis -.->|"figures, results"| outputs
    outputs -->|"numbers cited"| draft
    draft -->|"text copied after checks"| gdoc
    pdfbuild -.-> outputs
    team --> ailog

    style team fill:#08427B,color:#fff,stroke:#073B6F
    style raw fill:#85BBF0,color:#000,stroke:#5D9FD6
    style scripts fill:#438DD5,color:#fff,stroke:#3579B8
    style processed fill:#85BBF0,color:#000,stroke:#5D9FD6
    style outputs fill:#85BBF0,color:#000,stroke:#5D9FD6
    style draft fill:#438DD5,color:#fff,stroke:#3579B8
    style ailog fill:#438DD5,color:#fff,stroke:#3579B8
    style analysis fill:#999,color:#fff,stroke:#888,stroke-dasharray: 5 5
    style pdfbuild fill:#999,color:#fff,stroke:#888,stroke-dasharray: 5 5
    style gdoc fill:#999,color:#fff,stroke:#888
    style system fill:#E8E8E8,color:#333,stroke:#BBB
```

### Legend

- **Dark blue** = User
- **Blue** = scripts and documents we write
- **Light blue** = data and output folders
- **Gray** = external (Google Doc)
- **Dashed gray** = planned, not written yet

## Containers

| Container | Contents | Responsibility |
|-----------|----------|----------------|
| `data/raw` | physiological_cycles.xlsx, sleep.xlsx, workouts.xlsx, README | Unchanged WHOOP exports |
| `R/` (preparation) | `00_helpers.R`, `01_import_audit.R`, `02_prepare_cycles.R` | Audit and build the analysis table |
| `R/` (analysis, planned) | EDA, correlation, ANOVA, regression, dependence scripts | Produce the statistical results |
| `data/processed` | `cycles_prepared.csv`, `cycles_prepared.rds` | One row per cycle, 1,065 rows |
| `outputs/audit` | `audit_log.txt`, `claim_checks.csv`, `missingness_physiology.csv`, `coverage_gaps.csv`, `activity_frequencies.csv`, `prepare_log.txt` | Evidence for the data description |
| `outputs/tables` | `data_dictionary.csv`, `inclusion_counts.csv`, `link_reasons.csv`, `training_groups.csv` | Sample sizes and definitions |
| `report/` | `opening_sections.md` | Checked source text for the Doc |
| `AI_USE_LOG.md` | Work log table | AI section of the report |

---

## Related Notes

- [02-SystemContext](02-SystemContext.md)
- [04-Component-Pipeline](04-Component-Pipeline.md)
- [05-Component-Analysis](05-Component-Analysis.md)
