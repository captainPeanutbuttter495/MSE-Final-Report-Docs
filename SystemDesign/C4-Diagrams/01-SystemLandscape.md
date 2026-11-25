# C4 Model - Level 0: System Landscape

The whole ecosystem around the project: who supplies the data, who builds the analysis, who reads the result, and the tools in between.

## Diagram

```mermaid
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
flowchart TD
    athlete["<b>Athlete</b><br/>Volleyball player who<br/>wore the WHOOP"]
    team["<b>Team</b><br/>Four MSE 362 students"]
    instructor["<b>Instructor</b><br/>Professor Marti,<br/>grades report and talk"]

    whoop["<b>WHOOP wearable + app</b><br/>Records heart rate, sleep,<br/>strain, logged workouts"]

    subgraph course["MSE 362 Final Project"]
        pipeline["<b>Analysis Pipeline</b><br/>R scripts + data + outputs<br/>in the project folder"]
        gdoc["<b>Google Doc report</b><br/>MSE 362 Final Report (Team Draft)"]
        slides["<b>Presentation</b><br/>8 min + 2 min Q and A"]
    end

    ai["<b>AI assistants</b><br/>ChatGPT, Claude Code"]
    canvas["<b>Canvas</b><br/>Submission"]
    pdf["<b>Final PDF</b><br/>10 to 15 pages"]

    athlete -->|"wears"| whoop
    whoop -->|"3 xlsx exports"| pipeline
    team -->|"writes and runs R"| pipeline
    team -->|"writes"| gdoc
    pipeline -->|"checked numbers, tables"| gdoc
    gdoc -.->|"export, planned"| pdf
    gdoc -.->|"basis for"| slides
    pdf -.-> canvas
    ai -->|"help, logged in AI_USE_LOG"| team
    canvas --> instructor
    slides -.-> instructor

    style athlete fill:#08427B,color:#fff,stroke:#073B6F
    style team fill:#08427B,color:#fff,stroke:#073B6F
    style instructor fill:#08427B,color:#fff,stroke:#073B6F
    style pipeline fill:#1168BD,color:#fff,stroke:#0E5CA4
    style gdoc fill:#438DD5,color:#fff,stroke:#3579B8
    style slides fill:#999,color:#fff,stroke:#888,stroke-dasharray: 5 5
    style whoop fill:#999,color:#fff,stroke:#888
    style ai fill:#999,color:#fff,stroke:#888
    style canvas fill:#999,color:#fff,stroke:#888
    style pdf fill:#999,color:#fff,stroke:#888,stroke-dasharray: 5 5
    style course fill:#E8E8E8,color:#333,stroke:#BBB
```

### Legend

- **Dark blue** = People
- **Blue (strong)** = the analysis pipeline (main system)
- **Blue** = the team's report
- **Gray** = external systems
- **Dashed** = planned, not produced yet
- **Light gray box** = the course project boundary

## Key Relationships

| From | To | What flows |
|------|----|-----------|
| WHOOP | Pipeline | Three spreadsheets: cycles, sleeps, workouts |
| Team | Pipeline | R scripts, decisions (see [Decisions_Log](../../Project/Decisions_Log.md)) |
| Pipeline | Google Doc | Only numbers an R script produced |
| AI assistants | Team | Drafting and code help, logged with prompts and checks |
| Google Doc | PDF, slides | Final formatting and presentation (planned) |

---

## Related Notes

- [00-C4-Overview](00-C4-Overview.md)
- [02-SystemContext](02-SystemContext.md)
