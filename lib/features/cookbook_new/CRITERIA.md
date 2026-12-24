# Kochbuch – acceptance criteria

Criteria for the Kochbuch page, adding a recipe by typing, editing a saved
recipe, the recipe page, and the AI assignment of symbols and steps to a
recipe's lines. Written 2026-12-04 for the round "Rezeptseite weiterbauen"
(idea collector #323). The rest of the Kochbuch has no criteria yet.

Sources:
- "decision <date>" means a user decision recorded in the sandbox decision
  notes and in the #323 comment of that date.
- "mock <name>" means an artboard of the canvas "Rezeptseite Sandkasten":
  K-C, K-FAB, E-C, E-D1, E-D2, E-D3, E-E, R-B (its mock note), R-BC.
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
And: the split uses no list of words; only the comma, the semicolon, and
digits on both sides of a comma decide it (hard rule).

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
visible fields, like "Selbst tippen E"; only a new recipe is guided);
mock E-E.
Given: the saved recipe "Nudelsalat" for 2 portions with the lines "200 g
Nudeln" and "1 Dose Mais" and the step "Nudeln kochen".
When: I tap "Bearbeiten" on its recipe page.
Then: one page opens; it shows no "1 von 3" and no "Weiter" button.
And: on this one page stand, from top to bottom: "Wie heißt dein Gericht?"
with a name field holding "Nudelsalat" and a button "Foto"; "Für wie viele
Portionen?" with a stepper at 2; "Was kommt rein?" with the lines "200 g
Nudeln" and "1 Dose Mais", each with "Entfernen", and an ingredient field
with the hint "Nächste Zutat, z. B. 1 Zwiebel" and "Zutat hinzufügen";
"Wie machst du es?" with "wenn du magst", the step "Nudeln kochen", and a
step field with "Schritt hinzufügen".
And: at the bottom stand "Scannen", "Einfügen", and "Rezept speichern".

### E2 – The fields are fields without a tap first
Source: decision 2026-11-25 (today the fields are so hidden that one does
not see them as fields); decision 2026-12-04 (visible fields).
Given: the edit page of E1.
When: the page shows, before I tap anything.
Then: the name field, the ingredient field, and the step field are text
fields I can type into.
Phone only: that a user sees at a glance that these are fields.

### E3 – Comma and semicolon split lines on the edit page too
Source: user decision 2026-12-04 (Lücke 4: comma and semicolon split a typed
line on the edit page too, as for a new recipe).
Given: the edit page of E1.
When: I type a line into the ingredient field and add it with "Zutat
hinzufügen" or Enter.
Then: it splits into lines exactly as the table of T7 says, e.g. "1
Zwiebel, 2 Tomaten; 0,5 l Milch" becomes "1 Zwiebel", "2 Tomaten", "0,5 l
Milch".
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
Gemüsebrühe", "2 Zwiebeln", for which the AI gave each line a symbol (Z1),
and the Vorrat in each state below.
When: I open its recipe page.
Then: each row shows a symbol, the amount in bold, and the food.
| Vorrat and line "1 kg Kartoffeln"                                  | Row shows                                                     |
| ------------------------------------------------------------------ | ------------------------------------------------------------- |
| holds "Kartoffeln", not chosen for the line                        | symbol; no photo; no "da"; no check                           |
| holds no potatoes                                                  | symbol; no "fehlt"                                            |
| empty                                                              | symbol; no "fehlt"                                            |
| a cook run of this recipe is running, and in "Vorbereiten" I chose a Vorrat item with a product photo for the line ("Hab ich") | the item's product photo instead of the symbol, and "Aus deinem Vorrat gewählt" |
| a cook run is running, and the line is not answered yet in "Vorbereiten" although the Vorrat holds "Kartoffeln" | symbol; no photo; no "da" |
And: no row without an own assignment shows "da" or "fehlt" in any of these
states.
Outside this round (not a criterion): the state texts of lines already
answered in a running cook run, and the status card, stay as they are.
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

### R7 – The Rezeptidee window shows no check by name
Source: user decision 2026-12-04 (Lücke 5: the check in the Rezeptidee
window, shown when the Vorrat holds a food of the same name, goes, like
"Alles da" on the cards); hard rule.
Given: the Vorrat holds "Nudeln" and "Mais".
When: the Rezeptidee window shows an idea with the lines "200 g Nudeln" and
"1 Dose Mais".
Then: no ingredient row shows a check, "da", or "fehlt".

### R2 – A row tap opens "Vorbereiten" at that ingredient
Source: user decision 2026-12-04 (correction: a tap on an ingredient of the
recipe page opens "Vorbereiten" ("Hast du das da?") directly at this
ingredient); decision 2026-10-27 (the recipe page only suggests, never
assigns); hard rule.
Given: the recipe page of "Kartoffelsuppe", with no item chosen for any
line.
When: I tap the row "1 l Gemüsebrühe".
Then: "Vorbereiten" opens, and the card "Hast du das da?" asks for "1 l
Gemüsebrühe", not for the first line of the recipe.
And: the tap itself chooses no Vorrat item for any line.
When: in "Hast du das da?" I answer "Hab ich" and choose a Vorrat item with
a product photo, and go back to the recipe page.
Then: the row "1 l Gemüsebrühe" shows that item's product photo and "Aus
deinem Vorrat gewählt" (R1).

