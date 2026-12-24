# Inventory – Acceptance Criteria

Feature: the Vorrat and its eat page. This file holds the question
"Vorrat ist bald leer, auf Einkaufsliste setzen?" from issue #943 (faster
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
  two opens its own row again and gives its stock back. Bug 5: an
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
| both while cooking the recipe                                                           | two ingredients "Mehl", 100 g and 50 g, each with its own ruler and x     |
| "100 g Mehl" while cooking; "50 g Mehl" left open, later "Zutat ergänzen" → "Zeile füllen" with "Mehl" from the Vorrat | the same two ingredients                                    |
Must not: one merged ingredient "Mehl" with 150 g, or only one of the two.

### K18 – Ruler and x of one ingredient act on that ingredient only
Source: issue #903 bug 1; decision 2026-12-10.
Given: the common setup, in the meal editor.
| Step                                          | Ingredient "Mehl" (row "100 g Mehl") | Ingredient "Mehl" (row "50 g Mehl") | Open rows            | Vorrat "Mehl" after saving |
| --------------------------------------------- | ------------------------------------ | ----------------------------------- | -------------------- | -------------------------- |
| I move the ruler of the 100 g one to 120 g    | 120 g                                | 50 g (unchanged)                    | none                 | 30 g                       |
| I tap the x of the 50 g one                    | 100 g (unchanged)                    | gone                                | "50 g Mehl"          | 100 g                      |
| I tap the x of the 100 g one                   | gone                                 | 50 g (unchanged)                    | "100 g Mehl"         | 150 g                      |
Each step starts again from the common setup and ends with saving.
The x of an ingredient on the meal's detail page ("Zuordnung entfernen") acts the same way: it opens that ingredient's own row and gives back only its amount.
Must not: the ruler or the x changes both ingredients, or the open row reads the other ingredient's amount.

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
Must not: "Für den Tag geplant" after "Planen" or "Einplanen" on any of
these pages.
Not covered: the message of the quick entry page (K44), and the pages #942
does not reach, e.g. "Nochmal planen" on a diary entry (K38).

### K46 – The plan pill is as high as the day and meal pill
Source: Handytest 2026-12-14 (point 1, the user: the "Planen" pill at the
top is far too big, much higher than "Heute · Frühstück"), session decision.
Given: the eat page of "Haferflocken" from the Vorrat, top "Heute ·
Frühstück", normal text size.
Then: the visible pill "Planen" with its arrow is exactly as high as the
visible pill "Heute · Frühstück" beside it (34 dp at normal text size).
"Planen" and the arrow stay
exactly as high as each other (K41).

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

