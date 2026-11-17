# Shopping list – acceptance criteria

Feature: the shopping list rebuild, issue #968 (bundles #299, #943, #967).

Sources used in this file:

- Issue #968 (text as of 2026-11-17).
- Mocks: canvas https://claude.ai/artifact/EbndCUDjUvss5TsNgMH1FS, cited by
  board number (1, 2, 3, 4, 5, 6, 4a, 4d, 7a, 7c, 7d, 8a, 8b, 8c, 9b, 9d). Where
  two mocks show the same screen differently, the later one counts (9b over 7a
  over 4a over 1; 5 over 2) unless a user decision says otherwise.
- User decisions with their dates, as recorded in the #968 roadmap memory or
  passed on by the orchestrator.
- The criteria note of 2026-11-16, corrected with the user
  (`blind-test-criteria-968.md`), cited as "criteria note 2026-11-16 (Kn)",
  only where it does not conflict with a user decision.

Not sources: the building session's own choices, the slice plan's verdict, the
code, and the tests. Behaviors that only those decide are not written here;
they are open questions, marked "Not decided:".

How texts are checked: a test compares the words of a text, not its case. The
mocks draw headings in capitals by styling; that is look, not text.

## The list

### K1 – A tap on a tile ticks it off
Source: issue #968 (decision 1, Baustein 1); mocks 4a, 7a, 9b; user decision 2026-11-14 (mock 9b).
Given: the list shows an open entry "Bananen" with quantity 6.
When: I tap its tile.
Then: the entry leaves its place among the open entries and stands under the heading "Im Wagen · antippen holt zurück" (mocks 7a, 9b give these exact words).

### K2 – Ticking off keeps the quantity
Source: issue #968 (finding "Die ursprüngliche Menge ist danach weg", Baustein 1); mocks 3, 9b.
Given: an open entry "Bananen" with quantity 6.
When: I tick it off and later take it back.
Then: it still has quantity 6, both under "Im Wagen" and after it is back.

### K3 – A just-ticked tile shows a check mark before it moves
Source: mock 9b; user decision 2026-11-17 (tiles show the shelf icon, K7).
Given: an open entry "Gurke".
When: I tap its tile.
Then: for a short moment the tile shows a check mark in place of its icon, at its old place.
Phone only: how long the moment lasts and how it feels; no source fixes the duration.

### K4 – A chip under "Im Wagen" takes an entry back
Source: mocks 7a, 9b ("Im Wagen · antippen holt zurück").
Given: "Spülmittel" stands under "Im Wagen".
When: I tap its chip.
Then: "Spülmittel" is open again on the list, and the count of ticked entries drops by one.

### K5 – Chip label under "Im Wagen"
Source: mock 9b.
| Ticked entry            | Chip label        |
| ----------------------- | ----------------- |
| Bananen, quantity 6     | 6× Bananen        |
| Hackfleisch gemischt, 1 | Hackfleisch gemischt |

### K6 – Progress instead of key figures
Source: issue #968 (Baustein 1 "Fortschritt statt Kennzahlen"); mocks 7a, 9b.
Given: 21 entries on the list, 3 of them ticked.
When: I open the list.
Then: the head reads "3 von 21 im Wagen", with a progress bar filled to the same share.

### K7 – A tile shows the icon of its shelf, the name, brand and count
Source: user decision 2026-11-17 (a tile without a product image shows the icon of its shelf, not the first letter); user decision 2026-11-14 (tiles as in mock 9b); mock 9b (name, brand, count only above 1).
| Entry                                                              | Tile shows                                                           |
| ------------------------------------------------------------------ | -------------------------------------------------------------------- |
| Bananen, Obst & Gemüse, no brand, quantity 6                       | icon of "Obst & Gemüse", name "Bananen", count 6                     |
| Gurke, Obst & Gemüse, no brand, quantity 1                         | icon of "Obst & Gemüse", name "Gurke", no count                      |
| Frische Bio-Alpenmilch 3,5 %, Kühlregal, Berchtesgadener Land, 2   | icon of "Kühlregal", the name, brand "Berchtesgadener Land", count 2 |
Must not: the first letter of the name in place of the icon.
Not decided: which icon each shelf has.
Wish, not a criterion (user 2026-11-17): product images from the database will later take this place.

