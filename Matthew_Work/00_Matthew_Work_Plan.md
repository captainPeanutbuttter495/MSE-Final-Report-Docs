# Matthew's Work Plan

Everything Matthew (data lead and integrator) still has to do before the report is due on **Monday 2026-11-30**, broken into phases. We do the phases one at a time. Each phase gets its own note in this folder when it starts. The note tracks progress, explains the concepts, and has check-yourself questions to answer before a step counts as done.

> [!NOTE]
> **Where we are (Sun 11/29, midday):** P1 done. P3 decided (Option B). **`R/03_eda.R` §1–§6 done: written, reproduces every P2/P3 number, and two fresh runs are identical.** Team asked to send their scripts for review (11/29). **EDA note updated with real results (11/29). Next: hand-off message → P2 steps 4–7 → P4.**

## ▶ Start here next session

**Claude: read this block, then [P2_EDA_Script](P2_EDA_Script.md). Work one step at a time; Matthew types and runs code in RStudio and explains the output before moving on. Log every question in [Q_and_A_Log](Q_and_A_Log.md).**

**Setup:** RStudio → open `MSE_Final_Report.Rproj` (in `MSE_Final_Report_starter/MSE_Final_Report`). R starts with an empty workspace (restore .RData is off). Run `R/03_eda.R` with Ctrl+Shift+S before adding to it.

**Done 11/29:** `R/03_eda.R` §1–§6 (sample check, histograms + skewness, RHR over time, A/B/C comparison, two identical fresh runs). [EDA](../Methods/01_EDA/EDA.md) note updated with real results.

**Next, in order:**
1. Q12 (why the strain histogram has two humps), then **draft the hand-off message** (Damian: Pearson + Spearman, two-hump strain; Alonso: `rhr_bpm ~ sleep_main_h + prev_day_strain + time_years + month`, sensitivity model without month, serial dependence ~0.29; Zakir: FYI on day type vs strain overlap). Matthew sends it himself.
2. **P2 steps 4–7** as `03_eda.R` §7+ (summary table incl. HRV, RHR and strain by `prev_day_type`, boxplot), then rerun fresh twice.
3. **P8:** review teammates' scripts as they arrive (review request sent 11/29; Zakir nearly done).
4. **P4** EDA section in the Doc.

**Still open for Matthew:** answer ⏳ Q1–Q4, Q12 in the Q&A log · athlete meeting Sun 11/29 ([Questions_for_Athlete](Questions_for_Athlete.md)) · push the vault to GitHub.

---

**Athlete meeting (Sun 11/29):** extra questions for this project in [Questions_for_Athlete](Questions_for_Athlete.md). P7 depends on the answers.

**Study log:** every question, your answer, the correct answer and why: [Q_and_A_Log](Q_and_A_Log.md).

## Phases

| Phase | What | Output | Depends on | Who waits on it | Est. | Status | Note |
|---|---|---|---|---|---|---|---|
| P1 | Roles update | Roles filled in the Doc and the vault | Nothing | Everyone | 15 min | **Done** | [P1_Roles_Update](P1_Roles_Update.md) |
| P2 | EDA script | `R/03_eda.R`, tables in `outputs/tables/`, figures in `outputs/figures/` | Prepared data (done) | Damian, Zakir, Alonso | 2–3 h | **In progress**: hand-off part of `R/03_eda.R` done and reproducible (11/29); steps 4–7 (summary table, group tables, boxplot) left | [P2_EDA_Script](P2_EDA_Script.md) |
| P3 | Time-trend decision + hand-off | Decision in [Decisions_Log](../Project/Decisions_Log.md); message to the team | P2 | **Alonso** (regression), **Damian** (Pearson vs Spearman) | 30 min | **Decided** and reproduced in `03_eda.R` §5 (hand-off message still to send) | [P3_Time_Trend_Decision](P3_Time_Trend_Decision.md) |
| P4 | EDA section in the Doc | ~2 pages, 3–4 figures, 1–2 tables | P2, P3 | Alonso (PDF) | 2 h | Not started | |
| P5 | Statistical Methods overview paragraph | One paragraph in the Doc; A/B/C add theirs | P3 | Teammates add their paragraphs after it | 30 min | Not started | |
| P6 | WHOOP definitions + Introduction rewrite | Intro in your own words; WHOOP sources; Table 1 "TO VERIFY" cells filled | Nothing | Damian (abstract) | 1–1.5 h | Not started | |
| P7 | Data Description cleanup | Source/permission placeholder answered; title-page date fixed | Athlete meeting answers (the data is the athlete's, not Matthew's) | Alonso (PDF) | 30 min | Not started | |
| P8 | Review teammates' scripts | Rerun each script, check it against its method note, approve or send fixes | **Damian, Zakir, Alonso deliver scripts** | Everyone | ~1 h each | Waiting | |
| P9 | Reproducibility appendix | `R/run_all.R` + `sessionInfo()` output | P8 (all scripts in) | Alonso (PDF) | 1 h | Not started | |
| P10 | Slides, AI reflection, team contract | Your slides (question + data), your AI reflection, a team contract draft | P2–P7 | Everyone (shared deck) | 2 h | Not started | |

