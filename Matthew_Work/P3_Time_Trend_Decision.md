# P3: Time-Trend Decision

**Status: decided 2026-11-28: Option B (trend + month), confirmed by Matthew and logged in the [Decisions_Log](../Project/Decisions_Log.md). Remaining: reproduce the comparison in `03_eda.R`, then the hand-off.** Back to [Matthew_Work_Plan](00_Matthew_Work_Plan.md).

---

## Goal

Decide which **time terms** Alonso's regression includes, and record the decision **before** he fits the model.

## Why it matters

- The EDA showed that resting HR has a **slow drift** (down about 1 bpm/year) and a **yearly pattern** (low in July–August, high in September–October). See [Q_and_A_Log](Q_and_A_Log.md) Q13–Q14.
- Volleyball is also seasonal (most logged in September). Without time terms, the regression could give **strain** credit for what is really a **seasonal** change, because both rise in the fall.
- Rubric: "Rigor and methods" (7 pts) is the largest category. A model that accounts for time is part of the rigor.

---

## The options

The regression is always `rhr_bpm ~ sleep_main_h + prev_day_strain + [time terms]`.

| Option | Time terms | Extra terms |
|---|---|---|
| A | Straight-line time (`time_years`) | 1 |
| B | Time + one term per **calendar month** (`month`) | 12 |
| C | Time + one smooth **yearly wave** (a sine and cosine pair) | 3 |

## The check that changed the recommendation

I first recommended **C** because the time plot looked like a smooth wave. Before writing it down, I tested each option on resting HR with **time terms only**: no sleep, no strain. This shows how well each one describes the seasonal pattern itself.

| Model (time terms only) | Extra terms | Adjusted R² | AIC (lower = better) | BIC (lower = better; stricter penalty for extra terms) |
|---|---|---|---|---|
| A: trend only | 1 | 0.088 | 5430.8 | 5445.5 |
| **B: trend + month** | 12 | **0.248** | **5250.3** | **5318.9** |
| C: trend + one wave | 3 | 0.150 | 5362.6 | 5387.1 |
| C with 2 waves | 5 | 0.202 | 5301.4 | 5335.7 |
| C with 3 waves | 7 | 0.219 | 5282.7 | 5326.8 |

*Source: R check on the 992-cycle sample, 2026-11-28. **Reproduced in `R/03_eda.R` §5 on 2026-11-29** → `outputs/tables/eda_time_models.csv` and `outputs/figures/eda_season_fit.png`. Option C's wave is `sin`/`cos(2π · day-of-year / 365.25)`, with day of year from `start_local`. Using `time_years` for the wave instead gives AIC 5362.9, so the day-of-year version is the one that matches. Trend under A / B / C: −0.97 / −0.97 / −1.07 bpm per year. In the script's plot, C's average predictions for July and August are 39.9 and 40.1 bpm (observed 38.4 and 36.9). The earlier Console figure (~40.5 and 41) was read off a differently drawn curve; the conclusion is the same.*

![Observed monthly RHR vs options B and C](../_Attachments/P3_season_fit.png)

**What the plot shows:** the real pattern (black) isn't a smooth wave. It drops **sharply** in July–August and **jumps** in September–October. One smooth wave (red, C) can't bend that fast: it puts the low point in **May** and misses the summer dip almost completely (it predicts about 40.5 and 41 bpm in July and August against an observed 38.4 and 36.9). The month terms (blue, B) follow the real pattern closely.

**Why B wins even with 12 terms:**
- **BIC**, which charges the most for extra terms, still prefers B over every version of C.
- Every month has plenty of data: **58 to 115 cycles** each. With 992 cycles, 12 extra terms is not overfitting.
- The **trend estimate barely changes**: about −1.0 bpm/year under A, B or C. So the choice is about handling the season, not about the drift.

## Recommendation: **Option B**

```r
s$time_years <- as.numeric(difftime(s$start_utc, min(s$start_utc), units = "days")) / 365.25
s$month <- factor(format(s$start_local, "%m"))   # "01" ... "12"
m1 <- lm(rhr_bpm ~ sleep_main_h + prev_day_strain + time_years + month, data = s)
```