### K8 – Hint on how to use the tiles
Source: mock 9b.
Given: I open the list.
Then: a hint reads "Antippen hakt ab · gedrückt halten für Menge und mehr".
Not decided: when, if ever, the hint goes away.

### K9 – Long press opens the details of an entry
Source: user decision 2026-11-14 ("details by long press"); issue #968 (Baustein 5); mock 7c.
Given: an open entry "Milch", brand "Berchtesgadener", shelf "Kühlregal", quantity 2.
When: I press and hold its tile.
Then: a sheet opens with the name "Milch", the brand "Berchtesgadener", the shelf "Kühlregal", the quantity 2 with "−" and "+", the rows "Dauerauftrag", "Favorit" and "Regal", and the actions "Von der Liste nehmen" and "In den Wagen".

### K10 – Changing the quantity in the details
Source: mock 7c; issue #968 (Baustein 5).
Given: the details of "Milch" with quantity 2 are open.
When: I tap "+".
Then: the sheet shows 3, and the tile of "Milch" shows count 3.

### K11 – "In den Wagen" in the details ticks the entry off
Source: mock 7c.
Given: the details of an open entry "Milch" are open.
When: I tap "In den Wagen".
Then: "Milch" stands under "Im Wagen".

### K12 – "Von der Liste nehmen" removes the entry
Source: mock 7c.
Given: the details of an open entry "Eier" are open.
When: I tap "Von der Liste nehmen".
Then: "Eier" is neither among the open entries nor under "Im Wagen".

### K13 – Favorite and standing order in the details
Source: mock 7c; issue #968 (Baustein 5); user decision 2026-11-17 (the favorite sentence is dropped; the mock's exact wording is not a decision).
Given: the details of "Milch" are open; "Milch" has a standing order of 2 pieces every 7 days, next due on 17 November.
Then: the row "Dauerauftrag" shows the amount "2 Stück", the interval "alle 7 Tage" and the next date as day and month "17.11.", and there is a row "Favorit".
Must not: the sentence "Bleibt gespeichert, auch wenn die Liste leer ist".
Not decided: the exact words and layout of the row around these parts (mock 7c: "2 Stück alle 7 Tage · nächster Termin 17.11."): capital letters, a colon, whether a year follows the date.

### K14 – An entry from the plan shows when it is needed
Source: mocks 1, 4 ("Für Mi · Frühstück", "Für Do · Abendessen"); user decision 2026-11-15 (plan and recipe adds carry the plan note).
Given: I put a missing ingredient on the list from a meal planned for Wednesday breakfast.
When: it lands on the list.
Then: its tile shows the note "Für Mi · Frühstück".

## Shelves

### K15 – Open entries stand under shelf headings in shop order
Source: issue #968 (decision 4, Baustein 4); mocks 4, 4a, 7a; user decision 2026-11-17 (shelf order, K17).
Given: open entries "Milch" (Kühlregal), "Bananen" (Obst & Gemüse) and "Brot" (Brot & Backwaren).
When: I open the list sorted "Nach Regal".
Then: the headings read "Obst & Gemüse", "Brot & Backwaren", "Kühlregal" in this order, each above its entries.
A test compares the words of a heading; the capitals in the mocks are look.

### K16 – A shelf without open entries has no heading
Source: mock 7a.
Given: every entry of "Getränke" is ticked.
When: I look at the open entries sorted "Nach Regal".
Then: there is no heading "Getränke".

### K17 – The shelves and their order
Source: user decision 2026-11-17 (the full order below; reason: cold and frozen goods are picked up last; name "Fleisch & Fisch"); mock 6 (the shelves); mock 7d ("Drogerie"); user decision 2026-11-16 ("Drogerie" stays).
Eleven shelves, in this order:
| Place | Shelf            |
| ----- | ---------------- |
| 1     | Obst & Gemüse    |
| 2     | Brot & Backwaren |
| 3     | Trockenware      |
| 4     | Getränke         |
| 5     | Süßes & Snacks   |
| 6     | Fleisch & Fisch  |
| 7     | Kühlregal        |
| 8     | Tiefkühl         |
| 9     | Drogerie         |
| 10    | Haushalt         |
| 11    | Sonstiges        |