### R3 – Nutrition stands only in the hero, with its macros
Source: decision 2026-12-04 (nutrition only at the top in the picture);
mock R-BC; hard rule (wherever kcal shows, protein, carbs and fat show too).
Given: the recipe "Kartoffelsuppe" with an estimate of 340 kcal, 7 g
protein, 44 g carbs, and 14 g fat per portion.
When: I open its recipe page.
Then: the hero under the name reads "≈ 340 kcal pro Portion · geschätzt".
And: under it stand "7 g" "Eiweiß", "44 g" "Kohlenhydrate", "14 g" "Fett".
And: outside the hero, no kcal value shows on the page while "Nährwerte im
Detail" is closed.
And: the three macro numbers show in the app's fixed protein, carbs, and fat
colours, on the numbers only.

### R4 – The full table is closed under "Nährwerte im Detail"
Source: decision 2026-12-04 (the full table collapsed as the row "Nährwerte
im Detail"); mock R-BC.
Given: the recipe page of a recipe with an estimate.
When: the page opens.
Then: between the ingredients and "Zubereitung" stands the closed row
"Nährwerte im Detail"; the nutrition table is not shown.
When: I tap "Nährwerte im Detail".
Then: the full nutrition table shows.

### R5 – The page below the ingredients does not jump when the estimate arrives
Source: decision 2026-12-04 (R-BC: nutrition only in the hero, the full
table collapsed as "Nährwerte im Detail"); mock R-BC.
Given: a recipe with steps that I just saved, whose estimate is still being
made.
When: the recipe page shows its first frame.
Then: the closed row "Nährwerte im Detail" already stands between the
ingredients and "Zubereitung".
When: the estimate arrives while the page is open.
Then: the heading "Zubereitung" and the steps stay where they were on the
screen.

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
| Bearbeiten, then "Rezept speichern"                                    | at saving, only as Z7 says                    |
| Frei kochen, "Ins Kochbuch" on                                         | when the recipe is saved                      |
| "Gekocht" page, "Ins Kochbuch" on                                      | when the recipe is saved                      |
| "Neue Vorlage", saved                                                  | at saving                                     |
Source for the last three rows: user decision 2026-12-04 (Lücke 2: all
recipes get symbols and the step assignment at saving).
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

### Z3 – The AI is asked once per recipe
Source: decision 2026-12-04 (each recipe gets a marker whether the
assignment is there).
Given: a recipe that already has its symbols and step assignment.
When: I open its recipe page, prepare it, cook it, or open the app again.
Then: the AI is not asked again for this recipe.
Changed 2026-12-22 (#967, see the section note): "its symbols and" is
struck; the Given is a recipe that has its step assignment.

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
| Bearbeiten, lines changed     | saving              | yes          | yes          |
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

### Z7 – After an edit the AI assigns anew only when lines or steps changed
Source: user decision 2026-12-04 (answer to criteria question 3).
Given: a saved recipe with its symbols and step assignment.
When: I change it on the edit page and tap "Rezept speichern".
Then:
| What I changed                          | AI asked anew |
| --------------------------------------- | ------------- |
| only the name                           | no            |
| only the portions                       | no            |
| only the photo                          | no            |
| nothing                                 | no            |
| one line's text ("1 Zwiebel" → "2 Zwiebeln") | yes      |
| a line added or removed                 | yes           |
| a step's text                           | yes           |
| a step added or removed                 | yes           |
| the name and one line                   | yes           |
And: when the AI is asked anew, the recipe shows the new symbols and step
assignment afterwards; when not, it keeps the ones it had.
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
| the trash on the recipe page of "Linsensuppe"          | "Linsensuppe entfernen?"  | "Entfernen"  | "Wir löschen das Rezept aus dem Kochbuch."  | "Behalten"  |

Then, on the question:
| What I do on the question    | Long press way                                                   | Recipe page way                                                                 |
| ---------------------------- | ---------------------------------------------------------------- | ------------------------------------------------------------------------------- |
| tap "Entfernen"              | it leaves the Kochbuch; "Linsensuppe entfernt" with "Rückgängig", as today | the page closes, it leaves the Kochbuch; "Linsensuppe entfernt" with "Rückgängig" on the Kochbuch, as today |
| tap "Behalten", the scrim, or back | nothing changes; the Kochbuch shows it as before            | nothing changes; the recipe page stays open                                      |
And: "Rückgängig" brings it back as today; the snackbar does not change
(diary RA3).
And: while the recipe is being cooked, the trash stays off, as today.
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
