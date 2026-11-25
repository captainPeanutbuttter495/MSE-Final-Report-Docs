# C4 Model - Level 3a: Component - Preparation Pipeline

Inside the preparation scripts: the steps in `00_helpers.R`, `01_import_audit.R` and `02_prepare_cycles.R`, in the order they run.

## Diagram

```mermaid
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
flowchart TD
    raw["<b>data/raw</b><br/>3 xlsx"]

    subgraph helpers["00_helpers.R"]
        h1["<b>as_local</b><br/>Excel time to wall clock,<br/>whole seconds"]
        h2["<b>parse_offset + to_utc</b><br/>UTC-08:00 to minutes,<br/>local minus offset"]
        h3["<b>cycle_key</b><br/>start time + timezone"]
        h4["<b>check</b><br/>prints MATCH or DIFF"]
    end

    subgraph audit["01_import_audit.R"]
        a1["<b>Integrity</b><br/>MD5, dims, duplicates"]
        a2["<b>Keys</b><br/>every sleep and workout<br/>row has a cycle"]
        a3["<b>Missingness</b><br/>per column, joint"]
        a4["<b>Time audit</b><br/>offsets, lengths, boundaries, gaps"]
        a5["<b>Activities</b><br/>frequencies"]
    end

    subgraph prep["02_prepare_cycles.R"]
        p1["<b>Cycles</b><br/>one row per cycle,<br/>absolute times, sleep hours"]
        p2["<b>Aggregate workouts</b><br/>one row per cycle, day type"]
        p3["<b>Summarise naps</b><br/>kept separate"]
        p4["<b>Join</b><br/>left joins on cycle_key,<br/>row count asserted"]
        p5["<b>Flags</b><br/>long, short, midnight,<br/>mismatch, in progress"]
        p6["<b>Preceding link</b><br/>boundary within 60 s,<br/>prev not flagged"]
        p7["<b>Write</b><br/>csv, rds, tables, dictionary"]
    end

    raw --> a1 --> a2 --> a3 --> a4 --> a5
    raw --> p1
    raw --> p2
    raw --> p3
    p1 --> p4
    p2 --> p4
    p3 --> p4
    p4 --> p5 --> p6 --> p7
    helpers -.->|"sourced by both"| audit
    helpers -.-> prep

    style raw fill:#999,color:#fff,stroke:#888
    style h1 fill:#85BBF0,color:#000,stroke:#5D9FD6
    style h2 fill:#85BBF0,color:#000,stroke:#5D9FD6
    style h3 fill:#85BBF0,color:#000,stroke:#5D9FD6
    style h4 fill:#85BBF0,color:#000,stroke:#5D9FD6
    style a1 fill:#438DD5,color:#fff,stroke:#3579B8
    style a2 fill:#438DD5,color:#fff,stroke:#3579B8
    style a3 fill:#438DD5,color:#fff,stroke:#3579B8
    style a4 fill:#438DD5,color:#fff,stroke:#3579B8
    style a5 fill:#438DD5,color:#fff,stroke:#3579B8
    style p1 fill:#438DD5,color:#fff,stroke:#3579B8
    style p2 fill:#438DD5,color:#fff,stroke:#3579B8
    style p3 fill:#438DD5,color:#fff,stroke:#3579B8
    style p4 fill:#438DD5,color:#fff,stroke:#3579B8
    style p5 fill:#438DD5,color:#fff,stroke:#3579B8
    style p6 fill:#438DD5,color:#fff,stroke:#3579B8
    style p7 fill:#438DD5,color:#fff,stroke:#3579B8
    style helpers fill:#E8E8E8,color:#333,stroke:#BBB
    style audit fill:#E8E8E8,color:#333,stroke:#BBB
    style prep fill:#E8E8E8,color:#333,stroke:#BBB
```

### Legend

- **Gray** = raw input
- **Light blue** = helper functions
- **Blue** = processing steps
- **Light gray boxes** = script boundaries

## Components

| Component | Script | Why it exists |
|-----------|--------|---------------|
| `as_local` | helpers | readxl labels times as UTC, but they are local clock times; rounding avoids float mismatches in joins |
| `parse_offset`, `to_utc` | helpers | Each cycle has its own offset; one fixed offset would misplace 60 boundaries |
| `cycle_key` | helpers | A stable join key from start time + timezone |
| Aggregate workouts | prepare | Prevents duplicated cycles when a day has several sessions |
| Preceding link | prepare | Defines "yesterday" only when it really is yesterday |
| Flags | prepare | Keeps unusual records visible instead of deleting them |

---

## Related Notes

- [03-Container](03-Container.md)
- [Preparation_Pipeline](../../Data/Preparation_Pipeline.md)
- [06-Code](06-Code.md)
