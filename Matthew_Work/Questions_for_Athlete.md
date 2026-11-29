# Questions for the athlete (meeting Sun 2026-11-29)

Extra questions for the MSE 362 project, to ask at the end of the Smart-Clothing meeting (see `Smart-Clothing-Docs/Tickets/Senior_Design/Chris_Feedback_Tuning/Questions_For_Chris.md`). **Confirm first that the WHOOP export used in this project is his.** Back to [Matthew_Work_Plan](00_Matthew_Work_Plan.md).

**Ground rules**
- His answers are **context for the write-up**, not new data. They don't change the sample or the logged model decisions ([Decisions_Log](../Project/Decisions_Log.md)): the month terms stay even if he gives us a season calendar.
- Write down his words, and where an answer is unclear, leave it blank. Don't guess.
- The report names him only if he agrees. The default is "a collegiate volleyball athlete".

If time is short, ask the five marked **must ask**. That takes about 5 minutes.

---

## 1. Permission (must ask): for P7, Data Description

1. **(must ask)** Can we use your WHOOP export (2023–2026) in a **class report and presentation for MSE 362** at CSUN? This is separate from the Smart-Clothing consent. yes / no
2. **(must ask)** How should we describe you: anonymous ("a collegiate volleyball athlete"), or by name? Is it OK to say you play volleyball at CSUN and transferred in?

## 2. The data itself: fills the "UNCONFIRMED" placeholders

3. **(must ask)** Is all of it **your own data**, from one account, with nobody else wearing the strap?
4. Which **WHOOP model** did you use (4.0, 5.0, MG)? Did you **change devices** or straps between 2023 and 2026, and roughly when? *(A device change could shift resting HR.)*
5. **(must ask)** Why is there **no data from July 2024 to March 2025**? (Stopped wearing it, lost or broken strap, membership lapsed, the transfer?) And the shorter gap from **late July to early September 2023**?
6. Do you usually wear it **every night**? When it's missing, is that charging, forgetting, or taking it off on purpose? *(66 cycles have no resting HR.)*

## 3. Training logs: for Zakir's ANOVA and Damian's correlation

7. **(must ask)** Do you **log every practice and lift** in WHOOP, or only some? Does WHOOP auto-detect any of them? *(This decides how much "no workout logged" can be trusted to mean a lighter day.)*
8. What are the sessions logged as just **"Activity"**: soccer, pickup games, something else? *(Open item in the Decisions Log; no relabelling unless he says.)*
9. Are your **highest-strain days (20–21)** usually match days or tournaments?

## 4. Context for the time pattern: for P4 and the Discussion

10. When did you **transfer to CSUN**, and what level did you play before?
11. Roughly, what does your **year look like**: preseason, competitive season, off-season, summer? *(Resting HR is lowest in July–August and jumps in September–October.)*
12. Anything unusual in **fall 2023** (September–November): illness, a move, a new team, heavy stress? *(14 of the 26 nights above 50 bpm fall then. Ask only if he's comfortable; it's fine to skip.)*
13. Do the **timezone changes** come from away games and travel, or something else?
14. Did you ever **change your sleep or training because of WHOOP's scores**? *(If so, sleep and strain partly respond to the scores. That's a limitation to mention.)*

---

## Answers (meeting 2026-11-29)

*Paraphrased from Matthew's meeting transcript (the transcript itself is not stored here). ⚠️ = not asked or unclear: don't fill it by guessing.*

| # | Answer | Goes into |
|---|---|---|
| 1 | ⚠️ **Not asked.** Still needed: permission to use the export in the MSE 362 report and presentation | P7 Data Description: permission |
| 2 | ⚠️ **Not asked.** Default stays "a collegiate volleyball athlete" until he agrees to more | P7: how he is described |
| 3 | **Yes:** all his own data, one account, nobody else wore the strap | P7: participant count = 1 |
| 4 | WHOOP only, no other device. Model not asked (⚠️). **He got a new WHOOP in March 2025** after losing the old one, so the device changed at the big gap. Worn on the **bicep** | P7: device; Discussion: possible device shift across the 2024–25 gap |
| 5 | **Jul 2024 → Mar 2025:** he lost the WHOOP, the membership expired that summer and he didn't renew, then got a new one in March 2025. Jul–Sep 2023 gap: ⚠️ not asked | P7: reason for gaps |
| 6 | Tries to wear it all the time, including overnight (charges it on the arm). Missing nights: the sensor flipped toward the bed during sleep, taken off for formal events, or forgot to put it back on | P7: missing data (supports "not worn / no reading", not random) |
| 7 | **Auto-detect is turned off;** he enters workouts manually and estimates **over 95%** are logged, with some practices forgotten. Early on (first year), some auto-detected sessions may be left uncorrected | Zakir (ANOVA): "No workout logged" is mostly reliable but not certain → keep the wording "no workout **logged**" |
| 8 | "Activity" is **not** soccer. Early ones (first year) are probably auto-detects he never relabelled; later ones are things with no WHOOP category (e.g. boxing or wrestling with his brother) | [Decisions_Log](../Project/Decisions_Log.md) open item → closed: no relabelling |
| 9 | Indoor volleyball peaks at about **18–19** strain. The **highest days (20–21) are beach volleyball tournaments or pickup days** | EDA (P4): strain pile-up at 20–21. ⚠️ Open: the export has **no separate beach category** (only "Volleyball", 584 sessions), so beach sessions are probably inside "Volleyball logged". Confirm by text |
| 10 | First semester at CSUN was **fall 2022** (club volleyball before), so all data are from college. From about spring 2023 to spring 2024 he **deliberately improved his sleep and recovery habits**; he thinks the RHR drop reflects better sleep habits more than cardio | Discussion: drift (behavior change, not only fitness) |
| 11 | **Competitive season** Jan → late Apr/early May. **Summer** (May → Aug) = off-season with **lots of beach volleyball** → his cardio is best by late summer. Back to school **late August**, practices start **September**; **preseason Sep → Nov** (5 practices + 3 lifts a week) plus rising school stress and later nights. Break from the last week of Nov to the last week of Dec; first practice Dec 30 | Discussion: season pattern (low Jul–Aug, jump Sep–Oct) |
| 12 | Matthew asked whether fall 2023 was a "new beginning" (new team, started WHOOP); he agreed. ⚠️ **Treat as unconfirmed:** the question was leading, and his first semester was fall 2022, not 2023 | Discussion: fall 2023 cluster stays "cause unknown" |
| 13 | ⚠️ Not asked (timezones / travel). He mentioned late returns from away games (e.g. back at 1–1:30 am), which lower sleep that night | Data Description: offsets |
| 14 | **Yes:** he used WHOOP's journal feature ("these activities help/hurt your sleep") and **changed habits** because of it (e.g. reading before bed) | Limitations: sleep partly responds to WHOOP feedback |

**Other context he gave (for the Discussion, not data):** he puts nighttime sleep first and uses naps only as short boosts (matches our main-sleep-only choice). Late eating and caffeine after noon can raise resting HR. Summer (low stress) RHR is lower than in the school year. He thinks HRV is worth tracking (our secondary outcome).

**Still to ask by text (short):** Q1 permission · Q2 how to describe him · Q4 WHOOP model · Q5 the 2023 gap · beach sessions logged as "Volleyball"?
