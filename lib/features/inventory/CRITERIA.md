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