### K18 – Unknown product goes to "Sonstiges"
Source: mocks 4, 5 ("Landet unter Sonstiges, Regal später wählbar"), 8c ("kommt unter Sonstiges"). Example name changed 2026-11-17: the mocks use "Tahini", which the catalog knows.
Given: I add free text that is not in the catalog, e.g. "Zaubertrank", and no shelf is remembered for it.
When: it lands on the list.
Then: it stands under "Sonstiges".

### K19 – Choosing a shelf
Source: mock 6 (texts, there for "Tahini"); mock 4 ("Regal zuordnen"); mock 7c (row "Regal"); issue #968 (Baustein 4, 5); user decision 2026-11-17 (the mock's exact wording of the hint is not a decision).
Given: "Zaubertrank" stands under "Sonstiges".
When: I open "Regal" in its details.
Then: a picker asks "Wo steht Zaubertrank?", lists the shelves of K17 and shows a hint that names "Zaubertrank" and says that the choice holds from now on for every "Zaubertrank" entry in the household.
Not decided: the exact sentence of the hint (mock 6: "Die Wahl gilt ab jetzt für jeden Tahini-Eintrag in deinem Haushalt.").

### K20 – A chosen shelf moves the tile
Source: mock 6; issue #968 (Baustein 4 "Regal zuordnen").
Given: the picker for "Zaubertrank" is open.
When: I pick "Trockenware" and confirm with "Für Zaubertrank merken".
Then: "Zaubertrank" stands under "Trockenware".

### K21 – A chosen shelf is remembered for the name in the household
Source: mock 6; issue #968 ("eigene Wahl wird pro Artikelname im Haushalt gemerkt").
Given: I picked "Trockenware" for "Zaubertrank" and the entry is gone from the list.
When: anyone in the household adds "Zaubertrank" again.
Then: it lands under "Trockenware", not under "Sonstiges".
Phone only: that a second household member gets the same shelf needs a second account.

## Adding

### K22 – The add sheet stays open
Source: issue #968 (finding "schließt nach jedem Artikel", Baustein 3); mock 2.
Given: the add sheet is open.
When: I add "Bananen" and then "Skyr".
Then: the sheet is still open, both stand as chips under "Gerade hinzugefügt", and both are on the list.

### K23 – A chip under "Gerade hinzugefügt" takes the add back
Source: mock 2 (chip label "Bananen, 6, rückgängig").
Given: I just added "Bananen" with quantity 6 in the open sheet.
When: I tap its chip under "Gerade hinzugefügt".
Then: "Bananen" is no longer on the list.

### K24 – "Fertig" closes the add sheet
Source: mock 2.
Given: the add sheet is open.
When: I tap "Fertig".
Then: the sheet closes and the list shows what I added.

### K25 – A leading number becomes the quantity
Source: mock 2 ("2 mi", "Menge erkannt: 2×", "+ 2×"); mock 5 (add button of a hit drawn as a plus icon); mock 1 (field hint "z. B. „2 Milch“"); mock 5 ("ban"); criteria note 2026-11-16 (K6: a tap on a hit adds it with quantity 2).
| Typed                          | Expected                                                         |
| ------------------------------ | ---------------------------------------------------------------- |
| 2 mi                           | line "Menge erkannt: 2×"; the add button of each hit shows "2×"; search term "mi" |
| 2 mi, then I tap the hit "Milch" | "Milch" is on the list with quantity 2                         |
| 2 Milch                        | adds "Milch" with quantity 2                                     |
| ban                            | no recognized quantity; search term "ban"                        |
Fixed: the quantity "2×" on each hit's add button. Not fixed: whether the plus before it is the character "+" (mock 2: "+ 2×") or an icon (mock 5).
Not decided: other forms ("2x Milch", "Milch 2", "0 Milch").

