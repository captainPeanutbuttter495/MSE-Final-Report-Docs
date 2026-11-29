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

### Q7. Which is most lopsided: resting HR, sleep hours, or previous-day strain? ⏳ (pending the other two histograms)
- **Your answer:** resting HR, because working out more makes the heart stronger.
- **Answer:** to be confirmed once you've plotted sleep and strain.
- **Note on the reasoning:** "lopsided" is about the **shape** of the values, not their level. A stronger heart explains why the athlete's RHR is *low* (around 40). Shape is about whether the values pile up on one side with a long tail on the other.

### Q8. Describe the shape of the resting-HR histogram. ✅
- **Your answer:** peaked around 40, skewed right, one hump on the left, a thin tail of outliers around 50 to 60.
- **Answer:** correct. From R on the 992 cycles: median **41 bpm**, middle half **39 to 43**, min 32, max **64**. Skewness is **+1.58** (0 = symmetric; above +1 = strongly right-skewed). 26 cycles are above 50 bpm and 5 are above 60.
![Resting HR histogram, 992 cycles](../_Attachments/P2_hist_rhr.png)

*Figure: `hist(s$rhr_bpm, breaks = 30)`. The dashed line is the median (41 bpm). Most cycles fall between 35 and 45 bpm, and a thin tail runs out to 64. Image made in R on 2026-11-28; the final figure will come from `03_eda.R`.*

- **Why it matters:** a long right tail means a few high values can pull a **Pearson** correlation. Damian should report **Spearman** too. These high values are **flagged, not deleted**: they might be illness, travel or a bad night, and they are real data.

---

## Concepts explained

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

