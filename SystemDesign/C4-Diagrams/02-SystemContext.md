# C4 Model - Level 1: System Context

The analysis pipeline and its direct relationships with people and external systems.

## Diagram

```mermaid
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
flowchart TD
    team["<b>Team member</b><br/>Runs scripts, reviews output,<br/>writes the report"]

    pipeline["<b>Analysis Pipeline</b><br/>R 4.6.1 scripts that audit, prepare<br/>and analyse the WHOOP records"]

    whoop["<b>WHOOP exports</b><br/>physiological_cycles, sleep,<br/>workouts xlsx"]
    gdoc["<b>Google Docs</b><br/>Team report draft"]
    cran["<b>CRAN</b><br/>readxl, dplyr, tidyr,<br/>readr, ggplot2"]
    ai["<b>AI assistants</b><br/>ChatGPT, Claude Code"]

    team -->|"Rscript R/0x_*.R"| pipeline
    whoop -->|"read-only input"| pipeline
    cran -->|"packages"| pipeline
    pipeline -->|"tables, counts, logs"| team
    team -->|"writes checked numbers"| gdoc
    ai -->|"suggests code and text,<br/>team verifies"| team

    style team fill:#08427B,color:#fff,stroke:#073B6F
    style pipeline fill:#1168BD,color:#fff,stroke:#0E5CA4
    style whoop fill:#999,color:#fff,stroke:#888
    style gdoc fill:#999,color:#fff,stroke:#888
    style cran fill:#999,color:#fff,stroke:#888
    style ai fill:#999,color:#fff,stroke:#888
```

### Legend

- **Dark blue** = Users / Actors
- **Blue** = the analysis pipeline (what we build)
- **Gray** = External systems

## Key Relationships

| Relationship | How | Purpose |
|-------------|-----|---------|
| Team -> Pipeline | `Rscript` from the project root | Rebuild every output from scratch |
| WHOOP exports -> Pipeline | `readxl::read_excel` | Input only, MD5-checked, never modified |
| CRAN -> Pipeline | `install.packages` into the user library | Data import and manipulation |
| Pipeline -> Team | CSV tables, `audit_log.txt`, `prepare_log.txt` | Evidence for every number in the report |
| Team -> Google Docs | Manual or connector edits | Report text built only from checked outputs |
| AI -> Team | Suggestions | Logged in `AI_USE_LOG.md`; every claim verified against R output |

## External Dependencies

| System | Criticality | Failure impact |
|--------|-------------|----------------|
| WHOOP exports | Critical | No data |
| CRAN packages | High | Scripts cannot run until installed |
| Google Docs | Medium | Report text has a markdown fallback in `report/opening_sections.md` |
| AI assistants | Low | Work continues manually |

---

## Related Notes

- [01-SystemLandscape](01-SystemLandscape.md)
- [03-Container](03-Container.md)