**Total: about 10–12 hours of your own work.** Most of it (P2–P7, P10) does not wait on anyone. P8 and P9 wait on teammates' scripts.

## Dependency picture

```mermaid
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
flowchart LR
    p2["<b>P2</b><br/>EDA script"]
    p3["<b>P3</b><br/>Time-trend decision"]
    p4["<b>P4</b><br/>EDA section"]
    p5["<b>P5</b><br/>Methods overview"]
    p6["<b>P6</b><br/>WHOOP defs + Intro"]
    p7["<b>P7</b><br/>Data Description"]
    team["<b>Teammates</b><br/>Damian, Zakir, Alonso<br/>write their scripts"]
    p8["<b>P8</b><br/>Review scripts"]
    p9["<b>P9</b><br/>run_all.R appendix"]
    p10["<b>P10</b><br/>Slides, AI, contract"]

    p2 --> p3 --> p4
    p3 --> p5
    p3 -->|"hand-off"| team
    team --> p8 --> p9
    p4 --> p10
    p6 --> p10
    p7 --> p10

    style p2 fill:#08427B,color:#fff,stroke:#073B6F
    style p3 fill:#08427B,color:#fff,stroke:#073B6F
    style p4 fill:#438DD5,color:#fff,stroke:#3579B8
    style p5 fill:#438DD5,color:#fff,stroke:#3579B8
    style p6 fill:#438DD5,color:#fff,stroke:#3579B8
    style p7 fill:#438DD5,color:#fff,stroke:#3579B8
    style team fill:#999,color:#fff,stroke:#888
    style p8 fill:#C94C4C,color:#fff,stroke:#8D3535
    style p9 fill:#C94C4C,color:#fff,stroke:#8D3535
    style p10 fill:#438DD5,color:#fff,stroke:#3579B8
```

### Legend

- **Dark blue** = do first; teammates are waiting on these
- **Blue** = your own work, no outside dependency
- **Gray** = teammates' work (external)
- **Red** = blocked until teammates deliver

## Weekend schedule

| Day | Plan |
|---|---|
| **Fri 11/27** | P1 (done). Message the team: Alonso has Role C; scripts due **Sunday noon**. Start P2. |
| **Sat 11/28** | P2 hand-off steps (1–3) → P3 and send the hand-off by early afternoon. Then P2 steps 4–7, P4, P5, P6. (P2 started Saturday, not Friday, so everything moved half a day.) |
| **Sun 11/29** | P7. P8 as scripts arrive. P9. P10. |
| **Mon 11/30** | Final read with Alonso before he submits the PDF. |

## How we work through a phase

1. When a phase starts, I create its note (`P#_Name.md`). It has the goal, why it matters, concepts in plain language, steps as checkboxes, decisions, results (only from script output, with the source file), and check-yourself questions.
2. We do **one step at a time**. I explain the step, we do it together, and you explain the result back or answer the check-yourself question before we tick it.
3. After each step I update the phase note and the "Where we are" line above.
4. Every question asked (check-yourself questions, guesses, and the concepts explained) goes into [Q_and_A_Log](Q_and_A_Log.md) with your answer, the correct answer and why.
5. When a phase is done, its status changes here, and its results go into the matching method note (for example [EDA](../Methods/01_EDA/EDA.md)).

---

## Related Notes

- [Team_Roles](../Project/Team_Roles.md)
- [Report_Sections](../Report/Report_Sections.md)
- [Assignment_Requirements](../Project/Assignment_Requirements.md)
- [Decisions_Log](../Project/Decisions_Log.md)
