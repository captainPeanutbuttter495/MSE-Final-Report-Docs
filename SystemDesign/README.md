# System Design

Architecture documentation for the MSE 362 analysis project: C4 model diagrams and the design decisions they make visible.

---

## C4 Diagrams

The `C4-Diagrams/` subfolder follows the [C4 model](https://c4model.com/) (Context, Containers, Components, Code) by Simon Brown.

| Level | Note | Description |
|-------|------|-------------|
| — | [[00-C4-Overview]] | Index, diagram palette and init line, key decisions |
| **0** | [[01-SystemLandscape]] | Athlete, team, instructor, WHOOP, pipeline, Google Doc, AI assistants |
| **1** | [[02-SystemContext]] | The pipeline and its direct relationships |
| **2** | [[03-Container]] | Data folders, scripts, outputs, report draft, AI log |
| **3a** | [[04-Component-Pipeline]] | Helpers, audit and preparation steps |
| **3b** | [[05-Component-Analysis]] | Planned analysis scripts |
| **4** | [[06-Code]] | Data model, link rule, day-type rule |
| **Dyn** | [[07-Dynamic-Diagrams]] | Audit run, preparation run, linking one cycle, report update |

All diagrams use **Mermaid**, which renders natively in Obsidian. The palette and rules are in [[00-C4-Overview]].

---

## Related Notes

- [[Preparation_Pipeline]]
- [[00_Methods_Overview]]
