# Team Roles

Who owns what. **All four roles are filled (2026-11-27).** Damian and Zakir claimed theirs in the Google Doc; Matthew assigned Role C to Alonso. Matthew's own work is tracked phase by phase in [Matthew_Work_Plan](../Matthew_Work/00_Matthew_Work_Plan.md).

Each role owns its analysis and section from start to finish. Every analysis is also reviewed by Matthew before it enters the report, so the whole team can explain any part in Q&A.

---

## Roles

| Role                           | Owner              | Analysis                                                                                 | Writing                                                                                  | Presentation (about 2 min)                  |
| ------------------------------ | ------------------ | ---------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------- | ------------------------------------------- |
| **Data lead and integrator**   | **Matthew Garcia** | Data import, audit and preparation in R (done); EDA; reviews every analysis              | **Introduction**, Data Description, Methods overview paragraph, reproducibility appendix | Question and data; fields Q&A on any method |
| **A. Correlation**             | **Damian Mendez**  | Correlation analysis and scatterplots ([Correlation](../Methods/02_Correlation/Correlation.md))                                  | Correlation methods and results; **Abstract** (last, after results)                      | EDA findings and correlation                |
| **B. ANOVA**                   | **Zakir Rizvi**    | Day-type ANOVA, assumptions, post hoc tests ([ANOVA](../Methods/03_ANOVA/ANOVA.md))                                  | ANOVA methods and results; Discussion and limitations                                    | Group comparison                            |
| **C. Regression and assembly** | **Alonso Rivera**  | Regression, diagnostics, serial-dependence check ([Regression](../Methods/04_Regression/Regression.md), [Serial_Dependence](../Methods/05_Serial_Dependence/Serial_Dependence.md)) | Regression methods and results; final PDF assembly                                       | Regression and conclusion                   |

## Shared by everyone

- **Slides:** everyone builds the slides for their own part, from the analyses and text the team already has. Agree on one shared deck and template first, so the slides look consistent.
- Team contract: responsibilities, deadlines, review process.
- Your own AI reflection in the Ethical use of AI section (from `AI_USE_LOG.md`).
- Review one other person's section, in addition to Matthew's review.
- Rehearse; everyone speaks about 2 minutes.

## Review workflow

```mermaid
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
flowchart LR
    owner["<b>Role owner</b><br/>writes the R script,<br/>runs it, drafts the section"]
    review["<b>Matthew reviews</b><br/>reruns the script, checks it<br/>against the method note"]
    fix["<b>Owner fixes</b><br/>issues found in review"]
    doc["<b>Google Doc</b><br/>section added with<br/>checked numbers only"]
    vault["<b>Vault</b><br/>method note updated:<br/>status, results, source file"]

    owner --> review
    review -->|"issues"| fix --> review
    review -->|"approved"| doc
    doc --> vault

    style owner fill:#08427B,color:#fff,stroke:#073B6F
    style review fill:#08427B,color:#fff,stroke:#073B6F
    style fix fill:#C94C4C,color:#fff,stroke:#8D3535
    style doc fill:#999,color:#fff,stroke:#888
    style vault fill:#438DD5,color:#fff,stroke:#3579B8
```

### Legend

- **Dark blue** = people doing the work
- **Red** = the fix loop
- **Gray** = the shared report (external)
- **Blue** = this vault

## How to get started in your role

1. Read [README](../README.md), then [Research_Question](Research_Question.md) and [00_Methods_Overview](../Methods/00_Methods_Overview.md).
2. Read your method note. It has the hypotheses, assumptions, planned R code and an output template.
3. Load the shared sample: `d <- readRDS("data/processed/cycles_prepared.rds")`, then keep cycles with `rhr_bpm` and `prev_day_type` present (992 cycles).
4. Save your script in `R/` and your figures and tables in `outputs/`.
5. Log any AI help in `AI_USE_LOG.md` with the actual prompt and how you checked it.

---

## Related Notes

- [Assignment_Requirements](Assignment_Requirements.md)
- [Report_Sections](../Report/Report_Sections.md)
- [Decisions_Log](Decisions_Log.md)
