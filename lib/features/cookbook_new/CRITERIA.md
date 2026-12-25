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
Source: mock K-C; decision 2026-11-25 ("Frei kochen" becomes a tile in the
strip next to "Neue Vorlage", variant C).
Given: I open the tab Kochbuch.
When: the page shows.
Then: the strip under the heading "Ohne Rezept" starts with the tile
"Frei kochen" with the line "Zutaten sagen oder schreiben".
And: the next tile is "Neue Vorlage" with the line "aus dem Vorrat
kombinieren", followed by the saved Vorlagen.

### B2 – The tile "Frei kochen" starts free cooking
Source: decision 2026-11-25; #323 comment 2026-11-25 (free cooking, today
behind the bottom-right button, moves into the Kochbuch page).
Given: the Kochbuch page.
When: I tap the tile "Frei kochen".
Then: free cooking starts, the same cooking without a recipe that the
bottom-right button started before this round.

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
protein, carbs and fat show too). Changed 2026-12-23: replaces "nutrition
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
estimated, and never when all are real.
And: the three macro numbers show in the app's fixed protein, carbs, and fat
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
and no trash on the photo. Once #1043 is on master, the heart (R9) and
"Planen" (R10) stand left of "⋯", in the order heart, "Planen", "⋯"; until
then nothing stands in their place.
Then: under the note stands one row: the version button "Original ▾" at
its left (F3 to F6 hold unchanged) and the stepper "− 4 Portionen +" at
its right; "Portionen" with "Original für 4" no longer stands as its own
part (F1 changes its list of parts so).
| Case                                                     | Head                                                                 |
| -------------------------------------------------------- | -------------------------------------------------------------------- |
| photo, values known                                      | as above                                                             |
| no photo                                                 | the strip stands at the top under the bar, in the place of the photo's bottom, as core widgets L1 shows a piece without a picture; the title above it |
| values still being estimated (R5)                        | the strip holds "Nährwerte werden geschätzt …" at its full height; nothing below moves when the values come |
| no values (F17)                                          | the strip holds F17's text at its full height; never "0 kcal" or "– kcal" (L2) |
| a long version name ("Mit Hähnchenhack und Chinakohl")   | the row wraps: the version button above, the stepper below it at the right; the name is never cut (F21) |
| text scale 1.3 and 2.0, 320 dp wide                      | the strip wraps into two lines (kcal on the first, F, KH, E on the second); no value is cut; a number and its unit never split; the row wraps as above |
| a cooking runs                                           | the version button without "▾", fixed (F5); the stepper shows this cooking's portions without "−" and "+" (F1) |
| a Vorlage                                                | as today for a Vorlage; no version button                            |
And: on this branch the top row has only "Zurück" and "⋯" (B17).
Must not: the values under the title in the old place; a jump of the page
when the values come; a pencil, a trash or a pale calendar on the photo.

