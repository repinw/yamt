# Progress – Acceptance Criteria

## Foto hinzufügen, auch wenn schon Fotos da sind (#944)

Sources used below:

- **Issue** = GitHub issue #944, written from the user's phone test of
  2026-11-01, including its "Handytest" steps (1) to (3).
- **Minimal UI** = the user's standing wish for a minimal, space-saving
  mobile UI without duplicate titles or labels (orchestrator brief,
  2026-12-09).
- **Night-shift assumption 2026-12-09** = the open point "button in a past
  goal", assumed in the night shift and seen in the phone test of
  2026-12-16 without objection.
- **User decision 2026-12-16** = after the phone test: the add button stays
  icon-only („Ja, nur Symbol“), with the tooltip „Foto hinzufügen“. Replaced
  2026-12-29 by a button with text („Ja, mit Text“, K5).
- **Orchestrator decision 2026-12-16** = small look decisions after the phone
  test of 2026-12-16, made by the user's orchestrator session; the user may
  still object.

Words used below:

- **Photo area** (since 2026-12-29 the page "Fotos", F13): the part of Fortschritt with the pose chips "Vorne",
  "Seitlich", "Hinten", the tiles "Vorher" and "Nachher", and the buttons
  "Alle Fotos" and "Vergleichen".
- **Capture sheet**: the sheet "Foto hinzufügen" with pose, day, optional
  weight, "Kamera" and "Aus Galerie".
- **Scope**: the chip chosen at the top of Fortschritt ("Aktuelles Ziel",
  "Gesamt", or a goal from "Ziel"; since 2026-12-29 "Dieses Ziel", "Alles",
  or a goal from "Frühere", F2).

Open questions: none. The three questions of the report of 2026-12-09 (the
button in a past goal, the button's label, the hint in an empty
"Vorher"/"Nachher" tile) are settled by K6, K5 and K8.

### K1 – An add button stands next to "Vergleichen"
Source: issue ("Wunsch", first point; Handytest step 1).
Given: Fortschritt in the scope "Dieses Ziel" or "Alles", with at least
one progress photo in that scope.
When: I look at the photo area.
Then: next to "Vergleichen" there is a button to add a photo (its text: K5).

### K2 – The add button opens the capture sheet with the chosen pose
Source: issue ("Wunsch", second point; Handytest step 2).
Given: the photo area shows the add button (K1).
When: I choose a pose chip and tap the add button.
Then: the capture sheet opens with that pose already selected.
| Pose chip chosen | Pose selected in the capture sheet |
| ---------------- | ---------------------------------- |
| Vorne            | Vorne                              |
| Seitlich         | Seitlich                           |
| Hinten           | Hinten                             |

### K3 – The button is there even when the chosen pose has no photo
Source: issue (Problem: "Ein Seiten- oder Rückenfoto lässt sich dann nur
noch über das ＋ in der Mitte oder im Check-in hinzufügen"; Handytest steps 1
and 2).
Given: the scope holds photos of the pose "Vorne" only.
When: I choose the pose chip "Seitlich".
Then: the add button is still shown, and tapping it opens the capture sheet
with "Seitlich" selected.

### K4 – A photo saved from the add button shows under its pose
Source: issue (Handytest step 3).
Given: I chose "Seitlich" and opened the capture sheet with the add button.
When: I take or pick a photo and it is saved.
Then: back in the photo area, with the pose chip "Seitlich" chosen, the new
photo is shown.
Phone only: the real camera and the real gallery picker.

### K5 – The add button says "Foto hinzufügen"
Source: user, 2026-12-29, „Ja, mit Text“ (#998). Before: only an icon (user
decision 2026-12-16), because the photo area had little room on Fortschritt.
Given: the page "Fotos" with photos.
Then: the add button carries the text "Foto hinzufügen" and stands beside
"Vergleichen".

### K6 – No add button in a past goal
Source: night-shift assumption 2026-12-09, phone test 2026-12-16 without
objection.
Given: Fortschritt in the scope of a past goal chosen from "Frühere", with at
least one progress photo in that scope.
When: I look at the photo area.
Then: there is no add button; "Alle Fotos" and "Vergleichen" are shown as
usual.

