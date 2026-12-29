# Kochbuch – acceptance criteria

Criteria for the Kochbuch page, adding a recipe by typing, editing a saved
recipe, the recipe page, and the AI assignment of symbols and steps to a
recipe's lines. Written 2026-12-04 for the round "Rezeptseite weiterbauen"
(idea collector #323). Extended 2026-12-23 for one recipe view and the
Fassungen (#1028, #995, parts of #987), see the section "Fassungen". The
rest of the Kochbuch has no criteria yet.

Sources:
- "decision <date>" means a user decision recorded in the sandbox decision
  notes and in the #323 comment of that date.
- "mock <name>" means an artboard of the canvas "Rezeptseite Sandkasten":
  K-C, K-FAB, E-C, E-D1, E-D2, E-D3, E-E, R-B (its mock note), R-BC.
- "board 1" and "board 2" mean the boards "1 · Rezeptseite" and
  "2 · Fassungen und Bearbeiten" of the canvas "Rezept und Vorbereiten",
  approved by the user 2026-12-23 ("ja, passen beide so"). Board 1 has the
  columns "Original, nie gekocht", "Eigene Fassung, schon gekocht",
  "Während des Kochens", "Weiter unten, 6 Portionen"; board 2 has "Fassung
  wählen", "Bearbeiten", "Speichern", "Gleich nach dem Speichern",
  "Bearbeiten beim Kochen". Foods, amounts, and values in them are examples.
  Board 2 is newer than the mock of 29.10. and wins where they differ.
- "mock 29.10." means the Kochmodus mock approved 2026-10-29 ("gute Auswahl,
  sehr schön") with the version button, its menu, editing, and the save
  sheet, and the spec approved by the user 2026-10-31 (§2, §3 "Fassungen").
- "user 2026-12-23" means a decision of the user in the round of #1028, quoted
  in the criterion.
- "rule AI per version" means the session decision with the orchestrator of
  2026-12-23, user may object: only new or swapped lines and changed steps
  call the AI, once per Fassung at saving; only other amounts or a removed
  line are recomputed without the AI (since the same day only when the
  estimate has values per line, Z7); a failed call still saves the
  Fassung; "Wie letztes Mal" never calls the AI.
- "hard rule" means a standing user rule: the app never picks a Vorrat item
  for a recipe line itself (decision 2026-11-13); no word lists in matchers
  (decisions 2026-10-26 and 2026-11-18).

"Own assignment" means: the cook chose a Vorrat item for this line himself.
A Vorrat item whose name merely matches the line is not an assignment.

## Kochbuch-Seite

### B1 – "Frei kochen" is a tile next to "Neue Vorlage"
Retired 2026-12-24: the strip "Ohne Rezept" goes (mock 12F, User 2026-12-24
"F"). "Frei kochen" is a button alone in its line (B2, B24); "Neue Vorlage"
and the Vorlagen moved into the row "Vorlagen" (B30).

### B2 – The button "Frei kochen" starts free cooking
Source: decision 2026-11-25; #323 comment 2026-11-25 (free cooking, today
behind the bottom-right button, moves into the Kochbuch page). Changed
2026-12-24: mock 12F (a button "Frei kochen" with a microphone, alone in its
line, no line of text under it; it was a tile of the strip of B1).
Given: the Kochbuch page.
When: I tap the button "Frei kochen".
Then: free cooking starts, the same cooking without a recipe that the
bottom-right button started before this round.
And: the line "Zutaten sagen oder schreiben" shows nowhere.

### B3 – The header has no "Neu"
Source: decision 2026-11-25; #323 comment 2026-11-25 ("+ Neu" oben rechts
fällt weg); mock K-C.
Given: the Kochbuch page.
When: I look at the header.
Then: there is no button "Neu" in it.

### B4 – The bottom-right button is "Rezept" and lists the five ways
Source: decision 2026-11-25 (twice, the second "ja genau"); mock K-FAB;
mock K-C.
Given: I am on the tab Kochbuch.
When: I look at the bottom-right button and tap it.
Then: the button reads "Rezept" with a plus.
And: a menu opens under the heading "Neues Rezept" with exactly these
entries, in this order:
| Entry          | Line under it               |
| -------------- | --------------------------- |
| Scannen        | Kochbuch- oder Zettelseite  |
| Liste einfügen | Kopierten Text einfügen     |
| Selbst tippen  | Wir führen dich durch       |
| Aus Link       | Rezept von einer Webseite   |
| Rezeptidee     | Wir schlagen dir eins vor   |
And: the menu has a close button "Menü schließen".
And: "Frei kochen" is not in this menu.
And: no sheet with "Eintragen" and "Importieren" opens (postponed, decision
2026-11-25).

### B5 – Each menu entry starts its way
Source: decision 2026-11-25 (the menu holds today's ways); decision
2026-11-25 (Selbst tippen is guided); mock K-FAB.
Given: the open menu "Neues Rezept".
When: I tap an entry.
Then:
| Entry          | What starts                                                        |
| -------------- | ------------------------------------------------------------------ |
| Scannen        | the recipe scan, as the entry "Scannen" of the old "Neu" menu       |
| Liste einfügen | pasting a list, as "Liste einfügen" of the old "Neu" menu           |
| Selbst tippen  | the guided page "Neues Rezept · 1 von 3" (T1)                      |
| Aus Link       | reading a link, as "Aus Link" of the old "Neu" menu                 |
| Rezeptidee     | the recipe idea, as "Rezeptidee" of the old "Neu" menu              |
And: tapping "Menü schließen" closes the menu and starts nothing.

### B6 – Recipe cards claim nothing about the Vorrat
Source: decision 2026-12-04 ("Alles da / N fehlen" leaves the recipe cards,
because it is guessed from the name).
Given: recipes in the Kochbuch, and the Vorrat in each state below.
When: I look at the recipe cards.
Then: no card shows "Alles da", "N fehlen" (e.g. "2 fehlen"), or a row of
stock dots.
| Vorrat                                                     | Card shows "Alles da" / "fehlen" |
| ---------------------------------------------------------- | -------------------------------- |
| holds a food of the same name for every line               | no                               |
| holds none of the recipe's foods                           | no                               |
| empty                                                      | no                               |
| the cook chose a Vorrat item for some lines (own assignment) | no                             |

## Selbst tippen (neues Rezept, geführt)

### T1 – Page 1 asks for the name and the portions
Source: mock E-D1; decision 2026-11-25 (guided, one question per page: name
and portions, ingredients, preparation).
Given: I tapped "Selbst tippen" in the menu "Neues Rezept".
When: the first page shows.
Then: the header reads "Neues Rezept · 1 von 3" with a close button
"Schließen".
And: the page asks "Wie heißt dein Gericht?" above a name field with the
hint "z. B. Nudelsalat".
And: it asks "Für wie viele Portionen?" above a stepper with "Weniger" and
"Mehr".
And: it offers "Foto dazu" with "· geht auch später".
And: the main button reads "Weiter zu den Zutaten".
And: the page shows no ingredient field and no step field.

### T2 – Page 2 asks for the ingredients
Source: mock E-D2; decision 2026-11-25.
Given: on page 1 I typed "Nudelsalat" and tapped "Weiter zu den Zutaten".
When: the second page shows.
Then: the header reads "Nudelsalat · 2 von 3" with a back button "Zurück".
And: the page asks "Was kommt rein?" with the line "Schreib eine Zutat mit
Menge und tipp auf das Plus."
And: it has an ingredient field with the hint "z. B. 1 Zwiebel" and a plus
button "Zutat hinzufügen".
And: each added line stands in a list with a remove button "Entfernen".
And: below the list, with two lines added, it reads "2 Zutaten. Mehrere auf
einmal? Trenn sie mit Komma."
And: it offers "Liste abfotografieren" and "Einfügen".
And: the main button reads "Weiter zur Zubereitung".

### T3 – Adding a line by the plus or by Enter
Source: mock E-D2 ("tipp auf das Plus"); mock E-C ("+ Enter").
Given: page 2, and I typed "1 Zwiebel" into the ingredient field.
When: I tap "Zutat hinzufügen", or I press Enter on the keyboard.
Then: "1 Zwiebel" stands as a line in the list.
And: the ingredient field is empty again.

### T4 – Page 3 is optional and names its button by its content
Source: mock E-D3 and its mock note; decision 2026-11-25 (the page
"Zubereitung" is optional: skip it or save without instructions).
Given: on page 2 I tapped "Weiter zur Zubereitung".
When: the third page shows.
Then: the header reads "Nudelsalat · 3 von 3 · freiwillig".
And: the page asks "Wie machst du es?" with the line "Freiwillig. Mit
Schritten führen wir dich später beim Kochen durch das Rezept."
And: it has a step field with the hint "Erster Schritt, z. B. Nudeln kochen"
while no step is added (once a step is added, the hint changes as E4 says)
and a plus button "Schritt hinzufügen".
And: it reads "Nach dem Speichern schätzen wir die Nährwerte pro Portion."
And: while no step is entered, the main button reads "Ohne Anleitung
speichern".
And: as soon as one step is entered, the main button reads "Rezept
speichern".

### T5 – Saving without steps saves the recipe
Source: mock E-D3 and its mock note ("Schritte lassen sich später
nachtragen"); decision 2026-11-25.
Given: name "Nudelsalat", 2 portions, the lines "200 g Nudeln" and "1 Dose
Mais", and no step on page 3.
When: I tap "Ohne Anleitung speichern".
Then: the Kochbuch holds the recipe "Nudelsalat" for 2 portions with these
two lines and no step.

### T6 – Saving with steps saves them in order
Source: mock E-D3 and its mock note; decision 2026-11-25.
Given: the recipe of T5, and on page 3 the steps "Nudeln kochen" and "Alles
verrühren", added in this order.
When: I tap "Rezept speichern".
Then: the saved recipe has these two steps in this order.

### T7 – Comma and semicolon split a typed line into lines
Source: decision 2026-12-04 (comma splits; semicolon splits like the comma;
correction: the period does not split); mock E-C and its note (a comma
between digits does not split; "Tomaten, gehackt" becomes two lines).
The split happens when the typed line is added (T3).
| Typed and added                        | Lines in the list                                 |
| -------------------------------------- | ------------------------------------------------- |
| 200 g Nudeln, Dose Mais, 1 Zwiebel     | "200 g Nudeln", "Dose Mais", "1 Zwiebel"          |
| Nudeln, Mais, Thunfisch                | "Nudeln", "Mais", "Thunfisch"                     |
| Nudeln; Mais                           | "Nudeln", "Mais"                                  |
| Nudeln, Mais; Thunfisch                | "Nudeln", "Mais", "Thunfisch"                     |
| 0,5 l Milch                            | "0,5 l Milch"                                     |
| 1,5 kg Mehl, 2 Eier                    | "1,5 kg Mehl", "2 Eier"                           |
| Tomaten, gehackt                       | "Tomaten", "gehackt"                              |
| 1.5 l Milch                            | "1.5 l Milch"                                     |
| Salz. Pfeffer                          | "Salz. Pfeffer"                                   |
| 1 Zwiebel                              | "1 Zwiebel"                                       |
And: a comma does not split when the part before it begins with an amount
and names its food with a capital letter, and the part after it begins
with a small letter; a comma inside brackets never splits; ";" always
splits outside brackets. Source: phone test "Kochen und Fertig"
2026-12-25 (a pasted line fell apart); coordinator 2026-12-25, user may
object.
| Typed or pasted                                    | Lines |
| -------------------------------------------------- | ----- |
| 300 g Paprikaschote(n), rote (klein geschnitten)   | 1: "300 g Paprikaschote(n), rote (klein geschnitten)" |
| 300 g Hack, 2 Zwiebeln                             | 2     |
| 300 g Hack, Zwiebeln, Salz                         | 3     |
| salz, pfeffer                                      | 2     |
| Salz, pfeffer                                      | 2 (no amount before the comma) |
| 2 Eier, gekocht und geschält, 1 Zwiebel            | 2: "2 Eier, gekocht und geschält", "1 Zwiebel" |
| 300 g hack, zwiebeln                               | 2 (the food is not written with a capital) |
| 300 g Hack; zwiebeln                               | 2     |
| 1 Dose Tomaten (gehackt; geschält)                 | 1     |
And: the split uses no list of words; only the comma, the semicolon,
brackets, digits on both sides of a comma, an amount at the start, and
capital or small letters decide it (hard rule).

### T8 – "Als eine Zeile" takes a split back
Source: decision 2026-12-04 ("Als eine Zeile" takes the split back); mock
E-C.
Given: page 2, and I added "200 g Nudeln, Dose Mais, 1 Zwiebel", which
became three lines (T7).
When: the lines stand in the list.
Then: a note reads "Aus deiner Zeile haben wir 3 Zutaten gemacht." with
"Als eine Zeile".
When: I tap "Als eine Zeile".
Then: the three lines are replaced by the one line "200 g Nudeln, Dose
Mais, 1 Zwiebel".
And: a line added without a split shows no such note.

### T9 – "Weiter" stays locked until the page has what it asks for
Source: user decision 2026-12-04 (answer to criteria question 4).
| Page | Entered                                   | Main button                          |
| ---- | ----------------------------------------- | ------------------------------------ |
| 1    | no name                                   | "Weiter zu den Zutaten" locked       |
| 1    | only spaces as name                       | "Weiter zu den Zutaten" locked       |
| 1    | name "Nudelsalat"                         | "Weiter zu den Zutaten" works        |
| 2    | no line in the list                       | "Weiter zur Zubereitung" locked      |
| 2    | text typed in the field, not added yet    | "Weiter zur Zubereitung" locked      |
| 2    | one line "1 Zwiebel" in the list          | "Weiter zur Zubereitung" works       |
| 2    | the only line removed again ("Entfernen") | "Weiter zur Zubereitung" locked      |
And: tapping a locked button does not change the page.

### T10 – A bar with three segments shows how far I am
Source: mock canvas of this round (guided "Selbst tippen" pages: a bar with
three segments under the title, one more filled per page); user rule
2026-11-14 (build all of a mocked end result); session choice 2026-12-05
(the bar has no own screen-reader label).
| Page | Header reads                          | Segments filled |
| ---- | ------------------------------------- | --------------- |
| 1    | "Neues Rezept · 1 von 3"              | 1 of 3          |
| 2    | "Nudelsalat · 2 von 3"                | 2 of 3          |
| 3    | "Nudelsalat · 3 von 3 · freiwillig"   | 3 of 3          |
And: the bar stands below the title on each of the three pages.
And: going back with "Zurück" from page 3 to page 2 shows 2 of 3 again.
And: tapping the bar does nothing; the page does not change.
And: a screen reader reads no own label for the bar; the header already
says "1 von 3".
And: the edit page (E1) shows no such bar.
Phone only: how the bar looks (segment sizes, colors, spacing).

## Gespeichertes Rezept bearbeiten

### E1 – Editing a saved recipe is one page, not guided
Source: decision 2026-12-04 (editing a saved recipe opens one page with
visible fields; only a new recipe is guided); mock E-E. Changed 2026-12-23:
board 2 "Bearbeiten" (header, name and photo, "Portionen", rows with amount
button, "Austauschen" and "Entfernen", the row "Zutat hinzufügen", the
button "Weiter"); user 2026-12-23 ("ändert man was am rezept ... entsteht
eine kopie. genau wie im mock"). The steps part stays from the 2026-12-04
version of E1, because board 2 does not draw the steps. "Scannen" and
"Einfügen" leave this page: proposal 2026-12-23, user may object (board 2
shows only "Weiter" at the bottom).
Given: the recipe "Hack-Spitzkohl-Pfanne mit Reis", Original for 4 portions
with the lines "500 g Rinderhack", "800 g Spitzkohl", "200 g Möhren" and
the step "Reis garen.", chosen on its recipe page, and no cooking runs.
When: I tap "Bearbeiten" in the menu "⋯" of the recipe page (R8; changed
2026-12-25, was "in the bar").
Then: one page opens with the close button "Schließen" and the title
"Bearbeiten"; it shows no "1 von 3".
And: from top to bottom stand: the photo with the name field "Name"
holding "Hack-Spitzkohl-Pfanne mit Reis"; the line "Name und Foto gelten
für alle Fassungen."; "Portionen" with "Original für 4" and a stepper at 4;
one row per line with its drawn icon, else its letter (I1), its amount as a
button ("500 g"), its
food, a button "Austauschen" and a button "Entfernen"; the row "Zutat
hinzufügen"; "Wie machst du es?" with "wenn du magst", the step "Reis
garen.", and a step field with "Schritt hinzufügen".
And: at the bottom stands the button "Weiter".
And: the page starts with the lines, amounts, and steps of the Fassung that
is chosen on the recipe page (F5), not always those of the Original.
And: leaving the page with changes asks as today (diary RA6).
Must not: "Rezept speichern", "Scannen", or "Einfügen" on this page.
Changed 2026-12-28 (#1021, R18): a line's row is the shared row of core
widgets ZR1; its amount stands at the right of the food, underlined, and
still opens what the amount button opens; the kcal bar and F KH E come in.

### E2 – The fields are fields without a tap first
Source: decision 2026-11-25 (today the fields are so hidden that one does
not see them as fields); decision 2026-12-04 (visible fields). Changed
2026-12-23: board 2 "Bearbeiten" draws "Zutat hinzufügen" as a row, not as a
field.
Given: the edit page of E1.
When: the page shows, before I tap anything.
Then: the name field and the step field are text fields I can type into.
When: I tap the row "Zutat hinzufügen".
Then: an ingredient field opens with the keyboard, with the hint "Nächste
Zutat, z. B. 1 Zwiebel" (proposal 2026-12-23, user may object: the hint of
the 2026-12-04 page).
Phone only: that a user sees at a glance that these are fields.

### E3 – Comma and semicolon split lines on the edit page too
Source: user decision 2026-12-04 (Lücke 4: comma and semicolon split a typed
line on the edit page too, as for a new recipe). Changed 2026-12-23: the
field opens from the row "Zutat hinzufügen" (E2); the same holds in "Für
dieses Kochen ändern" (F16).
Given: the edit page of E1, or the page "Für dieses Kochen ändern".
When: I tap "Zutat hinzufügen", type a line into the ingredient field and
add it with Enter.
Then: it splits into lines exactly as the table of T7 says, e.g. "1
Zwiebel, 2 Tomaten; 0,5 l Milch" becomes "1 Zwiebel", "2 Tomaten", "0,5 l
Milch".
And: each new line stands as a row at the end of the list, with its amount
button, "Austauschen", and "Entfernen".
And: the note "Aus deiner Zeile haben wir 3 Zutaten gemacht." with "Als
eine Zeile" shows, and "Als eine Zeile" takes the split back, as in T8.

### E4 – The step field's hint names the first or the next step
Source: session choice 2026-12-05 (the step hint changes like the
ingredient field's "Nächste Zutat, z. B. 1 Zwiebel").
Holds on the edit page (E1) and on guided page 3 (T4).
| Page        | Steps in the recipe                      | Step field hint                        |
| ----------- | ---------------------------------------- | -------------------------------------- |
| guided p. 3 | none                                     | "Erster Schritt, z. B. Nudeln kochen"  |
| guided p. 3 | "Nudeln kochen" just added               | "Nächster Schritt"                     |
| edit page   | none                                     | "Erster Schritt, z. B. Nudeln kochen"  |
| edit page   | "Nudeln kochen" (saved, as in E1)        | "Nächster Schritt"                     |
| edit page   | "Nudeln kochen", "Alles verrühren"       | "Nächster Schritt"                     |

## Rezeptseite

### R1 – Ingredient rows show a symbol and claim nothing without an own assignment
Source: decision 2026-12-04 (rows with symbol; product photo after the
cook's own assignment; no row claims "da" or "fehlt" without an assigned
item); mock R-BC; mock R-B note; hard rule.
Given: the recipe "Kartoffelsuppe" with the lines "1 kg Kartoffeln", "1 l
Gemüsebrühe", "2 Zwiebeln", whose lines show their drawn icons, else their
letters (I1), and the Vorrat in each state below.
When: I open its recipe page.
Then: each row shows a symbol, the amount in bold, and the food.
| Vorrat and line "1 kg Kartoffeln"                                  | Row shows                                                     |
| ------------------------------------------------------------------ | ------------------------------------------------------------- |
| holds "Kartoffeln", not chosen for the line                        | symbol; no photo; no "da"; no check                           |
| holds no potatoes                                                  | symbol; no "fehlt"                                            |
| empty                                                              | symbol; no "fehlt"                                            |
| a cook run of this recipe is running, and in "Vorbereiten" I chose a Vorrat item with a product photo for the line ("Hab ich") | the item's product photo instead of the symbol; the food still reads "Kartoffeln"; the state word "bereit" |
| a cook run is running, and the line is not answered yet in "Vorbereiten" although the Vorrat holds "Kartoffeln" | symbol; no photo; no "da" or "bereit"; the state word "offen" |
| a cook run is running, and with "Austauschen" I chose "Süßkartoffeln" | "1 kg" "Süßkartoffeln", under it "statt Kartoffeln" |
| a cook run is running, and the line's amount is 800 g in this cooking | "800 g" "Kartoffeln", under it "Im Rezept 1 kg" |
| a cook run is running, and the line is "Nicht wiegen" | the state word "nicht gewogen" (kochmodus P43; was "zählt nicht mit" until 2026-12-25) |
And: no row without an own assignment shows "da", "bereit", or "fehlt" in
any of these states.
And: while a cook run is running, every row shows on its right the state
word of its line in this cooking, the same word the list in "Vorbereiten"
shows for that state (kochmodus criteria); "Im Rezept …" names the amount
of the Fassung the cooking started with.
And: no row shows "Aus deinem Vorrat gewählt".
Source for the cook run rows: user decision 2026-12-04 (Lücke 3: a Vorrat
item the cook chose in "Vorbereiten" for a running cook run counts as his
own choice; the recipe page shows its photo in that row).
Changed 2026-12-22 (#967: decisions 2026-12-21 and 2026-12-22, recipe lines
may go to the server; mock C "Rezept"; correction of the #967 session
2026-12-22: no released app reads the AI's symbols): "symbol" in this
criterion now means the drawn icon of the line's food, found as core
widgets G1 says (asked with the food of the line, e.g. "Kartoffeln" for "1
kg Kartoffeln"), else the letter. The AI no longer gives it. Given the fake
server answers `kartoffel`, `bruehe` and `zwiebel`, the rows show these
drawings; without an answer they show "K", "G" and "Z". A Vorrat item of
the same name may give its icon (G1, step 3); that is an icon, never its
photo, and never a "da". A line with an own assignment whose Vorrat item
has no photo shows that item's icon, and when the item has no icon either,
the line's own drawn icon, else the letter (core widgets G15; changed
2026-12-24, kochmodus K55).
Changed 2026-12-23: board 1 "Während des Kochens" (state words "bereit", "offen",
"zählt nicht mit"; "Im Rezept 500 g"; "statt Spitzkohl"; no "Aus deinem
Vorrat gewählt"); user 2026-12-23 ("Hab ich" keeps the line's name,
"Austauschen" gives it the chosen name with "statt …" under it); session
choice 2026-12-23 ("da" becomes "bereit"; "Im Rezept 500 g" at every row
with a changed amount), user may object. The old remark "the state texts of
answered lines stay as they are" is gone.
Changed 2026-12-28 (#1021, user's choice "A." on the board "Gemeinsame
Zutatenansicht"; R14): each row is the shared row of core widgets ZR1:
the food left, the amount right (bold), the kcal bar under the symbol or
photo, F KH E under the food, the state word under the amount, "statt …"
and "Im Rezept …" under the macros. "the amount in bold, and the food" no
longer means the amount first; the column "Row shows" reads accordingly
("Süßkartoffeln" … "1 kg", "statt Kartoffeln" below).

### R7 – The Rezeptidee window shows no check by name
Source: user decision 2026-12-04 (Lücke 5: the check in the Rezeptidee
window, shown when the Vorrat holds a food of the same name, goes, like
"Alles da" on the cards); hard rule.
Given: the Vorrat holds "Nudeln" and "Mais".
When: the Rezeptidee window shows an idea with the lines "200 g Nudeln" and
"1 Dose Mais".
Then: no ingredient row shows a check, "da", or "fehlt".

### R2 – A row tap opens "Vorbereiten" only while a cooking runs
Source: user 2026-12-23 ("ja, nichts passieren": a tap on an ingredient of
the recipe page opens nothing while no cooking runs; while one runs, it
opens this ingredient in "Vorbereiten" as before), which replaces in part
the user decision 2026-12-04 (a tap opens "Vorbereiten" at this
ingredient); decision 2026-10-27 (the recipe page only suggests, never
assigns); hard rule. Arrow only when a tap opens something: session choice
2026-12-23, user may object; board 1.
Given: the recipe page of "Kartoffelsuppe".
| State                                                      | Row "1 l Gemüsebrühe"  | A tap on it                                                                  |
| ---------------------------------------------------------- | ---------------------- | ---------------------------------------------------------------------------- |
| never cooked, no cooking runs                              | no arrow               | nothing opens; the page stays as it is                                       |
| cooked before, no cooking runs                             | no arrow               | nothing opens; the page stays as it is                                       |
| a cooking of it runs, in "Vorbereiten" or paused           | an arrow at its end    | "Vorbereiten" opens with the card "Hast du das da?" for "1 l Gemüsebrühe", not for the first line |
And: no tap chooses a Vorrat item for any line.
And: without a running cooking no row reacts to a tap in any other way
either: no sheet, no menu, no "Vorbereiten".
When: while a cooking runs, in "Hast du das da?" I answer "Hab ich" and
choose a Vorrat item with a product photo, and go back to the recipe page.
Then: the row "1 l Gemüsebrühe" shows that item's product photo and the
state word "bereit" (R1).

### R3 – kcal and macros stand in a strip under the photo
Changed 2026-12-25: user 2026-12-25 ("nimm a bei tafel 6", after "erstmal
finde ich es unübersichtlich kcal und makros können wir bestimmt besser
mit dem bild verheiraten"), board 6 "Kopf der Rezeptseite", column "A ·
Leiste unter dem Foto" (`rezept-1028-mocks/project/Kopf.dc.html`, made by
`kopf.py`; "Heute" is the old state). The values no longer stand under the
title and the version button: one strip joins the bottom of the photo as
one shape, as the picture with its kcal bar in the new search
(`lib/core/widgets/CRITERIA.md` L1). In the strip, from left to right:
the kcal in bold ("≈ 324 kcal"), then "F", "KH", "E" with their values,
the numbers in the fixed macro colours. The note ("pro Portion · …")
stands right under the strip. The title stays on the photo. Everything
below about which values, "≈" and the note holds unchanged; "the values
line" means the strip. The row with the version button and the portions
is R8. Edge cases: R8.
Source: board 1 (all columns: the values under the title and the button
"Original ▾", with a note line below); user 2026-12-23 ("Ja, eigene Werte":
each Fassung shows its own values; never cooked: estimated with "≈"; after
that the real values of its last cooking); hard rule (wherever kcal shows,
fat, carbs and protein show too). Changed 2026-12-23: replaces "nutrition
only in the hero" (decision 2026-12-04). Note while a cooking runs and no
line is open: proposal 2026-12-23, user may object.
Given: the recipe "Hack-Spitzkohl-Pfanne mit Reis".
When: I open its recipe page.
Then: under the title and the version button stands one line with kcal,
then F, KH, E, and under it a note:
| State of the shown Fassung                                              | Values line                                 | Note                                          |
| ----------------------------------------------------------------------- | ------------------------------------------- | --------------------------------------------- |
| never cooked, estimate 675 kcal, 29 g Fett, 62 g Kohlenhydrate, 41 g Eiweiß | "≈ 675 kcal" "F 29 g" "KH 62 g" "E 41 g" | "pro Portion · geschätzt, noch nie gekocht"   |
| last cooked on 22 December, 560 kcal, 14 g F, 62 g KH, 46 g E           | "560 kcal" "F 14 g" "KH 62 g" "E 46 g"      | "pro Portion · zuletzt gekocht am 22. Dez."   |
| a cooking runs, 2 lines still open, 598 kcal, 25 g F, 62 g KH, 34 g E   | "≈ 598 kcal" "F 25 g" "KH 62 g" "E 34 g"    | "pro Portion · dieses Kochen, noch 2 offen"   |
| a cooking runs, no line open                                            | "598 kcal" "F 25 g" "KH 62 g" "E 34 g"      | "pro Portion · dieses Kochen"                 |
And: the order is always kcal, then Fett ("F"), Kohlenhydrate ("KH"),
Eiweiß ("E"), although boards 1 and 2 show E, K, F (user 2026-12-23 in the
search session #940: "Fett, Kohlenhydrate und Eiweiß sollen appweit in der
reihenfolge stehen.").
And: while a cooking runs, the values are those of this cooking: the chosen
Vorrat items where the cook chose one, the estimate for the other lines.
And: "≈" stands before the kcal whenever any part of the values is
estimated, and never when all are real. A chosen Vorrat food whose values the
AI estimated is such a part: its row and the strip both show "≈" (review
finding 2026-12-29).
And: the three macro numbers show in the app's fixed fat, carbs, and protein
colours, on the numbers only.
And: the photo of the page head (package 3) shows no kcal. (Changed
2026-12-25: the kcal stand in the strip joined to the photo, not on it.)

### R8 – The head: photo, strip, note, then version and portions in one row
Source: user 2026-12-25 ("nimm a bei tafel 6"); board 6 column A (from the
top: the photo with back, heart, "Bearbeiten" and "⋮" on it and the title
at its bottom; the strip of R3; the note; one row with "Original" at the
left and "− 4 Portionen +" at the right; then the ingredients). The edge
cases below no board shows: proposal 2026-12-25, user may object, taken
from R5, F5, F21 and core widgets L1, L2.
Given: the example recipe, no cooking runs.
Then: on the photo at the top stand "Zurück" at the left and, at the
right, the menu "⋯" (user 2026-12-25: "versteck bearbeiten im hamburger
menü und schieb planen nach rechts"; board 6 column A, redrawn). The menu
holds "Bearbeiten" and "Entfernen", in this order (order: proposal
2026-12-25, user may object); what each does, while a cooking runs too,
and the question before removing stay as E1, F1, F16 and D1 say. No pencil
and no trash on the photo. Left of "⋯" stand the heart (R9) and "Planen"
(R10), so the top row reads, from left to right: "Zurück", then at the
right the heart, "Planen", "⋯" (user 2026-12-25). Changed 2026-12-26 (#1043
joins this page): before, nothing stood in the place of the heart and
"Planen" (B17, retired).
The picture behind the top row and the title is the recipe picture of BI1,
for every Fassung the same (R11); name and buttons stay readable on it and
whole at large text as R13 says.
Then: under the note stands one row: the version button "Original ▾" at
its left (F3 to F6 hold unchanged) and the stepper "− 4 Portionen +" at
its right; "Portionen" with "Original für 4" no longer stands as its own
part (F1 changes its list of parts so).
| Case                                                     | Head                                                                 |
| -------------------------------------------------------- | -------------------------------------------------------------------- |
| photo, values known                                      | as above                                                             |
| no own photo, an AI picture                              | the AI picture in the photo's place, at the same size; top row, title and strip as above (changed 2026-12-26: before, the strip stood at the top in the place of a missing photo; since #1043 every recipe has a picture, BI1) |
| no own photo, no AI picture, with lines                  | the head has the same height as with a photo, the same buttons, source and name in the same places, on the plain dark surface; the four heaviest ingredients (BI2) stand in one centred row, heaviest first at the left, in the band between the buttons and the source and name, never as the 2 × 2 square; nothing stands behind source and name (proposal 2026-12-27, user may object: text over icons is hard to read) |
| no own photo, no AI picture, no lines                    | as the row above, with the letter of the name (theme B5, no lines) in that band in place of the row (proposal 2026-12-27, user may object) |
| an own or AI photo that cannot be loaded                 | the same head on the plain dark surface; no letter and no ingredients behind or above the name (proposal 2026-12-27, user may object) |
| values still being estimated (R5)                        | the strip holds "Nährwerte werden geschätzt …" at its full height; nothing below moves when the values come |
| no values (F17)                                          | the strip holds F17's text at its full height; never "0 kcal" or "– kcal" (L2) |
| a long version name ("Mit Hähnchenhack und Chinakohl")   | the row wraps: the version button above, the stepper below it at the right; the name is never cut (F21) |
| text scale 1.3 and 2.0, 320 dp wide                      | the strip wraps into two lines (kcal on the first, F, KH, E on the second); no value is cut; a number and its unit never split; the row wraps as above |
| a cooking runs                                           | the version button without "▾", fixed (F5); the stepper shows this cooking's portions without "−" and "+" (F1) |
| a Vorlage                                                | as today for a Vorlage, with its picture; no version button; no heart (B45); "Planen" (R10); the menu "⋯" holds no "Bearbeiten" and no "Anpinnen", the rest of it as today for a Vorlage (proposal 2026-12-24, user may object, kept from the earlier top bar of #1043) |
Changed 2026-12-26: the line "on this branch the top row has only "Zurück"
and "⋯" (B17)" went; the heart and "Planen" are there now.
Changed 2026-12-27: the row "no own photo" split in three; without a photo
the ingredients or the letter no longer fill the place of the photo but
stand in a band between buttons and name; the row of a photo that cannot
be loaded is new (proposal 2026-12-27, user may object).
Must not: the values under the title in the old place; a jump of the page
when the values come; a pencil, a trash or a pale calendar on the photo; a
second top bar above or below the photo.

### R9 – The heart on the photo marks a favorite
Source: user 2026-12-25 ("ein favoriticon könnte irgendwo rein", then
"nimm a bei tafel 6": the heart on the photo; its place as redrawn after
"versteck bearbeiten im hamburger menü und schieb planen nach rechts",
R8); the Kochbuch session #1043 builds the favorite (field
`pinned`, board 12 F); User 2026-12-24 (Favorit) and B45, B46 for what a
tap does. Changed 2026-12-26: it was open until #1043 joined this page; it
holds now and is tested. It replaces the heart in the separate top bar of
#1043 (its old R8, dropped).
Given: the recipe page of "Overnight Oats", which is no favorite.
Then: on the photo, left of "Planen" (R8), stands the heart as an outline.
When: I tap it.
Then: it is filled at once, and back in the Kochbuch the row of "Overnight
Oats" has a filled heart and a card under "Favoriten" (B45).
When: I tap it again.
Then: it is an outline again, and the card leaves "Favoriten".
And: no question and no sheet shows; when the mark cannot be saved, the
heart goes back and the message of B45 shows.
And: it is the same favorite the Kochbuch shows, stored once, with no
second field, and it holds for the whole household (B46).
And: the page of a Vorlage shows no heart (B45).
Must not: a second favorite field; a heart that does nothing; "Anpinnen"
or "Abpinnen" in the menu "⋯".

### R10 – "Planen" stands on the photo
Source: user 2026-12-25 ("der planen knopf fehlt aber", "schieb planen
nach rechts"); board 6 column A, redrawn (the calendar icon with the word
"Planen"); User 2026-12-24 (Planen) and P1–P4 for what a tap does.
Changed 2026-12-26: it was open until #1043 joined this page; it holds now
and is tested. It replaces "Planen" in the separate top bar of #1043 (its
old R8, dropped).
Given: the recipe page of "Shakshuka".
Then: on the photo, right of the heart and left of "⋯", stands "Planen":
the calendar icon with the word "Planen".
| Recipe                                                  | "Planen"                                                        |
| ------------------------------------------------------- | --------------------------------------------------------------- |
| with values (an estimate or a last cooking)             | can be tapped; opens "Für welche Tage?" with the meal choice (P1); planning follows P2 |
| without values: no estimate, never cooked (P3)           | shows, but cannot be tapped and looks locked; works once the estimate arrives (P3) |
| a Vorlage                                               | shows (R8); a tap opens the same sheet with the meal choice (P1), and what it plans is a Vorlage plan as today (P4) (proposal 2026-12-24, user may object, from the earlier top bar of #1043: a Vorlage page has "Planen", and "Planen" opens P1's sheet) |
Must not: a "Planen" that never works (a pale calendar for every recipe, as
before 2026-12-25); "Planen" without its word.
Changed 2026-12-26: "Must not: a pale "Planen" that does nothing" is
narrowed to a "Planen" that never works, because P3 keeps "Planen" locked
while a recipe has no values yet (proposal 2026-12-26, user may object:
the button stays in its place, so the head does not change when the
estimate arrives).

### R4 – The full nutrition table stands below the steps and agrees with the values on top
Source: board 1 "Weiter unten, 6 Portionen" (heading "Nährwerte" with "1
Portion · geschätzt" below "Zubereitung"; the rows Energie, Fett, davon
gesättigt, Kohlenhydrate, davon Zucker, Ballaststoffe, Eiweiß, Salz; "≈"
before the estimated values); issue #987 ("Nährwerttabelle vollständig");
session agreement 2026-12-23 with package 3 (an unknown value stays empty,
never 0). Changed 2026-12-23: replaces the closed row "Nährwerte im Detail"
between the ingredients and "Zubereitung" (decision 2026-12-04). "–" for an
unknown value and the note after the last cooking or during a cooking:
proposal 2026-12-23, user may object.
Given: the recipe page of any Fassung.
When: I scroll below the steps.
Then: the heading "Nährwerte" stands there with the note on its right, and
under it the open table with these rows in this order: Energie, Fett, davon
gesättigt, Kohlenhydrate, davon Zucker, Ballaststoffe, Eiweiß, Salz.
| Values known for the shown Fassung                                         | Note on the right                      | Table                                                                                              |
| -------------------------------------------------------------------------- | -------------------------------------- | -------------------------------------------------------------------------------------------------- |
| estimate with only kcal, Eiweiß, Kohlenhydrate, Fett (675, 41, 62, 29)     | "1 Portion · geschätzt"                | "≈ 675 kcal", "≈ 29 g", "–", "≈ 62 g", "–", "–", "≈ 41 g", "–"                                     |
| estimate with all eight values (675, 29, 11, 62, 12, 8, 41, 2,1)           | "1 Portion · geschätzt"                | "≈ 675 kcal", "≈ 29 g", "≈ 11 g", "≈ 62 g", "≈ 12 g", "≈ 8 g", "≈ 41 g", "≈ 2,1 g"                 |
| last cooking on 22 December, all known except Salz                         | "1 Portion · zuletzt gekocht am 22. Dez." | the real values without "≈", Salz "–"                                                           |
| last cooking with a real 0 g Zucker                                        | "1 Portion · zuletzt gekocht am 22. Dez." | davon Zucker "0 g"                                                                              |
| a cooking runs                                                             | "1 Portion · dieses Kochen"            | the values of this cooking, "≈" as on top (R3)                                                     |
| no values yet (being estimated, or the estimate failed, F17)               | none                                   | every row "–"                                                                                      |
And: Energie equals the kcal on top, Fett the F, Kohlenhydrate the KH, and
Eiweiß the E, for the same Fassung and the same portions, in every state.
And: the table holds unchanged in meaning when the estimate brings only
these four values and when it brings all eight: a value the source has
shows, a value it lacks shows "–".
And: "≈" never stands before "–".
And: there is no row "Nährwerte im Detail" and nothing to open first.
And: the table is the app's one nutrition table, the same as on the meal
page of the diary, on the eat page and in the Kochmodus, for one portion;
the page has no table of its own. Its eight rows, "–", "≈" and the note
keep the meaning above; where that table writes a row's name or "≈"
otherwise, its way holds here too. Source: user on the phone 2026-12-25
("es gibt eine fertige nährwerttabelle für die gesamte app"); changed
2026-12-25.
Must not: 0 for a value that is not known; a table value that differs from
the value on top.
Changed 2026-12-28 (ZS4): the row "last cooking … without ≈" holds only
when no line of that cooking was "nicht gewogen"; with such a line the
values carry "≈" as on top.

### R5 – The page does not jump when the values arrive
Source: decision 2026-12-04 (the page does not jump when the estimate
arrives); board 2 "Gleich nach dem Speichern" ("Nährwerte werden geschätzt
…" in the place of the values). Changed 2026-12-23: the values stand under
the version button (R3), no longer in the hero.
Given: a Fassung or a new recipe that I just saved, whose estimate is still
being made.
When: the recipe page shows its first frame.
Then: in the place of the values line and its note stands "Nährwerte werden
geschätzt …", with no number and no 0.
When: the estimate arrives while the page is open.
Then: the values line and its note replace it (R3), and "Portionen", the
ingredient rows, the heading "Zubereitung", and the steps stay where they
were on the screen.

### R6 – Amounts from 1000 g and 1000 ml read as kg and l
Source: decision 2026-12-04 (amounts from 1000 g or 1000 ml show as kg and l:
"1 kg", "1 l", "1,5 l"; below that still g and ml); user decision 2026-12-04
(answer to criteria question 5: up to two decimals, no trailing zeros).
| Line in the recipe              | Portions shown        | Amount on the row |
| ------------------------------- | --------------------- | ----------------- |
| 1 kg Kartoffeln                 | as saved              | 1 kg              |
| 1000 g Kartoffeln               | as saved              | 1 kg              |
| 999 g Kartoffeln                | as saved              | 999 g             |
| 1 l Gemüsebrühe                 | as saved              | 1 l               |
| 1000 ml Gemüsebrühe             | as saved              | 1 l               |
| 1500 ml Milch                   | as saved              | 1,5 l             |
| 1,5 l Milch                     | as saved              | 1,5 l             |
| 200 ml Sahne                    | as saved              | 200 ml            |
| 2 kg Mehl                       | as saved              | 2 kg              |
| 1250 g Kartoffeln               | as saved              | 1,25 kg           |
| 1333 g Kartoffeln               | as saved              | 1,33 kg           |
| 2100 g Mehl                     | as saved              | 2,1 kg            |
| 1750 ml Milch                   | as saved              | 1,75 l            |
| 500 g Mehl, saved for 2         | 4                     | 1 kg              |
| 1 kg Kartoffeln, saved for 4    | 1                     | 250 g             |
| 2 Zwiebeln                      | as saved              | 2                 |

## Fassungen und eine Rezeptansicht (#1028, #995, #987)

Written 2026-12-23. Sources: see the list at the top ("board 1", "board 2",
"mock 29.10.", "user 2026-12-23", "rule AI per version"), plus the glossary
terms Original, Fassung, Wie letztes Mal, Kochvorgang, Austauschen, and Nicht
wiegen in `CONTEXT.md`.

Boundaries: package 1 builds the page head with "Zurück", the strip under
the photo, and "⋯" with "Bearbeiten" (R3, R8); package 3 (#1043) adds the
heart and "Planen" to it (R9, R10). "Bearbeiten" is always there in "⋯". "Alles bereit", the card of one
ingredient in "Vorbereiten", and the pick page "Welches nimmst du?" are in
the kochmodus criteria. The card "Als Fassung merken?" on "Guten Appetit" is
not covered here: the user has not seen it yet. The values of the last
cooking are written by package 3 when a cooking ends; these criteria only
say what the recipe page shows from them.

"A cooking runs" means: a cooking of this recipe in the household is started
and neither finished nor discarded, also when it is paused.

Example recipe: "Hack-Spitzkohl-Pfanne mit Reis", Original for 4 portions,
with the lines "500 g Rinderhack", "800 g Spitzkohl", "200 g Möhren", "1
Zwiebel", "2 Knoblauchzehen", "240 g Reis (roh)", "10 g Öl", "2 TL
Paprikapulver", "1 TL Kümmel" (board 1; the Kümmel from board 4 of the same
canvas).

### F1 – The recipe page has the same parts in the same order in every state
Source: issue #1028 ("eine Ansicht des Rezepts, die in jedem Status
bearbeitbar ist"); board 1 (columns "Original, nie gekocht", "Eigene
Fassung, schon gekocht", "Während des Kochens", "Weiter unten, 6
Portionen"); notes agreement with package 3, 2026-12-23 ("Bearbeiten" always
has its place). The main button once the cooking is in its steps: proposal
2026-12-23, user may object (no source fixes its text).
Given: the example recipe.
When: I open its recipe page in each state of the table.
Then: the page shows, from top to bottom: the page head with "Bearbeiten" in
its menu "⋯" (R8); the strip of values joined to the photo, with its note
(R3); one row with the version button and "− 4 Portionen +" (R8); the
difference line when the shown Fassung is not the Original (F4) or the
cooking changed something (F16); the ingredient rows (R1); "Zubereitung" with its steps (F2 for the hint above
them); "Nährwerte" with the table (R4); and at the bottom the main button.
Changed 2026-12-25 (user, "nimm a bei tafel 6"; R3, R8): the values stand
in the strip under the photo, and the version button and the portions share
one row; "Original für 4" is no longer shown. The order of the strip, the
row and the difference line: proposal 2026-12-25, user may object.
| State                                           | Version button                          | "Portionen"                                | Main button                              |
| ----------------------------------------------- | --------------------------------------- | ------------------------------------------ | ---------------------------------------- |
| never cooked, no cooking runs                   | "Original ▾"                            | with "−" and "+"                           | "Vorbereiten"                            |
| cooked with "Mit Hähnchenhack", no cooking runs | "Mit Hähnchenhack ▾"                    | with "−" and "+"                           | "Vorbereiten"                            |
| a cooking runs, in "Vorbereiten"                | the cooking's Fassung, fixed (F5)       | this cooking's number, no "−" and "+"      | "Weiter vorbereiten"                     |
| a cooking runs, paused                          | the cooking's Fassung, fixed (F5)       | this cooking's number, no "−" and "+"      | "Weiter vorbereiten"                     |
| a cooking runs, already in its steps            | the cooking's Fassung, fixed (F5)       | this cooking's number, no "−" and "+"      | "Weiter kochen · Schritt 3" (table below); continues the cooking where it stands |
Changed 2026-12-23: user ("Ja, so": while a cooking runs, the Fassung stays
fixed and the portions change only under "Bearbeiten", F16); this differs
from board 1 "Während des Kochens", which draws "▾", "−" and "+"; the later
answer wins.
The main button once the cooking is in its steps. Source: finding of the
phone test of "Kochen und Fertig", 2026-12-24 (the page showed nothing of
the cooking being in its steps); the Kochbuch card's "Kochen · Schritt 3",
so that card and page name the same step; proposal 2026-12-24, user may
object.
| Where the cooking stands (kochmodus K32)                             | Main button                    |
| -------------------------------------------------------------------- | ------------------------------ |
| step 3 of 7, "Mit Anleitung" on                                      | "Weiter kochen · Schritt 3"    |
| step 1                                                               | "Weiter kochen · Schritt 1"    |
| step 7, the last                                                     | "Weiter kochen · Schritt 7"    |
| step 3, a timer runs (the card shows "Kochen · Timer bis …")         | "Weiter kochen · Schritt 3"    |
| step 3, then I look back at "Bereitlegen", "Utensilien" or "Mise en place" (not stored) | "Weiter kochen · Schritt 3"; the card keeps "Kochen · Schritt 3" |
| one place "Kochen" without numbered steps (kochmodus K37), or "Mit Anleitung" off | "Weiter kochen"   |
| "Portionen", or the end before "In den Vorrat legen"                 | "Weiter kochen"                |
| step 3, and a line added or swapped there is still open              | "Weiter vorbereiten" (the tap leads to "Vorbereiten") |
| in "Vorbereiten", or paused                                          | "Weiter vorbereiten", as the table above |
| before the first step: "Bereitlegen", "Utensilien", "Mise en place", choosing the pots (one stored state), or all lines ready | "Kochen" |
Changed 2026-12-24 (coordinator, after the build 0cea7aebf): the places
before the first step are one stored state and read "Kochen"; looking back
at them from a step is not stored.
And: the step is the one the cooking stands at for the whole household:
another member moving the cooking to step 4 makes the button read "Weiter
kochen · Schritt 4" without reopening the page; the Kochbuch card says
"Kochen · Schritt 4" at the same time.
And: a tap opens the cooking at the place where it stands (as before).
And: at text scale 1.3 and 2.0 and 320 dp wide the label wraps between
words and is never cut; "Schritt 3" never splits (kochmodus K20, K27).
And: a cooking is paused only from "Vorbereiten" (kochmodus P3); a pause
while it is in its steps does not exist today. Should one come, the button
names the step, as in the table (proposal 2026-12-24).
Not here: the way back from the cooking page to the recipe page (open
question for the user, coordinator 2026-12-24).
And: "Bearbeiten" stands in the menu "⋯" of the page head (R8; changed
2026-12-25, user: "versteck bearbeiten im hamburger menü") in every state
of the table and is never greyed out; while a cooking runs it opens "Für dieses Kochen ändern" (F16),
otherwise "Bearbeiten" (E1).
And: no state leaves out a part of the list above or shows the ingredients
in another way, e.g. as a checklist.
Must not: "Bearbeiten" missing while a cooking runs.

### F2 – With other portions, a hint above the steps says for whom the text's amounts are
Source: notes 2026-12-23 after phone test #1093 (user decision 2026-12-22
via the orchestrator: the steps on the recipe page stay word for word and
get a hint as in the cooking step, only with other portions); board 1
"Weiter unten, 6 Portionen" (a box with an info icon above the steps:
"Mengen im Text gelten für 4 Portionen. Du kochst 6."); kochmodus K29 (the
look of the hint). Which portions count when a Fassung has other portions
than the Original: proposal 2026-12-23, user may object (the step texts are
written for the portions of the Fassung whose steps they are).
Given: the example recipe.
| Shown Fassung, its steps                              | Portions on the page | Hint above the steps                                          |
| ----------------------------------------------------- | -------------------- | ------------------------------------------------------------- |
| Original for 4                                        | 4                    | none                                                          |
| Original for 4                                        | 6                    | "Mengen im Text gelten für 4 Portionen. Du kochst 6."         |
| Original for 4                                        | 2                    | "Mengen im Text gelten für 4 Portionen. Du kochst 2."         |
| a recipe for 1                                        | 2                    | "Mengen im Text gelten für 1 Portion. Du kochst 2."           |
| "Wie letztes Mal" for 6, steps of the Original        | 6                    | "Mengen im Text gelten für 4 Portionen. Du kochst 6."         |
| own Fassung for 6 whose steps were changed in it      | 6                    | none                                                          |
| a recipe without steps                                | any                  | none                                                          |
And: the hint never changes the steps' text; "240 g Reis mit 480 ml Wasser
aufsetzen und garen." stays as written at 6 portions.
And: the hint stands once, above the first step, as a box of its own like
the hint in the cooking step (kochmodus K29), not above every step.
Phone only: whether the hint is noticed.

### F3 – The version button opens the menu "Fassung"
Source: board 2 "Fassung wählen" (title "Fassung", one entry each with a
round mark, its name, its line, its values, and "Fassung löschen" at own
Fassungen); board 1 (button "Original ▾" under the title); mock 29.10.
(Original fixed, "Wie letztes Mal · Datum" made by itself after cooking, own
Fassungen); issue #995; user 2026-12-23 ("Ja, eigene Werte"). Order of own
Fassungen, the date with a year: proposal 2026-12-23, user may object.
Given: the example recipe, last cooked on 22 December for 6 portions with
850 g Rinderhack and without Kümmel, and the own Fassung "Mit Hähnchenhack";
no cooking runs (while one runs, the menu does not open, F5).
When: I tap the version button "Mit Hähnchenhack ▾".
Then: a sheet with the title "Fassung" opens and lists, in this order:
| Entry                        | Line under the name                                    | Values                          | "Fassung löschen" |
| ---------------------------- | ------------------------------------------------------ | ------------------------------- | ----------------- |
| "Original"                   | "Für 4 Portionen"                                      | its own (F7)                    | no                |
| "Wie letztes Mal · 22. Dez." | "Für 6 · Rinderhack 850 statt 750 g · ohne Kümmel"     | those of that cooking, no "≈"   | no                |
| "Mit Hähnchenhack"           | "Hähnchenhack statt Rinderhack · ohne Kümmel"          | its own (F7)                    | yes               |
And: the entry of the shown Fassung has the filled round mark, the others
an empty one.
And: each values line shows kcal, then F, KH, E, with "≈" when estimated,
as R3 (order: user 2026-12-23, #940).
And: own Fassungen stand in the order in which they were made, the oldest
first.
And: before the first cooking of the recipe there is no "Wie letztes Mal".
And: with only the Original, the menu still opens and lists only
"Original".
And: a cooking in another year shows the year: "Wie letztes Mal · 22. Dez.
2025".
Must not: "Fassung löschen" at "Original" or "Wie letztes Mal".

### F4 – The difference line says what a Fassung changes against the Original
Source: board 1 and board 2 (the lines "Hähnchenhack statt Rinderhack · ohne
Kümmel", "400 g Hähnchenhack statt 500 g Rinderhack · Chinakohl statt
Spitzkohl", "Für 6 · Rinderhack 800 statt 750 g · ohne Kümmel"); mock
29.10. ("+ Name" for an added line, "Wie das Original" when nothing
differs, amounts compared at the Fassung's portions); issue #995. Order of
the parts, many changes, and the 10 % for "Wie letztes Mal": proposal
2026-12-23, user may object (#995 leaves many changes open; 10 % as for
"Als Fassung merken" on "Guten Appetit").
Note: the boards draw "Wie letztes Mal" with 800 g Rinderhack for 6. All
examples of "Wie letztes Mal" in this file (F3, F4, F5, F14, F15, F22) use
850 g, because 800 g against 750 g is 6.7 % and no change under the 10 %;
800 g stays only for an own Fassung (changed 2026-12-24, coordinator;
consistent with kochmodus P33).
The line stands under the version button on the page (not for the Original)
and under the name in the menu (F3).
| The Fassung against the Original (500 g Rinderhack, 800 g Spitzkohl, 1 TL Kümmel, for 4) | Line                                                                     |
| ----------------------------------------------------------------------------------------- | ------------------------------------------------------------------------ |
| Hähnchenhack instead of Rinderhack, same amount                                           | "Hähnchenhack statt Rinderhack"                                          |
| without Kümmel                                                                            | "ohne Kümmel"                                                            |
| both of the above                                                                         | "Hähnchenhack statt Rinderhack · ohne Kümmel"                            |
| 400 g Hähnchenhack instead of 500 g Rinderhack, Chinakohl instead of Spitzkohl            | "400 g Hähnchenhack statt 500 g Rinderhack · Chinakohl statt Spitzkohl"  |
| 400 g Rinderhack, for 4                                                                   | "Rinderhack 400 statt 500 g"                                             |
| an own Fassung for 6, 800 g Rinderhack (the Original makes 750 g for 6), without Kümmel (an own Fassung's amount differs at all) | "Für 6 · Rinderhack 800 statt 750 g · ohne Kümmel" |
| "Wie letztes Mal" for 6 with 800 g Rinderhack (6.7 % off), without Kümmel                 | "Für 6 · ohne Kümmel"                                                    |
| "Wie letztes Mal" for 6 with 850 g Rinderhack (13 % off), without Kümmel                  | "Für 6 · Rinderhack 850 statt 750 g · ohne Kümmel"                       |
| for 6, every amount as the Original makes for 6                                           | "Für 6"                                                                  |
| "50 g Sahne" added                                                                        | "+ Sahne"                                                                |
| "Wie letztes Mal" for 4 with 520 g Rinderhack (4 % off)                                   | "Wie das Original"                                                       |
| "Wie letztes Mal" for 4 with 455 g Rinderhack (9 % off)                                   | "Wie das Original"                                                       |
| "Wie letztes Mal" for 4 with 450 g Rinderhack (exactly 10 % off)                          | "Rinderhack 450 statt 500 g"                                             |
| "Wie letztes Mal" for 4 with 400 g Rinderhack (20 % off)                                  | "Rinderhack 400 statt 500 g"                                             |
| only the steps changed                                                                    | "Schritte geändert"                                                      |
| one line swapped and the steps changed                                                    | "Hähnchenhack statt Rinderhack · Schritte geändert"                      |
| nothing differs                                                                           | "Wie das Original"                                                       |
And: an own Fassung's amounts count as changed whenever they differ at all;
the 10 % hold only for "Wie letztes Mal", whose amounts are what went into
the pot. "Schritte geändert": proposal 2026-12-23, user may object.
And: the parts stand in the order of the Original's lines, added lines at
the end, "Für N" first; they are joined by " · ".
And: with many changes the line shows all parts and wraps over as many
lines as it needs, with no "…".
And: the line compares with the Original, also when the Fassung was made
from another own Fassung.
And: the line is written by the app; it is not a text the user types.

### F5 – Choosing a Fassung shows it and changes nothing
Source: board 2 "Fassung wählen" and "Gleich nach dem Speichern"; mock
29.10. ("Wie letztes Mal" loads the portions and amounts of then; a line
left out last time stays as a struck row "(letztes Mal weggelassen)");
issue #995 ("Das Original bleibt immer unverändert"). Closing on the tap:
proposal 2026-12-23, user may object. While a cooking runs: user 2026-12-23
("Ja, so" to "Portionen beim laufenden Kochen nur unter „Bearbeiten“
ändern, Fassung bleibt fest?"); how the fixed state looks: proposal
2026-12-23, user may object.
Given: the menu of F3, no cooking runs, the page shows the Original at 4.
When: I tap "Mit Hähnchenhack".
Then: the menu closes; the version button reads "Mit Hähnchenhack ▾"; under
it stands its difference line; the rows show its lines and amounts; the
values line, the note, and the table show its values (F7).
When: I tap "Wie letztes Mal · 22. Dez." instead.
Then: "Portionen" stands at 6 and the rows show the amounts of that cooking,
e.g. "850 g Rinderhack", and the row of Kümmel is struck through and reads
"Kümmel (letztes Mal weggelassen)".
And: choosing never changes the Original or any Fassung, asks the AI for
nothing (Z7), and takes nothing from the Vorrat.
And: closing the menu without a tap keeps the shown Fassung.
And: while a cooking runs, the version button shows only the name of the
cooking's Fassung, without "▾", and a tap on it opens nothing; "Portionen"
shows this cooking's number without "−" and "+"; the portions change only
in "Für dieses Kochen ändern" (F16).
And: after "Fertig" or "Verwerfen" of that cooking, the button opens the
menu again and "Portionen" has "−" and "+" again.

### F6 – The page opens with the Fassung of the last cooking
Source: spec 31.10. §3 ("Vorausgewählt ist die zuletzt gewählte Fassung":
what stood in the button at the last cooking, Original, own Fassung, or
"Wie letztes Mal"); board 2 "Gleich nach dem Speichern" (the new Fassung is
shown right after saving). That it holds for the whole household, and the
rows "chosen but not cooked", "deleted", and "3.11.1": proposal 2026-12-23,
user may object (the spec's assumption, never asked).
| Before I open the recipe page                                                   | Shown Fassung on opening       |
| ------------------------------------------------------------------------------- | ------------------------------ |
| never cooked                                                                    | "Original"                     |
| last cooking started with the Original                                          | "Original"                     |
| last cooking started with "Mit Hähnchenhack"                                    | "Mit Hähnchenhack"             |
| last cooking started with "Wie letztes Mal"                                     | "Wie letztes Mal · <its date>" |
| another member of the household cooked it last, with "Mit Hähnchenhack"         | "Mit Hähnchenhack"             |
| last cooking with the Original; I then chose "Mit Hähnchenhack", did not cook, and left the page | "Original"    |
| I just saved "Fassung 2" and stay on the page                                   | "Fassung 2"                    |
| I cooked the Original, kept it on the end screen as "Fassung 2" ("Merken", kochmodus P36), then open the recipe page | "Original", the Fassung the last cooking started with (row added 2026-12-24, coordinator) |
| last cooking started with "Mit Hähnchenhack", which has since been deleted      | "Original"                     |
| a cooking runs                                                                  | the cooking's Fassung          |
| the last cooking ended in app version 3.11.1 (F23)                              | as before that cooking         |

### F7 – Every Fassung shows its own values
Source: user 2026-12-23 ("Ja, eigene Werte": every Fassung shows its own
values; never cooked: estimated with "≈"; then the real values of its last
cooking; the Kochbuch card shows the Fassung cooked last); issue #987,
comment 2026-11-18 (user: the last cooked time always counts). The rows
"Wie letztes Mal" cooked, discarded meal, "Anders teilen", two pots, "Frei
kochen", 3.11.1, and an unreadable record: notes with package 3,
2026-12-23, proposals of the sessions, user may object; the old page
"Gekocht": proposal 2026-12-23, user may object.
The values are written when a cooking ends (package 3). One row per way:
| How it came about                                                                  | Fassung shown                 | Values on the page and in the menu                                              |
| ---------------------------------------------------------------------------------- | ----------------------------- | ------------------------------------------------------------------------------- |
| never cooked, estimate there                                                       | "Original"                    | the estimate, "≈", "geschätzt, noch nie gekocht"                                |
| "Fertig" in the cooking mode after cooking the Original on 22 December             | "Original"                    | that cooking's values, no "≈", "zuletzt gekocht am 22. Dez."                    |
| "Fertig" after cooking the Original with 400 g instead of 500 g Rinderhack (changed for that cooking) | "Original"   | that cooking's values, no "≈" (the last cooked time counts, also with other amounts) |
| a cooking of the Original was discarded before "Fertig"                            | "Original"                    | as before that cooking                                                          |
| "Fertig" after cooking "Mit Hähnchenhack"                                          | "Mit Hähnchenhack"            | that cooking's values, no "≈"                                                   |
| the same, and I look at the Original                                               | "Original"                    | its estimate or its own last cooking, unchanged                                 |
| "Fertig" after cooking with "Wie letztes Mal"                                      | "Wie letztes Mal"             | that cooking's values; the Original and own Fassungen keep theirs               |
| any cooking of the recipe ended last, whatever its Fassung                         | "Wie letztes Mal"             | the values of that latest cooking                                               |
| own Fassung never cooked, the recipe was cooked with the Original                  | "Mit Hähnchenhack"            | its own estimate, "≈", "geschätzt, noch nie gekocht"                            |
| "Frei kochen" with "Ins Kochbuch" on                                               | "Original" of the new recipe  | that cooking's values, no "≈"; the menu also has "Wie letztes Mal" with "Wie das Original" |
| the old page "Gekocht" with "Ins Kochbuch" on                                      | "Original" of the new recipe  | as "Frei kochen" with "Ins Kochbuch"                                            |
| the meal of the last cooking was discarded afterwards                              | as cooked                     | that cooking's values stay                                                      |
| "Anders teilen" of the one pot from 4 to 5 portions before anything was eaten      | as cooked                     | per portion for 5 portions                                                      |
| two pots, Nudeln and Soße, cooked for 4 portions                                   | as cooked                     | the sum of both pots per 4 portions                                             |
| the cooking ended in app version 3.11.1                                            | as before                     | as before that cooking                                                          |
| the record of the last cooking cannot be read (e.g. written by a newer app)        | as if never cooked            | the estimate, "≈"; the page works                                               |
| a cooking runs                                                                     | the cooking's Fassung         | this cooking's values (R3)                                                      |
| a Vorlage put in the pot from its page                                             | (a Vorlage has no Fassungen, F24) | as today                                                                    |
And: the card of the recipe in the Kochbuch shows the values of the Fassung
cooked last (package 3).
Changed 2026-12-28 (ZS4): every "no ≈" in the table holds only when no line
of that cooking was "nicht gewogen"; with such a line the values show "≈".
Must not: a Fassung showing the values of another Fassung's cooking, except
"Wie letztes Mal", which is that cooking, and a Fassung kept from it with
"Als Fassung merken" (F14), which starts with that cooking's values.

### F8 – Name and photo change without a copy and hold for every Fassung
Source: user 2026-12-23 ("ohne kopie änderbar. gilt für alle versionen");
board 2 "Bearbeiten" ("Name und Foto gelten für alle Fassungen.").
Given: the example recipe with the own Fassung "Mit Hähnchenhack", which is
shown.
When: in "Bearbeiten" I change the name to "Hack-Kohl-Pfanne", add a new
photo, change nothing else, and tap "Weiter".
Then: the page closes back to the recipe page without the save sheet, and
no new Fassung is made.
And: the title reads "Hack-Kohl-Pfanne" and the new photo shows for the
Original, for "Wie letztes Mal", and for "Mit Hähnchenhack", on the recipe
page and on the Kochbuch card.
And: the name of the Fassung, "Mit Hähnchenhack", stays as it was.
When: I change the name and one amount and tap "Weiter".
Then: the save sheet opens for the amount (F10), and the new name holds for
every Fassung, whichever button I tap there.
Must not: a name or photo change that holds only for one Fassung.

### F9 – On "Bearbeiten" each row can change its amount, be swapped, or be removed
Source: board 2 "Bearbeiten" (amount as a button, "Austauschen", "Entfernen";
"400 g Hähnchenhack" with "statt 500 g Rinderhack", "800 g Chinakohl" with
"statt Spitzkohl"; the row "Zutat hinzufügen"); mock 29.10. (Menge ändern,
Ersetzen, Entfernen, "+ Zutat"); diary RA5 (a small removal inside an
editor does not ask); hard rule. "statt 500 g" for an amount alone, and an
amount of 0 or empty: proposal 2026-12-23, user may object.
Given: the edit page of E1, started from the Original.
| What I do                                                         | The row afterwards                                         |
| ----------------------------------------------------------------- | ---------------------------------------------------------- |
| tap "500 g" at Rinderhack, enter 400 g                            | "400 g" "Rinderhack", under it "statt 500 g"               |
| tap "500 g", enter 400 g, then enter 500 g again                  | "500 g" "Rinderhack", nothing under it                     |
| "Austauschen" at Spitzkohl, type "Chinakohl"                      | "800 g" "Chinakohl", under it "statt Spitzkohl"            |
| "Austauschen" at Rinderhack, type "400 g Hähnchenhack"            | "400 g" "Hähnchenhack", under it "statt 500 g Rinderhack"  |
| "Austauschen" at Rinderhack, leave the field empty                | "500 g" "Rinderhack", unchanged                            |
| "Austauschen" at Spitzkohl, type "Chinakohl, Wirsing"             | one row "800 g" "Chinakohl, Wirsing", under it "statt Spitzkohl"; no split |
| "Portionen" from 4 to 6, nothing else                             | "750 g" "Rinderhack", "1,2 kg" "Spitzkohl" (R6); every amount × 1,5 |
| Rinderhack set to 400 g, then "Portionen" from 4 to 6             | "600 g" "Rinderhack", under it "statt 750 g"               |
| "50 g Sahne" added, then "Portionen" from 4 to 6                  | "75 g" "Sahne"                                             |
| "Portionen" from 4 to 6, then back to 4                           | every amount as at the start; nothing counts as changed    |
| "Entfernen" at Kümmel                                             | the row leaves the list at once, without a question        |
| "Zutat hinzufügen", "50 g Sahne", Enter                           | a new row "50 g" "Sahne" at the end of the list            |
| "Entfernen" at the just added "Sahne"                             | the row leaves the list                                    |
| tap "500 g", enter 0 or leave the field empty                     | the row keeps "500 g"                                      |
And: a tap on the amount button opens a number field holding the amount,
with its unit after it and the keyboard open; Enter takes the new amount
(proposal 2026-12-23, user may object).
And: "statt …" compares with the Original's line, also when I edit an own
Fassung (board 2: the edited "Mit Hähnchenhack" shows "statt 500 g
Rinderhack").
And: none of this saves anything before "Weiter" (F10, F12), and none of it
takes from or reserves in the Vorrat.
And: "Austauschen" opens a small sheet with one text field for the new
ingredient and the keyboard open; it is not the Vorrat pick page
"Welches nimmst du?", because a recipe names an ingredient, not a Vorrat
item (mock 29.10. "Ersetzen" with a field for another ingredient; planning
2026-10-29, user 2026-12-23 "genau wie im mock").
And: the sheet offers no ready suggestions such as "Hähnchenhack" or
"Sojahack"; they would need a list of words (hard rule). A typed text
without an amount keeps the line's amount; with an amount it sets both;
empty changes nothing; comma and semicolon do not split here (proposal
2026-12-23, user may object).
And: "Portionen" makes every amount grow or shrink with it, computed from
the Original (planning 2026-10-29: "Ändert man die Portionen, rechnet die
App alle Mengen vom Original aus neu"); an amount I changed and a line I
added or swapped before scale by the same factor (proposal 2026-12-23, user
may object). Only the portions changed: the difference line reads "Für 6"
(F4), the values per portion stay as they were, and the AI is not asked
(Z7).
And: the app chooses no swap itself; the new food is the one I typed.
And: a swapped line shows its picture as I2 says ("Chinakohl": the letter
"C", then its drawn icon), an added line as I1 says; a line whose amount
alone changed keeps its icon (I2). Changed 2026-12-23 after #967.

### F10 – "Weiter" saves the changes as a new Fassung or into the own one
Source: board 2 "Speichern" (sheet "Als Fassung speichern" with the
difference line, the field "Name der Fassung", "Als neue Fassung", "„Mit
Hähnchenhack“ ändern", "Das Original bleibt, wie es ist."); board 2 "Gleich
nach dem Speichern" (the new Fassung is shown); mock 29.10. (the button
"„…“ ändern" only at an own Fassung; the messages "„…“ gespeichert. Das
Original bleibt." and "„…“ gespeichert"); user 2026-12-23 ("ändert man was
am rezept ... entsteht eine kopie"); issue #995. Closing the sheet without
a choice: proposal 2026-12-23, user may object (as diary RA2).
Given: on "Bearbeiten" I changed a line, a step, or the portions.
When: I tap "Weiter".
Then: the sheet "Als Fassung speichern" opens with the difference line of
my changes against the Original (F4), the field "Name der Fassung" (F11),
its buttons, and under them "Das Original bleibt, wie es ist.":
| Fassung I edited     | Buttons                                                  |
| -------------------- | -------------------------------------------------------- |
| "Original"           | "Als neue Fassung"                                       |
| "Wie letztes Mal"    | "Als neue Fassung"                                       |
| "Mit Hähnchenhack"   | "Als neue Fassung" and "„Mit Hähnchenhack“ ändern"       |

When: I tap a button or leave the sheet.
Then:
| What I tap                                   | Afterwards                                                                                     |
| -------------------------------------------- | ---------------------------------------------------------------------------------------------- |
| "Als neue Fassung" with "Fassung 2"          | a new own Fassung "Fassung 2" in the menu with my changes; the recipe page shows it; "„Fassung 2“ gespeichert. Das Original bleibt." |
| "„Mit Hähnchenhack“ ändern"                  | "Mit Hähnchenhack" holds my changes, keeps its place in the menu, and takes the name of the field; the recipe page shows it; "„Mit Hähnchenhack“ gespeichert" |
| the scrim, back, or dragging the sheet down  | the sheet closes; nothing is saved; "Bearbeiten" is open with all my changes                   |
And: in every case the Original keeps its lines, amounts, portions, and
steps, and the other Fassungen stay as they were.
And: the household sees the new or changed Fassung in its menu.
And: the values of the saved Fassung follow Z7, R5, and F17.

### F11 – The name of a Fassung
Source: issue #995 (renamable, "Fassung N" by default); mock 29.10. (the
field starts with "Fassung N"; "„…“ ändern" keeps the Fassung's name when
the field is left as it is). The number when names are taken, an empty
name, and a name in use: proposal 2026-12-23, user may object.
Given: the sheet "Als Fassung speichern" of the example recipe.
The field always starts with "Fassung N"; N is the smallest number above
the count of own Fassungen that no Fassung of the recipe uses as "Fassung
N":
| Own Fassungen already there                 | Edited Fassung      | The field starts with  |
| ------------------------------------------- | ------------------- | ---------------------- |
| none                                        | "Original"          | "Fassung 1"            |
| "Mit Hähnchenhack"                          | "Original"          | "Fassung 2"            |
| "Fassung 2" (after "Fassung 1" was deleted) | "Original"          | "Fassung 3"            |
| "Mit Hähnchenhack"                          | "Mit Hähnchenhack"  | "Fassung 2"            |

When: I tap a button.
Then:
| What the field holds                                      | Button                         | Result                                                                    |
| --------------------------------------------------------- | ------------------------------ | ------------------------------------------------------------------------- |
| "Fassung 2", as it started                                | "Als neue Fassung"             | saved as "Fassung 2"                                                      |
| "Mit Chinakohl"                                           | "Als neue Fassung"             | saved as "Mit Chinakohl"                                                  |
| empty, or only spaces                                     | "Als neue Fassung"             | saved as "Fassung 2"                                                      |
| "Mit Hähnchenhack" (in use)                               | "Als neue Fassung"             | nothing is saved; under the field: "Diesen Namen hat schon eine Fassung." |
| "mit hähnchenhack " (in use, other case, a space)         | "Als neue Fassung"             | the same                                                                  |
| "Original" or "Wie letztes Mal"                           | "Als neue Fassung"             | the same                                                                  |
| "Fassung 2", as it started, or empty                      | "„Mit Hähnchenhack“ ändern"    | saved; the name stays "Mit Hähnchenhack"                                  |
| "Hähnchen-Pfanne"                                         | "„Mit Hähnchenhack“ ändern"    | saved; the Fassung is now called "Hähnchen-Pfanne"                        |
And: the version button and the menu show the name in full (F21).

### F12 – Nothing to save means no sheet and no copy
Source: user 2026-12-23 (a change makes a copy; name and photo change
without one); Z7 ("nothing" asks no AI). The rows themselves: proposal
2026-12-23, user may object.
Given: "Bearbeiten" of the example recipe.
| What I changed before "Weiter"                           | Edited Fassung      | "Weiter" does                                                              |
| -------------------------------------------------------- | ------------------- | -------------------------------------------------------------------------- |
| nothing                                                  | "Original"          | the page closes; nothing is saved; no new Fassung                          |
| nothing                                                  | "Wie letztes Mal"   | the page closes; nothing is saved; no new Fassung                          |
| nothing                                                  | "Mit Hähnchenhack"  | the sheet opens with only "„Mit Hähnchenhack“ ändern", to rename it        |
| an amount from 500 g to 400 g and back to 500 g          | "Original"          | as nothing                                                                 |
| only the name or the photo                               | any                 | as F8                                                                      |
| one amount                                               | any                 | the sheet of F10                                                           |
| only "Portionen" from 4 to 6                             | "Original"          | the sheet of F10 with the difference line "Für 6"                          |
And: "Weiter" is never locked on this page.

### F13 – A Fassung is deleted after a question and comes back with "Rückgängig"
Source: board 2 "Fassung wählen" (the button "Fassung löschen" at an own
Fassung); mock 29.10. (deleting the shown Fassung shows the Original; the
message "„…“ gelöscht" with "Rückgängig"); issue #995 ("mit Rückgängig
löschen"); Decision A and Decision Dialog of the section "Rückfrage vor
Datenverlust" below (diary RA1–RA3: ask first with the confirm dialog; the
deed button carries the tapped label; "Behalten"; "Rückgängig" stays). The
title, the sentence, and that "Rückgängig" shows it again: proposal
2026-12-23, user may object.
Given: the menu of F3 with the own Fassung "Mit Hähnchenhack".
When: I tap "Fassung löschen" at "Mit Hähnchenhack".
Then: the confirm dialog opens with the title "„Mit Hähnchenhack“
löschen?", the sentence "Wir löschen diese Fassung. Das Original bleibt.",
the deed button "Fassung löschen", and the safe button "Behalten".
| What I do                                   | Afterwards                                                                                       |
| ------------------------------------------- | ------------------------------------------------------------------------------------------------ |
| "Behalten", the scrim, or back              | nothing changes; the menu is open as before                                                      |
| "Fassung löschen", it was not shown         | the dialog and the menu close, so the message can be seen; "„Mit Hähnchenhack“ gelöscht" with "Rückgängig"; the shown Fassung stays |
| "Fassung löschen", it was shown             | as above, and the page shows the Original                                                        |
| then "Rückgängig"                           | it is back in the menu with its lines, name, and values, and shown again if it was shown before |
And: its values go with it, and the household no longer sees it.
And: "Wie letztes Mal" stays when the deleted Fassung was the one cooked
last, because it is that cooking; the next opening shows the Original (F6).
And: a running cooking that started with it goes on with its lines (F19).

### F14 – "Als Fassung merken" keeps "Wie letztes Mal" as an own Fassung
Source: mock 29.10. (with "Wie letztes Mal" shown, "Als Fassung merken"
stands under the title and opens the save sheet); spec 31.10. §2.3; issue
#995 ("„Als Fassung merken“ bei „Wie letztes Mal“"). Its values: proposal
2026-12-23, user may object. Its place (it stood next to the version button
before): phone test 2026-12-25 (the version button, "Als Fassung merken" and
the portions wrapped and looked torn); changed by the coordinator's decision
2026-12-25, user may object.
Given: the example recipe shows "Wie letztes Mal · 22. Dez." (6 portions,
850 g Rinderhack, 310 g Möhren, without Kümmel), and no cooking runs.
When: I look at the page.
Then: the version button stands on a line of its own, as wide as its text
needs; on the line below it stand "Als Fassung merken" at the left and the
portions at the right, both centered on that line. At 360 wide and the normal
text size each of the two texts is one line. Nothing is cut and no "…"
stands; a text that does not fit (a long name, large text) wraps inside its
own part, and nothing overlaps. With text so large that a word of "Als
Fassung merken" has no room beside the portions, the portions stand below it,
still at the right. Without "Als Fassung merken" the row is the one of R8.
When: I tap it.
Then: the sheet "Als Fassung speichern" opens with "Für 6 · Rinderhack 850
statt 750 g · ohne Kümmel", the field with "Fassung 1" (F11), and only
"Als neue Fassung".
When: I tap "Als neue Fassung".
Then: the own Fassung "Fassung 1" is in the menu with 6 portions, 850 g
Rinderhack, 300 g Möhren, and no Kümmel, and the page shows it.
And: a line whose amount last time was less than 10 % off the amount of
the Fassung that was cooked, at those portions, keeps that Fassung's
amount in the new Fassung (here Möhren: 310 g against 300 g, 3 %); a line
10 % or more off keeps the amount of that cooking (here Rinderhack 850 g).
Source: as kochmodus P37 (changed 2026-12-24, coordinator; proposal, user
may object).
And: it shows the values of that cooking without "≈", with the note "pro
Portion · zuletzt gekocht am 22. Dez."; the AI is asked only as Z7 says.
Changed 2026-12-28 (ZS4): with "≈" when a line of that cooking was "nicht
gewogen".
Changed 2026-12-29 (ZS3; proposal, user may object): the values of a cooking
hold for the whole portion only, so the page that shows the new Fassung asks
once for its values per line. The values of that cooking stay on the page.
And: "Wie letztes Mal" stays in the menu as it was.
And: "Als Fassung merken" does not stand on the page while the Original or
an own Fassung is shown, or while a cooking runs.

### F15 – "Wie letztes Mal" keeps its amounts until I change the portions
Source: mock 29.10. and the notes "Fassungen: was schon feststeht"
("Wie letztes Mal" loads portions and amounts of then; other portions are
computed from the Original; a line that was different asks "Letztes Mal
800 g bei 6 Portionen. So lassen?" with "Bei 800 g bleiben" and "Original:
500 g"); issue #995. Swapped and removed lines, going back to 6, and the
10 %: proposal 2026-12-23, user may object. The mock draws 800 g; the
example uses 850 g (note in F4, changed 2026-12-24).
Given: "Wie letztes Mal · 22. Dez." is shown: 6 portions, 850 g Rinderhack
(the Original makes 750 g for 6), Chinakohl instead of Spitzkohl, without
Kümmel, all other amounts as the Original makes for 6.
When: I set "Portionen" to 4.
Then: every amount that was as the Original's last time is computed from
the Original for 4, e.g. "200 g Möhren" and "800 g Chinakohl".
And: the row "Rinderhack" keeps "850 g" and shows under it "Letztes Mal
850 g bei 6 Portionen. So lassen?" with "Bei 850 g bleiben" and "Original:
500 g".
| What I do                  | Row "Rinderhack" afterwards                 |
| -------------------------- | ------------------------------------------- |
| tap "Bei 850 g bleiben"    | "850 g", the question is gone               |
| tap "Original: 500 g"      | "500 g", the question is gone               |
| set "Portionen" back to 6  | "850 g", the question is gone               |
And: only lines whose amount last time was 10 % or more off the Original's
amount for those portions ask; here only "Rinderhack".
And: Chinakohl stays instead of Spitzkohl, and the Kümmel row stays struck
as "Kümmel (letztes Mal weggelassen)" (F5).
And: none of this changes "Wie letztes Mal" or the Original; it changes only
what the page shows and what a cooking started now takes (F22).

### F16 – While a cooking runs, "Bearbeiten" changes only this cooking
Source: board 2 "Bearbeiten beim Kochen" (title "Für dieses Kochen ändern";
the box "Das Original bleibt, wie es ist. Nach dem Kochen kannst du dir das
als Fassung merken."; no name and no photo; rows with "Im Rezept 500 g" and
"statt Spitzkohl"; "Zutat hinzufügen"; the button "Für dieses Kochen
übernehmen"); board 1 "Während des Kochens" ("Für dieses Kochen geändert:
Rinderhack 400 statt 500 g · Chinakohl statt Spitzkohl"); user 2026-12-23
(the pencil never changes the Original, also while a cooking runs); user
decision of the Kochmodus MVP (A9: "Gilt für dieses Kochen. Das Rezept
bleibt, wie es ist."); spec 31.10. §2.3; hard rule. No steps part, the
state of a swapped or added line, "Entfernen" as "Weglassen", and an
amount change keeping its Vorrat item: proposal 2026-12-23, user may
object. Portions: user 2026-12-23 ("Ja, so" to "Portionen beim laufenden
Kochen nur unter „Bearbeiten“ ändern, Fassung bleibt fest?"); how the
amounts and lines follow: proposal 2026-12-23, user may object.
Given: a cooking of the example recipe runs with the Original; "Rinderhack"
is answered with a Vorrat item, "Spitzkohl" is open.
When: I tap "Bearbeiten".
Then: the page "Für dieses Kochen ändern" opens with the box above,
"Portionen" with its stepper at this cooking's portions, the rows
of this cooking, "Zutat hinzufügen", and the button "Für dieses Kochen
übernehmen"; it has no name field, no photo, and no steps.
| What I do, then "Für dieses Kochen übernehmen"   | In this cooking                                                                              |
| ------------------------------------------------ | -------------------------------------------------------------------------------------------- |
| Rinderhack from 500 g to 400 g                   | the line counts with 400 g and keeps its Vorrat item; row "400 g Rinderhack", "Im Rezept 500 g" |
| "Austauschen" at Spitzkohl, choose Chinakohl     | "Welches nimmst du?" opens as in "Vorbereiten" (kochmodus P11, P13); the line is "Chinakohl" with "statt Spitzkohl" |
| "Entfernen" at Kümmel                            | the line is weggelassen, as "Weglassen" in "Vorbereiten"                                     |
| "Zutat hinzufügen", "50 g Sahne"                 | a new open line "50 g Sahne"                                                                 |
| nothing                                          | nothing changes                                                                              |
And: afterwards the recipe page shows under the version button "Für dieses
Kochen geändert: " and the parts of F4 against the Fassung the cooking
started with, e.g. "Für dieses Kochen geändert: Rinderhack 400 statt 500 g ·
Chinakohl statt Spitzkohl".
And: when the Fassung the cooking started with was deleted meanwhile
(F19), the line compares with the lines the cooking started with, which
the cooking keeps; it reads the same as before the deletion (changed
2026-12-24, coordinator; proposal, user may object).
And: the Original and every Fassung stay as they were; no save sheet opens;
no Fassung is made; the AI is not asked (Z7).
And: after the cooking ends, these changes stand under "Wie letztes Mal".
And: the app chooses no Vorrat item for a swapped or added line; an added
line stays open until the cook answers it in "Vorbereiten".
And: closing the page with "Schließen" changes nothing in the cooking; with
changes it asks first, with the confirm dialog of the section "Rückfrage
vor Datenverlust (Issue: #1091)" below (Decision Dialog, diary RA4).
And: comma and semicolon split an added line as E3 says.

Portions in this cooking. Given: the cooking runs for 4 portions;
"Rinderhack" is set to 400 g in this cooking and holds a Vorrat item with
1000 g free; "50 g Sahne" was added; "Möhren" was weighed at 210 g;
"Kümmel" is weggelassen; "Paprikapulver" is "Nicht wiegen"; "Spitzkohl" is
swapped to "Chinakohl" and holds a Vorrat item with 900 g free.
When: I set "Portionen" from 4 to 6 and tap "Für dieses Kochen übernehmen".
Then:
| Line                         | In this cooking afterwards                                                                    |
| ---------------------------- | --------------------------------------------------------------------------------------------- |
| Reis (roh), as in the recipe | "360 g" instead of "240 g", from the Fassung for 6                                            |
| Rinderhack, 400 g here       | "600 g" (× 1,5, as F9), keeps its Vorrat item; 600 g are held in the Vorrat instead of 400 g  |
| Sahne, added with 50 g       | "75 g"                                                                                        |
| Möhren, weighed 210 g        | keeps 210 g                                                                                   |
| Kümmel, weggelassen          | stays weggelassen                                                                             |
| Paprikapulver, Nicht wiegen  | stays "nicht gewogen"; its estimate grows to 6 portions (kochmodus P43)                       |
| Chinakohl, 800 g, 900 g free | "1,2 kg" needed, more than is free: the line is open again and "Vorbereiten" asks as kochmodus P15; the app picks no other food; it stays "Chinakohl" with "statt Spitzkohl" |
And: under the version button: "Für dieses Kochen geändert: Für 6 ·
Rinderhack 600 statt 750 g · Chinakohl statt Spitzkohl · ohne Kümmel ·
+ Sahne", in the order of F4 (added lines at the end; changed 2026-12-24,
coordinator).
| Where the cooking stands      | 4 → 6, then "Für dieses Kochen übernehmen"            | then 6 → 4 the same way                                   |
| ----------------------------- | ----------------------------------------------------- | --------------------------------------------------------- |
| in "Vorbereiten"              | as the table above; "Weiter vorbereiten" goes on      | every amount as before the change; Rinderhack 400 g; the held amounts go back; Chinakohl's 800 g fit again but the line stays open until I answer it |
| paused                        | the same, and the cooking stays paused                | the same                                                  |
| already in its steps          | the same; the tiles of the steps show the new amounts | the same                                                  |
And: nothing changes in the cooking or in the Vorrat before "Für dieses
Kochen übernehmen"; closing the page leaves the portions as they were.
And: the recipe page then shows "Portionen" at 6 for this cooking (F5).

### F17 – Values that could not be estimated
Source: rule AI per version (a failed call still saves the Fassung); Z6
(saved anyway, a notice, later tries without the cook); user 2026-12-23
("Ja, eigene Werte"; "≈" while estimated). The text in the place of the
values, and one try per app start: proposal 2026-12-23, user may object
(the "wir" voice; Z6 leaves its own notice open).
| Situation                                                                | Values line on the page                                  | Table (R4)    | Menu entry      |
| ------------------------------------------------------------------------ | -------------------------------------------------------- | ------------- | --------------- |
| the estimate of a just saved Fassung runs                                | "Nährwerte werden geschätzt …" (R5)                      | every row "–" | no values line  |
| the call failed (offline, or the AI gave no answer)                      | "Wir konnten die Nährwerte noch nicht schätzen."         | every row "–" | no values line  |
| a later try succeeds while the page is open                              | the values with "≈" (R3)                                 | the values    | the values      |
| an older recipe whose Original has no estimate and was never cooked      | "Wir konnten die Nährwerte noch nicht schätzen."         | every row "–" | no values line  |
| only amounts changed, the estimate it starts from has values per line (a saved Rezeptidee) | the recomputed values with "≈" at once, no waiting line | the values | the values |
| only amounts changed, the estimate has values only for the whole portion (typed by hand) | saved at once; "Nährwerte werden geschätzt …" until the new estimate comes (R5) | every row "–" | no values line |
And: the Fassung is saved in every row; a failed call shows the notice of
Z6.
And: a later try runs without the cook doing anything (Z6), at most once per
start of the app.
Must not: 0 kcal or 0 g for a Fassung without values; the values of the
Original shown for a Fassung that has none.
Changed 2026-12-28 (ZS1, ZS3): every new estimate has values per line; the
row "values only for the whole portion (typed by hand)" holds only for an
estimate made before that change. Such an old estimate is asked anew once
when its page opens (ZS3), and its old values stay until then.

### F18 – A deleted recipe takes its Fassungen with it, and "Rückgängig" brings all back
Source: D1 (the recipe is deleted after the question, "Rückgängig" as
today); notes with package 3, 2026-12-23 ("beim Löschen des Rezepts gehen
alle weg, „Rückgängig“ holt alle zurück").
Given: the example recipe with "Mit Hähnchenhack" and "Wie letztes Mal ·
22. Dez.", last cooked with "Mit Hähnchenhack".
When: I delete the recipe as D1 says.
Then: the recipe, its Fassungen, "Wie letztes Mal", and their values are
gone for the whole household.
When: I tap "Rückgängig".
Then: the recipe is back with "Mit Hähnchenhack", "Wie letztes Mal · 22.
Dez.", and the values of each, and it opens with "Mit Hähnchenhack" (F6).

### F19 – A Fassung deleted or changed by someone else in the household
Source: user 2026-12-23 (the Fassungen belong to the recipe, which belongs
to the household); mock 29.10. (a deleted shown Fassung shows the
Original). The message, the sheet without "ändern", and the running
cooking: proposal 2026-12-23, user may object.
| While I …                                                      | another member …                       | I see                                                                                          |
| -------------------------------------------------------------- | -------------------------------------- | ---------------------------------------------------------------------------------------------- |
| look at the recipe page with "Mit Hähnchenhack" shown          | deletes "Mit Hähnchenhack"             | the page shows the Original; "„Mit Hähnchenhack“ gibt es nicht mehr."                          |
| have the menu open                                             | deletes "Mit Hähnchenhack"             | the entry leaves the menu                                                                      |
| edit "Mit Hähnchenhack" on "Bearbeiten"                        | deletes it                             | my changes stay; after "Weiter" the sheet offers only "Als neue Fassung"                       |
| look at the recipe page                                        | saves "Fassung 2"                      | "Fassung 2" appears in the menu; the shown Fassung stays                                       |
| look at "Mit Hähnchenhack"                                     | changes it with "„…“ ändern"           | the page shows its new lines and amounts                                                       |
| cook with "Mit Hähnchenhack"                                   | deletes it                             | the cooking goes on with its lines; after "Fertig" it stands under "Wie letztes Mal"           |

### F20 – Without internet
Source: proposal 2026-12-23, user may object (the app keeps a save on the
phone and sends it when the connection is back; the estimate needs the AI,
F17).
| Offline I …                                      | Then                                                                                                       |
| ------------------------------------------------ | ---------------------------------------------------------------------------------------------------------- |
| open a recipe page and switch Fassungen          | everything shows as online, with the values already known                                                  |
| save a Fassung with only other amounts, from a saved Rezeptidee | it is in the menu at once, with recomputed values                                           |
| save a Fassung with only other amounts, from a recipe typed by hand | it is in the menu at once; "Wir konnten die Nährwerte noch nicht schätzen." (F17); the estimate follows online |
| save a Fassung with a swapped line               | it is in the menu at once; "Wir konnten die Nährwerte noch nicht schätzen." (F17); the estimate follows online |
| delete a Fassung, then "Rückgängig"              | as online (F13)                                                                                            |
| change the name or the photo                     | it shows at once on my phone                                                                               |
And: the household sees these changes once my phone is online again.

### F21 – Large text: names and lines wrap, nothing is cut
Source: B7 (names whole; the macro line breaks only between its groups);
kochmodus K29 (the hint wraps at 2.0); proposal 2026-12-23 for the places
named here, user may object.
Given: text scale 2.0, a screen 320 wide, light and dark mode, and the own
Fassung "Hähnchen und Chinakohl mit extra viel Knoblauch".
| Place                                  | At text scale 2.0                                                                                  |
| -------------------------------------- | -------------------------------------------------------------------------------------------------- |
| version button                         | the whole name, wrapped at word boundaries, with "▾" visible while no cooking runs; no "…"        |
| difference line                        | all parts, wrapped; no "…"                                                                         |
| values line                            | breaks only between "≈ 675 kcal", "F 29 g", "KH 62 g", "E 41 g"; each group stays whole          |
| menu "Fassung"                         | every name, line, and values line whole; "Fassung löschen" stays reachable                         |
| sheet "Als Fassung speichern"          | "Als neue Fassung" and "„Hähnchen und Chinakohl mit extra viel Knoblauch“ ändern" wrap; no "…"     |
| portions hint                          | wraps; "4 Portionen" stays on one line                                                             |
| nutrition table                        | each name and value whole; a long name wraps, its value stays on its row                           |
| "Für dieses Kochen übernehmen"         | the whole label                                                                                    |
And: nothing overflows or is cut in any of these places.
Phone only: how it reads at this size.

### F22 – Starting a cooking hands over the shown Fassung
Source: spec 31.10. §2.1 ("Zeilen aus dem Rezept bzw. der gewählten
Fassung") and §3 (the cooking keeps its Fassung); notes agreement with
package 3, 2026-12-23 (what the cooking remembers: nothing for the
Original, the Fassung, or "last-cook"; package 3 takes it into the last
cooking); hard rule.
Given: the recipe page, no cooking runs.
When: I tap "Vorbereiten".
Then: the cooking starts with the lines, amounts, and portions the page
shows, and remembers which Fassung it started with:
| Shown when "Vorbereiten" is tapped                          | The cooking's lines and portions                     | The cooking remembers  |
| ----------------------------------------------------------- | ---------------------------------------------------- | ---------------------- |
| "Original" at 4                                             | the Original's lines for 4                           | no Fassung             |
| "Original" at 6                                             | the Original's lines for 6                           | no Fassung             |
| "Mit Hähnchenhack"                                          | its lines, e.g. "500 g Hähnchenhack", no Kümmel      | that Fassung, by its id, not by its name |
| "Mit Hähnchenhack", renamed to "Hähnchen-Pfanne" while the cooking runs | its lines as at the start              | the same Fassung; after "Fertig" its values show at "Hähnchen-Pfanne" |
| "Wie letztes Mal · 22. Dez." at 6                           | 850 g Rinderhack, the rest for 6; Kümmel starts as weggelassen | "Wie letztes Mal" ("last-cook") |
| "Wie letztes Mal" at 4 after "Bei 850 g bleiben" (F15)      | 850 g Rinderhack, the rest for 4                     | "Wie letztes Mal" ("last-cook") |
Kümmel starting as weggelassen, and the rename row: proposal 2026-12-23,
user may object.
And: after "Fertig", that Fassung shows the cooking's values (F7), "Wie
letztes Mal" is this cooking, and the next opening shows that Fassung (F6).
And: while the cooking runs, "Vorbereiten" and the recipe page show the
cooking's lines, also when the Fassung is changed or deleted meanwhile
(F19).
And: the start chooses nothing from the Vorrat; every line starts open as
today.

### F23 – An older app (3.11.1) in the same household
Source: notes 2026-12-23 ("Fassung am Kochvorgang", read on the code of
v3.11.1: the old app reads and changes only the cooking's own part and
leaves the rest); proposal 2026-12-23 for the rows, user may object.
| In app version 3.11.1 someone …                                     | Then                                                                                                   |
| ------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------ |
| opens the Kochbuch and a recipe with Fassungen                      | both work; that app shows the Original                                                                 |
| starts a cooking                                                    | it cooks the Original, as that app does today                                                          |
| continues a cooking started with "Mit Hähnchenhack" in the new app | it cooks with that cooking's lines and can finish it; no last cooking is recorded, the values stay as before |
| edits the recipe with its pencil                                    | that app changes the Original; own Fassungen keep their lines; their difference lines compare with the changed Original |
| deletes the recipe                                                  | it is gone in the new app too; its Fassungen show nowhere                                              |
And: in the new app, a cooking started in 3.11.1 shows as a cooking of the
Original.
Must not: the Kochbuch, a recipe page, or a running cooking failing to show
in 3.11.1 because of Fassungen.

### F24 – A new recipe starts with only the Original
Source: issue #995 (Original fixed; "Wie letztes Mal" made by itself from
the last cooking); mock 29.10. ("Wie letztes Mal" only after a cooking); Z1 (the ways a recipe
comes to exist); notes with package 3, 2026-12-23 ("Frei kochen" with "Ins
Kochbuch" records its cooking at once). The old page "Gekocht" and the
Vorlagen: proposal 2026-12-23, user may object.
| The recipe came to exist by                                 | Menu "Fassung" right after              |
| ----------------------------------------------------------- | --------------------------------------- |
| Selbst tippen                                               | "Original"                              |
| Scannen, then saved                                         | "Original"                              |
| Liste einfügen, then saved                                  | "Original"                              |
| Aus Link                                                    | "Original"                              |
| text shared from another app                                | "Original"                              |
| Rezeptidee, "Im Kochbuch speichern"                         | "Original"                              |
| Frei kochen, "Ins Kochbuch" on                              | "Original", "Wie letztes Mal · <date>"  |
| the old page "Gekocht", "Ins Kochbuch" on                   | "Original", "Wie letztes Mal · <date>"  |
And: Vorlagen get no version button in this round.

## KI-Zuordnung: Symbol und Kochschritt je Zutat

These criteria live here because the assignment belongs to the saved recipe:
it is made when a Kochbuch flow saves or reads in a recipe, and the cooking
mode only reads it (kochmodus K10–K16, V1–V2). The data sits on the saved
recipe document, which the Vorrat feature stores.

Changed 2026-12-22 (#967; correction of the #967 session 2026-12-22: no
released app reads the AI's symbols, they reached master on 2026-12-06 and
v3.11.1 does not have them): the AI's symbol per line is gone. The app
neither shows nor stores it; a symbol the AI still sends is passed over.
A line's picture is the drawn icon of its food (core widgets G1; I1 below).
The step assignment of the AI stays as it is. In Z1–Z7 every "symbol"
part is struck as each criterion says; their step parts hold unchanged.

### Z1 – The AI gives every line a symbol and its steps when a recipe is saved or read in
Source: decision 2026-12-04 (the AI assigns ingredient → step, no word list;
at saving, or together with reading a recipe in by AI: scan, list, link,
recipe idea; the same call chooses one symbol per ingredient from the fixed
list of the existing symbols); hard rule.
Given: a recipe comes to exist by one of the flows below.
When: it is saved.
Then: every line has a symbol from the shopping list's symbols, and every
step knows which lines it uses, both from the AI.
| Flow                                                                  | When the AI is asked                          |
| --------------------------------------------------------------------- | --------------------------------------------- |
| Selbst tippen, "Ohne Anleitung speichern" or "Rezept speichern"       | at saving                                     |
| Scannen, then saved in the editor                                      | with the scan's AI reading, or at saving       |
| Liste einfügen, read by the AI, then saved                             | with the AI reading, or at saving              |
| Liste einfügen without an AI answer (read by rules), then saved       | at saving                                     |
| Aus Link, a link that is read and saved at once                        | at saving                                     |
| Aus Link, an unreadable link that opens the editor, then saved         | at saving                                     |
| Text shared from another app: a link                                   | at saving, as "Aus Link"                      |
| Text shared from another app: other text, saved in the editor          | at saving                                     |
| Rezeptidee, "Im Kochbuch speichern"                                     | with the AI making the idea, or at saving     |
| Bearbeiten, then "Als neue Fassung" or "„…“ ändern" (F10)              | at saving of the Fassung, only as Z7 says     |
| Frei kochen, "Ins Kochbuch" on                                         | when the recipe is saved                      |
| "Gekocht" page, "Ins Kochbuch" on                                      | when the recipe is saved                      |
| "Neue Vorlage", saved                                                  | at saving                                     |
Source for the last three rows: user decision 2026-12-04 (Lücke 2: all
recipes get symbols and the step assignment at saving). Changed 2026-12-23:
the row "Bearbeiten" saves a Fassung (user 2026-12-23, "entsteht eine
kopie"), and the AI is asked only as Z7 says (rule AI per version).
And: a recipe without steps still gets a symbol for every line.
Phone only: whether the real AI picks fitting symbols and steps.
Changed 2026-12-22 (#967, see the section note): the AI gives only the
steps. "every line has a symbol from the shopping list's symbols", "a recipe
without steps still gets a symbol" and the symbol half of "Phone only" no
longer hold. A recipe without steps needs nothing from the AI for its
lines; their icons come as I1 says.
Changed 2026-12-22 (proposal 2026-12-22, user may object; core widgets
E57): a recipe or Vorlage without steps is never sent to the AI. The
table now reads:
| Flow                                                                  | When the AI is asked                          |
| --------------------------------------------------------------------- | --------------------------------------------- |
| Selbst tippen, "Ohne Anleitung speichern"                             | not asked                                     |
| Selbst tippen, "Rezept speichern"                                     | at saving                                     |
| "Neue Vorlage", saved                                                  | not asked                                     |
| every other row of the table above                                    | as above, only when the recipe has steps; without steps not asked |

### Z2 – The assignment follows the AI, not the words of the step
Source: decision 2026-12-04 (the AI makes the assignment, no word list);
decisions 2026-10-26 and 2026-11-18 (no word lists).
Given: the recipe with the lines "1 Zwiebel", "1 Dose Thunfisch", "1 Dose
Mais", "2 EL Mayonnaise" and the steps "Nudeln kochen." and "Alles
verrühren.", and the AI answers: step 2 uses Thunfisch, Mais, Mayonnaise;
step 1 uses no line.
When: the recipe is saved.
Then: step 2 uses exactly the lines "1 Dose Thunfisch", "1 Dose Mais", "2 EL
Mayonnaise", although its sentence names none of them.
And: step 1 uses no line, and "1 Zwiebel" belongs to no step.

### Z3 – The AI is asked once per recipe and once per Fassung
Source: decision 2026-12-04 (each recipe gets a marker whether the
assignment is there).
Changed 2026-12-22 (#967, see the section note): "its symbols and" is
struck; the Given is a recipe that has its step assignment.
Changed 2026-12-23: rule AI per version (each Fassung keeps its own
estimate and assignment, made once at its saving).
Given: a recipe, and its own Fassung "Mit Hähnchenhack", each of which
already has its step assignment and estimate (no symbols from the AI,
#967).
When: I open its recipe page, switch between its Fassungen in the menu,
prepare it, cook it, or open the app again.
Then: the AI is not asked again for the recipe or for the Fassung.

### Z4 – Old recipes get their assignment once, without the cook
Source: decision 2026-12-04 (recipes without the marker are filled in once,
in one run).
Given: recipes saved before this round, with lines and steps, and no
symbols or step assignment.
When: the one-time fill-in has run.
Then: each of these recipes has a symbol for every line and its step
assignment, and the cook did nothing for it.
And: a recipe that already had its assignment is not asked again.
And: a second start of the app does not run the fill-in for these recipes
again.
Changed 2026-12-22 (#967, see the section note): the fill-in gives the step
assignment only, no symbol per line. The lines of old recipes get their
drawn icons as I1 says (core widgets G4: items from before this version are
asked once).
Changed 2026-12-22 (proposal 2026-12-22, user may object; core widgets
E57): an old recipe or Vorlage without steps is not asked; it counts as
done, and a later start does not ask for it either.

### Z5 – An unknown symbol shows the general symbol
Retired 2026-12-22: the AI's symbols are gone (#967, see the section note).
An icon this app version does not draw shows the letter until new drawings
come (core widgets G9); nothing fails and the line shows its text as usual.

### Z6 – Without an AI answer the recipe is saved anyway, with a notice
Source: user decision 2026-12-04 (answer to criteria question 1, and its
addition "fehler trotzdem zeigen").
Given: I save a new recipe by "Rezept speichern", and the AI gives no answer
(offline, or the call fails).
When: the save ends.
Then: the recipe is in the Kochbuch with its name, portions, lines, and
steps.
And: I see a notice that the AI did not answer.
And: every line shows the general symbol on the recipe page and in
Vorbereiten, and its cooking steps show no tiles (kochmodus K16).
When: the AI answers on a later try.
Then: the recipe gets its symbols and step assignment without the cook
doing anything, and the AI is not asked again afterwards (Z3).
| Flow                          | AI fails at         | Recipe saved | Notice shown |
| ----------------------------- | ------------------- | ------------ | ------------ |
| Selbst tippen                 | saving              | yes          | yes          |
| Bearbeiten, a Fassung with a swapped or added line saved | saving | yes, the Fassung (F17) | yes |
| Rezeptidee, "Im Kochbuch speichern" | saving        | yes          | yes          |
Open: the wording and the place of the notice are not decided yet.
Changed 2026-12-22 (#967, see the section note): the lines no longer show
"the general symbol" when the AI gives no answer. Each line shows its drawn
icon or its letter as I1 says, whether the AI answered or not; only the
step tiles wait for the AI (kochmodus K16). "gets its symbols and" in the
later try is struck.
Changed 2026-12-22 (proposal 2026-12-22, user may object; core widgets
E57): a recipe saved without steps is not sent to the AI, so it shows no
notice, also offline.
| Flow                                           | AI asked | Recipe saved | Notice shown |
| ---------------------------------------------- | -------- | ------------ | ------------ |
| Selbst tippen, "Ohne Anleitung speichern", offline | no   | yes          | no           |
| Bearbeiten, the last step removed, offline     | no       | yes          | no           |
Changed 2026-12-23: the row "Bearbeiten" saves a Fassung (user 2026-12-23;
rule AI per version: a failed call still saves the Fassung).

### Z7 – A Fassung asks the AI only for new or swapped lines and changed steps
Source: user decision 2026-12-04 (answer to criteria question 3). Changed
2026-12-23: rule AI per version (only other amounts or a removed line need
no AI; "Wie letztes Mal" never calls it); user 2026-12-23 (an edit saves a
Fassung; name and photo hold for all Fassungen without a copy). The rows
"Als Fassung merken", "Für dieses Kochen übernehmen", and "the Fassung it
starts from has no estimate": proposal 2026-12-23, user may object.
Given: a recipe with steps whose chosen Fassung has its step assignment and
estimate; its lines show their drawn icons (I1).
When: I change it on the edit page and save as F10 says, or do what the
table says.
Then (the AI gives two things: the estimate of the values, and the step
assignment; it gives no picture for a line):
| What I changed or did                                               | Estimate asked            | Step assignment asked     | Afterwards                                                                    |
| ------------------------------------------------------------------- | ------------------------- | ------------------------- | ----------------------------------------------------------------------------- |
| only the name                                                       | no                        | no                        | as before, for every Fassung                                                  |
| only the photo                                                      | no                        | no                        | as before, for every Fassung                                                  |
| nothing                                                             | no                        | no                        | as before                                                                     |
| only the portions (every amount grows with them, F9)                | no                        | no                        | per portion as before                                                         |
| one line's amount ("1 Zwiebel" → "2 Zwiebeln"), a saved Rezeptidee (its estimate has values per line) | no | no                | values recomputed from the line values, again with values per line; the line keeps its icon (I2) and its steps |
| one line's amount, a recipe typed by hand (its estimate has values only for the whole portion) | yes, once for the Fassung | no      | new estimate; the line keeps its icon (I2) and its steps                      |
| a line removed, a saved Rezeptidee                                  | no                        | no                        | recomputed without the line; it leaves the steps that used it                 |
| a line removed, a recipe typed by hand                              | yes, once for the Fassung | no                        | new estimate; the line leaves the steps that used it                          |
| a line swapped ("Spitzkohl" → "Chinakohl")                          | yes, once for the Fassung | yes, once for the Fassung | new estimate and assignment; the line's icon follows I2                       |
| a line added                                                        | yes, once for the Fassung | yes, once for the Fassung | new estimate and assignment; the new line's icon follows I1                   |
| a step's text changed, or a step added or removed                   | no                        | yes, once for the Fassung | new assignment; the values stay                                               |
| one line swapped, one added, two amounts changed, and the name      | yes, once for the Fassung | yes, once for the Fassung | new estimate and assignment                                                   |
| only amounts changed, but the Fassung it starts from has no estimate | yes, once for the Fassung | no                       | new estimate; the assignment stays                                            |
| chose or cooked "Wie letztes Mal"                                   | no                        | no                        | the values of the last cooking (F7)                                           |
| "Als Fassung merken" (F14), the cooking added no line               | no                        | no                        | the values of that cooking; the lines keep their icons and steps             |
| "Als Fassung merken" (F14), the cooking added "50 g Sahne"          | no                        | yes, once for the Fassung | the values of that cooking; the AI gives "Sahne" its steps; its icon follows I1 |
| "Als Fassung merken" (F14, or "Merken" on the end screen, kochmodus P37), the cooking swapped "Spitzkohl" for "Chinakohl" | no | yes, once for the Fassung | the values of that cooking; new assignment; the line's icon follows I2 (row added 2026-12-24, coordinator) |
| "Für dieses Kochen übernehmen" (F16)                                | no                        | no                        | this cooking's values (R3)                                                    |
A Fassung without steps (core widgets E57: it is never sent for the step
assignment):
| What I changed                                         | Estimate asked            | Step assignment asked |
| ------------------------------------------------------ | ------------------------- | --------------------- |
| a line swapped or added                                | yes, once for the Fassung | no                    |
| only amounts, or a line removed, a saved Rezeptidee    | no (recomputed)           | no                    |
| only amounts, or a line removed, typed by hand         | yes, once for the Fassung | no                    |
| the first step added                                   | no                        | yes                   |
And: "once" means one call of each kind for the whole saving, not one per
line.
And: the Original and every other Fassung keep their own estimate and
assignment; asking the AI for one Fassung changes nothing at another.
And: when the AI is asked, the Fassung shows the new estimate and step
assignment afterwards; when not, it keeps the ones it had.
Changed 2026-12-23 after #967: the columns split the estimate from the step
assignment; the notes of 2026-12-22 below speak of the step assignment.
Estimate not asked for a step change, and the table without steps:
proposal 2026-12-23, user may object.
Changed 2026-12-23 (finding of the coordinator while preparing the build:
only the estimate of a Rezeptidee has values per line, every other estimate
only for the whole portion; proposal, user may object): other amounts or a
removed line are recomputed without the AI only when the estimate the
Fassung starts from has values per line; otherwise the estimate is asked
once for the Fassung. The step assignment is never asked for them. Only the
portions never ask.
Changed 2026-12-28 (ZS1): every new estimate has values per line, not only
a Rezeptidee's; the rows "typed by hand" hold only for an estimate made
before that change, until ZS3 replaces it.
Changed 2026-12-29 (ZS3, F14; proposal, user may object): the rows "Als
Fassung merken" say what the saving asks; the page then asks once for the
values per line, as for every Fassung without them.
Changed 2026-12-22 (#967, see the section note): "symbols and" is struck;
the table decides only whether the AI is asked for the steps. What an
edited line shows is I2.
Changed 2026-12-22 (proposal 2026-12-22, user may object; core widgets
E57): the table holds only while the edited recipe has steps.
| What I changed                                    | AI asked anew | Afterwards                     |
| ------------------------------------------------- | ------------- | ------------------------------ |
| removed the last step (no step left)              | no            | the recipe has no step assignment |
| a line, in a recipe that has no steps             | no            | no step assignment             |
| added the first step to a recipe without steps    | yes           | the step assignment from the AI |

### Z8 – A line named twice in one step counts once; the rest of the answer holds
Source: user on the phone 2026-12-25, while cooking ("wieso haben die
schritte keine zutaten? guck mal", "hat die KI beim hinzufügen vom rezept
nicht aufgelöst?"); cause proven by the coordinator from the app's log
(the AI named "Salz" and "schwarzem Pfeffer" in step 4, both the one line
"Salz und Pfeffer, schwarzer"; the app rejected the whole answer, so no
step showed a tile); coordinator 2026-12-25 for what is wanted; proposal
2026-12-25, user may object.
Given: the recipe "Hackpfanne" with its 5 steps and the line "Salz und
Pfeffer, schwarzer"; the AI's answer gives step 4 the lines Gemüsebrühe,
Hörnchennudeln, "Salz und Pfeffer, schwarzer" (named as "Salz" and again as
"schwarzem Pfeffer") and Paprikapulver.
When: the recipe is saved or read in, and the AI answers.
Then: step 4 uses Gemüsebrühe, Hörnchennudeln, "Salz und Pfeffer,
schwarzer" and Paprikapulver, each once; the line counts at its first
mention ("Salz"); every other step uses what the answer gives it, and all
steps show their tiles in a cooking.
| The AI's answer                                                  | Afterwards                                           |
| ---------------------------------------------------------------- | ---------------------------------------------------- |
| one line named twice in one step (above)                         | the line once in that step; the rest holds           |
| one line named in step 2 and in step 4                           | in both steps, as today                              |
| the same line three times in one step                            | once in that step; the rest holds                    |
| a wrong number of steps                                          | rejected as today                                    |
| a line that does not exist                                       | rejected as today                                    |
| another shape                                                    | rejected as today                                    |
And: a recipe left without its step assignment for this reason gets it at
the next app start, once, without the cook (as Z4); a cooking of it that
already runs then shows the tiles too.
Must not: a whole recipe without step tiles because one line was named
twice in one step.

## Drawn icons on recipe lines (#967)

Sources: the #967 comment of 2026-12-22 (user decisions of 2026-12-21 and
2026-12-22: names of recipe lines may go to the server, "So funktioniert
es"); mock C "Rezept" (https://claude.ai/artifact/RBFesxRWDqogPRMY3HZCbj,
column C only); proposals 2026-12-22, user may object. The shared rules
are G1–G15 in `lib/core/widgets/CRITERIA.md`; tests use a fake server, and
the answers below are part of the Given.

### I1 – Every recipe line shows the drawn icon of its food
Source: decisions 2026-12-21 and 2026-12-22; mock C "Rezept"; core widgets
G1, G3, G15; proposal 2026-12-22 (only the food goes out).
Given: a recipe with the lines "4 Eier", "400 g Rispentomaten", "1 rote
Paprika", "1 Zwiebel", "2 EL Olivenöl", "1 TL Kreuzkümmel"; the fake
server answers `ei`, `tomate`, `paprika`, `zwiebel`, `oel` and `gewuerz`
for their foods.
| The recipe came from                                               | Rows on the recipe page                          | Sent to the server          |
| ------------------------------------------------------------------ | ------------------------------------------------ | --------------------------- |
| Selbst tippen, Scannen, Liste einfügen, Aus Link, shared text, Rezeptidee | the letters, then the six drawings        | the six foods, never an amount or unit |
| any of these, while the server cannot be reached                   | "E", "R", "R", "Z", "O", "K"                     | nothing now; asked at the next start (G7) |
| any of these, when the Vorrat holds "Zwiebel" with the icon `zwiebel` | `zwiebel` at once for "1 Zwiebel"             | not "Zwiebel"               |
Then: the drawing stands where the symbol stood, beside the amount in bold
and the food (R1).
And: a number left in the food ("Weizenmehl Type 405") is not sent (core
widgets G3, E58).
And: the title of the recipe is not sent (question Q1 of #967); a recipe
card shows its photo, else a same-named icon, else the letter (theme B5).
Changed 2026-12-23: the picture of a recipe card follows BI1 (own photo, AI
picture, the four heaviest ingredients, then the letter; User 2026-12-23,
answers 2 and 2b); "a same-named icon" for the recipe itself no longer
applies.
Phone only: how the drawings look in the rows, light and dark.

### I2 – An edited line keeps its icon only while its food stays
Source: proposal 2026-12-22, user may object (core widgets G8 holds for a
renamed item; a recipe line whose food is typed anew is a new line).
Given: the line "1 Zwiebel" shows `zwiebel`; the fake server answers
`knoblauch` for "Knoblauch".
| I change the line to         | It shows                     | Sent to the server |
| ---------------------------- | ---------------------------- | ------------------ |
| "2 Zwiebel"                  | `zwiebel`                    | nothing            |
| "1 Knoblauch"                | "K", then `knoblauch`        | "Knoblauch"        |

## Laufende Rezepte oben (#980)

Written 2026-12-09 from issue #980 (phone test 2026-11-15). "Running" means
a cook run that is not finished yet (issue #980). Favourites are out of
scope (#966, #754).

User decision 2026-12-16 (Frage 0, Antwort B): "beim Scrollen sofort
sichtbar" means variant B, "nur oben beim Öffnen". "Läuft" is not pinned; it
scrolls away when I scroll myself. Variant A (LA1) is retired.

### L1 – "Läuft" stands above everything else
Source: issue #980.
Given: at least one running cook run exists.
When: I open the tab Kochbuch.
Then: the section "Läuft" is the first section of the page, above
"Frei kochen", the switch buttons with their row, and the saved recipes
(B24). Changed 2026-12-24: it stood above "Ohne Rezept" (B1, retired).
And: this holds for every way a run comes to exist:
| Run                                          | "Läuft" first  |
| -------------------------------------------- | -------------- |
| recipe run I started on this phone           | yes            |
| recipe run another household member started | yes            |
| free cooking run ("Frei kochen")             | see question 1 |
| only an old open meal, no run                | see question 2 |

### L2 – A finished run leaves "Läuft"
Source: issue #980 ("laufend" = not finished).
Given: "Läuft" lists one run.
When: the run is finished.
Then: it no longer stands under "Läuft".
Open: a discarded run is not named in the issue; see question 3.

### L3 – Without running runs there is no "Läuft"
Source: issue #980.
Given: no running cook run exists and no old open meal.
When: I open the tab Kochbuch.
Then: no section "Läuft" shows; the page starts with "Frei kochen" (B24).
Changed 2026-12-24: it started with "Ohne Rezept" (B1, retired).

### LA1 – Variant A "angeheftet": "Läuft" stays visible while scrolling
Retired 2026-12-16: User wählte Variante B.

### LB1 – Variant B "nur oben": coming back to the Kochbuch shows "Läuft"
Source: decision 2026-12-16 (Frage 0, Antwort B); issue #980 ("sofort
sichtbar"). The user picked B as worded in the question: "es reicht, wenn
die Seite beim Zurückkommen wieder ganz oben mit Läuft steht". Scrolling
back to the top on return is that reading.
Given: one running run; I had scrolled the Kochbuch down.
When: I leave the tab and come back to the tab Kochbuch.
Then: the page stands at its top and "Läuft" is visible.

### LB2 – Variant B: a new run is visible at once
Source: decision 2026-12-16 (Frage 0, Antwort B); issue #980 ("sofort
sichtbar"). Same reading as LB1.
Given: I start cooking a recipe from far down in the Kochbuch.
When: I come back from the cooking to the Kochbuch.
Then: the page stands at its top and the new run is visible under "Läuft".
And: while I scroll myself, "Läuft" scrolls away with the page.

### B50 (Look) – The button of a card in "Läuft" always stands at the right
(Renumbered 2026-12-26 from B23, which master gave to "The field for a new step grows with its text".)
B50 (Look): A card in "Läuft" shows its button ("Weiter", for a cooked meal with open rows "Füllen") at the right of the card, vertically centred, beside the picture and the texts; a long name wraps onto more lines (B8) and never moves the button. Only at very large text does the button stand under the texts, at the right, and then in every card alike, whatever the length of its name. A word wider than the room beside the button breaks at a syllable with a hyphen (B8), it does not move the button. Source: User, phone test 2026-12-24 (finding: "Weiter" stood at the right in one card and under the name in the next, depending on the length of the name).

### Open questions (2026-12-09, updated 2026-12-16)
Bis zur Antwort bleibt das heutige Verhalten.
1. "Frei kochen" läuft gerade (kein Rezept). Gehört es oben unter "Läuft"? Ja/Nein
2. Nur ein altes offenes Essen, kein Kochlauf: steht "Läuft" trotzdem oben? Ja/Nein
3. Ein abgebrochener Kochlauf: verschwindet er aus "Läuft" wie ein fertiger? Ja/Nein

## Names and dates show whole (look, #323, #1063)

### B7 (Look) – Recipe cards show their whole name
B7 (Look): A recipe card shows the name of the recipe in full, wrapping at word boundaries over as many lines as it needs, with no "…". The macro line under a recipe card or a Vorlage tile ("120 kcal · F 4 · K 12 · E 3") breaks only between its groups ("120 kcal", "F 4", "K 12", "E 3" each stay whole). Source: User 2026-12-17, "A: ganz zeigen" (phone test #323, finding: card names cut, "· K" at the end of a line). Changed 2026-12-19: the Vorlage tiles in the row "Ohne Rezept" no longer show their whole name, see B9 (User 2026-12-19, "Max. 3 Zeilen"). Changed 2026-12-24: the order F, K, E (User 2026-12-23 macro order).
Changed 2026-12-24 (User 2026-12-24 (kcal), mock 12F): rows and the cards
of the row show the kcal in the bar of the picture (B25); the line under
the name reads "F 4 · K 12 · E 3" and still breaks only between its groups.
The Vorlage tiles are gone; Vorlagen are cards of the row "Vorlagen" and
show at most 3 lines of their name (B30). Recipe cards show their whole
name (B27).

### B8 (Look) – A card in "Läuft" shows its whole name and keeps its date whole
B8 (Look): A card in "Läuft" shows the name of the meal in full, wrapping at word boundaries over as many lines as it needs, with no "…"; the line under the status ("du · seit 24. Nov.") is cut by no "…", and its date never splits across two lines. Source: User 2026-12-17, "A: ganz zeigen" (phone test #323, finding: the Läuft card cuts the recipe name). Changed 2026-12-24: a word of the name that is wider than its line breaks at a syllable with a hyphen, over as many lines as needed, words that fit stay whole and a screen reader reads the plain name, here, in the recipe row of the list (B7) and on the recipe page (proposal 2026-12-24 after the phone test, user may object: "Süßkartoffelaufla/uf").

### B9 (Look) – A Vorlage tile in "Ohne Rezept" shows at most 3 lines of its name
Retired 2026-12-24: the row "Ohne Rezept" and its tiles are gone (mock 12F,
User 2026-12-24 "F"); Vorlagen are cards of the row "Vorlagen" (B30, B27).
The limit of at most 3 lines lives on for Vorlage cards (B30; User
2026-12-19, kept by the coordinator 2026-12-24).
Before: In the horizontal row "Ohne Rezept" the name of a Vorlage tile wraps at word boundaries over at most 3 lines; a longer name ends with "…" on the third line, so one long name does not make the whole row tall. Example: "Haferflocken mit Skyr, Blaubeeren, Walnüssen und einem Löffel Honig" shows its first 3 lines and ends with "…". A name that fits in 1 to 3 lines shows whole, with no "…". Only this row: recipe rows in the list (B38, was B11) keep the whole name (B7), and the macro line under the tile still breaks only between its groups (B7). Source: User 2026-12-19, "Max. 3 Zeilen" (phone test 2026-12-19: a long Vorlage name made the row very tall).

## Rückfrage vor Datenverlust (Issue: #1091)

Sources: **Decision A** (user, 2026-12-17, „a“): before any deed that takes
away saved data, the app asks with the choice sheet of #1040
(`lib/core/widgets/CRITERIA.md` C1–C5): the question as title, one red row
named after the deed with one sentence of what happens, no „Abbrechen“;
X, scrim and back: nothing happens. The „Rückgängig“ snackbar stays where it
is today, unchanged.
Changed 2026-12-28 (User, #1021): its look and place follow core/widgets SB1 to SB8; its time and undo stay as they were.
**Decision Dialog** (user, 2026-12-19; see the
shared rule in the diary file): since 2026-12-19 the question is the
confirm dialog (`lib/core/widgets/CRITERIA.md` C6–C11), a dialog in the
middle with the deed button on the left (grey, red text) and the safe
button „Behalten“ on the right; no X; scrim and back act like „Behalten“.
**Funde**: #323 („Rezeptseite … Mülleimer … löscht das
Rezept sofort ohne Rückfrage“); phone tests and orchestrator tally (Kochbuch
recipe delete at once, the trash next to the pencil). The shared rule is
RA1–RA6 in `lib/features/diary/CRITERIA.md` (section „Rückfrage vor
Datenverlust (gemeinsame Regel)“), the session decisions E21–E33 there. Titles and sentences are a proposal of 2026-12-17 (E30); the user may
object.

### D1 – "Entfernen" asks before a recipe or Vorlage leaves the Kochbuch
Source: Decision A; Funde (#323); proposal 2026-12-17 for title and
sentence (E30), and for the page below (E25). Changed 2026-12-19: Decision
Dialog (confirm dialog, safe button "Behalten").
Given: the Kochbuch holds the recipe "Linsensuppe" and the Vorlage
"Müsli-Bowl" in the row "Vorlagen" (B30; changed 2026-12-24, it stood
under "Ohne Rezept"). The long press way holds for the row of
"Linsensuppe" and for its card in "Zuletzt gekocht" or "Favoriten" (B34).
| Way in                                                 | Dialog title              | Deed button  | Sentence                                    | Safe button |
| ------------------------------------------------------ | ------------------------- | ------------ | ------------------------------------------- | ----------- |
| long press on "Linsensuppe", "Entfernen" in the menu   | "Linsensuppe entfernen?"  | "Entfernen"  | "Wir löschen das Rezept aus dem Kochbuch."  | "Behalten"  |
| long press on "Müsli-Bowl", "Entfernen" in the menu    | "Müsli-Bowl entfernen?"   | "Entfernen"  | "Wir löschen die Vorlage aus dem Kochbuch." | "Behalten"  |
| "Entfernen" in the menu "⋯" of the recipe page of "Linsensuppe" (R8; was the trash until 2026-12-25) | "Linsensuppe entfernen?"  | "Entfernen"  | "Wir löschen das Rezept aus dem Kochbuch."  | "Behalten"  |

Then, on the question:
| What I do on the question    | Long press way                                                   | Recipe page way                                                                 |
| ---------------------------- | ---------------------------------------------------------------- | ------------------------------------------------------------------------------- |
| tap "Entfernen"              | it leaves the Kochbuch; "Linsensuppe entfernt" with "Rückgängig", as today | the page closes, it leaves the Kochbuch; "Linsensuppe entfernt" with "Rückgängig" on the Kochbuch, as today |
| tap "Behalten", the scrim, or back | nothing changes; the Kochbuch shows it as before            | nothing changes; the recipe page stays open                                      |
And: "Rückgängig" brings it back as today; the time and undo of the
snackbar do not change (diary RA3).
And: the recipe's Fassungen, "Wie letztes Mal", and their values go with it,
and "Rückgängig" brings all of them back (F18).
And: its last cookings go with it too, and "Rückgängig" brings them back
(LK9; changed 2026-12-23).
And: while the recipe is being cooked, "Entfernen" in the menu stays off,
as the trash did.
Where it stands on the recipe page: the menu "⋯" of the page head (R8,
changed 2026-12-25). Changed 2026-12-23: the line on the Fassungen.
Changed 2026-12-26 (merge): the menu is "⋯" of R8, not "⋮" of the earlier
top bar of #1043.
Must not: it leaves the Kochbuch before "Entfernen" in the dialog is
tapped; a sheet from below; an X; a button "OK", "Ja" or "Abbrechen".

## "Gekocht" page keeps its content (bug #473)

Written 2026-12-22 from issue #473 (found through a flaky integration test)
and the bug report confirmed by a reproduction 2026-12-21/22. It restores the
expected behavior; no new product decision.

### G1 – A background re-read never takes the "Gekocht" page away while I type
Source: issue #473; bug report 2026-12-21/22 (restores the expected
behavior, no new product decision).
Given: the "Gekocht" page shows my meal, and I have tapped the name field and
typed "Linsen".
When: the app reads the Vorrat meals again in the background while the page
is open, and the meal is still there afterwards, for each of these causes:
| Cause of the re-read                                                          |
| ----------------------------------------------------------------------------- |
| my profile changes (e.g. I change my display name)                            |
| the app renews my sign-in in the background (same user, same household)       |
Then: the page keeps showing the meal the whole time; no loading view
replaces it.
And: the name field stays open and the keyboard stays up; I type "suppe"
without tapping the field again, and the field reads "Linsensuppe".
And: when I tap "In den Vorrat", the meal is saved with the name
"Linsensuppe".
And: the portions, the "Behälter" and the weight I set before stay as they
were.
And: when the "Behälter" list is open during the re-read, it stays open.
Still as today: when the page opens, it shows the loading view until the meal
arrives.

Gone after the re-read. Source: bug report #473; proposal of the
coordinator 2026-12-22 (the page's existing intent for a meal that leaves
the Vorrat while it is open), user may object; no new text.
Given: the "Gekocht" page has shown my meal, and the shown household stays
the same.
When: the meal is no longer in the Vorrat, either as it happens while the
page is open or found by a background re-read (for example someone in the
household ate it up).
Then: in both cases the page closes and "Mahlzeit nicht mehr im Vorrat"
shows.
Must not: a loading view and then "Die Mahlzeit konnte nicht geladen
werden." for a meal the page has already shown.

Household changes or is lost. Source: inventory K16; issue #473 (restores
the expected behavior, no new product decision).
When: the shown household changes or is lost while the "Gekocht" page is
open (for example as in inventory K16).
Then: G1 changes nothing: the page does not close by itself, no second
notice shows, and the dialog of K16 stays until I tap "OK".
Phone only: that the keyboard does not close and open again in a flicker.

## Kochbuch, Planen, Utensilien (#1043, #987, #988, #989)

Written 2026-12-23 for the package "Kochbuch, Planen, Utensilien" (session
1043-cookbook-revisit). Sources used below:

- **mock 1A, 2A, 3A, 4, 7B, 8B** = the boards of the canvas "Kochbuch,
  Planen und Töpfe" (session notes, `project/*.dc.html`, made by `gen.py`):
  1 Kochbuch-Seite variant A "Liste"; 2 "Rezept ohne Foto" variant A "Vier
  schwerste Zutaten"; 3 "Kopf der Rezeptseite" variant A "Planen oben, mit
  Wort"; 4 "Planen und nach dem Kochen"; 7 "Name und Icon" variant B
  "Überall „Utensilien“"; 8 "Anpinnen" variant B "Oben mit Nadel, ohne
  Gruppe" and "So pinnst du an".
- **User 2026-12-23 (n)** = the user's answer to grilling question n of
  2026-12-23 (session notes `entscheidungen.md`): 1 "A, die Liste"; 2 four
  heaviest ingredients, 2b "Ja, von selbst" (an AI picture by itself, once
  per recipe); 3 the photo question after cooking comes now; 4 "Oben"
  ("Planen" in the top bar, with its word; the place changed by the user
  on 2026-12-25 to the photo of the head, R8, R10, the word stays); 5 "Ja,
  von selbst" (after
  cooking a plan takes the real values without asking, and ticking it off
  takes a portion from the Vorrat); 7 "Utensilien"; 8 "Jetzt mit"
  (pinning); 9 "Für alle gemeinsam" (pinned for the whole household).
  Corrected 2026-12-24: answer 1 "A, die Liste" was never given in so many
  words; it was read from "Ja, so machen" on another question. The user
  said so on 2026-12-24 ("keine ahnung wann ich A gewählt habe") and chose
  the page anew: mock 12F (User 2026-12-24 "F"). Mock 1A is no source for
  the Kochbuch page any more.
- **User 2026-11-18 (#987)** = comment on #987: after cooking the recipe
  keeps kcal and macros of its last cooking and shows them without "≈"; the
  estimate shows only while it was never cooked; the last cooking always
  counts, also with other ingredients.
- **User 2026-12-23 versions** = relayed by Paket 1: "ohne kopie änderbar.
  gilt für alle versionen" (name and photo change on the recipe itself and
  hold for every version) and "Ja, eigene Werte" (each version shows its own
  values: estimated with "≈" until it was cooked once, then those of its
  last cooking; the Kochbuch card shows the version cooked last).
- **Datenmodell** = session notes `datenmodell-letztes-kochen.md`, agreed
  with Paket 1 and Paket 2 on 2026-12-23, final section "Endstand" wins.
- **#989** = issue body (decided by the user 2026-11-08 and 2026-11-14) and
  its comments of 2026-12-23. The 2026-12-23 comment replaces the body where
  they differ: ingredients without a photo show their drawn icon (#967)
  instead of being left out.
- **Hard rules** = the app never picks a Vorrat item for a recipe line
  itself (decision 2026-11-13); recipe cards claim nothing about the Vorrat
  (B6); wherever kcal show, fat, carbs and protein show too, in the fixed
  macro colours, colour on the numbers only; texts speak as "wir"; no text
  says that rough entries are enough.
- **User 2026-12-23 macro order** = relayed by the orchestrator: „Fett,
  Kohlenhydrate und Eiweiß sollen appweit in der reihenfolge stehen.“ Every
  macro line of this package reads kcal, then "F", "K", "E" (e.g. "≈ 324
  kcal" F 21 K 16 E 19), against the mocks, which show E, K, F. The app's
  shared macro line is changed to this order by a separate task for the
  whole app; the criteria here that show a macro line depend on it.
- **proposal 2026-12-23, user may object** = decided by the session or by
  the criteria agent as a choice that can be taken back without harm.
- **mock 12F** = board 12 "Vorlagen als eigene Rubrik" of the same canvas
  (`project/Vorlagen.dc.html`, drawn by `gen_seite.py`), variant F, both
  columns: "F · Eine Reihe zum Umschalten" and "F · Vorlagen gewählt". It
  shows E, K, F nowhere; its macro lines read F, K, E.
- **User 2026-12-24 (n)**, the user's words of 2026-12-24 (session notes
  `entscheidungen.md`, last entries):
  (Rubrik) "ich will die rubrik auch haben" (a section "Zuletzt gekocht"
  above the list); (scrollbar) "es soll horizontal scrollbar sein";
  (kcal) "kcal soll bei allen rezepten im bild stehen für eine portion";
  (Favorit) "es soll einen favoriten icon geben und eine favoriten rubrik";
  (quer) "diese zuletzt gekochjt ansicht finde ich cool" (the wide cards of
  "Zuletzt gekocht"); (Vorlagen) "die brauchen auch eine neue rubrik denke
  ich"; (F) "F", the explicit choice of the page on board 12; (Planen) on
  mock 4: "es gibt bereits einen plan knopf bei mahlzeiten mit 14tage
  auswahl. verwende ihn wieder".
- **kcal bar** = the shared piece "Bild mit kcal-Leiste",
  `lib/core/widgets/CRITERIA.md` L1–L7 (brought to master by the search
  session, #940). Criteria here say only where it is used, with which
  measures and which text.
- **proposal 2026-12-24, user may object** = decided by the session or by
  the criteria agent on 2026-12-24 as a choice that can be taken back
  without harm.

Out of this package (owned by sibling sessions): the nutrition line and
everything below the recipe title, the version button "Original ▾", the
cook bar at the bottom, "Wie letztes Mal" (Paket 1); the steps of the
cooking mode and where the photo card sits on "Guten Appetit" (Paket 2);
ratings (#966); the 3D kitchen look (after this release). Changed
2026-12-24: favourites are in this package (User 2026-12-24 (Favorit)).

"Own photo" means a photo a person gave the recipe (editor, photo question,
eat page, the cooked portion) or one that came with an import from a link.
An AI picture is not an own photo.

Needs #967 (the drawn ingredient icons): BI1 (its fourth row), BI2, BI3, and
the pictures in B38, B25, KI1, KI3 and KI6 while no AI picture exists.

## Kochbuch-Seite (#1043)

### B10 – The header button reads "Utensilien" with a pot
Source: mock 7B; User 2026-12-23 (7); issue #1043 (points 1 and 2: the icon
looked like a cabinet; button and page did not match).
Given: the Kochbuch page.
When: I look at the header.
Then: a button reads "Utensilien" with a pot icon; no button reads "Töpfe".
When: I tap it.
Then: the page "Utensilien" opens (kitchen_utensils U15).
Phone only: that the icon reads as a pot, not as a cabinet.

Renumbered 2026-12-26 (merge with master, where #1028 gave B11–B23 to its
look findings first, see the two sections "Look findings" at the end):
this package's B11–B23 are now B38–B50, in the same order (B11 → B38, B12
→ B39, B13 → B40, B14 → B41, B15 → B42, B16 → B43, B17 → B44, B18 → B45,
B19 → B46, B20 → B47, B21 → B48, B22 → B49, B23 → B50). A B11–B23 in this
file means #1028's look finding.

### B38 – All recipes stand as a list under "Alle Rezepte"
(Renumbered 2026-12-26 from B11.)
Source: mock 12F; User 2026-12-24 (F), (kcal), (Favorit); B7 (whole
names). Changed 2026-12-24: the heading was "Rezepte" and the source mock 1A
(see the correction of User 2026-12-23 (1)).
Given: the Kochbuch holds "Shakshuka" (own photo, a favourite) and
"Hack-Spitzkohl-Pfanne mit Reis" (no own photo, no favourite).
When: I open the tab Kochbuch.
Then: below the row of cards (B24) stands the heading "Alle Rezepte" with
the sort button at its right end (B41).
And: each recipe is one row, from left to right: its picture (BI1) with the
kcal bar below it (B25); its name in full (B7) and under it the line F, K, E
(B39); a heart at the right end (B44).
And: the rows are not tiles in a grid.
And: every recipe of the Kochbuch stands in the list, also those that have a
card in the row above (favourites and recipes cooked last included).
And: no Vorlage stands in the list.
Phone only: light and dark look of the list.

### B39 – The row shows the values of the last cooking, else the estimate with "≈"
(Renumbered 2026-12-26 from B12.)
Source: mock 1A (cooked recipes without "≈", never cooked with "≈"); User
2026-11-18 (#987); User 2026-12-23 versions ("Die Karte im Kochbuch zeigt
die zuletzt gekochte Fassung"); hard rules (macros beside kcal).
The value line reads kcal, then "F", "K", "E" with their numbers, in this
order (User 2026-12-23 macro order; changed against mock 1A, which showed
E, K, F); the three numbers stand in the fixed fat, carbs and protein
colours, on the numbers only. The line is the app's shared macro line,
which a separate task changes to this order for the whole app; B39, B40
and B48 depend on that change.
Changed 2026-12-24 (User 2026-12-24 (kcal); mock 12F): the kcal part of the
value line ("≈ 324 kcal", "351 kcal") stands in the kcal bar under the
picture (B25), no longer in the line; the line under the name shows only
F, K, E with their numbers ("F 21 K 16 E 19"). The table below gives both
parts as one value line. The same holds for the cards of the row (B27);
there the version cooked last counts too.
| Recipe                                                                 | Value line                         |
| ---------------------------------------------------------------------- | ---------------------------------- |
| never cooked, estimate 324 kcal, F 21, K 16, E 19                        | "≈ 324 kcal" F 21 K 16 E 19         |
| cooked once, last cooking 351 kcal, F 22, K 17, E 22 per portion        | "351 kcal" F 22 K 17 E 22, no "≈"   |
| original never cooked, version "Scharf" cooked last with 410 kcal      | "410 kcal", no "≈" (that version)  |
| original cooked on 20.12. (351 kcal), version "Scharf" on 22.12. (410) | "410 kcal" (the version cooked last) |
| version "Scharf" on 20.12. (410), original on 22.12. (351)             | "351 kcal"                         |
| cooked, but the last cooking's record cannot be read (LK7)             | the estimate, with "≈"             |
| a cook run of it is running now, the run counts 422 kcal, last cooking 699 | "699 kcal": the recipe's values, not the run's |
| a cook run of it is running, never cooked, estimate 324                | "≈ 324 kcal"                       |
Source for the two running rows: proposal 2026-12-23, user may object (the
row showed the run's values before).
And: before the first cooking the row shows the estimate even when the
Vorrat holds foods of the same names; values from Vorrat items found by
name never replace it (hard rule; proposal 2026-12-23 "bis zum Kochen keine
über den Namen gefundenen Vorrat-Artikel").
Must not: "Alles da", "N fehlen" or stock dots on a row (B6).
Changed 2026-12-28 (ZS4): "no ≈" for a cooked recipe holds only when no
line of that cooking was "nicht gewogen"; otherwise "≈ 351 kcal".

### B40 – A recipe without any values shows no numbers and no 0
(Renumbered 2026-12-26 from B13.)
Source: proposal 2026-12-23, user may object ("Selbst nachsehen: Rezept ohne
Schätzung"); Datenmodell (unknown stays empty, never 0).
Given: "Pandan-Kuchen" was never cooked and has no estimate (the estimate
failed or is still being made).
When: its row shows.
Then: it shows no kcal number and no macro numbers; nothing reads "0 kcal"
or "F 0".
And: the row keeps its name and its picture, and the list does not break.
And: a value that the last cooking does not know shows no number, never "0";
the other values of the line show as usual (e.g. kcal, K and E known, F not
known: "F" shows no number).
And: the row shows "kcal offen", the text the diary already shows for a
plan without values (session notes 2026-12-23, "Rezept ohne Schätzung
(„kcal offen“)"; proposal 2026-12-23, user may object); this package adds
no new text for it.
Changed 2026-12-24 (proposal 2026-12-24, user may object): "kcal offen"
shows also while the estimate is being made, with no spinner; a single
unknown macro is left out of the line, letter and all (e.g. "351 kcal" K
17 E 22, no "F").
Changed 2026-12-24 (User 2026-12-24 (kcal); kcal bar L2): when the kcal are
unknown, the picture has no kcal bar, and "kcal offen" stands in the line
under the name, before the macros that are known. When the kcal are known
and a macro is not, the bar shows the kcal and the line leaves the macro
out. The same holds for a card of the row (B27).
| Recipe                                   | kcal bar     | Line under the name |
| ---------------------------------------- | ------------ | ------------------- |
| no values at all                         | none         | "kcal offen"        |
| estimate being made                      | none         | "kcal offen"        |
| last cooking without kcal, K 17, E 22    | none         | "kcal offen" K 17 E 22 |
| 351 kcal, no fat, K 17, E 22             | "351 kcal"   | K 17 E 22           |

### B41 – The list starts sorted "Zuletzt gekocht"
(Renumbered 2026-12-26 from B14.)
Source: issue #988 (sort "zuletzt gekocht"); User 2026-11-17 (#988); mock 8B
(the sort button reads "Zuletzt gekocht"); proposal 2026-12-23, user may
object (start sort, never cooked below, newest first among them).
Changed against mock 1A, which read "Neueste zuerst"; mock 8B is later.
Changed 2026-12-24 (proposal 2026-12-24, user may object): the start order
stays "Zuletzt gekocht" also with the row "Zuletzt gekocht" above (B28);
favourites no longer stand on top (B44), so the table holds in every case.
Given: today is 2026-12-23; the Kochbuch holds, none of them a favourite or
all of them (it makes no difference):
| Recipe       | Last cooked (any version)  | Added to the Kochbuch |
| ------------ | -------------------------- | --------------------- |
| Shakshuka    | 2026-12-22, 18:40          | 2026-11-01            |
| Linsensuppe  | 2026-12-10                 | 2026-12-01            |
| Koshari      | never                      | 2026-12-20            |
| Overnight Oats | never                    | 2026-11-15            |
| Ofengemüse   | 2026-12-22, 12:15, version "Scharf"; original 2026-11-30 | 2026-10-01 |
When: I open the Kochbuch the first time after this change.
Then: the sort button reads "Zuletzt gekocht", and the rows stand in this
order: Shakshuka, Ofengemüse (its version counts), Linsensuppe, Koshari,
Overnight Oats.
And: a recipe whose last cooking cannot be read (LK7) counts as never cooked
here.
And: a recipe deleted and brought back with "Rückgängig" keeps its place.

### B42 – The sort button offers four orders
(Renumbered 2026-12-26 from B15.)
Source: proposal 2026-12-23, user may object (the session's list of sorts:
"Zuletzt gekocht", "Neueste zuerst", A–Z, kcal; no single macros, no "alles
im Vorrat", no search in the Kochbuch); the labels "A–Z" and "Wenigste kcal
zuerst" and the ties: proposal 2026-12-23, user may object.
When: I tap the sort button.
Then: a menu offers, in this order: "Zuletzt gekocht", "Neueste zuerst",
"A–Z", "Wenigste kcal zuerst". The chosen one is marked.
| Order                  | Rows stand by                                                    | Ties and gaps                                              |
| ---------------------- | ---------------------------------------------------------------- | ---------------------------------------------------------- |
| Zuletzt gekocht        | B41                                                              | B41                                                        |
| Neueste zuerst         | the day it came into the Kochbuch, newest first                  | equal: A–Z                                                 |
| A–Z                    | name, ignoring case; "Ä" with "A", "Ö" with "O", "Ü" with "U"    | —                                                          |
| Wenigste kcal zuerst   | the kcal per portion its row shows (B39), lowest first           | equal: A–Z; a recipe without kcal (B40) stands last        |
Example for "Wenigste kcal zuerst": Overnight Oats ≈ 403, Shakshuka 351
(cooked), Linsensuppe ≈ 466, Pandan-Kuchen (no values) → Shakshuka,
Overnight Oats, Linsensuppe, Pandan-Kuchen.
Must not: a sort by a single macro, a sort "alles im Vorrat", or a search
field on the Kochbuch page.

### B43 – The chosen order is remembered on this phone
(Renumbered 2026-12-26 from B16.)
Source: proposal 2026-12-23 ("die Wahl wird gemerkt"; on this phone: proposal
2026-12-23, user may object).
Given: I chose "A–Z".
When: I leave the Kochbuch, close the app and open it again.
Then: the Kochbuch is sorted "A–Z" and the button reads "A–Z".
And: another member of my household keeps their own order.

### B44 – A favourite shows a filled heart in its row and stays in its place
(Renumbered 2026-12-26 from B17.)
Source: User 2026-12-24 (Favorit); mock 12F (a heart at the right end of
every row, filled for a favourite, an outline for the others); proposal
2026-12-24, user may object (favourites no longer stand on top; the heart
takes the place of the pin, with the same stored mark).
Changed 2026-12-24: before, pinned recipes stood on top of the list with a
small pin (User 2026-12-23 (8), mock 8B). The heart replaces pinning.
Given: "Hähnchen-Spaghetti" and "Overnight Oats" are favourites; the others
are not.
When: the list shows in any of the four orders.
Then: every row has a heart at its right end: filled in the text colour for
the two favourites, an outline in the quiet text colour for the others.
And: the two favourites stand in their place of the chosen order (B41,
B42), like every other recipe.
| Order                | Favourites stand            |
| -------------------- | --------------------------- |
| Zuletzt gekocht      | by their last cooking (B41) |
| Neueste zuerst       | by the day they came in     |
| A–Z                  | by name                     |
| Wenigste kcal zuerst | by their kcal               |
And: no pin shows anywhere, and no heading such as "Angepinnt" or
"Favoriten" stands in the list.
And: a recipe that was pinned before this change is a favourite: its heart
is filled, and it has a card under "Favoriten" (B29).

### B45 – The heart marks and unmarks at once, in the row and on the recipe page
(Renumbered 2026-12-26 from B18.)
Source: User 2026-12-24 (Favorit); mock 12F; proposal 2026-12-24, user may
object (a tap marks or unmarks at once, without a question; "Anpinnen" and
"Abpinnen" leave the menu of the recipe page); user 2026-12-25 ("nimm a bei
tafel 6", "versteck bearbeiten im hamburger menü und schieb planen nach
rechts": the heart on the photo of the recipe page, R9).
Changed 2026-12-24: before, "Anpinnen" and "Abpinnen" stood in the menu of
"⋮" on the recipe page (mock 8B).
Changed 2026-12-26: on the recipe page the heart stands on the photo (R8,
R9), no longer in a separate top bar between "Bearbeiten" and "⋮".
| Where I tap the heart                             | Before  | After, at once                                              |
| ------------------------------------------------- | ------- | ----------------------------------------------------------- |
| the row of "Overnight Oats"                       | outline | filled; "Overnight Oats" has a card under "Favoriten"       |
| the row of "Overnight Oats"                       | filled  | outline; its card leaves "Favoriten"                        |
| the photo of the recipe page "Overnight Oats" (R9) | outline | filled; back in the Kochbuch its row's heart is filled      |
| the photo of the recipe page "Overnight Oats" (R9) | filled  | outline; back in the Kochbuch its row's heart is an outline |
And: no question, no sheet and no message shows; the recipe page does not
open when I tap the heart in a row; the row does not move in the list.
And: where the heart stands on the recipe page is R8 and R9; the page of a
Vorlage has no heart.
And: the menu "⋯" of the recipe page holds no "Anpinnen" or "Abpinnen"; its
entries are R8's.
And: marking changes nothing else of the recipe (name, photo, values,
versions); editing the recipe, saving a version, cooking it, or removing it
and bringing it back with "Rückgängig" keeps the mark.
When: the mark cannot be saved (the server refuses it).
Then: the heart goes back to what it was, and the message "Wir konnten den
Favoriten nicht speichern. Versuch es noch einmal." shows (proposal
2026-12-25, user may object: review finding 2026-12-25, the message names
the failed action, architecture errors.md).
Changed 2026-12-25: before, the message was "Das hat nicht geklappt. Bitte
versuch es noch einmal.", the text the pin showed.

### B46 – A favourite holds for the whole household
(Renumbered 2026-12-26 from B19.)
Source: User 2026-12-23 (9) ("Für alle gemeinsam"), kept for the heart;
issue #988 (comment 2026-12-23); session decisions 2026-12-24 (marking
works offline; an older app version that saves the recipe anew loses the
mark, accepted); proposal 2026-12-24, user may object (same stored mark as
the pin).
Changed 2026-12-24: the pin became the heart; what held for the pin holds
for the heart.
Given: my partner and I share a household; I tap the heart of
"Linsensuppe".
When: my partner opens the Kochbuch on their phone.
Then: "Linsensuppe" has a filled heart and a card under "Favoriten" for them
too.
When: my partner taps the heart again.
Then: on my phone its heart is an outline and its card leaves "Favoriten".
| Situation                                                 | Result                                                                  |
| --------------------------------------------------------- | ----------------------------------------------------------------------- |
| I tap the heart without network                           | filled at once on my phone; the partner sees it once my phone is online |
| a partner with an older app version looks at the Kochbuch | "Linsensuppe" stands on top there with a pin, as that version shows marks |
| a partner with an older app version saves the recipe anew | the mark can be lost (accepted)                                         |
| I mark it offline while my partner renames it             | the rename can be lost (accepted, very rare)                            |
Phone only: what only the second account sees.

### B47 – An empty Kochbuch still works
(Renumbered 2026-12-26 from B20.)
Source: proposal 2026-12-23, user may object ("Selbst nachsehen: leeres
Kochbuch"); changed 2026-12-24 for the page of B24 (proposal 2026-12-24,
user may object: a new user without any recipe keeps today's empty text).
Given: the Kochbuch holds no recipe.
When: I open the tab Kochbuch.
Then: the header (B10), "Läuft" when a run exists (L1, L3), "Frei kochen",
the three switch buttons with the row (B26), and the button "Rezept" (B4)
show as usual; "Zuletzt gekocht" and "Favoriten" show their empty line
(B31), "Vorlagen" its tile "Neue Vorlage" and the Vorlagen (B30).
And: no heading "Alle Rezepte", no recipe row, no heart, and no sort button
show; no error and no loading view stays on the page; "Rezept" can be
tapped.
And: where the list would stand, the page shows the text it shows today for
an empty Kochbuch ("Noch keine Rezepte. Fotografier eins ab, füg es ein,
tipp es oder nimm einen Link."); the button "Rezept" at the bottom right
stays.
When: I save the first recipe.
Then: it shows as a row under "Alle Rezepte", and the sort button appears.
Changed 2026-12-24: before, the strip of B1 showed, and the first recipe
stood under "Rezepte".

### B48 – Large text up to 2.0 keeps names and values whole
(Renumbered 2026-12-26 from B21.)
Source: B7; proposal 2026-12-23, user may object ("Schriftgröße 2,0"); User
2026-12-23 macro order; kcal bar L5.
Given: the phone's text size is 2.0.
When: the Kochbuch list shows "Ägyptisches Koshari mit Linsen und
Röstzwiebeln" with "≈ 733 kcal" F 13 K 128 E 26.
Then: the name shows in full over several lines, with no "…".
And: the line F, K, E breaks only between its groups (B7); no number is cut
and no number stands apart from its letter.
And: "≈ 733 kcal" stands whole on one line in the kcal bar (L5).
And: the heading "Alle Rezepte", the sort button text and the header button
"Utensilien" show whole; the heart can still be tapped.
Changed 2026-12-24: the kcal moved from the line to the bar (B25). The new
parts of the page at 2.0: B35.
Phone only: how the rows look at 2.0, light and dark.

### B24 – The Kochbuch page from top to bottom
Source: mock 12F (both columns); User 2026-12-24 (F), (Rubrik),
(scrollbar), (quer), (Vorlagen), (Favorit); proposal 2026-12-24, user may
object (the page starts with "Zuletzt gekocht" chosen, B32).
Given: a run is running; the Kochbuch holds recipes and Vorlagen.
When: I open the tab Kochbuch.
Then: the page shows, from top to bottom:
| Place | What stands there                                                                      |
| ----- | -------------------------------------------------------------------------------------- |
| 1     | the header with "Utensilien" (B10)                                                     |
| 2     | "Läuft" with its cards, as built (L1, B50)                                             |
| 3     | the button "Frei kochen" with a microphone, alone in its line (B2)                     |
| 4     | three switch buttons "Zuletzt gekocht", "Favoriten", "Vorlagen", in this order, one chosen (B26) |
| 5     | one row of wide cards for the chosen button, scrolling sideways (B27–B30, B33)         |
| 6     | the heading "Alle Rezepte" with the sort button (B38, B41)                             |
| 7     | the rows of all recipes, each with a heart at its right end (B38, B44)                 |
And: no heading "Ohne Rezept", "Zuletzt gekocht", "Favoriten" or "Vorlagen"
stands above the row; the switch buttons name it.
And: the bottom-right button "Rezept" (B4) stays.
Must not: the strip of tiles "Frei kochen", "Neue Vorlage" and the
Vorlagen (B1, retired); two or three rows of cards at the same time (board
12 G, not chosen); tabs "Rezepte" and "Vorlagen" (board 12 H, not chosen).
Phone only: light and dark look of the whole page.

### B25 – Rows and cards show the kcal of one portion in the picture
Source: User 2026-12-24 (kcal) ("kcal soll bei allen rezepten im bild stehen
für eine portion"); mock 12F (rows: piece 68 wide, picture 44, bar 20,
corners 12, kcal text about 11.5 sp; cards: piece 100 wide, picture 82, bar
24, kcal text about 13 sp, the card's round frame gives the outer corners);
kcal bar L1–L7; B39, B40; proposal 2026-12-24, user may object (one width
per row of cards and per list, L6, at least the mock's width).
Every row of "Alle Rezepte" and every card of the row (B27) shows its
picture (BI1; for a Vorlage the picture its tile showed before) as the kcal
bar piece, with the kcal of one portion in the bar.
| Recipe or Vorlage                               | Text in the bar  |
| ----------------------------------------------- | ---------------- |
| never cooked, estimate 324 kcal                 | "≈ 324 kcal"     |
| cooked, last cooking 351 kcal per portion       | "351 kcal"       |
| version "Scharf" cooked last with 410 kcal      | "410 kcal"       |
| last cooking 3480 kcal per portion              | "3.480 kcal"     |
| no kcal known (B40)                             | no bar (L2); "kcal offen" stays in the line under the name |
| a Vorlage with 412 kcal                         | "412 kcal"       |
| a Vorlage without kcal                          | no bar (L2)      |
| Use             | Width                                          | Picture | Bar | Corners                                  |
| --------------- | ---------------------------------------------- | ------- | --- | ---------------------------------------- |
| row of the list | one width for the whole list (L6), at least 68 | 44      | 20  | 12                                       |
| card of the row | one width for the whole row (L6), at least 100 | 82      | 24  | none of its own; the card's frame rounds the outer left corners |
And: the line under the name shows F, K, E without any kcal text (B39).
And: a row or card without a bar keeps the height of one with a bar (L2), so
the list and the row do not jump.
Must not: the kcal text in the line under the name as well; a bar with "0
kcal" or "– kcal".
Phone only: how the bar looks over photos in light and dark.
Changed 2026-12-28 (B53, Stellen 2026-12-26): the bar is the comparison bar
with "pro Portion" as its second line, no longer the light bar of one line.
Changed 2026-12-29 (core widgets L16): grey, but one line again, 20 and 24 high;
"pro Portion" is only read.

### B26 – Three switch buttons choose the row
Source: mock 12F (three buttons in one line; the chosen one filled in the
text colour with the background colour as its text, the others on the calm
surface); User 2026-12-24 (F); proposal 2026-12-24, user may object (one is
always chosen; tapping the chosen one again changes nothing).
Given: the Kochbuch page, "Zuletzt gekocht" chosen.
| I tap                   | Chosen afterwards | The row shows                         |
| ----------------------- | ----------------- | ------------------------------------- |
| "Favoriten"             | "Favoriten"       | the favourites (B29)                  |
| "Vorlagen"              | "Vorlagen"        | "Neue Vorlage" and the Vorlagen (B30) |
| "Zuletzt gekocht"       | "Zuletzt gekocht" | the recipes cooked last (B28)         |
| the chosen button again | the same          | the same row, unchanged               |
And: exactly one button is chosen at any time.
And: the list "Alle Rezepte" below does not change when I switch, neither
its order nor its content.

### B27 – A card in the row
Source: mock 12F (card "quer": 264 wide, a 1-px frame in the rule colour,
corners 16, the card surface; the picture at the left, the name and F, K, E
at the right; the next card peeks in at the right edge); User 2026-12-24
(quer), (kcal); B7 (whole names of recipe cards, User 2026-12-17); User
2026-12-19 "Max. 3 Zeilen" (Vorlage names in a sideways row, kept for the
Vorlage cards by the coordinator 2026-12-24); proposal 2026-12-24, user may
object (the cards of one row are as high as the highest).
Given: "Zuletzt gekocht" chosen with "Shakshuka" (351 kcal, F 22 K 17 E 22)
and three more recipes.
When: the row shows.
Then: each card is framed; at its left the picture with its kcal bar
(B25); at its right the name and at the bottom F, K, E in the fixed
colours, on the numbers only (B39, B40).
| Card                                    | Name                                                       |
| --------------------------------------- | ---------------------------------------------------------- |
| a recipe in "Zuletzt gekocht" or "Favoriten" | in full, over as many lines as it needs, never "…" (B7; B8 for long words) |
| a Vorlage in "Vorlagen"                 | at most 3 lines, a longer name ends with "…" on the third line (B30) |
And: the first card starts at the page's left margin, and the start of the
next card shows at the right edge of the screen.
And: the cards of one row are all as high as the highest; a long recipe
name makes the cards of its row taller.
And: a card has no heart (mock 12F).
Must not: "Alles da", "N fehlen" or stock dots on a card (B6).
Phone only: how the cards look in light and dark.

### B28 – "Zuletzt gekocht" holds the ten recipes cooked last
Source: User 2026-12-24 (Rubrik), (scrollbar), (quer); B41 (the last
cooking of any version counts, for the household); LK1 (which cookings
record a last cooking); proposal 2026-12-24, user may object (at most ten,
newest first, each recipe once, never a Vorlage; equal times A–Z).
The row holds the recipes that have a last cooking (any version, cooked by
anyone in the household), newest cooking first, each recipe once, at most
ten. A recipe never cooked has no card here.
Example: the Kochbuch of B41. The row shows Shakshuka (22.12., 18:40),
Ofengemüse (22.12., 12:15, version "Scharf"), Linsensuppe; not Koshari and
not Overnight Oats.
| The Kochbuch holds                                | The row shows                                    |
| ------------------------------------------------- | ------------------------------------------------ |
| 12 cooked recipes                                 | the 10 cooked last; the other 2 only in the list |
| 1 cooked recipe                                   | that one card                                    |
| "Linsensuppe" cooked as original and as "Scharf"  | one card "Linsensuppe", with the values of the version cooked last (B39) |
| two recipes cooked at the same minute             | both, A–Z among themselves                       |
| no cooked recipe                                  | the empty line (B31)                             |
It holds for every way a last cooking comes to exist or goes:
| What happened                                                  | In the row afterwards                                  |
| -------------------------------------------------------------- | ------------------------------------------------------ |
| I cook "Linsensuppe" (original) to "Fertig"                    | "Linsensuppe" first                                    |
| I cook its version "Scharf" to "Fertig"                        | "Linsensuppe" first, once                              |
| I cook "Linsensuppe" with "Wie letztes Mal" to "Fertig"        | "Linsensuppe" first                                    |
| my partner cooks "Koshari" to "Fertig" on their phone          | "Koshari" first on my phone too                        |
| I tap "Fertig" without network                                 | the recipe first on my phone at once                   |
| "Frei kochen" with "Ins Kochbuch" to "Fertig"                  | the new recipe first                                   |
| "Frei kochen" without "Ins Kochbuch"                           | no change                                              |
| the "Gekocht" page saved with "Ins Kochbuch"                   | the new recipe first                                   |
| the "Gekocht" page saved without "Ins Kochbuch"                | no change                                              |
| a Vorlage cooked or eaten                                      | no change; a Vorlage never stands here                 |
| a cook run discarded, never "Fertig"                           | no change                                              |
| "Fertig" in an older app version                               | no change (no last cooking, LK1)                       |
| the server refuses the last cooking (LK5)                      | once that is known, the recipe stands where its earlier last cooking puts it, or leaves the row |
| the cooked meal shared anew ("Anders teilen") after "Fertig"   | no change of place                                     |
| the cooked meal discarded from the Vorrat (LK8)                | no change                                              |
| a recipe's last cooking cannot be read (LK7)                   | the recipe has no card here                            |
| a recipe removed (D1)                                          | its card leaves the row; the next cooked recipe moves up |
| a removed recipe brought back with "Rückgängig" (LK9)          | its card is back in its place                          |
And: when a recipe comes first, the row shows its start, so the new first
card is in view, whether I come back from the cooking or the row changes
while I look at it (proposal 2026-12-24, user may object).

### B29 – "Favoriten" holds all favourites, A–Z
Source: User 2026-12-24 (Favorit) ("eine favoriten rubrik"); proposal
2026-12-24, user may object (all favourites, A–Z as in B42, no limit).
Given: the favourites "Shakshuka", "Hähnchen-Spaghetti mit Zitrone",
"Overnight Oats", "Ofengemüse mit Feta", "Äpfel im Schlafrock".
When: I choose "Favoriten".
Then: the row shows the five as cards (B27) in this order: Äpfel im
Schlafrock, Hähnchen-Spaghetti mit Zitrone, Ofengemüse mit Feta, Overnight
Oats, Shakshuka (A–Z of B42).
And: a recipe marked or unmarked (B45, B46) joins or leaves the row at
once; a favourite removed from the Kochbuch leaves it, "Rückgängig" brings
it back.
And: no Vorlage stands here.
| Favourites | The row shows        |
| ---------- | -------------------- |
| none       | the empty line (B31) |
| 1          | one card             |
| 25         | all 25, A–Z          |

### B30 – "Vorlagen" starts with "Neue Vorlage", then the Vorlagen
Source: User 2026-12-24 (Vorlagen); mock 12F "Vorlagen gewählt" (first a
square tile with a dashed frame, a plus and "Neue Vorlage", then the
Vorlagen as cards); proposal 2026-12-24, user may object (the tile does
what the tile "Neue Vorlage" did; the Vorlagen in the order the strip
showed them; tap and long press as on the Vorlage tile before).
Given: the Vorlagen "Porridge" (412 kcal, F 11 K 62 E 15) and "Käsebrot".
When: I choose "Vorlagen".
Then: the row starts with the tile "Neue Vorlage" (a plus and the words
"Neue Vorlage", no line under them), followed by "Porridge" and "Käsebrot"
as cards (B27), in the order the strip of B1 showed them; "Porridge" shows
the picture its tile showed before, "412 kcal" in the bar and F 11 K 62
E 15 in the line.
| I do                         | What happens                                                    |
| ---------------------------- | --------------------------------------------------------------- |
| tap "Neue Vorlage"           | the same as the tile "Neue Vorlage" before: the Vorrat opens to pick foods |
| tap the card "Porridge"      | the Vorlage opens, as its tile did before                       |
| long press on "Porridge"     | the menu "Planen" and "Entfernen", as on its tile before (D1, P4) |
| long press on "Neue Vorlage" | nothing                                                         |
And: without any Vorlage the row shows only the tile "Neue Vorlage"; no
empty line.
And: a Vorlage name wraps at word boundaries over at most 3 lines; a longer
name ends with "…" on the third line, and a screen reader reads the full
name (User 2026-12-19 "Max. 3 Zeilen", carried over from B9, retired).
Example: "Haferflocken mit Skyr, Blaubeeren, Walnüssen und einem Löffel
Honig" shows its first 3 lines and ends with "…"; "Porridge" shows whole,
with no "…".
Must not: "Neue Vorlage" anywhere else on the page.

### B31 – An empty row shows one quiet line at the height of a card
Source: proposal 2026-12-24, user may object (a line in the voice "wir", at
the height of a card, so nothing jumps when I switch; the texts).
| Chosen          | No cards because   | The row shows instead                                            |
| --------------- | ------------------ | ---------------------------------------------------------------- |
| Zuletzt gekocht | nothing cooked yet | "Was du kochst, zeigen wir dir hier." (en "We show what you cook here.") |
| Favoriten       | no favourite       | "Tipp bei einem Rezept auf das Herz, dann zeigen wir es dir hier." (en "Tap the heart on a recipe and we show it here.") |
| Vorlagen        | —                  | never empty: the tile "Neue Vorlage" (B30)                        |
And: the line stands in the quiet text colour at the left margin, in a
space as high as a card, so the heading "Alle Rezepte" stays in its place
when I switch.
And: the line is no button; tapping it does nothing.

### B32 – The page starts with "Zuletzt gekocht"; the choice is kept
Source: proposal 2026-12-24, user may object (start with "Zuletzt gekocht";
kept while the app runs and remembered on this phone like the sort order,
B43).
| Situation                                                         | Chosen when the Kochbuch shows         |
| ----------------------------------------------------------------- | -------------------------------------- |
| the first time after this change                                  | "Zuletzt gekocht"                      |
| I chose "Vorlagen", went to another tab and came back             | "Vorlagen"                             |
| I chose "Favoriten", closed the app and opened it again           | "Favoriten"                            |
| I chose "Favoriten"; my partner opens the Kochbuch on their phone | their own choice                       |
| "Favoriten" chosen and no favourite left                          | "Favoriten", with its empty line (B31) |
And: coming back to the Kochbuch puts the page at its top (LB1); the chosen
button stays.

### B33 – The row scrolls sideways on its own
Source: User 2026-12-24 (scrollbar); proposal 2026-12-24, user may object
(switching shows the start; the row never moves the page or switches).
Given: "Zuletzt gekocht" with eight cards.
When: I swipe the row to the left.
Then: the cards move sideways and the later cards come into view; the page
does not scroll up or down, and the chosen button stays.
When: I swipe the row past its last card.
Then: the row stops at its last card; no other button becomes chosen.
When: I switch to "Favoriten" and back to "Zuletzt gekocht".
Then: each row shows its start, the first card at the left margin.
When: I scroll the page up or down with a finger on the row.
Then: the page scrolls as usual.

### B34 – Tap and long press on a recipe card act as on its row
Source: proposal 2026-12-24, user may object (a card does what the row
does).
| I do on a card in "Zuletzt gekocht" or "Favoriten" | What happens                                          |
| -------------------------------------------------- | ----------------------------------------------------- |
| tap on "Shakshuka"                                 | the recipe page of "Shakshuka" opens, as from its row |
| long press on "Shakshuka"                          | the menu "Planen" and "Entfernen", as on its row (D1, P4) |
| long press on "Pandan-Kuchen" (no values, P3)      | the menu, with "Planen" that cannot be chosen         |
And: the screen reader offers "Planen" and "Entfernen" as actions of the
card, as for a row.

### B35 – Screen reader, touch areas and large text on the new parts
Source: look rules (`architecture/widgets-and-ui.md`: labels, touch areas,
large text); kcal bar L5, L7; B48; proposal 2026-12-24, user may object.
Changed 2026-12-26: the heart and "Planen" of the recipe page stand on its
photo (R8–R10); what a screen reader reads there, their touch areas and
how the head looks at 2.0 is R13, no longer a row here.
| Part                          | Screen reader reads                                          | Touch area                          |
| ----------------------------- | ------------------------------------------------------------ | ----------------------------------- |
| a switch button               | its word and whether it is chosen ("Favoriten", chosen / not chosen) | at least 48 dp high          |
| the heart of a row            | "Favorit" and its state (on / off), as a switch              | at least 48 × 48 dp                 |
| the heart and "Planen" on the recipe page | R13                                              | R13                                 |
| a recipe card                 | its name, its kcal ("351 kcal" or "≈ 324 kcal") once, F, K, E | the whole card                     |
| a recipe row                  | its name, its kcal once, F, K, E; the heart on its own       | the whole row                       |
| a Vorlage card                | its full name, also when cut to 3 lines (B30), its kcal once, F, K, E | the whole card |
| the tile "Neue Vorlage"       | "Neue Vorlage", as a button                                  | the whole tile, at least 48 × 48 dp |
| the button "Frei kochen"      | "Frei kochen", as a button                                   | at least 48 dp high                 |
Given: the phone's text size is 2.0.
Then: the three switch buttons show their whole words; when they do not fit
in one line, they wrap onto a second line; none is cut, none shows "…".
And: the cards grow in height; recipe names show in full, Vorlage names
in at most 3 lines with "…" (B30), F, K, E break only
between their groups (B7), the bar text stays whole on one line (L5).
And: the empty lines of B31 show whole over several lines.
And: nothing on the page is cut off or overflows.
Phone only: how the page looks at 2.0, light and dark.

### B36 (Look) – The picture of a card is as high as its card
B36 (Look): On every card of the row (B27), recipe and Vorlage alike, the
picture at the left reaches from the card's top edge to its bottom edge, at
least 100 wide, one width per row (B25), also when the texts make the card higher than 106 (long names, large
text), so no empty strip in the card colour stays under it. It is never lower
than 106, and it never makes a card higher by itself. An icon picture keeps
its icons centred in the surface; a photo covers it. On a picture higher than
wide the icons keep the same margin to the side edges. Source: finding in the
render of 2026-12-25 and mock 12F (the picture reaches from the top to the
bottom edge of the card); proposal 2026-12-25, user may object.

### B37 (Look) – Large text on a narrow phone keeps names readable
B37 (Look): At large text on a narrow phone (320 wide, text size 2.0) a long
recipe name in a row of "Alle Rezepte" and on a card breaks only between words
or at a syllable with its hyphen, never into single letters. The kcal picture
gets no wider than the name's room allows, and the bar text scales down inside
it, whole on one line. At text size 1.0, and on 360 and 390 wide, nothing
looks different. Source: finding of the review of 2026-12-25; proposal
2026-12-25, user may object.

## Kopf der Rezeptseite (#1043)

Changed 2026-12-26 (merge with #1028 on master): the head of the recipe page
is the one of R8 (user 2026-12-25, "nimm a bei tafel 6", "der planen knopf
fehlt aber", "versteck bearbeiten im hamburger menü und schieb planen nach
rechts"; board 6 column A): on the photo "Zurück" at the left and at the
right the heart (R9), "Planen" (R10), "⋯"; "Bearbeiten" and "Entfernen" in
"⋯"; the name and the source on the photo (B16); the strip with kcal, F,
KH, E under it (R3). It replaces this package's separate top bar of
2026-12-23 and 2026-12-24 (mock 3A; User 2026-12-23 (4) "Oben"). Dropped
with it, never on master, their numbers went to #1028's head criteria:
- the old R8 "The top bar holds "Planen" and "Bearbeiten" with their words,
  and "⋮"": its parts are now R8, R9, R10; "Bearbeiten" locked while a
  cooking runs is gone, F16 holds instead; the line "the top bar stays in
  place while the page scrolls" has no source any more and is gone;
- the old R9 "Photo first, then the source and the name": the name and the
  source stand on the photo (R8, B16), no longer under it;
- the old R10 "Large text moves the two buttons to a second row": R13.
What the page shows below the photo, when "Bearbeiten" may be used, the
source on the photo and the word "Entfernen" are #1028's (R3, R8, F1, F16,
B16, D1); this section does not restate them.

### R11 – Name and photo are the same for every version
Source: User 2026-12-23 versions ("ohne kopie änderbar. gilt für alle
versionen"). F8 says the same for name and photo; R11 adds that the recipe
picture of BI1 (also an AI picture or the four ingredients) is the same for
every Fassung (changed 2026-12-26).
Given: "Shakshuka" with the versions "Original" and "Scharf".
When: I switch between the versions on its page.
Then: the name and the picture stay the same.
When: I change the name to "Shakshuka mit Feta" or give it a new photo via
"Bearbeiten" while "Scharf" is selected.
Then: "Original" and "Scharf" both show the new name and the new photo, and
no copy of the recipe comes to exist.

### R13 – Name and buttons stay readable and whole on every recipe picture
Source: user 2026-12-25 (board 6 column A: "Zurück", the heart, "Planen"
with its calendar icon and word, and "⋯" on the photo, each on its own dark
rounded backing, the name at the bottom of the photo over a dark fade);
BI1 (the head shows the recipe picture: own photo, AI picture, the four
heaviest ingredients, or the letter); B16 (name and source: contrast at
least 4.5 : 1); look rules (`architecture/widgets-and-ui.md`: labels, touch
areas, large text). The labels "Zurück", "Favorit", "Mehr": board 6 column A.
What gives way at large text on a narrow phone: proposal 2026-12-26, user
may object (the word "Planen" stays; the buttons wrap and the head grows,
nothing shrinks or hides). The 4.5 : 1 for the buttons: proposal
2026-12-26, user may object (B16's value, extended to the buttons).
Given: the recipe page in the light and in the dark design, once for each
picture of BI1:
| Picture behind the head                                     |
| ----------------------------------------------------------- |
| an own photo, light (e.g. a white plate)                    |
| an own photo, dark                                          |
| an own photo, busy (many colours and edges)                 |
| an AI picture                                               |
| no picture: the four heaviest ingredients (BI2) in one row in the band above the name, on the plain dark surface (R8) |
| no picture, no lines: the letter of the name in that band (R8) |
| a photo that cannot be loaded: the plain dark surface (R8)  |
Changed 2026-12-27 (proposal 2026-12-27, user may object; R8): the rows
"the four heaviest ingredients, drawn icons on tiles" and "the letter of
the name" behind the head now stand in a band above the name; the row of
a photo that cannot be loaded is new.
Then: "Zurück", the heart, the icon and the word of "Planen", and "⋯" each
have a contrast of at least 4.5 : 1 to what stands directly behind them,
measured as B16 measures name and source; name and source keep B16.
And: a screen reader reads, from left to right: "Zurück", "Favorit" with
its state (on / off), "Planen", "Mehr"; "Planen" reads as not available
while it is locked (P3).
And: each of the four has a touch area of at least 48 × 48 dp.
Given: a phone 320 dp wide, text size 2.0, the recipe "Ägyptisches Koshari
mit Linsen und Röstzwiebeln", read in from a link.
Then: "Planen" shows its whole word beside its icon, never "…" and never the
icon alone.
And: when the four buttons do not fit in one row, the three at the right
move together, as one group, into a second row inside the photo, flush
right, in the same order (heart, "Planen", "⋯"); "Zurück" stays alone in
the first row at the top left.
And: the name shows in full over as many lines as it needs (word breaks as
B8), the source stays beside it (B16), and the photo grows in height so
that no button, the name and the source ever overlap one another.
And: nothing in the head is cut off or overflows; every button can still be
tapped.
And: at text size 1.0 on 360 dp wide the four buttons stand in one row, as
board 6 column A.
Must not: a button that shrinks its word or drops it to fit; a button that
covers the name; the name cut with "…".
Phone only: how the head looks on real photos and on the AI pictures, light
and dark, also at 2.0.

## Rezeptbild (#1043)

### BI1 – Which picture a recipe shows
Source: #989 (comment 2026-12-23: own or imported photo, then AI picture,
then the four heaviest ingredients); User 2026-12-23 (2, 2b); mock 2A;
proposal 2026-12-23, user may object (the first letter only for a recipe
without lines).
| Recipe has                                              | Picture shown                         |
| ------------------------------------------------------- | ------------------------------------- |
| an own photo, and an AI picture                         | the own photo                         |
| an own photo, no AI picture                             | the own photo                         |
| an AI picture, no own photo                             | the AI picture                        |
| neither yet (being made, failed, or no network)         | the four heaviest ingredients (BI2)   |
| neither, and no lines                                   | the letter of its name (theme B5), as today |
And: the same picture shows in every place of BI3.
And: in the head of the recipe page the four heaviest ingredients stand in
one centred row, heaviest first at the left, in a band between the buttons
and the source and name, and the letter stands in that same band; in every
other place they stand as the 2 × 2 square of BI2. A photo that cannot be
loaded shows in the head only the plain dark surface, no letter behind the
name (R8). Source: proposal 2026-12-27, user may object (text over icons is
hard to read).

### BI2 – The four heaviest ingredients
Source: User 2026-12-23 (2) ("4 zutaten mit dem meisten gewicht"); #989
(body: "4 schwerste Zutaten"; with 1–3, only these; comment 2026-12-23: an
ingredient without a photo shows its drawn icon from #967); hard rule (no
Vorrat item by name); kochmodus K17 (lines without a weight have the
recipe's estimated weight); proposal 2026-12-23, user may object (how a
line without any weight and ties rank; 1 ml counts like 1 g).
A line's weight is its amount in g or ml (kg and l counted as 1000), else
the weight the recipe's estimate gave for it, else none.
| Lines of the recipe                                                                                     | Picture shows, heaviest first             |
| ------------------------------------------------------------------------------------------------------- | ----------------------------------------- |
| 500 g Hackfleisch, 1 Spitzkohl (estimate 800 g), 200 g Reis, 2 Karotten (estimate 150 g), 1 TL Salz (estimate 5 g) | Spitzkohl, Hackfleisch, Reis, Karotten |
| 1 l Gemüsebrühe, 500 g Kartoffeln, 1 Zwiebel (estimate 80 g), 20 g Maggi, 1 Lorbeerblatt (no estimate)  | Gemüsebrühe, Kartoffeln, Zwiebel, Maggi   |
| 200 g Reis, 200 g Nudeln, 100 g Linsen, 50 g Zwiebeln, 30 g Öl                                           | Reis, Nudeln, Linsen, Zwiebeln (equal weights: recipe order) |
| 4 Eier (estimate 240 g), 400 g Tomaten, 1 Paprika (estimate 150 g)                                       | Tomaten, Eier, Paprika (three)            |
| 1 Prise Salz (no estimate), 1 Ei (no estimate)                                                           | Salz, Ei (no weight: recipe order, after all lines with a weight) |
Each ingredient shows the product photo of the Vorrat item the cook chose
for this line himself (own assignment, R1); else the drawn icon of the line,
as its row on the recipe page shows it (I1, in the order of core widgets G1:
an own choice for this name in the household made with "Icon ändern" (G11,
G12) first, then the stored icon, the icon of a same-named item, the
server's answer); else the letter (theme B5, core widgets G1). Source for
the order: #967 criteria (core widgets G1, G11, G12; cookbook_new I1).
And: in the picture the heaviest ingredient stands first, top left
(proposal 2026-12-23, user may object).
And: an icon the user chose with "Icon ändern" counts for the four
ingredients too: when I choose `kaese` for "Feta", the recipe picture shows
`kaese` for "Feta" in every place of BI3.
Must not: the photo of a Vorrat item that only matches the line by name (a
same-named item's drawn icon is allowed, I1); a small amount (20 g Maggi)
before a heavier line.
Changed 2026-12-23 (rebase onto #967): "else the general symbol (Z5)" became
"else the letter"; since #967 the drawing stands where the symbol stood
(I1).

### BI3 – The recipe shows the same picture everywhere
Source: #989 ("Überall gleich": Vorrat, Tagebuch-Eintrag und Rezeptseite
zeigen dasselbe Bild); mock 4 (the plan sheet and the planned diary row show
the recipe's photo); finding 2026-12-16 in #989 (the diary showed only the
pack photo of the minced meat); proposal 2026-12-23, user may object (a
diary entry keeps the picture it was saved with).
Given: "Hack-Spitzkohl-Pfanne mit Reis" without an own photo, with the AI
picture.
Then: the same picture shows in each of these places:
| Place                                                                | Picture                      |
| -------------------------------------------------------------------- | ---------------------------- |
| its row in the Kochbuch (B38)                                        | the AI picture               |
| its card in "Zuletzt gekocht" or "Favoriten" (B27)                   | the AI picture               |
| the head of its recipe page, behind the name and the buttons (R8, R13) | the AI picture             |
| its planned row in the diary                                         | the AI picture               |
Changed 2026-12-24: the plan sheet shows no picture any more (P1, User
2026-12-24 (Planen)); the card of B27 joined.
| the cooked meal of its last cooking in the Vorrat                    | the AI picture               |
| a diary entry of that cooked meal, saved after the picture came      | the AI picture               |
And: a diary entry keeps the picture it was saved with: when I later give
the recipe an own photo, that entry still shows the AI picture, while its
row in the Kochbuch, its card, its recipe page and its planned row show the
new photo (a plan always shows the recipe's current picture). An entry
saved without any picture shows the recipe's current picture (diary AM5).
Proposal 2026-12-27, user may object.
And: "the same picture" means the same source; in the head of the recipe
page the four heaviest ingredients stand in one row, elsewhere as 2 × 2
(BI1).
Must not: the pack photo of one ingredient (e.g. the minced meat) in place of
the recipe picture.

### BI4 – Every way a photo comes to the recipe makes it the recipe picture
Source: #989 ("Fotofrage nach dem Kochen", "Foto beim Essen", "Foto an der
Portion", "Im Editor ändern"); #987 ("Bilder bearbeiten"); User 2026-12-23
versions (one photo for all versions); Datenmodell point 4 (a cooked meal
finds its recipe only through the recipe's last cooking); proposal
2026-12-23, user may object (a meal of an older cooking changes no recipe
picture; old Rezeptidee pictures count as AI pictures).
| Way                                                                 | Becomes the recipe picture | Counts as own photo |
| ------------------------------------------------------------------- | -------------------------- | ------------------- |
| "Foto dazu" on "Neues Rezept · 1 von 3" (T1)                         | yes                        | yes                 |
| "Foto" on the edit page (E1)                                         | yes, replaces any picture  | yes                 |
| a link import that brings a picture of the dish                      | yes                        | yes                 |
| "Ja" on the photo question after cooking (FF1)                       | yes                        | yes                 |
| the photo offer when the meal is logged (diary RF1)                  | yes                        | yes                 |
| a photo given in the Vorrat to the cooked meal of its last cooking   | yes                        | yes                 |
| a photo given to a cooked meal of an older cooking of the recipe     | no, the recipe keeps its picture | —             |
| the picture a "Rezeptidee" brings when saved (when it failed: KI1)   | yes                        | no, AI picture      |
| a Rezeptidee saved before this package, with its picture             | yes                        | no, AI picture      |
| a recipe photo saved before this package by any other way            | yes                        | yes                 |
| the AI picture of KI1                                                | yes, unless an own photo exists | no             |

## KI-Bild (#1043)

### KI1 – A recipe without an own photo gets an AI picture by itself, once
Source: User 2026-12-23 (2b) ("Ja, von selbst", einmal je Rezept); #989
(comment 2026-12-23); User 2026-12-23 versions (one AI picture per recipe,
not per version); proposal 2026-12-23, user may object (when it starts).
Given: a recipe comes to exist without an own photo and without an AI
picture, by any way of Z1 except "Rezeptidee" (it brings its own).
When: it is saved and the phone has network.
Then: the app asks the AI for one picture, without my doing anything; until
it arrives, the four ingredients show (BI2).
When: the picture arrives.
Then: the recipe shows it in every place of BI3, for every version.
And: the AI is not asked again for this recipe afterwards: not when I open
it, cook it, edit its name, lines or steps, add a version, or open the app
again.
And: a recipe that has an own photo is never sent to the AI for a picture.
And: Vorlagen get no AI picture; they are not recipes and not part of this
package (proposal 2026-12-23, user may object).
And (proposal 2026-12-24, user may object): a Rezeptidee whose own picture
failed has used one try (KI3) and gets an AI picture on a later day.
And: when a phone with an older app version saves the recipe again and so
loses what this version keeps at the recipe, still no second paid picture
is made: the picture already made is found again and shown (proposal
2026-12-23, user may object; how it is stored is left to the build).

### KI2 – Two phones in the household make only one picture
Source: orchestrator for the criteria 2026-12-23 ("je Rezept nur ein Bild,
auch bei zwei gleichzeitig offenen Geräten im Haushalt"), on User
2026-12-23 (2b) (once per recipe); proposal 2026-12-23, user may object (a
phone first marks the recipe as taken, which needs network).
Given: my partner and I have the app open at the same time; a new recipe
without an own photo appears on both phones.
When: both phones would start its AI picture.
Then: the AI is asked once in all; the recipe gets one picture, and both
phones show it.
And: a phone without network asks nothing and marks nothing (KI6).

### KI3 – A failed picture is not tried again and again
Source: orchestrator for the criteria 2026-12-23 ("Fehlschläge nicht endlos
wiederholen"); proposal 2026-12-23, user may object (three tries at most, at
most one per day; a try that never ends counts after 10 minutes).
| What happened                                                             | AI asked again?                      |
| ------------------------------------------------------------------------- | ------------------------------------ |
| the first try failed (an error from the AI)                               | yes, once, on a later day            |
| the first and second try failed                                           | yes, once more, on a later day       |
| three tries failed                                                        | never again                          |
| a try failed, and I open the app again on the same day                    | no                                   |
| a phone marked the recipe and then stopped (app closed during the call); 10 minutes passed | counts as one failed try |
| the phone had no network, so nothing was asked (KI6)                      | not a try; asked once network is back |
And: after a failure the four ingredients show (BI2); the recipe and the
Kochbuch work as usual, and no error message interrupts me.
And: failed tries still count after a phone with an older app version saved
the recipe again (proposal 2026-12-23, user may object; how it is stored is
left to the build).
And (proposal 2026-12-24, user may object): "a later day" is a later
calendar day of the phone, also after a try that hung (10-minute row); two
failed tries in a row, of any recipes, stop the pictures of all recipes
until the next day; an app below the minimum app version asks for no
picture at all.

### KI4 – Old recipes get their picture one after another
Source: orchestrator for the criteria 2026-12-23 ("alte Rezepte nach und
nach"); proposal 2026-12-23, user may object (one at a time, in the order
of the Kochbuch list, while the app is open).
Given: 30 recipes saved before this package, none with an own photo or an AI
picture.
When: I use the app with network.
Then: the app asks the AI for their pictures one at a time, never two calls
at once, starting with the first of them in the order the Kochbuch shows
(B41–B44).
And: each recipe gets at most one picture (KI1), and KI3 holds for each.
And: the Kochbuch stays usable meanwhile; each row shows its picture as soon
as it arrives.
And: recipes with an own photo, and Rezeptideen with their picture, are
skipped.
And: a recipe saved while others wait takes its place in the order of the
list (proposal 2026-12-24, user may object).

### KI5 – An own photo always wins and is never overwritten
Source: orchestrator for the criteria 2026-12-23 ("ein eigenes Foto gewinnt
immer und wird nie überschrieben, auch wenn es während des Erzeugens
dazukommt"); #989 (comment 2026-12-23: an own photo replaces the AI
picture).
| What happens                                                                 | Picture afterwards           |
| ---------------------------------------------------------------------------- | ---------------------------- |
| the recipe has an AI picture; I give it a photo via "Bearbeiten"             | my photo                     |
| the AI picture is being made; meanwhile I give it a photo                    | my photo; the AI picture that arrives later is not shown and does not replace it |
| the AI picture is being made; meanwhile my partner adds a photo on their phone | the partner's photo        |
| the recipe has an own photo from a link import                               | the import photo; no AI picture is asked for |
And: a recipe that got an own photo is never asked for a new AI picture.
And (proposal 2026-12-24, user may object): when the own photo is removed
later, the AI picture made before shows again, without asking the AI anew;
a newer own photo also replaces the picture on the meals of the last
cooking (BI3), even where another photo stood.

### KI6 – Without network nothing is tried
Source: proposal 2026-12-23, user may object (marking needs network, see
KI2); #989 (comment 2026-12-23: the four ingredients show until the picture
is there).
Given: the phone has no network; a new recipe without an own photo is saved.
When: the recipe shows.
Then: it shows its four ingredients (BI2); no AI call is made and no try is
counted.
When: the network comes back while the app is open.
Then: the AI picture is asked for as in KI1.
And: Wi-Fi without internet counts as no network: no try is counted
(proposal 2026-12-24, user may object).

### KI7 – Only the recipe goes to the AI
Source: orchestrator for the criteria 2026-12-23 ("an die KI geht nur das
Rezept, nichts zur Person"; "Rezeptnamen können fremde Nutzernamen enthalten
(„… von davidzeff“), die nicht in den Bildtext gehören"); hard rule (no word
lists); coordinator 2026-12-23 (the name is not sent), proposal, user may
object.
Given: a recipe "Shakshuka von davidzeff" with its lines and steps.
When: the app asks the AI for its picture.
Then: the request holds only what the dish is (its lines and its steps) and
nothing about me or my household: no user name, e-mail, display name,
household, profile values, goals, diary, Vorrat, location or photo of a
person.
And: the request does not hold "davidzeff".
And (proposal 2026-12-23, user may object): the request asks for a picture
without writing.
And (proposal 2026-12-23, user may object): the recipe's name is not sent,
in any form, for every recipe, because a name can hold a person's name ("…
von davidzeff") and no word list may tell the two apart (hard rule). Lines
and steps go as they are, with no filter; they hold a person's name only if
the cook typed it.
Phone only: that the real pictures look like the dish and show no writing.

### KI8 – An AI picture does not count as a photo for the photo question
Source: #989 (comment 2026-12-23: the photo question comes also when the
recipe has only an AI picture); proposal 2026-12-23 ("„Kein Bild“ heißt
überall: kein eigenes oder importiertes Foto").
| Recipe has                          | Photo question after cooking (FF1) | Photo offer when logging (diary RF1) |
| ----------------------------------- | ---------------------------------- | ------------------------------------ |
| only an AI picture                  | shows                              | shows                                |
| only the four ingredients           | shows                              | shows                                |
| an own photo                        | does not show                      | does not show                        |
| an own photo and an AI picture      | does not show                      | does not show                        |

## Fotofrage nach dem Kochen (#1043)

Paket 3 builds the card and its saving; Paket 2 places it on "Guten Appetit"
and passes the recipe (for "Frei kochen" with "Ins Kochbuch", the new
recipe). Where it sits, and whether another card takes its place, is
Paket 2's.

### FF1 – The card asks for a photo of the recipe
Source: #989 ("Möchtest du für das Rezept ein Foto hinzufügen? Das kannst du
auch später erledigen, wenn du die Mahlzeit ins Tagebuch einträgst."
Antworten: Ja / Später); User 2026-12-23 (3); agreement with Paket 2
2026-12-23 (a calm card, no window).
Given: I finished cooking "Linsensuppe", which has no own photo.
When: Paket 2 shows the card.
Then: it reads "Möchtest du für das Rezept ein Foto hinzufügen? Das kannst du
auch später erledigen, wenn du die Mahlzeit ins Tagebuch einträgst." with the
buttons "Ja" and "Später".
And: it is a card in the page, not a window over it.
Phone only: that "Ja" and "Später" look weaker than "Jetzt essen".

### FF2 – When the card shows
Source: #989 (a recipe that already has a picture keeps it, and the app does
not ask); agreement with Paket 2 2026-12-23 ("Zeigt nichts: Rezept hat schon
ein Bild, kein Rezept, „Später“ getippt"); KI8; proposal 2026-12-23, user
may object ("Später" holds for this cooking only).
| Cooking                                                        | Card shows |
| -------------------------------------------------------------- | ---------- |
| a recipe without an own photo (four ingredients or AI picture) | yes        |
| a recipe with an own photo                                     | no         |
| "Frei kochen" with "Ins Kochbuch"                              | yes, for the new recipe |
| "Frei kochen" without "Ins Kochbuch"                           | no         |
| the "Gekocht" page with "Ins Kochbuch"                         | yes, for the new recipe, as "Frei kochen" with "Ins Kochbuch" (decided by the session 2026-12-24, user may object) |
| a version "Scharf" of a recipe without an own photo            | yes; the photo is for the recipe, all versions (R11) |
| I tapped "Später" on this "Guten Appetit"                      | no, it disappears and stays away on this page |
| the next cooking of the same recipe, still without own photo   | yes, again |

### FF3 – "Ja" takes a photo and makes it the recipe picture
Source: #989 (Ja; the photo becomes the recipe picture); agreement with
Paket 2 2026-12-23 (upload errors stand in the card); proposal 2026-12-23,
user may object (camera or gallery as on the edit page; the card goes after
success).
Given: the card of FF1 for "Linsensuppe".
When: I tap "Ja" and take or choose a photo.
Then: the photo becomes the picture of "Linsensuppe" in every place of BI3,
and the card goes away.
And: "Jetzt essen" and the other buttons of the page keep working while the
photo uploads.
When: the upload fails (e.g. no network).
Then: the card stays and says in itself that the photo could not be saved,
with a way to try again; no snackbar and no window.
When: I close the camera or the gallery without a photo.
Then: the card stays as it was; nothing changes.

### FF4 – "Später" changes nothing at the recipe
Source: #989 ("Später"; the diary offers it again).
When: I tap "Später".
Then: the card goes away; the recipe keeps its picture; when I log the meal
in the diary, the photo is offered there (diary RF1).

## Letztes Kochen (#1043)

What the most recent cooking of a recipe gave (CONTEXT.md "Letztes Kochen").
Each version has its own last cooking, the original included (User
2026-12-23 versions).

### LK1 – "Fertig" records the last cooking of the version cooked
Source: User 2026-11-18 (#987); Datenmodell (one record per recipe and
version; "Frei kochen" with "Ins Kochbuch" gets its record at once; "Wie
letztes Mal" writes its own, the original's values stay); User 2026-12-23
versions.
| Cooking that ends with "Fertig"                          | Record afterwards                                          |
| -------------------------------------------------------- | ---------------------------------------------------------- |
| recipe "Linsensuppe", original                           | the original's last cooking, replacing the earlier one     |
| recipe "Linsensuppe", version "Scharf"                   | the last cooking of "Scharf"; the original's stays as it was |
| "Linsensuppe" with "Wie letztes Mal"                     | its own last cooking; the original's values stay           |
| "Frei kochen" with "Ins Kochbuch" on                     | the new recipe has its last cooking at once                |
| "Frei kochen" without "Ins Kochbuch"                     | none                                                       |
| the "Gekocht" page with "Ins Kochbuch" on                | the new recipe has its last cooking at once, as "Frei kochen" (proposal 2026-12-23, user may object) |
| the "Gekocht" page without "Ins Kochbuch"                | none                                                       |
| a Vorlage cooked or eaten                                | none (a Vorlage is no recipe; proposal 2026-12-23, user may object) |
| the recipe cooked to "Fertig" in an older app version    | none; the recipe keeps its earlier values (letztes-kochen-datenmodell.md, "Ältere Apps") |
| cooked with other ingredients or amounts than last time  | the new values replace the old ones (#987: the last cooking always counts) |
| a cooking that is discarded, never "Fertig"              | none; the earlier record stays                             |
And: the recipe page, the Kochbuch row and the plans show these values
without "≈" from then on (B39, P2, diary RP2).
Changed 2026-12-28 (ZS4): on the recipe page and in the Kochbuch, with "≈"
when a line of that cooking was "nicht gewogen"; the plans of the diary
too (Session 2026-12-28, user may object; ZS4, diary RP2).

### LK2 – Values per portion, for one meal, several meals and free cooking
Source: Datenmodell (sections "Nachtrag: zwei Töpfe" and "Korrektur: zwei
Töpfe", decided by the session, user may object; free cooking divides like
the saved recipe); the two "Anders teilen" rows: Datenmodell point 5, a
proposal of Paket 2 that the user was not asked about ("Regel noch offen
beim User"); proposal 2026-12-23, user may object (a meal kept in pieces
divides by the portions it was cooked for, not by its pieces).
| Cooking                                                                      | Sum of the cooking | Recipe shows per portion |
| ---------------------------------------------------------------------------- | ------------------ | ------------------------ |
| one meal, 4 portions                                                         | 2.800 kcal         | 700 kcal                 |
| one meal, 4 portions, then "Anders teilen" into 5 before anything was eaten  | 2.800 kcal         | 560 kcal                 |
| one meal, 4 portions, 1 eaten, then the rest shared anew into 4              | 2.800 kcal         | 700 kcal (stays)         |
| cooked for 4: Nudeln (4 portions) and Soße (4 portions) in two pots          | 2.800 kcal         | 700 kcal (sum / 4)       |
| cooked for 8: Chili in two pots of 4 portions each                           | 5.600 kcal         | 700 kcal (sum / 8)       |
| several meals, then "Anders teilen" on one of them                           | 5.600 kcal         | 700 kcal (no change)     |
| "Frei kochen" with "Ins Kochbuch", one meal of 3 portions                    | 1.500 kcal         | 500 kcal                 |
| "Frei kochen" with "Ins Kochbuch", two meals of 2 portions each              | 2.000 kcal         | 500 kcal (sum / 4)       |
| cooked for 4, one meal kept as 12 pieces                                     | 2.400 kcal         | 600 kcal (sum / 4)       |
The same division holds for every nutrient, not only kcal and the three
macros. Values are rounded only for showing.

### LK3 – An unknown value stays empty, never 0
Source: Datenmodell ("Alle Nährwerte speichern … Unbekanntes bleibt leer, nie
0"); proposal 2026-12-23, user may object (a value counts as unknown when no
food of the cooking gives it).
| Foods of the cooking                                   | Fat of the last cooking |
| ------------------------------------------------------ | ----------------------- |
| every food gives its fat                               | their sum per portion   |
| one food gives 0 g fat, the others give none           | 0 g (a given 0 stays 0) |
| no food gives a fat value                              | empty: no number shows (B40) |
And: an empty value never shows as "0", and it never counts as 0 in the kcal
sort (B42) or in a plan.
Changed 2026-12-24 (proposal 2026-12-24, user may object): in a plan (P2),
fat, carbs or protein that no food of the cooking gives count as 0; every
other unknown nutrient stays empty; without kcal the recipe has no values
(P3). The record itself keeps them empty.
Changed 2026-12-26 (#1062: inventory K152, diary AM8, user rule 2026-12-25
"in der gesamten app sollen immer alle nährwerte mitwandern von scan/suche
bis zum essen is tagebuch"; coordinator 2026-12-26): a nutrient other than
kcal, fat, carbs and protein that some foods of the cooking give and others
do not is kept as the sum of the foods that give it, marked as a minimum.
The last cooking keeps that mark, and wherever its values show they read
"mind." before that value, as the meal's own diary entry does (inventory
K152, diary AM8). Per portion, Ballaststoffe:
| Foods of the cooking                                        | Ballaststoffe of the last cooking |
| ----------------------------------------------------------- | --------------------------------- |
| Linsen give 6 g, Karotten give 2 g, every food gives it     | "8 g"                             |
| Linsen give 6 g, Zwiebel gives none                         | "mind. 6 g"                       |
| no food gives it                                            | empty: no row value, never "0"    |
How kcal, fat, carbs and protein count when only some foods give them stays
as above (inventory K152 leaves it open too).

### LK4 – "≈" shows only while the version was never cooked
Source: User 2026-11-18 (#987); User 2026-12-23 versions.
| Version shown                        | Values          | "≈"  |
| ------------------------------------ | --------------- | ---- |
| original, never cooked               | the estimate    | yes  |
| original, cooked once                | last cooking    | no   |
| "Scharf", never cooked, original cooked | the estimate of "Scharf" | yes |
| "Scharf", cooked                     | its last cooking | no  |
This holds on the Kochbuch row and card (B39, B25, the version cooked
last) and in planned rows (diary RP1); the recipe page's own line is
Paket 1's. Changed 2026-12-24: the plan sheet shows no values any more (P1).
Changed 2026-12-28 (ZS4): "cooked … no" holds only when no line of the last
cooking was "nicht gewogen"; with such a line the last cooking shows "≈" on
the Kochbuch row and card and on the recipe page.

### LK5 – Saving never fails or delays "Fertig"
Source: Datenmodell point 1 (an own write after "Fertig", in the background,
offline too; when the server refuses, only the last cooking's values are
lost, never the meal and the Vorrat deduction).
| Situation at "Fertig"                             | "Fertig"                        | Meal and Vorrat deduction | Last cooking              |
| ------------------------------------------------- | ------------------------------- | ------------------------- | ------------------------- |
| network                                           | ends at once                    | saved                     | saved                     |
| no network                                        | ends at once, no waiting        | saved (sent later)        | saved, sent later         |
| the server refuses the last cooking               | ended already, no error shown   | saved                     | not saved; the recipe keeps its earlier values |
And: no error message about the last cooking interrupts "Guten Appetit".

### LK6 – The lines of the last cooking are kept
Source: Datenmodell ("Nachtrag: #995 zugesagt", User 2026-12-23 via Paket 1
"Mit ins Paket"; per line: original text and position, amount and unit only
when changed, the name of the food taken without its Vorrat item, its state);
finding of Paket 2, 2026-12-23, and Paket 1's "zählt nicht mit" for the
meaning of the three states.
The states: "taken" = a food was taken from the Vorrat for the line, weighed
on the scale or not; "not weighed" = the cook chose "Nicht wiegen" and the
line reads "nicht gewogen" (kochmodus P43; it read "zählt nicht mit" until
2026-12-25), it went into the food, so it is not left out; "left out" = the
line was really left out.
Changed 2026-12-23: line 2 was "not weighed" and the salt "left out"; the
states had the wrong meaning.
Changed 2026-12-26 (merge with kochmodus P43 on master): "Nicht wiegen"
gives the line the estimated food of the AI or the plain food, which counts
with "≈" (kochmodus P43); the last cooking keeps such a line with the
state "not weighed", never "taken" (kochmodus, "Wie letztes Mal" and the
last cooking), and, as before, with no food. Salt no longer starts as not
weighed (kochmodus P31, retired); the cook chooses "Nicht wiegen".
Given: "Linsensuppe" with the lines "200 g Linsen", "1 Zwiebel", "1 TL Salz",
"1 TL Kümmel".
When: I cook it, take 250 g of my Vorrat item "Rote Linsen" for line 1, take
a Vorrat item "Zwiebeln" for line 2 without weighing it, choose "Nicht
wiegen" for the salt, leave out the Kümmel, add "1 Karotte" and take 120 g
of my Vorrat item "Karotten" for it, add "1 Prise Pfeffer" with "Nicht
wiegen", add "1 Stange Lauch" and leave it out again, add "200 ml Sahne" that
still waits for the shopping, and tap "Fertig".
Then: the last cooking keeps:
| Line                                         | Kept                                                                 |
| -------------------------------------------- | -------------------------------------------------------------------- |
| 1 "200 g Linsen"                             | text, position 1, changed amount 250 g, food "Rote Linsen", taken     |
| 2 "1 Zwiebel"                                | text, position 2, no amount (unchanged), food "Zwiebeln", taken       |
| 3 "1 TL Salz"                                | text, position 3, no food, not weighed ("nicht gewogen")              |
| 4 "1 TL Kümmel"                              | text, position 4, left out                                           |
| added "1 Karotte"                            | text, amount 120 g, food "Karotten", taken; no position in the recipe |
| added "1 Prise Pfeffer"                      | text, no food, not weighed ("nicht gewogen"); no position             |
| added "1 Stange Lauch", left out again       | not kept: not part of the cooking                                    |
| added "200 ml Sahne", still waiting for the shopping | not kept: not part of the cooking                            |
An added line keeps the same as a recipe line (text, amount and unit when
set or weighed, the food taken, its state), only without a place in the
recipe (source: Paket 1, 2026-12-23).
Changed 2026-12-23: an added line kept only its text.
And: no line keeps which Vorrat item it came from, only the food's name.
And: the record also keeps the steps it was cooked by and the portions the
amounts in the line and step texts are written for, so "Wie letztes Mal"
works after the version was deleted (source: Paket 1, 2026-12-23):
| Cooking                                     | Portions kept                     |
| ------------------------------------------- | --------------------------------- |
| a recipe or a version of it                 | the recipe's own portions         |
| "Frei kochen" with "Ins Kochbuch"           | the portions of the finished meals |
| the "Gekocht" page with "Ins Kochbuch"      | the portions of the saved recipe  |
What "Wie letztes Mal" does with these lines is Paket 1's.

### LK7 – An unreadable record counts as never cooked and breaks nothing
Source: Datenmodell ("Ein unbekannter Zustand verwirft nur dieses Dokument
(gilt als „nie gekocht“), nie das Rezept"; orchestrator condition 1: each
record is opened on its own, an unreadable one is skipped and logged).
Given: the Kochbuch holds "Linsensuppe" (last cooking readable, 466 kcal),
"Koshari" (its record cannot be read: other key, or a line state this app
does not know) and "Shakshuka" (never cooked, ≈ 324 kcal).
When: I open the Kochbuch and the recipe pages.
Then: all three recipes show; "Linsensuppe" shows "466 kcal"; "Koshari"
shows its estimate with "≈", as never cooked; "Shakshuka" shows "≈ 324
kcal".
And: no error shows, and the list does not stay empty or loading.
And: "Koshari" counts as never cooked in "Zuletzt gekocht" (B41).
When: I cook "Koshari" again and tap "Fertig".
Then: its new last cooking replaces the unreadable one and shows.

### LK8 – A discarded meal keeps the recipe's values
Source: Datenmodell point 6 ("Verworfenes Gericht: Werte bleiben stehen",
proposal of Paket 1); coordinator 2026-12-23 for the plans (diary RP7),
proposal, user may object.
Given: "Linsensuppe" was cooked (466 kcal per portion) and its meal is
discarded from the Vorrat.
Then: the recipe still shows "466 kcal" without "≈".
And: my plans that were linked to that meal show "466 kcal" without "≈" and
without the line "Geschätzt, noch nicht gekocht" (diary RP7).

### LK9 – Deleting a recipe deletes its last cookings, "Rückgängig" brings them back
Source: orchestrator condition 2 (delete the record with the recipe; undo
restores both); User 2026-12-23 versions, relayed by the coordinator
("deleting the recipe removes the last cookings of all versions and undo
brings all back"); D1.
Given: "Linsensuppe" with last cookings of "Original" (466 kcal) and
"Scharf" (510 kcal).
When: I remove it (D1) and tap "Rückgängig".
Then: "Linsensuppe" is back, its row shows the version cooked last without
"≈", and both versions show their values again.
When: I remove it and do not tap "Rückgängig".
Then: neither last cooking remains; a recipe saved later with the same name
starts as never cooked, with "≈".
Deleting a single version is Paket 1's.

## Planen aus dem Rezept (#1043)

### P1 – "Planen" opens the eat page's sheet "Für welche Tage?", with the meal choice
Changed 2026-12-29 (diary GP3): the sheet no longer offers the meal; the plan stands in the section "Geplant" of its day until I give it a meal in the diary.
Source: User 2026-12-24 (Planen) ("es gibt bereits einen plan knopf bei
mahlzeiten mit 14tage auswahl. verwende ihn wieder"): the sheet of the eat
page, inventory K31, K32, K34, K42, K43; User 2026-12-24 on the meal choice
("ja. genau mit abschnittauswahl."; "mach erstmal dein planen wie du
wolltest mit tageszeit auswahl und tag."): for a recipe the sheet also
offers the meal, picked at first by the time of day, because the recipe
page, unlike the eat page, has no meal on it; User 2026-12-23 (4) ("Planen"
with its word; since user 2026-12-25 on the photo of the head, R10); the
app's meal names.
Changed 2026-12-24: before, "Planen" opened an own sheet "Shakshuka planen"
with the recipe picture, the line "1 Portion, Werte geschätzt" or "1
Portion, Werte vom letzten Kochen", seven day chips, the meals "Frühstück",
"Mittag", "Abend", "Snack", a value line and buttons such as "Für
Donnerstag planen" (mock 4). That sheet goes.
Given: today is Wednesday 2026-12-23, 18:30; the recipe page of
"Shakshuka".
When: I tap "Planen" on the photo of the page (R10; changed 2026-12-26:
it stood in a separate top bar), or "Planen" in the long press
menu of its row or card (P4, B34).
Then: the sheet of the eat page opens, as inventory K31: the title "Für
welche Tage?", the name "Shakshuka", the grid "Nächste 14 Tage" with today
and the next 13 days (K32, K42, K43), and the confirm button fixed at the
bottom; no day is picked.
And: the sheet also offers the meals "Frühstück", "Mittagessen",
"Abendessen", "Snack"; exactly one is picked, the one that fits the time of
day (here "Abendessen"); I can pick another one.
| Days picked           | Button           | Can be tapped |
| --------------------- | ---------------- | ------------- |
| none                  | "Tage wählen"    | no            |
| today                 | "1 Tag planen"   | yes           |
| Thursday and Saturday | "2 Tage planen"  | yes           |
| all 14                | "14 Tage planen" | yes           |
And: the sheet shows no recipe picture, no kcal or macros, and no line
"1 Portion, …".
When: I close the sheet by the X, a tap beside it, back, or dragging it
down.
Then: nothing is planned, and the recipe page or the Kochbuch stays as it
was (K31).
And: on the eat page the sheet looks exactly as before, without a meal
choice (inventory K31).
Phone only: the sheet in light and dark and at text size 2.0.

### P2 – Each picked day gets one plan of one portion with the recipe's values
Source: proposal 2026-12-23 ("mehrere Tage wählbar, je eine Portion. Der
Plan nimmt die Werte, die das Rezept zeigt"); coordinator 2026-12-23 ("a
plan takes the values of the version selected at that moment"); hard rule
(no Vorrat item by name before cooking).
Changed 2026-12-24: the sheet is the eat page's (P1); the meaning stays.
Given: the sheet of P1; I pick Thursday and Saturday and "Abendessen".
When: I tap "2 Tage planen".
Then: Thursday and Saturday each have one plan "Shakshuka", 1 Portion, in
Abendessen; no other day gets one.
| Recipe at planning time                                     | Values of each plan                 |
| ----------------------------------------------------------- | ----------------------------------- |
| never cooked, estimate 324 kcal                             | 324 kcal, estimated (diary RP1)     |
| cooked, last cooking of the original 351 kcal               | 351 kcal, not estimated; linked at once when its meal has a free portion (diary RP11) |
| version "Scharf" selected, never cooked, its estimate 380   | 380 kcal, estimated; the plan keeps "Scharf" |
| version "Scharf" selected, cooked, 410 kcal                 | 410 kcal; the plan keeps "Scharf"   |
| never cooked, the Vorrat holds foods named like every line  | 324 kcal, the estimate              |
| "Wie letztes Mal" shown, its last cooking was of "Scharf", 410 kcal | 410 kcal, the last cooking's values; the plan keeps "Scharf" (proposal 2026-12-26, user may object) |
| "Wie letztes Mal" shown, its last cooking was of the Original, 351 kcal | 351 kcal, the last cooking's values; the plan keeps no version (proposal 2026-12-26, user may object) |
And: every plan keeps all values the recipe shows (kcal, fat, carbs,
protein, and the others), empty ones stay empty (LK3); changed 2026-12-24:
empty fat, carbs or protein count as 0 in the plan (LK3).
And (changed 2026-12-26; LK3; inventory K152, diary AM8): a value the last
cooking keeps as a minimum stays a minimum on every plan, with "mind.":
"Linsensuppe" cooked with Ballaststoffe "mind. 6 g" per portion gives each
plan Ballaststoffe "mind. 6 g", on its row's table and when it is eaten as
planned, the same as the meal's own diary entry. A never cooked recipe's
estimate has no minimums.
And: the sheet closes, and one message names the recipe and the days, with
"Rückgängig" (as inventory K40; e.g. "Shakshuka für 2 Tage geplant");
"Rückgängig" removes both plans. For a single day the message follows K40
too: "Shakshuka für heute geplant", or the date.
And: planning takes no stock and no portions (inventory K37); a plan linked
at once (diary RP11) takes its portion only when it is ticked off.

### P3 – A recipe without values cannot be planned yet
Source: proposal 2026-12-23, user may object (a plan without values would
count as 0 kcal, LK3).
Given: "Pandan-Kuchen" has no estimate and was never cooked (B40).
When: I look at the recipe page.
Then: "Planen" on the photo (R10) stays in its place but cannot be tapped.
And: on a long press on its Kochbuch row or card (P4, B34), "Planen" cannot
be chosen either (decided by the session 2026-12-24, user may object).
And: the sheet of P1 does not open for it.
When: its estimate arrives.
Then: "Planen" works, on the page and on the long press.
And: a recipe whose shown values (last cooking or estimate) have no kcal
counts as without values here (proposal 2026-12-24, user may object; LK3).

### P4 – Every way to plan a recipe follows P2
Source: proposal 2026-12-23, user may object (one rule for every recipe
plan; the long press planned before with the day picker and made a reminder
without kcal for lines without a Vorrat item).
| Way the recipe plan comes to exist                       | Values and portion                    |
| -------------------------------------------------------- | ------------------------------------- |
| "Planen" on the recipe page (P1)                         | P2                                    |
| long press on its Kochbuch row, "Planen"                 | opens the same sheet (P1), then P2    |
| long press on its card in "Zuletzt gekocht" or "Favoriten", "Planen" | opens the same sheet (P1), then P2 |
| "Nochmal planen" or "Auch planen für…" on a recipe plan  | a copy of that plan, same values      |
| copying a meal time with a recipe plan to other days     | a copy of that plan, same values      |
Must not: a recipe plan without kcal because a line has no Vorrat item; a
plan whose values come from Vorrat items found by name.
Not changed by this package: planning a Vorlage by long press stays as today.
Changed 2026-12-27: before, planning was followed by an offer to put missing
ingredients on the shopping list (named after the planned Fassung, proposal
2026-12-26); that offer goes (P5).

### P5 – After planning a recipe or Vorlage, no question about missing ingredients
Source: User 2026-12-27 (phone test of #1043, on the window "1 Zutat fehlt.
Auf die Einkaufsliste setzen?" after "Planen": "das wollen wir nicht. mach
es das raus. es wird einfach der schätzwert zum planen genommen und dann
ersetzt wenn zutaten geändert werden."); hard rule (no Vorrat item by name
before cooking).
Given: the Vorrat holds none of the ingredients of "Shakshuka" (never
cooked, ≈ 324 kcal), and none of those of the Vorlage "Müsli-Schale".
| I plan …                                                        | Afterwards                                  |
| --------------------------------------------------------------- | ------------------------------------------- |
| "Shakshuka" by "Planen" on its recipe page (P1), for Thursday    | only the message "Shakshuka für … geplant" with "Rückgängig" (P2) |
| "Shakshuka" by a long press on its Kochbuch row, "Planen" (P4)   | the same                                    |
| "Shakshuka" by a long press on its card in "Zuletzt gekocht" or "Favoriten" (P4) | the same                    |
| "Shakshuka" for 2 days, Fassung "Scharf" selected               | the same, one message for both days          |
| "Müsli-Schale" by "Planen" on its page (R8)                     | the same, with its name                      |
| "Müsli-Schale" by a long press (one day, P4: as today)          | only the message of today's long press, with "Rückgängig"; its text stays as today |
Then: no window, dialog or sheet about missing ingredients comes, e.g. no
"1 Zutat fehlt. Auf die Einkaufsliste setzen?"; nothing is put on the
shopping list; the shopping list is the same as before planning.
And: nothing covers or closes the message; "Rückgängig" in it can be tapped
and removes every plan just made (P2).
And: the plan's values are the ones of P2 (the estimate for a never cooked
recipe); no ingredient is compared by name with the Vorrat when I plan.
Not part of this criterion (open: #1132): a new estimate when ingredients
of a plan not yet cooked change, and the reminder of the day before.

## Texte dieses Pakets (#1043)

### B49 – New texts speak as "wir" and never say that rough is enough
(Renumbered 2026-12-26 from B22.)
Source: hard rules (app voice "wir", not "yamt"; no text says rough entries
are enough, user rules recorded in the product decisions).
Given: every new text of this package: the sort labels (B42), the heart
"Favorit" (B45), the switch buttons and the empty lines of the row (B26,
B31), the heading "Alle Rezepte" (B38), the meal choice and message of the
plan sheet (P1, P2), the photo card (FF1, diary RF1), the
error in the photo card (FF3), the planned rows (diary RP1, RP2), and the
texts of kitchen_utensils U15–U20.
Then: where the app speaks of itself, it says "wir" ("Wir löschen …"),
never "yamt".
And: no text says or hints that rough or approximate values are good
enough, e.g. no "ungefähr reicht", "Schätzung genügt", "muss nicht genau
sein". "Werte geschätzt" and "Geschätzt, noch nicht gekocht" only state that
the values are an estimate.

## Reihenfolge der Nährwerte (#1043)

### R12 (Look) – "Nährwerte je Zutat" lists fat before carbs before protein
Source: User 2026-12-23 macro order.
Given: the recipe page, "Nährwerte je Zutat" opened.
Then: the columns after "kcal" read "F", "KH", "E" from left to right
(English "F", "C", "P"), and each ingredient's fat, carbs and protein stand
under their own letter.
Note 2026-12-28: holds only while R16 keeps "Nährwerte je Zutat".
Retired 2026-12-28: "Nährwerte je Zutat" is gone from the recipe page (R16,
user 2026-12-28 "ja"); the order F, KH, E now stands in each ingredient row
(core widgets ZR1).

## Look findings of the phone test "Kochen und Fertig" (#1028, 2026-12-24)

Source of this section: the phone test "Kochen und Fertig" of 2026-12-24,
findings passed on by the orchestrator. How each is solved: proposal
2026-12-24, user may object.

### B11 (Look) – A paste that did not work does not show a green check
B11 (Look): After "Liste einfügen" with no text in the clipboard, the message "In der Zwischenablage ist kein Text." shows as a notice (the "i" symbol), not as done (the check). "Der Text ist zu lang. Füg nur das Rezept ein." shows as a failure (the warning symbol), not as done. The texts stay. Source: phone test "Kochen und Fertig" 2026-12-24, finding passed on by the orchestrator (a green check on the empty clipboard); proposal 2026-12-24, user may object.

### B12 (Look) – A line of two or more lines of text keeps clear of the dividing lines
B12 (Look): On the pages of a new recipe and of editing a recipe, a typed ingredient or step that runs over two or more lines has clear space above and below to the dividing lines, at normal and at large text. A line of one line of text is as high as before. The number of a step stays level with the first line of its text. Source: phone test "Kochen und Fertig" 2026-12-24, finding passed on by the orchestrator (long text sticks to the lines); proposal 2026-12-24, user may object.

### B13 (Look) – A measure in words is bold like an amount
B13 (Look): On the recipe page and in the recipe idea, a line without a number as amount that starts with a measure shows the measure in bold like "500 g": "1 Prise" of "1 Prise Salz", "etwas" of "etwas Öl". The text stays the same word for word; a line without a measure ("Salz") has nothing bold. A swapped line and a struck "Wie letztes Mal" line look as before. Source: phone test "Kochen und Fertig" 2026-12-24, finding passed on by the orchestrator ("500 g" bold, "1 Prise" not); proposal 2026-12-24, user may object.
Changed 2026-12-25 (phone test 2026-12-25: "1 Prise(n) Zucker" was not bold, "1 Prise Salz" was): a measure the app already knows counts also with the endings the source writes, "(n)" and "/n": "1 Prise(n)" of "1 Prise(n) Zucker" and "1,5 Stange/n" of "1,5 Stange/n Lauch" are bold as a whole; the text stays word for word. No word is added to a list for this; the endings work for every measure the app knows. Proposal 2026-12-25, user may object.
Changed 2026-12-28 (R18, core widgets ZR1): amount and measure stand at the right end of the row, the food at the left; "1 Prise", "etwas" and "1,5 Stange/n" stand there as a whole. Word for word as before.

### B14 (Look) – At a large text the state of a line stands under its food
B14 (Look): While a cooking runs, at a large text the state word of a line ("bereit", "offen", "im Einkauf", "weggelassen", "nicht gewogen" (was "zählt nicht mit" until 2026-12-25), "… da · … im Einkauf") stands under the food, at its left edge and above "statt …" and "Im Rezept …", so the row neither runs off a screen 320 wide nor breaks a word (F21). At the normal text size it stays beside the food, except where the amount would then stand alone above its food: when amount and food fit on one line of the row only without the state word, the state goes under the food at every text size, as at a large text ("600 ml Gemüsebrühe", "weggelassen" under it; never "600 ml" alone with "Gemüsebrühe" on the next line). Changed 2026-12-28 (R18, core widgets ZR1): the state stands under the amount at the right end; where food and amount or the state have no room beside each other, amount and state stand under the food, and no word breaks. Changed 2026-12-25: phone test 2026-12-25 ("600 ml" stood alone, "Gemüsebrühe" below, because "weggelassen" took the room); proposal 2026-12-25, user may object. Source: finding passed on by the orchestrator, 2026-12-24 (the row ran over the right edge at 320 wide and text scale 2.0); F21; proposal 2026-12-24, user may object.

### B15 (Look) – The headings of the recipe page look alike
B15 (Look): On the recipe page the headings "Portionen", "Zubereitung" and "Nährwerte" have one style: the same size, weight and colour, the one "Portionen" and "Nährwerte" have today; "Zubereitung" is no longer smaller and grey. Light and dark. Source: phone test 2026-12-25 ("Zubereitung" small and grey, "Portionen" and "Nährwerte" white and bigger); proposal 2026-12-25, user may object.

### B16 (Look) – The source on the photo can be read on any photo
B16 (Look): The source on the recipe photo ("chefkoch.de") stays on the photo beside the recipe name, also in the head of R8 (board 6 A only left it out; coordinator 2026-12-25). Name and source can be read on a light, a dark and a busy photo, in light and dark mode, and on a picture that is no dark photo (since #1043 the recipe picture of BI1: an AI picture, the four heaviest ingredients as drawn icons, or the letter, when a recipe has no own photo; changed 2026-12-26, the buttons on the photo: R13): each has a contrast to what stands behind it of at least 4.5 : 1. Source: phone test 2026-12-25 ("chefkoch.de" grey on the photo, hardly readable); the contrast value: proposal 2026-12-25, user may object.

### B17 – No "Planen" in the page head until it can be used
Retired 2026-12-26: #1043 joins the recipe page; "Planen" stands on the
photo and works (R10). What stays of it: no "Planen" that never works (R10,
"Must not").
Before: B17: The page head of the recipe page shows no "Planen" (the pale calendar) while planning from the recipe page does not work; it comes with the package Kochbuch, Planen, Utensilien (#1043), which writes its criteria. No button on the page that can never be tapped. Where "Planen" then stands: R10 (user 2026-12-25). Source: phone test 2026-12-25 (the pale calendar does nothing); coordinator 2026-12-25; proposal 2026-12-25, user may object. Note: the boundaries above still name "Planen" as part of the head that package 3 owns.

## Look findings of the phone test on the recipe page and the editor (#1028, 2026-12-25)

Source of this section: the phone test of 2026-12-25, findings passed on by
the orchestrator. How each is solved: proposal 2026-12-25, user may object.

### B18 (Look) – Energy numbers carry the thousands separator
B18 (Look): On the recipe page and in the menu "Fassung", every energy number is written in the locale's format, also an estimate with "≈": "≈ 1.189 kcal", not "≈ 1189 kcal". The same holds on a recipe card of the Kochbuch and in the recipe idea. Source: phone test 2026-12-25 ("1189 kcal" in the strip and "≈ 1039 kcal" in the menu beside "1.024 kcal"); the card and the recipe idea: coordinator 2026-12-25, user may object.

### B19 (Look) – The values in the strip can be read
B19 (Look): In the light and the dark design, the numbers and letters of the strip of values (R3) each have a contrast of at least 4.5 : 1 to the strip. The macro colours stay the app's. The strip is a dark surface in both designs; on a dark page it stands a step lighter than the page. Source: phone test 2026-12-25 (the yellow and pink numbers are hard to read on the light strip); the contrast value and the dark surface: proposal 2026-12-25, user may object.

### B20 (Look) – The menu "⋯" of the recipe page has icons
B20 (Look): In the menu "⋯" of the recipe page (R8), "Bearbeiten" carries the pencil and "Entfernen" the trash, the icons of these actions in the app's other menus. While "Entfernen" is off, its icon looks off too. Source: phone test 2026-12-25 (the user wants icons in menus).

### B21 (Look) – The plus of an add field looks active only with text
B21 (Look): On the pages of a new recipe and of editing a recipe, the "+" of the field for a new ingredient or step looks active (the accent with a dark plus) while the field holds text, and inactive (grey) while it is empty. A tap on it does what it did before. Source: phone test 2026-12-25 (the "+" is grey on green and looks locked, even with text).

### B22 (Look) – A new row is in view
B22 (Look): On the pages of a new recipe and of editing a recipe, the ingredient or step I just added stands in the visible part of the page, above the keyboard and the button at the bottom. Where the list stands below the field and is longer than the page, the field may scroll out of view until I type again. Source: phone test 2026-12-25 (the new row lands below the visible edge); proposal 2026-12-25, user may object.

### B23 (Look) – The field for a new step grows with its text
B23 (Look): The field for a new step (guided page 3, the editor, "Bearbeiten") starts with one line and grows with its text up to four lines. Enter still adds the step. Source: phone test 2026-12-25 (the field has only one line).

## Look findings of the phone test (2026-12-27)

### B51 (Look) – "⋯" has the shape and size of the heart
B51 (Look): On the recipe page the button "⋯" on the photo has the shape and the size of the heart: a rounded square like "Zurück", the heart and "Planen", never a circle. Source: phone test 2026-12-27 ("⋯" sits in a circle, the other buttons in rounded squares).

### B52 (Look) – Light buttons and the portions stepper have a frame
B52 (Look): On the tab Kochbuch the button "Frei kochen" and the switch buttons that are not chosen, and on the recipe page the stepper "− 2 Portionen +", have a fine frame in the rule colour, as the recipe cards and the version button have, so they stand out on a light page; in the dark design too. The chosen switch button stays filled, without a frame. Source: phone test 2026-12-27 (white on the light page, hard to see); User 2026-12-23 (light fields need frames).

## kcal am Bild im Kochbuch (#1021, 2026-12-28)

Sources: **Indikator 2026-12-26** and **Stellen 2026-12-26** as named in
`lib/core/widgets/CRITERIA.md`, section "Two roles of the bar" (note
`side-session-notes/local_1944b9ec-9af2-4ff2-83a8-86f1f94a1ba3/kcal-am-bild.md`
and its update `kcal-am-bild/abgleich-2026-12-28.md`): place 23 (a recipe in
the list: "Leiste: pro Portion", "Geschätzt: „≈“ in der Leiste"). Place 25
(Vorlagen) was decided without a bar for small tiles that no longer exist;
since #1043 a Vorlage is a row or card with the bar of B25, and the update
of 2026-12-28 gives it the comparison bar as place 23. Place 26 no longer
exists. Places 24, 27 and 30 stay without a bar. Places 28 and 29 (the
ingredient rows) are not covered here (changed 2026-12-28: they are R14 to
R19). **Proposal 2026-12-28** = this
criteria run; the user may object.

### B53 – Rows and cards show the comparison bar "pro Portion"
Changed 2026-12-29 (core widgets L16, phone test): the bar is grey and shows only
the kcal, as high as in B25; the picture gives up no room. The screen reader
reads "351 kcal pro Portion", "ungefähr 324 kcal pro Portion", once per row or card.
Source: Stellen 2026-12-26, place 23; abgleich 2026-12-28 for the Vorlagen
(proposal 2026-12-28, user may object); B25; core widgets L8, L10, L12, L15.
The bar of B25, in every row of "Alle Rezepte" and every card of the row
(B27: "Zuletzt gekocht", "Favoriten", "Vorlagen"), is the comparison bar:
line 1 the kcal of one portion, line 2 "pro Portion". Which kcal and when
"≈" stands are B39, B40 and ZS4.
| Recipe or Vorlage                              | Bar                                  |
| ---------------------------------------------- | ------------------------------------ |
| never cooked, estimate 324 kcal                | "≈ 324 kcal" over "pro Portion"      |
| cooked, last cooking 351 kcal, every line weighed or taken | "351 kcal" over "pro Portion" |
| cooked, last cooking 351 kcal, a line "nicht gewogen" (ZS4) | "≈ 351 kcal" over "pro Portion" |
| version "Scharf" cooked last with 410 kcal     | "410 kcal" over "pro Portion"        |
| last cooking 3480 kcal per portion             | "3.480 kcal" over "pro Portion", whole |
| a Vorlage with 412 kcal per portion            | "412 kcal" over "pro Portion"        |
| no kcal known (B40), a Vorlage without kcal    | no bar; "kcal offen" stays in the line under the name (B40) |
And: the piece keeps the outer size of B25 (row: 68 wide at least, 44 +
20; card: 100 wide at least, 82 + 24); the bar takes two lines and the
picture gives up the room (core widgets L10).
Must not: a row or card with the amount bar; "pro Portion" outside the bar.
Phone only: how the grey bar looks over the recipe photos, light and dark.

### B54 – Places in the Kochbuch without a kcal bar
Source: Stellen 2026-12-26, places 24, 27, 30; abgleich 2026-12-28 (place
26 gone).
Must not:
- a kcal bar on the cards "Läuft" and on open meals (the meal is not done,
  its kcal are not fixed);
- a kcal bar on the large picture at the top of the recipe page (its values
  stand right below it, R3);
- a kcal bar on the photo button or on the picture of a Rezeptidee (its
  "≈ 420 kcal" stands below it);
- a kcal bar on the sheet "Für welche Tage?" (it has no picture).

## kcal und Makros je Zutat aus der Schätzung (#1021, 2026-12-28)

What the recipe estimate gives per ingredient line, and how the recipe page
counts it. The rows of the ingredients themselves are not covered here (the
user is still deciding the shared ingredient view). Sources:

- **User 2026-12-27** = the user's decision after the phone test of
  2026-12-27 (memory `backlog-1028-recipe-view-leftovers.md`, "Kcal and
  macros per ingredient"): the AI gives kcal and macros for each
  ingredient; leaving out or swapping one changes only its part. The phone
  test showed "≈ 1.189 kcal" on the recipe page with three lines left out,
  the whole recipe's estimate.
- **Schätzung je Zutat 2026-12-28** = the session note
  `side-session-notes/local_1944b9ec-9af2-4ff2-83a8-86f1f94a1ba3/zutaten-schaetzung/README.md`
  and its draft of the AI's instructions: every line gets kcal, fat, carbs
  and protein of the whole line for the whole recipe; the app adds the
  lines and divides by the portions, as for a Rezeptidee; old recipes are
  estimated once more when their page is opened; until then, or when it
  fails, the old number stays; after a cooking with "Nicht wiegen" the
  Kochbuch lacks "≈". Not a user decision: proposal 2026-12-28, user may
  object, where no other source is named.
- **Proposal 2026-12-28** = this criteria run; the user may object.

Example values (whole recipe, Original for 4 portions, the example recipe
"Hack-Spitzkohl-Pfanne mit Reis" of the section "Fassungen"; the values are
test data):
| Line                | kcal | Fett | Kohlenhydrate | Eiweiß |
| ------------------- | ---- | ---- | ------------- | ------ |
| 500 g Rinderhack    | 1250 | 100  | 0             | 86     |
| 800 g Spitzkohl     | 200  | 2    | 32            | 12     |
| 200 g Möhren        | 80   | 1    | 16            | 2      |
| 1 Zwiebel           | 28   | 0    | 5             | 1      |
| 2 Knoblauchzehen    | 8    | 0    | 2             | 0      |
| 240 g Reis (roh)    | 840  | 2    | 186           | 17     |
| 10 g Öl             | 90   | 10   | 0             | 0      |
| 2 TL Paprikapulver  | 18   | 1    | 2             | 1      |
| 1 TL Kümmel         | 10   | 0    | 1             | 1      |
| sum                 | 2524 | 116  | 244           | 120    |
Per portion (sum / 4): 631 kcal, F 29, KH 61, E 30. These are the values of
a new estimate with line values; R3's "≈ 675 kcal" is the same recipe's
older estimate without them (ZS3).

### ZS1 – The estimate gives kcal, F, KH, E for every line; a portion is their sum divided by the portions
Source: User 2026-12-27; Schätzung je Zutat 2026-12-28 (the sum and the
division); LK2 (rounded only for showing).
Every new estimate of a recipe or a Fassung (when Z3 and Z7 ask for one,
and the new estimate of ZS3) has for every ingredient line its kcal, fat,
carbs and protein, for the whole line of the whole recipe. The values of
one portion are the sum of the lines divided by the recipe's portions,
rounded once, for showing only.
| Lines (whole recipe)                           | Portions | One portion on the page (R3)      |
| ---------------------------------------------- | -------- | --------------------------------- |
| the example above                              | 4        | "≈ 631 kcal" F 29 KH 61 E 30      |
| the same lines, the recipe saved for 1 portion | 1        | "≈ 2.524 kcal" F 116 KH 244 E 120 |
| 333, 333 and 334 kcal                          | 3        | "≈ 333 kcal"                      |
| "Für die Soße:" (no food) answered with 0 in every value, the rest as the example | 4 | as the example: the 0 counts as a value |
| only "500 ml Wasser" and "1 TL Salz", 0 in every value | 2 | "≈ 0 kcal" F 0 KH 0 E 0 (a known 0) |
And: the table of R4 agrees with the strip, as R4 says.
And: this changes the premise of Z7 and F17 ("only the estimate of a
Rezeptidee has values per line"): every new estimate has them; the rows of
Z7 and F17 "typed by hand" now hold only for an estimate made before this
change, until ZS3 replaces it.
Must not: a portion's values taken from anywhere but the sum of its lines.

### ZS2 – While cooking, leaving out or swapping a line changes only that line's part
Source: User 2026-12-27; R3 (while a cooking runs: the chosen Vorrat items
where the cook chose one, the estimate for the other lines; "≈" while any
part is estimated); kochmodus P43 ("Nicht wiegen" counts the estimated
food; an unknown value is never 0); F16 (portions in this cooking); the
added line without a value: proposal 2026-12-28 following P43 and R3, user
may object.
Given: a cooking of the example recipe runs for 4 portions with the
Original, whose estimate has the line values above.
Then the strip of R3 and its note show (Vorrat values per 100 g as named):
| In this cooking                                                                 | Strip                          | Note                                           |
| ------------------------------------------------------------------------------- | ------------------------------ | ---------------------------------------------- |
| nothing answered yet, 9 lines open                                              | "≈ 631 kcal" F 29 KH 61 E 30   | "pro Portion · dieses Kochen, noch 9 offen"    |
| Kümmel, Paprikapulver and Zwiebel weggelassen; 6 lines open                      | "≈ 617 kcal" F 29 KH 59 E 29   | "pro Portion · dieses Kochen, noch 6 offen"    |
| Spitzkohl swapped for my Vorrat food "Chinakohl" (12 kcal, F 0,25, KH 1,5, E 1), 800 g; 8 lines open | "≈ 605 kcal" F 29 KH 56 E 29 | "pro Portion · dieses Kochen, noch 8 offen" |
| Paprikapulver "Nicht wiegen", its estimated food came: 6 g Paprikapulver with 22 kcal, F 1, KH 2, E 1; 8 lines open | "≈ 632 kcal" F 29 KH 61 E 30 | "pro Portion · dieses Kochen, noch 8 offen" |
| Paprikapulver "Nicht wiegen", its estimated food not there yet (offline, on its way, failed) | as kochmodus P43: the line counts nothing, never 0, and "≈" stays; the other lines keep their parts | as P43 |
| portions 4 → 6 with "Für dieses Kochen übernehmen" (F16), nothing else changed   | "≈ 631 kcal" F 29 KH 61 E 30   | "pro Portion · dieses Kochen, noch 9 offen"    |
| portions 6, Zwiebel weggelassen                                                 | "≈ 624 kcal" F 29 KH 60 E 30   | "pro Portion · dieses Kochen, noch 8 offen"    |
| "50 g Sahne" added (F16), still open, nothing else answered                      | "≈ 631 kcal" F 29 KH 61 E 30: the new line has no value and counts nothing | "pro Portion · dieses Kochen, noch 10 offen" |
| then the cook takes 50 g of the Vorrat food "Sahne" (288 kcal, F 30, KH 2, E 2) for it | "≈ 667 kcal" F 33 KH 61 E 30 | "pro Portion · dieses Kochen, noch 9 offen"  |
And: a line answered with a Vorrat food whose label lacks kcal, fat, carbs
or protein counts its part of the estimate, with "≈" (2026-12-29, user may
object; review finding).
And: a line answered with a Vorrat food counts that food for its amount; an
open line counts its part of the estimate; a weggelassen line counts
nothing; the app never chooses a Vorrat food for a line (hard rule).
And: the table of R4 shows the same values ("≈" before each estimated
value, as R4 says).
And: a cooking that started from an estimate without line values (made
before this change, ZS3 not yet done) shows that estimate as today, until
the new estimate is there; then the values follow this criterion.
Must not: the whole recipe's estimate ("≈ 631 kcal") while a line is left
out or swapped (the bug of the phone test 2026-12-27: "≈ 1.189 kcal" with
three lines left out); 0 for a line whose value is not known.

### ZS3 – An old recipe is estimated once more when its page is opened
Source: Schätzung je Zutat 2026-12-28 (once, when the page is opened, not
all recipes at app start; the old number stays until the answer is there,
and when it fails); F17 (at most one try per start of the app); R5 (the page
does not jump); proposal 2026-12-28, user may object, for which Fassung is
asked and for the silence on failure.
Given: "Hack-Spitzkohl-Pfanne mit Reis" was estimated before this change:
its Original's estimate has only the portion values "≈ 675 kcal" F 29 KH
62 E 41 (R3), no line values; never cooked.
| Situation                                                       | Strip of the recipe page                    | Asked?                                   |
| --------------------------------------------------------------- | ------------------------------------------- | ---------------------------------------- |
| the app starts, the Kochbuch shows, the page is not opened      | (the Kochbuch row: "≈ 675 kcal" over "pro Portion") | no                               |
| I open the page                                                 | "≈ 675 kcal" F 29 KH 62 E 41 at once; no "Nährwerte werden geschätzt …" | yes, once, for the shown Fassung |
| the answer comes while the page is open                         | "≈ 631 kcal" F 29 KH 61 E 30; nothing below moves (R5) | –                             |
| no connection, or the answer fails or is not used (ZS5)         | "≈ 675 kcal" F 29 KH 62 E 41 stays; no message | not again before the next start of the app (F17) |
| I open the page again in the same app start after a failure     | the old values                              | no                                       |
| I open it after the next app start                              | the old values until the answer             | yes, once                                |
| I choose another Fassung whose estimate has no line values      | its old values until the answer             | yes, once for that Fassung               |
| the Fassung shown was cooked (its last cooking shows, F7)       | the last cooking's values, unchanged        | yes, once, so that its next cooking counts per line |
| an estimate that has line values already                        | as it is                                    | no                                       |
| a recipe without any estimate                                   | as F17 and Z4 say today                     | as today                                 |
And: once the new estimate is there, the Kochbuch row shows it too (B39).
Must not: "0 kcal", an empty strip or "Nährwerte werden geschätzt …" while
the old number is known; all recipes of the Kochbuch asked at the start of
the app.

### ZS4 – After a cooking with a "nicht gewogen" line its values show "≈"
Source: R3 ("≈" before the kcal whenever any part of the values is
estimated); kochmodus P43 ("Nicht wiegen" counts the estimated food, "≈");
Schätzung je Zutat 2026-12-28 (the Kochbuch lacks "≈" after such a
cooking); proposal 2026-12-28, user may object, for the rows no source
names. It corrects LK1, LK4, F7, F14, B39, R4 and kochmodus P37, which said
a cooked recipe never shows "≈".
Given: "Shakshuka", with among its lines "1 TL Salz", cooked to "Fertig"
on 22 December, 351 kcal per portion (B39).
| Cooking that ended with "Fertig"                                         | Recipe page, strip and note                             | Kochbuch row and card    |
| ------------------------------------------------------------------------ | ------------------------------------------------------- | ------------------------ |
| the Original, every line weighed, taken or weggelassen                   | "351 kcal", "pro Portion · zuletzt gekocht am 22. Dez." | "351 kcal" over "pro Portion" |
| the Original, "1 TL Salz" "Nicht wiegen", its estimate came              | "≈ 351 kcal", "pro Portion · zuletzt gekocht am 22. Dez." | "≈ 351 kcal" over "pro Portion" |
| the same, the estimate of "1 TL Salz" never came (its value unknown)     | "≈ 351 kcal", the note as above                         | "≈ 351 kcal" over "pro Portion" |
| "1 TL Salz" "Nicht wiegen", then weighed 2 g in a step (P43: no "≈")     | "351 kcal", no "≈"                                      | "351 kcal" over "pro Portion" |
| "Wie letztes Mal" cooked with a line "Nicht wiegen"                      | "Wie letztes Mal": "≈ 351 kcal"                         | "≈ 351 kcal"             |
| "Frei kochen" with "Ins Kochbuch", a line "Nicht wiegen"                 | the new recipe's Original: "≈ …"                        | "≈ …"                    |
| "Als Fassung merken" (F14) or "Merken" (kochmodus P37) after that cooking | the new Fassung starts with that cooking's values, "≈"  | as the Fassung cooked last |
| the next cooking of the same Fassung, no line "Nicht wiegen"             | its values, no "≈"                                      | no "≈"                   |
| the meal of that cooking discarded afterwards (LK8)                      | the values stay, with "≈"                               | with "≈"                 |
| the cooking ended in app version 3.11.1 (no record, LK1)                 | as before that cooking                                  | as before                |
| the record cannot be read (LK7)                                          | the estimate, "≈", as never cooked                      | as never cooked          |
And: the table of R4 carries "≈" before the values of such a cooking, as on
top.
And: the plans of the diary that show such a cooking's values (linked to
its meal, or the last cooking of RP3) carry "≈" too, as diary RP13 says
(Session 2026-12-28, user may object: estimated values carry "≈").
| Cooking that ended with "Fertig"                              | My Thursday plan of "Shakshuka" in the diary         |
| ------------------------------------------------------------- | ---------------------------------------------------- |
| "1 TL Salz" "Nicht wiegen", 4 portions into the Vorrat        | linked: "≈ 351 kcal", "Gekocht, im Vorrat"           |
| every line weighed, taken or weggelassen                      | linked: "351 kcal", "Gekocht, im Vorrat"             |
Must not: such a cooking's values without "≈" on the recipe page, in the
Kochbuch or in a plan of the diary.

### ZS5 – An answer that is cut, has another number of lines, or lacks a value is not used
Source: Schätzung je Zutat 2026-12-28 (a cut answer is thrown away; one
entry per line, same order and same count); proposal 2026-12-28, user may
object, for another number of lines and a missing value; F17 for a new
recipe; ZS3 for an old one.
| Answer for a recipe of 9 lines                              | Used? | Afterwards                                     |
| ----------------------------------------------------------- | ----- | ---------------------------------------------- |
| 9 lines, each with kcal, fat, carbs, protein                 | yes   | the values of ZS1                              |
| 9 lines, one of them 0 in every value (a heading)            | yes   | the 0 counts as a value                        |
| 8 lines                                                      | no    | see below                                      |
| 10 lines                                                     | no    | see below                                      |
| 9 lines, one without fat                                     | no    | see below                                      |
| cut off before its end                                       | no    | see below                                      |
| "unclear" (the lines are no food)                            | no    | as today                                       |
| empty, or no JSON                                           | no    | see below                                      |
| no answer after 60 seconds, or the call fails               | no    | see below                                      |
"See below": a new recipe or a Fassung whose estimate was asked shows
"Wir konnten die Nährwerte noch nicht schätzen." (F17); an old recipe
keeps its old number (ZS3). Nothing reads 0.
And: the recipe stays saved with its name, lines and portions, its rows
stand without bar and macros, and the page can be used as before.
Must not: a part of an answer used; a missing value counted as 0.

## Die gemeinsame Zutatenzeile im Kochbuch (#1021, 2026-12-28)

Sources as named in `lib/core/widgets/CRITERIA.md`, section "Eine
Zutatenzeile für alle Seiten" (**Zutatenansicht 2026-12-28**, **Pfeil
2026-12-28**, **Session 2026-12-28**, **Proposal 2026-12-28**), and
**Stellen 2026-12-26** (place 28: a line with an assigned food, the amount
bar for its amount; place 29: a line without one, the amount bar from the
AI estimate with "≈", none without an AI value, the same on the edit page;
user: "bei 29 wenn die ki schon aufgelöst hat mit ungefähren werten
versehen mit tilde"). The row itself is core widgets ZR1 to ZR8; these
criteria say what each page of the Kochbuch puts in it. Example: the recipe
"Hack-Spitzkohl-Pfanne mit Reis" with the line values of the section above.

### R14 – The rows of the recipe page are the shared row with the values of their line
Source: Zutatenansicht 2026-12-28 (board A, columns "Rezept" and "Rezept
beim Kochen"); Stellen 2026-12-26, places 28 and 29; ZS1, ZS2; R1 (states,
second lines, pictures); R2 (arrow and taps, unchanged); the rows after a
cooking ended (F7): proposal 2026-12-28, user may object.
Given: the recipe page of the example, Original for 4 portions, its
estimate with line values.
Then: every ingredient row is the shared row (core widgets ZR1): its
picture as R1 says with the amount bar, the food left, the amount right,
F KH E of the line under the food. The values are the line's part of the
estimate for the amount the row shows; while a cooking runs, the line's
part of this cooking (kochmodus *Values of a row*, ZS2).
| State                                                     | Row                                   | Bar            | F KH E               | Under the amount | Arrow |
| --------------------------------------------------------- | ------------------------------------- | -------------- | -------------------- | ---------------- | ----- |
| no cooking runs                                           | "Rinderhack" … "500 g"                | "≈ 1.250 kcal" | F 100 · KH 0 · E 86  | none             | no (R2) |
| no cooking runs                                           | "Paprikapulver" … "2 TL"              | "≈ 18 kcal"    | F 1 · KH 2 · E 1     | none             | no    |
| a cooking runs for 6 portions (F16), the line open        | "Rinderhack" … "750 g"                | "≈ 1.875 kcal" | F 150 · KH 0 · E 129 | "offen"          | yes   |
| the last cooking of this Fassung shows its values (F7)    | as "no cooking runs": the estimate per line | "≈ 1.250 kcal" | F 100 · KH 0 · E 86 | none        | no    |
| a cooking runs, the line open                             | "Rinderhack" … "500 g"                | "≈ 1.250 kcal" | F 100 · KH 0 · E 86  | "offen"          | yes   |
| a cooking runs, Spitzkohl swapped to Vorrat "Chinakohl"   | "Chinakohl" … "800 g", "statt Spitzkohl" | "96 kcal"   | F 2 · KH 12 · E 8    | "bereit"         | yes   |
| a cooking runs, the line "Kaufen"                         | "Spitzkohl" … "800 g"                 | "≈ 200 kcal"   | F 2 · KH 32 · E 12   | "im Einkauf"     | yes   |
| a cooking runs, Kümmel "Weglassen"                        | struck through (ZR5)                  | none           | none                 | "weggelassen"    | yes   |
| a cooking runs, Paprikapulver "Nicht wiegen", food came   | "Paprikapulver" … "≈ 6 g"             | "≈ 22 kcal"    | F 1 · KH 2 · E 1     | "nicht gewogen"  | yes   |
And: what a tap does stays as R2 says.
And: the list's head reads "Zutaten" with "für 4 Portionen" at its right
(board A: "für 2 Portionen" for a recipe of 2), so the kcal of a row read
as the whole line for these portions; while a cooking runs for 6, "für 6
Portionen".
And, after a cooking ended (row "the last cooking"): the strip of R3 shows
that cooking's values while the rows show the estimate per line, so the
rows need not add up to the strip (proposal 2026-12-28, user may object).
Must not: a row value that is not the line's part (e.g. one portion's
share); "≈" on a row with a food the cook chose and exact values.

### R15 – A recipe without values per line shows its rows without bar and macros
Source: Stellen 2026-12-26 (no bar without an AI value); ZS3 (the old
estimate is asked again when the page opens); core widgets ZR4.
Given: the example estimated before this change (only "≈ 675 kcal" for one
portion, no line values, R3, ZS3).
| Situation                                       | Rows                                                          |
| ----------------------------------------------- | ------------------------------------------------------------- |
| I open the page, the new estimate not there yet | every row without bar and without F KH E; picture, food, amount as ZR4 |
| the answer of ZS3 comes while the page is open  | every row gets its bar and F KH E (R14); nothing below moves (R5) |
| the answer fails (ZS3, ZS5)                     | the rows stay without bar and macros                           |
| no estimate at all (F17: "Wir konnten die Nährwerte noch nicht schätzen.") | without bar and macros               |
| the estimate of a just saved Fassung runs (R5)  | without bar and macros until it comes                         |
| a cooking runs, one line answered with a Vorrat food, the others open | that line with its food's exact values; the others without |
Must not: a row's value made up from the portion's value (675 split by
line); "0 kcal" on a row.

### R16 – "Nährwerte je Zutat" is gone from the recipe page
Source: User 2026-12-28 ("ja" to: the folded row "Nährwerte je Zutat" with
its table on the recipe page goes, because every ingredient row now shows
kcal, F, KH, E, R14). R12 retires with it. The full nutrition table "Nährwerte"
below the steps (R4) is a different table and stays.
Given: each recipe page below.
| Recipe page                                                                 | Ingredient rows                         |
| --------------------------------------------------------------------------- | --------------------------------------- |
| "Hack-Spitzkohl-Pfanne mit Reis", estimate with line values, no cooking runs | each with its bar and F KH E (R14)      |
| a recipe saved from a Rezeptidee ("Im Kochbuch speichern")                  | each with its bar and F KH E (R14)      |
| the same recipe while a cooking of it runs                                  | each with this cooking's values (R14)   |
| an old recipe without line values (R15)                                     | without bar and macros                  |
| a recipe whose estimate failed (F17)                                        | without bar and macros                  |
Then: in none of them is there a row "Nährwerte je Zutat", folded or open,
nor a table with one row of values per ingredient.
And: the table "Nährwerte" below the steps stays as R4 says.
Must not: the row "Nährwerte je Zutat" or a table of values per ingredient
anywhere on the recipe page.

### R17 – The Rezeptidee shows its ingredients as shared rows with "≈"
Source: Zutatenansicht 2026-12-28 (board "Weitere", column "Rezeptidee der
KI": "für 2 Portionen", "Spaghetti" "200 g" "≈ 706 kcal", "Blattspinat"
"200 g" "≈ 46 kcal", "Parmesan" "30 g" "≈ 119 kcal"; note "Heute ohne
Bilder"); ZS source line ("as for a Rezeptidee": the idea has values per
line); R7; I1 (pictures); the tap that opens nothing: proposal 2026-12-28,
following today, user may object.
Given: the Rezeptidee window shows an idea for 2 portions with the lines
"200 g Spaghetti", "200 g Blattspinat", "30 g Parmesan".
Then: each line is the shared row (core widgets ZR1): its drawn icon, else
its letter (I1), with the amount bar of its estimated values with "≈", the
food left, the amount right, F KH E below.
| Line              | Bar           | Line 1                    |
| ----------------- | ------------- | ------------------------- |
| 200 g Spaghetti   | "≈ 706 kcal"  | "Spaghetti" … "200 g"     |
| 200 g Blattspinat | "≈ 46 kcal"   | "Blattspinat" … "200 g"   |
| 30 g Parmesan     | "≈ 119 kcal"  | "Parmesan" … "30 g"       |
| a line the idea gives no value for | none (ZR4) | its food … its amount |
And: no row has an arrow; a tap on a row opens nothing.
And: R7 holds: no check, "da" or "fehlt".
Must not: a row without a picture.

### R18 – The edit page shows the shared row with its own buttons
Source: Stellen 2026-12-26, place 29 ("the same when editing the
recipe"); Zutatenansicht 2026-12-28 ("auf allen Seiten mit Zutaten"; board
"Weitere": an amount that opens a field is underlined); Session 2026-12-28
(an underlined amount needs no arrow); E1; Z7 for the values after a
change; where the buttons stand: proposal 2026-12-28, user may object.
Given: the edit page of E1 for the example.
Then: every line is the shared row (core widgets ZR1): its picture (I1)
with the amount bar of the line's estimated values with "≈", the food left,
the amount right and underlined, F KH E below; the buttons "Austauschen"
and "Entfernen" of E1 stay in the row. A tap on the amount opens what the
amount button opens today. No arrow.
| On this page                                              | Bar and F KH E                                     |
| --------------------------------------------------------- | -------------------------------------------------- |
| "500 g Rinderhack", unchanged                             | "≈ 1.250 kcal", F 100 · KH 0 · E 86                |
| its amount changed to 250 g, not saved yet                | the values Z7 would give on saving: "≈ 625 kcal", F 50 · KH 0 · E 43 |
| "800 g Spitzkohl" swapped for "Chinakohl", not saved yet   | none until saved and estimated (Z7 asks the AI)    |
| a line added, not saved yet                               | none until saved and estimated                     |
| the Fassung's estimate has no line values (ZS3)           | none (R15)                                         |
Must not: an arrow; the amount before the food.
Phone only: whether name, amount and two buttons fit on a 320 wide phone
at text size 2.0 (ZR7 holds).

### R19 – The "Gekocht" page shows the meal's ingredients as shared rows
Source: Zutatenansicht 2026-12-28 (board "Weitere", column "Kombiniert (in
den Vorrat legen)": "Linsen-Dal" "500 g" "490 kcal", "Basmatireis" "100 g"
"350 kcal"; note "Heute einfache Zeilen ohne Bild"); inventory K134 (the
pictures and values of a meal's ingredient); what a tap does: as today.
Given: the "Gekocht" page (G1) of a meal from "Linsen-Dal" 500 g (98 kcal,
F 3,2, KH 11,8, E 5,2 per 100 g) and "Basmatireis" 100 g (350 kcal, F 1,
KH 78, E 7 per 100 g).
Then: under its name each ingredient is the shared row (core widgets ZR1):
its picture (photo, else drawn icon, else letter, as inventory K133), the
amount bar of what the meal holds of it, the food left, the amount right,
F KH E below.
| Ingredient          | Bar          | Line 1                     | F KH E                |
| ------------------- | ------------ | -------------------------- | --------------------- |
| Linsen-Dal 500 g    | "490 kcal"   | "Linsen-Dal" … "500 g"     | F 16 · KH 59 · E 26   |
| Basmatireis 100 g   | "350 kcal"   | "Basmatireis" … "100 g"    | F 1 · KH 78 · E 7     |
| an ingredient without kcal | none (ZR4) | its food … its amount  | its known values      |
And: the open rows with "Füllen", folding the list and what a tap does stay
as today. No arrow.
Must not: a line of text without a picture; kcal right of the amount.

Changed criteria of this section: R1, R12, the note of B53 and B54 on
places 28 and 29 (dated notes there).
