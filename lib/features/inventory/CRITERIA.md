# Inventory – Acceptance Criteria

Feature: the Vorrat and its eat page. This file holds the question
"Vorrat ist bald leer, auf Einkaufsliste setzen?" from issue #943 (faster
adding to the shopping list) and, at the end, old piece items in the diary
(K10).

Sources used in this file:

- Issue #943 (text as of 2026-11-25: adding to the shopping list should be
  faster; open where from, among them the eat page and an empty package).
- User decisions of 2026-11-25 on #943, as recorded in the playground notes
  `shopping-943-decisions.md`, including its section "Kriterien-Rückfragen
  (2026-11-25)"; later lines override earlier ones. Lines the note marks as
  the session's own assumption are not sources.

Not sources: the code and the tests. Behaviors that no source decides are not
written here; they are open questions, marked "Not decided:".

Out of scope here: "Nicht mehr fragen" for the rest question after a barcode
scan (a separate issue).

How texts are checked: a test compares the words of a text, not its case.

## Running low after eating

### K1 – After eating from the Vorrat the app asks to put the food on the shopping list
Source: user decisions 2026-11-25 (no button and no row on the eat page, but a question of its own, in the user's words "Vorrat ist bald leer, auf Einkaufsliste setzen?"; it comes right after the tap on "Ins Tagebuch", once the entry is saved; two buttons, "Auf die Liste" and "Nicht jetzt").
Given: "Skyr" is in the Vorrat, and eating the amount I pick leaves it running low (K4).
When: I eat it from the Vorrat and tap "Ins Tagebuch".
Then: the diary entry is saved, and right after it the question "Vorrat ist bald leer, auf Einkaufsliste setzen?" shows with the buttons "Auf die Liste" and "Nicht jetzt".
When: I tap "Nicht jetzt".
Then: the question closes, and "Skyr" is not on the shopping list.
Must not: a button or a row for the shopping list on the eat page itself.
What "Auf die Liste" does: K5.

### K2 – The question comes only when eating takes from the Vorrat
Source: user decision 2026-11-25 (only when the eat really takes from the Vorrat: eating from the Vorrat, or a barcode-scanned food that is already in the Vorrat and is taken off by itself; not for eating without taking off, such as a catalog product or "Nicht abziehen").
| How I eat "Skyr", which would leave the Vorrat running low                    | Question after "Ins Tagebuch" |
| ----------------------------------------------------------------------------- | ----------------------------- |
| from its Vorrat item                                                          | yes                           |
| scanned by barcode, "Skyr" is in the Vorrat and is taken off by itself        | yes                           |
| picked as a catalog product, nothing is taken off the Vorrat                  | no                            |
| from the Vorrat with "Nicht abziehen"                                         | no                            |
| from its Vorrat item, combined with another food, "Mahlzeit ins Tagebuch"     | yes (K7; user decision 2026-12-05) |
Phone only: the barcode scan itself needs the camera; a test can start after the scan.

### K3 – The question comes once until the food is restocked
Source: user decision 2026-11-25 (the question comes only once, until the food is filled up again).
Given: after eating "Skyr" the question was shown once.
When: I eat "Skyr" from the Vorrat again and tap "Ins Tagebuch".
Then: the question does not show again.
When: "Skyr" is restocked in the Vorrat, and later an eat leaves it running low again.
Then: the question shows again.
Not decided: what counts as restocked. The building session reads it as "the Vorrat of the food is above the mark of K4 again" (decision note, marked as its own derivation, not confirmed by the user). Also open: whether "once" counts per Vorrat item or per food (K4 counts all packs of a food together); whether the answer ("Auf die Liste" or "Nicht jetzt") changes this.

### K4 – "Bald leer" means at most a quarter of one pack is left
Source: user decisions 2026-11-25 ("bald leer" is the same mark as "Fast leer" in the Vorrat: across all packs of the food at most a quarter of one pack is left; it stays so for #943 even though it comes late: „okay machen wir so“; the question also comes when the eat uses the Vorrat up completely; all packs of the same food count together, one left plus two new are three packs, as explained to the user without an objection).
All packs below are of "Magerquark", 500 g each. A quarter of one pack is 125 g.
| Vorrat after the eat                                   | Question after "Ins Tagebuch" |
| ------------------------------------------------------ | ----------------------------- |
| one pack, 125 g left                                   | yes                           |
| one pack, 100 g left                                   | yes                           |
| one pack, 300 g left                                   | no                            |
| nothing left: the eat used the Vorrat up completely    | yes                           |
| one full pack left of four (three used up)             | no                            |
| two opened packs, 60 g left in each (120 g together)   | yes                           |
| one pack with 100 g left and two new full packs        | no (1100 g together)          |
Not decided: the mark when the packs of one food have different sizes; foods counted in pieces rather than grams.

### K5 – "Auf die Liste" puts the food on the shopping list once
Source: user decision 2026-11-25 ("Auf die Liste" puts the Vorrat name with quantity 1 on the shopping list; when the food is already there, the question does not come; user: „ja“).
Given: "Magerquark" is not on the shopping list, and the question of K1 shows after eating it.
When: I tap "Auf die Liste".
Then: the shopping list has an open entry "Magerquark" (the name of the Vorrat item) with quantity 1.
Given: "Magerquark" is already on the shopping list.
When: an eat leaves it running low.
Then: the question does not show.
Not decided: which list ("Haushalt" or "Privat") the entry goes to in a shared household; whether a ticked entry under "Im Wagen" counts as "already on the list".

### K6 – Eating straight into the diary never asks
Source: bug report of the user 2026-12-02 (every AI scan of a meal created a shopping suggestion); user decision 2026-12-02 („Ja, nie vorschlagen“: only what was really put into the Vorrat, by receipt or "In den Vorrat", counts; what is eaten straight into the diary without keeping a rest never counts as used up); K2.
| How I eat "Lasagne", which is not in the Vorrat, and keep no rest | Question after "Ins Tagebuch" |
| ----------------------------------------------------------------- | ----------------------------- |
| AI estimate by photo                                              | no                            |
| AI estimate by text                                               | no                            |
| product from the search                                           | no                            |
| barcode scan                                                      | no                            |
Afterwards "Lasagne" is not suggested on the shopping list either (shopping list criteria, K77).
Not decided: when I keep a rest while eating straight into the diary and an eat later leaves that rest running low. Proposal of the coordinator, not confirmed by the user: it then lay in the Vorrat, so K1–K5 apply.

### K7 – A combined meal asks too when it leaves a Vorrat item running low
Source: phone test finding F13 of 2026-12-05 ("Sauerkraut" from the Vorrat, used up completely, combined with "Apfelmus" from the catalog search, "Mahlzeit ins Tagebuch": the question did not come); user decision 2026-12-05 („Ja, auch dort“); that the food from the search asks nothing was explained to the user without an objection (K6).
Given: "Sauerkraut" is in the Vorrat and not on the shopping list. In the Vorrat I pick "Mit anderem Lebensmittel kombinieren" and combine it with "Apfelmus" from the catalog search.
| What the meal leaves of "Sauerkraut" (K4)    | After "Mahlzeit ins Tagebuch" and the entry is saved                         |
| -------------------------------------------- | ---------------------------------------------------------------------------- |
| nothing left                                 | the question of K1, with "Auf die Liste" and "Nicht jetzt"                   |
| at most a quarter of one pack                | the question of K1                                                           |
| more than a quarter of one pack              | no question                                                                  |
When: the question shows and I tap "Auf die Liste".
Then: the shopping list has an open entry "Sauerkraut" with quantity 1 (K5), and no entry "Apfelmus".
K3 (once until restocked) and K5 (no question when "Sauerkraut" is already on the list) hold the same way.
Must not: the question or a shopping list entry for "Apfelmus", which never lay in the Vorrat.
Not decided: a meal that leaves several Vorrat items running low. Proposal of the coordinator, not confirmed by the user: one question, and "Auf die Liste" puts all of them on the list.
Not decided: storing the combined meal in the Vorrat as a dish instead of eating it ("In Vorrat").
Not decided: eating a dish that was stored before.

## Old piece items and the diary (finding "diary-writer-drops-piece-scale")

Sources used below:

- **Finding** = "diary-writer-drops-piece-scale" in the Kochmodus read-only
  check of 2026-11-13: an old Vorrat item counted in "Stück", stored before
  the app saved a piece scale, shows 1000 times its stock after the cook eats
  from it through a diary entry, or after a diary entry that took from it
  gives stock back.
- **User 2026-12-04** = the user's yes to fix it (relayed by the orchestrator
  session).

### K10 – The diary keeps an old Stück item at its real count
Source: finding "diary-writer-drops-piece-scale"; user 2026-12-04.
Given: an old Vorrat item "Eier" in Stück, stored before the app saved a piece
scale, with 6 of 6 Stück. Nothing has been cooked from it since.
When: the diary takes from it or gives back to it.
Then:

| Step (in order)                                           | Vorrat shows "Eier"  |
| --------------------------------------------------------- | -------------------- |
| Start                                                     | 6 of 6 Stück         |
| I eat 1 Eier from the diary                                | 5 of 6 Stück         |
| I delete that diary entry                                  | 6 of 6 Stück         |
| Again from 6 of 6: I eat 1                                 | 5 of 6 Stück         |
| The Kochmodus then offers "Eier" for "3 Eier"              | 5 Stück available    |

Must not happen: after any of these steps the stock jumps to thousands of
Stück (e.g. 5000), or the Kochmodus offers more eggs than the 6 that were
there.

Phone only: a regression check on a current (new) Stück item, because an old
item without a piece scale cannot be made on the phone: eat 1 from the diary,
delete the entry, and the Vorrat shows the same counts as above.

## Unified look: selection header, selection on the picture, Aussortieren tiles (#1021)

Sources used below:

- **Atlas 2026-12-09** = the atlas run comment on issue #1021 (master
  467a239b7, 2026-12-09), findings 1 and 3: the title of the selection bar is
  cut ("1 au…") because "Lebensmittel kombinieren" takes the width; on
  "Aussortieren" and "Weggeworfen" (also for meals) "Anderweitig verbraucht"
  and "Zu viel gekocht" stand in lime text on a light lime tile and are hardly
  readable.
