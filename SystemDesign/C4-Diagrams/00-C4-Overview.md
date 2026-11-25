# C4 Model - MSE 362 Analysis Project

Index of the architecture diagrams for the analysis project, the shared diagram palette, and the decisions the diagrams make visible.

The "system" here is the **reproducible analysis pipeline**: the R scripts and files that turn the WHOOP exports into checked numbers for the report. C4 is usually used for software. Applied to this project, it shows where the data come from, what transforms them, and where each number in the report originates.

---

## What is the C4 Model?

The [C4 model](https://c4model.com/) (Context, Containers, Components, Code), created by Simon Brown, is a set of hierarchical architecture diagrams. It describes a system at four zoom levels, plus supplementary landscape and dynamic views.

## Diagram Index

| Level | Diagram | Description |
|-------|---------|-------------|
| **0** | [01-SystemLandscape](01-SystemLandscape.md) | Course ecosystem: athlete, team, instructor, WHOOP, the analysis pipeline, Google Doc, AI assistants |
| **1** | [02-SystemContext](02-SystemContext.md) | The analysis pipeline, its users, and the external systems it depends on |
| **2** | [03-Container](03-Container.md) | Raw data, R scripts, processed data, outputs, report draft, AI log; Google Doc as external |
| **3a** | [04-Component-Pipeline](04-Component-Pipeline.md) | Inside the preparation scripts: helpers, audit, prepare |
| **3b** | [05-Component-Analysis](05-Component-Analysis.md) | The planned analysis scripts: EDA, correlation, ANOVA, regression, dependence |
| **4** | [06-Code](06-Code.md) | Data model (ER), the preceding-cycle link rule (state diagram), day-type rule |
| **Dyn** | [07-Dynamic-Diagrams](07-Dynamic-Diagrams.md) | Running the audit, running the preparation, linking one cycle, a number reaching the report |

## C4 Abstraction Levels

```mermaid
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
graph TD
    L0["<b>Level 0: System Landscape</b><br/>What is the broader ecosystem?<br/><i>Athlete + Team + Instructor + WHOOP + Pipeline + Google Doc</i>"]
    L1["<b>Level 1: System Context</b><br/>What does the pipeline do and who uses it?<br/><i>Analysis pipeline + Team + External systems</i>"]
    L2["<b>Level 2: Container</b><br/>What are the major pieces?<br/><i>data/raw, R/, data/processed, outputs/, report/</i>"]
    L3["<b>Level 3: Component</b><br/>What is inside each script?<br/><i>Pipeline: helpers, audit, prepare</i><br/><i>Analysis: EDA, correlation, ANOVA, regression</i>"]
    L4["<b>Level 4: Code</b><br/>What does the data look like?<br/><i>ER model, link rule, day-type rule</i>"]
    LDyn["<b>Dynamic</b><br/>How do pieces interact when run?<br/><i>Audit, prepare, link a cycle, update report</i>"]

    L0 --> L1 --> L2 --> L3 --> L4
    L3 --> LDyn

    style L0 fill:#438DD5,color:#fff,stroke:#3579B8
    style L1 fill:#438DD5,color:#fff,stroke:#3579B8
    style L2 fill:#438DD5,color:#fff,stroke:#3579B8
    style L3 fill:#438DD5,color:#fff,stroke:#3579B8
    style L4 fill:#438DD5,color:#fff,stroke:#3579B8
    style LDyn fill:#85BBF0,color:#000,stroke:#5D9FD6
```

### Legend

- **Blue** = C4 levels
- **Light blue** = supplementary dynamic view

---

## Diagram Conventions

Shared with the Smart Clothing, Coaching Dashboard, Momentum, VIP and Boracle vaults, so they all read the same. Every diagram, including sequence, ER, class and state diagrams, starts with this init line, verbatim:

```
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
```

| Element | Style | Usage |
|---------|-------|-------|
| Users / Actors | `fill:#08427B,color:#fff,stroke:#073B6F` | Team members, athlete, instructor |
| Main System | `fill:#1168BD,color:#fff,stroke:#0E5CA4` | The analysis pipeline as a whole |
| Containers / Components | `fill:#438DD5,color:#fff,stroke:#3579B8` | What we build: scripts, data folders |
| Sub-components / helpers | `fill:#85BBF0,color:#000,stroke:#5D9FD6` | Smaller pieces and outputs |
| External Systems | `fill:#999,color:#fff,stroke:#888` | WHOOP, Google Docs, Canvas, AI assistants |
| Planned / not implemented | external style + `,stroke-dasharray: 5 5`, arrows `-.->` | Analysis scripts and the PDF build, not written yet |
| Problem path | `fill:#C94C4C,color:#fff,stroke:#8D3535` | Sparingly, for a path that fails or is rejected |
| Boundaries | `fill:#E8E8E8,color:#333,stroke:#BBB` | Subgraph background |

Rules:

- Node labels look like `id["<b>Name</b><br/>short description"]`. No HTML entities, no semicolons, no `{}` braces inside labels, ASCII only.
- Sequence diagrams wrap **every** message in a dark `rect` block: `rgb(46, 110, 70)` green, `rgb(40, 85, 140)` blue, `rgb(140, 50, 50)` red, `rgb(95, 95, 95)` gray. The init line makes message text white, so light fills make it unreadable.
- A `### Legend` follows every diagram and names only what that diagram uses.

Diagram types:

- `flowchart TD` / `graph TD` for landscape, context, container, component and small flows
- `sequenceDiagram` with `rect rgb(...)` blocks for dynamic flows
- `erDiagram` for the data model
- `stateDiagram-v2` for the link rule

---

## Key Decisions Visible in Diagrams

| Decision | Visible In | Diagram |
|----------|-----------|---------|
| Raw files are read-only; everything is rebuilt by scripts | Container | `data/raw` has only inbound reads |
| Workouts are summarised to one row per cycle **before** joining | Component - Pipeline | `aggregate workouts` runs before `join` |
| The analysis unit is the WHOOP cycle, linked to its verified predecessor | Code | Self-relationship on `CYCLES_PREPARED` and the link state diagram |
| Absolute time (own UTC offset per cycle) decides links | Dynamic - Link one cycle | Offsets applied before boundaries are compared |
| Analysis scripts and the PDF build are **not written yet** | Container, Component - Analysis | Dashed nodes |
| The Google Doc is the team's report; the markdown draft is the checked source | Container | Numbers flow from `outputs/` to the draft, then to the Doc |

---

## Related Notes

- [System Design](../README.md)
- [Preparation_Pipeline](../../Data/Preparation_Pipeline.md)
- [00_Methods_Overview](../../Methods/00_Methods_Overview.md)
