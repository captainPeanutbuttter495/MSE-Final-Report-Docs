# Assignment Requirements

What the assignment asks for, how the WHOOP data fits each piece, and where each piece stands. Source: `PROJECT_PLAN.md` in the project folder.

---

## Format

- Team of 3 to 4 (four members: Zakir Rizvi, Matthew Garcia, Alonso Rivera, Damian Mendez). Roles: see [Team_Roles](Team_Roles.md).
- Reproducible PDF report, **10 to 15 pages** excluding the appendix.
- Presentation: **8 minutes + 2 minutes Q&A**, every member speaks about 2 minutes.
- All statistical analysis must be done **in R**. The earlier Python inspection does not count.

## Rubric

| Written report | Points |
|---|---:|
| Team contract | 3 |
| Problem and motivation | 3 |
| Data and reproducibility | 5 |
| Rigor and methods | 7 |
| Interpretation | 5 |
| Communication | 4 |
| AI reflection | 3 |

Presentation: clarity, statistical accuracy, visuals and R output, delivery, participation (2 points each).

Rigor and methods is the largest category. It is earned in [Correlation](../Methods/02_Correlation/Correlation.md), [ANOVA](../Methods/03_ANOVA/ANOVA.md), [Regression](../Methods/04_Regression/Regression.md) and [Serial_Dependence](../Methods/05_Serial_Dependence/Serial_Dependence.md).

---

## Deliverables vs. what we have

| Deliverable | What is required | How the data fits | Status |
|---|---|---|---|
| Team contract | Roles, deadlines, review process | Not data | Not started |
| Title page | Title, members, contributions | Names in the Doc | All four rows filled with proposed roles; replace with actual work before submission |
| Abstract | 150 to 200 words, written last | Needs results | Wait |
| Introduction | Question, motivation, engineering-management link | Workload monitoring over time | Drafted |
| Data description | Source, variables, units, missing data, preprocessing | Fully audited in R | Drafted |
| EDA | Summary statistics, clear figures | Trends and distributions | Hand-off part done (`R/03_eda.R`), see [EDA](../Methods/01_EDA/EDA.md) |
| Correlation | Scatterplots, coefficients, interpretation | Sleep vs RHR and prior strain vs RHR (both n = 992) | Planned, see [Correlation](../Methods/02_Correlation/Correlation.md) |
| ANOVA | 3+ groups, assumptions, interpretation, follow-up | RHR by preceding day type (411 / 64 / 517) | Planned, see [ANOVA](../Methods/03_ANOVA/ANOVA.md) |
| Regression | 2+ predictors, hypotheses, coefficients, R2, adjusted R2, diagnostics | RHR ~ sleep + prior strain (992) | Planned, see [Regression](../Methods/04_Regression/Regression.md) |
| Results and discussion | Plain language, practical vs statistical significance, limitations | Depends on analyses | Not started |
| AI section | Prompts, checks, corrections, reflection | `AI_USE_LOG.md` | Started |
| Appendix | Runnable R code and output | Audit and prep scripts exist | Partly done |
| Presentation | 8 + 2 minutes | Built from report | Not started |

---

## Suggested page budget (12 pages)

| Section | Pages |
|---|---:|
| Title | 1 |
| Abstract + introduction | 2 |
| Data description | 1 |
| EDA | 2 |
| Methods | 1 |
| Results and interpretation | 3 |
| Discussion and limitations | 1 |
| AI use and references | 1 |

The current data description draft is about 2 pages. The preprocessing paragraphs could move into Methods.

---

## Related Notes

- [Research_Question](Research_Question.md)
- [Report_Sections](../Report/Report_Sections.md)
- [Decisions_Log](Decisions_Log.md)