- **User 2026-12-10** = the user's decisions in chat of 2026-12-10, relayed by
  the orchestrator: (a) the title "N ausgewählt" shows in full; actions are
  icons only ("keine Beschriftung aber aussagekräftige Icons"); cutlery and a
  merge arrow were rejected; a check mark to combine ("ja okay besser") and an
  X to cancel; (b) the food's picture stays in the row ("bei dieser
  Kombi-Auswahl soll das Bild erhalten bleiben"), and the selection shows on
  the picture ("Checkbox soll über dem Bild gemalt werden oder ins Bild hinein
  unten irgendwo als Indikator").
- **Brief 2026-12-10** = the orchestrator's brief (not the user): the tile
  colour is chosen from the existing theme; the only requirement is that the
  text is readable on its tile.
- **Session 2026-12-10** = "Session decision 2026-12-10 (user rule: small
  things decided by the session)", relayed by the orchestrator: the form of
  the selection indicator and the contrast bar of K14.

The selection header is reached two ways; K11–K13 hold for both:

| Way in                                                        |
| ------------------------------------------------------------- |
| long press on a row in the Vorrat                             |
| "Mit anderem Lebensmittel kombinieren" on a food's eat page   |

### K11 – The selection header shows "N ausgewählt" in full
Source: Atlas 2026-12-09, finding 1; User 2026-12-10 (a).
Given: I am in the selection for combining, reached either way above.
| Foods selected | Title in the header |
| -------------- | ------------------- |
| 1              | "1 ausgewählt"      |
| 2              | "2 ausgewählt"      |
| 12             | "12 ausgewählt"     |
Then: the title shows whole, never cut with "…".