### K26 – Hits come from favorites, receipts, the Vorrat and the catalog
Source: issue #968 (Baustein 3: "Treffern aus Favoriten, Belegen, Vorrat, Katalog"); mocks 2, 5; user decision 2026-11-17 ("Favorit" and "Im Vorrat aufgebraucht" as in mock 2; the mock's line layout is not a decision).
| Hit kind              | Example from the mocks          | Line under the name contains        |
| --------------------- | ------------------------------- | ----------------------------------- |
| Favorite              | Milch, Berchtesgadener          | "Berchtesgadener" and "Favorit"     |
| Bought before         | Mineralwasser, Gerolsteiner     | "Gerolsteiner" and "4× gekauft"     |
| Used up in the Vorrat | Miso-Paste                      | "Im Vorrat aufgebraucht"            |
| Catalog               | Bananen                         | its shelf, e.g. "Obst & Gemüse"     |
Not decided: whether the shelf or other parts stand in the same line before these words, and what separates them (mocks 2, 5: "Berchtesgadener · Favorit").

### K27 – How hits match and in which order they stand
Source: user decision 2026-11-15 (phone test of "2 mi": catalog hit should lead; the free-text row belongs last); user decision 2026-11-17 (word starts only for one or two typed letters, inside-word hits from three letters on, word-start hits first; replaces "match word starts only" of 2026-11-15); mocks 2, 5 (free-text row last, catalog hit first); user decision 2026-11-16 (catalog names in plural).
With one or two typed letters, only word starts match. From three typed letters on, a hit inside a word counts too, and word-start hits stand before inside-word hits.
| Typed | Expected                                                                                   |
| ----- | ------------------------------------------------------------------------------------------ |
| mi    | "Milch", "Mineralwasser", "Miso-Paste" match (the word starts with "mi")                   |
| mi    | "Yunmi" does not match ("mi" only inside the word, two letters)                            |
| an    | "Bananen" does not match ("an" only inside the word, two letters)                          |
| ana   | "Bananen" matches ("ana" inside the word, three letters)                                   |
| ana   | "Ananas" (word start) stands above "Bananen" (inside the word)                             |
| mi    | the catalog hit "Milch" stands before branded products such as "Nesquick" or "Kit Kat"     |
| mi    | the row that adds "mi" as typed stands last, below all hits                                |
| ban   | the catalog hit "Bananen" stands first                                                     |
Typos are forgiven on top of this (K56).

### K28 – "Mehr aus" chips under a catalog hit
Source: mock 5.
Given: I type "ban" and the first hit is "Bananen" from "Obst & Gemüse".
Then: below the hits, chips under "Mehr aus Obst & Gemüse" offer more items of that shelf, e.g. "Apfel", "Gurke", "Tomaten", "Zitrone".

### K29 – Favorites as chips in the add sheet
Source: mock 2 (section "Favoriten").
Given: "Kaffee" and "Butter" are favorites.
When: I open the add sheet.
Then: a section "Favoriten" shows them as chips, and a tap on a chip adds that item.

### K30 – Free text is added as typed
Source: mocks 2, 5.
Given: I type "ban".
When: I tap the row that takes the text as typed.
Then: an entry "ban" is on the list, under "Sonstiges" unless a shelf is remembered for that name (K18, K21).

## Suggestions

### K31 – Suggestions come from the Vorrat
Source: issue #968 (decision 2: "fast leer, aufgebraucht, oft gekauft"); mocks 4d, 7a.
Given: "Skyr" is used up in the Vorrat and "Butter" is almost empty.
When: I open the list.
Then: both are offered as suggestions, "Skyr" with "Aufgebraucht" and "Butter" with "Fast leer".

### K32 – × sends a suggestion to the end of the queue
Source: user decision 2026-11-14 ("man soll auf x drücken und das Item reiht sich hinten an"; not hidden for N days); issue #968 (decision 2); mocks 4d, 7a ("× stellt hinten an").
Given: the suggestions are, in order, "Skyr", "Haferflocken", "Butter".
When: I tap × on "Skyr".
Then: "Haferflocken" is first, and "Skyr" comes after "Butter"; it is not gone.

