# C4 Model - Level 4: Code

The data model and the two rules that most affect the results: how a cycle gets a verified "yesterday", and how its day type is set.

---

## 1. Data model

```mermaid
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
erDiagram
    PHYSIOLOGY_CYCLE ||--o| SLEEP_EPISODE : "has main sleep"
    PHYSIOLOGY_CYCLE ||--o{ SLEEP_EPISODE : "has naps"
    PHYSIOLOGY_CYCLE ||--o{ WORKOUT : "has logged sessions"
    PHYSIOLOGY_CYCLE ||--|| CYCLES_PREPARED : "becomes one row"
    CYCLES_PREPARED |o--o| CYCLES_PREPARED : "verified preceding cycle"

    PHYSIOLOGY_CYCLE {
        datetime cycle_start PK
        string cycle_timezone PK
        datetime cycle_end
        float resting_hr_bpm
        float hrv_ms
        float day_strain
        float asleep_min
        float recovery_pct
    }
    SLEEP_EPISODE {
        datetime cycle_start FK
        datetime sleep_onset
        datetime wake_onset
        float asleep_min
        bool nap
    }
    WORKOUT {
        datetime cycle_start FK
        datetime workout_start
        float duration_min
        string activity_name
        float activity_strain
    }
    CYCLES_PREPARED {
        string cycle_key PK
        datetime start_utc
        datetime end_utc
        float rhr_bpm
        float sleep_main_h
        float day_strain
        string day_type
        string link_reason
        string prev_cycle_key FK
        float prev_day_strain
        string prev_day_type
    }
```

### Legend

- `||--o{` = one cycle to zero or more rows
- `||--o|` = one cycle to zero or one row
- Self-link on `CYCLES_PREPARED` = the verified preceding cycle (filled only when `link_reason` is `linked`)

Counts: 1,065 cycles, 1,116 sleep episodes (999 main, 117 naps), 806 workouts.

---

## 2. Preceding-cycle link rule

```mermaid
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
stateDiagram-v2
    [*] --> SortByAbsoluteStart
    SortByAbsoluteStart --> FirstRecord : no earlier cycle
    SortByAbsoluteStart --> CheckEnd : earlier cycle exists
    CheckEnd --> PrevMissingEnd : prev end missing
    CheckEnd --> CheckBoundary : prev end present
    CheckBoundary --> Gap : boundary differs by over 60 s
    CheckBoundary --> CheckPrevLength : boundary within 60 s
    CheckPrevLength --> PrevFlagged : prev over 36 h, under 12 h or unfinished
    CheckPrevLength --> Linked : prev length normal
    Linked --> [*]
    Gap --> [*]
    PrevFlagged --> [*]
    PrevMissingEnd --> [*]
    FirstRecord --> [*]
```

### Legend

- States are evaluated in order. Only **Linked** copies `prev_day_strain` and `prev_day_type`.
- Results: Linked 1,030, Gap 20, PrevFlagged 14, FirstRecord 1, PrevMissingEnd 0.

---

## 3. Day-type rule

```mermaid
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
flowchart TD
    c["<b>Cycle</b>"]
    q1["<b>Any logged workout?</b>"]
    none["<b>No workout logged</b><br/>567 cycles"]
    q2["<b>Any volleyball session?</b>"]
    vb["<b>Volleyball logged</b><br/>433 cycles"]
    oth["<b>Other workout, no volleyball</b><br/>65 cycles"]

    c --> q1
    q1 -->|"no"| none
    q1 -->|"yes"| q2
    q2 -->|"yes"| vb
    q2 -->|"no"| oth

    style c fill:#1168BD,color:#fff,stroke:#0E5CA4
    style q1 fill:#85BBF0,color:#000,stroke:#5D9FD6
    style q2 fill:#85BBF0,color:#000,stroke:#5D9FD6
    style none fill:#438DD5,color:#fff,stroke:#3579B8
    style vb fill:#438DD5,color:#fff,stroke:#3579B8
    style oth fill:#438DD5,color:#fff,stroke:#3579B8
```

### Legend

- **Dark blue** = input cycle
- **Light blue** = decisions
- **Blue** = the three day types (counts are same-cycle; after linking to the next cycle with RHR: 411 / 64 / 517)

---

## Related Notes

- [04-Component-Pipeline](04-Component-Pipeline.md)
- [Variables](../../Data/Variables.md)
- [Decisions_Log](../../Project/Decisions_Log.md)