### K12 – The header actions are icons without words: check mark combines, X cancels
Source: User 2026-12-10 (a).
Given: I am in the selection for combining with "Skyr" and "Haferflocken"
selected, reached either way above.
Then: the header shows a check mark and an X as icons. No action in the
header carries a text label.
When: I tap the check mark.
Then: I go on to combining "Skyr" and "Haferflocken".
When: instead I tap the X.
Then: the selection ends; nothing is combined and nothing is eaten.
Must not: the text "Lebensmittel kombinieren" in the header; a cutlery icon or
a merge arrow for combining (both rejected by the user).
Phone only: whether the two icons read clearly at a glance.

### K13 – While selecting, the picture stays and the selection shows on it
Source: User 2026-12-10 (b); Session 2026-12-10 (form, corner, unselected
state, food without a picture, list rows only); Review 2026-12-10 (screen
reader).
Given: "Skyr" has a picture and "Haferflocken" has none (it shows the
placeholder with its initial "H"); both are in the Vorrat; I am in the
selection for combining, reached either way above.
| Row            | State        | Lower right corner of the picture or placeholder |
| -------------- | ------------ | ------------------------------------------------ |
| "Skyr"         | not selected | a small empty circle                             |
| "Skyr"         | selected     | a small check mark                               |
| "Haferflocken" | not selected | a small empty circle, on the placeholder         |
| "Haferflocken" | selected     | a small check mark, on the placeholder           |
Then: the picture (or the placeholder with "H") stays visible in the row;
the indicator covers only its lower right corner.
When: I tap a selected row again.
Then: its check mark turns back into the empty circle.
Screen reader (source: Review 2026-12-10, regression: the old checkbox
announced it): in the selection mode each selectable food row tells the
screen reader whether it is selected or not; when I tap the row, the state it
tells changes with it.
Applies to (Session decision 2026-12-10, user rule: small things decided by
the session): the list rows only. In the Kacheln view a selected tile keeps
showing its selection as tile fill and border, because the tile never hid the
picture.
Must not: a checkbox takes the place of the picture in the row; a box over
the whole picture.
Phone only: whether the indicator is easy to see on light and dark pictures.