### K33 – A tap on a suggestion puts it on the list
Source: mocks 4d, 7a.
Given: "Skyr" is offered as a suggestion.
When: I tap it.
Then: "Skyr" is an open entry on the list with quantity 1 under its shelf, and it is no longer among the suggestions.

## Recipe and plan

### K34 – A recipe line goes on the list with a clean name
Source: user decision 2026-11-15 ("Recipe adds keep the amount in the name („1 mittlere Zwiebel“) → clean name, amount as note"); user decision 2026-11-17 (split of "1 mittlere Zwiebel" and of "200 g Karotten"; the catalog name wins, K58; the count of pieces in the line is the quantity, K59); criteria note 2026-11-16 (K9: "2 Zwiebeln" becomes 2× Zwiebeln).
When I put the missing ingredients of a recipe on the list, and the catalog has "Zwiebeln" and "Karotten":
| Recipe line        | Entry on the list                        |
| ------------------ | ---------------------------------------- |
| 1 mittlere Zwiebel | Zwiebeln, note "1 mittlere", quantity 1× |
| 200 g Karotten     | Karotten, note "200 g", quantity 1×      |
| 2 Zwiebeln         | Zwiebeln, quantity 2×                    |
Two recipes with the same ingredient: K59. The same item already on the list: K58.
Not decided: lines without an amount.

### K35 – Plan and recipe adds carry the plan note
Source: user decision 2026-11-15 (adds from the plan and from the ingredient check get the note "Für Mo · Mittagessen").
Given: a recipe is planned for Monday lunch and an ingredient is missing.
When: I put the missing ingredients on the list.
Then: the entry shows the note "Für Mo · Mittagessen".

## Import

### K36 – Import a list as text
Source: issue #968 (decision 5); mock 8a ("Mit KI auslesen"); criteria note 2026-11-16 (K10).
Given: the page "Liste importieren" is open on "Text einfügen".
When: I paste a list and tap "Mit KI auslesen".
Then: the review page "Erkannte Artikel" opens; nothing is on the list yet.

### K37 – Import a list from a photo
Source: issue #968 (decision 5); mock 8b.
Given: the page "Liste importieren" is open on "Zettel scannen".
When: I take a photo of a handwritten list or pick one from the gallery.
Then: the review page "Erkannte Artikel" opens with what was read; nothing is on the list yet.
Phone only: camera, gallery and reading handwriting.

