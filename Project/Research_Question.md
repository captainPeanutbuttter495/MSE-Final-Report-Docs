# Research Question

> **How are sleep duration and recorded training load associated with subsequent resting heart rate in the supplied athlete records?**

Supporting question for the ANOVA: does resting heart rate differ depending on the **kind of day that came before**: volleyball logged, another workout logged, or no workout logged?

---

## The pieces

| Role | Variable | Why |
|---|---|---|
| **Outcome** | Resting heart rate (`rhr_bpm`) | Measured during sleep, a common recovery indicator, and not a device-built composite score |
| Predictor | Main sleep hours (`sleep_main_h`) | The sleep that opens the cycle, before RHR is reported |
| Predictor | Preceding-cycle Day Strain (`prev_day_strain`) | Yesterday's total load, including unlogged activity |
| Grouping | Preceding day type (`prev_day_type`) | What kind of training was logged yesterday |
| Secondary outcome | HRV (`hrv_ms`) | Only if time permits |

## Why "subsequent" and "preceding" matter

A WHOOP cycle starts when you fall asleep. Within one cycle the order is:

```mermaid
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
flowchart LR
    subgraph prev["Previous cycle"]
        pday["<b>Daytime activity</b><br/>Day Strain, workouts"]
    end
    subgraph cur["Current cycle"]
        sleep["<b>Main sleep</b><br/>sleep hours"]
        rhr["<b>Resting HR, HRV</b><br/>measured during sleep"]
        day["<b>Daytime activity</b><br/>this cycle's strain"]
    end

    pday -->|"used as predictor"| sleep
    sleep --> rhr
    rhr --> day
    day -.->|"happens AFTER the RHR,<br/>so never used to predict it"| rhr

    style pday fill:#438DD5,color:#fff,stroke:#3579B8
    style sleep fill:#438DD5,color:#fff,stroke:#3579B8
    style rhr fill:#1168BD,color:#fff,stroke:#0E5CA4
    style day fill:#C94C4C,color:#fff,stroke:#8D3535
    style prev fill:#E8E8E8,color:#333,stroke:#BBB
    style cur fill:#E8E8E8,color:#333,stroke:#BBB
```

### Legend

- **Dark blue** = the outcome
- **Blue** = valid predictors (they happen before the outcome)
- **Red** = a tempting mistake: same-cycle strain happens after RHR
- **Gray** = cycle boundaries

---

## What this question can and cannot claim

| Can say | Cannot say |
|---|---|
| "Cycles after more sleep tended to have lower RHR" | "Sleep lowers RHR" (that is causation) |
| "In these records" | "In athletes" (one person only) |
| "After harder days, RHR was higher by X bpm on average" | "Training hard is bad" (no outcome like injury or performance) |

## Engineering management connection

Workload allocation and monitoring over time: training is the operational load, and sleep and RHR are monitoring signals. The project shows how to read monitoring data with uncertainty, and how to tell an association apart from evidence strong enough to change a schedule.

---

## Related Notes

- [00_Methods_Overview](../Methods/00_Methods_Overview.md)
- [Variables](../Data/Variables.md)
- [Glossary](Glossary.md)
