# Inventory – Acceptance Criteria

Feature: the Vorrat and its eat page. This file holds the question
"Auf die Einkaufsliste setzen?" from issue #943 (faster
adding to the shopping list), old piece items in the diary (K10), and
editing a combined meal (K17–K28, issue #903).

Sources used in this file:

- Issue #943 (text as of 2026-11-25: adding to the shopping list should be
  faster; open where from, among them the eat page and an empty package).
- User decisions of 2026-11-25 on #943, as recorded in the playground notes
  `shopping-943-decisions.md`, including its section "Kriterien-Rückfragen
  (2026-11-25)"; later lines override earlier ones. Lines the note marks as
  the session's own assumption are not sources.

Not sources: the code and the tests. Behaviors that no source decides are not
written here; they are open questions, marked "Not decided:".

The section "Turning off the rest question" at the end holds issue #1027: the
rest question after a barcode scan gets a switch "Nicht mehr fragen" and a
settings row (K48–K51). It has its own sources, listed there. The same holds
for the last section, sharing a product I create myself (K52).

How texts are checked: a test compares the words of a text, not its case.

## Running low after eating

### K1 – After eating from the Vorrat the app asks to put the food on the shopping list
Source: user decisions 2026-11-25 (no button and no row on the eat page, but a question of its own; it comes right after the tap on "Ins Tagebuch", once the entry is saved; two buttons, "Auf die Liste" and "Nicht jetzt"); #1062, User 2026-12-11 ("Keine ahnung was für vorrat. Es soll deutlicher werden mit bild"); User 2026-12-29 ("Ja, jetzt mit", also to "ist leer").
Given: "Skyr" is in the Vorrat, and eating the amount I pick leaves it running low (K4).
When: I eat it from the Vorrat and tap "Ins Tagebuch".
Then: the diary entry is saved, and right after it the question shows which food it means, and the buttons "Auf die Liste" and "Nicht jetzt".
| The eat leaves      | The question shows                                                                       |
| ------------------- | ---------------------------------------------------------------------------------------- |
| at most a quarter   | the picture of "Skyr", "Skyr", "Vorrat ist bald leer", "Auf die Einkaufsliste setzen?"   |
| nothing of any pack | the picture of "Skyr", "Skyr", "Vorrat ist leer", "Auf die Einkaufsliste setzen?"        |
In English: "Stock is running low", "Out of stock", "Put it on the shopping list?".
And: the picture is the product photo, else the drawn icon, else the first letter.
And: a long name shows in full, and at the largest system font question and both buttons are always whole on screen; only the foods scroll when they do not fit.
And: "Skyr eingetragen" with "Rückgängig" never covers the question; it shows after the answer (core widgets SB9).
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
Not decided: which list ("Haushalt" or "Privat") the entry goes to in a shared household.
Given: "Magerquark" was ticked off and stands only under "Zuletzt verwendet" on the shopping list.
When: an eat leaves it running low.
Then: the question shows: a ticked entry is not on the list (shopping K115, K124); "Auf die Liste" brings it back as the newest entry with quantity 1.
Changed 2026-12-22 (#1068): the cart "Im Wagen" is gone; the open point about a ticked entry is closed by the user decision 2026-12-20 (#1068) that a ticked entry is off the list.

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
And: a meal that leaves several Vorrat items running low asks once. The question shows each of them with picture, name and "Vorrat ist bald leer" or "Vorrat ist leer" (user 2026-12-29: it shows which ones are meant), and "Auf die Liste" puts all of them on the list (proposal of the coordinator, user may object).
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
  the selection indicator and the contrast bar of K14 (K14 retired
  2026-12-22).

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
Changed 2026-12-22 (#967, core widgets G1, G2): a food without a picture
now shows its drawn icon on the placeholder when it has one, else the
initial. The rows below hold the same for "Haferflocken" with the icon
`muesli`: the circle or check mark sits on the lower right corner of the
drawn icon, and the drawing stays visible.
| Row            | State        | Lower right corner of the picture or placeholder |
| -------------- | ------------ | ------------------------------------------------ |
| "Skyr"         | not selected | a small empty circle                             |
| "Skyr"         | selected     | a small check mark                               |
| "Haferflocken" | not selected | a small empty circle, on the placeholder         |
| "Haferflocken" | selected     | a small check mark, on the placeholder           |
Then: the picture (or the placeholder with "H") stays visible in the row;
the indicator covers only its lower right corner.
Changed 2026-12-29 (K170, #1021; proposal, user may object): the kcal bar
stands at the lower end of the picture, so the circle and the check mark sit
in its upper right corner and never cover the bar. Read "lower right" above
so.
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
Retired 2026-12-22: the reason sheets "Aussortieren" and "Weggeworfen" are
deleted (user decision 2026-12-22, review of #1041); since 2026-12-21 the
app no longer opened them (K70, K75). Git keeps them. Before, the tile
titles "Anderweitig verbraucht" and "Zu viel gekocht" had to reach a
contrast of at least 3:1 against their tile (Atlas 2026-12-09, finding 3).

Not covered (orchestrator 2026-12-10): the filter chips half under the search
row (Atlas finding 1, second half) are a scroll artifact of the atlas run, not
an app bug.

## "Produkt wechseln": failed suggestion sources (PR #1059)

### K15 – "Produkt wechseln" says so when the suggestions could not be loaded
Retired 2026-12-24: "Produkt ersetzen" on a Vorrat item no longer opens the
picker with suggestions; it opens the product search as a sheet (user
2026-12-24, "aber ersetzen ist dann die suche ohne mehrfachauswahl und als
sheet"; product_search_hub K68). A failed search there shows as
product_search_hub K3 to K5 and K76 say. The text below is kept for the
record.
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
| "Geht aus" in the shopping tray (shopping K118) | Vorrat items from my own Vorrat only |
When: I tap "OK" and then open or reopen any of these screens.
Then: the dialog does not show again for this loss.
Must not: "Hafermilch" showing anywhere after the confirmed loss; an error
with "Erneut versuchen" on these screens for this case; the dialog showing
a second time for the same loss.
Changed 2026-12-22 (#1068): the tab "Vorschläge" of the shopping list is
gone; its place is "Geht aus" in the tray (shopping K118), whose retry
button reads "Erneut versuchen" (shopping K132), not "Vorschläge erneut
laden".

Not confirmed by the server: no dialog and no switch.
| Case                                                                                         | Then                                                                                                                         |
| -------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------- |
| no connection; a Vorrat load fails for another reason than lost access (e.g. no network)      | the screens show their error with retry as before: "Erneut versuchen" on every screen, "Geht aus" in the shopping tray included (shopping K132; changed 2026-12-22 (#1068)); the shared household stays the shown one |
| a Vorrat load is refused for lack of access, but the server has not confirmed that my membership ended | same as the row above: error with retry, no dialog, no switch                                                                 |
| my membership entry is missing only in the device's offline copy, with no server answer yet  | no dialog, no switch; the shared household stays the shown one                                                               |

I leave the household myself on this device: no dialog from this criterion;
the existing feedback "Haushalt verlassen." stays as it is.
Out of scope, stays as it is: my membership in my own household ends (the
admin case that moves me to a new empty household); this criterion adds no
change and no dialog there.
Phone only: that the dialog comes on a real removal by a second account (only
the other account can remove me).

## Editing a combined meal (issue #903)

Sources used below:

- **Issue #903** = repinw/yamt#903, "editing a combined meal mixes up the
  ingredient assignment" (audit of 2026-10-27): a meal can hold one Vorrat
  item as two ingredients, each filling its own recipe row. Bug 1: saving
  such a meal after changing amounts or portions must work; the x and the
  ruler of one ingredient act on that ingredient only; removing one of the
  two opens its own row again and gives its stock back. (Changed
  2026-12-26: the ruler is gone; the amount field under the row, K158,
  takes its place.) Bug 5: an
  ingredient keeps the recipe row it fills when its nutrition was entered
  by hand.
- **Decision 2026-12-10** = the orchestrator session on the user's behalf:
  criteria and acceptance tests are required for this fix.
- features.md, "Inventory" (the meal detail page, "Zeile füllen", the meal
  editor) for the words.

Common setup for K17–K20: a recipe with the rows "100 g Mehl" and "50 g
Mehl" was cooked into a meal of 4 Portionen. Both rows are filled from the
same Vorrat item "Mehl", which held 200 g before; 50 g are left in it. No
portion is eaten yet. I open the meal's detail page and edit the meal (meal
editor).

Decisions 2026-12-10, decided by the session under the user's rule of
2026-12-10 that small gaps are decided and reported (user may object):
- An added Vorrat item never fills a row without an amount by itself (K22),
  because the app never assigns a Vorrat item to a recipe row itself.
- A Vorrat item kept in grams never closes a row in pieces (K23), because of
  #860: no meal stores a conversion from grams to pieces today.
- Changed ingredients keep the weighed final weight (K24), because it was
  measured on the real pot; the cook can weigh again with "Gewicht ändern".
- "Rückgängig" after an edit restores the meal as it was before the edit,
  and the Vorrat stays whole (K25). It is offered only right after the save
  and is gone once a row is filled (tester report 2026-12-10).
- A food removed with its x and added again with "+ Lebensmittel
  hinzufügen" is a new ingredient of its own and fills no recipe row; the
  rows of the removed ingredients stay open until the cook fills them
  (K26), because the app never assigns a Vorrat item to a recipe row itself
  and a removed ingredient comes back as an open row (features.md).
- User decision 2026-12-10, not a session decision ("ja passt, lass es
  getrennt"): two ingredients from the same Vorrat item stay two separate
  rows in the meal editor and are not merged into one (K17).
- User rule „nie Vorrat-Item raten“, confirmed 2026-12-13 by the
  orchestrator and directly by the user on 2026-12-13 with the words „nie
  selbst füllen“, not a session decision: a food added with "+ Lebensmittel
  hinzufügen" never fills an open recipe row by itself, whatever row, also
  one that was open before the editor was opened and whose name and amount
  fit the food; only the cook fills rows through "Zutat ergänzen" → "Zeile
  füllen" (K27). The gap was found in the phone test of 2026-12-13 on commit
  bdae24033.
- User rule „nie Vorrat-Item raten“, confirmed 2026-12-13 by the
  orchestrator on the user's behalf for raising an amount (the user's own
  words „nie selbst füllen“ of 2026-12-13 were about added foods): raising
  the amount of an ingredient in the meal editor never fills an open recipe
  row by itself; after saving, the detail page shows the same open rows the
  editor showed before the save (K28). The same holds when a removed food is
  added again with the same amount (second case of K26). Both gaps were
  found by the reviewer run of 2026-12-13.

Not decided (open with the user, #903 bug 4): whether lowering an amount
opens the rest as a row. No criterion is written for it.

### K17 – The meal editor shows one ingredient per row, also from the same Vorrat item
Source: issue #903 bug 1; user decision 2026-12-10 ("ja passt, lass es getrennt").
The meal comes to hold "Mehl" twice in each of these ways:
| How the two rows were filled from "Mehl"                                                | Meal editor shows                                                        |
| --------------------------------------------------------------------------------------- | ------------------------------------------------------------------------ |
| both while cooking the recipe                                                           | two ingredients "Mehl", 100 g and 50 g, each with its own amount and x    |
| "100 g Mehl" while cooking; "50 g Mehl" left open, later "Zutat ergänzen" → "Zeile füllen" with "Mehl" from the Vorrat | the same two ingredients                                    |
Must not: one merged ingredient "Mehl" with 150 g, or only one of the two.
Changed 2026-12-26 (#1062, user 2026-12-26 „alle lineale sollen aus dem
appcode raus“): "its own ruler and x" became "its own amount and x"; the
amount is typed in the field under the row (K158), no ruler.

### K18 – Amount and x of one ingredient act on that ingredient only
Source: issue #903 bug 1; decision 2026-12-10.
Given: the common setup, in the meal editor.
| Step                                          | Ingredient "Mehl" (row "100 g Mehl") | Ingredient "Mehl" (row "50 g Mehl") | Open rows            | Vorrat "Mehl" after saving |
| --------------------------------------------- | ------------------------------------ | ----------------------------------- | -------------------- | -------------------------- |
| I type 120 into the field of the 100 g one    | 120 g                                | 50 g (unchanged)                    | none                 | 30 g                       |
| I tap the x of the 50 g one                    | 100 g (unchanged)                    | gone                                | "50 g Mehl"          | 100 g                      |
| I tap the x of the 100 g one                   | gone                                 | 50 g (unchanged)                    | "100 g Mehl"         | 150 g                      |
Each step starts again from the common setup and ends with saving.
The x of an ingredient on the meal's detail page ("Zuordnung entfernen") acts the same way: it opens that ingredient's own row and gives back only its amount.
Must not: the typed amount or the x changes both ingredients, or the open row reads the other ingredient's amount.
Changed 2026-12-26 (#1062, user 2026-12-26): title and first step were "Ruler and x" and "I move the ruler of the 100 g one to 120 g"; the results stay the same. Each ingredient's limit is still what the meal took plus what the Vorrat holds, shared with the other ingredient of the same item (K154).

### K19 – Saving the edited meal works and shows the change
Source: issue #903 bug 1 (the save of such a meal fails silently today; it must work); decision 2026-12-10.
Given: the common setup, in the meal editor.
| What I change before saving                     | After saving, the meal's detail page shows                                  |
| ----------------------------------------------- | --------------------------------------------------------------------------- |
| the 100 g ingredient to 120 g                   | "Mehl" 120 g and "Mehl" 50 g, no open row                                    |
| the portions from 4 to 2                        | 2 Portionen, both "Mehl" ingredients still there, each filling its own row   |
| nothing but the name                            | the new name, both "Mehl" ingredients unchanged                              |
Must not: the editor closes and the meal stays as before without a message.

### K20 – Two ingredients from one Vorrat item never take more than the Vorrat holds
Source: issue #903 bug 1 (the save must work, so it cannot fail for lack of stock); decision 2026-12-10.
Given: the common setup: the two ingredients hold 150 g, 50 g are left in "Mehl", so 200 g are there for both together.
| Change in the meal editor                                       | Expected                                                   |
| --------------------------------------------------------------- | ---------------------------------------------------------- |
| 100 g one to 150 g, 50 g one unchanged                          | allowed: 200 g together, the save works, 0 g left in "Mehl" |
| 100 g one to 151 g or more, 50 g one unchanged                  | not reachable: the two together never go above 200 g        |
| 50 g one removed (x), then 100 g one to 200 g                   | allowed: the save works, 0 g left in "Mehl", the row "50 g Mehl" stays open (K28) |
| 100 g one to 50 g, then 50 g one to 150 g                       | allowed: 200 g together                                     |
Must not: a save that fails because the two ingredients together take more than "Mehl" holds.

### K21 – An ingredient with hand-entered nutrition keeps its recipe row
Source: issue #903 bug 5; decision 2026-12-10; tester report 2026-12-10 (no screen lets the cook enter nutrition by hand for an ingredient of a meal being edited).
Given: a meal cooked from a recipe with the row "150 g Nudeln", filled by the Vorrat food "Barilla Fusilli" (150 g) whose nutrition values were entered by hand. No portion is eaten yet.
When: I edit the meal, change anything (for example the name or the amount of another ingredient), and save; later I remove "Barilla Fusilli" from the meal.
Then: the open row reads "150 g Nudeln", the recipe row it filled.
Must not: an open row "150 g Barilla Fusilli" under the product's name.
Note: this criterion does not say where the nutrition was entered by hand; no screen does it for an ingredient of a meal that is being edited today (tester report 2026-12-10).

### K22 – An added Vorrat item does not fill a row without an amount by itself
Source: decided by the session under the user's rule of 2026-12-10 that small gaps are decided and reported (2026-12-10); user may object.
Given: a meal with the open recipe row "Salz" (no amount) and "Salz" in the Vorrat. No portion is eaten yet.
When: in the meal editor I add "Salz" with "+ Lebensmittel hinzufügen" and save.
Then: the meal holds "Salz" as an ingredient of its own, and the row "Salz" is still open, with "Zutat ergänzen" on the detail page.
When: I fill the row through "Zutat ergänzen" → "Zeile füllen".
Then: the row is filled.
Must not: the added "Salz" closes the row "Salz" without the cook choosing it there.

### K23 – A Vorrat item in grams never closes a row in pieces
Source: decided by the session under the user's rule of 2026-12-10 that small gaps are decided and reported (2026-12-10); #860; user may object.
Given: a meal with the open recipe row "2 Zwiebeln" and a Vorrat item "Zwiebeln" kept in grams. No portion is eaten yet.
When: in the meal editor I add "Zwiebeln" with "+ Lebensmittel hinzufügen" and save.
Then: the meal holds "Zwiebeln" in grams as an ingredient of its own, and the row "2 Zwiebeln" is still open.
Must not: the row "2 Zwiebeln" is closed by the gram item.

### K24 – Changing the ingredients keeps the weighed final weight
Source: decided by the session under the user's rule of 2026-12-10 that small gaps are decided and reported (2026-12-10); user may object.
Given: the common setup, and the meal was weighed at 800 g.
| What I change in the meal editor before saving | Meal weight after saving |
| ---------------------------------------------- | ------------------------ |
| the 100 g "Mehl" to 120 g                      | 800 g                    |
| the 50 g "Mehl" removed (x)                    | 800 g                    |
| a Vorrat food added with "+ Lebensmittel hinzufügen" | 800 g              |
Then: "Gewicht ändern" is still offered, so I can weigh again.
Must not: the weight is dropped or recomputed from the ingredients.
K24 is about weighed meals; a combined meal whose weight is only the sum of its ingredients follows K159 (added 2026-12-26).
The table in the meal editor shows the weighed weight before saving (K160, added 2026-12-27).

### K159 – A combined meal that was never weighed keeps the sum of its ingredients as its weight
Source: phone test of #1062 on 2026-12-26 (bug: the editor showed "gesamt 270 g" and 986 kcal, after saving the meal still weighed 240 g on the Vorrat row and in "Portion (240 g)", and the table counted 411 instead of 365 kcal per 100 g); order of the orchestrator 2026-12-26; the rows are a session proposal 2026-12-26, user may object.
Rule: a meal combined from Vorrat foods ("Mit anderem Lebensmittel kombinieren" → "In Vorrat" → "In den Vorrat") that was never weighed has the sum of its ingredients as its weight, and keeps it after every change of its ingredients: in the meal editor, with the x of an ingredient on the meal's page, and through "Zutat ergänzen" → "Zeile füllen" (changed 2026-12-26, order of the orchestrator; session proposal, user may object). Never weighed means: no pot was weighed at "Gekocht", no "Gewicht ändern", not from the cooking mode, no longer "Im Topf". A weighed meal keeps its weight (K24).
Given: "Reis" 80 g, "Butter" 60 g and "Zwiebel" 100 g combined that way, 1 portion, never weighed; the meal weighs 240 g (with "Butter" at 90 g it has 986 kcal). All portions are still there. I edit the meal in the meal editor and save.
| What I do before saving                                                | Meal weight after saving, everywhere (Vorrat row, "Portion (… g)", the table per 100 g) |
| ---------------------------------------------------------------------- | ---------------------------------------------- |
| "Butter" from 60 g to 90 g                                             | 270 g; the table counts 365 kcal per 100 g (986 kcal / 270 g) |
| the same, with 2 portions                                              | 270 g, "Portion (135 g)"                         |
| "Zwiebel" removed (x), 50 g "Käse" from the Vorrat added               | 190 g (80 + 60 + 50)                             |
| 200 ml "Milch" added                                                   | no weight in grams: as a meal combined with a food in ml today, the Vorrat row counts portions, not grams, the eat page has the field "Portion" and no "Gramm" (K111, "never weighed"), and "Gewicht ändern" is not offered |
| after the row above, a second edit: "Milch" removed (x)                | 240 g again                                      |
| one "Ei" in Stück added                                                | no weight in grams, as with "Milch"              |
| only the name changed                                                  | 240 g                                            |
| only the portions changed to 2                                         | 240 g, "Portion (120 g)"                         |
| "Butter" to 90 g, then "Rückgängig" right after the save (K25)         | 240 g                                            |
Weighed meals, same foods, "Butter" from 60 g to 90 g (K24):
| How the meal got its weight                                            | Meal weight after saving                         |
| ---------------------------------------------------------------------- | ------------------------------------------------ |
| a pot weighed at "Gekocht", 300 g                                      | 300 g                                            |
| "Gewicht ändern" to 300 g                                              | 300 g                                            |
| "Gewicht ändern" to 240 g, the same as the sum                         | 240 g (it was weighed)                           |
| "Gewicht ändern" to 240 g; a first edit changes only the portions to 2, save; a second edit "Butter" to 90 g, save | 240 g after both saves, "Portion (120 g)": it was weighed |
| the same, with the x of "Butter" on the meal's page instead of the second edit | 240 g                                     |
| the same, with "Zutat ergänzen" → "Zeile füllen" instead of the second edit | 240 g                                        |
| "Stück" picked at "Gekocht" (served in pieces, no weight)              | no weight; pieces have none                      |
The four rows of the portions and of the second edit, and the row of the ml food below: source PR review 2026-12-27, they follow from K24 and K159; session proposal, user may object.
A combined meal with 200 ml "Milch": at "Gekocht" I pick a pot but type no weight; on another device "Milch" is taken out of the meal; I save "Gekocht" → the meal weighs the sum (240 g) and counts as never weighed; "Butter" from 60 g to 90 g in the meal editor then gives 270 g.
On the meal's page, without the meal editor (source: order of the orchestrator 2026-12-26; session proposal, user may object). Same setup, "Butter" at 60 g:
| What I do on the meal's page                                                                 | Meal weight after it                |
| -------------------------------------------------------------------------------------------- | ----------------------------------- |
| the x of "Butter" in the box "Zutaten" ("Zuordnung entfernen"); its row is open again, as today | 180 g                            |
| then that open row filled again through "Zutat ergänzen" → "Zeile füllen" with 60 g "Butter" from the Vorrat | 240 g               |
| both steps on a meal weighed with a pot at "Gekocht", 300 g (K24)                            | 300 g after each step               |
Meals saved before this fix with a wrong weight (240 g while the ingredients add up to 270 g) are not changed by the app, also not by a later edit, because their weight is no longer the sum; "Gewicht ändern" corrects them.
Must not: the editor shows one "gesamt" and the saved meal another; a weighed weight replaced by the sum.
The table in the meal editor shows this weight before saving (K160, added 2026-12-27).

### K160 – The table in the meal editor shows the meal as it will be after saving
Source: phone test of #1062 on 2026-12-27 (bug: a combined meal, "Reis" 80 g and "Butter" 90 g, weighed with "Gewicht ändern" at 200 g; in the meal editor "Butter" to 70 g; the table showed "gesamt 150 g" and 532 kcal per 100 g, the saved meal weighs 200 g with 399 kcal per 100 g); the rule follows from K24 and K159; the rows are a session proposal 2026-12-27, user may object.
Rule: while I edit, the table's weight ("gesamt …", or "Portion …" with more than one portion) and its column "Je 100 g" are the ones the meal has after saving: the weighed weight for a weighed meal (K24), the ingredients' sum for a meal never weighed (K159). Both follow every key and every change of the portions. kcal, the macros and every other nutrient in the table stay the sum of the ingredients, as today.
Given: "Reis" (350 kcal per 100 g) 80 g and "Butter" (740 kcal per 100 g) 90 g, 1 portion, 946 kcal. All portions are still there unless the row says otherwise.
| How the meal got its weight, and what I do in the meal editor                 | The table in the editor                                                     |
| ----------------------------------------------------------------------------- | --------------------------------------------------------------------------- |
| "Gewicht ändern" to 200 g; "Butter" to 70 g                                   | "gesamt 200 g", 798 kcal, "Je 100 g" 399 kcal                               |
| a pot weighed at "Gekocht", 300 g; "Butter" to 70 g                           | "gesamt 300 g", 798 kcal, "Je 100 g" 266 kcal                               |
| the cooking mode put it into the Vorrat at 600 g; "Butter" to 70 g            | "gesamt 600 g", 798 kcal, "Je 100 g" 133 kcal                               |
| "Gewicht ändern" to 200 g; portions to 2                                      | "Portion 100 g", 473 kcal, "Je 100 g" 473 kcal                              |
| "Gewicht ändern" to 200 g; 200 ml "Milch" (64 kcal per 100 ml) added          | "gesamt 200 g", 1074 kcal, "Je 100 g" 537 kcal                              |
| the meal also holds one "Ei" in Stück; "Gewicht ändern" to 200 g; I open the editor | "gesamt 200 g", the kcal with the "Ei", "Je 100 g" of them on 200 g   |
| never weighed (K159); "Butter" to 70 g                                        | "gesamt 150 g", 798 kcal, "Je 100 g" 532 kcal, as today                     |
| never weighed; 200 ml "Milch" added                                           | "gesamt 170 g + 200 ml", no column "Je 100", as today                       |
| no weight after saving: "Stück" picked at "Gekocht" (served in pieces), still "Im Topf", a recipe or cooking-mode meal that was not weighed, a combined meal with "wiegen" chosen and nothing typed | as today: the ingredients' sum ("gesamt 170 g", or "Portion …" with more portions) and "Je 100 g" of that sum |
| "Gewicht ändern" to 200 g; I open the editor and change nothing               | "gesamt 200 g", 946 kcal, "Je 100 g" 473 kcal: the same as the meal's eat page ("Portion (200 g)") |
Portions already eaten (the ingredients are locked, the portions cannot change), and one row with all portions there after a weighing on the eat page. Given: a meal of 4 portions, 1000 kcal, weighed at 800 g at "Gekocht".
| What happened before I open the editor                                        | The table in the editor, the same as the meal's eat page                    |
| ----------------------------------------------------------------------------- | --------------------------------------------------------------------------- |
| 1 portion eaten                                                               | "Portion 200 g", 250 kcal, "Je 100 g" 125 kcal                              |
| 2 portions eaten, then the pot weighed on the eat page, 300 g left            | "Portion 150 g", 250 kcal, "Je 100 g" as on the eat page (1000 kcal × 0,5 on 300 g, about 167 kcal): the newest weighing counts |
| a meal of 1 portion, 400 g, half of it eaten                                  | "gesamt 400 g": the whole meal, not the 200 g left                          |
| nothing eaten, 800 g at "Gekocht", then the pot weighed on the eat page with all 4 portions there, 300 g; in the editor the portions to 2 (source: PR review 2026-12-27, follows from K24 and K159; session proposal, user may object) | "Portion 150 g" before and after saving: a weighing stays when all portions are there, as with "Anders teilen" (K83) |
| a meal of 1 portion, 401 g, half of it eaten                                  | "gesamt 401 g", not 402 g: the food left is rounded, the whole is not taken from it |
Rounding (session proposal 2026-12-27, user may object): the editor writes one decimal ("Portion 333,3 g"), the eat page whole grams ("333 g"), both as today; they agree when they are equal rounded to whole grams, and "Je 100 g" may differ by one rounded kcal.
The headers read differently on the two pages ("Portion 200 g" in the editor, "1 Portion · 200 g" on the eat page); the grams, the kcal and "Je 100 g" are what must agree.
"gesamt" and "Portion" always mean the whole meal or one portion of it, never only what is left, as today. After a weighing of the food left, the whole meal is what that weighing counts for all portions (600 g in the second row above), as the eat page counts it.
Must not: two weights for the same meal, in the editor and after saving or on the eat page; "gesamt 150 g" in the editor of a meal weighed at 200 g; "gesamt 170 g + 200 ml" for a weighed meal.

### K25 – "Rückgängig" after an edit restores the meal as before the edit
Source: decided by the session under the user's rule of 2026-12-10 that small gaps are decided and reported (2026-12-10); user may object.
Source of the line on when "Rückgängig" is offered: tester report 2026-12-10.
Given: the common setup. In the meal editor I tap the x of the 50 g "Mehl" and save: the row "50 g Mehl" is open, "Mehl" holds 100 g.
| What I do after saving, before "Rückgängig" | After "Rückgängig": meal                  | Vorrat "Mehl" |
| ------------------------------------------- | ----------------------------------------- | ------------- |
| nothing                                     | "Mehl" 100 g and "Mehl" 50 g, no open row | 50 g          |
"Rückgängig" is offered only right after the save; once a row of the meal is filled (for example "50 g Mehl" through "Zeile füllen"), it is no longer offered (tester report 2026-12-10).
Must not: an amount lost from the Vorrat or taken twice.

### K26 – A removed food added again is a new ingredient and fills no row
Source: decided by the session under the user's rule of 2026-12-10 that small gaps are decided and reported (2026-12-10); reason: the app never assigns a Vorrat item to a recipe row itself (same reason as K22), and features.md says a removed ingredient comes back as an open row; user may object.
Given: the common setup, in the meal editor.
When: I tap the x of both "Mehl" ingredients (the rows "100 g Mehl" and "50 g Mehl" are open), add "Mehl" again with "+ Lebensmittel hinzufügen", and save.
Then: the meal holds one ingredient "Mehl" with the amount the editor added it with (50 g in the common setup, the stock the Vorrat shows before the save; tester report 2026-12-10); both rows "100 g Mehl" and "50 g Mehl" are open; the Vorrat "Mehl" holds 200 g minus that amount (150 g: nothing lost, nothing taken twice).
K26 decides only that the added "Mehl" fills no row, not the amount it is added with.
When: I fill a row through "Zutat ergänzen" → "Zeile füllen".
Then: that row is filled.
Must not: the added "Mehl" closes "100 g Mehl" or "50 g Mehl" by itself.
Second case, same amount (source: reviewer run 2026-12-13; same rule as above, and User-Regel „nie Vorrat-Item raten“, bestätigt 2026-12-13 durch Orchestrator):
Given: a meal with one ingredient "Mehl" 100 g filling the row "100 g Mehl"; the Vorrat "Mehl" holds 100 g. No portion is eaten yet.
When: in the meal editor I tap the x of "Mehl", add "Mehl" again with "+ Lebensmittel hinzufügen" (the editor adds it with 100 g, the same amount as before), and save.
Then: the meal holds "Mehl" 100 g as an ingredient of its own; the row "100 g Mehl" is open, with "Zutat ergänzen" on the detail page; the Vorrat "Mehl" still holds 100 g (100 g given back, 100 g taken).
Must not: the save treats this as "nothing changed" and the row "100 g Mehl" stays filled.

### K27 – A food added in the meal editor never fills an open row by itself
Source: User-Regel „nie Vorrat-Item raten“, bestätigt 2026-12-13 durch Orchestrator; user decision 2026-12-13, confirmed directly with the words „nie selbst füllen“. The gap was found in the phone test of 2026-12-13 on commit bdae24033.
This holds for every open recipe row, also a row that was already open before the editor was opened, whose amount the added food covers and whose name matches or resembles the food's name. K22, K23 and K26 are special cases of it.
Given: a meal with the two open rows "450 g Test Zwiebeln" and "50 g Test Mais" and no ingredient, saved that way. The Vorrat holds "Test Zwiebeln" 500 g. No portion is eaten yet.
When: in the meal editor I add "Test Zwiebeln" with "+ Lebensmittel hinzufügen" (the editor adds it with 100 g) and save.
Then: the meal holds "Test Zwiebeln" 100 g as an ingredient of its own; both rows "450 g Test Zwiebeln" and "50 g Test Mais" are still open, each with "Zutat ergänzen" on the detail page; the Vorrat "Test Zwiebeln" holds 400 g.
Given: a meal with the open row "50 g Zwiebeln" and "Zwiebeln" in the Vorrat. No portion is eaten yet.
When: in the meal editor I add "Zwiebeln" with "+ Lebensmittel hinzufügen" (the editor adds it with 100 g) and save.
Then: the meal holds "Zwiebeln" 100 g as an ingredient of its own, and the row "50 g Zwiebeln" is still open, although the name matches exactly.
When: I fill a row through "Zutat ergänzen" → "Zeile füllen".
Then: that row is filled.
K27 decides only that the added food fills no row, not the amount the editor adds it with.
Must not: the row "50 g Test Mais", or any other open row, disappears or is filled without the cook choosing it through "Zutat ergänzen" → "Zeile füllen".

### K28 – Raising an amount in the meal editor never fills an open row by itself
Source: User-Regel „nie Vorrat-Item raten“, bestätigt 2026-12-13 durch Orchestrator (decided by the orchestrator on the user's behalf for raising an amount; the user said „nie selbst füllen“ on 2026-12-13 for added foods). Found by the reviewer run of 2026-12-13.
Rows are filled only through "Zutat ergänzen" → "Zeile füllen". After saving, the meal's detail page shows the same open rows the meal editor showed before the save.
| Given                                                                                                   | What I do in the meal editor, then save                              | Meal after saving   | Open rows after saving | Vorrat after saving |
| ------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------- | ------------------- | ---------------------- | ------------------- |
| the common setup ("Mehl" 100 g and "Mehl" 50 g from one Vorrat item "Mehl", 50 g left)                 | tap the x of the 50 g one, move the 100 g one to 200 g                | "Mehl" 200 g        | "50 g Mehl"            | "Mehl" 0 g          |
| a meal with "Reis" 300 g filling the row "300 g Reis" and the open row "200 g Reis"; Vorrat "Reis" 300 g | raise "Reis" to 500 g                                                 | "Reis" 500 g        | "200 g Reis"           | "Reis" 100 g        |
No portion is eaten yet in either case.
Must not: an open row disappears or is filled because an amount went up.

## Planning several days from the eat page (#942)

Sources used below:

- **Issue #942** = repinw/yamt#942, the comment of 01.11. with variants A–D
  ("Heute (Referenz): Planen plant sofort für den Tag der Auswahl oben, ohne
  Rückfrage. Nur ein Tag möglich."; "Das Raster ist `DiaryPlanDaysGrid` aus
  dem Tagebuch-Kopieren").
- **Mock B** = variant B "Geteilter Knopf" in `eat-942-mocks.html` (copy of
  the canvas of 01.11. in the session notes): top bar "Heute · Mittagessen",
  a split button "Planen" + arrow, a sheet with kicker "Planen ·
  Haferflocken", title "Für welche Tage?", a weekday row, a grid of three
  weeks from the Monday of this week (past days grey, today marked, dots on
  days with plans, three later days picked), and the button "3 Tage planen"
  with "651 kcal" (3 × 217 kcal of the 60 g set on the page). No meal chips.
  The mocks predate #941 and #1021, so the place of the button and the look
  are not fixed by them.
- **User 2026-12-09 (a)** = decision in #942: variant B, split button; the
  "Planen" part plans with one tap at once for the day at the top, as today;
  the arrow opens the sheet "Für welche Tage?" with the day grid and the
  button "N Tage planen".
- **User 2026-12-09 (b)** = decision in #942: every picked day gets the same
  amount set on the eat page; no amounts per day in the sheet; a different
  amount for one day is changed afterwards on that day's plan in the diary.
- **User, 12.12.2026** = the user's answers in the session chat to the open
  points of 2026-12-09, quoted at each criterion: no calendar at "Planen"
  ("ja, Kalender kann weg"); a past day plans for today ("passt, plant für
  heute"); the list of pages with the split button ("passt so"); no arrow on
  a later day ("passt so, kein Pfeil"); no day picked when the sheet opens
  ("passt so, nichts vorgewählt"); one message, one undo, no jump ("passt
  so, kein Sprung").
- **Built 2026-12-09** = the order the session recommended in the chat of
  09.12.2026 and built that way; the user did not object. It is built
  behavior, not a user decision.
- **Handytest 2026-12-12** = the phone test of 1cab09e8d (findings list
  `eat-942-handytest-funde.md` in the session notes, screenshots beside it).
- **User 2026-12-12/13** = the user's decisions after that phone test: the
  quick entry page ("Schnelleintrag") keeps only the single "Planen", no
  arrow; the confirm button reads "N Tage planen" with no kcal total; the
  dot "schon geplant" and its legend leave the sheet; the sheet uses the
  standard sheet of #1040 with its X; the grid stays at the next two weeks,
  no paging, and its header must fit what it shows. These override mock B
  where they differ (kcal in the button, dots).
- **Handytest 2026-12-12, session decision** = small points the session
  settled after the phone test; the user may object.
- **Handytest 2026-12-14** = the second phone test, of ae7c33587 (findings
  list `eat-942-handytest2-funde.md` in the session notes, section "Funde zu
  #942", points 1–4; screenshots in `eat-942-handytest2-shots/` beside it).
  The user's go of 2026-12-14: "ja, mach die vier Funde".
- **Handytest 2026-12-14, session decision** = the details of those four
  fixes, settled by the session after the user's go; the user may object.

Out of scope: planning a recipe from the cookbook (not an eat page); the path
"Auch planen für…" on the detail page of a planned entry.

Changed 2026-12-23 (section "Essen-Seite: Menge sofort offen", K102–K119, K149):
K29–K47 stay as they are. The boards of that redesign draw "Planen" without
its arrow; the arrow stays all the same (Summary 2026-12-23, confirmed "sonst
passt es"). "Planen" now stands at the right end of the top row, over the
product photo (K115).

### K29 – The plan button is split into "Planen" and an arrow
Source: user 2026-12-09 (a); mock B.
Given: I open the eat page of "Haferflocken" from the Vorrat; the top shows
"Heute · Mittagessen".
Then: next to the day and meal control there is one button in two parts: a
part "Planen" and, beside it, an arrow.
Phone only: whether the arrow is easy to see and to hit beside "Planen", and
whether the button matches today's look (#1021); mock B notes "Pfeil ist neu,
leicht zu übersehen".

### K30 – "Planen" plans at once for the day and meal at the top
Source: user 2026-12-09 (a) ("plant mit einem Tipp sofort für den Tag oben,
wie heute"); issue #942 (Heute (Referenz): "ohne Rückfrage"); User,
12.12.2026 ("ja, Kalender kann weg": the date picker at the plan button is
gone; another day is picked through the arrow).
Given: the eat page of "Haferflocken" shows "Heute · Mittagessen" and 60 g.
When: I tap the part "Planen".
Then: without any further question, a plan for today, Mittagessen, 60 g
"Haferflocken" is saved, and the eat page closes.
Must not: a calendar or a day picker opens, or the sheet "Für welche Tage?"
opens.

A past day at the top plans for today. Source: User, 12.12.2026 ("passt,
plant für heute"). Today is 2026-12-09.

| Top of the eat page          | Tap on "Planen" saves a plan for |
| ---------------------------- | -------------------------------- |
| "Heute · Mittagessen"        | 2026-12-09, Mittagessen          |
| "8. Dez. · Mittagessen"      | 2026-12-09, Mittagessen          |
| "3. Dez. · Abendessen"       | 2026-12-09, Abendessen           |

A later day at the top has no "Planen" part: K39.
Changed 2026-12-29 (diary GP3): the plan is for the day at the top and has no meal; the meals in the table are only for eating.

### K31 – The arrow opens "Für welche Tage?"
Source: user 2026-12-09 (a); user 2026-12-09 (b); mock B.
Given: the eat page of "Haferflocken" with 60 g (217 kcal), top "Heute ·
Mittagessen".
When: I tap the arrow next to "Planen".
Then: a sheet opens with the title "Für welche Tage?", the food's name
(mock B: kicker "Planen · Haferflocken"), the day grid (K32), and the
confirm button (K34).
The sheet is the app's standard sheet (#1040): a handle, the title row with
an X, the content, and the confirm button fixed at the bottom (Source: User
2026-12-12/13; Handytest 2026-12-12 "wieso fehlt hier das X"). Where the
food's name stands inside that frame is not fixed.
Must not: meal chips in the sheet (variant A had them, B has none); an
amount field or amounts per day (user 2026-12-09 (b)).
Changed 2026-12-24: the recipe page and the Kochbuch open this sheet too,
and there it also offers the meal (`lib/features/cookbook_new/CRITERIA.md`
P1; User 2026-12-24). On the eat page it stays as written here, without
meal chips.
Changed 2026-12-29 (diary GP3): the sheet never offers the meal, also not
from the recipe page and the Kochbuch; a new plan has no meal yet.
When: I close the sheet without confirming, by the X, by a tap beside it,
by system back, or by dragging it down.
Then: nothing is planned, and the eat page stays open with 60 g
(Source: proposal 2026-12-12, user may object; nothing was confirmed, so
nothing changes).
Order: the amount is set first on the eat page, then the arrow is tapped,
then the days are picked and confirmed in the sheet (Source: built
2026-12-09).
Phone only: whether the sheet matches today's look (#1021).

### K32 – The grid offers today and the next 13 days
Source: issue #942 ("Das Raster ist `DiaryPlanDaysGrid`"); user 2026-12-09
(a) ("mit dem Tagesraster"); mock B (three weeks from the Monday of this
week, past days grey, today marked); 14 days instead of 15: Handytest
2026-12-14 (point 2: "Nächste 14 Tage", but the grid showed 15 days, 14.–28.,
with the 28 alone in row 3), session decision; the grid starts with today
and its weekday labels follow from today: Handytest 2026-12-14, session
decision. Changed 2026-12-14: the last day was today + 14, and the grid
started on the Monday of this week with the past days grey (mock B).
The grid shows exactly 14 days, today and the next 13, in two full rows of
7. Today is the first cell; the weekday labels above the columns start with
today's weekday. No past day is shown, and no cell is empty.

| Today              | Weekday labels       | Row 1                      | Row 2                      | Not shown            |
| ------------------ | -------------------- | -------------------------- | -------------------------- | -------------------- |
| Mon 2026-12-14     | Mo Di Mi Do Fr Sa So | 14, 15, 16, 17, 18, 19, 20 | 21, 22, 23, 24, 25, 26, 27 | Sun 13.12, Mon 28.12 |
| Tue 2026-12-15     | Di Mi Do Fr Sa So Mo | 15, 16, 17, 18, 19, 20, 21 | 22, 23, 24, 25, 26, 27, 28 | Mon 14.12, Tue 29.12 |
| Wed 2026-12-09     | Mi Do Fr Sa So Mo Di | 9, 10, 11, 12, 13, 14, 15  | 16, 17, 18, 19, 20, 21, 22 | Mon 07.12, Wed 23.12 |

Every shown day can be picked; today is marked as today (K43).
Must not: a third row, a lone day in a row, or a grey past day in this
sheet.
Not changed: the diary sheets that use the same day grid (copying a meal,
planning days from the diary) keep their start on Monday and the days they
show today.

Tapping a picked day again drops it.
When the sheet opens, no day is picked, not even the day at the top.
Source: User, 12.12.2026 ("passt so, nichts vorgewählt").
The grid shows only these days; there is no way to page to later weeks
(Source: User 2026-12-12/13). Its header: K42. How today looks: K43.

### K33 – A day with a plan shows a dot, for every kind of plan
Retired 2026-12-13: the dot "schon geplant" and its legend are removed from
the sheet (User 2026-12-12/13; Handytest 2026-12-12: "der sagt nichts
aus"). Replaced by K43's last rule.

### K34 – The button counts the days, without kcal
Source: user 2026-12-09 (a) ("N Tage planen"); User 2026-12-12/13 (no kcal
total in the button; Handytest 2026-12-12 "ergibt keinen Sinn"); row 0:
Handytest 2026-12-12, session decision.
Given: the eat page holds 60 g "Haferflocken" = 217 kcal.

| Days picked | Button           | Can be tapped |
| ----------- | ---------------- | ------------- |
| 0           | "Tage wählen"    | no            |
| 1           | "1 Tag planen"   | yes           |
| 3           | "3 Tage planen"  | yes           |
| 14 (all)    | "14 Tage planen" | yes           |

Changed 2026-12-14: the last row was 15 days; the grid now offers at most 14
(K32).

Must not: a kcal number in the button, neither per day nor in total (mock B
showed "651 kcal"; overridden); "Planen" as the text of the button with no
day picked.

### K35 – Every picked day gets one plan with the amount and meal from the page
Changed 2026-12-29 (diary GP3): the plans get no meal; they stand in the section "Geplant" of their day. The amount stays as written here.
Source: user 2026-12-09 (b) (same amount on every day, no amounts per day);
user 2026-12-09 (a) and mock B (no meal chips in the sheet, so the meal comes
from the control at the top).
Given: the top shows "Heute · Mittagessen"; I set the amount below; in the
sheet I pick Thu 2026-12-10, Sat 2026-12-12 and Mon 2026-12-14.
When: I tap "3 Tage planen".
Then: each of the three days has exactly one new plan, in Mittagessen, with
the same amount; no other day gets one.

| Eat page                                         | Amount set | Plan on each of the 3 days    |
| ------------------------------------------------ | ---------- | ----------------------------- |
| Vorrat item "Haferflocken"                       | 60 g       | 60 g Haferflocken, 217 kcal   |
| Vorrat item counted in Stück, "Eier"             | 2 Stück    | 2 Stück Eier                  |
| cooked meal "Linsencurry" from the Vorrat        | 1 Portion  | 1 Portion Linsencurry         |
| food from the search (eat page, not in Vorrat)   | 150 g      | 150 g of that food            |

When: I change the top to "Abendessen" before I open the sheet.
Then: the three plans are in Abendessen.
Which pages have the arrow at all: K38.

### K36 – A different amount for one day is changed in the diary afterwards
Source: user 2026-12-09 (b).
Given: K35 planned 60 g "Haferflocken" on 2026-12-10, 2026-12-12 and
2026-12-14.
When: in the diary I open the plan of 2026-12-12 and change it to 90 g.
Then: 2026-12-12 holds 90 g; 2026-12-10 and 2026-12-14 still hold 60 g.

### K37 – Planning several days takes no stock and no portions
Source: existing behavior kept: a plan takes no stock until it is eaten
(`lib/features/inventory/application/inventory_plan_service.dart`), and a
planned cooked meal keeps its portions until the plan is eaten
(`lib/features/inventory/application/inventory_quick_eat_application.dart`);
planning one day after another can already plan more than is left. The sheet
does not change this.
Given: the cooked meal "Linsencurry" has 4 portions left.
When: I set 2 portions and plan them on 3 days through the arrow.
Then: the three plans are saved (6 portions planned in all), and the meal
still shows 4 portions left.
Must not: a block or an error because 6 > 4.

### K38 – Which pages get the split button
Source: User, 12.12.2026 ("passt so"); quick entry row: User 2026-12-12/13.

| Page                                                              | Split button "Planen" + arrow                     |
| ----------------------------------------------------------------- | ------------------------------------------------- |
| eat page of a Vorrat item                                         | yes                                               |
| eat page of a cooked meal (Gericht) from the Vorrat               | yes                                               |
| quick entry page ("Schnelleintrag")                               | no: only the single "Planen", no arrow (K44)      |
| eat page of a food from the search (not in the Vorrat)            | yes                                               |
| AI estimate page                                                  | yes                                               |
| "Vorrat aufgefüllt" (stock add page; no day and meal at the top)  | no: keeps the single plan button with date picker |
| diary entry, "Nochmal planen" (the top shows the entry's own day) | no: keeps the single plan button with date picker |
| list of the collected foods in the search (#940, product_search_hub K53) | yes, for all collected foods; while something is collected, the eat page and the AI estimate page above have none (S79, product_search_hub K52; proposal 2026-12-23, user may object) |

### K39 – A later day at the top keeps today's behavior
Source: User, 12.12.2026 ("passt so, kein Pfeil").
Given: the top shows a later day, e.g. "11. Dez. · Mittagessen"; the main
button says "Einplanen".
Then: there is no "Planen" part and no arrow, as today; "Einplanen" plans
that one day.
Changed 2026-12-29 (diary GP3): the top then shows only the day, and the plan has no meal.

### K40 – After planning several days: one message with one undo
Source: User, 12.12.2026 ("passt so, kein Sprung"); the food's name in the
message: Handytest 2026-12-12, session decision.
Given: I plan 60 g "Haferflocken" on 3 days through the sheet.
When: I tap "3 Tage planen".
Then: the sheet and the eat page close; one message "Haferflocken für 3 Tage
geplant" shows, with one "Rückgängig".

Today is 2026-12-12.

| Days picked in the sheet         | Message                                       |
| -------------------------------- | --------------------------------------------- |
| only today                       | "Haferflocken für heute geplant"              |
| only 2026-12-14                  | "Haferflocken für <date> geplant", e.g. "Mo., 14. Dez." |
| 2026-12-14 and 2026-12-15        | "Haferflocken für 2 Tage geplant"             |
| 3 days                           | "Haferflocken für 3 Tage geplant"             |

The date format of the one-day row is not fixed.
Must not: the diary jumps to one of the planned days.
When: I tap "Rückgängig".
Then: all three plans of this action are gone; plans that were on those days
before stay.
Not changed: the single "Planen" (K30) keeps opening the planned day as
before (existing behavior).

### K41 – The split button reads as one button
Source: Handytest 2026-12-12 (S1: the arrow part stood about 4 dp higher
and lower than "Planen", with a square left edge), session decision.
Given: the eat page of "Haferflocken" from the Vorrat, top "Heute ·
Mittagessen".
Then: the arrow part is exactly as high as the "Planen" part, and their top
and bottom edges are flush.
Must not: a square inner edge of the arrow part that sticks out of the
rounded shape.
Phone only: whether the two parts read as one shape.

### K42 – The grid header says "Nächste 14 Tage"
Source: User 2026-12-12/13 (the header must fit what the grid shows);
Handytest 2026-12-12 (S2: "Dezember · 2 Wochen" did not fit), session
decision.
Given: today is Saturday 2026-12-12.
When: I open "Für welche Tage?" from the arrow.
Then: the header above the grid reads "Nächste 14 Tage", whatever the
month.
Must not: a month name ("Dezember · 2 Wochen") in this header.
The grid below it shows exactly the 14 days the header names, today and the
next 13, in two full rows that start with today (K32; Handytest 2026-12-14,
point 2, session decision).

### K43 – Today is marked, but does not look picked
Source: Handytest 2026-12-12 (S2: today had a filled circle and looked
picked while the button stayed grey), session decision; no dot: User
2026-12-12/13.
Given: today is 2026-12-12; I open the sheet and pick nothing.
Then: today is marked as today without a filled circle; no day shows a
filled circle.
When: I pick today and 2026-12-14.
Then: exactly those two days show the filled circle.
Must not: a dot under a day, or the legend "schon geplant", in this sheet,
also not on days that hold plans.
Phone only: whether today is easy to tell apart from a picked day.

### K44 – The quick entry page has only "Planen"
Source: User 2026-12-12/13 (only the single "Planen", no arrow); the
disabled state: Handytest 2026-12-12 (S8: "Planen" looked ready while "Ins
Tagebuch" was grey), session decision.
Given: I open the quick entry page ("Schnelleintrag") with "Heute ·
Abendessen" at the top.
Then: there is one button "Planen" and no arrow beside it.

| Calories field | "Ins Tagebuch"   | "Planen"         |
| -------------- | ---------------- | ---------------- |
| empty          | cannot be tapped | cannot be tapped |
| 350            | can be tapped    | can be tapped    |

When: I type 350 kcal and tap "Planen".
Then: without any further question, a plan of 350 kcal for today,
Abendessen, is saved, as with "Planen" on the eat page (K30).
Must not: the sheet "Für welche Tage?" opens from this page.
And: while the keyboard is open, "Ins Tagebuch" or "Einplanen" stands wholly
above it, and the field I type in stays in view (phone test 2026-12-30: the
keyboard covered the button; the same for every page of K38 whose buttons
stand without a dock).

### K45 – Planning one day names the food in its message
Source: Handytest 2026-12-12 (S15), session decision; the food from the
search, the AI estimate page and "Einplanen" on a later day: Handytest
2026-12-14 (point 3: a food from the search still said "Für den Tag
geplant" while the sheet said "Apfel für 2 Tage geplant"), session decision.
Changed 2026-12-14: before, only the Vorrat item and the cooked meal were
covered.
Applies to every eat page with the split button (K38).
Given: today is 2026-12-12; the top shows "Heute · Mittagessen" or a past
day such as "8. Dez. · Mittagessen" (both plan for today, K30).
When: I tap the part "Planen".

| Eat page                                          | Message after "Planen"           |
| ------------------------------------------------- | -------------------------------- |
| Vorrat item "Haferflocken"                        | "Haferflocken für heute geplant" |
| cooked meal "Linsencurry" from the Vorrat         | "Linsencurry für heute geplant"  |
| food "Apfel" from the search, not in the Vorrat   | "Apfel für heute geplant"        |
| AI estimate page, estimate named "Linsensuppe"    | "Linsensuppe für heute geplant"  |

Given: today is 2026-12-12; the top shows a later day (K39).
When: I tap "Einplanen".

| Eat page                                          | Day at the top           | Message                                          |
| ------------------------------------------------- | ------------------------ | ------------------------------------------------ |
| food "Apfel" from the search, not in the Vorrat   | 2026-12-13 (tomorrow)    | "Apfel für morgen geplant"                       |
| AI estimate page, estimate named "Linsensuppe"    | 2026-12-15               | "Linsensuppe für <date> geplant", e.g. "Di., 15. Dez." |
| Vorrat item "Haferflocken"                        | 2026-12-13 (tomorrow)    | "Haferflocken für morgen geplant"                |

The date format of the <date> row is not fixed, as in K40.
And (user 2026-12-30, "Ja, einbauen"; 2026-12-29: "warum wird in der snackbar
ein haken angzeigt statt des produktnamens"): the message, for one day and
for several (K40), shows the picture, icon or initial of the food in its
ring, as core/widgets SB3 says for one food.
Must not: "Für den Tag geplant" after "Planen" or "Einplanen" on any of
these pages; a check mark in place of the food's picture.
Changed 2026-12-30: the quick entry page (K44) and "Planen" on a diary entry
say it the same way now (diary GP3).

### K46 – The plan pill is as high as the day and meal pill
Source: Handytest 2026-12-14 (point 1, the user: the "Planen" pill at the
top is far too big, much higher than "Heute · Frühstück"), session decision.
Given: the eat page of "Haferflocken" from the Vorrat, top "Heute ·
Frühstück", normal text size.
Then: the visible pill "Planen" with its arrow is exactly as high as the
visible pill "Heute · Frühstück" beside it (34 dp at normal text size).
"Planen" and the arrow stay
exactly as high as each other (K41).
Changed 2026-12-29 (K174): on the eat pages the button "Ändern" takes the
place of the day and meal pill in this rule.

| Page                                                    | Plan pill                 | Height                         |
| ------------------------------------------------------- | ------------------------- | ------------------------------ |
| eat page of a Vorrat item                               | "Planen" + arrow          | same as the day and meal pill  |
| eat page of a cooked meal from the Vorrat               | "Planen" + arrow          | same as the day and meal pill  |
| eat page of a food from the search, not in the Vorrat   | "Planen" + arrow          | same as the day and meal pill  |
| AI estimate page                                        | "Planen" + arrow          | same as the day and meal pill  |
| quick entry page ("Schnelleintrag")                     | "Planen" only (K44, K47)  | same as the day and meal pill  |

Each part ("Planen", the arrow) keeps a tap area at least 48 dp high, as the
day and meal pill does; only the visible pill shrinks (Source: proposal
2026-12-14, user may object).
At a large system text size, the labels are not cut; the pills may grow with
the text (Source: proposal 2026-12-14, user may object).
Phone only: whether the two pills read as equally high, and whether
"Planen" and the arrow are still easy to hit.

### K47 – "Planen" on the quick entry page is the same pill as on the eat page
Source: Handytest 2026-12-14 (point 4: the grey "Planen" on the quick entry
page was a square-cornered box, on the eat page a round pill), session
decision.
Given: the quick entry page ("Schnelleintrag") and the eat page of
"Haferflocken" from the Vorrat.
Then: "Planen" on the quick entry page has the same round pill shape and the
same height as the "Planen" part on the eat page (K46). Both keep the
calendar icon before "Planen", as in the screenshots 03-btn.png and 08s.png
of the phone test.
Changed 2026-12-24 (K126; session decision 2026-12-24, user may object; as the app shows it
on the phone shots of 2026-12-24 and as boards P1-* draw it): on the eat
page and every head page "Planen" is the word alone, without the calendar
icon. Retired for the eat page: "Both keep the calendar icon". The quick
entry page is not a head page and keeps its "Planen" as it is today.

| Calories field | "Planen" on the quick entry page                          |
| -------------- | --------------------------------------------------------- |
| empty          | round pill, greyed out, cannot be tapped (K44)            |
| 350            | round pill, can be tapped (K44)                           |

Must not: square or slightly rounded corners in either state; an arrow
(K44).
Phone only: whether both states look like the eat page's "Planen".

## Turning off the rest question (issue #1027)

Sources used below:

- **Issue #1027** = repinw/yamt#1027, "Vorrat: Frage „Rest in den Vorrat?“
  dauerhaft ausschalten" (text as of 2026-12-09).
- **User 2026-12-05** = the user's words in #357
  (https://github.com/repinw/yamt/issues/357#issuecomment-7435653845): the
  question needs a toggle "nicht mehr anzeigen" that stops it for ever, until
  it is switched on again in the settings; it must say that it works not only
  for this item.
- **User 2026-12-16** = the user's answers in chat of 2026-12-16 to the
  session's questions F1–F6, relayed by the session; quoted where the user
  used own words.
- **Mock C** = variant C of the mock
  https://claude.ai/artifact/Kr9CUKAyfPjGutgWHGkry9, chosen by the user in
  the phone test of 2026-12-16.
- **User 2026-12-16 phone test** = the user's decisions in the phone test of
  2026-12-16, relayed by the session: the dialog looks as in mock C; the
  switch is called "Nicht mehr fragen" (it replaces "Nicht mehr anzeigen");
  the switch is never on by itself („der regler soll nicht automatisch
  gewählt sein“); the settings row moves into a new group "Personalisierung".

Where the question shows today (named only so the Given lines are clear, not a
source): after a barcode scan or a pick in the search, I eat less than the
known package of the food into the diary, and the app asks whether the rest
goes into the Vorrat (its look: K48). Below, "the rest question" means this
question.

Vorschlag lines are proposals of the coordinator; they are not sources and
are not tested until the user confirms them.

### K48 – The rest question names rest and food, with the switch "Nicht mehr fragen" below the buttons
Source: issue #1027; user 2026-12-05; user 2026-12-16 (F4); mock C; user 2026-12-16 phone test.
Changed 2026-12-16: the title names the food, and the switch is now "Nicht mehr fragen" below the buttons (was "Nicht mehr anzeigen" next to them).
Given: I scan "Magerquark" (package 500 g) and eat 200 g into the diary.
When: the rest question shows.
Then, from top to bottom:
| Part        | Shows                                                                                          |
| ----------- | ---------------------------------------------------------------------------------------------- |
| title       | "300 g Magerquark übrig – in den Vorrat?" (pattern "<rest> <food name> übrig – in den Vorrat?") |
| buttons     | side by side: "Nein" (outlined) and "In den Vorrat" (the main button, wider than "Nein")        |
| divider     | a line across                                                                                  |
| switch row  | label "Nicht mehr fragen", below it the text "Gilt für alle Lebensmittel", the switch on the right |
English (source: proposal 2026-12-16, user may object): title "300 g Magerquark left – put it into stock?" (pattern "<rest> <food name> left – put it into stock?"), switch "Don't ask again", text "Applies to all foods".
Must not: the old title "Soll der Rest (300 g) in den Vorrat?" or the label "Nicht mehr anzeigen".
Phone only: that "In den Vorrat" looks like the main button and is wider (a test checks only that both buttons are there, in this order).

### K49 – With the switch on, the question never shows again, and the rest is handled as with "Nein"
Source: issue #1027 („bekommt die Frage nie wieder gestellt, bei keinem Lebensmittel“); user 2026-12-05 („für immer stoppt, bis man es in den Einstellungen wieder einschaltet“); user 2026-12-16 (F1 „ja“: while the question is off, the rest is handled as with „Nein“; F2 „ja“: the button tapped with the switch still counts this time; F3: „wegklicken ist bestätigen. also wer aktiv den haken setzt, gilt es“; F6: „fürs konto“).
Given: I scan "Magerquark" (package 500 g) and eat 200 g into the diary; the rest question shows "300 g Magerquark übrig – in den Vorrat?"; I turn on "Nicht mehr fragen".
| How I close the question                       | This rest of 300 g "Magerquark"     | The question from then on |
| ---------------------------------------------- | ----------------------------------- | ------------------------- |
| "In den Vorrat"                                | goes into the Vorrat                | off                       |
| "Nein"                                         | does not go into the Vorrat         | off                       |
| without a button: a tap outside it, or "back"  | does not go into the Vorrat (1)     | off                       |
(1) Source of this cell: the session's derivation from F1 (a question closed without a button keeps no rest, as with „Nein“); the user did not say it in words; user may object.
In every row the diary entry of 200 g is saved.
Then, while the question is off:
| Later, I eat less than the known package into the diary  | Rest question | Saved                                                |
| -------------------------------------------------------- | ------------- | ---------------------------------------------------- |
| "Magerquark" again, 100 g                                | no            | the diary entry of 100 g; nothing goes into the Vorrat |
| another food, "Skyr" (package 450 g), 150 g              | no            | the diary entry of 150 g; nothing goes into the Vorrat |
| any food, after the app was closed and opened again      | no            | the eaten amount only                                |
| any food, on a second phone signed in to the same account | no           | the eaten amount only                                |
Must not: the rest going into the Vorrat by itself while the question is off.
Phone only: closing and opening the app for real (a test can rebuild the app on the same stored setting); the second phone of the same account (a test cannot show two devices).
Not decided: whether the setting also holds for other members of the same household. "Fürs Konto" means only my own account.

### K50 – The settings row "Nach Resten fragen" turns the question on and off
Source: issue #1027 („In den Einstellungen lässt sich die Frage wieder einschalten“); user 2026-12-05; user 2026-12-16 (F4 the row title, F5 that the row is always there: „ja“); mock C and user 2026-12-16 phone test (group, place, subtitle).
Changed 2026-12-16 (source: mock C; user 2026-12-16 phone test): the row moves out of the group "App" into the new group "Personalisierung" and gets a subtitle.
Changed 2026-12-29 (source: settings E1; user 2026-12-29 „bau auf jeden fall 5a schon mal“): the group is now called "Fragen und Erinnerungen" and also holds the reminder for missing ingredients; "Personalisierung" is gone.
Changed 2026-12-30 (source: board 2, variant A, user 2026-12-30 "2a", #1021): the title "Rest-Frage nach dem Essen" is now "Nach Resten fragen", with a shorter subtitle.
The row "Nach Resten fragen" is a switch in Einstellungen, group "Fragen und Erinnerungen", with the subtitle "Ob der Rest einer Packung in den Vorrat kommt". It is always there. On means the rest question shows; a change works at once, without a save button.
The group "Fragen und Erinnerungen" has its own section header, like the other groups. It stands after the group "Darstellung" and before the group "App". The row is no longer in the group "App".
English (source: proposal 2026-12-16, user may object): group "Questions and reminders", subtitle "Whether the rest of a package goes into stock".
Note for building (source: issue #1082 as named by the user 2026-12-16): more rows will join this group later; those rows are not criteria here.
| Start                                              | Row shows | I set the row to | Then I scan "Magerquark" and eat 200 g of its 500 g |
| -------------------------------------------------- | --------- | ---------------- | --------------------------------------------------- |
| I turned the question off with "Nicht mehr fragen" (K49) | off | on            | the rest question shows, with the switch "Nicht mehr fragen" off (K48, K51) |
| the question was never turned off                  | on        | (unchanged) on   | the rest question shows                             |
| the question was never turned off                  | on        | off              | no rest question; only the 200 g are saved (K49)    |

### K51 – The switch "Nicht mehr fragen" is off each time the question shows
Source: user 2026-12-16 phone test („der regler soll nicht automatisch gewählt sein“); mock C.
Replaces the open point "Not decided: whether the switch is off each time" of K48 (decided 2026-12-16).
| Before                                                                 | The rest question shows        | Switch "Nicht mehr fragen" |
| ---------------------------------------------------------------------- | ------------------------------ | -------------------------- |
| first rest question ever                                               | for "Magerquark", rest 300 g   | off                        |
| the last rest question I closed with "Nein", switch untouched          | for "Skyr", rest 300 g         | off                        |
| I turned the switch on and off again, then tapped "In den Vorrat"      | for "Magerquark", rest 300 g   | off                        |
| I turned the question off with the switch (K49), then on again in the settings (K50) | for "Magerquark", rest 300 g | off              |
Must not: the switch is on without my tap.

## A product I create myself is shared only with a barcode (bug 2026-12-17)

Sources used below:

- **Rule 5 of 2026-11-02** = the user's decision of 2026-11-02: a product I
  typed myself goes into the yamt catalog of shared foods only with a
  barcode; without one it stays private. Reason given: private home-made
  foods (e.g. "Omas Linsensuppe") must not show in everyone's search. Rules
  6/7 of the same day: a private own item picked from "Zuletzt verwendet"
  stays private when I swap a product too.
- **User 2026-12-17 (a)** = "es soll überall erstellt werden wo man produkte
  selbst anlegt mit barcode. ohne barcode ist es eine andere sache."
- **Proposal 2026-12-17** = a point this criteria run settled itself (user
  rule 2026-12-10, small gaps), user may object.

### K52 – Everywhere I create a product, a barcode decides whether it is shared
Source: User 2026-12-17 (a); rule 5 of 2026-11-02; per row as noted.
Given: in the product search I tap "Erstellen" and type "Booster
Mate-Mango", 0.5 l, 21 kcal / 100 ml, once with the barcode 4260123456789
and once without a barcode, in each place below, and finish that place's
step (save, eat, plan, fill, cook).
| Where I create it                                                          | With barcode                                                          | Without barcode                                 |
| -------------------------------------------------------------------------- | --------------------------------------------------------------------- | ----------------------------------------------- |
| the Vorrat, "Lebensmittel hinzufügen"                                       | catalog product "Booster Mate-Mango" with my values; barcode recorded for it | private: no catalog product, no barcode record |
| the diary, search, eaten at once                                            | same as above                                                         | private                                         |
| the diary, search, planned                                                  | same as above                                                         | private                                         |
| the eat page of a meal, filling an open row                                 | same as above                                                         | private                                         |
| the Kochmodus, a recipe line through the product search                     | same as above                                                         | private                                         |
| the Vorrat selection, adding a food through the search, the meal eaten at once (the food goes into the Vorrat and is used up in the same step) | same as above                    | private                                         |
| "Produkt ersetzen" on a Vorrat item, "Selbst eintragen" in the search sheet, "Ersetzen" (rules 5–7 of 2026-11-02; way changed 2026-12-24, product_search_hub K71) | same as above            | private                                         |
| "Beleg prüfen", a receipt line                                              | see scanner B11–B14                                                   | see scanner B11                                 |
Then, for every row with barcode: a later barcode scan of 4260123456789 in
the product search finds "Booster Mate-Mango" with my values, also when my
Vorrat item is gone (scanner B13).
When: I leave one of these places before its last step (back, close,
cancel).
Then: nothing is written to the catalog and no barcode is recorded for
"Booster Mate-Mango" (proposal 2026-12-17, as scanner B12).
Not covered: a barcode I add later by editing a private Vorrat item; an AI
estimate in these places (rule 1 of 2026-11-02, unchanged).
Phone only: the camera scan of the barcode.

### K53 (Look): A long food name in the Vorrat list shows in full
In a Vorrat list row a long name wraps at word boundaries over as many lines as it needs. It has no "…". Example: "Paniermehl aus ofenfrischem Weizenbrot" shows every word.
Source: User 2026-12-17, "A: ganz zeigen" (phone test #1062: "Paniermehl aus ofenfrischem…" was cut).

### K54 (Look): The kcal in the info line of a Vorrat row is never cut
The info line "Marke · 363 kcal/100 g" always shows the number with its unit, "363 kcal/100 g", whole. When space is short, the brand gives way (it may be shortened or wrap), never the kcal.
Source: User 2026-12-17, "A: ganz zeigen" (phone test #1062: "Haferflocken … 363 kc…" had the kcal cut).
Retired 2026-12-28: the kcal left the info line for the comparison bar under the picture (K170, Stellen 2026-12-26, place 19); the bar keeps them whole (core widgets L11).

### K55 (Look): A long food name on the Vorrat tile shows in full
On the small tile of the quick overview grid a long name wraps at word boundaries over as many lines as it needs, with no "…".
Source: User 2026-12-17, "A: ganz zeigen".

### K56 (Look): An amount with its unit in the Verlauf never breaks
In the Verlauf (inventory history) the amount and its unit, such as "500 g", stay on one line: no break between the number and the unit, at any text size (also 1.3 and 2.0).
Source: User 2026-12-17, "A: ganz zeigen" (phone test #1062: at text size 1.3 "500 / g" broke).

### K57 (Look): The package size "von …" stands at the same place in every Vorrat row
In a Vorrat list row the package size, such as "von 800 g", always stands right-aligned directly under the amount, in every row and at any text size (also 1.3 and 2.0). When the info line "Marke · 363 kcal/100 g" and the package size do not fit side by side, the info line wraps (as in K54: the brand gives way, the kcal stays whole), and the package size stays on the right under the amount. "von 800 g" itself never splits.
Must not: the package size moves to its own line on the left, under the info line.
Changed 2026-12-28 (K170): the info line no longer holds "· 363 kcal/100 g"; the rule holds for the info line without it.
Source: phone test 2026-12-19 (with a long info line or large text "von 800 g" moved to its own line on the left; the tester persona could not find the package size at a fixed place); User 2026-12-17, "A: ganz zeigen" (number and unit never split).

### K58 (Look): The food name in the eat page header shows in full
Source: phone test 2026-12-19 (text size 2.0, diary entry details page: "Test Eiweissbrot Proteinkorn mit Leinsamen und Sonnenblumenkernen" showed as "Test / Eiweissbro…"); User 2026-12-17, "A: ganz zeigen"; User 2026-12-19, "mach mal".
Given: the food "Test Eiweissbrot Proteinkorn mit Leinsamen und Sonnenblumenkernen" with a brand.
Then: the large name beside the image in the header wraps at word boundaries over as many lines as it needs and shows every word. It has no "…".
| Page                                                       | Text size | Name               |
| ---------------------------------------------------------- | --------- | ------------------ |
| diary entry details page (tap on a diary entry)            | 1.0       | every word, no "…" |
| diary entry details page                                   | 1.3       | every word, no "…" |
| diary entry details page                                   | 2.0       | every word, no "…" |
| eat page "Aus Vorrat essen" of the same food in the Vorrat | 1.0       | every word, no "…" |
| eat page "Aus Vorrat essen"                                | 1.3       | every word, no "…" |
| eat page "Aus Vorrat essen"                                | 2.0       | every word, no "…" |
The brand line above the name stays one line and may end with "…" (User 2026-12-17: when space is short, the brand gives way).
Must not: the name cut after two lines; the page overflowing.
Not covered: a single word longer than the line may still break inside the word; that goes to the later tile and word-break rework (User 2026-12-19, "Zum Kachel-Umbau").
Note for building: the look baseline count of the eat page header for "look-name-ellipsis" goes down from 2 to 1 (only the brand keeps its "…").
Changed 2026-12-23 (K115): the name no longer stands beside the image; it stands large on the left, under the top row, and the photo sits in the top right corner. The brand no longer has a line above the name; it moves into the small line under the name, "Milbona · 320 g im Vorrat". In that line the brand may still end with "…"; the stock part ("320 g im Vorrat") stays whole. The rule "every word of the name, no '…'" holds unchanged for every row of the table above (on the diary page see diary AM5).
Changed 2026-12-24 (K115, "wir nehmen kopf 1."): the picture stands left of the name again, 112 wide; the name stands to its right, the small line "Milbona · 320 g im Vorrat" under the name. The brand stays in that small line, not above the name; the brand may still end with "…", the stock part stays whole. "Every word of the name, no '…'" still holds for every row of the table above.
Changed 2026-12-25 (user, second phone test, finding 7): K129 is retired; a tall head scrolls with the page like the rest (K128), and the name still shows every word. Retired: "what gives way when the head gets too tall is K129, not the name".

### K59 (Look): The day and meal pill at the top shows its whole text
Source: phone test 2026-12-19 (text size 2.0, diary entry details page: "Heute · Mittagessen" showed as "Heute · Mit…"); User 2026-12-17, "A: ganz zeigen" (dates never split); User 2026-12-19, "mach mal".
Given: text size 2.0; the day and meal pill at the top of the page, between the close button and "Planen" (where the page has "Planen").
Then: the pill shows its whole day and meal text, with no "…". The pill may wrap or grow for it. A date in it never splits.
| Page                                            | Pill text                                       | Shows                                            |
| ----------------------------------------------- | ----------------------------------------------- | ------------------------------------------------ |
| plan page                                       | "Heute · Mittagessen"                           | "Heute" and "Mittagessen" whole, no "…"          |
| eat page "Aus Vorrat essen"                     | "Heute · Mittagessen"                           | "Heute" and "Mittagessen" whole, no "…"          |
| eat page "Aus Vorrat essen", a later day picked | "<date> · Abendessen", date e.g. "Di., 15. Dez." | the date on one line, "Abendessen" whole, no "…" |
The date format is not fixed, as in K40. The close button and "Planen" with its arrow stay whole and can be tapped.
Must not: "…" in the pill; the top row overflowing.
Decided layout (orchestrator 2026-12-19): the pill and "Planen" stay in one row when they fit; when they do not, "Planen" moves right-aligned under the pill.
Decided after review (session decision 2026-12-19, confirmed by the orchestrator's layout decision 2026-12-19):
- The close button lines up with the pill's first row.
- When "Planen" goes away because I change the amount (diary entry details page: my first amount change) or because the pot weight is too light (cooked meal page), the content under the top row stays where it was; it does not jump up. The hidden "Planen" is not shown, cannot be tapped, cannot get focus, and screen readers do not read it.
- Not covered: when I pick a later day on the eat page, the pill text itself changes; then the top row may change its height once. No space is kept for a hidden "Planen" there.
- At text size 1.0 the top row stays one row when "Planen" goes away.
Note for building: the look baseline count of the day and meal pill for "look-name-ellipsis" goes down from 1 to 0 (the entry goes).
Changed 2026-12-23 (K115): the pill now stands on the left, right after the close button ("Heute - snack wandert nach oben links neben x", user 2026-12-23); "Planen" stands at the right end of the row. The rules above stay. When "Planen" moves under the pill at large text, it lies over the product photo in the corner.
Changed 2026-12-24 (K115, K126): the top row no longer lies over a picture; when "Planen" moves under the pill, the row grows and the picture and name stand below it. Retired line: "it lies over the product photo in the corner".
Changed 2026-12-29 (user, #1061 solution 4F, diary AM9): the diary entry details page has no pill any more; it shows the day above the meal as plain text, and "Verschieben" stands beside "Planen". The rules above hold there for that text and for both buttons, which move under it together. The same day, user "alle ähnliche seiten umbauen": the eat pages and the plan page too (K174, diary AM10). In the table "pill" now means that text; only "Schnelleintrag" and the list of collected foods still have a pill.
Changed 2026-12-29 (diary GP3): with a later day picked the text is only the date, on one line, without a meal.
Phone only: whether "Planen" stays easy to read and to hit, also when it has moved under the pill. (Changed 2026-12-24: no photo behind it any more.)

## Rückfrage vor Datenverlust (Issue: #1091)

Sources: **Decision A** (user, 2026-12-17, „a“): before any deed that takes
away saved data, the app asks with the choice sheet of #1040
(`lib/core/widgets/CRITERIA.md` C1–C5): the question as title, one red row
named after the deed with one sentence of what happens, no „Abbrechen“;
X, scrim and back: nothing happens. The „Rückgängig“ snackbar stays where it
is today, unchanged.
Changed 2026-12-28 (User, #1021): its look and place follow core/widgets SB1 to SB8; its time and undo stay as they were.
**Decision Eingabe** (user, 2026-12-17, „Ja, mit
dazu“): X/Zurück in an editor with typed, unsaved input also asks first,
with the same sheet. **Decision Dialog** (user, 2026-12-19; see the shared
rule in the diary file): since 2026-12-19 the question is the confirm
dialog (`lib/core/widgets/CRITERIA.md` C6–C11), a dialog in the middle
with the deed button on the left (grey, red text) and the safe button on
the right: „Behalten“ for „Auflösen“, „Weiter bearbeiten“ when leaving the
editor; no X; scrim and back act like the safe button. **Funde**: #1062
(„Auflösen löst die Mahlzeit sofort
auf, ohne Rückfrage“); phone tests and orchestrator tally (prepared meal
„Auflösen“ at once, 2×). **Session 2026-12-17**: "Aussortieren" keeps its
question as today (E21); the x of an ingredient inside the meal editor does
not ask (E22); the Vorrat add page "Zum Vorrat hinzufügen" holds no typed
input and does not ask (E29). The shared rule is RA1–RA6 in
`lib/features/diary/CRITERIA.md` (section „Rückfrage vor Datenverlust
(gemeinsame Regel)“), the session decisions E21–E33 there. Titles
and sentences are a proposal of 2026-12-17 (E30, E31); the user may object.
Changed 2026-12-21 (#1041): "Aussortieren" no longer keeps its old
question; the reason sheet is gone, and taking out everything asks with the
confirm dialog (K72, K73); a part goes without a question (K71). The same
holds for "Wegwerfen" on a prepared meal (K75, K76).

### K60 – "Auflösen" asks before a meal goes back into its ingredients
Source: Decision A; Funde (#1062); proposal 2026-12-17 for title and
sentence (E30), and for the page below (E25). Changed 2026-12-19: Decision
Dialog (confirm dialog, safe button "Behalten").
Given: the Vorrat holds the meal "Linsensuppe" with 4 portions, made of
"Linsen" and "Karotten"; I open its page.
When: I tap "Auflösen" in the card "Mahlzeit".
Then: the confirm dialog "Linsensuppe auflösen?" opens with the sentence
"Wir legen die übrigen Zutaten zurück in den Vorrat und löschen die
Mahlzeit.", the deed button "Auflösen" and the safe button "Behalten".
| What I do on the question          | Expected                                                                      |
| ---------------------------------- | ----------------------------------------------------------------------------- |
| tap "Auflösen"                     | the meal is gone, its remaining ingredients are back in the Vorrat, as today  |
| tap "Behalten", the scrim, or back | "Linsensuppe" stays with 4 portions; "Linsen" and "Karotten" stay as they were; the meal's page stays open |
And: no "Rückgängig" shows after "Auflösen", as today (diary RA3).
And: only foods that were real stock go back. A food made only for the
cooking ("Nicht wiegen", a one-tap "Mit KI schätzen", kochmodus P19's
table; the existing never-stocked mark) vanishes with the meal. Source:
phone test 2026-12-25 ("Auflösen" put back Hackfleisch 400 g, Margarine
30 g and Paprikapulver 3 g that never were there); coordinator
2026-12-25, user may object, for the rows other than "Auflösen".
| Meal "Gulasch" made of                                                   | I do                                                     | Vorrat afterwards |
| ------------------------------------------------------------------------ | -------------------------------------------------------- | ----------------- |
| Zwiebeln 200 g (real stock), Hackfleisch 400 g and Paprikapulver 3 g (made for the cooking) | "Auflösen"                         | Zwiebeln back with their rest; no Hackfleisch, no Paprikapulver |
| the same                                                                 | take Hackfleisch out of the meal (its x in the ingredient list) | no Hackfleisch; its row opens again |
| the same                                                                 | take Zwiebeln out of the meal                            | Zwiebeln back, as today |
| the same                                                                 | "Bearbeiten", Paprikapulver set lower or removed, saved   | nothing of Paprikapulver comes into the Vorrat |
| 4 portions, 2 eaten, with Paprikapulver 6 g (made for the cooking)       | "Bearbeiten", portions 4 → 6, saved                      | saved; nothing is looked for in or taken from the Vorrat for Paprikapulver |
| the same                                                                 | "Bearbeiten", Paprikapulver 6 g → 10 g, saved            | saved with 10 g and the values of 10 g; nothing taken from the Vorrat, whether or not a pack of Paprikapulver is there |
| the same                                                                 | "Bearbeiten", saved, then "Rückgängig" (K25)              | the meal is as before the edit; no food made for the cooking stands in the Vorrat |
And: a food of a meal made only for the cooking never takes from and never
gives to the Vorrat, whatever is changed; real stock keeps today's rules.
Source: review 2026-12-25 (saving failed in both rows); coordinator, user
may object.
Must not: a food made only for a cooking comes into the Vorrat from a meal.
Must not: the meal is gone before the deed button is tapped; an X; a
button "OK", "Ja" or "Abbrechen".

### K61 – Leaving the meal editor with changes asks first
Source: Decision Eingabe; diary RA4, RA5; proposal 2026-12-17 for title and
sentence (E31). Changed 2026-12-19: Decision Dialog (confirm dialog, safe
button "Weiter bearbeiten").
Given: the meal "Linsensuppe" with 4 portions and 200 g "Linsen"; I open
its editor with "Bearbeiten".
| What I did before X or system back                                   | Leaving                        |
| -------------------------------------------------------------------- | ------------------------------ |
| nothing                                                              | the editor closes, no question |
| renamed it "Linsensuppe scharf"                                      | asks                           |
| moved "Linsen" to 250 g                                              | asks                           |
| tapped the x of "Karotten" (no question at the x)                    | asks                           |
| moved "Linsen" to 250 g, then back to 200 g                          | the editor closes, no question |
Changed 2026-12-26 (#1062): "moved" now means typed into the amount field
of the row (K158); a typed amount counts as a change as the ruler did.
With the keyboard open, system back first closes only the keyboard (as on
the eat page, K104); the next back leaves as in this table.
Then (when it asks): the confirm dialog "Änderungen verwerfen?" with the
sentence "Die Mahlzeit bleibt, wie sie war.", the deed button "Verwerfen"
and the safe button "Weiter bearbeiten".
| What I do on the question                   | Expected                                                          |
| ------------------------------------------- | ----------------------------------------------------------------- |
| tap "Verwerfen"                             | the editor closes; the meal and the Vorrat stay as before         |
| tap "Weiter bearbeiten", the scrim, or back | the editor stays open with my changes                             |
And: saving closes the editor without a question, as today (K19).
Must not: my changes are lost without the question; the x of an ingredient
asks; an X on the question; a button "OK", "Ja" or "Abbrechen".

## The nutrition table: whole numbers, whole labels, one decimal (#1100)

### K62 (Look): The nutrition table keeps every number with its unit whole and every label unbroken
Source: issue #1100 (third phone test of #1062, 2026-12-20: at text size 2.0 "1.849 / kJ", "442 / kcal", "14,2 / g" and even "178,4 / 8 g" broke, and "Nährwert/e", "Kohlenhydrat/e" broke inside the word); User 2026-12-21, "fix das".
Given: the nutrition table "Nährwerte" (shared widget EatLabelTable) on the eat page "Aus Vorrat essen" and on the diary entry details page; text sizes 1.0, 1.3 and 2.0; a phone 360 wide as well as the usual width; with and without the "Je 100 g" column; also after I changed the amount.
Then:
- A number and its unit stay on one line and a number never breaks, in both value columns and in the column headers ("Je 100 g", "178,5 g"). The energy cell is two such parts, kJ over kcal ("1.849 kJ" over "442 kcal").
- No label and not the title "Nährwerte" breaks inside a word ("Kohlenhydrate", "Ballaststoffe", "davon mehrfach ungesättigte Fettsäuren"). They may wrap between words. No "…", nothing clipped, no overflow.
- Decided layout (session proposal 2026-12-21, user may object): label and values stand side by side as today whenever everything fits whole. When it does not, the whole table switches at once: each label (and the title) gets its own full-width line, with the values (and column headers) right-aligned in their columns under it. All rows of one table use the same arrangement, so values stay under their column header.
- At text size 1.0 the table looks as it does today (label and values side by side, same columns).
- While I change the amount (ruler or field), the arrangement and the height of the table stay the same, so the ruler does not jump under my finger. Values up to four digits before the comma count; text size 1.0 stays as today. Source: review of #1100, session proposal 2026-12-22, user may object.
  Changed 2026-12-23: the eat page and the diary pages have no ruler any more (K149). The rule stays for typing: while I type the amount or pick a portion, the arrangement and the height of the table stay the same, so the page above the keyboard does not jump. Source: proposal 2026-12-23, user may object.
  Changed 2026-12-26: no page of the app has a ruler any more (K149); the same holds while I type into the amount field of a row of Kombinieren (K158).
Not covered: the input table of the quick entry form; hyphenation (#1068).

### K97 (Look): The nutrition table shows a gram value with at most one decimal
Source: User 2026-12-22, looking at the table on the phone, "die angaben brauchen keine 2 nachkommstellen". Session decision (user may object): the rule holds wherever the shared nutrition rows show, so also on the recipe page, in the cooking mode, on the Vorrat add page and on the stock amount page.
Given: the nutrition table "Nährwerte" on the eat page "Aus Vorrat essen" and on the diary entry details page, in German and in English; a food with values such as 15,81 g fat, 3,61 g carbs, 0,11 g salt and 0,04 g sugar per 100 g.
Then:
- Every gram value of both value columns, also a "mind." value, shows at most one decimal, rounded: "15,81 g" shows as "15,8 g", "3,61 g" as "3,6 g", "0,11 g" as "0,1 g", "178,48 g" as "178,5 g" (English: "15.8 g"). A whole value stays whole ("13 g", never "13,0 g"). A value that rounds to nothing, such as "0,04 g", shows as "0 g".
- An amount in the column header follows the same rule ("178,48 g" shows as "178,5 g").
- kJ and kcal stay whole numbers ("1.849 kJ", "442 kcal").
- Only the display changes: stored and calculated values and the amount field stay exact.

## Aussortieren ohne Gründe (Issue: #1041)

Sources:

- **Issue #1041** (user decision, phone test 2026-12-10): for now the app
  asks no reason when something leaves the Vorrat; the reason sheets stay as
  a draft for later, when waste and money are evaluated again.
  Changed 2026-12-22 (user decision 2026-12-22, review of #1041): the reason
  sheets "Aussortieren" and "Weggeworfen" are deleted, not kept as a draft;
  git keeps them (K14 retired).
- **User 2026-12-21** („menge weiter wählen, ohne grund. optional ganz“,
  answering whether the trash always removes everything): the amount stays
  selectable, without a reason; taking out everything is one of the
  choices. It holds for Vorrat items (g, ml, Stück) and for prepared meals
  (portions). Where it differs from "only delete" in the issue, it wins.
- **Decision Dialog** and the shared rule RA1–RA6 (section „Rückfrage vor
  Datenverlust (gemeinsame Regel)“ in `lib/features/diary/CRITERIA.md`) with
  the confirm dialog (`lib/core/widgets/CRITERIA.md` C6–C11).
- **Proposal 2026-12-21**: the session's decisions of 2026-12-21 and the
  small gaps settled in this criteria run (user rule 2026-12-10); the user
  may object. They are: the amount dialog opens at once and its button is
  named after the deed; a part goes without a question; everything removes
  the item or meal and asks first; an item with nothing left asks at once;
  the snackbars; the history line; an item sorted out completely is no
  longer suggested as "Aufgebraucht" (K72); no new waste records (collection
  `inventory_discard_events`), old ones kept, no rules change; the reason
  sheets are deleted (user decision 2026-12-22, replacing "kept in the
  code, unreachable"; K14 retired). Titles and sentences
  of the questions follow E30 and the app voice „wir“.
- **Texts 2026-12-22**: phone test of #1041 on 2026-12-22 (session
  findings) and user 2026-12-22 „Texte verbessern“; the exact wording is a
  session proposal of 2026-12-22, the user may object. It fixes the field
  labels of both dialogs (K70, K75), the success messages (K71–K73, K75,
  K76, K80, K81) and the texts for an amount that is not accepted (K74).
  The German texts are given here; the English ones follow them (l10n).
  Not covered by it: the word "Alles/Rest"; showing the stock in the item's
  amount dialog; one look for both dialogs; "Aussortieren" versus
  "Wegwerfen"; a history line for a thrown-away meal; the history lines of
  K78.

Ways in, one row per place that takes something out of the Vorrat this way:
| Way in                                                                                  | Criteria               |
| --------------------------------------------------------------------------------------- | ---------------------- |
| the trash "Aussortieren" on the page of a Vorrat item with stock                        | K70–K72, K74, K77, K78, K80, K81 |
| the trash on the page of a Vorrat item with nothing left                                | K73, K77               |
| "Wegwerfen" in the card "Mahlzeit" of a prepared meal, also one cooked in the Kochmodus | K75–K77, K80, K81      |
K79 holds for all rows. Not a way in: "Mahlzeit verwerfen?" on the
Kochbuch "Gekocht" step; it keeps its question as today (diary RA6,
changed 2026-12-22).

### K70 – The trash "Aussortieren" opens the amount at once, without a reason
Source: issue #1041; user 2026-12-21; proposal 2026-12-21 (the dialog
opens at once; its title and button).
Given: the Vorrat holds "Skyr" with 500 g left; I open its page.
When: I tap the trash "Aussortieren".
Then: the amount dialog opens at once, titled "Aussortieren", with the
quick fill "Alles/Rest" and the button "Aussortieren".
| Item                  | Unit in the amount dialog |
| --------------------- | ------------------------- |
| "Skyr", 500 g left    | g                         |
| "Milch", 1000 ml left | ml                        |
| "Eier", 10 Stück left | Stk                       |
Changed 2026-12-22 (session decision 2026-12-22, review of #1041): the unit
for pieces is the app's existing "Stk", not "Stück".
And: the amount field is labelled "Menge" for every unit (g, ml, Stk).
Changed 2026-12-22 (texts 2026-12-22): before, the label was not fixed and
showed "Gewicht".
When: I tap "Abbrechen" in the amount dialog.
Then: nothing changes; the item page stays open as it was.
Must not: a sheet "Artikel aussortieren" or "Warum möchtest du Skyr
aussortieren?"; a choice "Weggeworfen", "Anderweitig verbraucht" or
"Komplett löschen"; a reason "Abgelaufen", "Verdorben", "Zu viel gekocht"
or "Sonstiges"; the field label "Gewicht".

### K71 – A part goes at once; the item stays with the rest
Source: user 2026-12-21; proposal 2026-12-21 (no second question; the
snackbar; the page closing).
Given: the amount dialog of K70.
| Item                  | I enter, then tap "Aussortieren" | The item afterwards  | Snackbar                       |
| --------------------- | -------------------------------- | -------------------- | ------------------------------ |
| "Skyr", 500 g left    | 100 g                            | "Skyr", 400 g left   | "100 g Skyr aussortiert."      |
| "Skyr", 500 g left    | 499 g                            | "Skyr", 1 g left     | "499 g Skyr aussortiert."      |
| "Milch", 1000 ml left | 250 ml                           | "Milch", 750 ml left | "250 ml Milch aussortiert."    |
| "Eier", 10 Stück left | 3                                | "Eier", 7 Stück left | "3 Stk Eier aussortiert."      |
Then: no confirm dialog shows; the amount goes at once. The item page
closes and the Vorrat shows the snackbar of the row (amount format: K81)
with "Rückgängig".
Changed 2026-12-22 (texts 2026-12-22): the snackbar was "Artikel
aussortiert." for every amount.
When: I tap "Rückgängig".
Then: "Skyr" has 500 g left again.
Must not: a question after the button "Aussortieren"; the question "Auf die
Liste" of K1 (K2: only eating asks); the snackbar "Artikel aussortiert.".

### K72 – Everything asks first, then the item is gone
Source: user 2026-12-21 („optional ganz“); RA1, RA2; proposal 2026-12-21
(the item is removed; the snackbar; title and sentence; where I land after
"Behalten").
Given: the amount dialog of K70.
| Item and what I do in the amount dialog             | After "Aussortieren"                     |
| --------------------------------------------------- | ---------------------------------------- |
| "Skyr", 500 g left: tap "Alles/Rest" (fills 500 g)  | the confirm dialog "Skyr aussortieren?"  |
| "Skyr", 500 g left: type 500 g                      | the confirm dialog "Skyr aussortieren?"  |
| "Skyr", 500 g left: type 100 g                      | no question (K71)                        |
| "Eier", 1 Stück left: tap "Alles/Rest"              | the confirm dialog "Eier aussortieren?"  |
Then: the confirm dialog has the sentence "Wir löschen den Artikel aus dem
Vorrat.", the deed button "Aussortieren" and the safe button "Behalten".
| What I do on the question          | Expected                                                                                              |
| ---------------------------------- | ----------------------------------------------------------------------------------------------------- |
| tap "Aussortieren"                 | "Skyr" is gone from the Vorrat; the item page closes; the snackbar "Skyr aussortiert." with "Rückgängig" |
| tap "Behalten", the scrim, or back | "Skyr" stays with 500 g; the amount dialog is closed; the item page stays open as it was               |
Changed 2026-12-22 (texts 2026-12-22): the snackbar was "Artikel
gelöscht.".
When: after "Aussortieren" I tap "Rückgängig".
Then: "Skyr" is back in the Vorrat as it was, with 500 g left.
Must not: the snackbar "Artikel gelöscht."; an amount in the snackbar
("500 g Skyr aussortiert."); an empty "Skyr" with 0 g stays in the Vorrat; the item is gone
before the deed button is tapped; an X; a button "OK", "Ja" or "Abbrechen"
on the question; the question "Auf die Liste" of K1.
And (proposal 2026-12-21, user may object): "Skyr" sorted out completely
is not suggested as "Aufgebraucht" in the shopping list's "Vorschläge"
(shoppinglist K31), because the item is gone, as with "Komplett löschen"
before. After "Rückgängig" everything is as before. The way to have a food
suggested stays eating it up.

### K73 – An item with nothing left asks at once
Source: proposal 2026-12-21 (no amount to choose; the snackbar); RA1, RA2.
Given: "Skyr" is used up (nothing left) but still stands in the Vorrat; I
open its page.
When: I tap the trash.
Then: no amount dialog; the confirm dialog "Skyr aussortieren?" opens at
once, with the sentence "Wir löschen den Artikel aus dem Vorrat.", the
deed button "Aussortieren" and the safe button "Behalten".
| What I do on the question          | Expected                                                               |
| ---------------------------------- | ---------------------------------------------------------------------- |
| tap "Aussortieren"                 | "Skyr" is gone; the page closes; "Skyr aussortiert." with "Rückgängig" |
| tap "Behalten", the scrim, or back | "Skyr" stays, used up; its page stays open as it was                   |
Changed 2026-12-22 (texts 2026-12-22): the snackbar was "Artikel
gelöscht.".
When: after "Aussortieren" I tap "Rückgängig".
Then: "Skyr" is back in the Vorrat, used up, as it was.
Must not: a reason sheet; a choice "Komplett löschen"; the snackbar
"Artikel gelöscht.".

### K74 – The amount dialog takes only what is there
Source: proposal 2026-12-21 (an amount that is not there cannot go); texts
2026-12-22 (the texts under the field).
Given: the amount dialog of K70.
| Item                  | I enter, then tap "Aussortieren" | Text under the field                  |
| --------------------- | -------------------------------- | ------------------------------------- |
| "Skyr", 500 g left    | nothing (empty field)            | "Bitte eine ganze Zahl über 0 eingeben." |
| "Skyr", 500 g left    | 0 g                              | "Bitte eine ganze Zahl über 0 eingeben." |
| "Skyr", 500 g left    | no number, e.g. only ","         | "Bitte eine ganze Zahl über 0 eingeben." |
| "Skyr", 500 g left    | 12,5 g                           | "Bitte eine ganze Zahl über 0 eingeben." |
| "Milch", 1000 ml left | 0 ml                             | "Bitte eine ganze Zahl über 0 eingeben." |
| "Eier", 10 Stück left | nothing (empty field)            | "Bitte eine Menge über 0 eingeben."   |
| "Eier", 10 Stück left | 0                                | "Bitte eine Menge über 0 eingeben."   |
| "Eier", 10 Stück left | no number, e.g. only ","         | "Bitte eine Menge über 0 eingeben."   |
| "Skyr", 500 g left    | 600 g                            | "Nur noch 500 g da."                  |
| "Skyr", 500 g left    | 501 g                            | "Nur noch 500 g da."                  |
| "Milch", 1000 ml left | 1200 ml                          | "Nur noch 1000 ml da."                |
| "Eier", 10 Stück left | 11                               | "Nur noch 10 Stk da."                 |
| "Eier", 10 Stück left | 10,5                             | "Nur noch 10 Stk da."                 |
Then: in every row the amount is not accepted, the dialog stays open and
nothing changes. The amount in "Nur noch … da." is what the item has left,
with its unit, in the format of K81.
And: g and ml take only whole numbers, so their text is "Bitte eine ganze
Zahl über 0 eingeben."; pieces also take part of a piece (0,5 Stk is
accepted, K81), so their text is "Bitte eine Menge über 0 eingeben.".
Changed 2026-12-22 (texts 2026-12-22): the texts were not fixed; the
dialog showed "Bitte gültige Zahlen eingeben.". Changed again 2026-12-22
(session decision 2026-12-22, user may object: g and ml are stored as
whole numbers): the "ganze Zahl" text for g and ml and the row "12,5 g".
And: the texts of the eat page and of the combine section that share
"Bitte gültige Zahlen eingeben." today stay unchanged; so does the text
for a number that is not accepted in the meal's portions dialog (K75).
(Changed 2026-12-26 and 2026-12-28: on Kombinieren more than the stock now
shows "Nur noch … da.", K155 and K162.)
Must not: a question or a change for an amount that is not accepted;
"Bitte gültige Zahlen eingeben." in this dialog.

### K75 – "Wegwerfen" on a meal opens the portions at once; a part goes at once
Source: issue #1041; user 2026-12-21; proposal 2026-12-21 (the dialog
opens at once; its button; no second question; no "Rückgängig").
Given: the Vorrat holds the meal "Linsensuppe" with 4 portions left; I
open its page.
When: I tap "Wegwerfen" in the card "Mahlzeit".
Then: the portions dialog "Portionen wegwerfen" opens at once, with the
quick fill "Alles/Rest" and the button "Wegwerfen". Its field is labelled
"Portionen"; for a meal counted in pieces (e.g. "Pizza" with 8 Stück left)
it is labelled "Stück".
Changed 2026-12-22 (texts 2026-12-22): the field label was "Portionen
verwenden".
| Meal                          | I choose, then tap "Wegwerfen" | The meal afterwards | Message                                 |
| ----------------------------- | ------------------------------ | ------------------- | --------------------------------------- |
| "Linsensuppe", 4 portions     | 1 portion                      | 3 portions left     | "1 Portion Linsensuppe weggeworfen."    |
| "Linsensuppe", 4 portions     | 3 portions                     | 1 portion left      | "3 Portionen Linsensuppe weggeworfen."  |
| "Linsensuppe", 4 portions     | 0,5 portions                   | 3,5 portions left   | "0,5 Portionen Linsensuppe weggeworfen." |
| "Pizza", 8 Stück              | 2 Stück                        | 6 Stück left        | "2 Stück Pizza weggeworfen."            |
Then: no confirm dialog; the portions go at once; the meal's page stays
open and shows the message of the row (format: K81), without
"Rückgängig" (RA3).
Changed 2026-12-22 (texts 2026-12-22): before, no message showed.
And: the text for a number that is not accepted in this dialog stays as
today.
When: I cancel the portions dialog instead.
Then: "Linsensuppe" keeps 4 portions; its page stays open as it was.
Must not: the sheet "Warum wirfst du das weg?"; a reason "Abgelaufen",
"Verdorben", "Zu viel gekocht" or "Sonstiges"; a button "Bestätigen" in
the portions dialog; the ingredients go back into the Vorrat (that is
"Auflösen", K60); the field label "Portionen verwenden"; "Rückgängig" on
the message.

### K76 – Throwing away all portions asks first, then the meal is gone
Source: user 2026-12-21 („optional ganz“); RA1, RA2; proposal 2026-12-21
(the meal is removed; title and sentence; where I land after "Behalten").
Given: the portions dialog of K75 for "Linsensuppe" with 4 portions left.
When: I tap "Alles/Rest" (or choose 4 portions), then "Wegwerfen".
Then: the confirm dialog "Linsensuppe wegwerfen?" with the sentence "Wir
löschen die Mahlzeit aus dem Vorrat.", the deed button "Wegwerfen" and the
safe button "Behalten".
| What I do on the question          | Expected                                                                                      |
| ---------------------------------- | --------------------------------------------------------------------------------------------- |
| tap "Wegwerfen"                    | "Linsensuppe" is gone from the Vorrat; its page closes; the message "Linsensuppe weggeworfen." shows once, without "Rückgängig" |
| tap "Behalten", the scrim, or back | "Linsensuppe" keeps 4 portions; the portions dialog is closed; its page stays open as it was  |
Changed 2026-12-22 (texts 2026-12-22): before, no message of its own
showed.
Must not: "Mahlzeit nicht mehr im Vorrat" as well, or the message twice;
an amount in the message ("4 Portionen Linsensuppe weggeworfen.");
a meal with 0 portions stays in the Vorrat; the meal is gone
before the deed button is tapped; its ingredients go back into the Vorrat;
an X; a button "OK", "Ja" or "Abbrechen" on the question.
Not covered: a meal whose portions were all eaten (its "Wegwerfen" is not
part of this issue).

### K77 – When saving fails, nothing changes and an error shows
Source: proposal 2026-12-21 (the error texts these pages show today for a
failed action).
Given: saving is refused or fails with an error.
| What I did                                             | Expected                                                                                                   |
| ------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------- |
| "Skyr" (500 g): 100 g, "Aussortieren"                  | "Skyr" keeps 500 g; the item page stays open; the error "Aktion fehlgeschlagen. Bitte erneut versuchen."   |
| "Skyr" (500 g): everything, deed button "Aussortieren" | "Skyr" keeps 500 g; the item page stays open; the same error                                               |
| "Skyr" used up: deed button "Aussortieren"             | "Skyr" stays, used up; its page stays open; the same error                                                 |
| "Linsensuppe" (4): 1 portion, "Wegwerfen"              | 4 portions stay; its page stays open; the error "Mahlzeit-Aktion fehlgeschlagen. Bitte versuche es erneut." |
| "Linsensuppe" (4): everything, deed button "Wegwerfen" | 4 portions stay; its page stays open; the same error                                                       |
Must not: a success message after a failure: no "100 g Skyr
aussortiert.", "Skyr aussortiert.", "1 Portion Linsensuppe weggeworfen." or
"Linsensuppe weggeworfen." (K71–K76, K81), and no "Artikel aussortiert." or
"Artikel gelöscht.". Only the error of the row shows.
Changed 2026-12-22 (texts 2026-12-22): named the new success messages.

### K78 – The household history still shows what was sorted out, without a reason
Source: proposal 2026-12-21 (the history line; the line for everything).
Given: "Anna" shares the household with me; "Skyr" has 500 g left.
| What Anna did                          | Line in the Vorrat history                                                          |
| -------------------------------------- | ----------------------------------------------------------------------------------- |
| sorted out 100 g of "Skyr" (K71)       | "Anna hat 100 g Skyr aussortiert."                                                  |
| sorted out everything of "Skyr" (K72)  | a line that Anna deleted "Skyr" ("Anna hat … Skyr gelöscht."), as for any deleted item |
And: lines written before this change ("Anna hat 100 g Skyr aussortiert.")
stay readable as they were.
Must not: a reason in the line.
Phone only: the history as the second account sees it.

### K79 – No waste record is stored any more; old ones stay
Source: issue #1041 ("Check whether discard events are still written. If
nothing reads them, stop writing them"); proposal 2026-12-21 (old records
kept, no rules change).
| What I do                                                | Waste records afterwards          |
| -------------------------------------------------------- | --------------------------------- |
| sort out 100 g of "Skyr" (K71)                           | none new                          |
| sort out everything of "Skyr" (K72, K73)                 | none new                          |
| throw away 1 or all portions of "Linsensuppe" (K75, K76) | none new                          |
| tap "Rückgängig" after any of the above                  | none new; none changed or deleted |
And: waste records stored before this change are neither changed nor
deleted.
Must not: the Vorrat stops working for a household whose old waste
records are still stored.

### K80 – What counts is what is left when I confirm
Source: session decision 2026-12-22 (review of #1041), derived from K72,
K74 and K76; the gone meal: user decision in #461 (built 2026-10-07).
Given: "Anna" shares the household with me and eats from the same item or
meal while my page or dialog is open.
| What is open, what Anna does, what I do                                                                             | Expected                                                                                                                        |
| ------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------- |
| "Skyr" 500 g, its page open; Anna eats 100 g (400 g left); I tap the trash, then "Alles/Rest"                       | "Alles/Rest" fills 400 g; "Aussortieren" brings the question "Skyr aussortieren?" (K72)                                           |
| the same; I tap the trash and enter 450 g                                                                           | not accepted, as in K74, with "Nur noch 400 g da." under the field; the dialog stays open; nothing changes                       |
| "Skyr" 500 g, the amount dialog open; Anna eats 100 g; I enter 450 g, 500 g or 400 g and tap "Aussortieren"        | everything left would go, so the question "Skyr aussortieren?" shows; after "Aussortieren" "Skyr" is gone from the Vorrat and the snackbar is "Skyr aussortiert." (K72), not "450 g Skyr aussortiert." |
| the same; I enter 100 g and tap "Aussortieren"                                                                      | it goes at once, as in K71; "Skyr" has 300 g left; the snackbar "100 g Skyr aussortiert."                                       |
| "Linsensuppe" 4 portions, the portions dialog open; Anna eats 1 (3 left); I choose 3, or "Alles/Rest" (4), then "Wegwerfen" | the question "Linsensuppe wegwerfen?" shows; after "Wegwerfen" "Linsensuppe" is gone from the Vorrat and "Linsensuppe weggeworfen." shows once (K76), not "3 Portionen Linsensuppe weggeworfen." and not "Mahlzeit nicht mehr im Vorrat"; no error |
| the same; I choose 1 and tap "Wegwerfen"                                                                            | it goes at once, as in K75; "Linsensuppe" has 2 portions left; the message "1 Portion Linsensuppe weggeworfen."                 |
And: "Behalten" on these questions keeps what is left at that moment
("Skyr" 400 g, "Linsensuppe" 3 portions), as in K72 and K76.
Changed 2026-12-22 (texts 2026-12-22): the rows name the messages of K71,
K72, K74, K75 and K76; when what I chose turned into everything, the
message for the whole shows. When someone else eats up, throws away or
unbundles ("Auflösen") the meal while its page is open, "Mahlzeit nicht
mehr im Vorrat" still shows exactly as today.
And: I throw away all of "Linsensuppe" (K76), the server rejects the
deletion later, and "Linsensuppe" is back in the Vorrat. I open its page
again; then Anna removes it (eats it up, throws it away or unbundles it).
Its page closes and "Mahlzeit nicht mehr im Vorrat" shows, as for any
meal. Source: review of PR #1110, 2026-12-22 (follows from the rule above
that a removal by someone else is reported exactly as today).
When: the item or meal is gone altogether (Anna ate it up or deleted it)
before I confirm.
Then: nothing is deleted and nothing is brought back.
| Gone while open | Expected                                                                                                                                       |
| --------------- | ---------------------------------------------------------------------------------------------------------------------------------------------- |
| a prepared meal | as today when a meal leaves the Vorrat while its page is open (#461): its page closes together with the dialog on it, and "Mahlzeit nicht mehr im Vorrat" shows, exactly as today; no "Linsensuppe weggeworfen." |
| a Vorrat item   | no success message ("Skyr aussortiert.", "100 g Skyr aussortiert.", "Artikel aussortiert." or "Artikel gelöscht."); the app does not crash |
Must not: an empty "Skyr" with 0 g or a "Linsensuppe" with 0 portions
stays in the Vorrat; more is taken out than was left; an error for taking
out what was left; a gone item or meal comes back; a success snackbar for
a gone item.
Testable: every row, with the stock changing under the open page or dialog.
Phone only: the same with a real second account on a second phone.

### K81 – A success message names the amount and the food
Source: texts 2026-12-22 (phone test of #1041 on 2026-12-22, user
2026-12-22 „Texte verbessern“; wording: session proposal 2026-12-22, user
may object). The singular "1 Portion" and the amounts with a decimal
comma ("0,5 Stk", "0,5 Portionen"): proposal 2026-12-22, following the
amount format of the rest of the app. g and ml are whole numbers only
(K74); part of a piece is possible (session decision 2026-12-22, user may
object).
Changed 2026-12-22: the row "12,5 g" was dropped, because g and ml take
only whole numbers; the row "0,5 Stk" replaces it.
Rule: one verb per way in ("aussortiert" for a Vorrat item, "weggeworfen"
for a meal); a part names amount, unit and name; the whole names only the
name; every message ends with a full stop. Between a number and its unit
stands a no-break space, as elsewhere in the app, so "100 g" never breaks
apart.
| What went                               | Message                                   |
| --------------------------------------- | ----------------------------------------- |
| 100 g of "Skyr"                         | "100 g Skyr aussortiert."                 |
| 250 ml of "Milch"                       | "250 ml Milch aussortiert."               |
| 3 of "Eier" (pieces)                    | "3 Stk Eier aussortiert."                 |
| 1 of "Eier" (pieces)                    | "1 Stk Eier aussortiert."                 |
| 0,5 of "Eier" (pieces)                  | "0,5 Stk Eier aussortiert."               |
| all of "Skyr", also when nothing was left | "Skyr aussortiert."                     |
| 1 portion of "Linsensuppe"              | "1 Portion Linsensuppe weggeworfen."      |
| 3 portions of "Linsensuppe"             | "3 Portionen Linsensuppe weggeworfen."    |
| 0,5 portions of "Linsensuppe"           | "0,5 Portionen Linsensuppe weggeworfen."  |
| 1 piece of "Pizza" (meal in pieces)     | "1 Stück Pizza weggeworfen."              |
| 2 pieces of "Pizza" (meal in pieces)    | "2 Stück Pizza weggeworfen."              |
| all of "Linsensuppe"                    | "Linsensuppe weggeworfen."                |
And: the item messages carry "Rückgängig"; the meal messages do not.
And: English texts follow the German ones (l10n).
Must not: "Artikel aussortiert." or "Artikel gelöscht." for these ways
in; a message without the full stop.

## Drawn icons in the Vorrat (#967)

Sources: the #967 comment of 2026-12-22 (user decisions of 2026-12-21 and
2026-12-22, "So funktioniert es", step 4); mock C "Main"
(https://claude.ai/artifact/RBFesxRWDqogPRMY3HZCbj, column C only);
proposals 2026-12-22, user may object. The shared rules are G1–G15 in
`lib/core/widgets/CRITERIA.md`; tests use a fake server, and the answers
below are part of the Given.

### K98 – A Vorrat item without a picture shows the drawn icon of its food
Source: decision 2026-12-21 (icon set C); decision 2026-12-22 (names from
the Vorrat may go to the server); mock C "Main"; core widgets G1, G2.
Given: the Vorrat holds "Basmatireis", "Eier Freiland" and "Frischkäse",
none with a picture; the fake server answers `reis`, `ei` and
`frischkaese`.
Then: each shows its drawn icon in the place of today's letter, in each of
these places:
| Place                                                    | "Basmatireis" shows |
| -------------------------------------------------------- | ------------------- |
| its row in the list                                      | `reis`              |
| its tile in the Kacheln view                             | `reis`              |
| the header of its eat page                               | `reis`              |
| its row among the ingredients of a combined meal         | `reis`              |
And: an item with a product picture keeps the picture in all of them.
And: an item without a name keeps today's cutlery sign.
And (proposal 2026-12-22, user may object; core widgets E55): a row in the
Verlauf without a picture keeps the action sign it shows today.
Phone only: how the drawings look in rows and tiles, light and dark.

### K99 – How a new Vorrat item gets its icon
Source: core widgets G3, G15; decision 2026-12-22; proposals 2026-12-22,
user may object (rows marked P).
Given: the fake server answers `joghurt` for "Joghurt 3,5 %" and
`haehnchen` for "Hähnchenbrust".
| How the item comes into the Vorrat                                                 | It shows                                     | Sent to the server        |
| ---------------------------------------------------------------------------------- | -------------------------------------------- | ------------------------- |
| a product "Joghurt 3,5 %" created by hand, without photo                           | "J", then `joghurt`                          | "Joghurt 3,5 %"           |
| a barcode scan of a product with a picture                                         | the picture                                  | nothing                   |
| a barcode scan of "Hähnchenbrust" without a picture                                | "H", then `haehnchen`                        | "Hähnchenbrust"           |
| a receipt line "HAEHN.BRUST 400G" saved as the product "Hähnchenbrust"             | "H", then `haehnchen`                        | "Hähnchenbrust", never "HAEHN.BRUST 400G" |
| a second "Hähnchenbrust" while the first one shows `haehnchen`                     | `haehnchen` at once                          | nothing                   |
| a deleted "Joghurt 3,5 %" with `joghurt` brought back by "Rückgängig" (P)          | `joghurt`                                    | nothing                   |
| "Produkt ersetzen" from "Joghurt 3,5 %" to a product "Hähnchenbrust" without picture (P) | "H", then `haehnchen`                  | "Hähnchenbrust"           |
| a cooked meal "Lasagne", a Vorlage, or a meal estimated by the AI                  | a same-named item's icon, else "L"           | nothing (question Q1 of #967) |
| a cooked meal of the last cooking of the recipe "Lasagne"                           | the recipe picture of cookbook_new BI1 (own photo, AI picture, the four heaviest ingredients, else "L") | nothing |
| the rest of "Joghurt 3,5 %" with `joghurt` put back after eating (rest question) (P) | `joghurt`                                  | nothing                   |
Changed 2026-12-23: the row "a cooked meal of the last cooking of the recipe"
was added; such a meal shows the recipe picture (cookbook_new BI1, BI3; User
2026-12-23, answers 2 and 2b; #989 "Überall gleich"). Other cooked meals keep
the row above.

### K100 – An icon is never asked while I type
Source: core widgets G4, G13; proposal 2026-12-22, user may object.
Given: I type "Joghurt" in the name field of a new product, or in a search
of the Vorrat.
Then: nothing is sent to the server while I type; the name is sent at the
earliest once the item is saved.

## Plain foods (Grundlebensmittel, issue #967)

Typing "Apfel" or "Reis" in the search finds a plain food without a brand.
This section says what the app keeps of such a food once I eat it, put it
into the Vorrat or use it in a recipe, and that it never reaches other
users. How the search page shows it belongs to #940 (product_search_hub,
section "Die neue Suche (#940)"). Getting plain foods and the recipe line
"Egal, irgendeins" stand in product_search_hub, GF12 to GF16. GF17
(receipt lines) follows GF11 here.

Sources of this section (notes folder
`side-session-notes/local_1944b9ec-9af2-4ff2-83a8-86f1f94a1ba3/`):

- **User 2026-12-22 (#967)** = the table "Entscheidungen des Users" in the
  comment on issue #967 "Allgemeine Lebensmittel in der Suche"
  (`generic-foods-967/kommentar-967.md`). Only this table holds user
  decisions.
- **#967 plan, proposal** = the parts "So soll es funktionieren", "Nach dem
  Tippen" and "Selbst entschieden" of the same comment: proposals of the
  #967 session that the user did not decide one by one (proposal
  2026-12-22, user may object).
- **App plan 2026-12-22** = `generic-foods-967/plan-app.md`, the
  coordinator's plan for the app part, with its "Nachtrag nach dem
  Gegenlesen" (proposal 2026-12-22, user may object).
- **Coordinator 2026-12-22** = the four points the coordinator agreed with
  the #940 session on 2026-12-22: what a kept plain food keeps (its id, per
  100 g or 100 ml, its portions with the mark "counted"), pieces in the
  Vorrat, the name of the row, the icon. Proposal 2026-12-22, user may
  object.
- **#940, "<title>"** = a criterion of the section "Die neue Suche (#940)" in
  product_search_hub/CRITERIA.md on branch feat/940-search-hub-ui, cited by
  its title because its numbers may still change.
- **Server data** = `generic_foods.json` of the search server (live since
  2026-12-22). The values and portions in the examples are real.
- **Proposal 2026-12-22 (criteria)** = a small point this criteria run
  settled itself (user rule 2026-12-10): user may object.

Words used below:
- *plain food*: a food from the server's list of plain foods (#967), such
  as "Apfel" or "Reis, roh". It has no brand, no barcode and no package.
- *counted portion*: a portion the server marks as one that can be counted
  in the Vorrat (whole pieces such as "1 Stück"). A plain food without one
  (Reis, Mehl, Brot) is kept by weight or volume.

Example foods (server data; values per 100 g, Milch per 100 ml):
| Plain food    | kcal | F    | KH    | E     | Portions (counted ones marked *)                                          |
| ------------- | ---- | ---- | ----- | ----- | ------------------------------------------------------------------------- |
| Apfel         | 58   | 0,5  | 11,7  | 0,42  | "1 Stück, klein" 90 g*, "1 Stück, mittel" 125 g*, "1 Stück, groß" 165 g*  |
| Banane        | 79   | 0,4  | 15,89 | 1,32  | "1 Stück" 120 g*                                                          |
| Reis, roh     | 351  | 0,62 | 77,1  | 7,93  | "1 Portion" 55 g                                                          |
| Reis, gekocht | 117  | 0,35 | 24,8  | 3,3   | "1 Portion" 160 g                                                         |
| Milch         | 62   | 3,49 | 4,03  | 3,55  | "1 Glas, klein" 150 ml, "1 Glas" 200 ml                                   |
| Mehl          | 348  | 0,93 | 71,77 | 10,46 | "1 EL" 9 g, "1 Tasse (200 ml)" 110 g                                      |
Values in the tables below are exact; the app rounds only for display.

### GF1 – Eaten into the diary, a plain food keeps its name, values and amount
Source: User 2026-12-22 (#967: "bekommt allgemeines brot in der suche
angezeigt statt produkte von irgendwelchen marken"); #967 plan, proposal
("Bearbeiten", "Teilen": a plain food has no brand and no barcode);
Coordinator 2026-12-22 (unit, name); #940, "The plus collects a food, and
the search stays open" and "'Ins Tagebuch' saves everything collected at
once" for how I get there.
Given: I search in the way in Essen and enter a plain food, by the plus or
on the page of that one food.
Then the diary entry is:
| Entered                    | Name            | Amount | kcal  | F     | KH     | E     |
| -------------------------- | --------------- | ------ | ----- | ----- | ------ | ----- |
| Apfel, 90 g                | "Apfel"         | 90 g   | 52,2  | 0,45  | 10,53  | 0,378 |
| Apfel, "1 Stück, groß"     | "Apfel"         | 165 g  | 95,7  | 0,825 | 19,305 | 0,693 |
| Reis, gekocht, 160 g       | "Reis, gekocht" | 160 g  | 187,2 | 0,56  | 39,68  | 5,28  |
| Milch, 3,5 % Fett, 200 ml  | "Milch, 3,5 % Fett" | 200 ml | 124 | 6,98 | 8,06  | 7,1   |
The entry and its details show no brand, no barcode and no package photo;
they show the drawn icon of the hit (GF3).
Must not: a brand line or "Ohne Marke"; a barcode; a package size; 100 g in
place of the amount I chose; a drink counted in g.

### GF2 – The kept food has the name its search row showed
Source: Coordinator 2026-12-22 (point 3); #940, "A hit row shows kcal, F,
KH, E and its size" (when the addition stands in the name).
The name the row showed is the name in the diary, in the Vorrat and in
"Zuletzt", wherever I put the food.
| Search  | Plain foods in the answer                  | I pick   | Name kept           |
| ------- | ------------------------------------------ | -------- | ------------------- |
| "Apfel" | Apfel (addition "roh")                     | Apfel    | "Apfel"             |
| "Brot"  | Brot ("Mischbrot"), Toastbrot              | Brot     | "Brot"              |
| "Reis"  | Reis ("gekocht"), Reis ("roh")             | the raw  | "Reis, roh"         |
| "Milch" | Milch ("3,5 % Fett"), Milch ("fettarm, 1,5 % Fett") | the first | "Milch, 3,5 % Fett" |
Must not: "Apfel, roh" or "Brot, Mischbrot".

### GF3 – The kept food shows the drawn icon of its hit
Source: Coordinator 2026-12-22 (point 4: the name of the hit's icon is handed
over when saving); #940, "A hit row shows kcal, F, KH, E and its size" (a
plain food shows its drawn icon); core widgets G1 (a stored icon comes
before the server), G8 (an icon stays with its item), G15 (a shopping list
entry from a Vorrat item takes its icon along).
Given: I put the plain food "Apfel" into the diary or the Vorrat, by any way
of GF6; its search row showed the icon `apfel`.
Then: the diary entry, the Vorrat item and its row in "Zuletzt" show
`apfel` at once, without the letter first, also offline, unless the
household has an own choice for the name, core widgets G12, which shows
first (user decision 2026-12-22, G12); from then on `apfel` is their stored
icon (G8).
And: the server is never asked for an icon for them, not when they are
saved and not later.
And: a shopping list entry made from the Vorrat item "Apfel" shows `apfel`
at once (G15), unless the household has an own choice for the name, core
widgets G12, which shows first (user decision 2026-12-22, G12).
And: when another product replaces it (GF9), the item gets that product's
picture or icon as G15 says for "Produkt ersetzen".
Must not: a product photo in place of the icon; "Apfel" sent to the server.
Phone only: how the drawn icon looks.

### GF4 – "Zuletzt" offers a plain food again with its portions, also offline
Source: Coordinator 2026-12-22 (point 1: id, per 100 g or 100 ml, and the
portions with "counted" are kept, so the plus takes the same again without a
connection); #967 plan, proposal ("Zuletzt": like any other food, and only
once); #940, "How much the plus takes in the diary", "In the Vorrat the plus
takes the whole pack or one piece" and "The plus asks for the amount of a
food without pack or piece".
Given: I ate Apfel 90 g, Milch 200 ml and Reis, roh 100 g from the search;
then I close the app and open it again without a connection.
| Way in | I tap the plus on this row of "Zuletzt" | Collected                                   |
| ------ | --------------------------------------- | ------------------------------------------- |
| Essen  | "Apfel"                                 | Apfel, 90 g                                 |
| Vorrat | "Apfel"                                 | Apfel, 1 Stück, 125 g                       |
| Essen  | "Milch, 3,5 % Fett"                     | Milch, 3,5 % Fett, 150 ml (its smallest portion, not the 200 ml I ate) |
| Vorrat | "Reis, roh"                             | the question for the amount                 |
On the page of that one food the plain food's portions are offered again by
their names ("1 Stück, klein", "1 Stück, mittel", "1 Stück, groß"), as a
product's own servings are today.
| I ate "Apfel" from the search  | Rows "Apfel" in "Zuletzt" |
| ------------------------------ | ------------------------- |
| once                           | 1                         |
| three times, on two days       | 1                         |
Must not: 100 g taken because the portions were lost; the plus waiting for
the server.

### GF5 – In the Vorrat a plain food stays counted in pieces or by weight
Source: User 2026-12-22 (#967: "Ja, nachfragen" for a plain food without a
piece; "beides wechselbar" for loose foods); Coordinator 2026-12-22 (point
2); #940, "Loose food: pieces and grams can be switched" and "'In den
Vorrat' puts everything collected into the Vorrat"; proposal 2026-12-22
(criteria) for eating from it later.
| Put into the Vorrat                   | Vorrat shows, also after a restart | Then                | Diary entry                  | Vorrat afterwards |
| ------------------------------------- | ---------------------------------- | ------------------- | ---------------------------- | ----------------- |
| Apfel, 6 Stück of 125 g               | "Apfel", 6 Stück                   | I eat 1 Stück       | "Apfel", 125 g, 72,5 kcal    | 5 Stück           |
| Apfel, 750 g (switched to "Gramm")    | "Apfel", 750 g                     | I eat 150 g         | "Apfel", 150 g, 87 kcal      | 600 g             |
| Banane, 1 Stück                       | "Banane", 1 Stück                  | I eat 1 Stück       | "Banane", 120 g, 94,8 kcal   | nothing left      |
| Mehl, 1000 g (after the question)     | "Mehl", 1000 g                     | a recipe takes 250 g | –                           | 750 g             |
| Milch, 3,5 % Fett, 1000 ml (after the question) | "Milch, 3,5 % Fett", 1000 ml | I eat 200 ml | "Milch, 3,5 % Fett", 200 ml, 124 kcal | 800 ml |
Eaten from the Vorrat, the entry has the name, values and drawn icon of the
plain food, and no brand, barcode or photo (as GF1).
Must not: 6 Stück turning into 750 g or "6 g" after a restart.

### GF6 – Nothing of a plain food reaches other users
Source: #967 plan, proposal ("Teilen": a plain food is never copied into the
shared catalog; this differs from the rule of 2026-11-02 under which a search
hit goes into the catalog); K52 for the list of places where I get a food;
rule 1 of 2026-11-02 (an AI estimate shares nothing) for the same treatment;
proposal 2026-12-22 (criteria) for the household.
Given: I get the plain food "Apfel" (or "Reis, roh") in each place below and
finish that place's step.
Then, in every row: no product is written to the shared catalog, no barcode
candidate is recorded, the amount I took is not offered to other users as a
serving (my own "Zuletzt" still has it, GF4), and no question for a barcode
comes.
| Where I get the plain food                                                                  |
| ------------------------------------------------------------------------------------------- |
| the diary search, collected with the plus, "Ins Tagebuch"                                   |
| the diary search, the page of that one food, eaten at once                                  |
| the diary search, the page of that one food, planned ("Planen"), the plan later accepted    |
| the Vorrat, "Lebensmittel hinzufügen", collected with the plus, "In den Vorrat"             |
| the Vorrat, "Lebensmittel hinzufügen", the page of that one food                            |
| "Kombinieren", the meal eaten at once (the food goes into the Vorrat and is used up in the same step) |
| the eat page of a meal, filling an open row                                                 |
| the Kochmodus, a recipe line, picked in the search                                          |
| the Kochmodus, a recipe line, "Egal, irgendeins" (into the Vorrat and used up by the cooking) |
| "Produkt ersetzen" on a Vorrat item, the plain food tapped in the search sheet, "Ersetzen" in the short question (product_search_hub K68, K72) |
| "Beleg prüfen", "Bon-Zeile suchen" for a line, the receipt saved                            |
| picked again from "Zuletzt", in every place that offers it, also "Bon-Zeile suchen", where the product editor opens first, and "Produkt ersetzen", where a short question asks first (product_search_hub K72) |
| eaten later from the Vorrat                                                                 |
A member of my household sees the item in our Vorrat as "Apfel" with its
drawn icon and portions; nobody outside the household gets anything.
Must not: a plain food in another user's search as a catalog product; a
barcode record pointing at it; the dialog "Barcode – scannen oder „Hat
keinen“" after picking it.
Changed 2026-12-22 (coordinator 2026-12-22, proposal, user may object): a
receipt line saved with a plain food (for example "REIS 1KG" at REWE) gets
no learned assignment at all, neither for me nor for other users; on my next
receipt with that line I pick it again (scanner B7, B14). The open question
of scanner B14 stays only for a product typed without a barcode and for an
AI estimate.
Phone only: what a second account sees (a test checks the catalog and the
barcode records).

### GF7 – Nothing calls a plain food an estimate
Source: #967 plan (the values come from the Bundeslebensmittelschlüssel, not
from the AI); User 2026-12-22 (#967: the AI estimates only what is not in
the list); proposal 2026-12-22 (criteria) for the list of places.
Given: the plain food "Reis, roh" in the diary or the Vorrat, got by any way
of GF6.
| Place                                     | For a plain food                                               |
| ----------------------------------------- | -------------------------------------------------------------- |
| the eat page header                       | no "KI-Schätzung", no choice "mager", "normal", "reichhaltig"  |
| the actions of the eat page               | no "Neu analysieren"                                           |
| the diary entry                           | no "≈ Nährwerte geschätzt"                                     |
| the data export                           | "Reis, roh", not "Reis, roh · Nährwerte geschätzt"             |
| the Kochmodus card of its recipe line     | no "Werte geschätzt" (product_search_hub GF16)                 |
An AI estimate keeps all of these as today.

### GF8 – Editing a plain food
Source: #967 plan, proposal ("Bearbeiten: ergibt einen eigenen, privaten
Artikel, wie heute bei allem ohne Barcode. Der allgemeine Eintrag bleibt für
alle gleich."); K52 (without a barcode it stays private); proposal
2026-12-22 (criteria) for the diary amount and for what it keeps;
coordinator 2026-12-22 (proposal, user may object) for the Vorrat amount and
for the list entry.
Given: the plain food "Apfel" lies in my Vorrat, 6 Stück of 125 g.
| I edit                       | Afterwards                                                               |
| ---------------------------- | ------------------------------------------------------------------------ |
| the name, to "Boskop"        | my own food "Boskop", private, with the values, portions and icon it had |
| the kcal, to 52              | my own food "Apfel", private, 52 kcal per 100 g                          |
In every row the food keeps its list entry: its portions and its icon stay,
and it stays private. It differs from the plain food only in what I see: the
name or the values I changed.
In every row nothing is shared (GF6), and a new search for "Apfel" still
shows the plain food with 58 kcal.
The amount of a Vorrat item alone is not edited anywhere in the app; eating
and adding stock change it as in GF5.
A diary entry of a plain food whose amount I change keeps its name and its
values per 100 g: Apfel 90 g changed to 180 g shows 104,4 kcal.
Not covered: a barcode I add later by editing (as in K52).

### GF9 – Another product replaces a plain food in the Vorrat
Source: K15 and rules 6/7 of 2026-11-02 ("Produkt wechseln"); proposal
2026-12-22 (criteria).
Changed 2026-12-24 (product_search_hub K68 to K74): the way is now
"Produkt ersetzen", the search sheet, and "Ersetzen"; the old sheet and its
entry "Produkt suchen oder Barcode scannen" are gone. What the item becomes
is unchanged.
Given: the plain food "Reis, roh", 1000 g, lies in my Vorrat.
When: I tap "Produkt ersetzen", tap the brand hit "Langkornreis", brand
"Ja!", 349 kcal per 100 g, in the search sheet, and "Ersetzen" in the form.
Then: the item is that product, with its name, brand, values and photo, and
it is shared as any product picked there is; it is no longer a plain food
and no longer shows the drawn icon of Reis. The amount stays 1000 g, as for
any swap today. (Changed 2026-12-24, product_search_hub K73, proposal,
user may object: a product with its own package size brings that size
(K66); for a product without one, the form asks for the size before it can
be finished, and the item takes the size I enter, here 1000 g.)
And: swapping it back to a plain food ("Produkt ersetzen", the plain food
tapped in the sheet, "Ersetzen" in the short question; product_search_hub
K72, user 2026-12-24 "ich nehme c", was: the replace bar; GF6)
makes it the plain food again, private.
And (proposal 2026-12-22, coordinator, user may object; as an AI estimate
behaves today): the same holds when I pick another product for it in
"Bearbeiten", for example by scanning a barcode in the editor. The item is
then that product, without the portions, the icon and the privacy of the
plain food, like any product; its icon follows core widgets G15. Only a
changed name or changed values keep it a plain food (GF8).

"Produkt ersetzen" on an AI estimate stays as on master. Source: rule 1
of 2026-11-02 (an AI estimate shares nothing); review 2026-12-23; the way
changed 2026-12-24 (product_search_hub K68, K71).
Given: the AI estimate "Teller Nudeln", 160 kcal per 100 g, lies in my
Vorrat.
When: I tap "Produkt ersetzen", then "Selbst eintragen" in the search
sheet; the form holds the AI's values (product_search_hub K71); I type the
barcode 4000000000031 there, keep the values and tap "Ersetzen".
Then: the item stays an AI estimate and private: no catalog product and no
barcode record come to exist, so the AI's 160 kcal reach nobody else.
And: when I pick a real product there instead, the estimate ends and the
item is shared as any picked product today.
Changed 2026-12-23 (review 2026-12-23): this branch had made such a typed
product a shared product by mistake; master's behaviour holds.

The weight of one piece after a product I type or pick. Source: coordinator
2026-12-22, user may object; proposal 2026-12-23 for the row without a
barcode, user may object; review 2026-12-23, coordinator, user may object,
for the picked rows.
Given: the plain food "Apfel" lies in my Vorrat as 6 Stück of 125 g
("1 Stück, mittel", GF5).
When: I tap "Produkt ersetzen", and in the search sheet I type in a product
myself ("Selbst eintragen") or pick a product, for example from "Zuletzt",
and tap "Ersetzen" in the form (product_search_hub K71).
| The product I type or pick                                                      | Then                                                               |
| ------------------------------------------------------------------------------- | ------------------------------------------------------------------ |
| "Apfelmus", 710 g, barcode 4000000000031                                        | no piece of 125 g shows anywhere on the item (no "1 Stück" portion, no "Gramm pro Stück"); the product is shared under 4000000000031 without a piece weight of 125 g |
| "Apfelmus", 710 g, no barcode                                                   | no piece of 125 g shows anywhere on the item; nothing is shared    |
| "Äpfel Braeburn", 6 Stück, barcode 4000000000031, "Gramm pro Stück" left at 125 | 6 Stück of 125 g; shared with 125 g per piece, as built today      |
| "Äpfel Braeburn", 6 Stück, barcode 4000000000031, "Gramm pro Stück" set to 150  | 6 Stück of 150 g; shared with 150 g per piece, as built today      |
| picked from "Zuletzt": "Eier", 10 Stück, a catalog product without a weight of one piece | no piece of 125 g on the item; the form shows "Gramm pro Stück" empty |
| picked from "Zuletzt": "Apfelmus Katalog", 710 g, without a serving              | no piece of 125 g on the item                                      |
| picked from "Zuletzt": "Apfelmus Katalog", 710 g, with its own serving of 30 g   | the 30 g stay; no 125 g                                            |
| picked from "Zuletzt": "Äpfel", 6 Stück, a catalog product with its own 125 g per piece (review of PR #1115, 2026-12-23) | 6 Stück of 125 g; the form shows "Gramm pro Stück" 125 |
| picked from "Zuletzt": "Joghurt Katalog", 500 g, with its own serving of 125 g (review of PR #1115, 2026-12-23) | the serving of 125 g stays |
| typed: "Joghurt", 500 g, barcode 4000000000031, the label photo reads a portion of 125 g (review of PR #1115, 2026-12-23) | the portion of 125 g stays on the item and goes to the catalog with it |
| picked from "Zuletzt": a product counted in Stück that is not in the catalog and has no weight of one piece (review of PR #1115, 2026-12-23) | no piece of 125 g on the item |
The same holds when the plain food is "Ei, roh", counted in Stück of 55 g.
This table is only about a plain food being replaced. An ordinary item,
such as "Eier", 10 Stück of 60 g, keeps its weight of one piece in a swap,
as today.
Must not: the weight of one piece of the plain food stays on, or goes to
the shared catalog with, a product that is not counted in pieces, or a
picked product that brings no weight of one piece.
Must not (review of PR #1115, 2026-12-23): a serving the new product brings
itself is dropped because it equals the piece of the plain food.

### GF10 – A food keeps the values it was saved with
Source: #967 plan, proposal ("Fehler im Eintrag: in der Liste auf dem Server
ändern. Schon gegessene Einträge behalten ihre Werte."); Coordinator
2026-12-22 (point 1) and proposal 2026-12-22 (criteria) for the Vorrat item.
The #967 plan also says "Der Artikel merkt sich nur die Kennung"; the
Vorrat half of this criterion follows point 1 instead.
Given: I ate Apfel 90 g (52,2 kcal) and put Apfel, 6 Stück, into the Vorrat;
later the server list changes Apfel to 60 kcal per 100 g.
Then: the diary entry keeps 52,2 kcal and the Vorrat item keeps 58 kcal per
100 g. A new pick of "Apfel" in the search takes 60 kcal.

### GF11 – Foods saved before stay as they are
Source: #967 plan (no app version asked for plain foods before); proposal
2026-12-22 (criteria).
| Saved before this version                              | After the update                                             |
| ------------------------------------------------------ | ------------------------------------------------------------ |
| a search hit "Apfel", brand "Vergro", in the Vorrat     | unchanged: brand, values, photo and sharing as before        |
| a search hit "Apfel" without a brand, in the diary      | unchanged; it does not become the plain food "Apfel"         |
| an AI estimate "Teller Nudeln" in the Vorrat            | still a KI food: "KI-Schätzung" and "Neu analysieren" as today |
| "Zuletzt" with those foods                              | the same rows as before, beside new plain foods              |
Must not: an old food turns into a plain food because of its name.

### GF17 – A plain food picked for a receipt line gets the receipt's amount and stays a plain food
Source: Coordinator 2026-12-22 (c) = the coordinator's message of
2026-12-22: a plain food on a receipt line gets its amount from the line,
never from the pick (the rules below, second message of 2026-12-22), and
keeps what GF3 to GF5 and GF7 say, also through a closed and reopened draft (proposal, user may object);
scanner E1, E5 (every change in the review step is kept in the draft); User
2026-12-22 (#967: "Ja, nachfragen") for the open row.
Given: on "Beleg prüfen" I tap "Bon-Zeile suchen" for a line and pick a
plain food; then I save the receipt.
A plain food has no package, so the amount the pick carried (for example
500 g or 100 g from the search) never becomes a package size on the line
(proposal 2026-12-22, coordinator, user may object). The amount comes from
the line:
- a weight on the line wins;
- else, with a counted portion, the line counts in pieces of the portion
  "mittel", else of the smallest counted portion;
- else the line stays without a weight, as for any product without a
  package size today.
| Receipt line                                    | What the line says          | The Vorrat holds after the save         |
| ----------------------------------------------- | --------------------------- | --------------------------------------- |
| "REIS 1KG", 1 ×, Reis, roh picked                | a pack weight, 1 kg         | "Reis, roh", 1000 g                     |
| "BANANEN LOSE", 0,754 kg, Banane picked          | a weight sold by the kg     | "Banane", 754 g                         |
| "2 × REIS 1KG", Reis, roh picked                 | a count and a pack weight   | "Reis, roh", 2000 g                     |
| "BANANEN", 3 ×, no weight, Banane picked         | a count                     | "Banane", 3 Stück of 120 g (GF5)        |
| "BANANEN", 1 ×, no weight, Banane picked with 500 g | a count                  | "Banane", 1 Stück of 120 g, not 500 g   |
| "APFEL", 2 ×, no weight, Apfel picked with 90 g  | a count                     | "Apfel", 2 Stück of 125 g ("1 Stück, mittel") |
| "REIS", 1 ×, no weight, Reis, roh picked         | neither                     | 1 without a weight; the line shows the quiet hint "Noch offen: Packungsgröße", and saving works without an answer |
| "REIS", 1 ×, no weight, Reis, roh picked with 100 g | neither                  | the same: 1 without a weight, the hint "Noch offen: Packungsgröße", not 100 g |
A line counted in pieces shows no hint "Noch offen: Packungsgröße", because
the weight of one piece is known.
In every row the item is the plain food: its name, values, portions, icon
and counting as in GF2 to GF5, nothing shared (GF6), and nothing calls it an
estimate (GF7): not "KI-Schätzung" on its eat page, not a KI food on the
receipt line.
When: I close the receipt before saving and open the draft again
("Fortsetzen"), then save.
Then: the line still has the plain food, and the Vorrat item is the same as
above.
Source of the last two rows: proposal 2026-12-22 (coordinator), user may object;
"Ja, nachfragen" was the user's answer for the plus in the Vorrat search,
and the receipt line already names what is missing.
Must not: a new question for the amount in the review step.

## Anders teilen (#321, Paket 2)

Sources:

- **User 2026-12-16** (walk through, #323): "Essseite: Nachträglich in 3
  statt 4 Portionen teilen geht nicht"; "in 3 portionen teilen statt 4".
- **User 2026-12-23** through the session of the eat page ("Ja, dorthin"):
  in the redesigned eat page, "Anders teilen" is the last row of the
  meal's portion list.
- **User 2026-12-23** ("Ja, immer Portion"): the word is "Portion".
- **Mocks** on the canvas "Kochen und Fertig"
  (https://claude.ai/artifact/7ShQM8fZP9z4g6tWaJBaEa): `Durchlauf` and
  `W8` (they win), then `Teilen`.
- **Proposal 2026-12-23, user may object** (the session of package 2 and
  this criteria run): the sheet shows grams (when known), kcal and macros
  per new portion; whole numbers from 1; plans keep their kcal and macros;
  after a split the eat page's amount is 1 portion again; and the
  further points marked on each criterion. (Changed 2026-12-25: the
  redesigned eat page has landed, so the interim place of the row in the
  card "Mahlzeit" is gone; User 2026-12-23, "Ja, dorthin".)
- **Decision of the orchestrator with the session of package 2,
  2026-12-23** (proposal 2026-12-23, user may object): the row shows only
  while every portion of the meal is still there. Once a portion or a part
  of one is gone (eaten or thrown away), it is gone; when the last missing
  amount comes back (its diary entry is deleted), it is there again.

Why only while every portion is there: after eating, a deleted entry could
give back the right food only with a new stored field, which older app
versions would misread, or with a second meal for the rest. A second meal
cannot carry the open plans of other household members, because only
their owner can read or change planned entries. Splitting after eating
needs its own decision by the user.

The example meal, unless a criterion says otherwise: "Hack-Spitzkohl-
Pfanne mit Reis" in the Vorrat, cooked as 4 portions, 1892 g in all, with
1952 kcal, 64 g fat, 208 g carbs and 136 g protein (473 g and 488 kcal,
16 g, 52 g, 34 g per portion). Macros stand in the order fat, carbs,
protein (user 2026-12-23, K83).

### K82 – "Anders teilen" is a row of the meal
Source: user 2026-12-23 ("Ja, dorthin"); mocks `Durchlauf`, `W8`; which
meals have it: proposal 2026-12-23, user may object.
"Anders teilen" is the last row of the meal's portion list, under the rows
for one portion and for everything; their texts are in K111, the row in
K112. It does not stand in the card "Mahlzeit".
Changed 2026-12-25 (the redesigned eat page has landed; User 2026-12-23,
"Ja, dorthin"): retired the row "before its redesign: a row in the card
'Mahlzeit' of the meal's page".
Every way a meal in portions comes into the Vorrat:
| How the meal came into the Vorrat                                    | "Anders teilen"                          |
| -------------------------------------------------------------------- | ---------------------------------------- |
| cooked in the Kochmodus from a recipe, one meal                      | yes                                      |
| cooked in the Kochmodus, two pots, two meals                         | yes, on each meal for itself             |
| free cooking in the Kochmodus                                        | yes                                      |
| a Vorlage put in the pot, then "Gekocht" with its portions           | yes, after "Gekocht"                     |
| foods combined and kept as a meal in the pot, then "Gekocht"         | yes, after "Gekocht"                     |
| any of these, still in the pot (before "Gekocht")                    | no                                       |
| any of these, served in pieces ("6 Stück")                           | no (proposal 2026-12-23)                 |
| any of these, nothing left                                           | no                                       |
| any of these, with open ingredient rows (its nutrition is not known yet) | no; once every row is filled or left out, yes (proposal 2026-12-23, user may object: such a meal cannot be eaten either, and the sheet would show too few kcal) |
And, for every row with "yes", by what is still there (decision
2026-12-23; proposal 2026-12-23, user may object):
| The meal now                                                         | "Anders teilen" |
| -------------------------------------------------------------------- | --------------- |
| all 4 portions there                                                 | yes             |
| 1 portion eaten (from the eat page, "Mahlzeit ins Tagebuch", or an accepted plan) | no  |
| half a portion eaten                                                 | no              |
| 1 portion thrown away ("Wegwerfen", K75)                             | no              |
| 1 portion eaten, then its diary entry deleted, so all 4 are back     | yes             |
| 1 portion eaten by another member of the household                   | no              |
| all 4 there, a plan of 1 portion made (plans take nothing)           | yes             |
| all 4 there, the pot weighed again ("Gewicht ändern")                | yes             |

### K83 – The sheet "Anders teilen" shows each new portion
Source: user 2026-12-16 ("in 3 portionen teilen statt 4"); mocks
`Durchlauf`, `W8` (texts, the first number); proposal 2026-12-23, user may
object (grams, kcal and macros per new portion; whole numbers from 1; the
first number; the button off when nothing changes; only while every
portion is there, K82); the order kcal, fat, carbs, protein: user
2026-12-23 ("Fett, Kohlenhydrate und Eiweiß sollen appweit in der
reihenfolge stehen"), which wins over the mocks, where protein stands
first.
Given: the example meal, all 4 portions there.
When: I tap "Anders teilen".
Then: a sheet opens with "Anders teilen", "4 Portionen sind noch da.", a
close button, the number "3" between "−" and "+" with "Portionen" under
it, "je 631 g · 651 kcal", "21 g Fett", "69 g Kohlenh.", "45 g Eiweiß"
with the numbers in the fixed macro colours, and the button "In 3
Portionen teilen".
Per new portion, with all 4 portions there:
| Meal                      | Number | Line under the number     | Macros (fat, carbs, protein) | Button                       |
| ------------------------- | ------ | ------------------------- | ---------------------------- | ---------------------------- |
| 4 portions, 1892 g        | 3      | je 631 g · 651 kcal       | 21 g, 69 g, 45 g             | "In 3 Portionen teilen"      |
| 4 portions, 1892 g        | 2      | je 946 g · 976 kcal       | 32 g, 104 g, 68 g            | "In 2 Portionen teilen"      |
| 4 portions, 1892 g        | 6      | je 315 g · 325 kcal       | 11 g, 35 g, 23 g             | "In 6 Portionen teilen"      |
| 4 portions, 1892 g        | 1      | je 1.892 g · 1.952 kcal   | 64 g, 208 g, 136 g           | "In 1 Portion teilen"        |
| 4 portions, 1892 g        | 4      | je 473 g · 488 kcal       | 16 g, 52 g, 34 g             | "In 4 Portionen teilen", off |
| 4 portions, no weight known | 3    | je 651 kcal               | 21 g, 69 g, 45 g             | "In 3 Portionen teilen"      |
A meal cooked as 1 portion, 1892 g, 1952 kcal:
| Number | The sheet                                                                 |
| ------ | ------------------------------------------------------------------------- |
| 1 (the first number) | "1 Portion ist noch da."; "je 1.892 g · 1.952 kcal"; "In 1 Portion teilen", off |
| 2      | "je 946 g · 976 kcal", 32 g, 104 g, 68 g (fat, carbs, protein); "In 2 Portionen teilen" |
And: the first number is one less than the portions there, at least 1.
And: the weight is the meal's weight now: after the pot was weighed again
("Gewicht ändern") at 1800 g with all 4 portions there, "3" reads "je
600 g · 651 kcal", and after the split the meal still has 1800 g.
And: "−" is off at 1; the number is always a whole number.
And: grams and kcal are whole numbers in the number format of the locale;
the macros are whole grams.
When: I close the sheet.
Then: nothing changes.

### K84 – Splitting changes the portions of the meal, and the eat page
Source: user 2026-12-16; proposal 2026-12-23, user may object
(afterwards the eat page's amount is 1 portion again).
Given: the example meal, nothing eaten; I chose "3" in "Anders teilen".
When: I tap "In 3 Portionen teilen".
Then: the sheet closes, and the meal shows 3 portions, each 631 g; it
reads as if it had been cooked as 3.
| The eat page afterwards    | Shows                                |
| -------------------------- | ------------------------------------ |
| the amount                 | 1 portion, also when I had typed another amount before |
| one portion                | 631 g and 651 kcal                   |
| all                        | 1.892 g                              |
| eating 1 portion           | a diary entry of 631 g, 651 kcal, 21 g fat, 69 g carbs, 45 g protein; 2 portions left |
And: the rows for one portion and for everything carry the labels of K111
(changed 2026-12-25: the redesigned eat page has landed, User 2026-12-23,
"Ja, dorthin"; retired: "today's eat page keeps its own").
And: the whole food of the meal is the same as before: 1892 g with 1952
kcal; splitting adds and takes nothing.
And: "Anders teilen" is there again right after the split, while all 3
portions are there (K82).
And: another member of the household sees the new portions.
Phone only: the second member's phone.

### K85 – A portion eaten after the split comes back whole when its entry is deleted
Source: decision 2026-12-23 (only while every portion is there, K82);
the shared rule of the Rückbuchung (`CONTEXT.md`); proposal 2026-12-23,
user may object.
Given: I split the example meal from 4 into 3 portions of 631 g, then ate
1 portion (631 g, 651 kcal, 21 g fat, 69 g carbs, 45 g protein).
| Then I                 | Diary                                          | Meal afterwards                                     |
| ---------------------- | ---------------------------------------------- | --------------------------------------------------- |
| do nothing             | the entry says 1 portion, 631 g, 651 kcal       | 2 portions, 1261 g; no "Anders teilen"        |
| delete the entry       | the entry is gone                              | 3 portions and 1892 g again; "Anders teilen" is there again |
And: an entry eaten before a split cannot exist, because the row shows
only while every portion is there; an entry deleted before the split gave
its portion back already.
Must not: a deletion gives back more or less than the portion it took; a
deletion fails because of the split.

### K86 – A plan made before the split keeps its values
Source: proposal 2026-12-23, user may object (plans keep their kcal and
macros; a plan takes the same food it was planned for).
Given: a plan of 1 portion of the example meal for tomorrow (488 kcal),
made by me or by another member of the household; then I split the 4
portions into 3 (plans take nothing, so all 4 were there, K82).
| Then                                       | Expected                                                        |
| ------------------------------------------ | --------------------------------------------------------------- |
| the plan stands in its owner's plan         | "¾ von 3 Portionen", 488 kcal, 16 g fat, 52 g carbs, 34 g protein: the same food as planned, counted in the meal's portions as they are now (as the diary does today for a meal portioned anew) |
| its owner accepts the plan into the diary   | the entry has 488 kcal; the meal loses 473 g, not 631 g, and keeps 1419 g |
| I plan anew after the split                 | "1 von 3 Portionen", 631 g, 651 kcal                             |
(Changed 2026-12-25, coordinator, user may object: "¾/3" and "1/3
Portionen" read "x von y" as K146 says.)
Must not: the plan's kcal change by the split; accepting it takes a whole
new portion.

### K87 – When saving the split fails, nothing changes
Source: proposal 2026-12-23, user may object (as for "Wegwerfen", K77; a
sheet shows its error in the sheet).
Given: the sheet "Anders teilen" with "2" chosen; saving fails (for
example, the server refuses the write).
When: I tap "In 2 Portionen teilen".
Then: the sheet stays open and says in the sheet "Wir konnten das nicht
teilen. Versuch es noch einmal." (proposal 2026-12-23); the meal keeps
its portions.
And: when the meal is gone or used up on another phone while the sheet
is open, K80 holds: the sheet closes with the meal's page, and "Mahlzeit
nicht mehr im Vorrat" shows, exactly as there (proposal 2026-12-23, user
may object).
And: when a portion was eaten on another phone while the sheet was open,
the split is refused, with the error in the sheet, and nothing changes,
as far as this phone already knows of the eating (decision 2026-12-23,
K82; proposal 2026-12-23, user may object).
Must not: a message hidden behind the sheet; the meal half changed.

## Gekocht statt Kombiniert (#321, Paket 2, 2026-12-24)

### K101 – A meal from the cooking mode reads "Gekocht"
Source: phone test 2026-12-24; user 2026-12-24 ("wieso steht da
kombiniert? das ist doch gekocht", then "Ja, so beheben" to "Gekocht · 3
von 3 Portionen" for everything from the cooking mode, also pieces).
The meal remembers that it comes from the cooking mode, also from free
cooking; meals stored before this change keep "Kombiniert" until they are
eaten, with no migration (session decision 2026-12-24, user may object).
Given: meals in the Vorrat, made as the first column says.
| Meal                                                                 | Its row in the Vorrat              |
| -------------------------------------------------------------------- | ---------------------------------- |
| "Hack-Spitzkohl-Pfanne mit Reis", cooked from the recipe in the cooking mode, 3 portions, none eaten | "Gekocht · 3 von 3 Portionen" |
| the same, one portion eaten                                          | "Gekocht · 2 von 3 Portionen"      |
| cooked in the cooking mode, "Ohne Topf", 6 pieces                    | "Gekocht · 6 von 6 Stück"          |
| free cooking in the cooking mode, 2 portions                         | "Gekocht · 2 von 2 Portionen"      |
| two pots, two meals, 2 portions each                                 | each "Gekocht · 2 von 2 Portionen" |
| combined from Vorrat items, not in the cooking mode, 2 portions      | "Kombiniert · 2 von 2 Portionen", as today |
| a meal whose open rows wait or that is still in the pot              | as today ("… fehlt", "Im Topf")     |
| cooked in the cooking mode and stored before this change, 3 portions | "Kombiniert · 3 von 3 Portionen", as before |
And: the diary entry of a portion eaten from a meal cooked in the cooking
mode never says "Kombiniert"; it keeps "Mahlzeiten", as today.
(Changed 2026-12-25, coordinator, user may object: on the diary entry page
of one cooked meal the line under the name reads "Mahlzeit" (K130), never
"Kombiniert". Wherever else the diary shows "Mahlzeiten" stays as it is.)
And: the page of such a meal in the Vorrat never says "Kombiniert".
And: "Anders teilen" (K82) does not change the word: "Gekocht · 3 von 3
Portionen" after splitting 4 into 3.
Must not: "Kombiniert" for a meal from the cooking mode; "Aus Rezept" for
it.

## Essen-Seite: Menge sofort offen, ohne Regler (2026-12-23)

The eat page loses its ruler. A tap on a food opens the amount at once: a
number and a portion list sit directly above the keyboard, with the main
button. The photo moves into the top right corner.
(Changed 2026-12-24: the picture stands left of the name in a head,
section "Kopf, Tabelle und Zutatenliste nach dem Handytest", K115 and
K125–K138. Changed 2026-12-25, user: the head scrolls with the page; only
the top row stays, K128, K150, K151.)

Sources used below:

- **User 2026-12-22**: "raus mit dem balken und die gramm und portion angabe
  soll sofort sich öffnen. also nutzer drückt auf apfel und sofort springt
  die eingabe für gramm/portion auf."
- **User 2026-12-23** = the lines marked ENTSCHIEDEN in the decision notes
  `essen-seite-mocks/entscheidungen.md` (side session notes
  local_1944b9ec…; later lines override earlier ones):
  - photo: "Foto 1, Ecke" (photo flush in the top right corner, name left);
    replaced 2026-12-24 by "wir nehmen kopf 1." (K115);
  - top row: "Heute - snack wandert nach oben links neben x";
  - keyboard: from the search at once; from the Vorrat "ja dort sofort weil
    man meistens essen will"; from the diary "oder doch besser nein, also
    bei nur ansehen wie aus dem tagebuch nicht";
  - cooked meals: "ja genauso" (same input, portion, and grams when weighed);
  - ingredients and actions may lie behind the open keyboard: "Ja, passt so";
  - new portion as drawn, the old link goes: "Ja, so";
  - "Anders teilen" as the last row of a meal's portion list: "Ja, dorthin";
  - bin: "mülleimer auch mit tastatur" (always left of the main button, only
    where it exists today: a Vorrat item and a diary entry);
  - picture: "bildplazierung müssen wir im handytest ansehen später".
- **Summary 2026-12-23** = the session's summary of everything else in the
  notes, confirmed by the user with "sonst passt es" (2026-12-23): the number
  is selected on opening and typing replaces it; the count wheel "0,5 / 1 ×"
  goes; the smallest portion is the start; "Nur noch 97 g da" under too much
  typed, with the main button locked; foods newly picked from the search are
  never limited; the arrow of "Planen" stays; design D (number, portion list
  that opens, main button, docked above the keyboard).
- **Boards** of design D on the canvas "Essen-Seite: Menge sofort offen"
  (`essen-seite-mocks/project`, texts in `gen.py`): F1 (photo in the corner,
  dark, long name), F2 (light), F3 (no photo, icon), G1 (large text), G2
  (large text, light, no photo), G3 (from the diary, keyboard closed), G4
  (more typed than there is), H1–H3 (cooked meal), H4 (food, keyboard
  closed, actions), N1–N4 (adding a portion; their round picture is old and
  does not count). Boards A, B, C, E, Kopf 1–5, F4 and F5 were rejected and
  are not sources. Only what these boards show counts, not every line of
  `gen.py`. The rejected boards `Kopf1-*` to `Kopf5-*` of 2026-12-23 are not
  the head 1 chosen on 2026-12-24 (boards `P1-*`, section "Kopf, Tabelle und
  Zutatenliste nach dem Handytest"). Since 2026-12-24 the corner photo of F1–F3,
  G1–G3 and H1–H4 no longer counts (K115).
- **#940, 2026-12-23** = the agreement with the new search
  (`suche-940/fuer-essen-seite.md`): ways in from the search (S12, S55), the
  saved amount always in g or ml plus the counted portion, start with the
  smallest portion as the plus does.
- **#321, 2026-12-23** = the agreement with the session "Kochen und Fertig":
  it builds the window "Anders teilen", its calculation and its saving; the
  eat page only offers the row; afterwards the amount is 1 portion again.
- **#1062, 2026-12-23** = the phone test finding: oil and milk without a
  package size show "Je 100 g" instead of per 100 ml.
- **Answers 2026-12-23** = the user's answers to the three questions of the
  first draft (end of `entscheidungen.md`):
  - start: "Ja, zuletzt" (the page starts with the amount eaten last; the
    smallest portion only for a food never eaten; search and Vorrat);
  - piece weight: "Ja, dort" (an unknown weight per piece is entered through
    "+ Neue Portion", e.g. "Stück" with 60 g; no field of its own; until
    then the main button shows no kcal);
  - packages: "Ja, in die Liste" ("¼ Packung 125 g", "½ Packung 250 g",
    "Packung 500 g" are rows of the portion list; the counter "Packungen −
    1 +" and the marks go).
- **K82–K87** = the criteria of "Anders teilen" by session #321 on branch
  feat/321-cooking-and-finish (decision with the orchestrator 2026-12-23,
  user may object): the row shows only while every portion is there, not in
  the pot, not for meals served in pieces; and not while a recipe row of the
  meal is open (#321, 2026-12-23). (Changed 2026-12-25: K82–K87 are now
  in this file, section "Anders teilen".)
- **Search criteria** = `lib/features/product_search_hub/CRITERIA.md` on
  this branch (#940): K29 (a row tap opens the page), K52 (while collecting
  the page says "Hinzufügen"), K62 (an amount typed with the food).
- **Input fields 2026-12-23** = the user's choice for input fields app-wide
  ("1, gefüllt", notes `eingabefelder-1021/entscheidungen.md`): filled,
  corners 12, a fine line, green with focus, red with an error; it holds for
  the new eat page too. **Finding 2026-12-24** (the user, in the orchestrator's
  go): in light mode the fill must stand out clearly from the background.
- **Macro order 2026-12-23** (user): fat, carbs and protein stand app-wide in
  that order, after kcal. No criterion of this section lists macros; the
  nutrition table keeps its rows. (Changed 2026-12-24: the head lists them,
  K127.)

Words used below: the **dock** is the block with the number, the portion
list and the buttons; it sits directly above the keyboard, and at the bottom
of the page when the keyboard is closed. The **portion list** is the field
right of the number that opens a list upwards.

Pages in scope: the eat page of a Vorrat item, of a cooked meal from the
Vorrat, of a food from the search (brand, generic food, own pack), and the
KI estimate page. The diary entry page and the plan page in the diary are in
`lib/features/diary/CRITERIA.md`, section "Essen-Seite aus dem Tagebuch"
(AM1–AM5).

Out of scope: the meal editor (changed 2026-12-26: it loses its ruler too,
K149, K158); the rows of a meal I combine on the eat page ("Mit anderem
Lebensmittel kombinieren"), which keep their own field under a tapped row
(changed 2026-12-24: their rows get the look of ingredient list A, K134,
K135; changed 2026-12-26: the ruler under the field goes, K158); "Vorrat aufgefüllt" (changed 2026-12-24: this page, called "In den
Vorrat" there, gets the head, K125); the cooking mode; the
quick entry page; the sheet "Anders teilen" itself (K83–K87, #321).

### K149 – No ruler anywhere in the app; no count wheel, no −/+ rows on the eat page
(Renumbered 2026-12-25 from K101, which master gave to "Gekocht" first.)
Source: User 2026-12-22 ("raus mit dem balken"); User 2026-12-23 ("ja
genauso" for cooked meals); Summary 2026-12-23 (count wheel goes); Answers
2026-12-23 (packages, piece weight); the −/+ portion row: proposal
2026-12-23, user may object.
Given: any page of this section's scope, and the diary pages (diary AM1).
Then: the amount is one number with a portion list beside it (K104, K105).
Changed 2026-12-26 (#1062, user 2026-12-26 „braucht kein lineal mehr. alle
lineale sollen aus dem appcode raus. eine normale anagbe ist der weg.“):
no page of the app shows an amount ruler, also not Kombinieren and the
meal editor ("Gericht bearbeiten"); there the amount is typed in the field
under the row (K158). The rest of this criterion holds for the pages of
this section and the diary pages as before.
Must not: the amount ruler with its marks, on any page; the count wheel "0,5 / 1 ×"; the
row "Portion − 1 +" for a counted portion; the row "Packungen − 1 +" and the
marks "¼" and "½" (they become rows of the list, K105); the field for the
weight of one piece (it is entered through "+ Neue Portion", K108); the link
"+ diese Menge als Portion merken" and the link "+ als Stückgröße merken"
(K108 replaces both).

### K102 – The ways in that open the keyboard at once
Source: per row.
"Opens ready" means: the number has the focus, its whole text is selected,
and the keyboard for numbers is open.

| Way in                                                                  | On opening       | Source                                   |
| ----------------------------------------------------------------------- | ---------------- | ---------------------------------------- |
| search: tap the generic food "Apfel"                                    | opens ready      | User 2026-12-22, User 2026-12-23         |
| search: tap the brand food "Skyr Natur", not in the Vorrat              | opens ready      | User 2026-12-23                          |
| search: tap an own pack or "Zuletzt" with a rest in the Vorrat (S55)    | opens ready      | User 2026-12-23 (Vorrat)                 |
| search while collecting: tap a food that lies in the Vorrat (S12)       | opens ready      | User 2026-12-23 (Vorrat)                 |
| Vorrat: tap the item "Bio Magerquark Natur"                             | opens ready      | User 2026-12-23 (Vorrat)                 |
| Vorrat: tap an item in a receipt group of the Vorrat list               | opens ready      | User 2026-12-23 (Vorrat)                 |
| Vorrat: tap the cooked meal "Chili sin Carne"                           | opens ready      | User 2026-12-23 ("ja genauso")           |
| cookbook: open a cooked meal that lies in the Vorrat                    | opens ready      | User 2026-12-23 ("ja genauso")           |
| diary "Essen" → from the Vorrat → tap "Skyr Natur"                      | opens ready      | User 2026-12-23 (Vorrat)                 |
| diary "Essen" → search → tap a food                                     | opens ready      | User 2026-12-23 (search)                 |
| diary "Essen" → barcode scan → the found product                        | opens ready      | proposal 2026-12-23, user may object     |
| diary "Essen" → KI estimate → the estimate's page                       | opens ready      | proposal 2026-12-23, user may object     |
| a page opened to plan a later day ("Einplanen")                         | opens ready      | proposal 2026-12-23, user may object     |
| Vorrat: tap an item with nothing left                                   | no number, no keyboard; the page as today | proposal 2026-12-23, user may object |
| diary: tap an entry, or a plan                                          | keyboard closed  | User 2026-12-23 (diary AM1)              |

Must not: a page of the "opens ready" rows waits for a tap on the number
before the keyboard opens.
Phone only: that the system keyboard really comes up at once, without a
flicker of the page.

### K103 – Typing replaces the selected number
Source: Summary 2026-12-23 (number selected, typing replaces it); boards
F1, G4 (the selected number).
Given: the page of "Bio Magerquark Natur", eaten 250 g last time, opened
ready, so "250" is selected (K110).

| Number before              | Keys I press   | Number after |
| -------------------------- | -------------- | ------------ |
| "250", selected            | 1, 8, 0        | 180          |
| "250", selected            | delete         | empty        |
| "180", typed, not selected | delete         | 18           |
| "1", selected              | 1, comma, 5    | 1,5          |

The last row needs a page that opens with "1": "Apfel" from the search,
never eaten, opens with 1, "Klein (90 g)" (K110) (session decision
2026-12-24, user may object).

And: the kcal in the head and in the table follow every key (K127).
(Changed 2026-12-24, K139: was "the kcal on the main button follow every
key"; the main button shows no kcal.)
When: I close the keyboard and then tap the number.
Then: the keyboard opens again and the whole number is selected again.
Must not: "250180" or "1801" after typing over a selected number.
(Changed 2026-12-24: while the keyboard is closed the number shows neither
the selection nor the green line, K138.)

### K104 – The dock sits directly above the keyboard
Source: Summary 2026-12-23 (design D: docked above the keyboard); User
2026-12-23 ("Ja, passt so": ingredients and actions may lie behind the
keyboard); boards F1, H1, H3, H4.
Given: the page of "Bio Magerquark Natur" opened ready.
Then: directly above the keyboard stands the dock: the number on the left,
the portion list right of it, and below them the main button "Ins Tagebuch"
without kcal, the bin left of it where the page has one (K113).
(Changed 2026-12-24, K139: was "Ins Tagebuch" with the kcal.)
The text of the main button and whether "Planen" shows come from the way
in; this section changes neither:

| Way in                                                       | Main button     | Source                         |
| ------------------------------------------------------------ | --------------- | ------------------------------ |
| search, nothing collected, tap on a row                      | "Ins Tagebuch"  | search K52                     |
| search, something collected, tap on a row (also after "Mit KI schätzen" and "Selbst eintragen") | "Hinzufügen": only puts the food on the list; no "Planen" | search K52, K29 (user 2026-12-23, F5) |
| search, a page that the plus opens                           | "Hinzufügen"; no "Planen" | search K52           |
| a later day at the top                                       | "Einplanen"     | K39                            |
| Vorrat item or meal from the Vorrat                          | "Ins Tagebuch"  | boards F1, H1                  |
And: the nutrition table and the card "Artikel" (or "Zutaten" and
"Mahlzeit" for a meal) stand in the part above the dock, which scrolls; they
may lie behind the keyboard.
(Changed 2026-12-24: the scrolling part lies between the head and the dock.
Changed 2026-12-25, user, finding 7: the head scrolls too; the scrolling
part lies between the top row and the dock, K128. When the keyboard opens,
the page shows the kcal and the macros above the dock, K150.)
When: I close the keyboard (its done key, system back, or a tap on the page
outside the fields, K124).
Then: the page stays open; the dock moves to the bottom of the page; the
part above shows the table and the cards.
(Changed 2026-12-24: the tap outside the fields is new, user 2026-12-24,
see K124.)
When: I tap the main button while the keyboard is open.
Then: one tap saves and the page closes, as the main button does today;
there is no first tap that only closes the keyboard (proposal 2026-12-23,
user may object).
And: system back with the keyboard open closes only the keyboard; a second
back closes the page (proposal 2026-12-23, user may object, as Android does
it).
Phone only: that the dock lies on the keyboard without a gap, and how it
feels to type.

### K105 – The portion list of a food
Source: boards F1, N1 and G4 (entries, their texts and order, the closed
field "Portion (150 g)"); User 2026-12-23 ("Ja, so": "+ Neue Portion" last);
Answers 2026-12-23 (package rows, piece weight); the rows and lines marked
"proposal": proposal 2026-12-23, user may object.
The list opens upwards from the field and lists, from the top: "Gramm",
the portions from the smallest to the largest as "<Name> <Menge>", then
"Zuletzt <Menge>", then "Alles <Menge>", then "+ Neue Portion". The closed
field reads "Gramm" or "<Name> (<Menge>)", e.g. "Klein (90 g)".
(Changed 2026-12-24, K140, session proposal, user may object: the rows read
"<Name> (<Menge>)", "Zuletzt (<Menge>)", "Alles (<Menge>)"; the tables here
and in K106, K107, K111 keep the old text, read them with brackets.)
Package rows ("¼ Packung", "½ Packung", "Packung") stand among the portions,
sorted by their amount like every portion (proposal). A portion or package
row that is more than is left is left out, as on board G4 (proposal). A
package row with the same amount as a portion or as "Alles" is left out;
the portion and "Alles" stay (proposal). A package row with the same amount
as "Zuletzt" stays: "Zuletzt" changes with every meal, and the rows must not
come and go with it (session decision 2026-12-24, user may object). Package
rows exist only where the pack size is known. Board N1 draws no package
rows; it is older than the Answers 2026-12-23, which win (session decision
2026-12-24, user may object).

| Food                                                                        | List from the top                                                          | Source   |
| --------------------------------------------------------------------------- | -------------------------------------------------------------------------- | -------- |
| Vorrat "Bio Magerquark Natur", pack 500 g, 320 g left, "Portion" 150 g, last time 250 g | Gramm · ¼ Packung 125 g · Portion 150 g · ½ Packung 250 g · Zuletzt 250 g · Alles 320 g · + Neue Portion; no "Packung 500 g" (more than is left) | N1; package rows: session decision 2026-12-24 |
| search "Apfel", Klein 90 g, Mittel 125 g, Groß 165 g, never eaten           | Gramm · Klein 90 g · Mittel 125 g · Groß 165 g · + Neue Portion            | F3       |
| Vorrat "Skyr Natur", 97 g left, no pack size known, "Portion" 150 g, last time 50 g | Gramm · Zuletzt 50 g · Alles 97 g · + Neue Portion; the 150 g portion is left out, it is more than is left | G4 |
| Vorrat "Milch", 1000 ml pack, 600 ml left, last time 200 ml                 | Milliliter · ¼ Packung 250 ml · ½ Packung 500 ml · Zuletzt 200 ml · Alles 600 ml · + Neue Portion; no "Packung 1000 ml" (more than is left) | proposal; package rows: session decision 2026-12-24 |
| Vorrat "Eier", 10 Stück, no pack size known, weight per piece 60 g known    | Gramm · Stück 60 g · Alles 10 Stück · + Neue Portion                       | proposal |
| Vorrat "Eier", 10 Stück, no pack size known, no weight per piece known      | Stück · Alles 10 Stück · + Neue Portion; no "Gramm"; the head has no kcal strip, the picture takes its room (K127) | Answers 2026-12-23; list: proposal |
| Vorrat "Skyr Natur", packs of 500 g, 1000 g left, "Portion" 150 g, never eaten | Gramm · ¼ Packung 125 g · Portion 150 g · ½ Packung 250 g · Packung 500 g · Alles 1000 g · + Neue Portion | Answers 2026-12-23; order: proposal |
| Vorrat "Skyr Natur", one pack of 500 g, 500 g left, never eaten             | Gramm · ¼ Packung 125 g · ½ Packung 250 g · Alles 500 g · + Neue Portion; no "Packung 500 g" (same as "Alles") | proposal |
| Vorrat "Skyr Natur", one pack of 500 g, 200 g left, never eaten             | Gramm · ¼ Packung 125 g · Alles 200 g · + Neue Portion; "½ Packung" and "Packung" are more than is left | proposal |

"Zuletzt" shows only when the page remembers a last amount (K110); "Alles" only on a page
from the Vorrat (proposal 2026-12-23, user may object).

A KI estimate has no pack (changed 2026-12-25, second phone test, finding
15: "Butterbrot" offered "¼ Packung (15 g)", "½ Packung (30 g)", "Packung
(60 g)", shot l2-163; orchestrator 2026-12-25; the rows with own portions
and with "Alles": session proposal 2026-12-25, user may object, as K105 and
diary AM2): the weight of an estimate is no pack size, so its list has no
package rows.

| KI estimate                                                     | List from the top                                              |
| --------------------------------------------------------------- | -------------------------------------------------------------- |
| "Butterbrot", 60 g, from the search, never eaten                | Gramm · + Neue Portion; no "¼ Packung", "½ Packung", "Packung" |
| "Butterbrot", 60 g, from the search, eaten 50 g last time       | Gramm · Zuletzt (50 g) · + Neue Portion; no package rows       |
| "Butterbrot", 60 g, with my own portion "Scheibe (30 g)"        | Gramm · Scheibe (30 g) · + Neue Portion; no package rows       |
| an estimate kept in the Vorrat, 60 g left                       | Gramm · Alles (60 g) · + Neue Portion, with "Zuletzt" and own portions as above; no package rows |

Must not: a package row on the page of a KI estimate (search, Vorrat, or
the diary entry of one, diary AM2).
When: on "Eier" without a weight I save 2 without entering one.
Then: the diary gets "2 Stück Eier" without kcal, and the Vorrat loses 2
Stück, as an egg without a weight is eaten today (proposal 2026-12-23, user
may object).
And: "Eier" without a weight cannot join a combined meal ("Mit anderem
Lebensmittel kombinieren"); the existing snack bar says so (session
decision 2026-12-24, user may object).
And: a stock of whole pieces takes a started piece as a whole one, on the
eat page and when a plan is eaten: 1,2 Stück takes 2 Stück from the stock
(session decision 2026-12-24, user may object).

### K106 – Picking from the portion list
Source: boards N1, N4 and board D (a picked portion starts at 1, "Gramm"
keeps the amount); proposal 2026-12-23 for "Zuletzt" and "Alles", user may
object.

| Before                          | I pick           | Number after | Field after       |
| ------------------------------- | ---------------- | ------------ | ----------------- |
| "Gramm", 250                    | "Portion 150 g"  | 1            | "Portion (150 g)" |
| "Portion (150 g)", 2            | "Gramm"          | 300          | "Gramm"           |
| "Klein (90 g)", 3               | "Mittel 125 g"   | 1            | "Mittel (125 g)"  |
| "Portion (150 g)", 1            | "Zuletzt 250 g"  | 250          | "Gramm"           |
| "Gramm", 80                     | "Alles 320 g"    | 320          | "Gramm"           |
| "Gramm", 80 (Skyr, packs of 500 g) | "Packung 500 g" | 1          | "Packung (500 g)" |
| "Packung (500 g)", 1            | "¼ Packung 125 g" | 1           | "¼ Packung (125 g)" |
| "Packung (500 g)", 2            | "Gramm"          | 1000         | "Gramm"           |

A package row counts like a portion: "Packung (500 g)" with 2 gives 1000 g,
"¼ Packung (125 g)" with 3 gives 375 g (Answers 2026-12-23; proposal
2026-12-23, user may object).

And: after every pick the list closes, the keyboard is open and the whole
number is selected (K103).

### K107 – Number and portion decide what lands in the diary
Source: #940, 2026-12-23 (the saved amount always in g or ml, plus the
counted portion); Summary 2026-12-23; no red text: proposal 2026-12-23,
user may object.
Given: "Apfel" from the search, 58 kcal per 100 g, today, Snack.

| Field          | Number      | Main button               | kcal in the head (K127) | Saved entry                    |
| -------------- | ----------- | ------------------------- | ----------------------- | ------------------------------ |
| "Klein (90 g)" | 1           | "Ins Tagebuch"            | "52 kcal"               | 90 g, counted as 1× "Klein"    |
| "Klein (90 g)" | 2           | "Ins Tagebuch"            | "104 kcal"              | 180 g, counted as 2× "Klein"   |
| "Klein (90 g)" | 1,5         | "Ins Tagebuch"            | "78 kcal"               | 135 g, counted as 1,5× "Klein" |
| "Gramm"        | 250         | "Ins Tagebuch"            | "145 kcal"              | 250 g, no counted portion      |
| "Gramm"        | empty, or 0 | "Ins Tagebuch", cannot be tapped | as the table's Brennwert row; no strip where it has no value (K127) | nothing                        |

(Changed 2026-12-24, K139: the kcal moved from the main button to the head.)

And: the diary row of the "2" entry shows "2×", as diary L8 says.
And: an entry from the Vorrat takes the same grams from the stock.
Must not: a red error text under an empty number; the grey button is
enough.
And: the arrow beside "Planen" (K29) is locked too while the amount is not
valid (session decision 2026-12-24, user may object).

### K108 – "+ Neue Portion" opens the new portion in the dock
Source: User 2026-12-23 ("Ja, so"; "die zahl ist plötzlich rechts": the
amount stands left, the name right); boards N1–N4; the lines marked
"proposal": proposal 2026-12-23, user may object.
Given: the page of "Bio Magerquark Natur" from the Vorrat, "Gramm", 250
typed.
When: I open the portion list and tap "+ Neue Portion".
Then: the dock shows "Neue Portion" with "Abbrechen" on the right; below it
the field "Menge" on the left with "250" and "g", the field "Name" on the
right, empty, with "z. B. Scheibe", and the button "Speichern". The name has
the focus with the keyboard for letters.

| Before "+ Neue Portion"     | "Menge" starts with |
| --------------------------- | ------------------- |
| "Gramm", 250 typed          | 250                 |
| "Portion (150 g)", 1        | empty               |

| Name       | Menge | "Speichern"      |
| ---------- | ----- | ---------------- |
| empty      | 250   | cannot be tapped |
| "Schüssel" | empty | cannot be tapped |
| "Schüssel" | 0     | cannot be tapped |
| "Schüssel" | 250   | can be tapped    |

When: I tap "Menge".
Then: the keyboard for numbers serves it, and the whole number in "Menge"
is selected, as the main number is (K103); typing replaces it.
(Changed 2026-12-24: phone test #1062 2026-12-24, finding 34, the new
number landed in the middle of the old one; the selection follows K103,
proposal 2026-12-24, user may object.)

| "Menge" before I tap it | Keys I press | "Menge" after |
| ----------------------- | ------------ | ------------- |
| "250"                   | 3, 0, 0      | 300           |
| "250"                   | delete       | empty         |
| empty                   | 1, 5         | 15            |

Must not: "250300" or "300250" after typing into a tapped "Menge".
When: I type "Schüssel" and tap "Speichern".
Then: the dock shows the number and the portion list again; the field reads
"Schüssel (250 g)", the number "1" is selected, and the list holds
"Schüssel 250 g" among the portions.
And: when I open the page of the same food again later, "Schüssel 250 g" is
still in its list.
When: instead I tap "Abbrechen".
Then: the dock is as before, "Gramm", 250; nothing is saved.
A food in ml shows "ml" after "Menge" (proposal).

A food counted in pieces whose weight is not known gets it here (Answers
2026-12-23, "Ja, dort"):
Given: "Eier" in the Vorrat, 10 Stück, no weight per piece; the field reads
"Stück", 2 typed; the head has no kcal strip, the picture takes its room
(K127).
When: I tap "+ Neue Portion", type the name "Stück" and the Menge 60, and
tap "Speichern".
Then: the field reads "Stück (60 g)", the number "1" is selected, and the
head and the table show the kcal of 60 g; "Gramm" is now in the list (K105).
(Changed 2026-12-24, K139: these kcal stood on the main button before.)
And: the next time the page of "Eier" opens, "Stück 60 g" is in the list.

What a named portion is (session decision 2026-12-24, user may object):
- it is saved at "Speichern", also when I then leave the page without
  eating;
- it belongs to the food (same name and brand), not to one pack: a new
  pack of "Bio Magerquark Natur" lists "Schüssel 250 g" too;
- a food can have several; they stay when I later eat other amounts;
- only I see them, not the others of my household; their names are never
  shared with other users, and names shared earlier are not shown. Only a
  weight the food itself knows (its own piece weight, a counted portion of
  a plain food) is shared, without a name (session decision 2026-12-24,
  user may object);
- the same name again replaces the older one: "Schüssel" with 300 after
  "Schüssel" with 250 leaves one row "Schüssel 300 g".
When: saving the portion fails.
Then: the dock stays on "Neue Portion" with my name and Menge, and an
error line shows in the dock.

A stock of pieces and an own portion of several pieces (code review
2026-12-24, correction): a portion takes as many pieces as it weighs.
Given: Vorrat "Eier", 10 Stück, 60 g each, my own portion "Zwei Eier" of
120 g.

| I enter                              | Diary  | Vorrat after                |
| ------------------------------------ | ------ | --------------------------- |
| 1× "Zwei Eier (120 g)"               | 120 g  | 8 Stück                     |
| 120 "Gramm"                          | 120 g  | 8 Stück, the same           |
| 1× "Stück (60 g)", the item's own piece weight | 60 g | 9 Stück                |
| Vorrat "Ei", a plain food, 10 Stück, counted sizes "Klein (45 g)" and "Groß (65 g)": 1× "Groß (65 g)" | 65 g | 9 Stück (each counted size is one piece) |

And: with 1 egg left, the row "Zwei Eier (120 g)" is not offered (K105: a
portion more than is left is left out); an entered 1× "Zwei Eier" is too
much: "Nur noch 1 Stück da", the main button locked (K109).
Must not: 1× "Zwei Eier" takes only one egg.

### K109 – More typed than there is: "Nur noch 97 g da"
Source: board G4; Summary 2026-12-23 ("Nur noch 97 g da", main button
locked; foods newly picked from the search are never limited); #940,
2026-12-23 (ways in S12, S55); the rows marked "proposal": proposal
2026-12-23, user may object.
Given: "Skyr Natur" with 97 g in the Vorrat.
When: I type 1000.
Then: directly above the number in the dock stands "Nur noch 97 g da", and
the main button cannot be tapped.
When: I type 90 instead.
Then: the line is gone and the main button can be tapped.

| Way in                                                         | Typed              | Line                      | Main button      | Source   |
| -------------------------------------------------------------- | ------------------ | ------------------------- | ---------------- | -------- |
| Vorrat: "Skyr Natur", 97 g left                                | 1000 g             | "Nur noch 97 g da"        | cannot be tapped | G4       |
| search: own pack "Skyr Natur" with 97 g left (S55)             | 1000 g             | "Nur noch 97 g da"        | cannot be tapped | #940     |
| search while collecting: "Skyr Natur" lies in the Vorrat (S12) | 1000 g             | "Nur noch 97 g da"        | cannot be tapped | #940     |
| search: brand "Skyr Natur", not in the Vorrat                  | 1000 g             | none                      | can be tapped    | Summary  |
| search: generic "Apfel"                                        | 5, "Klein (90 g)"  | none                      | can be tapped    | Summary  |
| Vorrat meal "Chili sin Carne", 1140 g left, "Gramm"            | 1200 g             | "Nur noch 1140 g da"      | cannot be tapped | H2       |
| Vorrat meal "Chili sin Carne", 3 portions left, "Portion"      | 4                  | "Nur noch 3 Portionen da" | cannot be tapped | proposal |
| Vorrat "Milch", 600 ml left                                    | 800 ml             | "Nur noch 600 ml da"      | cannot be tapped | proposal |
| Vorrat "Eier", 3 Stück left                                    | 4                  | "Nur noch 3 Stück da"     | cannot be tapped | proposal |
| diary entry "Skyr Natur" 50 g with Vorrat-Abzug, 47 g still in the Vorrat | 200 g   | "Nur noch 97 g da" (what the entry holds plus what is left) | cannot be tapped | proposal |
| diary entry "Banane" 130 g, eaten straight from the search, never in the Vorrat | 500 g | none: such food is never limited | can be tapped | diary AM6 (2026-12-24) |

The row with "Portion" differs from board H2, which names grams also while
"Portion" is picked: the line names the unit of the field (proposal).
The line has no full stop, on purpose: it is a short hint above the number.
The texts under the field of K74 are their own and keep theirs (session
decision 2026-12-24, user may object).
Not covered: whether "Planen" may plan more than is left; K37 holds for
several days.

### K110 – The amount a page starts with
Source: per row. Rule for a food (Answers 2026-12-23, "Ja, zuletzt"): the
page starts with the amount I ate last time; the smallest portion only when
I never ate the food. This holds from the search and from the Vorrat. A
cooked meal starts with 1 portion (H1). An amount typed with the food in the
search ("200g apfel") comes first: the page starts with it (search K62).
Changed for the search (2026-12-23): no search criterion fixes the start of
the page; the search starts its page today with the smallest portion
(agreement #940, 2026-12-23, and its note H1 in `suche-940/handytest-940.md`).
For the page this changes to the rule above. The plus is not changed: it
still takes the smallest portion (search K23, user U3), so plus and page may
show different amounts for a food eaten before; #940 puts that to the user
after its phone test.
What "last time" is (session decision 2026-12-24, user may object): the
amount I last ate of the food, whichever way it was saved as eaten, with the
portion I counted, remembered per food (same name and brand) and for me
only. A food collected with the search's plus and then saved into the diary
counts too, with the amount and portion the list saved. A plan ("Einplanen",
"Planen") does not count when it is saved, only when it is eaten ("Wie
geplant gegessen"). Changing or deleting the diary entry later does not
change it. Not covered: a food saved as eaten through a several-food way
(a combined meal). A food eaten in pieces
without a known weight is not remembered; its page starts with 1 "Stück".
The same "last time" fills "Zuletzt" in the list (K105).

| Page                                                                       | Opens with                | Source                                   |
| -------------------------------------------------------------------------- | ------------------------- | ---------------------------------------- |
| search: generic "Apfel", Klein 90 g, Mittel 125 g, Groß 165 g, never eaten | 1, "Klein (90 g)"         | Answers 2026-12-23; #940 (as the plus)   |
| search: brand food with "Portion" 30 g, never eaten                        | 1, "Portion (30 g)"       | Answers 2026-12-23                       |
| Vorrat "Bio Magerquark Natur", "Portion" 150 g, eaten 250 g last time      | 250, "Gramm"              | Answers 2026-12-23; F1, H4, N1           |
| search: brand "Skyr Natur", not in the Vorrat, eaten 200 g last time       | 200, "Gramm"              | Answers 2026-12-23                       |
| search: "200g apfel" typed, tap on the row "Apfel", eaten 90 g last time   | 200, "Gramm"              | search K62                               |
| search: "Apfel", eaten as 2× "Klein" last time                             | 2, "Klein (90 g)"         | proposal 2026-12-23, user may object     |
| search: "Apfel", eaten as 2× "Klein" last time, "Klein" deleted since      | 180, "Gramm"              | proposal 2026-12-23, user may object     |
| Vorrat "Skyr Natur", 97 g left, eaten 150 g last time                      | 97, "Gramm" (all that is left) | proposal 2026-12-23, user may object |
| Vorrat "Skyr Natur", packs of 500 g, eaten 1 × "Packung" last time, 300 g left | 300, "Gramm"          | proposal 2026-12-23, user may object     |
| Vorrat meal "Chili sin Carne", 3 portions left                             | 1, "Portion (380 g)"      | H1                                       |
| Vorrat meal with only 0,5 portions left                                    | 0,5, "Portion (…)"        | proposal 2026-12-23, user may object     |
| a food with neither a portion nor a last amount, e.g. "Mehl" in g          | 1, "Gramm" (the smallest amount, as the page starts today) | proposal 2026-12-23, user may object |
| Vorrat "Eier", no weight per piece, never eaten                            | 1, "Stück"                | proposal 2026-12-23, user may object     |

And: a start capped to what is left shows no "Nur noch …" line (K109),
because it is not more than is left.
And (2026-12-24): the page shows this start amount from its first frame
and does not change it by itself (K122); without a connection it starts the
same way (K123).

### K111 – A cooked meal: number and portion list
Source: User 2026-12-23 ("ja genauso": portion, and grams when weighed);
boards H1–H3 (the list, "Anders teilen" last, no bin, no "+ Neue
Portion"); the rows and lines marked "proposal": proposal 2026-12-23, user
may object.
Given: "Chili sin Carne" in the Vorrat, cooked and weighed as 3 portions of
380 g (1140 g), all 3 still there, 121 kcal per 100 g.
Then: it opens ready with "1" and the field "Portion (380 g)"; the main
button reads "Ins Tagebuch" without kcal, and the head shows "460 kcal"
(K127). (Changed 2026-12-24, K139: the 460 kcal stood on the main button.)
Whether "Anders teilen" is in the list follows K82 (only while every
portion is there; not in the pot; not for a meal served in pieces; not while
a recipe row is open).
(Changed 2026-12-25: "Anders teilen" has landed on this branch; the rows
with it are tested too. Retired: "Not to be tested yet …".)

| Meal                                                  | Closed field      | List from the top                                       | Source   |
| ----------------------------------------------------- | ----------------- | ------------------------------------------------------- | -------- |
| "Chili sin Carne", weighed, all 3 portions there      | "Portion (380 g)" | Gramm · Portion 380 g · Alles 1140 g · Anders teilen    | H2; K82  |
| "Chili sin Carne", weighed, 1 of 3 portions eaten     | "Portion (380 g)" | Gramm · Portion 380 g · Alles 760 g                     | K82      |
| "Linsensuppe", never weighed, all 4 portions there    | "Portion"         | Portion · Alles 4 Portionen · Anders teilen; no "Gramm" | User 2026-12-23; K82; texts: proposal |
| "Pizza", served in 8 pieces                           | "Stück"           | Stück · Alles 8 Stück; no "Anders teilen"               | K82; texts: proposal |
| a meal still in the pot ("Im Topf")                   | "Topf"            | Topf; no "Gramm", no "Anders teilen"                    | K82; texts: proposal |
| "Linsensuppe", all 4 portions there, 1 recipe row open ("1 Zeile offen") | "Portion" | Portion · Alles 4 Portionen; no "Anders teilen" | #321, 2026-12-23 |
| a meal with a pot weight to weigh against             | as above          | "Rest" in place of "Alles"; picked, the note "Rest nimmt alles, was im Topf ist. So stimmt die Summe auch ohne Waage." shows | proposal |

| Field             | Number | kcal in the head (K127; on the main button before 2026-12-24) | Saved             |
| ----------------- | ------ | ----------- | ----------------- |
| "Portion (380 g)" | 1      | 460 kcal    | 1 portion, 380 g  |
| "Portion (380 g)" | 2      | 920 kcal    | 2 portions, 760 g |
| "Gramm"           | 500    | 605 kcal    | 500 g             |

And: a meal with open recipe rows keeps its note "Ein Plan zählt erst, wenn
alle Zeilen gefüllt sind. Bis dahin ist er eine Erinnerung ohne kcal." in
the dock, directly above the number, so it shows with the keyboard open
(proposal).
And: the cards "Zutaten" and "Mahlzeit" (Bearbeiten, Als Rezept speichern,
Gewicht ändern, Auflösen, Wegwerfen) stand under the table and may lie
behind the keyboard (H3).
Must not: "+ Neue Portion" in a meal's list; a bin in the dock of a meal;
package rows in a meal's list, as a cooked meal has no pack size (session
decision 2026-12-24, user may object).
A meal whose pot must be weighed today: the field for the pot weight stands
directly above the number in the dock and has the keyboard first; after it,
the number gets it. A meal that need not be weighed today opens ready with
the number (proposal).
(Changed 2026-12-25, second phone test, finding 8: the keyboard closed by
itself while I typed the pot weight; session proposal 2026-12-25, user may
object:) the number gets the keyboard only when I press the keyboard's
next or done key in the pot field, or tap the number. While I type the
pot weight, the keyboard stays open and stays with the pot field, also
when the weight becomes valid and also after the error line of K142 showed
(K142).
While I type the pot weight, the portions I entered stay: 4 portions, empty
pot 155 g, typing 1640 gives "Portion (371 g)" (session decision 2026-12-24,
user may object).

### K112 – "Anders teilen" is the last row of a cooked meal's list
Source: User 2026-12-23 ("Ja, dorthin"); #321, 2026-12-23; K82–K84.
(Changed 2026-12-25: #321 has landed on this branch; retired the hold
"Built when #321 is on this branch … Write no test …".)
Given: "Chili sin Carne" from the Vorrat, all 3 portions there, field
"Portion (380 g)", 2 typed.
When: I open the portion list.
Then: its last row is "Anders teilen", under "Alles 1140 g".
When: I tap it.
Then: the sheet "Anders teilen" opens (K83).
When: I split into 2 portions there (K84).
Then: the eat page shows the number "1", selected, with "Portion (570 g)"
in the field, also though I had typed 2 before; the list reads Gramm ·
Portion 570 g · Alles 1140 g · Anders teilen.
When: I close the sheet without splitting.
Then: the eat page stays as it was, "Portion (380 g)", 2 (K83: nothing
changes).
Which meals have the row: K82. The sheet, its numbers and its saving:
K83–K87, not repeated here.
Must not: the row "Anders teilen" in the card "Mahlzeit".

### K113 – The bin stands left of the main button, also with the keyboard open
Source: User 2026-12-23 ("mülleimer auch mit tastatur": only where it
exists today, a Vorrat item and a diary entry); boards F1, G3, G4; K70.

| Page                                            | Bin in the dock                                    |
| ----------------------------------------------- | -------------------------------------------------- |
| Vorrat item "Skyr Natur", opened in the Vorrat  | yes, "Aussortieren" (K70)                          |
| diary entry                                     | yes (diary AM3)                                    |
| food from the search, not in the Vorrat         | no                                                 |
| search: own pack with a rest (S55)              | no                                                 |
| search while collecting, a food in the Vorrat (S12) | no                                             |
| cooked meal from the Vorrat                     | no; "Wegwerfen" stays in the card "Mahlzeit" (K75) |
| plan in the diary                               | yes, "Aus Plan entfernen" (diary GP21, User 2026-12-31; before: no) |

Given: "Skyr Natur" opened ready, the keyboard open.
Then: the bin stands left of "Ins Tagebuch" in the dock.
When: I tap it.
Then: the keyboard closes and the amount of K70 opens at once.

### K114 – The other buttons of the bottom row move into the dock
Source: proposal 2026-12-23, user may object (the bin decision of User
2026-12-23, applied to the rest of the row).
The buttons and lines of the bottom row stand in the dock, with the
keyboard open and closed, in this order from the left: bin (K113), the icon
"In den Vorrat", "Noch etwas" (only where search K52 offers it), the main
button. (Changed 2026-12-25, coordinator, user may object: "Noch etwas"
added, as search K52 places it.)

| Page                                                          | In the dock besides number, list and main button          |
| ------------------------------------------------------------- | --------------------------------------------------------- |
| a food from the search that offers "In den Vorrat" (#940)     | the icon "In den Vorrat" left of the main button          |
| a plan in the diary for a later day, e.g. 26 December         | the grey line "Geht erst am 26. Dez." above the locked main button "Wie geplant gegessen" |
| Vorrat item "Skyr Natur"                                      | the bin only (K113)                                       |

The line over a plan for a later day (changed 2026-12-25, second phone
test, finding 14, user: "wa heißt ab dem geplanten tag"; the words: session
proposal 2026-12-25, user may object; always the date, never "morgen":
coordinator brief 2026-12-25): it names the plan's date in the short form
the day control of the diary shows (day and short month).
Retired 2026-12-25: "Ab dem geplanten Tag" (English "From the planned day
on").

| Plan's date, seen on 25 December | German                  | English                  |
| -------------------------------- | ----------------------- | ------------------------ |
| 26 December (tomorrow)           | "Geht erst am 26. Dez." | "Possible from Dec 26"   |
| 2 January                        | "Geht erst am 2. Jan."  | "Possible from Jan 2"    |

Must not: "Geht erst morgen", a weekday alone, or "Ab dem geplanten Tag".

### K115 – The top: X, day and meal, "Planen"; the picture left of the name
Source: User 2026-12-23 ("Heute - snack wandert nach oben links neben x";
"bildplazierung müssen wir im handytest ansehen später"); User 2026-12-24
("wir nehmen kopf 1.", replaces "Foto 1, Ecke" of 2026-12-23); boards
P1-foto, P1-icon, P1-lang, S-zu (sizes in `gen3.py`); the arrow: Summary
2026-12-23, K29 (the boards leave it out only to stay simple).
Changed 2026-12-24: the photo no longer sits in the top right corner and
"Planen" no longer lies over it. Retired lines: "the product photo, square,
sits flush in the top right corner …; 'Planen' lies over it"; "Must not: the
photo in a box beside the name". The rest of this head on all pages: K125.
Given: "Bio Magerquark Natur" by "Milbona" with a product photo, 320 g in
the Vorrat.
Then: the top row reads, from the left: the close button, "Heute" above
"Snack" as plain text, free space, "Ändern", "Planen" with its arrow (K29)
(changed 2026-12-29, user, K174: was the pill "Heute · Snack"). The meal
follows the time of day; "Snack" is only the example (session decision
2026-12-24, user may object).
And: under the top row, on the left, the picture: square, 112 dp, corners
rounded 16; right of it, 14 dp away, the name large, in full (K58); under
the name one small line "Milbona · 320 g im Vorrat" (K130).
And: picture and name lie wholly below the top row; "Planen" and the pill
touch neither.

| What the food has                           | The picture                                     |
| ------------------------------------------- | ----------------------------------------------- |
| a product photo                             | the photo, filling the square                   |
| no photo, a drawn icon (#967)               | the icon on a tile (board P1-icon)              |
| neither                                     | its first letter on a tile (board P1-lang)      |
| a cooked meal or several foods without a photo of their own | the pictures of its foods together (K133) |

Must not: the picture flush in the top right corner; "Planen" over the
picture; the pill at the right end.
Phone only: real product photos in the 112 square (tall, wide, on white),
icon and letter without a photo, light and dark, large text.

### K116 – Large text and a narrow phone
Source: User 2026-12-17 ("A: ganz zeigen"); boards G1, G2; proposal
2026-12-23, user may object, for the dock.
Given: a phone 360 wide and the usual width; text size 1.0, 1.3 and 2.0;
"Bio Magerquark Natur", field "Portion (150 g)"; and a portion with a long
name, "Brotscheibe groß (40 g)".
Then: the name shows every word (K58); the pill its whole text (K59); the
number its whole value; the portion field its whole text, wrapping between
words when it must; the main button its text; nothing overflows.
(Changed 2026-12-24, K139: was "its text and kcal"; the button has no kcal.)
And: a word of the name is never split; a long word makes the name smaller
or moves it below the photo (session decision 2026-12-24, user may object).
Changed 2026-12-24 (head 1): a word too long for the space right of
the picture makes the name smaller; the name never moves below the picture.
Retired: "or moves it below the photo". (Changed 2026-12-25: K129, named
here before, is retired; the rule stays.)
And: the dock with the number, the portion list and the main button stays
fully visible above the open keyboard.
Phone only: whether the dock still leaves enough of the page visible at
text size 2.0.

### K117 – A drink from the search without a package size reads "Je 100 ml"
Source: #1062, 2026-12-23 (finding: oil and milk without a package size
show "Je 100 g"); the field "Milliliter": proposal 2026-12-23, user may
object.
This criterion stands on its own; it may move to #967, which owns the step
where the unit is lost. Checked 2026-12-24 on this branch: the search knows
"per 100 ml" for its rows, but a plain tap on the row still loses it on the
way to the page. Only an amount typed with "ml" (search K62, "milch 400ml")
carries the unit to the page today; that row is existing behaviour to keep.
Given: the search finds "Vollmilch" with values per 100 ml and no package
size.
When: I tap it.
Then: the nutrition table's column reads "Je 100 ml", the field reads
"Milliliter", and the number counts ml.
Must not: "Je 100 g" for this food.

| Food from the search                          | Column       | Field        |
| --------------------------------------------- | ------------ | ------------ |
| "Vollmilch", per 100 ml, no package size      | "Je 100 ml"  | "Milliliter" |
| "Rapsöl", per 100 ml, no package size         | "Je 100 ml"  | "Milliliter" |
| "Haferflocken", per 100 g, no package size    | "Je 100 g"   | "Gramm"      |
| "milch 400ml" typed, tap on the row "Vollmilch", per 100 ml, no package size | "Je 100 ml", number 400 | "Milliliter" (existing; search K62) |

### K118 – Missing values and the inedible share stay above the dock
Source: User 2026-12-23 ("Ja, passt so": content may lie behind the
keyboard); board H4 (card "Artikel": Nicht essbaren Anteil abziehen, Mit
anderem Lebensmittel kombinieren, Zur Einkaufsliste hinzufügen, Bearbeiten,
Produkt ersetzen); proposal 2026-12-23, user may object, for the rest.
Then: the line about missing values of a product and the card "Artikel"
stand in the part above the dock and may lie behind the keyboard.
When: I tap "Nicht essbaren Anteil abziehen" and then its field.
Then: the keyboard serves that field; the number in the dock keeps its
value.
And: a food without kcal shows the main button without kcal, as every head
page does now (K139); its head shows what K127 says for missing values.

### K119 (Look): The number and the fields of "Neue Portion" are filled fields
Source: Input fields 2026-12-23 (user: "1, gefüllt": filled, corners 12, a
fine line, green with focus, red with an error); Finding 2026-12-24 (in
light mode the fill must stand out clearly from the background); the
colours and the contrast limits: proposal 2026-12-24, user may object.
Applies to: the number in the dock (K104) and the fields "Menge" and "Name"
of "Neue Portion" (K108), in light and dark mode.
Colours named here are those of the app's food label colours (light /
dark).

| State                       | Field                                                               |
| --------------------------- | ------------------------------------------------------------------- |
| no focus                    | filled; corners 12; a 1 dp line in "rule" (#C4C4BF / #393A3A)        |
| focus                       | filled; corners 12; a 2 dp line in the green "accentText" (#4F6A00) in light, "accent" (#C7F23A) in dark |
| with an error               | filled; corners 12; the line in the app's error colour              |

The fill against the dock behind it:

| Mode  | Dock ("card")  | Fill must have a contrast against the dock of | e.g.                                              |
| ----- | -------------- | --------------------------------------------- | ------------------------------------------------- |
| light | #FAFAF8        | at least 1,3 : 1                              | "track" #D6D6D1 passes (1,4 : 1); "tile" white #FFFFFF (1,05 : 1) and "paper" #EBEBE8 (1,14 : 1) do not |
| dark  | #1B1C1C        | at least 1,15 : 1                             | "tile" #2A2B2B passes (1,2 : 1)                   |

Must not: a field drawn only as a line under the text; a white fill on the
light dock; a fill in the dock's own colour.
And: the selected number (K103) stays readable on the fill.
(Changed 2026-12-24, finding 7: the number shows "focus" only while the
keyboard is open for it; with the keyboard closed it shows "no focus",
K138.)
Phone only: whether the fill reads clearly on the phone in light mode.

### K120 (Look): The unit of a new portion stands on the line of the number
Source: the orchestrator's finding in the re-test of the search, 2026-12-24
(#1062: the "g" sits higher than the "250").
Applies to: the field "Menge" of "Neue Portion" (K108), at text size 1.0
and 2.0.
The unit ("g", "ml") stands on the same baseline as the number, directly
behind it after one space, also without focus and while "Menge" is empty
(theme F11, changed 2026-12-27: before, the unit stood at the right end of
the field). "Menge" stays as high as "Name".
Must not: the unit at the right end of the field, far from the number.

### K121 (Look): The unit of the inedible share stands on the line of the number
Source: the orchestrator's finding in the re-test of the search, 2026-12-24
(#1062, the same check as K120 on the other units of the eat page).
Applies to: the field of "Nicht essbaren Anteil abziehen" (K118), at text
size 1.0 and 2.0.
The number and the unit stand on the same baseline.
Changed 2026-12-27 (theme F1, F3, F11; before: "Its label, the number and
the unit stand on the same baseline"): the field is a filled field as theme
F1 to F3 (filled, corners 12, a line all round per state); its label stands
small at the top inside the field, also while the field is empty (theme F3);
the unit stands directly behind the number after one space, and while the
field is empty directly behind the hint ("– g", theme F11).

### K122 – The page shows its start amount at once and does not jump
Source: phone test #1062 2026-12-24, findings 1 and 6 ("Apfel" opened with
"1 Mittel (125 g)" and jumped to "125 Gramm"; "Banane" slid in with "1
Stück (120 g)", 95 kcal, and jumped to "130 Gramm", 103 kcal); orchestrator
2026-12-24 (no visible change of number, portion or kcal after the page is
shown, without a tap; no visible wait, never on the network); K110 for which
amount it is.
Rule: from the first frame the page shows, also while it slides in, the
number, the closed portion field and the kcal in the head (K127) are the
start of K110. Without a tap of mine none of them changes afterwards.
(Changed 2026-12-24, K139: was "the kcal on the main button"; the button
shows none. The kcal in the table's Brennwert row follow the same rule.)

| Page                                                                         | From the first frame on   | Must never show, not even for a moment |
| ---------------------------------------------------------------------------- | ------------------------- | -------------------------------------- |
| search: "Banane", "Stück" 120 g, eaten 130 g last time                       | 130, "Gramm", 103 kcal    | 1, "Stück (120 g)", 95 kcal            |
| search: "Apfel", Mittel 125 g, eaten 125 g in grams last time                | 125, "Gramm"              | 1, "Mittel (125 g)"                    |
| Vorrat: "Bio Magerquark Natur", "Portion" 150 g, eaten 250 g last time       | 250, "Gramm"              | 1, "Portion (150 g)"                   |
| search: "Apfel", never eaten                                                 | 1, "Klein (90 g)"         | any other number or field              |
| a page opened without a connection; the connection comes back while it is open | the start of K123, unchanged when the connection returns | a new number, field or kcal when the connection returns |

And: the page opens without a wait I notice; it never waits for the server
(K123).
Must not: a placeholder amount that the remembered one replaces; a second
selection of the number after a jump.
Phone only: that the page feels at once on a real phone (no time limit in
milliseconds is fixed here).

### K123 – Without a connection the page starts as with one
Source: phone test #1062 2026-12-24, finding 33 (without a connection the
own portion "Löffel 1/2" was missing and the page started with all that was
left, 160 g, instead of the last amount; with a connection both were there);
orchestrator 2026-12-24 (start with the last amount and list the own
portions this phone has loaded once; a portion saved offline is in the list
at once); K105, K108, K110. The two rows marked "proposal": proposal
2026-12-24, user may object.
Given: "Skyr Natur" in the Vorrat, 300 g left, no pack size known; my own
portions "Löffel 15 g" and "Schüssel 250 g"; eaten 50 g last time; this
phone has opened the page of "Skyr Natur" once with a connection.

| Situation                                                            | Opens with  | List from the top                                                              |
| -------------------------------------------------------------------- | ----------- | ------------------------------------------------------------------------------ |
| with a connection                                                    | 50, "Gramm" | Gramm · Löffel 15 g · Schüssel 250 g · Zuletzt 50 g · Alles 300 g · + Neue Portion |
| no connection (WLAN and mobile data off), app closed and opened again | 50, "Gramm" | the same list                                                                  |
| no connection; I ate 80 g offline, then open the page again offline  | 80, "Gramm" | Gramm · Löffel 15 g · Zuletzt 80 g · Alles 220 g · + Neue Portion; "Schüssel 250 g" is left out, it is more than is left (K105) (proposal) |
| no connection; this phone never loaded this food's portions or last amount | as a food never eaten (K110) | Gramm · Alles 300 g · + Neue Portion; no error line, no waiting (proposal) |

When: without a connection I save the new portion "Becher" with 150 g (K108).
Then: at once the field reads "Becher (150 g)", the number "1" is selected,
and "Becher 150 g" stands in the list, as with a connection.
And: when I open the page again, still without a connection, "Becher 150 g"
is in the list.
Must not: the page waits for the server before it shows; "Alles" as the
start because the last amount was not loaded; an own portion that this
phone had loaded is missing.
Phone only: the real phone with WLAN and mobile data off.

### K124 – A tap on the page outside the fields closes the keyboard
Source: User 2026-12-24 ("wenn man item öffnet soll man mit reinklicken auf
die seite die tatstaur schließen können"); orchestrator 2026-12-24 (the
pages below; a tap on a button or row does its own thing); K104, K118; the
lines marked "proposal": proposal 2026-12-24, user may object.
Pages: the eat page of a food (Vorrat, search, KI estimate), of a cooked
meal from the Vorrat, the diary entry page and the plan page (diary AM7).
(Changed 2026-12-24, user: "wenn man rein klickt sieht man alle tabellen und
optionen aufgeklappt": after the tap the table, the ingredients and the
action cards stand open, K132; the tap unfolds nothing because nothing is
folded. A tap on the heading "Zutaten" counts as a tap on the page.)
Given: the page of "Bio Magerquark Natur" from the Vorrat, opened ready; I
typed 180; the keyboard is open.

| Where I tap                                                  | What happens                                                                 |
| ------------------------------------------------------------ | ---------------------------------------------------------------------------- |
| the nutrition table                                          | the keyboard closes; the dock moves to the bottom (K104); the number stays 180, the kcal in the head stay (K139: none on the main button) |
| the name at the top                                          | the same                                                                     |
| free space of the page between the cards, or of the dock beside the number | the same                                                       |
| the portion field                                            | the list opens, as K105 says                                                 |
| the main button                                              | it saves, as K104 says                                                       |
| the bin, "Planen", or a row of the card "Artikel" or "Mahlzeit" | it does what it does today (K113, K118)                                   |
| the field of "Nicht essbaren Anteil abziehen" or of the pot weight | that field gets the keyboard (K118, K111)                              |

And: nothing is saved and the page stays open after a tap that only closes
the keyboard.
When: "Neue Portion" is open with the name "Schüssel" and "Menge" 250, and
I tap the page outside its fields.
Then: the keyboard closes; the dock stays on "Neue Portion" with "Schüssel"
and 250 (proposal).
Must not: the tap that closes the keyboard also changes the number, saves,
or closes the page.
Scrolling the page does not close the keyboard (changed 2026-12-25 from
"Not covered": K128 scrolls the page with the keyboard open, and K151
counts on it; session proposal 2026-12-25, user may object).
Phone only: how it feels to tap the page away.

## Kopf, Tabelle und Zutatenliste nach dem Handytest (2026-12-24)

One head for every page that shows one food or one meal: the picture on the
left, the name right of it, and under both the three macros, which follow
the amount. The nutrition table is always open below it. A meal of several
foods shows their pictures together. The cooked meal's page and Kombinieren
share one ingredient list ("A").
(Changed 2026-12-25, user, second phone test, finding 7: the head no longer
stays in place; it scrolls with the page, only the top row stays (K128).
When the keyboard opens, the page shows the kcal and the macros (K150,
K151). Retired: "The head stays in place".)

Sources used below:

- **User 2026-12-24** (decision notes `essen-seite-mocks/entscheidungen.md`,
  section "Nach dem Handytest"; findings `handytest-1062-funde.md`):
  - head: "wir nehmen kopf 1." (replaces "Foto 1, Ecke" of 2026-12-23);
  - ingredient list: "ganz klar A. ich liebe es!" (board Z1; one list for the
    cooked meal's page and Kombinieren);
  - table: "lass die nährwerttabelle aufgeklappt" (always open below the
    head, also with the keyboard open; it scrolls);
  - finding 11: "vielleicht sollten wir einen header bauen der immer zu sehen
    ist und extra die 3 makros zeigt";
  - finding 20: "51s sieht anders aus als die neue detail seite. die sollen
    wir gleich machen … also zumindest dass die bilder auf gleicher position
    stehen" (the page "In den Vorrat" gets the same head);
  - outside findings: "kombinierte produkte/gekochte haben auch im tagebuch
    nur ein icon gezeigt"; "die icons von zusammegsetzten artikeln werden
    nicht in einer 4er split angezeigt im vorrat" (only the head belongs
    here; the Vorrat list and the diary list are #989).
- **Phone test #1062, 2026-12-24** (`handytest-1062-funde.md`): finding 7
  (the number stays selected and green with the keyboard closed), 18 (the
  divider of a locked "Planen" stays green), 22 ("1,007 Portionen · 73 g"),
  23 (the table runs behind the status bar; "2 Port. im Vorrat"), the
  outside finding "1 Stk im Vorrat" against "1 Stück da" in the search.
- **Boards** on the canvas page "Nach dem Handytest" (`essen-seite-mocks/
  project`, exact sizes in `gen3.py`): P1-foto (photo), P1-icon (icon),
  P1-lang (light, long name, letter), P1-gross (text size 1.6), S-zu (eat
  page, keyboard closed), S-gericht (cooked meal with four tiles and list A),
  S-vorrat ("In den Vorrat"), S-tagebuch (diary entry), Z1 (Kombinieren with
  list A). Boards P2-*, P3-* and Z2 were not chosen and are not sources.
  The boards leave out the arrow of "Planen", kJ and the sub rows of the
  table only to stay simple: these stay as in the app. Their button words
  ("In den Vorrat", "Ins Tagebuch" on Kombinieren, "Alle Nährwerte") are not
  decided: the pages keep today's words.
- **Macro order 2026-12-23** (user): fat, carbs, protein, app-wide, in that
  order.
- Lines marked "proposal" are the session's proposals of 2026-12-24; the
  user may object.

Pages with the head ("the head pages"): the eat page of a food (from the
Vorrat, from the search, the KI estimate page), the eat page of a cooked
meal, "In den Vorrat" (the page before a new product goes into the Vorrat;
K38 calls it "Vorrat aufgefüllt", the stock add page),
the diary entry page and the plan page (diary AM5), and Kombinieren (the eat
page of a Vorrat item after "Mit anderem Lebensmittel kombinieren" added a
food).

Out of scope: "Gericht fertigstellen", "Gericht bearbeiten" (the meal
editor), the recipe, the cooking mode, the list of collected foods in the
search, everything of Kombinieren beyond its head and its ingredient list
(#394), the Vorrat list and the diary list (#989), the page of a Vorrat item
with nothing left (K102: as today). Not covered: board S-vorrat draws the
row "Packungen − 1 +" in the bottom block; no source ordered that move, so
the row stays where it is today.

### K125 – One head on every head page
Source: User 2026-12-24 ("wir nehmen kopf 1."; finding 20); boards P1-foto,
P1-icon, P1-lang, S-zu, S-gericht, S-vorrat, S-tagebuch, Z1; sizes:
`gen3.py`.
Then: every head page shows, from the top: the top row (K126); on the left,
20 dp from the edge, one piece 112 dp wide with corners rounded 16: the
picture, 88 high, and right below it the kcal strip, 28 high (K127); right
of the piece, 14 dp away, the name, and under the name one small grey line
(K130); under piece and name the three macros (K127).
Changed 2026-12-24 (user, "auch oben, da fehlt kcal"; picture
`kopf-mit-kcal.png`, boards P1-foto, P1-icon, P1-lang, S-gericht): the
picture was a 112 square; now it is 112 × 88 over the kcal strip. Without a
strip (unknown kcal K127, large text K131) the picture takes the room of the
strip too: 112 × 116, so nothing below it moves when the kcal become known
(session decision 2026-12-24, user may object; as L2 of `lib/core/widgets`;
before: "fills the whole 112 square").
Picture and strip are the app's shared piece "picture with kcal bar" of
`lib/core/widgets` (its criteria L1–L7, commit 966335c04, also used by the
search rows). Its inner look (one shape, colours, hairline, text size,
screen reader) is set there and not repeated here; these criteria set only
what the head gives it: 112 wide, picture 88 + strip 28, corners 16
(changed 2026-12-24, orchestrator).
The name is large: 26 at text size 1.0 (boards P1-foto, P1-icon); a long
name may be a little smaller, not below 22 at text size 1.0 (board P1-lang);
it shows every word (K58), and a word too long for its line makes it
smaller (K116). (Changed 2026-12-25: K129, named here before, is retired.)

| Page                                         | Name                           | Picture (K115, K133)                        |
| -------------------------------------------- | ------------------------------ | ------------------------------------------- |
| eat page of "Speisequark Magerstufe" from the Vorrat | "Speisequark Magerstufe" | its photo                              |
| eat page of "Apfel" from the search          | "Apfel"                        | the drawn apple on a tile                   |
| eat page of "Bio Haferdrink ungesüßt mit Calcium", no photo, no icon | the whole name | "B" on a tile                     |
| eat page of the cooked meal "Chili sin Carne" | "Chili sin Carne"             | its own photo, else its foods together      |
| "In den Vorrat" for "Speisequark Magerstufe" | "Speisequark Magerstufe"       | its photo                                   |
| diary entry "Banane"                         | "Banane"                       | the drawn banana on a tile                  |
| plan of "Haferflocken" for tomorrow          | "Haferflocken"                 | its photo                                   |
| Kombinieren: "Gouda" with "Brot" added       | the meal name as today, e.g. "Gouda + Brot" | the foods together (K133)      |
| KI estimate page                             | the estimate's name            | as today, in the picture of the piece (K125) |

And: what the head shows besides name and line stays as today: the line that
is no brand above the name of the KI estimate page; a tap on a picture
without a photo opens "Icon ändern" where it does today.
And: light and dark mode use the app's food label colours, as the boards
P1-foto (dark) and P1-lang (light) show.
Must not: a picture in the top right corner; on "In den Vorrat" the brand
above the name and a tilted tile (today's look there, finding 20); on
Kombinieren the tilted, overlapping pictures of today.
Phone only: whether the five kinds of pages look alike when I go from one
to the other.

### K126 – The top row stands above the picture
Source: User 2026-12-23 ("Heute - snack wandert nach oben links neben x");
User 2026-12-24 ("wir nehmen kopf 1."); boards P1-*, S-*; K29, K38, K59.
Then: the top row holds, from the left, the close button, the day above the
meal, free space, "Ändern" (K174; until 2026-12-29 a pill with day and meal),
and "Planen" with its arrow; picture and name start
below it and nothing of the top row lies over them.

| Page                     | Top row                                                        |
| ------------------------ | -------------------------------------------------------------- |
| eat page of a food or a cooked meal | X, day above meal as plain text, "Ändern", "Planen" with its arrow (K38) (changed 2026-12-29, user, K174) |
| "In den Vorrat"          | X; no pill; "Planen" (single, date picker) only where the page offers eating today (K38) |
| diary entry page         | X, day above meal as plain text, "Verschieben", "Planen" where the entry has it today (K38: single, no arrow) (changed 2026-12-29, user, diary AM9: was the pill) |
| plan page                | X, day above meal as plain text, "Verschieben" (changed 2026-12-29, user, diary AM10) |
| Kombinieren              | X, day above meal as plain text, "Ändern"; no "Planen" (board Z1) (changed 2026-12-29, user, K174) |

And: when "Planen" moves under the pill (K59), the top row grows and the
picture and the name move down with it.
And: "Planen" shows its word alone, without the calendar icon, as the app
shows it today (phone shots 2026-12-24) and as boards P1-* draw it
(session decision 2026-12-24, user may object; K47 changed).
Must not: "Planen" or the pill over the picture or the name.

### K127 – The three macros follow the table
Source: User 2026-12-24 (finding 11: "extra die 3 makros"; "wir nehmen kopf
1."); boards P1-*, S-*, Z1; Macro order 2026-12-23; the per-page amounts
and the missing values: proposal.
Rule: under picture and name stand "Fett", "Kohlenhydrate" and "Eiweiß", in
this order, each with its value, in the fixed colours of the Fett,
Kohlenhydrate and Eiweiß rows of the nutrition table. Each value is the same
text as the right column of that row of the table on the same page, at
every moment: it changes with every key and every pick, together with the
table and the kcal strip (changed 2026-12-24: no longer with kcal on the
main button, K139). At text size 1.0 each value stands
large (22, bold) with its word small (13) under it (`gen3.py`).

Which amount that is, per page:

| Page                                               | The macros show                                   |
| -------------------------------------------------- | ------------------------------------------------- |
| eat page of a food, of a cooked meal, KI estimate  | the amount of number and portion field            |
| "In den Vorrat"                                    | one pack (or one piece), as the table, whatever "Packungen" counts |
| diary entry page and plan page with a number       | the amount of the number                          |
| diary entry without a number (Schnelleintrag, portions of a cooked meal, a combined meal) | the entry's total, as the table |
| Kombinieren                                        | the whole meal, as its table ("gesamt …")         |

Examples ("Speisequark Magerstufe", per 100 g: 0,2 g Fett, 4,1 g
Kohlenhydrate, 12 g Eiweiß; "Apfel": 0,5 g, 11,7 g, 0,4 g):

| Page and amount                                                   | Fett   | Kohlenhydrate | Eiweiß |
| ----------------------------------------------------------------- | ------ | ------------- | ------ |
| Speisequark from the Vorrat, "Gramm", 200                         | 0,4 g  | 8,2 g         | 24 g   |
| the same, I type 1, 8, 0                                          | 0,4 g  | 7,4 g         | 21,6 g |
| "In den Vorrat", pack 500 g, "Packungen" 1                        | 1 g    | 20,5 g        | 60 g   |
| "In den Vorrat", pack 500 g, "Packungen" 2                        | 1 g    | 20,5 g        | 60 g   |
| "Apfel" from the search, "Klein (90 g)", 2                        | 0,9 g  | 21,1 g        | 0,7 g  |
| "Eier", 2 "Stück", no weight per piece (the table shows "–")      | –      | –             | –      |
| a product without a fat value (the table has no Fett row)         | –      | its value     | its value |
| a food without any values (no table)                              | –      | –             | –      |
| diary Schnelleintrag "Kuchen", 300 kcal, no macros typed (its table shows 0 g today) | 0 g | 0 g   | 0 g    |
| Kombinieren: a food without a protein value in the meal (the meal table shows "–") | its value | its value | –  |

A value shows with at most one decimal and a whole value stays whole, as
the table does (K97). A missing value shows "–" with its word under it; the
word never goes away (proposal: the three places stay fixed, as the table
marks an unknown value with "–").
Must not: a macro in another order; a value that differs from the table.
Retired 2026-12-24: "Must not: kcal in the head" (user, "auch oben, da fehlt
kcal").

The kcal in the head (changed 2026-12-24; user "auch oben, da fehlt kcal";
picture `kopf-mit-kcal.png`): under the picture stands the kcal strip, the
shared piece of K125 (its colours: L4 of `lib/core/widgets`), e.g.
"170 kcal". Its kcal are always the
kcal of the table's Brennwert row (its right column), and follow every key
and pick with it, for the same amount as the macros (table above).
(Changed 2026-12-24, user "ja, kcal auf dem knopf weg": the head and the
table are the only places with these kcal; the main button shows none,
K139.)

| Page and amount                                         | Strip                     |
| ------------------------------------------------------- | ------------------------- |
| Speisequark (68 kcal per 100 g), "Gramm", 250           | "170 kcal"                |
| the same, I type 1, 8, 0                                | "122 kcal"                |
| cooked meal "Chili sin Carne", "Portion (290 g)", 1     | "157 kcal" (board S-gericht) |
| Kombinieren, the four foods of board Z1                 | "470 kcal", as its table  |
| "In den Vorrat", pack 500 g, "Packungen" 2              | "340 kcal", one pack, as the table |
| "Eier", 2 "Stück", no weight (the table shows "–")      | no strip; the picture 112 × 116 (K125); the table keeps its "–" |
| a food without any values (no table), or the table has no Brennwert row | no strip; the picture 112 × 116 (K125) |

Changed 2026-12-24 (session decision, user may object; the shared piece
wins, L2 of `lib/core/widgets`, so search and eat pages look the same):
unknown kcal show no strip; "– kcal" never stands in a strip. Before: Eier
showed "– kcal", and the picture filled the 112 square.

The strip uses whole kcal with a dot for thousands, "3.480 kcal", as the
table; the text stays whole on one line (proposal).
Light mode: the strip is dark with light type, the dark theme turned round
(board P1-lang; L4 of `lib/core/widgets`: bar in the text colour, kcal in
the background colour). Retired 2026-12-24: "the strip stays light with
dark type" (orchestrator, board P1-lang and the shared piece, commit
966335c04).
Large text (macros in rows, K131): no strip; the kcal stand as the first
row "Brennwert 170 kcal" above "Fett" (proposal); the picture is 112 × 116
(K125). With unknown kcal the row reads "Brennwert –", as the table (session
decision 2026-12-24, user may object). L5 of `lib/core/widgets` (the bar
grows with the text) applies to the list rows (K134) only.

### K128 – Only the top row stays; the head scrolls with the page
Source: user 2026-12-25 (second phone test, finding 7, verbatim: "ich meinte
er ist zu sehen wenn man ein prudkt wählt und die tastatur aufgeht, dass man
nicht zuerst die nährwerte in der tabelle suchen soll. aber er bleibt nicht
fixiert. nur planen und heute - abendessen bleibt fixiert"); User 2026-12-24
("lass die nährwerttabelle aufgeklappt": the table scrolls); finding 23 of
2026-12-24 (the table ran behind the clock and the status icons); the fade
and the height rule: proposal 2026-12-24; the fade and the macros: session
proposal 2026-12-25, user may object.
Changed 2026-12-25 (user, finding 7; it reads finding 11 of 2026-12-24,
"einen header … der immer zu sehen ist", anew: seen when the keyboard
opens, not fixed): the head no longer stays in place. Retired: "the head
(top row, picture with its kcal strip, name, line, macros) does not move;
the table and the cards move under its lower edge"; "Must not: the head
scrolling away on a page where it fits (K129)". K129 is retired; what the
page does when the keyboard opens is K150 and K151.
Given: the eat page of "Speisequark Magerstufe", opened ready, the keyboard
open.
When: I scroll the page up and down.
Then: the picture with its kcal strip, the name, the line under it, the
macros, the table and the cards move together, as one page; only the top
row (X, day and meal, "Ändern" (K174), "Planen") stays in place. What scrolls
up goes under the top row and is not seen above it or through it.
And: nothing of the page scrolls into the status bar; clock and status icons
stay on the page colour, readable.
And: above the dock the scrolling part fades out softly over about 24 dp, as
board P1-foto draws it and as the diary meal page does (diary M60). Where
the page itself brings the kcal and the macros into sight (K150, K151), they
stand above this fade, not dimmed by it.
And: while I type or pick a portion, the head keeps its height, so nothing
below it jumps; values up to "999,9 g" count (proposal, as K62 for the
table).
The same holds with the keyboard closed and on every head page (K125).
Must not: the head or a part of it standing still while the table scrolls;
a hard edge that cuts the content above the dock; content behind the status
bar or over the top row; picture, name, kcal or macros cut or shrunk to keep
them in place (findings 4, 10, 12 and 18 of the second phone test, shots
l2-54, l2-79, l2-90, l2-175).
Phone only: how the fade looks; that nothing shows behind the status bar on
a real phone with a notch.

### K129 – A head too tall lets picture and name scroll away
Retired 2026-12-25: the user's finding 7 of the second phone test ("aber er
bleibt nicht fixiert. nur planen und heute - abendessen bleibt fixiert")
lets the whole head scroll (K128), so no part of it gives way to keep the
rest in place. The 45 % rule, the "Brennwert" row that stayed in place and
"Must not: the macros or the kcal scrolling away" go. That the name shows
every word, never "…" and never a word broken inside, stays (K58, K116).
What the page shows when the keyboard opens: K150, K151.

### K150 – When the keyboard opens, the page shows the kcal and the macros
Source: user 2026-12-25 (finding 7: "er ist zu sehen wenn man ein prudkt
wählt und die tastatur aufgeht, dass man nicht zuerst die nährwerte in der
tabelle suchen soll"); the how: session proposal 2026-12-25, user may
object; findings 4, 10, 12 and 18 of the second phone test and its note on
"Anders teilen" (shots named per row).
Words: **the kcal** are the kcal strip under the picture, or at large text
the row "Brennwert … kcal" (K127, K131); **the macros** are "Fett",
"Kohlenhydrate" and "Eiweiß" with their values, side by side or in rows
(K131). Where a page has no kcal strip (K127), the rule takes the macros
alone.
Rule: when the keyboard opens for a field of the dock (the number, "Topf
auf der Waage", "Menge" or "Name" of "Neue Portion"), the page scrolls by
itself so that the kcal and the macros stand whole between the top row and
the dock:
- when the whole head (picture with its strip, name, line, macros) fits
  between the top row and the dock, the page stands at its very top;
- when it does not fit, the lower edge of the macros stands just above the
  dock (above the fade, K128); the upper part of picture and name lies
  under the top row;
- when even the kcal and the macros together do not fit, the upper edge of
  the kcal stands right under the top row, and below it as many macro rows
  as fit, from the kcal down; the rest lies behind the dock.
Nothing of the head is cut or made smaller for this; the page only scrolls
(K128).
This happens each time the keyboard opens for such a field: when a page
opens ready (K102), when I tap the number, the pot field or a field of
"Neue Portion" while the keyboard is closed, and when the eat page selects
the number again after a split with "Anders teilen" (K112); also after I
scrolled the page before.
Fields in the scrolling part do not move the page to the head: when the
keyboard opens for "Nicht essbaren Anteil abziehen" (K118) or a row of
Kombinieren (K135), that field stays in sight above the dock (session
proposal 2026-12-25, user may object).
When the keyboard closes, the page does not scroll by itself; it stays
where it is, and the dock moves to the bottom (K104) (session proposal
2026-12-25, user may object).

| Page, text size                                                                 | Dock when the keyboard is open                  | The page then                                                                                  | Source |
| ------------------------------------------------------------------------------- | ----------------------------------------------- | ---------------------------------------------------------------------------------------------- | ------ |
| "Speisequark Magerstufe" from the Vorrat, 1.0, opened ready                     | number, portion list, main button               | at its very top: the whole head, the kcal strip and "Fett", "Kohlenhydrate", "Eiweiß" with their words | finding 7 |
| the cooked meal "Banane Apfel + Banane", 1.0, pot to weigh, pot field empty     | the pot field above the number                  | the kcal strip and the three macros whole above the dock, each word readable; the top of picture and name may lie under the top row | finding 4, l2-54 |
| the same, 716 typed into the pot field; the dock shows "– leerer Topf 646 g = 70 g im Topf" and the line below it | the pot field, the two lines, the number        | as the row above; the kcal strip and the macros stay whole (K151)                              | finding 10, l2-79 |
| the same meal, "Rest" picked; the note "Rest nimmt alles, was im Topf ist. So stimmt die Summe auch ohne Waage." in the dock | the note above the number                       | as the row above                                                                               | finding 12, l2-90 |
| a food, 1.0, "+ Neue Portion" open, without a connection (the offline bar shows) | "Neue Portion" with "Menge" and "Name", the offline bar | the kcal strip and the macros whole above the dock; never the heading "Nährwerte" of the table in their place | S15 notes, l2-155, l2-156 |
| a food, 1.5, macros in rows as K131 gives them on this phone (shot l2-175)      | number, portion list, main button               | the rows "Brennwert", "Fett", "Kohlenhydrate", "Eiweiß" whole above the dock                     | finding 18, l2-175 |
| a food, 1.5, "+ Neue Portion" open                                              | "Neue Portion"                                  | the same; when they do not all fit, "Brennwert" right under the top row and below it as many rows as fit | finding 18, l2-177 |
| the cooked meal with its pot field, 1.5                                         | the pot field above the number                  | the same                                                                                       | finding 18, l2-181 |
| the cooked meal, 1.0, page scrolled down by hand to the ingredients; I split it with "Anders teilen" and the eat page shows "1", selected, with the keyboard (K112) | number, portion list, main button | as K150 says for an opening keyboard: at its very top when the whole head fits; no content stands over the head | note on "Anders teilen", l2-100 |

Must not: the keyboard opens and the macros lie behind the dock or under the
top row while they would fit; a macro shown only as a strip of a few dp
(finding 18: "bis auf einen Strich abgeschnitten"); the head shrinks or is
cut instead of the page scrolling.
Phone only: how the scroll feels when the keyboard comes up.

### K151 – When the dock grows while I type, the page follows; not after I scrolled
Source: findings 10, 12 and 18 of the second phone test (the dock grew and
the kcal and the macros went out of sight); K150; session proposal
2026-12-25, user may object.
Rule: while the keyboard is open and I have not scrolled the page by hand
since it opened, the page keeps to K150 each time the dock changes its
height: the pot weight lines come or go (K111, K142), the note "Rest nimmt
alles, was im Topf ist. …" comes or goes, the dock goes to "Neue Portion"
or back (K108), "Nur noch 97 g da" comes or goes (K109), the offline bar
comes or goes. When the dock gets lower again, the page goes back as K150
says, to its very top when the whole head fits again.
After I scrolled the page by hand, it does not scroll by itself any more
until the keyboard opens again (K150).

| Before                                                    | I do                                     | The page                                                     |
| --------------------------------------------------------- | ---------------------------------------- | ------------------------------------------------------------ |
| cooked meal, pot field empty, keyboard open, not scrolled | type 716; the two result lines come      | scrolls so the kcal and the macros stay whole above the dock |
| the same, 716 typed                                       | delete the digits; the lines go          | scrolls back; at its very top when the whole head fits       |
| the same, but I scrolled down to the table by hand        | type 716                                 | does not scroll by itself                                    |
| a food, opened ready, not scrolled                        | open the list and tap "+ Neue Portion"   | scrolls so the kcal and the macros stand above the higher dock |
| "Skyr Natur", 97 g left, opened ready, not scrolled       | type 1000; "Nur noch 97 g da" comes      | keeps the kcal and the macros above the dock                 |
| the same, I scrolled by hand, closed the keyboard and tapped the number | type 1000                  | keeps the kcal and the macros above the dock (the keyboard opened again) |

Must not: the page jumps back to the head while I read the table after
scrolling it myself; the kcal or the macros go behind the dock because the
dock grew by a line.

### K130 – The small line under the name
Source: K58 and K115 (brand and stock in one line); finding 23 ("2 Port. im
Vorrat" is cut short without need); outside finding ("1 Stk im Vorrat"
against "1 Stück da" in the search); board Z1 ("4 Zutaten · 870 g"); board
S-vorrat (brand and pack in the line; its missing colon is no decision,
orchestrator 2026-12-24); search S51 ("Stück: 125 g"); the
rows marked "proposal": proposal.
The line shows what it shows today, with these words:

| Page                                                  | Line                                   |
| ----------------------------------------------------- | -------------------------------------- |
| Vorrat "Speisequark Magerstufe" by "Gutes Land", 500 g left | "Gutes Land · 500 g im Vorrat"   |
| Vorrat "Apfel", 1 piece left                          | "1 Stück im Vorrat"                    |
| Vorrat "Eier", 3 pieces left                          | "3 Stück im Vorrat"                    |
| cooked meal, 1 portion left                           | "1 Portion im Vorrat"                  |
| cooked meal, 2 portions left                          | "2 Portionen im Vorrat"                |
| cooked meal, 0,5 portions left                        | "0,5 Portionen im Vorrat"              |
| cooked meal, 1,5 portions left                        | "1,5 Portionen im Vorrat"              |
| cooked meal served in pieces, 8 left                  | "8 Stück im Vorrat"                    |
| cooked meal in the pot; with open recipe rows         | "Im Topf"; "1 Zeile offen", as today   |
| food from the search, not in the Vorrat               | the brand, or no line, as today        |
| "In den Vorrat", pack 500 g                           | "Gutes Land · Packung: 500 g", today's words, as "Stück: 125 g" |
| "In den Vorrat", generic "Apfel" counted in pieces    | "Stück: 125 g" (search S51)            |
| diary entry page, plan page                           | as today (the brand, or that the values are estimated, or the kind of meal); no stock |
| diary entry of one cooked meal, no brand              | "Mahlzeit" (English "Meal"), not "Mahlzeiten" (orchestrator, render of 2026-12-24; proposal) |
| Kombinieren, the four foods of board Z1               | "4 Zutaten · 870 g"                    |
| Kombinieren, one food in g left in it                 | "1 Zutat · 140 g" (proposal)           |
| Kombinieren, 200 g "Haferflocken" and 300 ml "Milch"  | "2 Zutaten · 200 g + 300 ml", as the meal table joins units (proposal) |

The line may wrap between words; the brand may end with "…", the stock and
the Kombinieren part stay whole (K58).
Must not: "Port." or "Stk" in this line.
Not covered: "Stk" and "Port." elsewhere (Vorrat list, history, cooking);
they stay as they are.

### K131 – Large text: the macros stand in rows
Source: board P1-gross (text size 1.6: one row per macro, word left, value
right); K62 (labels never break inside a word); the switch between the two
arrangements: proposal.

| Text size | Phone      | Macros                                                   |
| --------- | ---------- | -------------------------------------------------------- |
| 1.0       | 360 and 411 wide | side by side, value over word (K127)               |
| 1.3       | 411 wide   | side by side when "999,9 g" and every word fit whole in their columns; else rows |
| 1.6       | 411 wide   | rows (P1-gross)                                          |
| 2.0       | 360 wide   | rows                                                     |

Rows: "Fett", "Kohlenhydrate", "Eiweiß" one under the other, each in its
colour, the word on the left, the value on the right; the three switch
together. The arrangement depends on text size and phone width only, never
on the value shown, so typing never switches it (K128) (proposal).
Changed 2026-12-24 (kcal in the head, K127; proposal): in rows the picture
has no kcal strip and is 112 × 116 (K125; before: "fills its 112 square",
changed 2026-12-24, session decision, user may object); the first row is
"Brennwert" with the kcal, e.g. "Brennwert 170 kcal", or "Brennwert –" with
unknown kcal, in the table's ink colour, then "Fett", "Kohlenhydrate",
"Eiweiß". Side by side, the kcal stand in the strip under
the picture.
Must not: "Kohlenhydrat/e" or any word broken inside; a value split from its
"g" or "kcal"; "…"; overflow; kcal both in a strip and in a row.

### K132 – The nutrition table is always open
Source: User 2026-12-24 ("lass die nährwerttabelle aufgeklappt").
Given: any head page that has a table today (a food without any values has
none, K127), keyboard open or closed.
Then: the table "Nährwerte" stands open in the scrolling part, with all its
rows (kJ and kcal, the sub rows); I reach every row by scrolling, also with
the keyboard open.
And: the order of table and cards stays as on the page today; on
Kombinieren the ingredient list stands above the table (board Z1).
Must not: a link "Alle Nährwerte"; a table that folds, or that shows only
with the keyboard closed (the session proposal of 2026-12-24 that the user
turned down).
Changed 2026-12-24 (user: "bei tastatur sieht man den header und wenn man
rein klickt sieht man alle tabellen und optionen aufgeklappt"): not only the
table, everything on the head pages stands open. With the keyboard open I
see the head and the dock; after a tap on the page (K124) the keyboard
closes and the table, the ingredient list (K135) and the action cards
("Artikel", "Mahlzeit", "Plan") stand open below the head, with all their
rows; nothing has to be unfolded first. The sub rows of the table stay as
today.

| Page                                   | Folded today, open from now on                   |
| -------------------------------------- | ------------------------------------------------ |
| cooked meal opened only to eat         | "Zutaten" (started closed)                       |
| KI estimate on the Vorrat item's page  | "Zutaten" of the estimate (started closed)       |
| diary entry page, plan page, estimate page of the search | "Zutaten" (started open, could be folded) |
| cards "Artikel", "Mahlzeit", "Plan"    | none of them folds today; they stay open         |

Must not: any card or list on a head page that folds or starts closed.
Not covered: the line "Nicht essbaren Anteil abziehen" (K118) opens its
field only on a tap, as today; it is an action that enters a value, not a
folded card.

### K133 – A picture made of several foods
Source: outside findings 2026-12-24 ("kombinierte produkte/gekochte haben
auch im tagebuch nur ein icon gezeigt"; "die icons von zusammegsetzten
artikeln werden nicht in einer 4er split angezeigt"); board S-gericht and
Z1 (four tiles: letter "K", drawn corn, tomato, onion); today's collage (one
to four photos: two side by side, three or four in a grid; foods without a
photo left out; an own photo wins). The rows marked "proposal": proposal.
Rule: a meal of several foods without a photo of its own shows its foods in
the picture of the piece (K125), each as its photo, else its drawn icon, else its first
letter on a tile, with a thin gap (2 dp) between the tiles. Foods count in
the order of its ingredient list (proposal). An own photo of the meal wins,
as today.

| Foods                                   | The square                                            |
| --------------------------------------- | ----------------------------------------------------- |
| 1                                       | that food's picture fills it (proposal)               |
| 2                                       | two halves side by side, as today                     |
| 3                                       | two on top, the third wide below, as today            |
| 4, e.g. Kidneybohnen (no photo, no icon), Mais, Tomaten, Zwiebel | 2 × 2: "K", corn, tomato, onion (S-gericht) |
| 5 or more                               | the first four, 2 × 2; no "+1" (proposal)             |
| 4, only "Mais" has a photo              | "K", the Mais photo, tomato, onion (today only the photo showed) |
| none known (a recipe plan without foods) | the recipe picture (`lib/features/cookbook_new/CRITERIA.md` BI1, BI3) |
Changed 2026-12-26 (merge of #1043 with #1062): the last row read "the
meal's photo, icon or letter, as one food". And the cooked meal of a
recipe's last cooking, without a photo of its own, shows the recipe picture
too (cookbook_new BI1, BI3; the row "a cooked meal of the last cooking of
the recipe" of K99): its AI picture, else its four heaviest ingredients,
not its foods in the order of the ingredient list. Source: #989 "Überall
gleich"; User 2026-12-23, answers 2 and 2b.

Where the foods come from (one row per way they come to exist):

| Page                         | Way in                                                                  | Foods shown                          |
| ---------------------------- | ----------------------------------------------------------------------- | ------------------------------------ |
| cooked meal from the Vorrat or the cookbook | made from a recipe: cooking mode, "Gericht fertigstellen", a recipe plan eaten | its ingredients          |
| cooked meal                  | made with Kombinieren and "In Vorrat"                                   | its foods                            |
| cooked meal                  | made by selecting Vorrat items and the check mark (K12)                 | its foods                            |
| cooked meal                  | with open recipe rows                                                   | only the filled foods (proposal)     |
| cooked meal                  | changed in the meal editor (K17)                                        | its foods after the change           |
| Kombinieren                  | Vorrat item and foods from the Vorrat or the search added               | the item first, then the added foods; a food I take out leaves the picture at once |
| diary entry page             | Kombinieren, "Mahlzeit ins Tagebuch"                                    | the entry's foods                    |
| diary entry page             | portions of a cooked meal eaten (Vorrat, cookbook, diary "Essen")      | the meal's foods                     |
| plan page                    | portions of a cooked meal planned                                       | the meal's foods                     |
| plan page                    | a recipe planned from the cookbook (no foods)                           | one picture (last row above)         |
| diary entry or plan page     | a food of the entry saved before drawn icons existed                    | its photo, else its first letter     |
| KI estimate page, diary entry of a KI estimate | an estimate with ingredient lines                     | one picture, the estimate's own; its lines are no foods of their own (proposal) |

Changed 2026-12-24 (kcal strip, K125, K127): the tiles fill the picture,
112 wide and 88 high, above the kcal strip; without a strip (K127, K131)
they fill 112 × 116 (K125; changed 2026-12-24 from "the whole 112 square",
session decision, user may object). Board S-gericht and `kopf-mit-kcal.png`
show four tiles over "157 kcal".
Must not: a food without a photo left out of the square; the tilted,
overlapping pictures on Kombinieren; a tile under the kcal strip.
Not covered: the Vorrat list and the diary list (#989) keep their pictures
as today.
Phone only: whether four tiles read at 112 × 88 dp.

### K134 – Ingredient list A: one row
Source: User 2026-12-24 ("ganz klar A. ich liebe es!"); User 2026-12-24 ("Ja,
mit Leiste": the kcal strip under the picture, as in the search); board Z3
(`project/Z3.dc.html`, picture `zutaten-a-und-a2.png`, right side); the
search row "K2" (`suche-940/zeile-k2.md`, user 2026-12-24 "nehmen k2"); the
lines marked "proposal": proposal.
Changed 2026-12-24: the second line "252 kcal  F 1,2  KH 36  E 19" of board
Z1 and the 40 dp picture are retired; the row now has the kcal strip.
Given: "Chili sin Carne" with Kidneybohnen 240 g (252 kcal, 1,2 g Fett, 36 g
Kohlenhydrate, 19 g Eiweiß), Mais 140 g, Tomaten, gehackt 400 g, Zwiebel
90 g.
Then: each ingredient is one row.
- Left one piece with corners 10: on top its picture, 36 high, filling the
  piece's width (its photo, else its drawn icon, else its first letter,
  K133); right below it the kcal strip, 18 high, with "252 kcal". Picture
  and strip are the shared piece of K125 (`lib/core/widgets` L1–L7: look,
  colours, text); this row gives it picture 36 + strip 18 and corners 10.
  All strips of one list are equally wide, by the shared calculation (L6 of
  `lib/core/widgets`: the longest kcal text of the list with room). Retired
  2026-12-24: "at least 60 dp" (session decision, user may object: the
  shared piece wins).
- Right of it, line 1: the name. Line 2, at the height of the strip: "F 1,2",
  "KH 36", "E 19" in fixed columns, one under the other from row to row; the
  letter grey, the number in the fat, carbs or protein colour, without "g".
- At the right end the amount, "240 g", bold; then the X where the page has
  one (K135). Thin lines between the rows, in the frame "Zutaten".
The piece and the F, KH, E columns look the same as in the row of the
search (K2), so both read the same.
The values are those of the amount the row shows (252 kcal for 240 g). kcal
whole with a dot for thousands ("3.480 kcal"); F, KH, E with at most one
decimal, a whole value whole (K97).

| Ingredient                 | Strip         | Line 2                      |
| -------------------------- | ------------- | --------------------------- |
| Kidneybohnen 240 g         | "252 kcal"    | F 1,2 · KH 36 · E 19        |
| Zwiebel 90 g               | "25 kcal"     | F 0,2 · KH 4,4 · E 1        |
| a food without a fat value | "84 kcal"     | F – · KH 14 · E 5 (proposal) |
| a food without kcal        | none: the picture fills the whole piece, the piece keeps the list's width (proposal, as the search: "Bild ohne kcal-Leiste") | F 0,8 · KH 14 · E 5 |
| a food with "3.480 kcal" in the list | "3.480 kcal", whole; every strip of the list gets that width | as its values |

And: a long name wraps between words and shows every word, no "…" (as K53,
K58; proposal: today Kombinieren cuts it after two lines).
And at large text (proposal): the strip keeps its text whole on one line
and grows wider with it; the F, KH, E columns may wrap under the name, each
part ("KH 36") whole; the amount stays on one line; nothing overflows. How
the search arranges its row at large text is open there; whichever it
decides, both rows follow the same rule.
And in light mode: the strip is dark with light type, as in the head (K127,
L4 of `lib/core/widgets`). Retired 2026-12-24: "the strip stays light with
dark type" (orchestrator, board P1-lang and commit 966335c04).
Must not: kcal right of the amount (today on Kombinieren); kcal in line 2;
a row without a picture; the macros in another order; strips of different
widths in one list.
Changed 2026-12-28 (#1021, K167): this row is now the shared row of
`lib/core/widgets` ZR1 to ZR8 for every page with ingredients; where the
two differ, ZR1 to ZR8 win (large text: ZR7; screen reader: ZR8).

### K135 – What the rows of list A do, per page
Source: User 2026-12-24 (list A for both pages); what a tap does stays as
today on each page (brief of 2026-12-24).

| Page                                                        | Tap on the amount                         | X                                              | Last row                         |
| ----------------------------------------------------------- | ----------------------------------------- | ---------------------------------------------- | -------------------------------- |
| cooked meal from the Vorrat or the cookbook                 | nothing, as today                         | only while no portion is gone, takes the food out of the meal, as today | none: no "+ Lebensmittel hinzufügen", as today |
| Kombinieren                                                 | opens the field under the row (K158; changed 2026-12-26: no ruler) | takes the food out, also the Vorrat item, as today | "+ Lebensmittel hinzufügen", as today |

And: on the cooked meal's page the open and ignored recipe rows ("Zutat
ergänzen", "Nicht mehr ignorieren") stay under the ingredients as today,
and "Nährwerte unvollständig" stays under the name of an ingredient that
lacks values.
And: on Kombinieren a tap on a row opens its field (K158; changed
2026-12-26: no ruler);
typed amounts change the row's second line, the macros in the head (K127)
and the table.
Changed 2026-12-28 (#1021, Zutatenansicht 2026-12-28; K168): the Must not
on the meal editor below is retired; "Gericht bearbeiten" takes the shared
row too. Its amount, field and x stay as K17, K18 say.
Must not: list A in the meal editor ("Gericht bearbeiten"), which keeps its
rows (K17, K18; changed 2026-12-26: its ruler is replaced by the field of
K158); an X or an add row on the cooked meal's page that
it does not have today.
Changed 2026-12-24 (user, answer to the question about the folded lists:
"zuaten auch aufgeklappt lassen. bei tastatur sieht man den header und wenn
man rein klickt sieht man alle tabellen und optionen aufgeklappt"): the
ingredient list stands open as list A on every head page that lists foods.
Retired: the line "Not decided: four pages list foods today in a folded
'Zutaten' list …". The pages that had a folded list today get list A
without an X, without "+ Lebensmittel hinzufügen" and with amounts that
cannot be tapped (proposal 2026-12-24, user may object: they never could
change the foods):

| Page                                                        | Tap on the amount | X    | Last row | A food without a picture of its own | A food without values of its own |
| ----------------------------------------------------------- | ----------------- | ---- | -------- | ----------------------------------- | -------------------------------- |
| cooked meal opened only to eat (diary "Essen" → a cooked meal from the Vorrat) | nothing | none | none | its drawn icon, else its first letter (K133) | "–" in place of the value (K134) |
| diary entry page and plan page of a meal of several foods (cooked meal portions, Kombinieren eaten at once) | nothing | none | none | the same; a food saved before drawn icons existed: its first letter | the same |
| KI estimate page (the Vorrat item's page and the estimate page of the search) with ingredient lines | nothing | none | none | the first letter of the line, e.g. "N" for "Nudeln" | the same; a line that has only kcal shows "F –  KH –  E –" |

Given: "Chili sin Carne" eaten as 1 portion; I open its diary entry.
Then: the list "Zutaten" stands open with every food as a row of list A
(K134), without my tap; the amounts are the amounts of the entry.

Which amounts the rows show (session decision 2026-12-24, user may object):

| Page                                                        | Amounts of the rows                                   | e.g. Kidneybohnen |
| ----------------------------------------------------------- | ----------------------------------------------------- | ----------------- |
| the Vorrat page of a cooked meal                            | those of the whole meal                               | 240 g             |
| a combined meal opened only to eat                          | those of what I eat now; they follow my typing        | 80 g for a third  |
| diary entry page of a meal                                  | those of the entry                                    | as saved          |

And: a meal with the same Vorrat item in two rows, "Milch" 200 ml and
"Milch" 50 ml, shows each row with its own amount, kcal and macros (code
review 2026-12-24, correction).

Must not: a header or arrow that folds the list on any head page; a list that
starts closed; an X or an add row on these four pages.
Not covered: the cookbook's cooked meal summary (cookbook, out of scope).

### K136 – Counting a cooked meal in grams, the table names only the grams
Source: finding 22 ("1,007 Portionen · 73 g" and "0,124 Portionen · 9 g";
"bei 'Gramm' reicht die Grammzahl").
Given: "Chili sin Carne" from the Vorrat, 3 portions of 380 g (K111).

| Field             | Number | Table column header     |
| ----------------- | ------ | ----------------------- |
| "Gramm"           | 500    | "500 g"                 |
| "Gramm"           | 9      | "9 g"                   |
| "Portion (380 g)" | 1      | "1 Portion · 380 g", as today |
| "Portion (380 g)" | 2      | "2 Portionen · 760 g", as today |

Must not: "1,316 Portionen · 500 g" or any part of a portion with "Gramm"
picked.

A header that needs two lines (changed 2026-12-25, second phone test,
finding 5: "1 Portion ·" / "70 g", the dot hung at the line end, shot
l2-55; orchestrator 2026-12-25): it breaks at the dot, and the dot goes
away; each line stays whole.

| Header on one line    | On two lines            |
| --------------------- | ----------------------- |
| "1 Portion · 70 g"    | "1 Portion" / "70 g"    |
| "2 Portionen · 760 g" | "2 Portionen" / "760 g" |

Must not: a line that ends or starts with "·"; "1" and "Portion" or "70"
and "g" on different lines.

### K137 (Look): A locked "Planen" is grey in all its parts
Source: finding 18 (the divider between "Planen" and the arrow stayed bright
green while both were locked); K41, K107, K109.
Given: "Skyr Natur" with 97 g in the Vorrat; I type 1000, so "Planen" and
its arrow are locked (K107, K109).
Then: "Planen", the divider and the arrow all show the locked look; no part
of the button is green.
When: I type 90.
Then: all three parts show the normal look again.

### K138 (Look): With the keyboard closed the number looks at rest
Source: finding 7 (with the keyboard closed the number stayed selected and
outlined green, "als wäre sie noch in Arbeit"); K103, K119, K124.
Given: the eat page of "Banane", I typed 130.

| How the keyboard closes                       | The number                                           |
| --------------------------------------------- | ---------------------------------------------------- |
| its done key                                  | 130, not selected; the field without focus (K119: fine grey line, no green) |
| system back                                   | the same                                             |
| a tap on the page outside the fields (K124)   | the same                                             |
| the bin (K113)                                | the same                                             |
| a diary entry opened (AM1)                    | not selected, no green line from the start           |

When: I tap the number again.
Then: the keyboard opens, the whole number is selected and the line is
green (K103, K119).

### K139 – The main button of a head page shows no kcal
Source: User 2026-12-24 ("ja, kcal auf dem knopf weg"; the kcal stand in the
head, K127, and in the table); where the label stands: proposal 2026-12-24,
user may object.
Rule: on every page with the head of K125 the main button shows its text
only, never kcal, in every state: ready, locked, while I type, at large
text, and where two main buttons stand side by side. The kcal of the amount
stand in the head (K127) and in the table's Brennwert row, nowhere on the
button. The label stands centred in the button, as on the app's other
full-width filled buttons (proposal).

| Page                                              | Main button                                            |
| ------------------------------------------------- | ------------------------------------------------------ |
| eat page of "Speisequark", "Gramm", 250           | "Ins Tagebuch"; no "170 kcal" on it                    |
| eat page of the cooked meal "Chili sin Carne"     | "Ins Tagebuch"; no kcal                                |
| "Eier", 2 "Stück", no weight                      | "Ins Tagebuch"; no kcal and no "–" on it (the head has no strip, K127) |
| "In den Vorrat"                                   | its text, no kcal (as today)                           |
| diary entry "Haferflocken", unchanged / 80 typed  | "Nochmal eintragen" / "Speichern"; no kcal on either (diary AM1, changed 2026-12-29) |
| plan page of a planned row                        | its text, no kcal                                      |
| Kombinieren, two buttons                          | "Mahlzeit ins Tagebuch" and "In Vorrat", neither with kcal |
| "Skyr Natur", 97 g left, 1000 typed (locked)      | its text, locked, no kcal; "Nur noch 97 g da" still stands above the number (K109) |
| any of the above at the largest text size (K131)  | its text only; nothing overflows                       |

And: where a criterion gives a line that says why the main button is
locked, the line stays (K109 "Nur noch 97 g da"); taking the kcal away
removes no such line. An empty number still only greys the button, with no
text (K107).
Must not: kcal, a kcal tag or a kcal pill on or beside the main button of a
head page.
Not changed: pages without the head of K125 (for example the quick entry)
keep their button as today.

## Small findings of the phone test #1062 (2026-12-24)

Source for this section: the phone test of #1062 on 2026-12-24
(`essen-seite-mocks/handytest-1062-funde.md`, findings named by number);
the orchestrator's brief of 2026-12-24. Everything not marked as a user
word is a session proposal of 2026-12-24; the user may object. Finding 7 is
already K138 and gets no criterion here.

### K140 – A portion row shows its amount in brackets
Source: finding 14 ("Löffel 1/2 15 g" reads like "1/2 15"; with brackets,
as in the closed field, it reads better); K105 (the closed field
"<Name> (<Menge>)"); proposal for every other row.
Rule: in every portion list of a head page (food, cooked meal, diary entry,
plan page), a row with an amount reads "<Name> (<Menge>)", the same text as
the closed field after picking it. "Zuletzt" and "Alles" follow it. Rows
without an amount stay as they are.

| Row today          | Row now               |
| ------------------ | --------------------- |
| Löffel 1/2 15 g    | Löffel 1/2 (15 g)     |
| Portion 150 g      | Portion (150 g)       |
| ¼ Packung 125 g    | ¼ Packung (125 g)     |
| Zuletzt 120 g      | Zuletzt (120 g)       |
| Alles 320 g        | Alles (320 g)         |
| Alles 10 Stück     | Alles (10 Stück)      |
| Alles 4 Portionen  | Alles (4 Portionen)   |
| Portion 380 g (cooked meal) | Portion (380 g) |
| Gramm, Milliliter, Stück (no weight), Topf, Anders teilen, + Neue Portion | unchanged, no brackets |

And: the lists of K105, K106, K107, K111, K112 and diary AM write the rows
the old way; their order, which rows stand and what a pick does stay; only
the text of the row changes as here.
Must not: a name and its amount with only a space between them.

### K141 – A long portion list shows that it goes on
Source: finding 13 (seven rows: "Schüssel" cut at the edge, only a thin
strip of it showed; that the list scrolls was hard to see); proposal.
Given: a food with more portion rows than fit into the open list above the
dock.
Then: the last visible row is cut through about its middle, so half of its
text shows, or it fades out, and the list scrolls to the rest.
Must not: a last row of which only a strip of a few dp shows; a list that
ends exactly at a row edge while more rows follow.
And: a list that fits shows all rows whole, without fade.
Where the open list ends (changed 2026-12-25, second phone test, finding 2:
six rows covered "Planen" and "Heute · Abendessen" half, and reached over
the phone's status bar, shots l2-32, l2-207; session proposal 2026-12-25,
user may object): the open list never covers the top row (X, pill,
"Planen") or the status bar. A list with more rows than fit between the
lower edge of the top row and the dock ends below the top row and scrolls,
with its last visible row cut as above.

| Rows in the list, text size  | The open list                                                   |
| ---------------------------- | --------------------------------------------------------------- |
| 4, 1.0                       | all rows whole, the top row free                                |
| 6, 1.0 (shot l2-32)          | ends below the top row; the last visible row half cut; scrolls  |
| 6, 1.0, page scrolled down   | the same                                                        |
| 6, 2.0                       | the same; fewer rows show                                       |

Must not: a row of the list over "Planen", the pill, the X or the status
bar.
Phone only: whether one sees at once that the list goes on.

### K142 – The pot weight is checked when I am done typing
Source: finding 26 (with the first digit at once red "Nicht schwerer als
der leere Behälter", while still typing; "Planen" vanished and came back;
the dock grew twice and almost covered the table); proposal.
Given: "Chili sin Carne", weighed in its pot, empty pot 646 g (K111); the
field "Topf auf der Waage" is open.

| I do                                         | Error line | Main button and "Planen" |
| -------------------------------------------- | ---------- | ------------------------ |
| type 7                                       | none       | both stay where they are, locked |
| type 7, 9 (79)                               | none       | stay, locked             |
| type 7, 9, 1 (791)                           | none       | stay, can be tapped      |
| type 5, 0, 0 and press the keyboard's done key | "Nicht schwerer als der leere Topf" (K143) | stay, locked |
| type 5, 0, 0 and leave the field (tap the number) | the same | the same               |
| type 5, 0, 0 and wait one second             | none (changed 2026-12-25, finding 9) | locked     |
| type 5, 0, 0 and wait three seconds          | "Nicht schwerer als der leere Topf" | locked     |
| type 7, 1, wait two seconds, type 6 (716)    | none       | can be tapped            |
| after the error, delete the digits and type 8, 0, 0 | stays until the weight is heavier than 646 g; at 800 it is gone | locked until then; at 800 both can be tapped |
| after the error, empty the field                | gone; the page is as before weighing (code review 2026-12-24, correction) | can be tapped, as with an empty field today |

Rule: while I type, no error line shows; it shows only after the done key,
after leaving the field, or after three seconds without a key. A weight not
heavier than the empty pot can never be saved: the main button and the
arrow of "Planen" are locked meanwhile, as in K109, also before the error
shows.
(Changed 2026-12-25, second phone test, finding 9: one second was too short
for slow typing, red came between the digits, shot l2-72; session proposal
2026-12-25, user may object. Retired: "after one second without a key".)
And: "Planen" never vanishes while I type; it stays in its place, locked
or not.
And: the dock does not change its height with each key; it changes only
when a line comes or goes: the error line, or the lines with the result of
a valid weight ("– leerer Topf 646 g = 70 g im Topf" and the line below
it). (Changed 2026-12-25, finding 10: with a valid weight the dock grows by
these lines, shot l2-79; retired: "it may change only when the error line
comes or goes".) When it changes, the page keeps the kcal and the macros
in sight (K151).
And: the error line "Nicht schwerer als der leere Topf" stands under the
field, in the app's error colour (theme F1, F3). The reminder above the
field ("Seit dem letzten Wiegen kann Wasser verdunstet sein. …") stays where
it is, also while the error line shows. When the error line shows is
unchanged (the table and rule above). (Changed 2026-12-28, User 2026-12-28
"Ja passt" to the pictures of the example fields; before: the error line
took the place of the reminder above the field, in the colour of "fast
leer", so the dock did not grow by it, orchestrator, render of 2026-12-24.)
Must not: the error line above the field or in the place of the reminder.
(Changed 2026-12-25: the head scrolls with the page now, K128; that the
words "Fett", "Kohlenhydrate" and "Eiweiß" stay readable with the keyboard
open is K150 and K151. Retired: "and the head stays whole".)

The keyboard while I type the pot weight (changed 2026-12-25, second phone
test, finding 8, a bug seen twice: with the red line shown I typed on until
the weight was valid, 71, a pause, 6, and the keyboard closed by itself in
the middle of typing, shots l2-82, l2-83):

| I do                                                                  | The keyboard                                   |
| --------------------------------------------------------------------- | ---------------------------------------------- |
| type 7, 1, 6 (716), the weight becomes valid                          | stays open, with the pot field                 |
| type 5, 0, 0, wait until the error line shows, then delete and type 7, 1, wait, 6 | stays open, with the pot field, also when the error line goes |
| the error line comes or goes while I type                             | stays open, with the pot field                 |
| press the keyboard's next or done key                                 | moves to the number (K111)                     |

Must not: the keyboard closes or leaves the pot field by itself while I
type, with or without an error line shown before.

A tap into the filled pot field (changed 2026-12-25, second phone test,
finding 11: the number was not selected, new digits landed in the middle,
"71616", shots l2-75, l2-76; the amount field selects all, K103):

| Pot field before I tap it | Keys I press | Pot field after |
| ------------------------- | ------------ | --------------- |
| "716"                     | 8, 0, 0      | 800             |
| "716"                     | delete       | empty           |
| empty                     | 7, 1, 6      | 716             |

Then: a tap into the filled field selects its whole number, as K103 does
for the number in the dock; typing replaces it.
Must not: "71616" or "716800" after typing into a tapped pot field.

### K143 (Look): "Topf auf der Waage" is a filled field with "g"
Source: finding 27 (empty, the field was only a line without "g" and did
not look like a field; at the top "Topf", in the red line "Behälter");
orchestrator 2026-12-24; Input fields 2026-12-23 (user "1, gefüllt", as
K119); the word: proposal ("Topf" stands in 23 German texts of the app,
"Behälter" in 4, all of them in the cookbook).
Then: the field of "Topf auf der Waage", on the eat page of a cooked meal
and in "Gewicht ändern", looks as K119 says (filled, corners 12, the line
per state), and shows "g" after the number, also when empty.
And: the page uses one word for the pot: the error line reads "Nicht
schwerer als der leere Topf" (English: "Not heavier than the empty pot").
The cookbook keeps "Behälter" where it says it today.
Must not: a field drawn only as a line; "g" only after the first digit;
"Topf" and "Behälter" on the same page.
And (changed 2026-12-25, second phone test, finding 6: in the empty field
the "g" sat a little below the middle, shot l2-54; orchestrator
2026-12-25): the "g" stands at the same height in the
empty and in the filled field, centred in the field as in the filled one,
at text size 1.0 and 2.0.
Must not: the "g" moves up or down when the first digit is typed or the
last one deleted.

### K144 – A cancelled dialog leaves the keyboard as it was
Source: finding 24 (after "Abbrechen" in "Gewicht ändern" the keyboard
opened again, though it was closed before); proposal for the other dialogs.
Rule: a dialog or sheet opened from a head page ("Gewicht ändern", the bin's
question K113, the X question D6, the delete question of K147) that I close
without the deed (its safe button, e.g. "Behalten"; "Abbrechen" where the
dialog has one; system back; a tap beside it) leaves the keyboard as it was
before it opened.

| Before the dialog                    | After closing it without the deed          |
| ------------------------------------ | ------------------------------------------ |
| keyboard closed, number at rest (K138) | keyboard closed, number at rest          |
| keyboard open for the number         | keyboard open for the number, its text as before |

Must not: the keyboard opening by itself after a dialog closed.

### K145 – No inedible share for food measured in ml
Source: finding 36 ("Nicht essbaren Anteil abziehen" also showed for milk,
which makes no sense); user rule 2026-12 (no word lists in matchers);
proposal.
Rule: "Nicht essbaren Anteil abziehen" (K118) shows only for food measured
in grams. Which food has a peel is not guessed from its name.

| Food                                       | "Nicht essbaren Anteil abziehen" |
| ------------------------------------------ | -------------------------------- |
| Vorrat "Milch", 1000 ml                    | not shown                        |
| search "Orangensaft", measured in ml       | not shown                        |
| Vorrat "Banane", in grams                  | shown, as today                  |
| Vorrat "Speisequark", in grams             | shown, as today (no guess by name) |
| an entry that already has an inedible share | shown with its value, as today  |

### K146 – Numbers follow the language; portions read "x von y"
Source: orchestrator 2026-12-24 (on a diary entry of a meal "133.3 g" with
a point; "1/3 Portionen"); diary K60 ("x von y Portionen"); the Vorrat rows
("1 von 3 Portionen"); proposal.
Rule: every number with decimals on a head page uses the decimal mark of the
app's language, also in the ingredient list, the line under the name and
the table header. Thousands marks stay as each criterion gives them (kcal
"3.480 kcal", K127; grams as today). A count of portions reads "<x> von <y>
Portionen" (English "<x> of <y> portions"), never with a slash.

| Where                                        | German             | English           |
| -------------------------------------------- | ------------------ | ----------------- |
| ingredient row of a meal entry, 133,3 g      | "133,3 g"          | "133.3 g"         |
| a meal entry eaten as one of three portions  | "1 von 3 Portionen" | "1 of 3 portions" |
| two of four portions                         | "2 von 4 Portionen" | "2 of 4 portions" |
| one and a half of four portions              | "1,5 von 4 Portionen" | "1.5 of 4 portions" |

And: the diary list shows the same "x von y Portionen" for such an entry
(diary R7 gives "1/3 Portionen" as an example; it now reads "1 von 3
Portionen").
Must not: "133.3 g" in German; "1/3 Portionen".

### K147 – An own portion can be deleted from the list
Source: finding 10; user 2026-12-24 ("ja, löschbar", to the question
whether own portions can be deleted in the list, with a question before
it); the how: proposal.
Given: "Haferflocken" with my own portion "Schüssel" of 250 g (K108) and the
product's portion "Portion" of 40 g.
Then: in the open portion list the row "Schüssel (250 g)" has a small X at
its right end; "Portion (40 g)" has none.
When: I tap the X.
Then: the app's confirmation dialog opens (decision Dialog, C6–C10 of
`lib/core/widgets`): the title "„Schüssel (250 g)“ löschen?", under it the
sentence "Wir nehmen die Portion aus deiner Liste. Dein Tagebuch bleibt,
wie es ist." (proposal), left "Löschen", right "Behalten" (English:
"Delete “Schüssel (250 g)”?", "We take the portion off your list. Your
diary stays as it is.", "Delete", "Keep").
When: I tap "Löschen".
Then: the row is gone, the list stays open, and "Schüssel" no longer shows
for this food on any page.
When: I tap "Behalten" instead.
Then: nothing changes; the list stays open (K144).
Where the list stands afterwards (changed 2026-12-25, second phone test,
finding 3: after "Behalten" the list stood at its very bottom and the own
portion was scrolled out of sight, shot l2-29; orchestrator 2026-12-25;
system back and the row moving up: session proposal 2026-12-25, user may
object):

| I tap      | The open list afterwards                                                    |
| ---------- | --------------------------------------------------------------------------- |
| "Behalten" | stands where it stood before the X; the row "Schüssel (250 g)" in sight     |
| "Löschen"  | keeps its place; the rows that stood below "Schüssel" move up by one row     |
| system back or a tap beside the dialog | as "Behalten"                                   |

Must not: the list jumps to its top or its bottom after the dialog
closes.
When: the delete fails for another reason than a missing connection
(proposal).
Then: the row comes back and the message "Portion konnte nicht gelöscht
werden" (English "Couldn't delete the portion") shows where I can read
it, not hidden behind the open list or the keyboard.
(Changed 2026-12-24, orchestrator: the dialog follows the older decision
Dialog; before it had "Abbrechen" and no sentence.)
Must not: a button "Abbrechen" in this dialog.

| Case                                                   | What happens                                               |
| ------------------------------------------------------ | ---------------------------------------------------------- |
| the field reads "Schüssel (250 g)", 2                  | the field becomes "Gramm" with 500, so the amount stays (ml for a drink) |
| "Eier", 10 Stück, no weight per piece; my "Stück (60 g)" is the only weight; the field reads it, 2 | the field becomes "Stück" (no weight) with 2, not 120; the main button stays tappable (code review 2026-12-24, correction) |
| "Zuletzt" was 1 "Schüssel" (250 g)                     | "Zuletzt (250 g)" stays; it is an amount, not the portion  |
| diary entries counted as 2× "Schüssel"                 | unchanged: they keep their text and their grams            |
| plans with "Schüssel"                                  | unchanged, as diary entries                                |
| no connection                                          | the row goes at once; the delete reaches the server later, as the saving of a portion does |
| my other phone                                         | the portion is gone there too, after it syncs             |
| another member of the household                        | nothing changes: own portions belong to me alone, they never saw it |
| I make "Schüssel" again with "+ Neue Portion", 300 g   | a new "Schüssel (300 g)"; the old 250 g does not come back |

Rows without an X: "Gramm", "Milliliter", "Stück" and package rows,
"Zuletzt", "Alles", "+ Neue Portion", the product's or the shared portions
of a food, and the rows of a cooked meal ("Portion", "Topf", "Anders
teilen").
Must not: a delete without the question; an X on a portion I did not make.

### K148 (Look): The number in the dock shows whole
Source: render 2026-12-25 (at text size 2.0, 360 wide, "150" showed as
"L50"); K116 ("the number its whole value"); proposal, user may object.
Applies to: the number in the dock (K104) on every page that has it.
Then: a number of up to 5 characters ("150", "1200", "12,5", "133,3") shows
whole at text sizes 1.0, 1.3 and 2.0, on a phone 320 or 360 wide. Its digits
get smaller only as far as needed; at text size 1.0 a number that fits
looks as before. Only "133,3" on 320 wide did not fit there and gets a
little smaller.
And: the field keeps its height and width, and the portion field beside it
stays as it is; typing, the cursor and "a tap selects all" work as before.
Must not: a digit cut at an edge of the field; a field that gets lower when
its digits get smaller.

## Alle Nährwerte eines Gerichts im Tagebuch (2026-12-25)

Source for this section: the second phone test of #1062, finding 13 (user:
"wieso werden nicht alle nährwerte angezeigt"; the entry of a cooked meal
showed only Brennwert, Fett, Kohlenhydrate and Eiweiß), and the user rule of
2026-12-25, verbatim: "in der gesamten app sollen immer alle nährwerte
mitwandern von scan/suche bis zum essen is tagebuch"; the check of the ways
in `essen-seite-mocks/naehrwerte-wege.md` (2026-12-25: scan, search, Vorrat,
own product, collected foods, plan of one food, "Nochmal eintragen", "Mahlzeit
kopieren", amount changed, receipt and "Produkt ersetzen" already carry all
values; the meal from the Vorrat and Kombinieren straight into the diary do
not); orchestrator 2026-12-25 (what a meal entry carries, "mind.", old
entries, the AI chef's meal, a reminder). Rows marked "proposal" are session
proposals of 2026-12-25; the user may object.
Words: **all values** are the rows of the nutrition table of the eat page
(K62, K97): Brennwert, Fett, davon gesättigte Fettsäuren, davon mehrfach
ungesättigte Fettsäuren, Kohlenhydrate, davon Zucker, Ballaststoffe,
Eiweiß, Salz. A **minimum** is a value that some ingredient of the meal
lacks: the table adds up the ingredients that list it and shows "mind."
before it (diary M31, features.md).
The diary side (the entry page, the plan page, copies, totals) is in
`lib/features/diary/CRITERIA.md`, AM8 and M31.

### K152 – The diary entry of a meal carries every value the eat page showed
Source: finding 13 and the user rule of 2026-12-25 (above); orchestrator
2026-12-25.
Given: the cooked meal "Banane Apfel + Banane" in the Vorrat, 2 portions of
70 g; one ingredient lists no Ballaststoffe, none lists mehrfach ungesättigte
Fettsäuren. Its eat page shows for "Portion (70 g)", 1 (shot l2-55):
Brennwert 54 kcal, Fett 0,3 g, davon gesättigte Fettsäuren 0,1 g,
Kohlenhydrate 10,8 g, davon Zucker 9,5 g, Ballaststoffe "mind. 0,2 g",
Eiweiß 0,8 g, Salz 0 g.
When: I tap "Ins Tagebuch".
Then: the diary entry keeps all these values; its table shows the same rows
with the same numbers, Ballaststoffe as "mind. 0,2 g".

A meal to build in a test (session proposal 2026-12-25, user may object):
"Skyr mit Hafer", 2 portions of 150 g, from these two ingredients (values
per 100 g; "–" = the food does not list it):

| Ingredient          | Amount | kcal | Fett  | ges. Fetts. | mehrf. unges. | KH   | Zucker | Ballaststoffe | Eiweiß | Salz  |
| ------------------- | ------ | ---- | ----- | ----------- | ------------- | ---- | ------ | ------------- | ------ | ----- |
| Skyr Natur          | 200 g  | 63   | 0,2 g | 0,1 g       | –             | 4 g  | 4 g    | –             | 11 g   | 0,1 g |
| Haferflocken        | 100 g  | 370  | 7 g   | 1,2 g       | –             | 59 g | 1 g    | 10 g          | 13 g   | 0 g   |

| Eaten                 | kcal | Fett  | ges. Fetts. | KH     | Zucker | Ballaststoffe  | Eiweiß | Salz  | mehrf. unges.  |
| --------------------- | ---- | ----- | ----------- | ------ | ------ | -------------- | ------ | ----- | -------------- |
| 1 "Portion (150 g)"   | 248  | 3,7 g | 0,7 g       | 33,5 g | 4,5 g  | "mind. 5 g"    | 17,5 g | 0,1 g | no row         |
| 2 "Portion (150 g)"   | 496  | 7,4 g | 1,4 g       | 67 g   | 9 g    | "mind. 10 g"   | 35 g   | 0,2 g | no row         |
| "Gramm", 60           | 99   | 1,5 g | 0,3 g       | 13,4 g | 1,8 g  | "mind. 2 g"    | 7 g    | 0 g   | no row         |

The entry shows the same as the eat page for that amount; the numbers are
rounded as K97 says.
Must not: a value that the eat page showed is missing on the entry; a
minimum shows on the entry as an exact value.
And: a value that no ingredient lists (here mehrfach ungesättigte
Fettsäuren) shows on the entry as the eat page shows it, which today is no
row (session proposal 2026-12-25, user may object, from shot l2-55).

One row per way the entry or plan of a meal comes to exist:

| Way                                                                                   | The entry or plan carries                                                    | Source |
| ------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------- | ------ |
| a cooked meal eaten from its eat page: from the Vorrat, the cookbook, or diary "Essen" → from the Vorrat | all values of the eaten amount, minimums with "mind.", as the eat page showed | orchestrator 2026-12-25 |
| the same meal, made with the cooking mode, "Gericht fertigstellen", Kombinieren and "In Vorrat", or the selection and the check mark (K12) | the same (it lies in the Vorrat as a cooked meal, the row above) | user rule 2026-12-25 |
| the same page, "Planen" for one day, or the arrow for several days (K35)              | the same, on each plan                                                       | orchestrator 2026-12-25 |
| Kombinieren, "Mahlzeit ins Tagebuch" (the meal goes straight into the diary)          | all values of the meal as its table shows them, minimums with "mind."; a value one food lacks no longer vanishes | orchestrator 2026-12-25; `naehrwerte-wege.md` gap 2 |
| the plan page of a meal plan: portions changed, "Plan speichern" (diary AM4)          | all values of the new portions, minimums with "mind."                         | proposal |
| a meal plan eaten with "Wie geplant gegessen" or "Alle essen", the meal still there   | all values of the meal as it is then, minimums with "mind." (it is eaten as on its eat page) | proposal |
| a meal plan eaten as planned when its meal can no longer give the portions, or a plan made before "Anders teilen" (K86) | the plan's own values, all of them, "mind." included          | proposal; K86 (a plan keeps its values) |
| a plan of a meal with open recipe rows ("1 Zeile offen")                              | no values: it stays a reminder without kcal (K111)                            | orchestrator 2026-12-25 |
| the same plan once every recipe row is filled                                         | all values of the meal, minimums with "mind."                                 | proposal |
| a Vorlage planned from the cookbook (its foods are Vorrat items)                      | all values of those items, minimums with "mind."                              | proposal |
| a recipe planned from the cookbook, never cooked                                      | the values of the recipe's estimate (cookbook_new P2), never values of Vorrat items found by name; kcal, Fett, Kohlenhydrate and Eiweiß only when the estimate has no other values | cookbook_new P2; User 2026-11-18 (#987); `naehrwerte-wege.md` |
| a recipe planned from the cookbook, cooked before                                     | the values of its last cooking (cookbook_new P2, LK2, LK3), minimums with "mind." | cookbook_new P2, LK3; User 2026-12-23 (5) |
Changed 2026-12-26: the row "a recipe planned from the cookbook whose
ingredients have Vorrat items" (proposal 2026-12-25) went against
cookbook_new P2 (before the first cooking a recipe plan takes the estimate,
never Vorrat items; after cooking, the last cooking's values). It now
covers a planned Vorlage only; recipes follow P2.
| a meal from the AI chef without ingredients                                           | kcal, Fett, Kohlenhydrate and Eiweiß only, as today                           | orchestrator 2026-12-25 |

And: entries and plans saved before this change stay as they are: no
values are added to them, and they show no "mind." (orchestrator
2026-12-25).
Not covered: an ingredient that lacks kcal or a macro. How such a meal
counts its kcal and macros is not decided here (the check in
`naehrwerte-wege.md` left it open: a missing value may be counted as 0);
the eat page shows "–" for it (K127, diary M31).
Not covered: foods whose values are missing at the source (quick entry, AI
recipe, the AI estimate without mehrfach ungesättigte Fettsäuren); they keep
what they have (`naehrwerte-wege.md`, a step of its own).

### K153 – A share given back keeps the values the food has in the Vorrat now
Source: User 2026-12-26 ("Ja, anfangen", on finding 2 of the architecture
review 2026-12-25); proposal 2026-12-26, user may object, for the setup,
the numbers and the row of a food no longer in the Vorrat (as today).
Given: the Vorrat holds the AI estimate "Linsen-Dal", 500 g, at "normal":
120 kcal per 100 g. I cook the meal "Linsensuppe" with 4 portions from
200 g "Linsen-Dal" and 100 g "Karotten"; the Vorrat "Linsen-Dal" holds
300 g. Then I change "Linsen-Dal" on its eat page from "normal" to
"reichhaltig": 160 kcal per 100 g. No portion is eaten, unless the row says
so.
| What gives the share of "Linsen-Dal" back                                   | Vorrat "Linsen-Dal" after it                          | Meal "Linsensuppe" after it                                |
| --------------------------------------------------------------------------- | ----------------------------------------------------- | ---------------------------------------------------------- |
| "Auflösen" on the meal's page, then "Auflösen" (K60)                         | 500 g, "reichhaltig", 160 kcal per 100 g              | gone                                                       |
| the same after 2 of the 4 portions were eaten                               | 400 g (100 g back), "reichhaltig", 160 kcal per 100 g | gone                                                       |
| "Zuordnung entfernen" of "Linsen-Dal" on the meal's page (K18)               | 500 g, "reichhaltig", 160 kcal per 100 g              | without "Linsen-Dal", its row open again                   |
| in the meal editor I tap the x of "Linsen-Dal" and save                      | 500 g, "reichhaltig", 160 kcal per 100 g              | without "Linsen-Dal", its row open again                   |
| in the meal editor I only rename the meal "Linsensuppe scharf" and save      | 300 g, "reichhaltig", 160 kcal per 100 g              | "Linsen-Dal" 200 g counted at 240 kcal, as before          |
| in the meal editor I move "Linsen-Dal" to 150 g and save                     | 350 g, "reichhaltig", 160 kcal per 100 g              | "Linsen-Dal" 150 g counted at 180 kcal                     |
| the same, then "Rückgängig" right after the save (K25)                       | 300 g, "reichhaltig", 160 kcal per 100 g              | "Linsen-Dal" 200 g counted at 240 kcal, as before the edit |
| the meal is still in the pot; I discard it with "Mahlzeit verwerfen?"        | 500 g, "reichhaltig", 160 kcal per 100 g              | gone                                                       |
| I took all 300 g "Linsen-Dal" out of the Vorrat first, then "Auflösen"       | back with 200 g, "normal", 120 kcal per 100 g: the values the meal holds, as today | gone                          |
Then: a food that is still in the Vorrat keeps every value it has there now
(kcal, fat, carbs, protein and all other nutrients, and its choice
"reichhaltig"); only its amount grows by the share given back.
And: the meal counts "Linsen-Dal" at 120 kcal per 100 g in every row where
it keeps it; giving a share back never changes the meal's own values.
And: a food added only for a meal in the pot is still deleted when that meal
is discarded, as today.
Must not: the Vorrat food says "reichhaltig" but has the values of
"normal"; any value of a food still in the Vorrat goes back to what it was
when the meal was cooked.

## Keine Lineale mehr: Kombinieren und "Gericht bearbeiten" (#1062, 2026-12-26)

Sources used below:

- **User 2026-12-26**: „braucht kein lineal mehr. alle lineale sollen aus
  dem appcode raus. eine normale anagbe ist der weg.“
- **Issue #1062**, comment 8095673100: the last two amount rulers leave the
  app (Kombinieren and the meal editor), and the meal editor shows
  "Zwiebel 1 Stk", not "1000 Stk".
- **Finding 2026-12-26** (#1062): the meal editor shows an ingredient
  counted in pieces as thousandths ("1000 Stk" for one onion).
- **Proposal 2026-12-26** = the session's proposals, user may object: the
  look of the field, how it opens and closes, the texts under a wrong
  number in the meal editor.
- K119, K120 for the look of a filled field; K60 for foods made only for
  the cooking; K61 for leaving the editor; K104 for system back with the
  keyboard open.

The two pages: the rows of a meal I combine on the eat page ("Mit anderem
Lebensmittel kombinieren", **Kombinieren**) and the meal editor of a meal in
the Vorrat ("Gericht bearbeiten", **meal editor**).

### K158 – One amount field under the tapped row, on Kombinieren and in the meal editor
(Renumbered 2026-12-26 from K153, which master gave to another criterion first.)
Source: User 2026-12-26; issue #1062; proposal 2026-12-26 (look, opening,
closing), user may object.
Given: Kombinieren with "Reis" 125 g and "Linsen" 80 g; and the meal editor
of "Linsensuppe" with "Linsen" 200 g and "Karotten" 150 g. Each step runs
on both pages, with the foods of that page.
| I do                                                    | Then                                                                                   |
| ------------------------------------------------------- | -------------------------------------------------------------------------------------- |
| tap the row "Linsen"                                    | under it stands one number field with its amount ("80" or "200") and "g"; the keyboard is open and the number is selected |
| type "9" right after opening                            | the field shows "9": typing replaced the number                                        |
| tap the amount of the row "Linsen" (closed row)         | the same as a tap on the row                                                           |
| tap the open row "Linsen" again                         | the field closes; the row shows its amount                                             |
| tap the row "Karotten" (or "Reis") while "Linsen" is open | the field of "Linsen" closes; the field of the tapped row opens as above              |
And: one row is open at a time.
And: a food kept in ml shows "ml" in place of "g".
Look: the field is filled, corners 12, a fine line, a green line with focus,
a red line with an error, in the colours of K119; its fill stands out from
the background behind it with the contrast limits of K119, in light and
dark mode. The unit stands on the baseline of the number, directly behind
it after one space, as K120 and theme F11 (changed 2026-12-27: before, at
the right end of the field).
And at text size 2.0 on a 360 × 640 screen: nothing is cut and nothing
overflows; the number and the unit stay whole and readable; the open field
stands above the keyboard, not behind it.
Must not: a ruler, on either page; a field drawn only as a line under the
text; a portion list or a "− 1 +" row under the row; a field under a row
that is not tapped.
Phone only: how typing feels and whether the fill reads clearly in light
mode.

### K154 – A typed amount changes the row and the totals at once; the limits stay
Source: User 2026-12-26; issue #1062; issue #903 and K18 for the shared
limit; the limits of Kombinieren as today (brief 2026-12-26).
Given: the meal editor with the common setup of K17–K20 ("Mehl" 100 g and
"Mehl" 50 g from one Vorrat item, 50 g left in it).
| I type                                                           | Then                                                                                   |
| ---------------------------------------------------------------- | -------------------------------------------------------------------------------------- |
| 120 into the 100 g one                                           | at once, before I close the field: the row shows 120 g with the kcal and macros of 120 g; the meal's totals count 120 g; the 50 g one stays as it is |
| 150 into the 100 g one                                           | 150 g is taken (100 g the meal took plus 50 g in the Vorrat)                            |
| 130 into the 100 g one, then open the 50 g one and type 70       | 70 g is taken: the 50 g one may grow by the 20 g the other one left                     |
| 130 into the 100 g one, then 71 into the 50 g one                | 71 is too much (K155)                                                                  |
And on Kombinieren: a typed amount changes the row's second line, the
macros in the head (K127) and the table at once, as before; the largest
amount a food takes stays as today; a typed "37,5" stays in the field
while the food takes 38 g and its values are those of 38 g.
And: a food of the meal made only for the cooking (K60) keeps the limit it
has today and takes nothing from the Vorrat.
A number the food cannot take, or an empty field, puts the row back to
its amount from opening the field (K155), on both pages.
Must not: the amount changes only when the field closes; the other row of
the same Vorrat item changes.

### K155 – A number the food cannot take shows a message under the row in the meal editor
Source: brief 2026-12-26 (no silent change of what I typed; as Kombinieren
does today); texts: proposal 2026-12-26, user may object.
Given: the meal editor with the common setup of K17–K20; the field of the
100 g "Mehl" is open (largest amount 150 g).
| I type        | Text under the row              | The row shows and saving takes |
| ------------- | ------------------------------- | ------------------------------ |
| 120           | none                            | 120 g                          |
| 0             | "Bitte gültige Zahlen eingeben." | 100 g (the amount before typing) |
| only ","      | "Bitte gültige Zahlen eingeben." | 100 g                          |
| 151           | "Nur noch 150 g da."             | 100 g                          |
| 120, then 151 (in one go, without closing) | "Nur noch 150 g da." | 100 g (the amount when I opened the field) |
| 120, close the row, open it again, then 151 | "Nur noch 150 g da." | 120 g                    |
| 120,4         | none; the field keeps "120,4"   | 120 g                          |
| 120, then delete digit by digit (12, 1, empty) | none | 100 g, not 1 g; once I close the row or leave the field, the field shows "100" again |
Rule: digits arrive one by one, so the row follows every number the food
takes while I type. A number it cannot take, or an empty field, puts the
row back to the amount it had when I opened the field, never to a part of
what I typed (such as 15 g on the way to 151, or 1 g on the way to empty).
Then: the text stands under the row while the wrong number stands in the
field and goes as soon as the field holds a number the food takes.
And: the field keeps what I typed; the app never changes my typed number
by itself while I type.
And: a food made only for the cooking (K60) shows "Bitte gültige Zahlen
eingeben." when the number is above its limit, because nothing of it lies
in the Vorrat (proposal 2026-12-26, user may object).
And on Kombinieren: a wrong number shows a text under the row and the food
goes back to the amount it had when I opened the field, as today. The text
is the meal editor's (source: phone test 2026-12-26): more than the Vorrat
has shows "Nur noch 250 g da." (999 typed with 250 g there); 0, only ","
and other unusable input show "Bitte gültige Zahlen eingeben.". A food
found by search has no limit from the Vorrat, so above its limit it shows
"Bitte gültige Zahlen eingeben.". An empty field does the same, with no
text: "120" deleted digit by
digit leaves the food at its amount from opening, not at 1 g. (Proposal
2026-12-26, user may object; bug found by reading: today an emptied field
leaves the food at the last digit that stood there.) This rule on
Kombinieren is for picked foods; the food whose page it is (the hub item)
keeps today's behaviour, where its empty or wrong amount is the page's own,
except for its text above its stock (K162).
Changed 2026-12-28 (#1062): the start food said "Bitte gültige Zahlen
eingeben." above its stock; its text is now K162.
Must not: the row jumps to the largest amount; the text "Nur noch … da."
for a number below the limit; an error for an empty field.

### K162 – On Kombinieren the start food above its stock says "Nur noch … da."
Source: issue #1062, bug of 2026-12-26 (the start food said "Bitte gültige
Zahlen eingeben." above its stock, the picked foods "Nur noch … da.");
orchestrator brief 2026-12-28; the text as K155; the rows "Eier" and "4
entered on the eat page": proposal 2026-12-28, user may object.
Given: Kombinieren started from the eat page of a Vorrat item (the start
food) with "Haferflocken" picked. I enter the start food's amount, then
tap "In Vorrat" or "Mahlzeit ins Tagebuch".
| Start food                                  | Its amount                                              | Text                              |
| ------------------------------------------- | ------------------------------------------------------- | --------------------------------- |
| "Skyr", 500 g left                          | 600 typed into its row                                  | "Nur noch 500 g da."              |
| "Skyr", 500 g left                          | 501 typed into its row                                  | "Nur noch 500 g da."              |
| "Skyr", 500 g left                          | 500 typed into its row                                  | none; the meal is saved           |
| "Milch", 1000 ml left                       | 1200 typed into its row                                 | "Nur noch 1000 ml da."            |
| "Banane", 500 g left, 150 g with 30 g inedible entered on its eat page | 600 typed into its row (the inedible part is gone, K157) | "Nur noch 500 g da." |
| "Skyr", 500 g left                          | 600 g entered on its eat page, carried in (K157)        | "Nur noch 500 g da."              |
| "Eier", 3 Stück left, in pieces (no field, K156) | 4 entered on its eat page, carried in (K157)       | "In Vorrat" stays locked, as today (the dock says "Nur noch 3 Stück da", K109): a tap does nothing and brings no row text; a tap on "Mahlzeit ins Tagebuch" shows "Nur noch 3 Stk da." in the row |
| "Skyr", 500 g left                          | 0 typed into its row                                    | "Bitte gültige Zahlen eingeben."  |
| "Skyr", 500 g left                          | only "," typed into its row                             | "Bitte gültige Zahlen eingeben."  |
| "Skyr", 500 g left                          | its field emptied                                       | "Bitte gültige Zahlen eingeben."  |
The amount in "Nur noch … da." is what the item has left, with its unit,
in the format of K81, as in K155 and K74.
And: only the text changes. As today, the text comes when I tap "In Vorrat"
or "Mahlzeit ins Tagebuch", not while I type (for a start food in pieces,
whose "In Vorrat" is locked, only "Mahlzeit ins Tagebuch"; changed
2026-12-28: proposal 2026-12-28, user may object, after the builder showed
that the dock and its lock stay for pieces); it stands where the start
food's error stands today; nothing is saved and the page stays open; the
field keeps what I typed; the row and the totals stay as today; the start
food does not go back to its amount from opening the field.
And: the text goes as soon as I type an amount the start food can take, e.g.
"450" after "600" with 500 g left.
Not covered: a start food without a stock limit; the start food is always
a Vorrat item with a stock.
Must not: "Bitte gültige Zahlen eingeben." for an amount above the stock;
"Nur noch … da." for 0, only "," or an empty field.

### K156 – An ingredient in pieces shows its count, and has no field
Source: finding 2026-12-26 (#1062); issue #1062 ("Zwiebel 1 Stk", not
"1000 Stk"); the format "0,5 Stk": K81.
Given: a meal "Gulasch" in the Vorrat that holds "Zwiebel" from a Vorrat
item kept in pieces. I open its meal editor.
| How "Zwiebel" came into the meal                                         | Meal editor shows |
| ------------------------------------------------------------------------ | ----------------- |
| 1 onion, cooked in the cooking mode and finished with "Gericht fertigstellen" | "Zwiebel 1 Stk"  |
| half an onion, the same way                                              | "Zwiebel 0,5 Stk" |
| 1 onion, cooked again from the recipe page of the cookbook               | "Zwiebel 1 Stk"   |
| 1 onion as the page's own food: Kombinieren started from the eat page of "Zwiebel", put in the Vorrat ("In Vorrat") | "Zwiebel 1 Stk" |
| 1 onion, filling an open row with "Zutat ergänzen" → "Zeile füllen"      | "Zwiebel 1 Stk"   |
Not a way in: "+ Lebensmittel hinzufügen" in the meal editor and the foods
added on Kombinieren offer only foods in g or ml, as today (changed
2026-12-26: the row "2 onions, added in the meal editor" is dropped).
And: a tap on the row or the amount of a food in pieces opens nothing, on
both pages, as today; its x works as today.
And: saving the meal without a change to "Zwiebel" keeps exactly its
amount; the Vorrat item "Zwiebel" stays as it was.
Must not: "1000 Stk", "500 Stk" or any count in thousandths, in the editor
or on the meal's detail page after saving.

### K157 – Entered amounts survive the way into Kombinieren
Source: phone test 2026-12-26, handed over by the orchestrator (eat page:
200 g entered, "Kombinieren", there 500 g again); the loss came from a
technical simplification of #654 ("Amounts entered on the hub are not
kept", features.md), never a user decision. Details: proposal 2026-12-26,
user may object.
Given: "Skyr" with 500 g in the Vorrat; on its eat page I enter 200 g and
tap "Mit anderem Lebensmittel kombinieren".
| What I do next                                                                 | Kombinieren shows                                                     |
| ------------------------------------------------------------------------------ | --------------------------------------------------------------------- |
| pick "Haferflocken" in the Vorrat, confirm                                     | "Skyr" 200 g; "Haferflocken" at its default amount, as today          |
| the same, but I had picked a portion (e.g. "1 Becher (150 g)") or entered an inedible part on the eat page | "Skyr" counts the same amount as on the eat page |
| the same, but the field on the eat page was empty or held no valid number      | "Skyr" at its default amount                                          |
| on Kombinieren, set "Haferflocken" to 60 g, then "+ Lebensmittel hinzufügen", pick "Milch" in the Vorrat, confirm | "Skyr" 200 g, "Haferflocken" 60 g, "Milch" at its default amount; foods from the catalogue keep their amounts, as today |
| in the Vorrat, deselect "Haferflocken" and select it again, confirm            | "Skyr" 200 g; "Haferflocken" at its default amount                     |
| close Kombinieren with X or back (back to the selection, as today, #728), confirm again | the amounts that came with the selection: "Skyr" 200 g             |
| end the selection, then start a new one with a long press, confirm             | every food at its default amount, as today                             |
| before I confirm, "Skyr" drops to 150 g in the Vorrat                          | "Skyr" at its default amount                                          |
And: a deselected food forgets its amount; ending the selection forgets all
amounts.
And, for an inedible part (review finding 2026-12-26; proposal 2026-12-26,
user may object; the other foods of a meal have no inedible part either):
"Banane" 150 g, 30 g of it inedible, comes into Kombinieren as the page's
own food with the values of 120 g. When I type 20 into its row there, 20 g
count whole and the inedible part is gone: the row shows the values of
20 g, and "In Vorrat" works.
Must not: an entered amount is written to the Vorrat by this; "Skyr" comes
back with 500 g after I entered 200 g; a button that does nothing and
shows no message.

### K169 – What I enter on the eat page counts, also when the Vorrat loads anew meanwhile
Source: integration test run 52341176154 on master (#473): the eat page
closed with "Mit anderem Lebensmittel kombinieren" and no selection started.
Shown by the tests of this criterion: when the Vorrat loads anew while the eat
page slides in, the list below is built anew, and what the eat page closes with
was dropped without a message. Details: proposal
2026-12-29, user may object.
Given: "Skyr" with 500 g in the Vorrat; I open its eat page from the list and
enter 200 g; the Vorrat loads anew while the page opens.
| What I tap                                 | What happens                                                    |
| ------------------------------------------ | --------------------------------------------------------------- |
| "Mit anderem Lebensmittel kombinieren"     | the selection starts with "Skyr"; Kombinieren shows 200 g (K157) |
| "Ins Tagebuch"                             | 200 g "Skyr" are saved in the diary, once                        |
And: the same when the Vorrat shows tiles, or is grouped by receipt.
Must not: the page closes and nothing happens.

## Look finding of the phone test (2026-12-27)

### K161 (Look) – Wrapped meal chips keep a gap between their rows
Retired 2026-12-29 (diary GP3): no sheet offers meal chips any more.
K161 (Look): In the sheet "Für welche Tage?" with the choice of the meal, where the chips wrap onto more than one line, a gap stands between the lines as between two chips of one line, also at text size 2.0; no chip touches another. The same chips look so wherever the app shows them. Source: phone test 2026-12-27 (at text size 2.0 the rows of chips touch each other).

## Plans of a meal after an open row is filled again (2026-12-28)

Source of this section: phone test of #1062 on 2026-12-28 (after x plus
refill, or "Rückgängig", the meal is complete again, but its plans in the
diary stay on "kcal offen" and count 0). The details of MP2 and MP3:
proposal 2026-12-29, user may object.
Given for all: "Test Pfanne" in the Vorrat with two packs of "Test Passata"
(100 g and 50 g), complete, and planned for two later days.

### MP1 – When the meal is complete again, its plans count again
| What I do                                                                     | Both plans afterwards       |
| ----------------------------------------------------------------------------- | --------------------------- |
| x on "Test Passata" 50 g on the eat page, then "Zeile füllen"                 | the meal's kcal, no "kcal offen" |
| x on it in the meal editor, "Speichern", then "Rückgängig", also at once      | the same                    |
| x on it in the meal editor, "Speichern", then "Zeile füllen"                  | the same                    |
| "Test Passata" 100 g changed to 80 g before, then x on the 50 g row and "Zeile füllen" | the kcal of the meal with 80 g |
| the same three with both rows from one pack                                   | the same                    |
| x and "Zeile füllen" so quickly that the first change is still being saved    | the same                    |

### MP2 – While a row is open, the plans show "kcal offen"
When: I x "Test Passata" 50 g in the meal editor and tap "Speichern".
Then: both plans show "kcal offen" and count 0 kcal, until the row is filled.

### MP3 – Only plans that need it are changed
| What happens                                                                    | The plan                       |
| ------------------------------------------------------------------------------- | ------------------------------ |
| I change an amount in the meal editor, and no row is open before or after       | stays exactly as planned       |
| I delete a plan, or eat it as planned, while the change to the meal is saved    | does not come back             |
| I change a plan while the change to the meal is saved                           | keeps my change                |

## kcal am Bild (#1021, 2026-12-28)

Lists of Vorrat foods show their kcal in the comparison bar under the
picture: the shared piece of `lib/core/widgets/CRITERIA.md` L1 to L15
(roles: L8). The heads of K125 keep their amount bar, unchanged. Sources:

- **Stellen 2026-12-26** = the user's answers to the 40 places of
  `side-session-notes/local_1944b9ec-9af2-4ff2-83a8-86f1f94a1ba3/kcal-am-bild.md`
  ("Ja, alle so", "rest passt"): with the comparison bar place 10 (the
  sheet that asks from which pack, "Gleiche Zeile wie im Vorrat, also
  gleiche Regel"), 11 ("Zutat aus dem Vorrat ergänzen"), 19 (Vorrat list,
  foods: "Der Text „350 kcal/100 g“ fällt weg, er steht jetzt in der
  Leiste"), 20 (Vorrat list, cooked meals: "pro Portion"), 21 (Kacheln:
  "Das Bild ist groß genug, die Kachel bleibt gleich hoch"); without a bar
  place 9 ("Gericht bearbeiten", head) and 22 (Verlauf).
- **Indikator 2026-12-26** = core widgets, section "Two roles of the bar".
- **Proposal 2026-12-28** = this criteria run; the user may object.

### K170 – A Vorrat list row shows the comparison bar; "kcal/100 g" leaves the info line
Source: Stellen 2026-12-26, places 19 and 20; core widgets L8, L12, L13;
product_search_hub K12 for per 100 g or per 100 ml; proposal 2026-12-28 for
the measures, a meal "Im Topf", and the selection mark.
Given: the Vorrat holds "Basmatireis", brand "Reishunger", 650 g of 800 g
left, 350 kcal per 100 g; "Milch 1,5 %", 350 ml left, 47 kcal per 100 ml;
the cooked meal "Chili sin Carne", 3 portions left, 388 kcal per portion.
Then: each row shows at the left the comparison piece, the name, an info
line, and at the right the amount and the package size (K57).
| Row                               | Bar                           | Info line under the name | Right            |
| --------------------------------- | ----------------------------- | ------------------------ | ---------------- |
| "Basmatireis"                     | "350 kcal" over "je 100 g"    | "Reishunger"             | "650 g", "von 800 g" |
| "Milch 1,5 %"                     | "47 kcal" over "je 100 ml"    | as today, without kcal   | "350 ml"         |
| "Chili sin Carne"                 | "388 kcal" over "pro Portion" | as today                 | "3 Portionen"    |
| a food without a kcal value       | no bar (core widgets L13)     | as today, without kcal   | its amount       |
| a cooked meal still "Im Topf"     | no bar: its portion is not set yet (proposal 2026-12-28) | as today | as today |
| a cooked meal with an open row ("Zeile füllen") | no bar: its nutrition is not known, and what is known is not the whole (2026-12-29, user may object) | as today | as today |
| a food with 3480 kcal per 100 g   | "3.480 kcal" over "je 100 g"; every piece of the list as wide (core widgets L12) | as today | its amount |
And: the same row stands in a receipt group of the Vorrat list and in the
list that "Mit anderem Lebensmittel kombinieren" opens to pick a food.
And: the piece has the measures of the search row (core widgets L3 and
L10: 36 + 18 given, so picture about 26 and bar about 28), one width for
the whole list (proposal 2026-12-28).
And: while selecting, the selection mark stays on the picture (K13), never
on the bar (proposal 2026-12-28).
And: a cooked meal kept in pieces shows the kcal of one piece over "pro
Stück", as the app already says it ("{kcal} kcal pro Stück") (Session
2026-12-28, user may object). Its pieces are its portions (K101 "Gekocht ·
6 von 6 Stück"), so the value is the whole meal divided by its pieces,
rounded once.
| Meal                                                                   | Bar                         | Right       |
| ---------------------------------------------------------------------- | --------------------------- | ----------- |
| "Frikadellen", "Ohne Topf", 12 Stück, whole meal 1.552 kcal (4 portions of 388 kcal), none eaten | "129 kcal" over "pro Stück" | as today ("12 Stück") |
| the same, 7 pieces eaten                                               | "129 kcal" over "pro Stück" | as today    |
| "Muffins", 6 Stück, whole meal 1.800 kcal                              | "300 kcal" over "pro Stück" | as today    |
Must not: "pro Portion" on a meal in pieces; 388 kcal (a portion's share)
over "pro Stück".
Must not: "350 kcal/100 g" or any "kcal" in the info line; an amount bar
here.
Phone only: how the list looks with the bars, light and dark.

### K163 – The Kacheln view shows the comparison bar; the tile keeps its height
Source: Stellen 2026-12-26, place 21; core widgets L8, L10.
Then: each tile shows its picture with the comparison bar below it, as K170
says for the row ("350 kcal" over "je 100 g", "388 kcal" over "pro
Portion", none without kcal). The tile is as high as before: picture and bar
together take the room of today's picture (64 high).
| Tile                    | Bar                           | Tile height     |
| ----------------------- | ----------------------------- | --------------- |
| "Basmatireis"           | "350 kcal" over "je 100 g"    | as before       |
| "Chili sin Carne"       | "388 kcal" over "pro Portion" | as before       |
| "Frikadellen", 12 Stück, whole meal 1.552 kcal (K170) | "129 kcal" over "pro Stück" | as before |
| a food without kcal     | none; the picture fills the piece | as before   |
And: a long name still wraps (K55).
Must not: a taller tile; a kcal text elsewhere on the tile.

### K164 – The sheet "Vom Vorrat abziehen?" shows the comparison bar
Source: Stellen 2026-12-26, place 10 (named "Aus welcher Packung?" in the
note: the sheet that asks from which pack the stock comes; "Gleiche Zeile
wie im Vorrat, also gleiche Regel"); core widgets L8.
Given: I eat a food that lies in the Vorrat in several packs, and the sheet
"Vom Vorrat abziehen?" opens.
Then: each pack stands as its Vorrat row, so K170 holds for it: the
comparison piece ("350 kcal" over "je 100 g", "47 kcal" over "je 100 ml"),
and no "kcal/100 g" in its info line. The rest of the row, what open plans
keep of it, and "Nicht abziehen" stay.
Must not: "kcal/100 g" as a text in the row; an amount bar.

### K165 – "Zutat aus dem Vorrat ergänzen" shows the comparison bar
Source: Stellen 2026-12-26, place 11 ("Eine Menge gibt es noch nicht.");
core widgets L8.
Given: the sheet "Zutat aus dem Vorrat ergänzen" lists "Mehl" (348 kcal per
100 g) and "Milch 1,5 %" (47 kcal per 100 ml).
Then: each row shows the comparison piece ("348 kcal" over "je 100 g", "47
kcal" over "je 100 ml"); its amount in the Vorrat stays as today. A food
without kcal has no bar.
Must not: an amount bar; a kcal text beside the amount.

### K166 – Places without a kcal bar
Source: Stellen 2026-12-26, places 9 and 22.
Must not:
- a kcal bar in the head of "Gericht bearbeiten" (a tap on its picture
  changes the photo, and its values are changing there);
- a kcal bar or kcal in the Verlauf (its events store no kcal).

## Die gemeinsame Zutatenzeile (#1021, 2026-12-28)

Sources as named in `lib/core/widgets/CRITERIA.md`, section "Eine
Zutatenzeile für alle Seiten" (**Zutatenansicht 2026-12-28**, **Pfeil
2026-12-28**, **Session 2026-12-28**), and **Stellen 2026-12-26**, place 8
(the list of a meal's ingredients, list A, the amount in the row). List A
(K134) was the first form of the shared row; core widgets ZR1 to ZR8 now
hold the row for every page, and K134 keeps only what it adds (its example
values and its own Must not).

### K167 – List A is the shared row, without an arrow
Source: Zutatenansicht 2026-12-28 ("Menge rechts wie auf der Essen-Seite,
auf allen Seiten mit Zutaten"); Pfeil 2026-12-28; Session 2026-12-28 (an
underlined amount needs no arrow); K134, K135.
Given: list A on each page of K135.
Then: every row is the shared row of core widgets ZR1 to ZR8, with the
values of the amount it shows (K134). What a tap, the amount and the X do
stays as K135 says.
| Page                                  | Amount            | Arrow | At the right end            |
| ------------------------------------- | ----------------- | ----- | --------------------------- |
| cooked meal from the Vorrat or the cookbook | plain, bold  | no    | the X where K135 has one    |
| Kombinieren                           | underlined, a tap opens its field (K135) | no | the X              |
And: an ingredient whose values are estimated (an AI food) shows "≈" in
its bar (core widgets ZR3).
And: the struck-through ignored recipe rows of the cooked meal's page stay
as today; they are not shared rows.
Must not: an arrow in list A.

### K168 – "Gericht bearbeiten" shows the shared row with underlined amount and x
Source: Zutatenansicht 2026-12-28 (board "Weitere", column "Gericht
bearbeiten": "Rinderhack" "250 g" "620 kcal", "Kidneybohnen" "240 g" "252
kcal", "Zwiebel" "90 g" "25 kcal", the amounts underlined, an x per row;
note "Tipp auf die Menge öffnet das Feld, x nimmt die Zutat heraus");
Session 2026-12-28 (no arrow); K17, K18 (what amount and x do).
Given: the meal editor of "Chili sin Carne" with Rinderhack 250 g,
Kidneybohnen 240 g (252 kcal, F 1,2, KH 36, E 19), Zwiebel 90 g (25 kcal,
F 0,2, KH 4,4, E 1).
Then: every ingredient is the shared row (core widgets ZR1): its picture
with the amount bar of the amount it holds, the food left, the amount right
and underlined, F KH E below, and the x at the right end. No arrow.
| Ingredient          | Bar         | Line 1                      | F KH E                 |
| ------------------- | ----------- | --------------------------- | ---------------------- |
| Kidneybohnen 240 g  | "252 kcal"  | "Kidneybohnen" … "240 g"    | F 1,2 · KH 36 · E 19   |
| Zwiebel 90 g        | "25 kcal"   | "Zwiebel" … "90 g"          | F 0,2 · KH 4,4 · E 1   |
And: a tap on the amount opens the field of the row, and the x takes the
ingredient out, as K17 and K18 say; what the field looks like and does is
not part of this criterion.
And: a typed amount changes the row's bar and F KH E to that amount.
Must not: an arrow; the head of the page with a bar (K166).

## Tag und Mahlzeit als Text (#1061, 2026-12-29)

### K174 – The eat pages say the day and the meal as text, and "Ändern" changes them
Source: User 2026-12-29 (#1061): "alle ähnliche seiten umbauen. also diese
details ansichten"; diary AM9 (the page of an eaten entry, mock version F).
The word "Ändern": session decision 2026-12-29, user may object. Nothing is
in the diary yet on these pages, so there is nothing to move.
Given: today is 12.12.2026; the top is set to Mittagessen.
Then: the top row reads, from the left: the close button; "Heute" in small
grey letters above "Mittagessen" as plain text; at the right end the grey
button "Ändern" and directly beside it "Planen" with its arrow, all equally
high.

| Page                                                  | Right end of the top row        |
| ----------------------------------------------------- | ------------------------------- |
| eat page of a food from the Vorrat or the search      | "Ändern", "Planen" with arrow   |
| AI estimate page                                      | "Ändern", "Planen" with arrow   |
| eat page of a cooked meal                             | "Ändern", "Planen" with arrow   |
| Kombinieren, and any page that shows no "Planen"      | "Ändern" alone                  |

When: I tap "Heute" or "Mittagessen". Then: nothing happens.
When: I tap "Ändern". Then: the choice opens that the pill opened before;
a pick changes the text at the top and nothing else is saved.
And: the choice lies below the button, so the day, the meal and the button
stay in sight; at large text both buttons grow with their word (phone test
findings 2026-12-29, diary AM9). A calendar that only plans, such as the one
of "Einplanen" on a new Vorrat item, is titled "Planen für" (diary AM9).
When: I pick a later day. Then: the text names that day, the main button
reads "Einplanen" and "Planen" goes away, as before.
And: where the text and the buttons do not fit into one row, the buttons go
together into a second row at the right end (K59); every word stays whole.
Must not: a pill with the day and the meal on these pages; one button in the
first row and the other in the second.
Out of scope: "Schnelleintrag" and the list of collected foods keep the pill
(diary AM10).
Phone only: whether "Ändern" is understood without explanation.
Changed 2026-12-30 (diary GP3): with a later day picked the text is the day alone, because the plan has no meal.

## The Vorrat stays while nothing changed (2026-12-29)

### K172 – A renewed sign-in keeps the Vorrat as it is
Source: integration test run 52485723882 on master (42e7360c9): the list was
gone for a moment after "Kombinieren", because the Vorrat loaded anew. In the
app a new sign-in token, which Firebase sends by itself, does the same; shown
by the tests of this criterion. Details: proposal 2026-12-29, user may object.
Given: the Vorrat shows my foods and meals.
| What happens                                              | The Vorrat                                   |
| --------------------------------------------------------- | -------------------------------------------- |
| my sign-in is renewed in the background                   | stays, nothing loads anew                    |
| something else in my stored profile changes, not my name or email | stays, nothing loads anew            |
| I sign out                                                | loads anew, none of my foods is left         |
| I sign in with another account, also without signing out  | loads anew, shows only what that account sees |
| I join or leave a household                               | loads anew, shows only that household's foods |
| my anonymous account becomes a lasting one                | loads anew                                   |
| my account could not be loaded at first, then it can      | shows my foods                               |
Must not: the list gives way to the loading view while nothing changed.
Must not: foods of another account or household shown as loaded.

## Reading a recipe link (2026-12-29)

### K171 – A unit counts only where the amount stands
Source: phone test on 2026-12-29 (master 42e7360c9): the recipe link turned
"3 große Ei(er), Größe L" into "3 L große Ei(er), Größe", which the app reads
as 3 litres. How far a unit may stand from its amount: proposal 2026-12-29,
user may object.
When: I read a recipe link. Then: the ingredient line in the app is:

| Line on the web page                | Line in the app                     | Read as              |
| ----------------------------------- | ----------------------------------- | -------------------- |
| 3 große Ei(er), Größe L             | 3 große Ei(er), Größe L             | 3 pieces, not 3 l    |
| 3 Eier, L                           | 3 Eier, L                           | 3 pieces             |
| 3 Eier L                            | 3 Eier L                            | 3 pieces             |
| 500 g Mehl                          | 500 g Mehl                          | 500 g                |
| 100g Zucker                         | 100 g Zucker                        | 100 g                |
| ½ TL Salz                           | 0,5 TL Salz                         | 1 TL, rounded up     |
| 1/2 TL Salz                         | 0,5 TL Salz                         | 1 TL, rounded up     |
| 1½ TL Salz                          | 1,5 TL Salz                         | 2 TL, rounded up     |
| 1 ½ TL Salz                         | 1,5 TL Salz                         | 2 TL, rounded up     |
| 1 1/2 TL Salz                       | 1,5 TL Salz                         | 2 TL, rounded up     |
| 1/2 l Milch                         | 0,5 l Milch                         | 500 ml               |
| 250/300 g Mehl                      | 250 g Mehl                          | 250 g                |
| 250 g Mehl Type 405                 | 250 g Mehl Type 405                 | 250 g                |
| Mehl Type 405                       | Mehl Type 405                       | no amount            |
| 1 L Milch                           | 1 L Milch                           | 1000 ml              |
| Prise Salz                          | Prise Salz                          | no amount            |
| Eine Prise Salz                     | Eine Prise Salz                     | no amount            |
| 1 gehäufter EL Zucker               | 1 EL gehäufter Zucker               | 1 EL                 |
| 2 - 3 EL Öl                         | 2 EL - 3 Öl                         | 2 EL                 |
| 100 - 150 g Mehl                    | 100 g - 150 Mehl                    | 100 g                |
| 200 bis 300 ml Sahne                | 200 ml bis 300 Sahne                | 200 ml               |
| 30 g 2 EL Butter                    | 30 g 2 EL Butter                    | 30 g                 |
| 800 g 2 Dosen Tomaten               | 800 g 2 Dosen Tomaten               | 800 g                |
| 1 Dose (400 g) Tomaten              | 1 Dose (400 g) Tomaten              | 400 g                |
| 1 (400 g) Dose Tomaten              | 1 Dose (400 g) Tomaten              | 400 g                |
| 1 Zwiebel in Scheiben schneiden     | 1 Zwiebel in Scheiben schneiden     | 1 piece              |
| 1 Becher Sahne (200 ml )            | 1 Becher Sahne (200 ml )            | 200 ml               |
| Mehl 500 g                          | Mehl 500 g                          | 500 g                |

The rule behind it: the unit stands right after the amount, or behind one word
or a bracket when a food follows it. The end of a range ("- 150", "bis 300")
belongs to the amount; such a line stays as it was before this criterion. With
two amounts ("30 g 2 EL Butter") the first one keeps its unit. In every other
line the words keep their order. A fraction at the start of the line is part of
the amount ("1½" and "1 1/2" are 1,5); proposal 2026-12-29, user may object.
Must not: a letter or word further back in the line becomes the unit.
Not covered: "2 Eier L zimmerwarm", where the size stands like a unit.
Recipes that are already saved stay as they are.

### K173 – The picture stays in its place when a food opens
Source: User 2026-12-29 (phone test of #1055: "die animationen sind wonky mit
dem fliegenenden bild"; "ja" to: it no longer flies, the page only fades in).
It replaces "The picture of a food or meal flies from its row into the page".
When: I open a food or a meal from the Vorrat, or go back to the list.
Then: the picture in the row stays where it is, with its kcal bar, and the one
on the page stands in its place from the first frame on; the page only fades,
and no picture moves over the screen. On the page the bar shows once there is
an amount, as before.
Must not: an empty box in the row while the page opens or closes.
