# Q&A Log

Every question asked while working through the phases, with Matthew's answer, the correct answer, and **why**. It also records the concepts explained along the way. Newest entries at the bottom of each phase. Use it to study for the presentation Q&A.

Back to [Matthew_Work_Plan](00_Matthew_Work_Plan.md).

**Status key:** ✅ right · 🟡 partly right · ❌ not right · ⏳ not answered yet / pending a result

---

## P1: Roles update

### Q1. Which of your phases can't you finish without teammates, and whose work does each one need? ⏳
- **Your answer:** (not answered yet)
- **Answer:** P8, the reviews, needs Damian's correlation script, Zakir's ANOVA script and Alonso's regression script. P9, `run_all.R`, needs all three scripts in `R/`. Everything else is yours alone.
- **Why:** you are the integrator. You can only check and combine work that exists.

### Q2. Which teammates are waiting on you, and for what? ⏳
- **Your answer:** (not answered yet)
- **Answer:** Damian needs the EDA distributions to choose between Pearson and Spearman. Alonso needs the time-trend decision (P3) before he fits the regression.
- **Why:** both choices must be made **before** running the test. Choosing a method after seeing the p-value is a form of cherry-picking. That is why P2 and P3 come first.

---

## P2: EDA script

### Q3. Why look at the data (EDA) before running any test? ⏳
- **Your answer:** (not answered yet)
- **Answer:** to see its shape and problems first: skew, outliers, trends, gaps.
- **Why:** these change which test fits and how to read it. Choosing a test after looking at plots is good practice; choosing it after seeing p-values is not.

### Q4. Why does a time trend in RHR matter for Alonso's regression? ⏳
- **Your answer:** (not answered yet)
- **Answer:** if RHR and a predictor both drift over the years, they look related only because they share the drift. A time term in the model separates the slow drift from the day-to-day effect.
- **Why:** without it, the regression could credit sleep or strain with a change that really comes from, say, fitness changing over four years.