### K14 – The tiles on "Aussortieren" and "Weggeworfen" are readable
Source: Atlas 2026-12-09, finding 3; Brief 2026-12-10; Session 2026-12-10
(contrast bar 3:1, the bar the theme uses for accent text).
Given: I take a Vorrat item or a meal out through "Aussortieren" or
"Weggeworfen".
Then: wherever the tile "Anderweitig verbraucht" or "Zu viel gekocht" shows
there, its title text has a contrast of at least 3:1 against the tile, the
tile's colour taken as composited on the sheet behind it. The colours come
from the existing theme.
| Theme | Accent colour           | Contrast of the title text |
| ----- | ----------------------- | -------------------------- |
| light | each the app offers     | at least 3:1               |
| dark  | each the app offers     | at least 3:1               |
Must not: lime text on a light lime tile (the reported defect).

Not covered (orchestrator 2026-12-10): the filter chips half under the search
row (Atlas finding 1, second half) are a scroll artifact of the atlas run, not
an app bug.

## "Produkt wechseln": failed suggestion sources (PR #1059)

### K15 – "Produkt wechseln" says so when the suggestions could not be loaded
Source: CI review of PR #1059 + architecture/errors.md (a failure must not
look like "nothing found"); sibling rules product_search_hub K3 and scanner
B10 on this branch; session proposal 2026-12-11, user may object.
The suggestions of the picker come from the learned assignments, the yamt
catalog of shared foods and the product search on the server. Here "failed"
means the source gave no answer (e.g. no connection, server error), not that
it answered with no hits.
Given: a Vorrat item "Bananen"; I tap "Produkt wechseln" on it.
| Catalog  | Product search | Picker has a suggestion | Picker shows                                                |
| -------- | -------------- | ----------------------- | ----------------------------------------------------------- |
| failed   | failed         | no                      | hint "Vorschläge konnten nicht geladen werden."             |
| failed   | answered       | no                      | hint "Vorschläge konnten nicht geladen werden."             |
| answered | failed         | no                      | hint "Vorschläge konnten nicht geladen werden."             |
| failed   | answered       | yes ("Bananen lose")    | the suggestion "Bananen lose", no hint                      |
| answered | failed         | yes ("Bananen")         | the suggestion "Bananen", no hint                           |
| answered | answered       | no                      | no hint; the picker as it shows today when nothing is found |
A suggestion from a learned assignment counts as a suggestion: then no hint
shows, whatever the catalog and the product search did.
Then, in every row: the picker opens; "Produkt suchen oder Barcode scannen"
stays there and works as today.
The hint stands inline in the picker, as a short, quiet text line without a
button, like the hint on the receipt card (scanner B10).
Must not: a snackbar or an error dialog for these failures (the picker is a
sheet on the root navigator, which hides snackbars); raw error text in the
picker; the picker staying closed.
Not covered: a retry button for the suggestions; a failure of only the
learned assignments (legacy, separate).
Phone only: whether the hint is readable in the picker and quiet enough.

