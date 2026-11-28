# P1: Roles Update

**Status: done (2026-11-27).** Back to [Matthew_Work_Plan](00_Matthew_Work_Plan.md).

---

## Goal

Get every role owned by a named person, in the Google Doc and in the vault, so that everyone knows what they are responsible for.

## Why it matters

- The title-page contributions table is graded (team contract, 3 pts), and it must name real people.
- Three days before the deadline, an unowned role means nobody is writing that part. Role C (regression) is the largest piece of the "Rigor and methods" score (7 pts), and it also builds the final PDF.

## Steps

- [x] Read the team Doc contributions table. Damian claimed Role A and Zakir claimed Role B; Role C was still `[open]`.
- [x] Matthew assigned Role C to **Alonso Rivera**, the only member without a role.
- [x] Google Doc: put Alonso's name in the open row and changed the bracket note to "All four roles assigned 11/27." Re-read the Doc to confirm.
- [x] Vault: updated owners in [Team_Roles](../Project/Team_Roles.md), [Report_Sections](../Report/Report_Sections.md), [Assignment_Requirements](../Project/Assignment_Requirements.md) and the [README](../README.md), and logged it in [Decisions_Log](../Project/Decisions_Log.md).
- [ ] **You:** message the team. Tell Alonso he has Role C, and set a deadline for all scripts (suggested: Sunday 11/29 at noon) so P8 reviews fit.

## Roles now

| Role | Owner | Their part |
|---|---|---|
| Data lead + integrator | Matthew Garcia | Prep, EDA, intro, data description, appendix, reviews |
| A. Correlation | Damian Mendez | Correlation + scatterplots; abstract |
| B. ANOVA | Zakir Rizvi | Day-type ANOVA; discussion + limitations |
| C. Regression + assembly | Alonso Rivera | Regression, diagnostics, serial dependence; final PDF |

## Check yourself

<details>
<summary>Which of your phases can't you finish without teammates, and whose work does each one need?</summary>

P8 (reviews) needs Damian's correlation script, Zakir's ANOVA script and Alonso's regression script. P9 (`run_all.R`) needs all three scripts in `R/`. Everything else is yours alone.

</details>

<details>
<summary>Which teammates are waiting on you, and for what?</summary>

Damian needs the EDA distributions (skew and outliers decide Pearson vs Spearman). Alonso needs the time-trend decision (P3) before he fits the regression. That is why P2 and P3 come first.

</details>
