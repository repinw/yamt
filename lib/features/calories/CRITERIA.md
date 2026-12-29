# Calories – Acceptance Criteria

## Start des berechneten Verbrauchs und Halt ohne Wiegung

How the daily learned TDEE ("Berechneter Verbrauch" in Fortschritt; the day
goals follow it) starts, and what it does when no weigh-ins come in. No new
screen, text, or button. These criteria are numbered **T1 ff.**, so that this
file can be merged with the criteria **N1 ff.** of #1039.

There is no ramp-up any more: the daily limit of 150 kcal per week holds
from the first day on (User 2026-12-26, T11). This replaces the user decision
of 2026-10-12 (keep the ramp-up) and point (c) of 2026-12-25.

Unchanged and not restated here: the hold with 4 of 7 days without food
entries, the floor, and today keeping yesterday's value.

Sources used below:

- **User 2026-12-25** = the user's answer "ok, bau den korrigierten Start und
  trag die Flächen-Idee ein" to the proposal "Mit den Planwerten starten und
  ohne neue Wiegung nach 14 Tagen anhalten. … Die Anlaufphase bleibt." It
  decides: (a) the calculation starts from the plan: the usual intake starts
  at the planned goal, the weight trend at what the plan expects,
  (planned goal − start TDEE) / 7700 kg per day; (b) with no weigh-in for 14
  days in a row the Verbrauch stops moving; (c) the ramp-up stays. Point (c)
  is replaced by User 2026-12-26.
- **User 2026-12-26** = the user's answer "ja, lass die Anlaufphase weg und
  bau fertig" to "Soll ich die Anlaufphase weglassen und den Start so fertig
  bauen?", after the explanation that with the ramp-up a water loss of 1 to
  2 kg in the first week can push the day goal 500 to 1,000 kcal too high,
  and that without it a start value far off reaches the true value more
  slowly. It decides: no ramp-up; at most 150 kcal per week from the first
  day on.
- **Proposal 2026-12-25** and **proposal 2026-12-26** = choices of the
  session and of this file, not of the user. Each criterion that rests on one
  says `Source: proposal <date>, user may object`.

Words used below:

- **Start day**: the first day of the calculation, the start day of the first
  goal that counts.
- **Start value**: the Verbrauch on the start day: the calculator's TDEE from
  the body profile, or the goal itself without a body profile.
- **Planned goal**: the average daily goal saved for the start day, without
  the training-day shift, without the carryover, and without the correction
  by the daily Verbrauch.
- **Weigh-in day**: a day with at least one weight that counts (T9), from
  the day before the start day on (T12). Two weights on one day are one
  weigh-in day. Weights from earlier days do not count.
- **Hold**: the Verbrauch keeps yesterday's value.

The examples are invented people without noise. Unless a row says otherwise:
start value 2600, planned goal 2050, no training days, first weigh-in 80.0 kg
on day 1 (the start day), weighed and logged every day, and the scale moves by
exactly (eaten − burned) / 7700 kg per day. "Eats" is what is logged in the
diary; "burns" is the true use. "Stays X" allows 1 kcal of rounding on every
day.