### K38 – The import page says what is read
Source: mocks 8a, 8b; user decision 2026-11-17 (the app speaks as "wir"; the text-mode sentence; the mock's exact wording around it is not a decision).
Given: the page "Liste importieren" is open.
Then: on "Text einfügen" it says "Wir lesen Artikel, Mengen und Regale heraus"; on "Zettel scannen" it says that after the photo I check what was read.
Fixed: the words "Wir lesen Artikel, Mengen und Regale heraus" in text mode; the meaning of the scan-mode sentence.
Not decided: what stands before or after those words in text mode (mock 8a goes on ", wie beim Rezept."); the exact words of the scan-mode sentence (mock 8b: "Nach dem Foto prüfst du, was sie erkannt hat.", where "sie" is the AI, which the "wir" voice replaces).

### K39 – What the review shows for a pasted list
Source: mocks 8a and 8c; issue #968 ("Mengen mit Einheit („500 g“, „Dose“) landen vorerst als Notiz"); user decision 2026-11-17 (shelf name "Fleisch & Fisch"). Example name changed 2026-11-17: the mocks use "Tahini", which the catalog knows.
| Line in the pasted text | Row on the review page                                  |
| ----------------------- | ------------------------------------------------------- |
| - 2x Paprika (rot)      | Paprika, rot · Obst & Gemüse · 2×                       |
| - 1 Gurke               | Gurke · Obst & Gemüse · 1×                              |
| - 500 g Hackfleisch     | Hackfleisch · Fleisch & Fisch · Notiz: 500 g · 1×       |
| - 1 Dose gehackte Tomaten | Gehackte Tomaten · Trockenware · Notiz: Dose · 1×     |
| - 3 Zwiebeln            | Zwiebeln · Obst & Gemüse · 3×                           |
| - Kreuzkümmel           | Kreuzkümmel · Trockenware · 1×                          |
| - Zaubertrank           | Zaubertrank · "Nicht im Katalog · kommt unter Sonstiges" · 1× |
| Hier ist deine Einkaufsliste für die Woche: | no row; listed under "3 Zeilen überlesen:" |
| **Gemüse**              | no row; listed under "3 Zeilen überlesen:"               |
| Für die Soße:           | no row; listed under "3 Zeilen überlesen:"               |
When I take the rows over, "Zaubertrank" lands under "Sonstiges" (K18).
Phone only: the reading itself is done by the AI; a test can only check how a given result is shown.

### K40 – Something already on the list starts deselected
Source: mock 8c; user decision 2026-11-15 ("+1 dazu" only when ticked).
Given: "Milch" with quantity 2 is open on the list, and the import finds "Milch".
When: the review page shows it.
Then: the row "Milch" is not selected and says "Steht schon auf der Liste (2×)"; "+1 dazu" does not show.
When: I select the row.
Then: "+1 dazu" shows.

### K41 – Only selected rows go on the list
Source: issue #968 (decision 5: "Prüfschritt, bevor etwas auf der Liste landet"); mock 8c ("Abgewähltes wird nicht übernommen", "7 Artikel auf die Liste").
Given: 8 rows found, 7 selected.
When: I tap "7 Artikel auf die Liste".
Then: those 7 are on the list with their quantities and notes, and the deselected one is not added.

### K42 – A name can be changed in the review
Source: mock 8c ("Tippe auf einen Namen, um ihn zu ändern").
Given: the review shows "Paprika, rot".
When: I tap the name and change it to "Paprika".
Then: the entry lands on the list as "Paprika".

## Finishing a shopping trip

### K43 – "Fertig" opens the finish page with the ticked entries
Source: issue #968 (decision 3, Baustein 6); mock 3 (all texts below); mocks 7a, 9b ("Fertig").
Given: "Hackfleisch" 1×, "Brot" 2× and "Spülmittel" 1× are under "Im Wagen", and 6 entries are open.
When: I tap "Fertig".
Then: the page "Einkauf abschließen" shows "3 Artikel erledigt", lists the three with 1×, 2×, 1×, and says "6 Artikel bleiben offen und stehen beim nächsten Einkauf wieder oben."

### K44 – Finishing removes the ticked entries only
Source: issue #968 (decision 3: "Der Abschluss-Screen entfernt Abgehaktes"); mock 3; user decision 2026-11-15 (one button "Einkauf abschließen").
Given: the finish page shows 3 ticked entries and 6 open ones.
When: I tap "Einkauf abschließen".
Then: the 3 ticked entries are gone from the list, and the 6 open ones are still there.

### K45 – No receipt scan at the finish
Source: user decision 2026-11-15 ("nach dem Verlassen des Ladens hat man die App eh geschlossen"; remove the receipt scan; no matching of a later receipt to the trip); issue #968 (decision 3: no product matching in the shopping list).
Given: the finish page is open.
Then: there is one main button, "Einkauf abschließen"; there is no button to scan a receipt and no step to match products; a small hint says that the receipt is imported later in the Vorrat.

### K46 – A ticked favorite stays a favorite
Source: mock 3 ("Brot bleibt Favorit und lässt sich mit einem Tipp wieder auf die Liste setzen").
Given: "Brot" is a favorite and stands under "Im Wagen".
When: I finish the trip.
Then: "Brot" is gone from the list and is still a favorite that one tap puts back on the list.

## Household and private list

### K47 – Switch between "Haushalt", "Privat" and "Beide"
Source: issue #968 (decision 6, Baustein 8); mock 7d.
Given: I share a household with someone else; the household list holds 6 entries and my private list 3.
When: I open the list.
Then: a switch shows "Haushalt · 6", "Privat · 3" and "Beide · 9".

### K48 – What each view shows and says
Source: mock 7d.
| View     | Entries shown             | Line under the switch                                     | Add button               |
| -------- | ------------------------- | --------------------------------------------------------- | ------------------------ |
| Haushalt | household entries only    | Geteilt mit allen in deinem Haushalt.                     | Zum Haushalt hinzufügen  |
| Privat   | my private entries only   | Nur du siehst diese Liste.                                | Privat hinzufügen        |
| Beide    | both, under one set of shelves when sorted "Nach Regal" | Beide Listen zusammen, für einen Gang durch den Laden. | Artikel hinzufügen       |

### K49 – Private entries carry a lock in "Beide"
Source: mock 7d.
Given: "Deo" is on my private list and "Milch" on the household list.
When: I pick "Beide".
Then: the tile of "Deo" shows a lock; the tile of "Milch" does not.

### K50 – A private entry lands only on the private list
Source: issue #968 (decision 6); mock 7d.
Given: the view "Privat" is picked.
When: I add "Proteinriegel" with "Privat hinzufügen".
Then: "Proteinriegel" counts under "Privat" and does not show under "Haushalt".
Phone only: that another household member does not see it needs a second account.

### K51 – Alone in the household there is no switch
Source: user decision 2026-11-15 ("alone in the household (≤1 member) the Haushalt/Privat/Beide bar is gone and everything shows").
Given: I am the only member of my household; I have household and private entries.
When: I open the list.
Then: there is no switch "Haushalt / Privat / Beide", and all my entries show together.

## Quick access

### K52 – App icon shortcut "Einkaufsliste"
Source: user decision 2026-11-14 (quick access: app icon shortcut, pinnable as its own home-screen icon; no own tab, no hidden long press on the Vorrat tab).
Given: yamt is installed.
When: I press and hold the yamt icon and pick "Einkaufsliste".
Then: the app opens on the shopping list.
Must not: an own tab for the list, or a long press on the Vorrat tab that opens it.
Phone only: launcher shortcut and pinning to the home screen.

### K53 – Open count on the cart icon in the Vorrat
Source: user decision 2026-11-14 ("open-count badge on the Vorrat cart icon").
Given: 6 entries are open on the list.
When: I open the Vorrat.
Then: its cart icon shows the badge 6.

## Decisions of 2026-11-17

### K54 – In "Beide" a new item goes to the household list
Source: user decision 2026-11-17; mock 7d (add button "Artikel hinzufügen" in "Beide").
Given: I share a household, and the view "Beide" is picked.
When: I add "Joghurt" with "Artikel hinzufügen".
Then: "Joghurt" counts under "Haushalt", not under "Privat", and its tile in "Beide" shows no lock.

### K55 – A button switches between "Nach Regal" and "A–Z"
Source: user decision 2026-11-17 (the earlier answer is reversed: "ja natürlich behalten"); criteria note 2026-11-16 (K1: the list opens by shelves; K2: A–Z without shelf groups, the switch brings the shelves back).
Given: open entries "Milch" (Kühlregal), "Bananen" (Obst & Gemüse) and "Brot" (Brot & Backwaren); the list shows them "Nach Regal", under shelf headings.
When: I tap the button that switches to "A–Z".
Then: the open entries stand in the order "Bananen", "Brot", "Milch", with no shelf headings.
When: I tap the button again.
Then: the entries stand under their shelf headings again, in the order of K17.
Not decided: whether the button shows the order in use or the one it switches to; whether the choice stays when I open the list again; where names with an umlaut ("Äpfel") stand in "A–Z".

### K56 – Search when adding forgives typos
Source: user decision 2026-11-17 (typos forgiven; one typo per word, typo hits after exact hits, two typos not forgiven; two swapped neighboring letters count as one typo).
One typo per word is forgiven; two typos in a word are not. Hits found through a typo stand after the exact hits (K27), and still above the row that adds the text as typed.
| Catalog has          | Typed          | Expected                                                        |
| -------------------- | -------------- | --------------------------------------------------------------- |
| Bananen              | Banna          | "Bananen" is among the hits                                     |
| Bananen              | Bonone         | "Bananen" is not among the hits (two typos)                     |
| Gehackte Tomaten     | Gehakte Tomatn | "Gehackte Tomaten" is among the hits (one typo in each word)    |
| Salz, Salat          | Salz           | "Salz" stands first; "Salat" (one letter off) stands after it   |
| Milch                | Mlich          | "Milch" is among the hits (two swapped neighboring letters are one typo) |
Not decided: what counts as one typo beyond these examples.

### K57 – The add sheet shows tiles only
Source: user decision 2026-11-17 ("ja, weg damit"; confirmed again 2026-11-17: keep as is).
Given: the add sheet is open.
Then: it shows its items as tiles.
Must not: a switch between "Kacheln" and "Liste", or a list view.

### K58 – A recipe ingredient takes the catalog name and joins the entry on the list
Source: user decision 2026-11-17 (the catalog name wins; an entry from a manual add takes the recipe line in).
When I put the missing ingredients of a recipe that asks for "1 mittlere Zwiebel" on the list, and the catalog has "Zwiebeln":
| On the list before                       | Entry after                                  |
| ---------------------------------------- | -------------------------------------------- |
| nothing                                  | Zwiebeln, note "1 mittlere", quantity 1×     |
| Zwiebeln 2×, added by hand, no note      | Zwiebeln, note "1 mittlere", quantity 3×     |
Must not: an entry "Zwiebel" beside "Zwiebeln", or a second entry "Zwiebeln".

### K59 – Two recipes with the same ingredient add up
Source: user decision 2026-11-17.
Given: the catalog has "Zwiebeln"; one recipe asks for "1 mittlere Zwiebel", another for "2 kleine Zwiebeln".
When: I put the missing ingredients of both recipes on the list.
Then: there is one entry "Zwiebeln" with the note "1 mittlere, 2 kleine" and quantity 3×.
Must not: two entries, or quantity 2× (one per recipe).

## Added 2026-11-17 from the criteria note

### K60 – Without suggestions there is no suggestion strip
Source: mock 7a (the whole strip, title included, shows only while suggestions are queued); criteria note 2026-11-16 (K8: "Ohne Vorschläge fehlt der Streifen"); user decision 2026-11-17 (title "Vorschläge").
Given: nothing in the Vorrat is used up or almost empty, and nothing else is suggested.
When: I open the list.
Then: there is no suggestion strip and no title "Vorschläge".
When suggestions are queued, the strip is titled "Vorschläge".
Must not: the title "Fehlt bald im Vorrat" (mocks 4d, 7a).

### K61 – The app never puts a suggestion on the list by itself
Source: criteria note 2026-11-16 (K8: "Die App wählt nie selbst einen Vorrat-Artikel aus"); user rule of 2026-11-13 (the app never picks a Vorrat item itself).
Given: "Skyr" is used up in the Vorrat and offered as a suggestion.
When: I open the list and do not tap the suggestion.
Then: "Skyr" is not on the list; it stands only among the suggestions.

### K62 – A suggestion from the meal plan keeps its note on the list
Source: criteria note 2026-11-16 (K9: "Für Do · Frühstück"); mocks 1, 4 (plan note on the entry); user decision 2026-11-15 (plan adds carry the plan note).
Given: a meal planned for Thursday breakfast needs "Eier", and "Eier" is offered as a suggestion with "Für Do · Frühstück".
When: I tap the suggestion.
Then: the tile of "Eier" on the list shows the note "Für Do · Frühstück".

### K63 – Tiles sit in three columns
Source: criteria note 2026-11-16 (K1: "3-spaltiges Kachelraster"); mocks 7a, 7c, 9b (three columns on a phone 390 px wide).
Given: six open entries in one shelf, on a phone 390 px wide at the normal text size.
When: I open the list.
Then: the tiles stand three in a row.
Not decided: when the grid has fewer columns (mock 9d shows two on a small phone with large text).
