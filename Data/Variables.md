# Variables

Analysis variables in `data/processed/cycles_prepared.csv`. The full dictionary is `outputs/tables/data_dictionary.csv`.

---

## Used in the analyses

| Variable | Source column | Unit | Role |
|---|---|---|---|
| `rhr_bpm` | Resting heart rate (bpm) | beats per minute | **Primary outcome** |
| `hrv_ms` | Heart rate variability (ms) | milliseconds (statistic to verify) | Secondary outcome |
| `sleep_main_h` | Asleep duration (min) / 60 | hours | Predictor |
| `prev_day_strain` | Previous cycle's Day Strain | WHOOP strain score, unitless (scale to verify) | Predictor |
| `prev_day_type` | Previous cycle's logged workouts | Volleyball logged / Other workout, no volleyball / No workout logged | ANOVA grouping |
| `start_utc`, `end_utc` | Cycle start / end + timezone | UTC time | Ordering, linking, time trend |

## Supporting fields

| Variable | Meaning |
|---|---|
| `day_strain` | This cycle's strain. Happens **after** this cycle's RHR, so it is only used as next cycle's predictor |
| `day_type` | This cycle's day type, the source of `prev_day_type` |
| `n_workouts`, `workout_min_total` | Logged sessions and minutes in the cycle (minutes NA when none logged) |
| `has_volleyball`, `has_weightlifting`, `has_other`, `other_activities` | Activity indicators |
| `n_naps`, `nap_min_total` | Naps, kept separate from main sleep |
| `link_reason`, `prev_linked`, `boundary_diff_sec` | Whether "yesterday" is known, and why not |
| `flag_*` | Audit flags (see [Preparation_Pipeline](Preparation_Pipeline.md)) |
| `recovery_pct` | WHOOP Recovery. Descriptive only, never an outcome |
| `train_group`, `prev_train_group` | The rejected Option A grouping, kept for reference |

## Not used

Skin temperature, blood oxygen, sleep stages, energy, workout heart-rate zones. They are available but outside the question.

<details>
<summary>Check yourself: why is Recovery score not the outcome?</summary>

WHOOP may build Recovery partly from HRV, resting HR and sleep. Predicting it from sleep would partly predict a number from its own ingredients (circular).

</details>

---

## Related Notes

- [Research_Question](../Project/Research_Question.md)
- [Inclusion_Counts](Inclusion_Counts.md)
- [06-Code](../SystemDesign/C4-Diagrams/06-Code.md)