### T1 – Eating to plan keeps the Verbrauch where it started
Source: User 2026-12-25 (a); rows "training day" and "no body profile":
proposal 2026-12-25, user may object.
| Person                                                                  | Expected Verbrauch on every day          |
| ----------------------------------------------------------------------- | ---------------------------------------- |
| eats 2050, burns 2600                                                   | stays 2600                               |
| as above, weighed only on day 1, 8, 15, 22, …                           | stays 2600                               |
| maintain: planned goal 2600, eats 2600, burns 2600                      | stays 2600                               |
| gain: planned goal 2875, eats 2875, burns 2600                          | stays 2600                               |
| training days set, start day is a training day, eats 2050 on every day, burns 2600 | stays 2600 (the expected trend comes from 2050, not from the training day's goal) |
| no body profile, goal 2000, eats 2000, burns 2000 (weight stays 80.0)   | stays 2000 (start value is the goal, so no weight change is expected) |

### T2 – The day goal does not drop in the first week
Source: User 2026-12-25 (a).
Given: the first person of T1 (eats 2050, burns 2600, no training days).
When: I look at the day goal on day 1 through day 42.
Then: it is 2050 on every day (1 kcal of rounding allowed).

### T3 – Fewer than two weigh-in days keep the start value
Source: proposal 2026-12-25, user may object (one weigh-in gives no trend, so
nothing was measured).
| Person                                                 | Expected Verbrauch on every day |
| ------------------------------------------------------ | ------------------------------- |
| weighed only on day 1, eats 2050                       | stays 2600                      |
| weighed only on day 1, eats 2600                       | stays 2600                      |
| weighed only on day 1, eats 1500                       | stays 2600                      |
| weighed twice on day 1 (80.0 and 79.6), never again, eats 1500 | stays 2600              |
| never weighed, eats 1500                               | stays at the start value 2600   |
| start weight 80.0 on the day before the start day (T12), no weigh-in after, eats 1500 | stays 2600 |

### T4 – A short first day pulls the Verbrauch down only a little
Source: User 2026-12-25 (a).
Given: the first person of T1, but on day 1 only 820 of the 2050 kcal are
logged.
Then: on no day is the Verbrauch more than 150 kcal under 2600.
And: on day 42 it is within 25 kcal of 2600.
Only these bounds are fixed, no value of a single day.

### T5 – A wrong start value moves to the true one
Source: User 2026-12-25 (a); User 2026-12-26.
| Person                                   | Expected                                                                 |
| ---------------------------------------- | ------------------------------------------------------------------------ |
| start value 2600, burns 2300, eats 2050  | falls; on no day more than 25 kcal under 2300; within 50 kcal of 2300 on day 42 |
| start value 2600, burns 2900, eats 2050  | rises; within 50 kcal of 2900 on day 42                                  |
Only these bounds are fixed, no value of a single day.

### T6 – Who does not eat to plan is off only for a while
Source: proposal 2026-12-25, user may object (the known cost of the plan
start, with a bound); row "on day 1, 8, 15, …": proposal 2026-12-26, user
may object.
Given: planned goal 2050, but I eat 2600 and burn 2600.
| Weighed                  | Expected                                                                 |
| ------------------------ | ------------------------------------------------------------------------ |
| every day                | may rise; on no day more than 300 kcal over 2600; within 50 kcal of 2600 on day 42 |
| on day 1, 8, 15, 22, …   | may rise; on no day more than 350 kcal over 2600; within 100 kcal of 2600 on day 42 |
Only these bounds are fixed, no value of a single day.

### T7 – 14 days in a row without a weigh-in stop the Verbrauch
Source: User 2026-12-25 (b); "the first new weigh-in ends the hold", the day
the hold starts, and the backdated row: proposal 2026-12-25, user may object.
The 14th day in a row without a weigh-in is the first day of the hold. Base
person: weighed every day through day 30, then not; eats 2050 through day 30
and 1500 from day 31.
| Case                                              | Expected                                                         |
| ------------------------------------------------- | ---------------------------------------------------------------- |
| no weigh-in after day 30                          | day 43 (13th day without) differs from day 42; day 44 (14th day without) equals day 43; every later day equals day 43 |
| as above, a new weigh-in on day 51                | day 44 through day 50 equal day 43; day 51 differs from day 50   |
| as above, after day 51 no weigh-in                | day 52 through day 64 may move; day 65 (14th day without) equals day 64 |
| a gap of 13 days: weighed through day 30, again on day 44, then not | day 43 and day 44 each differ from the day before; day 58 (14th day without) equals day 57 |
| weighed only on day 1 and day 2, eats 1500 from day 3 | day 15 differs from day 14; day 16 equals day 15, and so on   |
| no weigh-in after day 30; on day 55 I enter a weight for day 50 | from then on, day 50 differs from day 49 (the weight counts for the day it is for) |

### T8 – A hold for missing weigh-ins counts like a hold for missing food
Source: proposal 2026-12-25, user may object.
Given: a day the Verbrauch holds because of T3 or T7.
Then: it counts in every other place exactly like a day that holds because 4
of the last 7 days have no food entries.
For example: a weekly check-in whose last day holds because of T7 counts as
based on thin data, as it does when that day holds for missing food entries.

### T9 – Every way a weight comes in counts the same
Source: proposal 2026-12-25, user may object.
Each row: the base person of T7 (no weigh-in after day 30), and on day 50 a
weight comes in this way.
| How the weight for day 50 comes in                                      | Expected                                    |
| ----------------------------------------------------------------------- | ------------------------------------------- |
| entered in the diary ("Gewicht für … setzen")                           | counts: day 50 differs from day 49           |
| added as a weighing in Fortschritt                                      | counts: day 50 differs from day 49           |
| a weight from Health (e.g. a smart scale)                               | counts: day 50 differs from day 49           |
| a weight from Health that is ignored in Fortschritt                     | does not count: day 50 equals day 49         |
| the start weight saved with a new goal that starts on day 50            | counts: day 50 differs from day 49           |
| a weighing of day 50 that is deleted later                              | as if never weighed: day 50 equals day 49    |
| the weighing of day 30 edited to another value                          | the calculation uses the new value; the hold still starts on day 44 |

### T10 – Only the first goal starts from the plan
Source: proposal 2026-12-25, user may object.
Given: the calculation has run for 60 days.
When: I save a new goal.
Then: the Verbrauch goes on from its value of the day before; the new goal
does not start it from the plan again.

### T11 – From the first day on, the Verbrauch moves at most 150 kcal per week
Source: User 2026-12-26.
On no day does the Verbrauch differ from the day before by more than 150/7
kcal (about 21.4; 21.5 allowed for rounding), up or down, from day 2 on.
| Person                                                        | Expected                                                  |
| ------------------------------------------------------------- | --------------------------------------------------------- |
| eats 4000 every day, burns 2600                               | no day differs from the day before by more than 21.5 kcal |
| eats 1000 every day, burns 2600                               | no day differs from the day before by more than 21.5 kcal |
| eats 2050, burns 2600, the scale jumps down by 2 kg on day 3  | no day differs from the day before by more than 21.5 kcal |
| eats 2050, burns 2600, the scale jumps up by 2 kg on day 3    | no day differs from the day before by more than 21.5 kcal |
| water: eats 2050, burns 2600, the scale loses 2 kg more in the first 7 days (evenly, on top of the planned loss) | on day 14 at most 300 kcal over 2600; on day 42 within 150 kcal of 2600 |
Only these bounds are fixed, no value of a single day.

### T12 – The start weight from the day before the start day counts
Source: proposal 2026-12-26, user may object (a goal saved during the day
starts the calculation on the next day, so the start weight entered while
setting it up lies one day before the start day).
Given: no weight on day 1, and I eat 1500 every day.
| Weights                                                          | Expected                                           |
| ---------------------------------------------------------------- | -------------------------------------------------- |
| start weight 80.0 on the day before the start day, none after    | stays 2600 (one weigh-in day, T3)                  |
| start weight 80.0 on the day before the start day, one on day 7  | stays 2600 through day 6; day 7 differs from day 6 |
| a weight two days before the start day, one on day 7, no other   | the earlier weight does not count: stays 2600 on every day |

## Mindestalter

yamt is for adults: our privacy text says so, and the terms of the AI service
allow no app for people under 18. Before, the limit was 16.

Source of A1 to A3: user 2026-12-29 ("ja nimm das so", to the question "Ab
16 oder ab 18? … Vorschlag: 18").

"18 years old" counts the birthday itself: on 2026-12-29 the latest birthday
is 2008-12-29. On 29 February it is 28 February of that year.

### A1 – The birthday wheels of the start end at 18 years
Given: today is 2026-12-29, and I am on the start page with my birthday.
| I turn the wheels to | The birthday becomes |
| -------------------- | -------------------- |
| 2008-12-29           | 2008-12-29           |
| 2008-12-30           | 2008-12-29           |
And: the year wheel ends at 2008.

### A2 – The birthday in my profile ends at 18 years
Given: today is 2026-12-29, and I change my birthday in the profile.
Then: the calendar offers no day after 2008-12-29.

### A3 – A typed age has to be 18 to 100
Source of the wording: proposal 2026-12-29, user may object (before:
„Bitte gib ein gültiges Alter ein.“, which does not say what is wrong with
17).
Given: I type my age in the calorie calculator.
| Age | Then                                                                                                                              |
| --- | --------------------------------------------------------------------------------------------------------------------------------- |
| 17  | at once „Bitte gib ein Alter von 18 bis 100 Jahren ein.“ / "Please enter an age from 18 to 100."; „Weiter“ cannot be tapped         |
| 18  | no message; „Weiter“ goes on                                                                                                      |
| 100 | no message; „Weiter“ goes on                                                                                                      |
| 101 | the same as for 17                                                                                                                |

### A4 – An age of 16 or 17 that is already saved keeps working
Source: the user was told on 2026-12-29 that such an account keeps its age;
proposal 2026-12-29, user may object (the saved age never blocks a goal).
Given: my account holds the age 17 from before this change.
When: I calculate a new calorie goal, where the app lists my body data
instead of asking for my age.
Then: the result shows and I can save it; my age and my birthday stay.
Must not: a result page without a result and with a „Speichern“ that cannot
be tapped.

### A5 – An account under 18 loses no value
Source: order 2026-12-29 (an account under 18 must not get stuck or lose
values).
Given: today is 2026-09-24, and my account holds the birthday 2009-05-05, so
I am 17.
| I do                                               | Then                                                        |
| -------------------------------------------------- | ----------------------------------------------------------- |
| change my height in the profile and save           | the new height is saved; my age and my birthday stay        |
| open the calendar of my birthday and cancel        | it opened on 2008-09-24, the latest day; nothing changed    |
| see the birthday wheels of the start, turn nothing | they show without an error, and my birthday stays 2009-05-05 |
