# MSE 362 Final Report: Sleep, Training Load, and Resting Heart Rate

Study and working notes for the MSE 362 applied statistics project. The vault explains **what each part of the project asks, what the data can answer, and what has actually been done**. It holds counts and explanations only, never raw health data.

- Project folder: `C:\Users\mbg91918\MSE_Final_Report\MSE_Final_Report_starter\MSE_Final_Report`
- Team report: Google Doc "MSE 362 Final Report (Team Draft)"
- Due: November 30, 2026 (confirm the exact time in Canvas)

Open this folder as a vault in [Obsidian](https://obsidian.md) to get rendered diagrams and working links.

---

## The project in one sentence

Using one athlete's WHOOP records, show in R how **sleep** and **training load** relate to **resting heart rate**. Use correlation, ANOVA and multiple regression, interpret the results plainly, and connect them to managing workload over time.

## Current state (2026-11-24)

| Area | State |
|---|---|
| Data import and audit in R | Done. All 38 earlier counts reproduced, see [[Preparation_Pipeline]] |
| Prepared analysis table | Done. 1,065 cycles, one row per cycle |
| Date window | Full record, 2023-01-09 to 2026-11-11, see [[Decisions_Log]] |
| ANOVA groups | Option B, preceding day type, chosen before any test |
| Title page, introduction, data description | Drafted in the Google Doc |
| Roles | Matthew Garcia: data lead and integrator + Introduction. Three roles open, see [[Team_Roles]] |
| EDA, correlation, ANOVA, regression | **Not run yet** |
| Abstract, results, discussion, slides | Not started |

---

## How to use this vault

```mermaid
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
flowchart TD
    start["<b>Start here</b><br/>README"]
    req["<b>Project</b><br/>Requirements, question,<br/>decisions, glossary"]
    data["<b>Data</b><br/>Sources, pipeline,<br/>variables, sample sizes"]
    methods["<b>Methods</b><br/>One folder per method:<br/>question, hypotheses, checks"]
    design["<b>System Design</b><br/>C4 diagrams of the<br/>analysis pipeline"]
    report["<b>Report</b><br/>Section-by-section status"]

    start --> req --> data --> methods --> report
    start --> design
    design --> methods

    style start fill:#1168BD,color:#fff,stroke:#0E5CA4
    style req fill:#438DD5,color:#fff,stroke:#3579B8
    style data fill:#438DD5,color:#fff,stroke:#3579B8
    style methods fill:#438DD5,color:#fff,stroke:#3579B8
    style design fill:#85BBF0,color:#000,stroke:#5D9FD6
    style report fill:#438DD5,color:#fff,stroke:#3579B8
```

### Legend

- **Blue (dark)** = entry point
- **Blue** = main reading path
- **Light blue** = supporting architecture view

---

## Reading order

Read top to bottom. About 2 hours in total, split into three sittings. Each sitting ends with a self-check: if you can answer it without notes, move on.

### Sitting 1: what the project is (about 30 min)

| # | Note | Time | Focus on |
|---|---|---|---|
| 1 | This README | 5 min | The one-sentence summary and the current state |
| 2 | [[Team_Roles]] | 5 min | Your role, or which open role you will claim |
| 3 | [[Assignment_Requirements]] | 10 min | What is graded and what is still missing |
| 4 | [[Research_Question]] | 10 min | **Most important note.** Why yesterday's strain is used, not today's |
| 5 | [[Glossary]] | skim | Come back whenever a term is unclear |

> [!check] Self-check
> Can you explain the research question, and why "preceding" matters, in one minute?

### Sitting 2: the data (about 35 min)

Keep the Google Doc open beside the vault. Its Data Description should match these notes.

| # | Note | Time | Focus on |
|---|---|---|---|
| 6 | [[Data_Sources]] | 10 min | What each WHOOP file contributes; why there is no soccer data |
| 7 | [[Preparation_Pipeline]] | 15 min | What the R scripts did, and the two check-yourself questions |
| 8 | [[Variables]] | 5 min | Which column plays which role |
| 9 | [[Inclusion_Counts]] | 5 min | How 1,065 cycles become 992 |
| 10 | [[Decisions_Log]] | 5 min | Be ready to defend "why not one month?" and "why Option B?" |

> [!check] Self-check
> Why is the sample 992 and not 1,065? Why did R find 992 when the earlier Python check found 948?

### Sitting 3: the methods (about 50 min)

Answer each "check yourself" question **before** opening its answer.

| # | Note | Time | Focus on |
|---|---|---|---|
| 11 | [[00_Methods_Overview]] | 10 min | How the methods fit together; learn the summary table |
| 12 | [[EDA]] | 5 min | What to look at before any test |
| 13 | [[Correlation]] | 10 min | One predictor at a time |
| 14 | [[ANOVA]] | 10 min | Follow the decision flowchart |
| 15 | [[Regression]] | 10 min | The extension model that links ANOVA and regression |
| 16 | [[Serial_Dependence]] | 5 min | Why 992 days of one person are not 992 independent observations |

> [!check] Self-check
> For each method: what question does it ask, what is its null hypothesis, and what is one thing it cannot tell you?

### Optional

| # | Note | Focus on |
|---|---|---|
| 17 | [[00-C4-Overview]], then [[06-Code]] | The link rule and the day-type rule |
| 18 | [[07-Dynamic-Diagrams]], section 3 | The timezone example |
| 19 | [[Report_Sections]] | What is left to write, and who owns it |

Write down anything that does not make sense and bring it to the next team meeting. Those questions are what you are likely to be asked in Q&A.

---

## Map of notes

### Project
- [[Team_Roles]]: **who owns what. Teammates: claim an open role here**
- [[Assignment_Requirements]]: every deliverable, rubric points, and status
- [[Research_Question]]: the question, the outcome and the predictors
- [[Decisions_Log]]: what was decided, when, and why
- [[Glossary]]: plain-language definitions

### Data
- [[Data_Sources]]: the three WHOOP files and what each contributes
- [[Preparation_Pipeline]]: what the R scripts do, step by step
- [[Variables]]: analysis variables and units
- [[Inclusion_Counts]]: the sample size for each planned analysis

### Methods
- [[00_Methods_Overview]]: how the methods fit together
- [[EDA]] (Methods/01_EDA)
- [[Correlation]] (Methods/02_Correlation)
- [[ANOVA]] (Methods/03_ANOVA)
- [[Regression]] (Methods/04_Regression)
- [[Serial_Dependence]] (Methods/05_Serial_Dependence)

### System design
- [[00-C4-Overview]]: C4 index and diagram conventions

### Report and sessions
- [[Report_Sections]]
- [[Session_2026-11-24]]

---

## Ground rules

- A number goes in this vault only if an R script produced it. Each one names its source file.
- Planned work is labelled **planned**. Nothing is called a finding until the R output has been checked.
- WHOOP metric definitions are marked **to verify** until they are checked against WHOOP's own documentation.