## Losing access to a shared household's Vorrat

### K16 – Losing access to the shown household shows a hint and then my own Vorrat
Changed 2026-12-11: the switch is no longer silent, and it happens only after
the server confirms the loss (before: silent switch, also on a refused Vorrat
load).
Source, user decision 2026-12-11 (via the orchestrator): when I am removed
from a shared household, the app shows a hint and does not switch silently to
my own Vorrat; the hint comes only when the server confirms that my access is
gone, never because the household is not visible for lack of a connection.
Source, proposal 2026-12-11, user may object: the switch happens together
with the hint; the dialog text and its one button; the hint shows once per
loss; no hint when I leave on this device; the screen table below; what
counts as "not confirmed"; my own household's membership is out of scope.
Given: my own household has "Skyr" and the meal "Linsensuppe" in the Vorrat;
the shared household whose Vorrat is shown has "Hafermilch"; I am on any
screen of the app.
When: the server confirms that I am no longer a member of the shown shared
household (for example the admin removed me, I left it on another device, or
it was deleted).
Then: a dialog shows once, on the screen I am on:
| Part   | German                                                                                       | English                                                                                              |
| ------ | -------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------- |
| title  | "Nicht mehr im Haushalt"                                                                     | "No longer in the household"                                                                         |
| body   | "Du hast keinen Zugang mehr zum geteilten Haushalt. Wir zeigen dir wieder deinen eigenen Haushalt." | "You no longer have access to the shared household. We are showing your own household again." |
| button | "OK"                                                                                         | "OK"                                                                                                 |
"OK" only closes the dialog; I stay on the screen I was on.
And: my own household is the shown one; each screen below shows my own
Vorrat:
| Screen                                   | Shows                                   |
| ---------------------------------------- | --------------------------------------- |
| Vorrat page                              | "Skyr" and "Linsensuppe"                |
| Kochmodus                                | Vorrat items from my own Vorrat only    |
| Kochbuch overview                        | Vorrat meals from my own Vorrat only    |
| diary quick-eat, Vorrat picker           | "Skyr" and "Linsensuppe"                |
| shopping suggestions from the Vorrat     | suggestions from my own Vorrat only     |
When: I tap "OK" and then open or reopen any of these screens.
Then: the dialog does not show again for this loss.
Must not: "Hafermilch" showing anywhere after the confirmed loss; an error
with "Erneut versuchen" or "Vorschläge erneut laden" on these screens for
this case; the dialog showing a second time for the same loss.

Not confirmed by the server: no dialog and no switch.
| Case                                                                                         | Then                                                                                                                         |
| -------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------- |
| no connection; a Vorrat load fails for another reason than lost access (e.g. no network)      | the screens show their error with retry as before: "Vorschläge erneut laden" on the shopping suggestions, "Erneut versuchen" on the others; the shared household stays the shown one |
| a Vorrat load is refused for lack of access, but the server has not confirmed that my membership ended | same as the row above: error with retry, no dialog, no switch                                                                 |
| my membership entry is missing only in the device's offline copy, with no server answer yet  | no dialog, no switch; the shared household stays the shown one                                                               |

I leave the household myself on this device: no dialog from this criterion;
the existing feedback "Haushalt verlassen." stays as it is.
Out of scope, stays as it is: my membership in my own household ends (the
admin case that moves me to a new empty household); this criterion adds no
change and no dialog there.
Phone only: that the dialog comes on a real removal by a second account (only
the other account can remove me).
