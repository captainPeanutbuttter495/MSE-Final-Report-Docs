# Decisions Log

Every analysis choice, with its date and reason. Choices that affect a test must be recorded **before** that test is run, so no one can say the groups or window were picked to get a small p-value.

---

| Date | Decision | Why | Where it lives |
|---|---|---|---|
| 2026-11-24 | Use only the three WHOOP spreadsheets, not earlier Apple Health exports | The older exports overlap and their device source is unclear | `CLAUDE.md` |
| 2026-11-24 | The analysis unit is the WHOOP **cycle**, not a calendar day | Cycles start at sleep onset, which fixes the order of sleep, RHR and activity | [Preparation_Pipeline](../Data/Preparation_Pipeline.md) |
| 2026-11-24 | Convert times using **each cycle's own UTC offset** | Six offsets and 60 offset changes occur. 55 of 60 boundaries at a change only line up in absolute time | [Preparation_Pipeline](../Data/Preparation_Pipeline.md) |
| 2026-11-24 | Pair each RHR with the **preceding** cycle's strain and day type, only when that cycle ends exactly where the current one starts | Same-cycle strain happens after RHR, and gaps break "yesterday" | [Research_Question](Research_Question.md) |
| 2026-11-24 | Flag, never drop: long cycles (over 36 h), short cycles (under 12 h), midnight placeholder cycles, one sleep record with a timezone mismatch | Transparency. Thresholds set before any test | [Preparation_Pipeline](../Data/Preparation_Pipeline.md) |
| 2026-11-24 | No imputation. Missing is never treated as zero | Missing sleep or activity is unknown, not zero | [Inclusion_Counts](../Data/Inclusion_Counts.md) |
| 2026-11-24 | Recovery score is **not** an outcome | It may be built from HRV, RHR and sleep, which makes it circular | [Variables](../Data/Variables.md) |
| 2026-11-24 | Device confirmed as **WHOOP** (wearable + app) by the team | Team knowledge. Metric definitions still to verify in WHOOP docs | [Data_Sources](../Data/Data_Sources.md) |
| 2026-11-24 | Keep the **full record** (2023-01-09 to 2026-11-11), not a single month | No single month supports the three-group comparison (at most 32 usable cycles), and picking one invites cherry-picking. Optional check: the longest unbroken stretch (2025-08-16 to 2026-05-30, 289 cycles) | [Inclusion_Counts](../Data/Inclusion_Counts.md) |
| 2026-11-24 | ANOVA groups = **Option B, preceding day type**: Volleyball logged / Other workout, no volleyball / No workout logged | The weightlifting-only group had 23 cycles. Option B gives 411 / 64 / 517 on the same 992 cycles as the regression | [ANOVA](../Methods/03_ANOVA/ANOVA.md) |
| 2026-11-28 | Regression time terms = **linear trend (`time_years`) + calendar month** (Option B). Sensitivity model without month | EDA showed a drift (about −1 bpm/yr) and a sharp yearly pattern (low Jul–Aug, high Sep–Oct). Compared on time terms only, **before** sleep or strain were in any model: month terms beat a smooth sine wave on AIC (5250 vs 5363) and BIC (5319 vs 5387). Every month has 58–115 cycles | [P3_Time_Trend_Decision](../Matthew_Work/P3_Time_Trend_Decision.md) |
| 2026-11-27 | Roles filled: A = Damian Mendez, B = Zakir Rizvi (both self-claimed in the Doc), C = **Alonso Rivera** (assigned by Matthew) | Role C was still unclaimed three days before the deadline, and Alonso was the only member without a role | [Team_Roles](Team_Roles.md) |

---

## Options considered for the ANOVA groups

| Option | Groups | Usable cycles | Verdict |
|---|---|---|---|
| A | Volleyball only / Weightlifting only / Both | 316 / 23 / 95 | Rejected: the weightlifting group is too small |
| **B** | **Volleyball logged / Other workout / No workout logged** | **411 / 64 / 517** | **Chosen** |
| C | Low / Medium / High preceding strain (thirds) | 335 / 331 / 326 | Fallback. It mostly repeats the regression |

## Open decisions

- [x] Time-trend term in the regression: **decided 2026-11-28**, linear trend + calendar month (see table above).
- [ ] Whether to run the optional unbroken-stretch sensitivity check.
- [ ] Whether HRV will be analyzed as a secondary outcome.
- [x] Whether any generic "Activity" sessions are soccer → **No** (athlete, 2026-11-29): early ones are uncorrected auto-detects, later ones are activities with no WHOOP category. **No relabelling;** they stay in "Other workout, no volleyball". See [Questions_for_Athlete](../Matthew_Work/Questions_for_Athlete.md) #8.

---

## Related Notes

- [Assignment_Requirements](Assignment_Requirements.md)
- [ANOVA](../Methods/03_ANOVA/ANOVA.md)
- [Preparation_Pipeline](../Data/Preparation_Pipeline.md)
