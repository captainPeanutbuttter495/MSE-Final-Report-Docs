# Code

Copies of the project's R scripts so the team can get them from this repo. **No data is stored here.** The `.gitignore` blocks `.xlsx`, `.csv` and `.rds`, and the athlete's files are shared privately.

| Script | What it does | Writes |
|---|---|---|
| `R/00_helpers.R` | Packages, folder names, time helpers; sourced by the others | — |
| `R/01_import_audit.R` | Imports the 3 raw WHOOP files and checks them (38/38 checks match) | `outputs/audit/` |
| `R/02_prepare_cycles.R` | One row per cycle, verified previous-cycle link, day type | `data/processed/cycles_prepared.rds` |
| `R/03_eda.R` | EDA on the 992-cycle sample: histograms + skewness, RHR over time, time-term comparison (A/B/C) | `outputs/figures/eda_*.png`, `outputs/tables/eda_*.csv` |

## How to run

1. Make a project folder with `MSE_Final_Report.Rproj` (RStudio: File → New Project → New Directory).
2. Put the athlete's three files (shared privately) in `data/raw/`: `physiological_cycles.xlsx`, `sleep.xlsx`, `workouts.xlsx`.
3. Copy this `R/` folder into the project folder.
4. Open the `.Rproj`, then run `source("R/01_import_audit.R")`, `source("R/02_prepare_cycles.R")` and `source("R/03_eda.R")` in that order.
5. `03_eda.R` stops with an error unless the sample is exactly **992 cycles (411 / 64 / 517)**.

Packages: `readxl`, `dplyr`, `tidyr`, `readr`, `tibble`.

The EDA figures are also in [`_Attachments/`](../_Attachments/) (`eda_*.png`); the results are summarized in [EDA](../Methods/01_EDA/EDA.md).

**The project folder is the source of truth.** If a script changes there, copy it here again.

## AI briefs per role

- [AI_BRIEF_Role_C_Regression](AI_BRIEF_Role_C_Regression.md): paste into your AI assistant before starting the regression (Alonso).