### Q5. What are the reasons a cycle could be missing `prev_day_type`? 🟡
- **Your answer:** the device was not worn, or the athlete forgot it.
- **Answer:** not wearing the device explains the gaps and most of the **66 missing resting HRs** (no sleep recorded, so nothing to measure RHR from; we can't confirm the cause). But the **35 missing day types** are a *linking* problem. Checked in R:
  - **20**: the cycle comes right after a gap, so there is no "yesterday".
  - **14**: the previous cycle was unusually long (over 36 h) or short (under 12 h), so it isn't a normal "yesterday".
  - **1**: the very first cycle in the record.
- **Why:** `prev_day_type` is only filled when the previous cycle ends exactly where this one starts and has a normal length. That rule keeps "yesterday" honest.

### Q6. Why do 66 + 35 not add up to the 73 cycles dropped? ✅ (explained)
- **Answer:** 28 cycles are missing **both** values, so each count includes them. 66 + 35 − 28 = 73, and 1,065 − 73 = 992.
- **Why:** when two filters overlap, you can't add the counts. Checked with `sum(is.na(d$rhr_bpm) & is.na(d$prev_day_type))` = 28.

### Q7. Which is most lopsided: resting HR, sleep hours, or previous-day strain? ✅
- **Your answer:** resting HR, because working out more makes the heart stronger.
- **Answer:** **resting HR.** Skewness: RHR **+1.58** (strong right tail), sleep **−0.32** (slight left tail), strain **−0.06**. Strain has almost no skew, but it is **not** a bell shape; it has two humps (see Q11).
- **Why:** only RHR has a long one-sided tail. Lesson: a skewness number near 0 doesn't mean "normal". Always look at the plot too.
- **Note on the reasoning:** "lopsided" is about the **shape** of the values, not their level. A stronger heart explains why the athlete's RHR is *low* (around 40). Shape is about whether the values pile up on one side with a long tail on the other.

### Q8. Describe the shape of the resting-HR histogram. ✅
- **Your answer:** peaked around 40, skewed right, one hump on the left, a thin tail of outliers around 50 to 60.
- **Answer:** correct. From R on the 992 cycles: median **41 bpm**, middle half **39 to 43**, min 32, max **64**. Skewness is **+1.58** (0 = symmetric; above +1 = strongly right-skewed). 26 cycles are above 50 bpm and 5 are above 60.
![Resting HR histogram, 992 cycles](../_Attachments/P2_hist_rhr.png)

*Figure: `hist(s$rhr_bpm, breaks = 30)`. The dashed line is the median (41 bpm). Most cycles fall between 35 and 45 bpm, and a thin tail runs out to 64. Image made in R on 2026-11-28; the final figure will come from `03_eda.R`.*

- **Why it matters:** a long right tail means a few high values can pull a **Pearson** correlation. Damian should report **Spearman** too. These high values are **flagged, not deleted**: they might be illness, travel or a bad night, and they are real data.

### Q10. Describe the shape of the main-sleep histogram. 🟡
- **Your answer:** peak at about 8 hours, mostly symmetric, no spikes.
- **Answer:** mostly symmetric is right, and there are no spikes. But the peak is at about **6.5–7 hours**, not 8. The tallest bar is 6.5–7 h, the median is **6.7 h**, and the mean is **6.5 h**. There is a **slight tail to the left**: **69 nights under 4 hours**, against only 14 over 10 hours. Skewness is **−0.32**, close to symmetric.
- **How to read the peak:** find the tallest bar, then read the x-axis under its **middle**, not its right edge.
- **Why it matters:** sleep is close enough to symmetric that it won't distort a correlation much. The short nights are real (late games, travel), so they are kept.

![Main sleep histogram, 992 cycles](../_Attachments/P2_hist_sleep.png)

*Figure: `hist(s$sleep_main_h, breaks = 30)`. The dashed line is the median (6.7 h).*

### Q11. What is WHOOP Strain, and how do you read its histogram? ✅ (explained)
- **Your question:** you didn't know what strain is or how it's measured.
- **What Strain is** (from WHOOP's own pages, see sources):
  - A score from **0 to 21** for how much load the body was under during the **whole cycle**: the full day, not only workouts.
  - It is built from **time spent in your personal heart-rate zones**. The zones are set from **heart-rate reserve** (max HR minus resting HR), so the same HR counts as harder for someone with a lower max. Strain only starts adding up above about **30% of heart-rate reserve**, so sitting still adds almost nothing.
  - The scale is **non-linear (logarithmic)**: going from 0 to 10 is much easier than going from 10 to 20. A 20 is not "twice" a 10.
  - **21** is the theoretical ceiling: your max HR for 24 hours straight.
  - Newer WHOOP material says Strain also counts **muscular load** (for example lifting). The older support article describes it as heart rate only. **To verify in P6** which version applies to this athlete's 2023–2026 data.
- **Reading the histogram:**
  - **Two humps**, not one. A big hump around **4–6** (days without much training) and a broad hump around **12–16** (training days). Medians by previous day type: no workout **7.3**, other workout **12.7**, volleyball **15.7**.
  - **No pile-up at 0.** Only 5 cycles are exactly 0. Even a "no workout logged" day has walking, stairs and everyday activity, so strain is rarely zero. This matches the Intro: "no workout logged" doesn't mean "rest".
  - **A pile-up at 20–21** at the top of the scale: very hard days, near WHOOP's ceiling. They're flagged, not removed; to look at during review.
  - **Frequency** (y-axis) = how many cycles had a previous-day strain in that bin.
- **Why it matters:**
  - For Damian: two humps mean strain mostly separates "easy days" from "training days". A scatterplot of RHR against strain will show two clouds, so he should describe that and use Spearman too.
  - For Alonso: a regression predictor **does not** need to be bell-shaped. What matters later is the *residuals*.
  - For Zakir: day type and strain overlap a lot (7.3 vs 12.7 vs 15.7). If his ANOVA finds a difference, it may really be a strain difference, and Alonso's regression helps tell the two apart.

![Previous-day strain histogram, 992 cycles](../_Attachments/P2_hist_strain.png)

*Figure: `hist(s$prev_day_strain, breaks = 30)`. The dashed line is the median (12.4).*

**Sources (WHOOP's own pages, retrieved 2026-11-28; recheck in P6):**
- [WHOOP Strain (support article)](https://support.whoop.com/hc/en-us/articles/360019453214-WHOOP-Strain)
- [How does WHOOP Strain work?](https://www.whoop.com/us/en/thelocker/how-does-whoop-strain-work-101/)
- [WHOOP Strain: 15 Questions](https://www.whoop.com/us/en/thelocker/ask-us-anything-strain/)
- [Why is my Strain 0.0?](https://support.whoop.com/hc/en-us/articles/360037988693-Why-is-my-Strain-0-)

### Q12. In one sentence, why does the strain histogram have two humps? ⏳
- **Your answer:** (not answered yet)
- **Answer:** the cycles come from two kinds of previous day. Easy days give strain around 4–6, training days give 12–16, and few days fall in between.
- **Why:** a histogram of a mix of two groups shows each group's hump. Medians by previous day type: none 7.3 / other 12.7 / volleyball 15.7.

### Q13. Across 2023–2026, does the athlete's resting HR go up, go down, or stay flat? ✅
- **Your answer:** down. The athlete transferred to CSUN into a more demanding division, trains more, and has been doing it longer. Resting HR depends on diet and activity level (as in your own data).
- **Answer:** **down, slightly.** Mean RHR by year: 2023 **43.1**, 2024 **40.6**, 2025 **40.9**, 2026 **39.4** bpm. A straight line through all 992 cycles falls about **1 bpm per year**.
- **Caution:** 2024 only covers January to July, because of the gap, and summer months run low (see Q14). So the yearly means partly reflect *which months* each year has. Comparing years with uneven coverage can mislead.
- **Why it matters:** this drift is what Alonso's regression needs to account for (Q4). Your reasons (more training, a longer athletic career) are plausible, but the data can't confirm *why*. In the report it's "RHR drifted down", not "training made RHR drop".

### Q14. What do you see in the resting-HR-over-time plot? 🟡 (good reading; one detail fixed, one hypothesis checked)
- **Your answer:**
  1. A gap from late 2024 to about mid-2025.
  2. It looks like a cosine wave: higher at the start of the year, dips mid-year, rises again.
  3. Your guess: on-season vs off-season. In summer they play more volleyball, which keeps them fitter.
- **Answer:**
  1. **Gap:** the largest gap runs from **July 10, 2024 to March 2, 2025** (about 235 days). It starts mid-2024, not at the end of 2024, and ends in early 2025, not mid-2025. A second gap runs from late July to early September 2023 (about 43 days).
  2. **Cosine wave: right.** Mean RHR by calendar month (all years together) is lowest in **July (38.4)** and **August (36.9)**, then jumps in **September (42.1)** and **October (43.8)**. That is a **seasonal pattern**: a repeating yearly cycle on top of the slow drift.
  3. **Your explanation doesn't match the data.** Volleyball is logged on only **24% (July)** and **33% (August)** of days, close to the lowest of the year. It peaks in **September (69%)**, the same month RHR jumps. So the low-RHR summer is a *lighter* volleyball period, and RHR rises when the volleyball season ramps up. That fits the **short-term fatigue** idea (hard days push RHR up the next morning). Rest and lower stress in summer, and school starting in the fall, are other possible explanations. Description only, not proof.
- **Also visible:** fall 2023 (September–November) has many of the highest values. **14 of the 26** cycles above 50 bpm fall in those three months. We don't know why (new team? illness? travel?). Flag it; don't explain it away.
- **Why it matters:**
  - The regression needs to handle **both** the slow drift **and** the yearly wave. Otherwise sleep or strain may get credit for a seasonal change. That's the P3 decision.
  - Repeated nearby days look alike (late-summer cycles are all low). That is **serial dependence**: 992 cycles are not 992 independent pieces of evidence.

| Month | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Mean RHR (bpm) | 41.2 | 40.7 | 40.7 | 40.9 | 39.9 | 41.7 | **38.4** | **36.9** | 42.1 | **43.8** | 41.8 | 42.9 |
| % cycles after volleyball | 59 | 34 | 57 | 39 | 23 | 39 | 24 | 33 | **69** | 48 | 48 | 16 |
| Mean prev-day strain | 13.0 | 11.4 | 12.4 | 11.3 | 10.7 | 13.1 | 10.6 | 11.8 | 13.2 | 12.3 | 11.5 | 10.3 |

![Resting HR over time, 992 cycles](../_Attachments/P2_rhr_over_time.png)

*Figure: `plot(s$start_utc, s$rhr_bpm)`. Each dot is one cycle. Note the empty stretch from mid-2024 to March 2025, the summer dips, and the high cluster in fall 2023.*

---

## P3: Time-trend decision

### Q15. Which time terms should Alonso's regression include: A (trend), B (trend + month) or C (trend + one yearly wave)? ✅ (decided: B)
- **Your answer:** C at first, following my recommendation. After the check: **B** (confirmed 2026-11-28).
- **Answer after checking:** **B.** I tested all three on resting HR with time terms only. One smooth wave puts the low point in May and misses the sharp July–August dip. Month terms follow the real pattern and win on AIC (5250 vs 5363) and BIC (5319 vs 5387), even after the penalty for extra terms.
- **Why the recommendation changed:** C was based on how the plot looked. The check showed the shape isn't a smooth wave. Lesson: test the assumption before writing it down. Full trade-offs and defense: [P3_Time_Trend_Decision](P3_Time_Trend_Decision.md).

---

## Concepts explained

### AIC and BIC
Scores for comparing models fitted to the **same data**. Both reward fitting the data well and charge a penalty for every extra term. **Lower is better.** BIC charges more per term than AIC, so if BIC still prefers the bigger model, the extra terms are pulling their weight.

### Factor (categorical) terms in a regression
`month` as a factor gives each month its own average. R uses one month (January) as the reference and adds one indicator term for each of the other 11. Each coefficient is "how much higher or lower than January".

### Trend vs seasonality
- **Trend:** a slow, one-direction change over the whole record (RHR falls about 1 bpm/year).
- **Seasonality:** a pattern that repeats every year (low in July–August, high in September–October).
- A time plot can show both at once. A model may need a term for each.

### What is `d`?
The prepared table: one row per WHOOP cycle (about a day), 43 columns, made by `R/02_prepare_cycles.R`. `s` is the 992-cycle analysis sample taken from it.

### Histogram
Splits the values into bins and draws a bar for how many fall in each one. It shows the shape: where the values pile up, how spread out they are, whether there is a tail, and whether any values sit far from the rest.

### Skewness
A number for lopsidedness. **0** = symmetric. **Positive** = long tail to the right (a few unusually high values). **Negative** = long tail to the left. Rough guide: under 0.5 in size is close to symmetric, and above 1 is strongly skewed.

### Pearson vs Spearman
- **Pearson** measures how well the points fit a straight line. Extreme values can pull it a lot.
- **Spearman** first replaces each value by its rank (1st, 2nd, 3rd…) and then correlates the ranks. Extreme values matter much less, and it detects any steady up-or-down relationship, not only straight lines.
- With a skewed variable, report both. If they agree, the result does not depend on a few extreme cycles.

### Long-term fitness vs short-term fatigue (from your own health data)
- Your own resting HR in the Health Connect app was about **78–80** earlier this year, when you ate more carefully and exercised more. It is about **85–95** now. That is the **long-term** effect: fitness and lifestyle shift resting HR over weeks and months.
- Our question is **short-term**: does a hard day *yesterday* go with a higher RHR *today*? Short-term fatigue can push RHR **up** for a day, even though training lowers it in the long run. The two effects point in opposite directions and play out over different time scales.
- This is also why the **time trend** (Q4) matters. Long-term changes in the athlete's fitness over four years would show up as drift in RHR.
- **Device note:** different devices (Pixel Watch / Health Connect vs WHOOP) compute "resting HR" in their own ways and at different times of day. WHOOP takes it during sleep. Compare trends within one device, not raw numbers across devices.

---

## P7 preview: Data source

### Q9. Is the WHOOP data yours? ✅ (answered 2026-11-28)
- **Your answer:** no. It is the athlete's data, collected through your research project.
- **Why it matters:** the Data Description must say where the data came from and that it was used with permission. The placeholder `[PLACEHOLDER: source and permission details]` can now say "supplied by an athlete participant in a research project", plus whatever permission/consent applies. That is P7; we'll write it then.

