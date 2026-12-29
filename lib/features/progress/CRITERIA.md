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
  icon-only („Ja, nur Symbol“), with the tooltip „Foto hinzufügen“.
- **Orchestrator decision 2026-12-16** = small look decisions after the phone
  test of 2026-12-16, made by the user's orchestrator session; the user may
  still object.

Words used below:

- **Photo area**: the part of Fortschritt with the pose chips "Vorne",
  "Seitlich", "Hinten", the tiles "Vorher" and "Nachher", and the buttons
  "Alle Fotos" and "Vergleichen".
- **Capture sheet**: the sheet "Foto hinzufügen" with pose, day, optional
  weight, "Kamera" and "Aus Galerie".
- **Scope**: the chip chosen at the top of Fortschritt ("Aktuelles Ziel",
  "Gesamt", or a goal from "Ziel").

Open questions: none. The three questions of the report of 2026-12-09 (the
button in a past goal, the button's label, the hint in an empty
"Vorher"/"Nachher" tile) are settled by K6, K5 and K8.

### K1 – An add button stands next to "Alle Fotos" and "Vergleichen"
Source: issue ("Wunsch", first point; Handytest step 1).
Given: Fortschritt in the scope "Aktuelles Ziel" or "Gesamt", with at least
one progress photo in that scope.
When: I look at the photo area.
Then: next to "Alle Fotos" and "Vergleichen" there is a button to add a
photo, shown with the add-a-photo icon (camera with a plus).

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

### K5 – The add button is an icon without text
Source: user decision 2026-12-16 („Ja, nur Symbol“).
Given: the photo area shows the add button (K1).
When: I look at it, and when I long-press it.
Then: it shows only the add-a-photo icon, with no text beside it; its
tooltip reads „Foto hinzufügen“.

### K6 – No add button in a past goal
Source: night-shift assumption 2026-12-09, phone test 2026-12-16 without
objection.
Given: Fortschritt in the scope of a past goal chosen from "Ziel", with at
least one progress photo in that scope.
When: I look at the photo area.
Then: there is no add button; "Alle Fotos" and "Vergleichen" are shown as
usual.

### K7 – With large text the add button moves to its own line
Source: orchestrator decision 2026-12-16 (point 2), with the icon-only button
of the user decision 2026-12-16.
Given: the photo area shows "Alle Fotos", "Vergleichen" and the add button,
and the phone's text size is so large that the three do not fit on one line
without a label breaking inside a word.
When: I look at the photo area.
Then: "Alle Fotos" and "Vergleichen" stay on one line, and the add button
stands on its own line below them. No label breaks inside a word.
Given instead: normal text size.
Then: all three stand on one line.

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
Given: a scope ("Aktuelles Ziel", "Gesamt", or a past goal) and a chosen pose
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

K10 (Look): The kicker of the week budget reads "Abschnitt 3 · Tag 4 von 7" (not "Run 3 · …"). Source: User 2026-12-17, "Abschnitt", "passt so".
K11 (Look): The consumption section reads "Berechneter Verbrauch" where it said "TDEE", and "Rückblick" where it said "Check-in". Source: User 2026-12-17, "es ist ja der berechnete Verbrauch", "7-Tage-Rückblick".
K12 (Look): The day-type section is titled "Training und normaler Tag" (not "Training vs. normaler Tag"); its kicker reads "Durchschnitt seit Zielstart", "Durchschnitt Ziel 1" for a past goal, and "Durchschnitt aller Ziele" for all goals. Source: User 2026-12-17, "passt so"; the title: proposal 2026-12-17, user may object.
K13 (Look): The goal card reads "Im Schnitt 1.980 kcal am Tag" (not "Ø 1.980 kcal/Tag"); no text on the Fortschritt tab uses "Ø". Source: User 2026-12-17, "passt so".
K14 (Look): The kicker of the consumption section "Berechneter Verbrauch · täglich" stands on one line at text size 1.0 on phones 360 and 411 dp wide. At larger text it may wrap, but no line ends with the separator "·". Source: User 2026-12-19, "Bei Systemschrift 1,3 nichts abgeschnitten" and the phone test (at 411 dp "·" ended line 1 and "täglich" stood alone).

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
