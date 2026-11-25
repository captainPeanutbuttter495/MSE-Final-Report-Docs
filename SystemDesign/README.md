# System Design

Architecture documentation for the MSE 362 analysis project: C4 model diagrams and the design decisions they make visible.

---

## C4 Diagrams

The `C4-Diagrams/` subfolder follows the [C4 model](https://c4model.com/) (Context, Containers, Components, Code) by Simon Brown.

| Level | Note | Description |
|-------|------|-------------|
| — | [00-C4-Overview](C4-Diagrams/00-C4-Overview.md) | Index, diagram palette and init line, key decisions |
| **0** | [01-SystemLandscape](C4-Diagrams/01-SystemLandscape.md) | Athlete, team, instructor, WHOOP, pipeline, Google Doc, AI assistants |
| **1** | [02-SystemContext](C4-Diagrams/02-SystemContext.md) | The pipeline and its direct relationships |
| **2** | [03-Container](C4-Diagrams/03-Container.md) | Data folders, scripts, outputs, report draft, AI log |
| **3a** | [04-Component-Pipeline](C4-Diagrams/04-Component-Pipeline.md) | Helpers, audit and preparation steps |
| **3b** | [05-Component-Analysis](C4-Diagrams/05-Component-Analysis.md) | Planned analysis scripts |
| **4** | [06-Code](C4-Diagrams/06-Code.md) | Data model, link rule, day-type rule |
| **Dyn** | [07-Dynamic-Diagrams](C4-Diagrams/07-Dynamic-Diagrams.md) | Audit run, preparation run, linking one cycle, report update |

All diagrams use **Mermaid**, which renders natively in Obsidian and on GitHub. The palette and rules are in [00-C4-Overview](C4-Diagrams/00-C4-Overview.md).

---

## Related Notes

- [Preparation_Pipeline](../Data/Preparation_Pipeline.md)
- [00_Methods_Overview](../Methods/00_Methods_Overview.md)
