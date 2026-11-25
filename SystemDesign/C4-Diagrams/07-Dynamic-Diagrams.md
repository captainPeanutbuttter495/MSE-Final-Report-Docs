# C4 Model - Dynamic Diagrams

Runtime behaviour of the pipeline: running the audit, running the preparation, linking one cycle across a timezone change, and a number travelling into the report.

Every message sits inside a dark `rect` block, because the shared init line renders message text white.

---

## 1. Running the audit

```mermaid
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
sequenceDiagram
    actor Team
    participant A as 01_import_audit.R
    participant H as 00_helpers.R
    participant Raw as data/raw
    participant Out as outputs/audit

    rect rgb(40, 85, 140)
    Note over Team,Out: Setup and integrity
    Team->>A: Rscript R/01_import_audit.R
    A->>H: source helpers
    A->>Raw: md5sum before
    A->>Raw: read_excel x3
    Raw-->>A: 1065, 1116, 806 rows
    end

    rect rgb(46, 110, 70)
    Note over A,Out: Checks
    A->>A: dims, duplicates, keys, sleep agreement
    A->>A: missingness, time audit, activities
    A->>Out: missingness, gaps, activity csv files
    end

    rect rgb(95, 95, 95)
    Note over Team,Out: Wrap-up
    A->>Raw: md5sum after, compare
    A->>Out: claim_checks.csv, audit_log.txt
    A-->>Team: 38 checks, 38 MATCH, 0 DIFF
    end
```

### Legend

- **Blue** = setup and reading
- **Green** = checks
- **Gray** = wrap-up and summary

---

## 2. Running the preparation

```mermaid
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
sequenceDiagram
    actor Team
    participant P as 02_prepare_cycles.R
    participant Raw as data/raw
    participant Proc as data/processed
    participant Tab as outputs/tables

    rect rgb(40, 85, 140)
    Note over Team,Tab: Build cycle rows
    Team->>P: Rscript R/02_prepare_cycles.R
    P->>Raw: read_excel x3
    P->>P: cycles with absolute times, sleep hours
    P->>P: aggregate workouts per cycle, day type
    P->>P: summarise naps
    P->>P: left join, assert 1065 rows
    end

    rect rgb(46, 110, 70)
    Note over P,Tab: Flags and links
    P->>P: flag long, short, midnight, mismatch, in progress
    P->>P: sort by start_utc, link preceding cycle
    end

    rect rgb(95, 95, 95)
    Note over Team,Tab: Write
    P->>Proc: cycles_prepared.csv and .rds
    P->>Tab: inclusion_counts, link_reasons, training_groups, data_dictionary
    P-->>Team: prepare_log.txt
    end
```

### Legend

- **Blue** = building one row per cycle
- **Green** = flags and links
- **Gray** = writing outputs

---

## 3. Linking one cycle across a timezone change

Example from the audit spot-check: the cycle starting 2023-02-09 00:53 at UTC-08:00, whose predecessor was recorded at UTC-05:00.

```mermaid
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
sequenceDiagram
    participant Prev as Previous cycle UTC-05
    participant Cur as Current cycle UTC-08
    participant Rule as Link rule

    rect rgb(140, 50, 50)
    Note over Prev,Rule: Naive local comparison (rejected)
    Prev->>Rule: end 2023-02-09 03:53 local
    Cur->>Rule: start 2023-02-09 00:53 local
    Rule-->>Rule: looks like a 3 h overlap, not linked
    end

    rect rgb(46, 110, 70)
    Note over Prev,Rule: Absolute time (used)
    Prev->>Rule: end 03:53 plus 5 h = 08:53 UTC
    Cur->>Rule: start 00:53 plus 8 h = 08:53 UTC
    Rule-->>Rule: boundaries meet, prev length normal
    Rule-->>Cur: linked, copy prev strain and day type
    end
```

### Legend

- **Red** = the naive method that breaks at timezone changes
- **Green** = the absolute-time method the pipeline uses

---

## 4. A number travelling into the report

```mermaid
%%{init: {'theme': 'base', 'flowchart': {'useMaxWidth': true}, 'themeVariables': {'primaryColor': '#438DD5', 'primaryTextColor': '#fff', 'lineColor': '#666', 'fontSize': '14px'}}}%%
sequenceDiagram
    participant R as R script
    participant Out as outputs
    actor Team
    participant MD as opening_sections.md
    participant Doc as Google Doc

    rect rgb(40, 85, 140)
    Note over R,Doc: Produce and check
    R->>Out: write table, for example inclusion_counts.csv
    Team->>Out: read the value and its log
    Team->>Team: spot-check against the data
    end

    rect rgb(46, 110, 70)
    Note over R,Doc: Write
    Team->>MD: cite the value with its source file
    Team->>Doc: copy the checked sentence
    end

    rect rgb(140, 50, 50)
    Note over R,Doc: Never
    Team--xDoc: a number no script produced
    end
```

### Legend

- **Blue** = producing and checking a value
- **Green** = writing it into the report
- **Red** = what is not allowed

---

## Related Notes

- [04-Component-Pipeline](04-Component-Pipeline.md)
- [06-Code](06-Code.md)
- [Preparation_Pipeline](../../Data/Preparation_Pipeline.md)