### R9 – The heart marks a favorite (open until #1043 is on master)
Source: user 2026-12-25 ("ein favoriticon könnte irgendwo rein", then
"nimm a bei tafel 6": the heart on the photo; its place as redrawn after
"versteck bearbeiten im hamburger menü und schieb planen nach rechts",
R8); the Kochbuch session #1043 builds the favorite (field
`pinned`, board 12 F). Open: not on this branch and not to be tested now;
it holds once #1043 is on master.
The photo of the recipe page shows a heart left of "Planen" (R8). A tap sets
or clears the recipe's favorite; the heart is filled while it is one. It
is the same favorite the Kochbuch shows (#1043), stored once, with no
second field.
Must not: a second favorite field; a heart that does nothing.

### R10 – "Planen" stands on the photo (open until #1043 is on master)
Source: user 2026-12-25 ("der planen knopf fehlt aber", "schieb planen
nach rechts"); board 6 column A, redrawn. Open: built by #1043, not on this
branch, not to be tested now; until then nothing stands in its place
(B17).
On the photo, right of the heart and left of "⋯", stands "Planen": the
calendar icon with the word. What a tap does is #1043's.
Must not: a pale "Planen" that does nothing.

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
"Ohne Rezept" and above the saved recipes.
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
Then: no section "Läuft" shows; the page starts with "Ohne Rezept".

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

### Open questions (2026-12-09, updated 2026-12-16)
Bis zur Antwort bleibt das heutige Verhalten.
1. "Frei kochen" läuft gerade (kein Rezept). Gehört es oben unter "Läuft"? Ja/Nein
2. Nur ein altes offenes Essen, kein Kochlauf: steht "Läuft" trotzdem oben? Ja/Nein
3. Ein abgebrochener Kochlauf: verschwindet er aus "Läuft" wie ein fertiger? Ja/Nein

## Names and dates show whole (look, #323, #1063)

### B7 (Look) – Recipe cards show their whole name
B7 (Look): A recipe card shows the name of the recipe in full, wrapping at word boundaries over as many lines as it needs, with no "…". The macro line under a recipe card or a Vorlage tile ("120 kcal · E 3 · K 12 · F 4") breaks only between its groups ("120 kcal", "E 3", "K 12", "F 4" each stay whole). Source: User 2026-12-17, "A: ganz zeigen" (phone test #323, finding: card names cut, "· K" at the end of a line). Changed 2026-12-19: the Vorlage tiles in the row "Ohne Rezept" no longer show their whole name, see B9 (User 2026-12-19, "Max. 3 Zeilen").

### B8 (Look) – A card in "Läuft" shows its whole name and keeps its date whole
B8 (Look): A card in "Läuft" shows the name of the meal in full, wrapping at word boundaries over as many lines as it needs, with no "…"; the line under the status ("du · seit 24. Nov.") is cut by no "…", and its date never splits across two lines. Source: User 2026-12-17, "A: ganz zeigen" (phone test #323, finding: the Läuft card cuts the recipe name).

### B9 (Look) – A Vorlage tile in "Ohne Rezept" shows at most 3 lines of its name
B9 (Look): In the horizontal row "Ohne Rezept" the name of a Vorlage tile wraps at word boundaries over at most 3 lines; a longer name ends with "…" on the third line, so one long name does not make the whole row tall. Example: "Haferflocken mit Skyr, Blaubeeren, Walnüssen und einem Löffel Honig" shows its first 3 lines and ends with "…". A name that fits in 1 to 3 lines shows whole, with no "…". Only this row: recipe cards in the grid keep the whole name (B7), and the macro line under the tile still breaks only between its groups (B7). Source: User 2026-12-19, "Max. 3 Zeilen" (phone test 2026-12-19: a long Vorlage name made the row very tall).

## Rückfrage vor Datenverlust (Issue: #1091)

Sources: **Decision A** (user, 2026-12-17, „a“): before any deed that takes
away saved data, the app asks with the choice sheet of #1040
(`lib/core/widgets/CRITERIA.md` C1–C5): the question as title, one red row
named after the deed with one sentence of what happens, no „Abbrechen“;
X, scrim and back: nothing happens. The „Rückgängig“ snackbar stays where it
is today, unchanged. **Decision Dialog** (user, 2026-12-19; see the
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
"Müsli-Bowl" under "Ohne Rezept".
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
And: "Rückgängig" brings it back as today; the snackbar does not change
(diary RA3).
And: the recipe's Fassungen, "Wie letztes Mal", and their values go with it,
and "Rückgängig" brings all of them back (F18).
And: while the recipe is being cooked, "Entfernen" in the menu stays off,
as the trash did.
Where it stands on the recipe page: the menu "⋯" of the page head (R8,
changed 2026-12-25). Changed 2026-12-23: the line on the Fassungen.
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

## Kochbuch, Planen, Utensilien (#1043)

Written 2026-12-23 for the package "Kochbuch, Planen, Utensilien". Only the
header button of the Kochbuch page stands here; the page "Utensilien" is in
`lib/features/kitchen_utensils/CRITERIA.md` (U15–U20). Sources:

- **mock 7B** = board 7 "Name und Icon" of the canvas "Kochbuch, Planen und
  Töpfe", variant B "Überall „Utensilien“".
- **User 2026-12-23 (7)** = the user's answer "Utensilien" to grilling
  question 7 of 2026-12-23: the area is called "Utensilien" on the button
  and on the page.
- **Issue #1043** points 1 and 2 (the icon looked like a cabinet; button and
  page did not match).

### B10 – The header button reads "Utensilien" with a pot
Source: mock 7B; User 2026-12-23 (7); issue #1043 (points 1 and 2: the icon
looked like a cabinet; button and page did not match).
Given: the Kochbuch page.
When: I look at the header.
Then: a button reads "Utensilien" with a pot icon; no button reads "Töpfe".
When: I tap it.
Then: the page "Utensilien" opens (kitchen_utensils U15).
Phone only: that the icon reads as a pot, not as a cabinet.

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

### B14 (Look) – At a large text the state of a line stands under its food
B14 (Look): While a cooking runs, at a large text the state word of a line ("bereit", "offen", "im Einkauf", "weggelassen", "nicht gewogen" (was "zählt nicht mit" until 2026-12-25), "… da · … im Einkauf") stands under the food, at its left edge and above "statt …" and "Im Rezept …", so the row neither runs off a screen 320 wide nor breaks a word (F21). At the normal text size it stays beside the food, except where the amount would then stand alone above its food: when amount and food fit on one line of the row only without the state word, the state goes under the food at every text size, as at a large text ("600 ml Gemüsebrühe", "weggelassen" under it; never "600 ml" alone with "Gemüsebrühe" on the next line). Changed 2026-12-25: phone test 2026-12-25 ("600 ml" stood alone, "Gemüsebrühe" below, because "weggelassen" took the room); proposal 2026-12-25, user may object. Source: finding passed on by the orchestrator, 2026-12-24 (the row ran over the right edge at 320 wide and text scale 2.0); F21; proposal 2026-12-24, user may object.

### B15 (Look) – The headings of the recipe page look alike
B15 (Look): On the recipe page the headings "Portionen", "Zubereitung" and "Nährwerte" have one style: the same size, weight and colour, the one "Portionen" and "Nährwerte" have today; "Zubereitung" is no longer smaller and grey. Light and dark. Source: phone test 2026-12-25 ("Zubereitung" small and grey, "Portionen" and "Nährwerte" white and bigger); proposal 2026-12-25, user may object.

### B16 (Look) – The source on the photo can be read on any photo
B16 (Look): The source on the recipe photo ("chefkoch.de") stays on the photo beside the recipe name, also in the head of R8 (board 6 A only left it out; coordinator 2026-12-25). Name and source can be read on a light, a dark and a busy photo, in light and dark mode, and on a picture that is no dark photo (#1043 later shows drawn ingredient icons there when a recipe has no photo): each has a contrast to what stands behind it of at least 4.5 : 1. Source: phone test 2026-12-25 ("chefkoch.de" grey on the photo, hardly readable); the contrast value: proposal 2026-12-25, user may object.

### B17 – No "Planen" in the page head until it can be used
B17: The page head of the recipe page shows no "Planen" (the pale calendar) while planning from the recipe page does not work; it comes with the package Kochbuch, Planen, Utensilien (#1043), which writes its criteria. No button on the page that can never be tapped. Where "Planen" then stands: R10 (user 2026-12-25). Source: phone test 2026-12-25 (the pale calendar does nothing); coordinator 2026-12-25; proposal 2026-12-25, user may object. Note: the boundaries above still name "Planen" as part of the head that package 3 owns.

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