- `time_years`: years since the first cycle. Its coefficient is the slow drift (bpm per year).
- `month`: R turns the factor into 11 indicator terms, with January as the reference. Each coefficient is "how much higher or lower that month runs than January, after the trend".
- `start_local` is used for the month because the season is about the athlete's **local calendar**. `start_utc` is used for elapsed time.

**Sensitivity check for Alonso:** also fit the model **without** month (Option A) and report both. If the sleep and strain coefficients barely change, the result doesn't depend on how the season is handled. If they change a lot, that is a finding worth discussing.

---

## Trade-offs

| | Gain | Cost |
|---|---|---|
| **B (chosen)** | Captures the real shape, including the sharp summer dip; best AIC and BIC; easy to explain ("each month gets its own average") | 12 terms instead of 3. Month terms also absorb part of the **volleyball season**, so strain's coefficient reflects mostly **day-to-day** differences *within* a month (see Defense Q5) |
| C | Fewer terms, smooth, elegant | Misses the summer dip; puts the low in the wrong month; leaves seasonal variation that sleep or strain might pick up |
| A | Simplest | Ignores the season entirely |
| (not considered) Year terms | — | Coverage is uneven (2024 is only January–July), so year averages mix in which months each year has. One trend line across all years avoids that |

---

## How to defend it (likely Q&A questions)

**Q1. Why include time at all?**
Resting HR drifted down about 1 bpm/year and follows a yearly pattern. Strain and volleyball are also seasonal. Without time terms, strain could get credit for a seasonal change.

**Q2. Why month terms and not a smooth wave?**
We tested both. The pattern isn't smooth: it drops sharply in July–August and jumps in September–October. A single wave puts the low in May and misses the summer dip. Month terms follow the real pattern, and they win on AIC and BIC.

**Q3. Isn't 12 extra terms overfitting?**
No. We have 992 cycles, and every month has at least 58. BIC, the criterion that penalizes extra terms most heavily, still prefers month terms over every smooth-wave version.

**Q4. Did you pick the model that gave significant results?**
No. We compared models with **time terms only**, before sleep or strain were in the model, and we recorded the choice before the regression was fitted. The choice could not be tuned to make sleep or strain look significant.

**Q5. Don't month terms absorb part of the training effect?**
Partly, yes, and that's deliberate. With month terms, strain's coefficient compares hard and easy days **within the same time of year**. That's a cleaner answer to "does yesterday's strain go with today's resting HR?" than one mixed with the season. It's the conservative choice: we would rather give strain too little credit than credit it with the season. The model without month is reported as a sensitivity check.

**Q6. Why calendar month and not "in season / off season"?**
We don't have a verified competition calendar for the athlete. Calendar month is objective, and it doesn't require guessing the season dates.

**Q7. Does this fix the problem that nearby days are similar?**
No. Time terms remove the slow drift and the yearly pattern. Consecutive days are still alike: residuals one cycle apart correlate at about **0.29**, measured with the trend + one-wave model. That is **serial dependence**, and it's handled separately in Alonso's serial-dependence check.

---

## Steps

- [x] Compare A, B and C on resting HR with time terms only (2026-11-28).
- [x] **Matthew confirmed Option B** (2026-11-28).
- [x] Logged in [Decisions_Log](../Project/Decisions_Log.md); open decision closed.
- [x] [Regression](../Methods/04_Regression/Regression.md) note updated with the formula and the sensitivity model.
- [x] Put the comparison in `03_eda.R`, so the numbers above are reproducible (2026-11-29, §5).
- [ ] Hand-off message to Alonso (and Damian).

## Check yourself

<details>
<summary>Why did the recommendation change from C to B?</summary>

The check showed the seasonal pattern is a sharp summer dip and fall jump, not a smooth wave. One wave puts the low in May and misses July–August. Month terms follow the real shape and score better on AIC and BIC, even after the penalty for their extra terms.

</details>

<details>
<summary>Why is it OK to choose the time terms by looking at model fit?</summary>

Because only the time terms were compared, with no sleep or strain in the model, and the choice is recorded before the regression is fitted. Choosing by fit on the variables you are testing would be cherry-picking; this is not.

</details>

<details>
<summary>What is the cost of month terms for interpreting strain?</summary>

They absorb part of the seasonal volleyball pattern, so strain's coefficient mostly reflects day-to-day differences within a month. It's a more conservative estimate of the strain effect.

</details>