### K50 – The settings row "Rest-Frage nach dem Essen" turns the question on and off
Source: issue #1027 („In den Einstellungen lässt sich die Frage wieder einschalten“); user 2026-12-05; user 2026-12-16 (F4 the row title, F5 that the row is always there: „ja“); mock C and user 2026-12-16 phone test (group, place, subtitle).
Changed 2026-12-16 (source: mock C; user 2026-12-16 phone test): the row moves out of the group "App" into the new group "Personalisierung" and gets a subtitle.
The row "Rest-Frage nach dem Essen" is a switch in Einstellungen, group "Personalisierung", with the subtitle "Nach dem Essen fragen, ob der Rest einer Packung in den Vorrat kommt". It is always there. On means the rest question shows; a change works at once, without a save button.
The group "Personalisierung" has its own section header, like the other groups. It stands after the group "Darstellung" and before the group "App". The row is no longer in the group "App".
English (source: proposal 2026-12-16, user may object): group "Personalization", subtitle "Ask after eating whether the rest of a package goes into stock".
Note for building (source: issue #1082 as named by the user 2026-12-16): more rows will join "Personalisierung" later; those rows are not criteria here.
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

### K55 (Look): A long food name on the Vorrat tile shows in full
On the small tile of the quick overview grid a long name wraps at word boundaries over as many lines as it needs, with no "…".
Source: User 2026-12-17, "A: ganz zeigen".

### K56 (Look): An amount with its unit in the Verlauf never breaks
In the Verlauf (inventory history) the amount and its unit, such as "500 g", stay on one line: no break between the number and the unit, at any text size (also 1.3 and 2.0).
Source: User 2026-12-17, "A: ganz zeigen" (phone test #1062: at text size 1.3 "500 / g" broke).

### K57 (Look): The package size "von …" stands at the same place in every Vorrat row
In a Vorrat list row the package size, such as "von 800 g", always stands right-aligned directly under the amount, in every row and at any text size (also 1.3 and 2.0). When the info line "Marke · 363 kcal/100 g" and the package size do not fit side by side, the info line wraps (as in K54: the brand gives way, the kcal stays whole), and the package size stays on the right under the amount. "von 800 g" itself never splits.
Must not: the package size moves to its own line on the left, under the info line.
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

### K59 (Look): The day and meal pill at the top shows its whole text
Source: phone test 2026-12-19 (text size 2.0, diary entry details page: "Heute · Mittagessen" showed as "Heute · Mit…"); User 2026-12-17, "A: ganz zeigen" (dates never split); User 2026-12-19, "mach mal".
Given: text size 2.0; the day and meal pill at the top of the page, between the close button and "Planen" (where the page has "Planen").
Then: the pill shows its whole day and meal text, with no "…". The pill may wrap or grow for it. A date in it never splits.
| Page                                            | Pill text                                       | Shows                                            |
| ----------------------------------------------- | ----------------------------------------------- | ------------------------------------------------ |
| diary entry details page                        | "Heute · Mittagessen"                           | "Heute" and "Mittagessen" whole, no "…"          |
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

## Rückfrage vor Datenverlust (Issue: #1091)

Sources: **Decision A** (user, 2026-12-17, „a“): before any deed that takes
away saved data, the app asks with the choice sheet of #1040
(`lib/core/widgets/CRITERIA.md` C1–C5): the question as title, one red row
named after the deed with one sentence of what happens, no „Abbrechen“;
X, scrim and back: nothing happens. The „Rückgängig“ snackbar stays where it
is today, unchanged. **Decision Eingabe** (user, 2026-12-17, „Ja, mit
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
| the rest of "Joghurt 3,5 %" with `joghurt` put back after eating (rest question) (P) | `joghurt`                                  | nothing                   |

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
  until the redesigned eat page lands, the row stands in the card
  "Mahlzeit"; afterwards the eat page's amount is 1 portion again; and the
  further points marked on each criterion.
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
Source: user 2026-12-23 ("Ja, dorthin"); mocks `Durchlauf`, `W8`; the
place before the redesign, and which meals have it: proposal 2026-12-23,
user may object.
| The eat page               | Where "Anders teilen" stands                                   |
| -------------------------- | -------------------------------------------------------------- |
| before its redesign        | a row in the card "Mahlzeit" of the meal's page                |
| after its redesign         | the last row of the meal's portion list, under the rows for one portion and for everything; their texts are in K111 |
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
And: the rows for one portion and for everything carry the labels the
page has: today's eat page keeps its own, the redesigned one has those of
K111.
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
| the plan stands in its owner's plan         | "¾/3 Portionen", 488 kcal, 16 g fat, 52 g carbs, 34 g protein: the same food as planned, counted in the meal's portions as they are now (as the diary does today for a meal portioned anew) |
| its owner accepts the plan into the diary   | the entry has 488 kcal; the meal loses 473 g, not 631 g, and keeps 1419 g |
| I plan anew after the split                 | "1/3 Portionen", 631 g, 651 kcal                                 |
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
And: the page of such a meal in the Vorrat never says "Kombiniert".
And: "Anders teilen" (K82) does not change the word: "Gekocht · 3 von 3
Portionen" after splitting 4 into 3.
Must not: "Kombiniert" for a meal from the cooking mode; "Aus Rezept" for
it.