### K7 – With large text the add button moves to its own line
Source: orchestrator decision 2026-12-16 (point 2); the button with text: user,
2026-12-29, „Ja, mit Text“ (#998); "Alle Fotos" as a row of its own: Mock (#998).
Given: the phone's text size is so large that "Vergleichen" and "Foto
hinzufügen" do not fit side by side without breaking inside a word.
When: I look at the page "Fotos".
Then: the add button stands on its own line below "Vergleichen", and no label
breaks inside a word. "Alle Fotos" is a row below both at every text size.
Given instead: normal text size.
Then: "Vergleichen" and "Foto hinzufügen" stand on one line.

### K8 – An empty "Vorher" or "Nachher" tile says that no photo exists yet
Source: orchestrator decision 2026-12-16 (point 3); phone test 2026-12-16 (the
grey tile looked like a photo still loading).
Given: the chosen pose has no photo for the "Vorher" or the "Nachher" tile in
the scope, e.g. the scope has photos of "Vorne" only and I choose "Seitlich".
When: I look at that tile.
Then: the tile shows a short hint that there is no photo of this pose yet,
in the style of the app's other empty states, instead of the bare „–“
caption and a plain grey box. The exact wording is not fixed here.
Phone only: whether the tile still looks like a photo loading.

### K9 – "Vergleichen" works only from two photos of the chosen pose on
Source: orchestrator decision 2026-12-16 (point 4); phone test 2026-12-16 (it
was active with one photo in a past goal).
Given: a scope ("Dieses Ziel", "Alles", or a past goal) and a chosen pose
chip.
When: I look at "Vergleichen".
Then: it is enabled only when the scope holds a "Vorher" and a "Nachher"
photo of the chosen pose, that is at least two photos of that pose.
| Photos of the chosen pose in the scope | "Vergleichen"                 |
| -------------------------------------- | ----------------------------- |
| 0                                      | disabled                      |
| 1                                      | disabled, also in a past goal |
| 2                                      | enabled                       |
| 3                                      | enabled                       |
| 1, but 2 of another pose               | disabled                      |

K10: (retired 2026-12-29, #998: the page "Dieser Abschnitt" names the days instead, F11.)
K11 (Look): No text on Fortschritt says "TDEE" or "Check-in"; it says "Verbrauch" and "Rückblick". Source: User 2026-12-17, "es ist ja der berechnete Verbrauch", "7-Tage-Rückblick"; "Verbrauch" alone: Mock (#998).
K12: (retired 2026-12-29, #998: the page "Trainingstage" replaces the section, F14.)
K13 (Look): No text on Fortschritt uses "Ø". Source: User 2026-12-17, "passt so". The goal card with "Im Schnitt 1.980 kcal am Tag" is gone since 2026-12-29 (#998, F1).
K14: (retired 2026-12-29, #998: its kicker is gone, F9.)

## Rückfrage vor Datenverlust (Issue: #1091)

How texts are checked: a test compares the words of a text, not its case.

Sources:

- **Decision A** (user, 2026-12-17, „a“): before any deed that takes away
  saved data, the app asks with the choice sheet of #1040
  (`lib/core/widgets/CRITERIA.md` C1–C5): the question as title, one red
  row named after the deed with one sentence of what happens, no
  „Abbrechen“; X, scrim and back: nothing happens. The „Rückgängig“
  snackbar stays where it exists today; the snackbar itself does not
  change.
  Changed 2026-12-28 (User, #1021): its look and place follow core/widgets SB1 to SB8; its time and undo stay as they were.
- **Decision Eingabe** (user, 2026-12-17, „Ja, mit dazu“): X/Zurück in an
  editor with typed, unsaved input also asks first, with the same sheet.
- **Decision Dialog** (user, 2026-12-19; see the shared rule in the diary
  file): since 2026-12-19 the question is the confirm dialog
  (`lib/core/widgets/CRITERIA.md` C6–C11), a dialog in the middle with the
  deed button on the left (grey, red text) and the safe button on the
  right: „Behalten“ when deleting, „Weiter bearbeiten“ when leaving
  „Gewicht bearbeiten“; no X; scrim and back act like the safe button.
- **Session 2026-12-17** and **proposal 2026-12-17**: the shared rule RA1–RA6
  and the session decisions E21–E33 in `lib/features/diary/CRITERIA.md`
  (section „Rückfrage vor Datenverlust (gemeinsame Regel)“); deleting a
  progress photo keeps its question as today (E21). Titles and sentences
  are proposals (E30, E31); the user may object.

### D1 – Deleting a weighing asks first
Source: Decision A; proposal 2026-12-17 for title and sentence (E30), and
for the sheet below (E25). Changed 2026-12-19: Decision Dialog (confirm
dialog, safe button "Behalten").
Given: my own weighing of 72,4 kg on 15 December; I tap it and "Gewicht
bearbeiten" opens.
When: I tap "Löschen".
Then: the confirm dialog "Gewicht löschen?" opens with the sentence "Wir
löschen dieses Gewicht.", the deed button "Löschen" and the safe button
"Behalten".
| What I do on the question          | Expected                                                                  |
| ---------------------------------- | ------------------------------------------------------------------------- |
| tap "Löschen"                      | the weighing is gone, as today                                            |
| tap "Behalten", the scrim, or back | the question closes; "Gewicht bearbeiten" stays open; 72,4 kg stays       |
And: no "Rückgängig" shows, as today (diary RA3).
Must not: the weighing is gone before the deed button is tapped; an X on
the question; a button "OK", "Ja" or "Abbrechen".
Phone only: how the question looks above "Gewicht bearbeiten" (a dialog
above a sheet) on the device.

### D2 – Leaving "Gewicht bearbeiten" with changes asks first
Source: Decision Eingabe (user 2026-12-17, „Ja, mit dazu“); diary RA4;
proposal 2026-12-17 for title and sentence (E31). Changed 2026-12-19:
Decision Dialog (confirm dialog, safe button "Weiter bearbeiten").
Given: my own weighing of 72,4 kg on 15 December at 7:30; I tap it and
"Gewicht bearbeiten" opens.
| What I did before leaving                          | Leaving                      |
| -------------------------------------------------- | ---------------------------- |
| nothing                                            | the sheet closes, no question |
| changed the weight to 72,0                         | asks                         |
| changed the weight to 72,0, then back to 72,4      | the sheet closes, no question |
| cleared the weight field                           | asks                         |
| only changed the day to 16 December                | asks                         |
| only changed the time to 8:00                      | asks                         |
Every way out of the sheet counts: its X, a tap on the scrim, dragging it
down, system back.
Then (when it asks): the confirm dialog "Änderungen verwerfen?" with the
sentence "Das Gewicht bleibt, wie es war.", the deed button "Verwerfen"
and the safe button "Weiter bearbeiten".
| What I do on the question                   | Expected                                                         |
| ------------------------------------------- | ---------------------------------------------------------------- |
| tap "Verwerfen"                             | the question and "Gewicht bearbeiten" close; 72,4 kg on 15 December at 7:30 stays |
| tap "Weiter bearbeiten", the scrim, or back | the question closes; "Gewicht bearbeiten" stays open with my changes |
And: "Speichern" closes the sheet without a question, as today.
Must not: a changed weight, day or time is lost without the question; an
X on the question; a button "OK", "Ja" or "Abbrechen".
Phone only: how the question looks above "Gewicht bearbeiten" (a dialog
above a sheet) on the device.

## Fortschritt als Kacheln (Issue: #998)

Sources:

- **Concept** (user, 2026-12-29, „A mit weg zum ziel graphen. wenn man die
  kacheln anklickt gelangt man dann zu näheren informationen als eigene
  seite“).
- **Mock**: the page „A mit Weg zum Ziel“ of the canvas „Fortschritt neu
  gedacht“, https://claude.ai/artifact/WNk9YSZZbbQfrNcYX7BvaJ. The user
  answered it with „Ja, Kriterien schreiben“ (2026-12-29).
- **Tidy** (user, 2026-12-29, „fortschritt soll sowieso aufgeräumt werden …
  weil man da viel scrollen muss“).
- **Finger** (user, 2026-12-26: scroll in the chart, pick days, „wenn man mit
  dem finger drüber geht bekommt man mehr informationen“).
- **Curve** (user, 2026-12-29, „verbinde die gewichtspunkte mit einer sanften
  kurvigen linie“).
- **Area** (user, 2026-12-25): the more certain the value, the narrower the
  area around it.
- **Colours** (user, 2026-12-29, „A sieht gut aus fürs erste“) and **Goals**
  (user, 2026-12-29, „B als wahl“): solutions 8 A and 9 B in #1065.
- **Proposal** = own choice of 2026-12-29, the user may object.

The charts with a strip on the branch `feat/998-progress-charts` were
rejected by the user on 2026-12-29 and never landed.

Words:

- **Start page**: what the tab Fortschritt shows. **Detail page**: the page
  behind a tile.
- **Trend**: the trend weight. **Pace**: how fast the trend changes now (over
  the last 14 days), in kg per week. The forecast uses the same pace, so pace,
  kilograms left and date fit together. Without a weigh-in in those 14 days there
  is no pace and no date. An earlier goal and „Alles“ have no
  forecast; there the pace is the average over their days (Proposal: the mock's
  „+0,2 kg pro Woche“ after a loss can only be the pace of now).
- **Verbrauch**: the calculated consumption of a day. **Area**: the range
  around it in which the real Verbrauch probably lies.
- **Chosen goal**: what F2 has picked: this goal, an earlier one, or all.

Example used below, unless a criterion says otherwise: goal „Abnehmen auf
74,0 kg“ since 11 September at 82,6 kg; today is Tuesday, 29 December 2026;
the trend is 77,5 kg. Training days have a goal of 2.400 kcal, others 2.120.

### F1 – The start page is tiles on one screen
Source: Concept; Mock; Tidy.
Then: from top to bottom: the goal choice (F2), a wide tile „Gewicht“, and
under it in two columns „Verbrauch“, „Dieser Abschnitt“, „Fotos“ and
„Trainingstage“. The sections and the goal card of before are gone.
And: at normal text size on a phone of 411 × 844 dp all of it is above the
bottom bar without scrolling. A smaller phone scrolls, and nothing is cut off.

### F2 – The goal choice says „Dieses Ziel“, „Frühere“, „Alles“
Source: Goals.
| My goals                    | Buttons                         | „Frühere“ lists                    |
| --------------------------- | ------------------------------- | ---------------------------------- |
| one, still running          | „Dieses Ziel“, „Alles“          | (no button)                        |
| one running, two ended      | „Dieses Ziel“, „Frühere“, „Alles“ | the two ended ones, newest first |
Each entry has the name and the time of the goal: „Abnehmen auf 82,0 kg“ and
„Aug. bis Sept.“. The running goal is not in the list. With another year than
this one the time names the year (Proposal), and so does every other day on
the tiles and pages that has passed.
When: I pick an ended goal. Then: „Frühere“ is the picked button.

### F3 – The chosen goal counts for every tile and its page
Source: Goals; what each tile shows: Proposal.
| Tile          | Dieses Ziel             | an earlier goal                    | Alles                       |
| ------------- | ----------------------- | ---------------------------------- | --------------------------- |
| Gewicht       | the way to the goal (F5) | its days, start and end weight, no forecast | all days, no forecast |
| Verbrauch     | today                   | its last day                       | today                       |
| Dieser Abschnitt   | this week               | (no tile)                          | (no tile)                   |
| Fotos         | photos of the goal      | photos of that goal                | all photos                  |
| Trainingstage | days of the goal        | days of that goal                  | days of all goals           |
Without „Dieser Abschnitt“ the tile „Verbrauch“ takes the whole width.
When: I open a tile and go back. Then: the chosen goal is still picked.

And: with only one photo per pose the tile „Fotos“ shows the one of the newest
day from the front, before one from the side or the back.

### F4 – A tile opens its page
Source: Concept; Mock.
| Tap on the tile | Opens the page  |
| --------------- | --------------- |
| Gewicht         | „Gewicht“       |
| Verbrauch       | „Verbrauch“     |
| Dieser Abschnitt     | „Dieser Abschnitt“   |
| Fotos           | „Fotos“         |
| Trainingstage   | „Trainingstage“ |
The arrow at the top and the back gesture return to the start page at the
same place.

### F5 – The tile „Gewicht“ draws the way to the goal
Source: Concept (graph of B); Mock. The example of the forecast: Proposal.
Then: it shows the trend „77,5 kg“, the pace, „noch 3,5 kg bis 74“, and the
trend line from the goal start („11. Sept.“, „82,6“) to „heute“.
A pace that shows as 0,0 (less than 0,05 kg per week) is no movement.
| Trend now, pace                          | From „heute“ on                   | Text                          |
| ---------------------------------------- | --------------------------------- | ----------------------------- |
| 77,5 kg, −0,7 kg per week                | dashed to 74 kg                   | „um den 2. Feb.“              |
| 77,5 kg, 0,0 kg per week                 | no dashed way; the goal as a line | „Ziel 74 kg“, no date         |
| 79,0 kg, +0,2 kg per week                | dashed upwards, orange; the goal as a line | F6                   |
| 73,9 kg                                  | nothing                           | „Ziel erreicht“               |
| 77,5 kg, −0,1 kg per week (245 days)     | dashed to 74 kg                   | „um den 31. Aug.“             |
| 84,0 kg, −0,1 kg per week (700 days, more than 365) | dashed towards the goal up to the edge | „noch 10,0 kg bis 74“, no date |
| fewer than 7 days with weights, no pace yet | nothing                        | „noch … kg bis 74“, no pace   |
| goal „Gewicht halten“                    | nothing                           | „Gewicht halten“ and the pace |
| no weigh-in                              | nothing                           | a hint that weights are missing |
| no goal                                  | nothing                           | trend and pace only           |
For „Zunehmen“ everything is the other way round: falling is orange.

### F6 – Away from the goal the tile says what leads back
Source: Mock („Wenn es gerade nicht klappt“).
Given: „Abnehmen“, and the trend rises by 0,2 kg per week.
Then: „+0,2 kg pro Woche“ is orange, and below it stands the same calorie goal
as on the tile „Dieser Abschnitt“: „Zum Ziel: 2.260 kcal am Tag“ (Proposal: the
mock had another number, but two tiles must not name two goals, #1065). No date
is shown.
Must not: a text that blames, or a guess when the goal is reached.

### F7 – The forecast gets wider with the distance
Source: Mock. The 20 percent: Proposal.
Then: around the dashed way lies a wedge that starts at today with no width.
At the goal it covers 20 percent of the way left, up and down:
| Trend now | Goal | At the forecast day |
| --------- | ---- | ------------------- |
| 77,5      | 74,0 | 73,3 to 74,7 kg     |
| 84,0      | 74,0 | 72,0 to 76,0 kg     |
| 74,5      | 74,0 | 73,9 to 74,1 kg     |
Away from the goal there is no wedge.

### F8 – The tile „Verbrauch“ says how certain the value is
Source: Area; Mock. The limits and words: Proposal.
Then: it shows the Verbrauch of today, its line with the area, and a word:
| Distance from the line to the edge of the area | Word               |
| ---------------------------------------------- | ------------------ |
| up to 250 kcal                                 | „ziemlich sicher“  |
| 251 to 350 kcal                                | „wird sicherer“    |
| more than 350 kcal                             | „noch unsicher“    |
After 7 days without a weigh-in the word is „unsicher: 7 Tage nicht gewogen“.
Before the first goal: a hint that the value starts with the first goal.

### F9 – The page „Gewicht“
Source: Mock; Curve. The gap of 7 days, the week rule and the hint: Proposal.
Then: above the chart stands the change of the trend in the period („−4,3 kg“,
„81,8 → 77,5 kg“); the chart shows every weigh-in as a point, a thin soft
curve through the points, and the trend as the strong line. Below: the way
left with its date as in F5, the last three weigh-ins with day and time, and
„Alle Gewichte“, which opens the list as before.
And: the change fits the two weights beside it, also after rounding.
And: between two weigh-ins the curve never rises above the higher or falls
below the lower one. Where the next weigh-in is 8 or more days away the curve
stops and the trend is dashed.
And: a weigh-in from before the goal carries the trend into its days, so a new
goal without a weigh-in of its own has a line, too.
And: on the first day of a goal the trend is a point, as one day makes no line
(user, 2026-12-29).
And: a weigh-in that I ignored is no point of the curve.

### F10 – The page „Verbrauch“ sets it against what was eaten
Source: Mock; Area.
Then: it shows the Verbrauch of today, „wahrscheinlich 2.380 bis 2.790“, what
was eaten per day in the period with Fett, Kohlenhydrate and Eiweiß, and a
chart with the line, the area, and one bar per week for the average eaten.
A short text explains the area.
And: on the first day of a goal the line is a point and the area a small bar
(user, 2026-12-29).
And: today and pause days never count for what was eaten, and days without an
entry never count as 0 kcal.
And: the date of the next Rückblick stands on the page, or that one waits in
the diary (Proposal: today's page shows it, the mock leaves it out).

And: the legend calls the bars „gegessen am Tag (Wochenschnitt)“, as they are no
sums of a week.

### F11 – The page „Dieser Abschnitt“
Source: Mock; Colours. Averages without today: Mock („4 volle Tage“). The
name „Dieser Abschnitt“ instead of „Diese Woche“: the user's phone test,
2026-12-29, as a run of 7 days starts on any weekday.
Given: the week 25 to 31 December.
| Day            | Eaten | Goal  |
| -------------- | ----- | ----- |
| Fr.            | 2.310 | 2.400 |
| Sa.            | 2.105 | 2.120 |
| So.            | 2.420 | 2.400 |
| Mo.            | 2.190 | 2.120 |
| Heute (Di.)    | 1.480 | 2.400 |
| Mi.            |       | 2.120 |
| Do.            |       | 2.400 |
Then: „5.455 kcal übrig“, „10.505 von 15.960 kcal gegessen“, „Tag 5 von 7“.
And: „Im Schnitt, 4 volle Tage“ says 2.256 of 2.260 kcal, and Fett,
Kohlenhydrate and Eiweiß each with grams, name, and goal.
And: the tile „Dieser Abschnitt“ shows the same average: 2.256 kcal and „am Tag,
Ziel 2.260“.
And: a sentence says why the goal differs from day to day.
| Case (Proposal)                 | Then                                              |
| ------------------------------- | ------------------------------------------------- |
| first day of the week           | the tile shows what was eaten today and its goal  |
| more eaten than the week allows | „320 kcal drüber“ instead of „übrig“              |
| a pause day                     | „Pause“ instead of a goal; not in the average     |
| a past day without an entry     | „–“; not in the average                           |
| pause day, past day without entry | its goal does not count for „übrig“ either (Proposal: else what I did not enter looks like room to eat) |
| no full day yet                 | no „Im Schnitt“ part                              |
| the same goal on every day      | no sentence about the goal                        |

### F12 – The day bars look like the bar in the diary
Source: Colours; diary K22 and K23.
Then: the goal line is at the same place in every row, and the numbers beside
it name the eaten kcal and the goal of that day.
| Weight goal          | 2.190 of 2.120 kcal                        | 2.105 of 2.120 kcal |
| -------------------- | ------------------------------------------ | ------------------- |
| Abnehmen, Halten     | green up to the line, orange above; number orange | green        |
| Zunehmen             | green, also above the line; number not orange | green            |
Far over the goal the bar ends at its edge, and the number says how much.
| Zunehmen, a finished day | (as above)                             | number red, like diary K23 (Proposal) |
And: on the tile „Dieser Abschnitt“ the line „am Tag, Ziel …“ is orange when the
average is over the goal, for „Abnehmen“ and „Halten“ only.
Must not: quarters, or nutrients in the bar of a day.

### F13 – The page „Fotos“
Source: Mock; K1 to K9.
Then: it shows the weight change with the weeks between the photos, the pose
chips, „Vorher“ and „Nachher“ with day and weight, „Vergleichen“, the button
to add a photo, and „Alle Fotos“ with their number. K1 to K4 and K6 to K9 stay
as they are.
The add button and its place: K5 and K7.
And: the change fits the two weights below it, also after rounding (#1065).
And: photos less than 7 days apart say „weniger als 1 Woche“, as they need not
be from this week.
And: the tile shows „Vorher“ and „Nachher“ of the first pose that has two
photos; with one photo only that one; without photos „Noch keine Fotos“.

### F14 – The page „Trainingstage“
Source: Mock.
Given: 2.440 kcal on average on training days, 2.120 on normal days.
Then: the tile and the page say „+320 kcal“; the page compares kcal, Fett,
Kohlenhydrate and Eiweiß with one bar each for „Training“ and „Normal“, and
says from which day on and over how many days it counts.
And: the tile shows the difference for each nutrient („Kohlenhydrate +70 g“).
Given instead: only training days, or only normal days. Then: a hint says what
is missing, and no difference is shown (Proposal).

### F15 – A finger on a chart reads day by day
Source: Finger; Mock.
When: I tap the chart on „Gewicht“ or „Verbrauch“, or slide sideways over it.
Then: the day is marked, and the numbers above are of that day; they stay
after I lift the finger, and the chart does not move.
| Picked                    | „Gewicht“ shows                | „Verbrauch“ shows                         |
| ------------------------- | ------------------------------ | ----------------------------------------- |
| a day with a weigh-in     | the weight, „Trend 78,9 kg“    | value, probable range, eaten with nutrients |
| a day without a weigh-in  | the trend, „nicht gewogen“     | as above                                  |
| a day without an entry    |                                | value and range, „nichts eingetragen“     |
| today                     | as above                       | „Gegessen bis jetzt“                      |
And: the point on the chart lies on the number that stands above it.
A swipe up or down scrolls the page and picks nothing.
Phone only: how sliding feels.

### F16 – The period of a chart
Source: Mock. The rules at the edges: Proposal.
Given: the page opens. Then: the chart shows the last three months.
| Tap                     | Then                                                   |
| ----------------------- | ------------------------------------------------------ |
| „4 Wochen“, „3 Monate“  | the last 28 or 90 days up to today                     |
| „Alles“                 | every day of the chosen goal                           |
| arrow back, arrow on    | as many days earlier or later                          |
Between the arrows stands the period („1. Okt. – 29. Dez.“, 90 days; the mock
had miscounted by one). An arrow
without days to show is grey. A goal shorter than the period shows all its
days. For an earlier goal the period ends with its last day. Each tap goes
back from a picked day to the numbers of the period.

### F17 – The area follows how certain the Verbrauch is
Source: Area. The calculation: Proposal.
The area lies equally far above and below the line. It narrows with weigh-ins
and logged days, and widens without them, with a scale that jumps, and while
the days show another Verbrauch than the line. It never changes the
Verbrauch itself.
Given: the line stays at 2.500 kcal; „calm“ means the scale always shows 80 kg,
every day is logged and every day value is 2.500 kcal.
Then: the distance from the line to the edge, in kcal, ± 2:
| Person                                       | Day 1 | 7   | 14  | 30  | 45  | 60  | 90  |
| -------------------------------------------- | ----- | --- | --- | --- | --- | --- | --- |
| calm, weighs daily                           | 384   | 388 | 352 | 232 | 196 | 190 | 189 |
| calm, weighs every 7th day (from day 1)      | 384   | 395 | 403 | 354 | 287 | 255 | 241 |
| scale 1,5 kg below and above in turn         | 384   | 391 | 386 | 305 | 252 | 233 | 227 |
| loses 0,5 kg a week, weighs every 7th day    | 384   | 395 | 403 | 354 | 287 | 255 | 241 |
| logs every second day (from day 1)           | 384   | 388 | 354 | 239 | 204 | 197 | 196 |
| never weighs                                 | 384   | 395 | 408 | 436 | 461 | 484 | 528 |
| weighs daily, stops after day 30             | 384   | 388 | 352 | 232 | 275 | 313 | 377 |
| day values 2.800 instead of 2.500 from day 46 | 384   | 388 | 352 | 232 | 196 | 305 | 352 |
The values come from a reference calculation apart from the app's code.

### F18 – Nutrients have names everywhere
Source: Colours.
Then: on the start page and on every detail page Fett, Kohlenhydrate and
Eiweiß stand with their full name, in this order, and never as a coloured
square or a letter alone.

### F19 – Large text
Source: Mock („Große Schrift“); #1065 (broken words in the week).
Given: text size 1,0, 1,3 or 2,0 (the largest of Android), in light and in dark
mode, on phones 360 and 411 dp wide.
Then: no word, number or date breaks in the middle or is cut off, on the start
page and on every detail page.
And: the words in the graph of the tile „Gewicht“ lie neither on each other nor
on the line of the goal, also where Android enlarges big sizes less.
And: the small tiles stand in two columns while „Kohlenhydrate“ and its grams
fit side by side in one; otherwise all tiles stand in one column and the page
scrolls.

### F20 – New data and errors stay calm
Source: Proposal.
When: a weigh-in, a diary entry or a photo is saved. Then: the tiles and pages
show it without a loading state in between, and a chosen period stays.
When: one part cannot be loaded. Then: only its tile and its page say so; the
others work.
