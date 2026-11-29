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

## Answers

| # | Answer (his words) | Goes into |
|---|---|---|
| 1 | | P7 Data Description: permission |
| 2 | | P7: how he is described |
| 3 | | P7: participant count |
| 4 | | P7: device; Discussion if a change lines up with the drift |
| 5 | | P7: reason for gaps |
| 6 | | P7: missing data |
| 7 | | Zakir (ANOVA groups), Intro wording |
| 8 | | [Decisions_Log](../Project/Decisions_Log.md) open item |
| 9 | | EDA (P4): strain pile-up |
| 10 | | Discussion: drift |
| 11 | | Discussion: season pattern |
| 12 | | Discussion: fall 2023 cluster |
| 13 | | Data Description: offsets |
| 14 | | Limitations |
