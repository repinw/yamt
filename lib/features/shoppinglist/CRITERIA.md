# Shopping list – acceptance criteria

Feature: the shopping list rebuild, issue #968 (bundles #299, #943, #967),
then faster adding, issue #943, and favorites at the bottom, issue #997.

Sources used in this file:

- Issue #968 (text as of 2026-11-17).
- Issue #943 (text as of 2026-11-25) and issue #997 (comment of 2026-11-25:
  favorites shown at the bottom).
- User decisions of 2026-11-25 on #943 and #997, as recorded in the
  playground notes `shopping-943-decisions.md`; later lines override earlier
  ones. Lines the note marks as the building session's own reading are not
  sources.
- The live mock of 2026-11-25 (https://claude.ai/artifact/3LKxZB8TEuGf4zg8gKPRc1,
  approved by the user on 2026-11-25), cited as "live mock 2026-11-25". Its
  sample data, its toasts that stand in for missing pages, and its simple name
  matching are not sources.
- The #943 canvas (https://claude.ai/artifact/8Ttf1RpoebSM4n2tfGv31C), boards
  H5 and H6 only, cited as "canvas H5" and "canvas H6". Its other boards are
  rejected or superseded. Where H5 or H6 and the live mock differ, the live
  mock counts; where the 2026-11-25 sources and the #968 boards below differ,
  the 2026-11-25 sources count.
- Mocks: canvas https://claude.ai/artifact/EbndCUDjUvss5TsNgMH1FS, cited by
  board number (1, 2, 3, 4, 5, 6, 4a, 4d, 7a, 7c, 7d, 8a, 8b, 8c, 9b, 9d). Where
  two mocks show the same screen differently, the later one counts (9b over 7a
  over 4a over 1; 5 over 2) unless a user decision says otherwise.
- User decisions with their dates, as recorded in the #968 roadmap memory or
  passed on by the orchestrator.
- Issue #1029 (text as of 2026-12-09) and the user's wish of 2026-11-17 and
  2026-12-05 (#997 comment: „was ist eig aus der idee die bilder der nahrung
  zu nehmen die es bereits gibts?“).
- The criteria note of 2026-11-16, corrected with the user
  (`blind-test-criteria-968.md`), cited as "criteria note 2026-11-16 (Kn)",
  only where it does not conflict with a user decision.
- User decisions of 2026-12-11 on "steht schon auf der Liste", cited as
  "user decision 2026-12-11 (brand)". First answer, to the example „Auf der
  Liste steht 'Milch' ohne Marke, im Vorrat geht 'Milch, Weihenstephan' zur
  Neige. Gilt das überall als 'steht schon auf der Liste'?“: „scheiß auf
  marke also a“. Second answer, replacing option (a): „Milch ist Milch.
  marke ist egal“ (passed on by the orchestrator): the brand never counts,
  only the name, the same on every page.
- Decision of the building session of 2026-12-11 on the orchestrator's
  delegation ("Selbst entschieden"), cited as "building session 2026-12-11
  (merge)": adding a name that is already open on the same list raises that
  entry, whatever the brands (re-decided the same day; the first version,
  "only the same brand", is replaced). Not a user answer; the user may
  object.
- User decision of 2026-12-11, passed on by the orchestrator, cited as
  "user decision 2026-12-11 (stale start)": „Ein veralteter oder leerer
  Build speichert nie.“ (when the list page starts loading again before the
  first load is done, the first load stores nothing).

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
Source: issue #968 (Baustein 1 "Fortschritt statt Kennzahlen"); mocks 7a, 9b; user decision 2026-11-25 (the progress line stays visible in every tab, approved with H5 and H6); canvas H5; live mock 2026-11-25. Changed 2026-11-25.
Given: 21 entries on the list, 3 of them ticked.
When: I open the list, and then each of the tabs "Liste", "Vorschläge" and "Favoriten" (K64).
Then: in each tab the head reads "3 von 21 im Wagen", with a progress bar filled to the same share.

### K7 – A tile shows the icon of its shelf, the name, brand and count
Source: user decision 2026-11-17 (a tile without a product image shows the icon of its shelf, not the first letter); user decision 2026-11-14 (tiles as in mock 9b); mock 9b (name, brand, count only above 1).
| Entry                                                              | Tile shows                                                           |
| ------------------------------------------------------------------ | -------------------------------------------------------------------- |
| Bananen, Obst & Gemüse, no brand, quantity 6                       | icon of "Obst & Gemüse", name "Bananen", count 6                     |
| Gurke, Obst & Gemüse, no brand, quantity 1                         | icon of "Obst & Gemüse", name "Gurke", no count                      |
| Frische Bio-Alpenmilch 3,5 %, Kühlregal, Berchtesgadener Land, 2   | icon of "Kühlregal", the name, brand "Berchtesgadener Land", count 2 |
Must not: the first letter of the name in place of the icon.
Not decided: which icon each shelf has.
Changed 2026-12-09: the icon of the shelf shows only when the tile has no product image (K89, issue #1029).
Changed 2026-12-22 (#967, decisions 2026-12-21 and 2026-12-22; core widgets G1): a tile without a product image no longer shows the icon of its shelf. It shows the drawn icon of its food, else the first letter of its name (the last step of G1, also while no answer has come). The "Must not" above and "which icon each shelf has" no longer hold for the tile; shelves go with #1068. Example rows now: "Bananen" shows the icon the server gave for "Bananen", e.g. `banane`; "Gurke" without an icon shows "G". Source: mock C "Einkauf".

### K8 – Hint on how to use the tiles
Source: mock 9b; user decision 2026-11-25 (canvas comment: „die leiste soll auch angezeigt werden. wenn nichts im wagen ist dann soll da der hilfetext stehen“); canvas H5; live mock 2026-11-25. Changed 2026-11-25: the hint now stands in the progress line while the cart is empty.
Given: 7 entries on the list, none of them ticked.
When: I open the list.
Then: in place of the count of K6 the head reads "Antippen hakt ab · gedrückt halten für Menge und mehr".
When: I tick one entry off.
Then: the hint is gone, and the head reads "1 von 7 im Wagen".

### K9 – Long press opens the details of an entry
Source: user decision 2026-11-14 ("details by long press"); issue #968 (Baustein 5); mock 7c; user decisions 2026-11-25 ("In den Wagen" goes, because a tap on the tile already ticks it off; "Dauerauftrag" and "Regal" stay; a favorite is made with "Als Favorit speichern" in this sheet). Changed 2026-11-25.
Given: an open entry "Milch", brand "Berchtesgadener", shelf "Kühlregal", quantity 2, not a favorite.
When: I press and hold its tile.
Then: a sheet opens with the name "Milch", the brand "Berchtesgadener", the shelf "Kühlregal", the quantity 2 with "−" and "+", the rows "Dauerauftrag" and "Regal", the button "Als Favorit speichern", and the action "Von der Liste nehmen".
Must not: an action "In den Wagen" in this sheet.
How the sheet closes: K72.

### K10 – Changing the quantity in the details
Source: mock 7c; issue #968 (Baustein 5).
Given: the details of "Milch" with quantity 2 are open.
When: I tap "+".
Then: the sheet shows 3, and the tile of "Milch" shows count 3.

### K11 – "In den Wagen" in the details ticks the entry off
Retired 2026-11-25: the user dropped "In den Wagen" from the long-press sheet, because a tap on the tile already ticks it off (K1, K9).

### K12 – "Von der Liste nehmen" removes the entry
Source: mock 7c. Changed 2026-12-17 (Rückfrage vor Datenverlust, K96):
"Von der Liste nehmen" asks first; the entry goes after the row in that
question.
Given: the details of an open entry "Eier" are open.
When: I tap "Von der Liste nehmen", then the row "Von der Liste nehmen" in
the question (K96).
Then: "Eier" is neither among the open entries nor under "Im Wagen".

### K13 – Favorite and standing order in the details
Source: mock 7c; issue #968 (Baustein 5); user decision 2026-11-17 (the favorite sentence is dropped; the mock's exact wording is not a decision); user decisions 2026-11-25 (favorite by "Als Favorit speichern", K73). Changed 2026-11-25: the row "Favorit" became the button of K9 and K73.
Given: the details of "Milch" are open; "Milch" has a standing order of 2 pieces every 7 days, next due on 17 November.
Then: the row "Dauerauftrag" shows the amount "2 Stück", the interval "alle 7 Tage" and the next date as day and month "17.11.", and there is the button "Als Favorit speichern".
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
A product with a brand: K78 (since 2026-12-05).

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

### K22 – The add line stays open after each add
Source: issue #968 (finding "schließt nach jedem Artikel", Baustein 3); mock 2; user decisions 2026-11-25 (no sheet: the button "Artikel hinzufügen" grows into the input line; added items show as "+ Banane" above the line, the input is empty and waits for the next item); canvas H6; live mock 2026-11-25. Changed 2026-11-25: was the add sheet with chips under "Gerade hinzugefügt".
Given: the add line is open (K68).
When: I add "Bananen" and then "Skyr".
Then: the line is still open with an empty input, "+ Bananen" and "+ Skyr" stand above the input, and both are on the list.
Must not: a sheet or dialog opens for adding.

### K23 – A tap on "+ Bananen" above the input takes the add back
Source: mock 2 (chip label "Bananen, 6, rückgängig"); user decision 2026-11-25 (a tap on "+ Bananen" above the input takes the add back, like the chip under "Gerade hinzugefügt" did). Changed 2026-11-25: was a chip under "Gerade hinzugefügt" in the add sheet.
Given: "Bananen" was not on the list, and I just added it in the open add line, so "+ Bananen" stands above the input.
When: I tap "+ Bananen".
Then: "Bananen" is no longer on the list.
Not decided: what the tap does when the add only raised the quantity of an entry that was already on the list (K75); whether "+ Bananen" then leaves the row above the input.

### K24 – × closes the add line
Source: mock 2; user decision 2026-11-25 ("Fertig" stays as it is beside the add line); canvas H6; live mock 2026-11-25 (× at the end of the open line; a tap on the list closes it too). Changed 2026-11-25: "Fertig" no longer closes adding.
Given: the add line is open and I added "Bananen".
When: I tap the × in the line.
Then: the line shrinks back to the button "Artikel hinzufügen", the keyboard closes, the tabs of K64 are back, and "Bananen" is on the list.
The same happens when I tap the list above the open line.
"Fertig" beside the open line still does what K43 says.

### K25 – A leading number becomes the quantity
Source: mock 2 ("2 mi", "Menge erkannt: 2×", "+ 2×"); mock 5 (add button of a hit drawn as a plus icon); mock 1 (field hint "z. B. „2 Milch“"); mock 5 ("ban"); criteria note 2026-11-16 (K6: a tap on a hit adds it with quantity 2); user decision 2026-11-25 (this holds in the add line of K22 too).
| Typed                          | Expected                                                         |
| ------------------------------ | ---------------------------------------------------------------- |
| 2 mi                           | line "Menge erkannt: 2×"; the add button of each hit shows "2×"; search term "mi" |
| 2 mi, then I tap the hit "Milch" | "Milch" is on the list with quantity 2                         |
| 2 Milch                        | adds "Milch" with quantity 2                                     |
| ban                            | no recognized quantity; search term "ban"                        |
Fixed: the quantity "2×" on each hit's add button. Not fixed: whether the plus before it is the character "+" (mock 2: "+ 2×") or an icon (mock 5).
Not decided: other forms ("2x Milch", "Milch 2", "0 Milch").
Not decided: whether a leading number is read in each part before a comma of K69 ("2 Banane, 3 Gurke").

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
Retired 2026-11-25: the user dropped the "Mehr aus …" chips (user decision 2026-11-25: „weg“).

### K29 – With an empty input the add line offers favorites and suggestions
Source: mock 2 (section "Favoriten"); user decisions 2026-11-25 (with an empty input the add line shows favorites and suggestions as rows with a plus, as in the live mock, „lass ruhig so“; the menu never shows an item that is already on the list; an item picked from the menu shows as "+ Gurke" above the input and leaves the menu); live mock 2026-11-25. Changed 2026-11-25: was a section "Favoriten" with chips in the add sheet.
Given: "Gurke" and "Milch" are favorites, "Skyr" is a suggestion; "Milch" is already on the list, "Gurke" and "Skyr" are not.
When: I open the add line and type nothing.
Then: "Gurke" and "Skyr" show as rows, each with a plus; "Milch" does not show.
When: I tap the row "Gurke".
Then: "Gurke" is on the list with quantity 1, "+ Gurke" stands above the input, the row "Gurke" is gone from the menu, and the line stays open.
Must not: chips or tiles in place of rows.
Not decided: the order of favorites and suggestions in the menu; whether hits for a typed text also leave out items already on the list (the decision names the menu of favorites and suggestions).

### K30 – Free text is added as typed
Source: mocks 2, 5.
Given: I type "ban".
When: I tap the row that takes the text as typed.
Then: an entry "ban" is on the list, under "Sonstiges" unless a shelf is remembered for that name (K18, K21).

## Suggestions

### K31 – Suggestions come from the Vorrat
Source: issue #968 (decision 2: "fast leer, aufgebraucht, oft gekauft"); mocks 4d, 7a; user decisions 2026-11-25 and canvas H5 (suggestions in their own tab, the reason under the name).
Given: "Skyr" is used up in the Vorrat and "Butter" is almost empty.
When: I open the tab "Vorschläge" (K64).
Then: both stand there as tiles, "Skyr" with "Aufgebraucht" and "Butter" with "Fast leer".
Changed 2026-11-25: suggestions moved from a strip on the list into the tab "Vorschläge" (user decisions 2026-11-25; canvas H5; live mock 2026-11-25).

### K32 – × sends a suggestion to the end of the queue
Source: user decision 2026-11-14 ("man soll auf x drücken und das Item reiht sich hinten an"; not hidden for N days); issue #968 (decision 2); mocks 4d, 7a ("× stellt hinten an"); user decision 2026-11-25 (the tiles in the tab "Vorschläge" keep the × for now, until pushing suggestions away is looked at later).
Given: the tab "Vorschläge" shows, in order, "Skyr", "Haferflocken", "Butter".
When: I tap × on the tile "Skyr".
Then: "Haferflocken" is first, and "Skyr" comes after "Butter"; it is not gone.

### K33 – A tap on a suggestion puts it on the list
Source: mocks 4d, 7a; user decisions 2026-11-25 (a tap on a tile in "Vorschläge" puts 1 piece on the list at once; the tile leaves the tab); live mock 2026-11-25. Changed 2026-11-25: the suggestion is a tile in the tab "Vorschläge".
Given: "Skyr" is not on the list and stands as a tile in the tab "Vorschläge".
When: I tap it.
Then: "Skyr" is an open entry on the list with quantity 1 under its shelf, the tile is gone from "Vorschläge", and the count on the tab "Vorschläge" drops by one.
Must not: a step to pick the quantity between the tap and the add.
Phone only: the tile flies small into the tab "Liste" (decision 2026-11-25); how that looks.

## Recipe and plan

### K34 – A recipe line goes on the list with a clean name
Source: user decision 2026-11-15 ("Recipe adds keep the amount in the name („1 mittlere Zwiebel“) → clean name, amount as note"); user decision 2026-11-17 (split of "1 mittlere Zwiebel" and of "200 g Karotten"; the catalog name wins, K58; the count of pieces in the line is the quantity, K59); criteria note 2026-11-16 (K9: "2 Zwiebeln" becomes 2× Zwiebeln).
When I put the missing ingredients of a recipe on the list, and the catalog has "Zwiebeln" and "Karotten":
| Recipe line        | Entry on the list                        |
| ------------------ | ---------------------------------------- |
| 1 mittlere Zwiebel | Zwiebeln, note "1 mittlere", quantity 1× |
| 200 g Karotten     | Karotten, note "200 g", quantity 1×      |
| 2 Zwiebeln         | Zwiebeln, quantity 2×                    |
| amount "1 g", name "1 Prise Salz" (shown in the recipe as "1 Prise Salz · 1 g"), the catalog has "Salz" | Salz, note "1 g, 1 Prise", quantity 1× |
| amount "200 g", name "1 Packung Spaghetti", the catalog has "Spaghetti" | Spaghetti, note "200 g, 1 Packung", quantity 1× |
Two recipes with the same ingredient: K59. The same item already on the list: K58.
The pinch row: phone test finding F16 and user decision 2026-12-05 (on "Soll ‚1 Prise Salz' auf der Liste als ‚Salz' mit der Notiz ‚1 Prise' stehen?": „Ja, sauberer Name"). Must not: an amount stays in the name, e.g. an entry "1 Prise Salz".
Not decided: lines without an amount.
A line with two amounts: user decision 2026-12-05 (on the open question of PR #1022: "Die Notiz soll auch das Gewicht zeigen, also beide Mengen"). The note keeps both amounts in the order of the line, joined by a comma. Changed 2026-12-05: before, the note kept only the amount next to the product ("1 Prise") and dropped the weight. Must not: the weight is missing from the note. When the entry is on the list already (K58), the note takes in only the amounts it does not name yet: "1 g, 1 Prise" added twice stays "1 g, 1 Prise".
Not decided: a bare count in front of a second amount ("2 400 g Dosen Tomaten"); the code takes the count as the quantity (2×) and "400 g Dosen" as the note.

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
Taking the row over raises the open entry, whatever its brand (K86, K87).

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

### K57 – The add line shows its items as rows only
Source: user decision 2026-11-17 ("ja, weg damit": no switch between views); user decisions 2026-11-25 (hits and offers in the add line are rows with a plus, not tiles and not chips, as in the live mock, „lass ruhig so“); live mock 2026-11-25; canvas H6. Changed 2026-11-25: was "the add sheet shows tiles only".
Given: the add line is open, once with an empty input and once with "mi" typed.
Then: both times its items show as rows, each with a plus.
Must not: tiles or chips in the add line, or a switch between "Kacheln" and "Liste".

### K58 – A recipe ingredient takes the catalog name and joins the entry on the list
Source: user decision 2026-11-17 (the catalog name wins; an entry from a manual add takes the recipe line in).
When I put the missing ingredients of a recipe that asks for "1 mittlere Zwiebel" on the list, and the catalog has "Zwiebeln":
| On the list before                       | Entry after                                  |
| ---------------------------------------- | -------------------------------------------- |
| nothing                                  | Zwiebeln, note "1 mittlere", quantity 1×     |
| Zwiebeln 2×, added by hand, no note      | Zwiebeln, note "1 mittlere", quantity 3×     |
Must not: an entry "Zwiebel" beside "Zwiebeln", or a second entry "Zwiebeln".
A line without an addition raises the quantity too (user decision 2026-11-25, „Ja, erhöhen“: a line such as "2 Zwiebeln" raises the quantity when the item is already open on the list; before, it was skipped; the same source twice still does not double). When the recipe asks for "2 Zwiebeln":
| On the list before                                          | Entry after                    |
| ----------------------------------------------------------- | ------------------------------ |
| Zwiebeln 2×, open, added by hand, no note                    | Zwiebeln, no note, quantity 4× |
| Zwiebeln 2×, open, put there earlier from this same meal     | Zwiebeln, quantity 2× (unchanged) |
Must not: the line is skipped because "Zwiebeln" is already open on the list.
Not decided: what counts as "the same source" beyond the same meal, e.g. the same cooking run on another day; what happens when "Zwiebeln" stands under "Im Wagen" instead of open.

### K59 – Two recipes with the same ingredient add up
Source: user decision 2026-11-17; user decision 2026-11-25 (the count of pieces comes from the recipe's structured line, amount with the unit "Stück", not from its text; no word list for size words, so it holds the same in every language; lines in g or ml and lines typed by hand stay as they are). Made precise 2026-11-25.
Given: the catalog has "Zwiebeln"; one recipe has the line "1 mittlere Zwiebel" with amount 1 and unit "Stück", another the line "2 kleine Zwiebeln" with amount 2 and unit "Stück".
When: I put the missing ingredients of both recipes on the list.
Then: there is one entry "Zwiebeln" with the note "1 mittlere, 2 kleine" and quantity 3×.
Must not: two entries, or quantity 2× (one per recipe).
The quantity is the sum of the amounts in "Stück" of the recipe lines; the words "mittlere" and "kleine" play no part in it (project rule: no word lists in matchers).
Lines in g or ml (K34: "200 g Karotten" gives 1× with the note "200 g") and lines typed by hand stay as before.
Not decided: the line of a missing ingredient of a prepared meal carries only text, with no amount and no unit; whether and how it counts toward the quantity is open.

## Added 2026-11-17 from the criteria note

### K60 – Suggestions have their own tab, not a strip on the list
Source: user decision 2026-11-17 (the name "Vorschläge"); user decisions 2026-11-25 (three tabs "Liste", "Vorschläge", "Favoriten"); canvas H5 ("Liste ohne Streifen", "Vorschläge sieht man erst nach einem Tipp"); live mock 2026-11-25 (empty tab text). Changed 2026-11-25: was a strip on the list that shows only while suggestions are queued.
Given: "Skyr" is used up in the Vorrat and not on the list.
When: I open the list.
Then: the tab "Liste" shows no suggestion strip and no tile "Skyr"; "Skyr" shows only after I tap the tab "Vorschläge".
Given: every suggestion is already on the list.
When: I open the tab "Vorschläge".
Then: it reads "Keine Vorschläge mehr. Alles steht auf der Liste."
Must not: the title "Fehlt bald im Vorrat" (mocks 4d, 7a).
Not decided: what the tab shows when there is no suggestion at all (the live mock has only the text above, for the case that all suggestions are on the list).

### K61 – The app never puts a suggestion on the list by itself
Source: criteria note 2026-11-16 (K8: "Die App wählt nie selbst einen Vorrat-Artikel aus"); user rule of 2026-11-13 (the app never picks a Vorrat item itself).
Given: "Skyr" is used up in the Vorrat and offered as a suggestion (since 2026-11-25 in the tab "Vorschläge", K60).
When: I open the list and do not tap the suggestion.
Then: "Skyr" is not on the list; it stands only in the tab "Vorschläge".

### K62 – A suggestion from the meal plan keeps its note on the list
Source: criteria note 2026-11-16 (K9: "Für Do · Frühstück"); mocks 1, 4 (plan note on the entry); user decision 2026-11-15 (plan adds carry the plan note).
Given: a meal planned for Thursday breakfast needs "Eier", and "Eier" stands as a tile in the tab "Vorschläge" (changed 2026-11-25: suggestions moved into this tab; user decisions 2026-11-25, live mock 2026-11-25).
When: I tap its tile.
Then: the tile of "Eier" on the list shows the note "Für Do · Frühstück".

### K63 – Tiles sit in three columns
Source: criteria note 2026-11-16 (K1: "3-spaltiges Kachelraster"); mocks 7a, 7c, 9b (three columns on a phone 390 px wide).
Given: six open entries in one shelf, on a phone 390 px wide at the normal text size.
When: I open the list.
Then: the tiles stand three in a row.
Not decided: when the grid has fewer columns (mock 9d shows two on a small phone with large text).

## Decisions of 2026-11-25 (#943 faster add, #997 favorites at the bottom)

### K64 – Three tabs at the bottom: "Liste", "Vorschläge", "Favoriten"
Source: issue #997 (favorites at the bottom); user decisions 2026-11-25 (three tabs Liste, Vorschläge, Favoriten; they sit in the foot above the buttons); canvas H5; live mock 2026-11-25 (labels with counts).
Given: 7 entries on the list, 2 of them ticked; 4 suggestions and 9 favorites, none of them on the list.
When: I open the list.
Then: at the bottom, above "Artikel hinzufügen", three tabs read "Liste · 5", "Vorschläge · 4" and "Favoriten · 9", in this order, and "Liste" is picked.
| Tab        | Its count is                                  |
| ---------- | --------------------------------------------- |
| Liste      | the open entries (ticked ones do not count)   |
| Vorschläge | the suggestions that are not on the list      |
| Favoriten  | the favorites that are not on the list        |
Canvas H5 shows "Liste · 7" beside "2 von 7 im Wagen" (all entries); the live mock counts open entries only and wins (see the sources above).

### K65 – "Für deinen Plan" comes first in "Vorschläge"
Source: user decision 2026-11-25 ("Für deinen Plan" is the first group, before the shelves); canvas H5 (tiles by shelf, the reason under the name); live mock 2026-11-25.
Given: "Lachs" is a suggestion for a planned meal, and "Bananen" (Obst & Gemüse) and "Skyr" (Kühlregal) are suggestions from the Vorrat.
When: I open the tab "Vorschläge" sorted "Nach Regal".
Then: the headings read "Für deinen Plan", "Obst & Gemüse", "Kühlregal" in this order (the shelves in the order of K17); "Lachs" stands under "Für deinen Plan", the others under their shelf.
Not decided: the groups in "A–Z" (the live mock shows "Für deinen Plan" and then "Weitere").

### K66 – A tap on a favorite tile puts 1 on the list
Source: issue #997; user decisions 2026-11-25 (favorites like normal tiles in their own tab; a tap puts 1 piece on the list at once, the amount by long press; the tile leaves the tab); live mock 2026-11-25 (tiles by shelf; empty tab text).
Given: "Tomaten" (Obst & Gemüse) is a favorite and not on the list.
When: I open the tab "Favoriten".
Then: "Tomaten" stands as a tile under "Obst & Gemüse".
When: I tap the tile.
Then: "Tomaten" is an open entry on the list with quantity 1, the tile is gone from "Favoriten", and "Tomaten" is still a favorite.
Given: every favorite is on the list.
When: I open the tab "Favoriten".
Then: it reads "Alle Favoriten stehen auf der Liste."
Must not: a step to pick the quantity between the tap and the add (canvas H4 rejected 2026-11-25).
Phone only: the tile flies small into the tab "Liste"; how that looks.
A long press on a tile that is not on the list: K72.

### K67 – "Fertig" shows only while something is in the cart
Source: user decision 2026-11-25 ("Fertig" only when at least one item is in the cart; today it shows disabled); canvas H5.
Given: 5 open entries, none ticked.
When: I open the list.
Then: there is no button "Fertig", not even a disabled one.
When: I tick one entry off.
Then: "Fertig" shows beside "Artikel hinzufügen".
Not decided: that "Artikel hinzufügen" then takes the full width (the decision note marks it as the session's own addition; canvas H5 draws it).

### K68 – "Artikel hinzufügen" grows into the add line
Source: user decisions 2026-11-25 (no new widget or dialog; the button grows into the input line; "Fertig" stays beside it unchanged; the tabs hide while typing, approved with H5 and H6); canvas H6; live mock 2026-11-25.
Given: the list is open in the tab "Liste" and one entry is ticked.
When: I tap "Artikel hinzufügen".
Then: the button becomes an input line in the same place, the keyboard opens, the hits show inside the line above the input, the tabs of K64 are hidden, "Fertig" still stands beside the line, and "Import" replaces "Nach Regal" in the head (K70; user decision 2026-12-04).
When: I close the line (K24).
Then: the tabs and "Nach Regal" are back.
Must not: a sheet or dialog opens.
Not decided: how many hits the line shows (the decision note's "as many as fit above the keyboard" is the session's own choice).

### K69 – Comma and Enter add the first hit
Source: user decisions 2026-11-25 (a comma separates items; at the comma the item lands on the list at once and the input waits for the next; comma or Enter takes the first hit of the search, "Banane" hits "Bananen" from the catalog; an own item only when there is no hit; solved through the existing search, no word list); live mock 2026-11-25.
The first hit is the one that stands first by K27 and K56. When the catalog has "Bananen" and "Gurke" and nothing else matches:
| Typed in the add line          | Expected                                                                                   |
| ------------------------------ | ------------------------------------------------------------------------------------------ |
| "Banane,"                      | "Bananen" is on the list with quantity 1; "+ Bananen" stands above the input; the input is empty |
| "Banane, Gurke", then Enter    | "Bananen" and "Gurke" are on the list; "+ Bananen" and "+ Gurke" stand above the input      |
| "Banane", then Enter           | "Bananen" is on the list; no entry "Banane"                                                |
| "Zaubertrank", then Enter      | no hit: an own entry "Zaubertrank" under "Sonstiges" (K18)                                 |
| Enter with an empty input      | nothing is added                                                                           |
Must not: an entry "Banane" beside "Bananen". "Banane" finds "Bananen" through the search of K27, never through a list of word forms (project rule: no word lists in matchers).

### K70 – While the add line is open, "Import" takes the place of the sort button in the head
Source: user decisions 2026-11-25 (the import icon leaves the head while the line is closed; "Import" shows whenever the line is open, also when nothing is in the cart and "Fertig" is missing); user decisions on the phone test 2026-12-04 („der import button soll oben hin oder so“; „wenn man artikel hinzufügen drückt soll oben "nach regal" ersetzt werden“), which override the 2026-11-25 place "above Fertig". Changed 2026-12-04.
Given: the list is open with 3 open entries, none ticked, sorted "Nach Regal".
Then: the head shows "Nach Regal" (K55) and no "Import".
When: I tap "Artikel hinzufügen".
Then: the head shows "Import" where "Nach Regal" stood, and "Nach Regal" is not shown; the bottom row holds only the input line, with no "Import" and no "Fertig".
When: I tap "Import".
Then: the page "Liste importieren" opens (K36).
Given: one entry is ticked and I open the line.
Then: "Import" stands in the head; the bottom row holds the input line and "Fertig".
When: I close the line (K24).
Then: the head shows "Nach Regal" again, and "Import" is gone.
Must not: "Import" beside or above "Fertig" in the bottom row.
Not decided: whether "Import" is a word or an icon in the head (the user said "import button"; 2026-11-25 sources used the word "Import"); whether "Import" also replaces the sort button while the list is sorted "A–Z" (the user named only "Nach Regal").

### K71 – Adding from another tab goes to "Liste" first
Source: user decision 2026-11-25 ("Artikel hinzufügen" always adds to the list; in "Vorschläge" or "Favoriten" the app first jumps to the tab "Liste" and then opens the line); live mock 2026-11-25.
Given: the tab "Favoriten" is picked.
When: I tap "Artikel hinzufügen" and add "Zaubertrank".
Then: the tab "Liste" is picked, the add line is open, and "Zaubertrank" is an open entry on the list.
Must not: "Zaubertrank" becomes a favorite.

### K72 – The long-press sheet applies at once and closes with ×
Source: user decisions 2026-11-25 (the amount sheet has no "Speichern"; plus and minus count at once; it closes by a tap beside it and by the × at the top right; "Fertig" taken out again); live mock 2026-11-25.
Given: "Milch" with quantity 2 is on the list.
When: I press and hold its tile, tap "+" and then the × at the top right of the sheet.
Then: the sheet is closed and the tile of "Milch" shows count 3.
The same holds when I close the sheet by tapping beside it.
Must not: a button "Speichern" or "Fertig" in this sheet.
Given: "Skyr" stands in the tab "Vorschläge" and is not on the list (the same holds for a tile in "Favoriten").
When: I press and hold its tile, tap "+" twice and close the sheet with ×.
Then: "Skyr" is not on the list.
When: I press and hold it again, tap "+" twice and tap "Auf die Liste".
Then: "Skyr" is on the list with quantity 3, and the sheet is closed.
Source of this part: user decision 2026-11-25 (a tile not yet on the list gets on it only with "Auf die Liste", not with plus: „auf die liste“); live mock 2026-11-25 (the sheet starts at 1 and closes on "Auf die Liste").

### K73 – "Als Favorit speichern" keeps the sheet open
Source: user decisions 2026-11-25 (a favorite is still made by long press and "Als Favorit speichern", no other way in the tab "Favoriten"; the sheet does not close on it; the tile flies into "Favoriten" only when the sheet closes); live mock 2026-11-25 (the button then reads "Favorit entfernen").
Given: "Reis" with quantity 1 is on the list and is not a favorite.
When: I press and hold its tile and tap "Als Favorit speichern".
Then: the sheet stays open, and the button now reads "Favorit entfernen".
When: I tap "+" and close the sheet with ×.
Then: "Reis" has quantity 2 and is a favorite: once it is off the list, it stands in the tab "Favoriten".
Must not: a way of its own in the tab "Favoriten" to create a favorite (user 2026-11-25, asked „wie fügt man denn in favoriten ein?“, answered „ah über gedrückt halten“).
Phone only: the tile flies small into the tab "Favoriten" when the sheet closes; how that looks.

### K74 – What the list says when it is empty
Source: live mock 2026-11-25; K6 (the count).
| List state                         | Tab "Liste" shows                                  |
| ---------------------------------- | -------------------------------------------------- |
| no entries at all                  | Noch nichts auf der Liste.                         |
| 3 entries, all ticked              | Alles im Wagen. and the chips under "Im Wagen"; the head reads "3 von 3 im Wagen" |
Not decided: the head line of a list without any entry. K8 puts the hint there while the cart is empty; the live mock shows instead "Die Liste ist leer. Unten hinzufügen oder aus Vorschlägen und Favoriten wählen."

### K75 – Typing an item that is already on the list raises its quantity
Source: user decision 2026-11-25 (typing an item that is already on the list raises its quantity by 1, „wenn du selbst eintrippst macht man counter hoch“; no second entry, no other hit).
Given: "Milch" with quantity 2 is open on the list, and the catalog also has "Milchreis".
When: I type "Milch" in the add line and press Enter.
Then: "Milch" has quantity 3; there is one entry "Milch", and "Milchreis" is not on the list.
Must not: a second entry "Milch".
The same when the open entry has a brand, e.g. "Milch" by Weihenstephan (K87).
Not decided: what happens when "Milch" is ticked off ("Im Wagen") and I type it again.

### K76 – "Vorschläge" shows each item once, whatever the brand
Source: phone findings of the user 2026-11-25 (decision note): „vorschläge sind massiv überfüllt“, „item sind nicht zusammengefasst. räucherlachs von 3 unterschiedlichen marken, skyr in sämtlichen varianten, ganz viel magerquark von sämtlichen anbietern“, „4x lasagne“.
Given: the Vorrat had "Räucherlachs" from 3 different brands, "Magerquark" from 4 different brands and "Lasagne" 4 times, all of them used up, and none of them is on the list.
When: I open the tab "Vorschläge".
Then: "Räucherlachs", "Magerquark" and "Lasagne" each stand there as one tile, and the count on the tab counts each of them once.
Must not: two tiles of the same item side by side, e.g. "Lasagne" four times.
Not decided: the name of the tile when the Vorrat items differ in more than the brand. Proposal of the building session (the decision note marks it as not yet confirmed): the catalog name under which the item would land on the list (K58).
Not decided: whether sorts become one tile, e.g. "Skyr Vanille" and "Skyr Natur" as one tile "Skyr".
Not decided: the reason under the name (K31) of a merged tile. Proposal of the coordinator, not confirmed by the user: "Aufgebraucht" only when no pack of any brand of the item is left in the Vorrat; otherwise "Fast leer", or no suggestion at all.
Not decided: which brand lands on the list when I tap a merged tile (K33). Proposal of the coordinator, not confirmed by the user: no brand.
Not decided: whether × on a merged tile (K32) sends the whole item to the end of the queue.

### K77 – What I eat straight into the diary is never suggested
Source: bug report of the user 2026-12-02 (every AI scan of a meal created a shopping suggestion); user decision 2026-12-02 („Ja, nie vorschlagen“ to the rule put to the user: only what was really put into the Vorrat, by receipt or "In den Vorrat", is suggested; what is eaten straight into the diary without keeping a rest never counts as used up).
| What I did with "Lasagne", which is not on the list                                   | "Lasagne" in "Vorschläge" as "Aufgebraucht" | "Lasagne" in the menu of the empty add line (K29) |
| ------------------------------------------------------------------------------------- | ------------------------------------------- | ------------------------------------------------- |
| ate it straight into the diary from an AI estimate by photo, no rest kept             | no                                          | no                                                |
| ate it straight into the diary from an AI estimate by text, no rest kept              | no                                          | no                                                |
| ate it straight into the diary as a product from the search, no rest kept             | no                                          | no                                                |
| ate it straight into the diary after a barcode scan, not in the Vorrat, no rest kept  | no                                          | no                                                |
| put it into the Vorrat by receipt, then ate it all from the Vorrat                    | yes (K31)                                   | yes                                               |
| put it into the Vorrat with "In den Vorrat", then ate it all from the Vorrat          | yes (K31)                                   | yes                                               |
The count on the tab "Vorschläge" (K64) counts only the "yes" rows.
Must not: a suggestion created by eating something straight into the diary.
What I ate before this change is treated the same.
Source of this part: orchestrator decision of 2026-12-03 under the user's standing rule "no backward compatibility, old data is fixed by a temporary migration" (architecture.md §12); the user is informed and may object. It is not a direct user answer. Old Vorrat items carry no mark, so a one-time migration marks them: an old item counts as eaten straight into the diary when it was added by hand, not from a receipt, nothing of it is left, and it was used up at the moment it was added.
| Old Vorrat item of "Lasagne", from before this change, not on the list                   | "Lasagne" in "Vorschläge" as "Aufgebraucht" |
| ---------------------------------------------------------------------------------------- | ------------------------------------------- |
| added by hand, no receipt, nothing left, used up at the moment it was added              | no                                          |
| added by hand, no receipt, nothing left, last use 30 seconds after adding                | no                                          |
| added by hand, no receipt, nothing left, last use at breakfast time, added in the evening | no                                         |
| added by hand, no receipt, nothing left, last use 2 minutes after adding                 | yes (K31)                                   |
| added by hand, no receipt, nothing left, used up later than the moment it was added      | yes (K31)                                   |
| added from a receipt, nothing left                                                       | yes (K31)                                   |
| added by hand, no receipt, some of it still left                                         | no suggestion as "Aufgebraucht" (not used up) |
Known and accepted: food I really put into the Vorrat by hand and ate up completely at the same moment is no longer suggested either.
"At the moment it was added" means: the last use is not later than one minute after the item was added. A last use before the adding time counts too (a meal logged for an earlier time of day or an earlier day carries that time). A last use later than one minute after adding means it was really stocked, and it stays suggested (K31). Source: coordinator decision of 2026-12-03 (a small point the user leaves to the coordinator, "Decide small things yourself"; the user was told "in derselben Minute" in the question of 2026-12-02 and may object).
Not decided: when I keep a rest while eating straight into the diary and that rest is used up later. Proposal of the coordinator, not confirmed by the user: it then lay in the Vorrat and is suggested.
The question "Vorrat ist bald leer, auf Einkaufsliste setzen?" for these cases: inventory criteria, K6.

### K78 – A product with a brand is not put on a shelf by a word in its name
Source: phone test finding of 2026-12-05 (under "Obst & Gemüse" stood "Jaffa cakes orange" by Biscoteria, "Feiner Nudelsalat" by WALTER POPPS, "Hähnchenbrust Filetstücke" by Chef Select, "Cashews Sour Creme…" by Clarkys, "Dr Pepper Cherry"); user decisions 2026-12-05 („Ja, richtiges Regal“; no AI per item, „ich kann nicht für jedes item die ki bezahlen“; „ja mach“ to "only stop the wrong guessing for #943: branded products under Sonstiges"); K21 (the household's choice of shelf). Simple names keeping their shelf was explained to the user before that answer, without an objection (coordinator, 2026-12-05).
| Item                                                                  | Shelf                         |
| --------------------------------------------------------------------- | ----------------------------- |
| "Jaffa cakes orange", brand Biscoteria, no shelf chosen in the household | Sonstiges                  |
| "Hähnchenbrust Filetstücke", brand Chef Select, no shelf chosen        | Sonstiges                     |
| "Feiner Nudelsalat", brand WALTER POPPS, no shelf chosen               | Sonstiges                     |
| "Jaffa cakes orange", brand Biscoteria, household chose "Süßes & Snacks" (K21) | Süßes & Snacks        |
| "Tomaten", no brand, from the catalog                                  | Obst & Gemüse (as before)     |
| "Knoblauch", no brand, from the catalog                                | Obst & Gemüse (as before)     |
The same shelf holds in every place the item shows: the tab "Vorschläge" (K65), the open entries on the list (K15), the chips under "Im Wagen", the hit rows of the add line, and the details (K9).
Given: "Jaffa cakes orange" by Biscoteria is used up in the Vorrat and stands in "Vorschläge" under "Sonstiges".
When: I tap its tile.
Then: on the list it stands under "Sonstiges" too.
Must not: a product with a brand stands under a shelf because of a word in its name, e.g. "Jaffa cakes orange" under "Obst & Gemüse" because of "orange".
Not decided: a product with a brand whose whole name is a catalog name, e.g. "Bananen" by a brand. Proposal of the coordinator, not confirmed by the user: it gets the catalog's shelf ("Obst & Gemüse").
Not decided: names without a brand that carry a taste word, e.g. "Dr Pepper Cherry" (whether it carries a brand is not checked).
Not decided: whether a suggestion can get a shelf before it is tapped onto the list, other than by the household's choice.
Out of scope: a later service that assigns shelves in bulk (its own issue, not #943).

## "Steht schon auf der Liste"

K79–K86 hold for every entry that is open on the list (still to buy, not
under "Im Wagen"), on the household list. Not decided here: whether an entry
under "Im Wagen" or an entry on the private list counts (open in inventory K5
and K75).

### K79 – Only the name decides "already on the list", never the brand
Source: user decision 2026-12-11 (brand) („Milch ist Milch. marke ist egal“). Case and outer spaces: proposal 2026-12-11, user may object.
| Open entry on the list        | Product asked about           | Already on the list? |
| ----------------------------- | ----------------------------- | -------------------- |
| Milch, no brand               | Milch, no brand               | yes                  |
| Milch, no brand               | Milch, Weihenstephan          | yes                  |
| Milch, Weihenstephan          | Milch, no brand               | yes                  |
| Milch, Weihenstephan          | Milch, Weihenstephan          | yes                  |
| Milch, Alpro                  | Milch, Weihenstephan          | yes                  |
| Milch, Weihenstephan          | milch, WEIHENSTEPHAN          | yes                  |
| MILCH, no brand               | Milch, Alpro                  | yes                  |
| "  Milch ", no brand          | Milch, no brand               | yes                  |
| Milch, no brand               | Milchreis, no brand           | no                   |
| nothing                       | Milch, Weihenstephan          | no                   |
The same holds on every page of K80–K86; no page may answer one of these rows differently.

### K80 – The Vorrat item page knows the food is on the list whatever the brand
Source: user decision 2026-12-11 (brand); K79.
Given: "Milch" by Weihenstephan lies in the Vorrat, and "Milch" by Alpro is open on the shopping list.
When: I open the Vorrat item page of "Milch" by Weihenstephan, both while some is left and when it is used up.
Then: the page shows it as already on the shopping list, exactly as it does when "Milch" by Weihenstephan itself is on the list, and offers no action to put it on the list.
The same for each row of K79: "yes" rows as above, "no" rows offer the action.

### K81 – The stock add page knows the food is on the list whatever the brand
Source: user decision 2026-12-11 (brand); K79.
Given: "Milch" without a brand is open on the shopping list.
When: I open the page to add stock for "Milch" by Weihenstephan.
Then: the page shows it as already on the shopping list, exactly as it does when "Milch" by Weihenstephan itself is on the list, and offers no action to put it on the list.
The same for each row of K79.

### K82 – A plan need is not missing when its name is on the list
Source: user decision 2026-12-11 (brand) (the question named „überall“); K65; K79.
Given: tomorrow's plan needs "Milch", which the Vorrat knows as "Milch" by Weihenstephan and cannot cover, and "Milch" by Alpro is open on the list.
Then: "Milch" is not among the missing ingredients in any of these places:
| Place                                                                 | "Milch" shows |
| --------------------------------------------------------------------- | ------------- |
| the reminder about missing ingredients for tomorrow                   | no            |
| the dialog of missing ingredients right after I plan a recipe         | no            |
| "Für deinen Plan" in the tab "Vorschläge" (K65)                       | no            |
When "Milch" is not on the list in any brand, it shows in all three places.
Must not: "Milch" shows in the reminder but not in "Vorschläge", or the other way round.
Phone only: the reminder is a notification; a test can check only the list of missing ingredients it is built from.

### K83 – "Vorschläge" leaves out what is on the list in any brand
Source: user decision 2026-12-11 (brand); K76; K79.
Given: "Räucherlachs" by two brands is used up in the Vorrat, and "Räucherlachs" by a third brand is open on the list.
When: I open the tab "Vorschläge".
Then: no tile "Räucherlachs" stands there, and the count on the tab (K64) does not count it.
Given: "Räucherlachs" without a brand is on the list instead.
Then: the same.

### K84 – The low-stock question does not come when the name is on the list
Source: user decision 2026-12-11 (brand) (the question's own example); inventory K1, K5; K79.
Given: "Milch" without a brand is open on the list.
When: an eat leaves "Milch" by Weihenstephan running low in the Vorrat.
Then: the question "Vorrat ist bald leer, auf Einkaufsliste setzen?" of inventory K1 does not come.
Given: "Milch" by Alpro is open on the list instead.
Then: the question does not come either.
Given: only "Milchreis" is on the list.
Then: the question comes.

### K85 – The add line leaves out a product whose name is on the list
Source: user decision 2026-12-11 (brand); K29; K79.
Given: "Milch" by Weihenstephan is a favorite, "Skyr" by Ehrmann is a suggestion, and "Milch" by Alpro is open on the list.
When: I open the add line and type nothing.
Then: "Skyr" shows as a row; no row "Milch" shows, in any brand.
Given: "Milch" without a brand is on the list instead of "Milch" by Alpro.
Then: the same.
Wherever the add line leaves out what is already on the list, it decides "already on the list" by K79. Whether hits for a typed text leave such items out stays open in K29.

### K86 – The import review finds an entry whatever its brand
Source: user decision 2026-12-11 (brand); K40; K79. Count over several entries: proposal 2026-12-11, user may object.
| On the list (open)                      | The import reads | Row "Milch"                                       |
| --------------------------------------- | ---------------- | ------------------------------------------------- |
| Milch by Alpro, quantity 2              | Milch            | not selected, "Steht schon auf der Liste (2×)"     |
| Milch without brand, quantity 2         | milch            | not selected, "Steht schon auf der Liste (2×)"     |
| Milch, 1, and Milch by Alpro, 2         | Milch            | not selected, "Steht schon auf der Liste (3×)"     |
| Milchreis, 1                            | Milch            | selected, no such line                            |
The same after I rename a row to "Milch" on the review page.

### K87 – Adding a name that is on the list raises that entry, whatever the brand
Source: building session 2026-12-11 (merge) (re-decided the same day on the orchestrator's delegation, "Selbst entschieden", user may object; reason: K75 says an item on the list never gets a second entry, and user decision 2026-12-11 (brand) „Milch ist Milch. marke ist egal“); K40; K75; K79.
| Open on the same list                       | I add                       | Afterwards on the list                              |
| ------------------------------------------- | --------------------------- | --------------------------------------------------- |
| Milch by Weihenstephan, 1                   | Milch by Weihenstephan, 1   | one entry Milch by Weihenstephan, 2                 |
| Milch by Weihenstephan, 1                   | Milch without brand, 1 (typed "Milch" + Enter) | one entry Milch by Weihenstephan, 2 |
| Milch by Weihenstephan, 1                   | Milch by Alpro, 1           | one entry Milch by Weihenstephan, 2                 |
| Milch without brand, 1                      | Milch by Alpro, 1           | one entry Milch without brand, 2                    |
| Milch without brand, 2                      | Milch without brand, 1      | one entry Milch, 3 (K75)                            |
| Milch, 1, and Milch by Alpro, 1             | Milch by Alpro, 1           | Milch, 1, and Milch by Alpro, 2 (same brand wins)   |
| Milch by Alpro, 1, then Milch, 1 (in this order) | Milch by Weihenstephan, 1 | Milch by Alpro, 2, and Milch, 1 (no same brand: the first in list order) |
| Milch on the household list, 1              | Milch on my private list, 1 | two entries, one on each list                       |
The entry that is raised keeps its own name, brand and other details; the brand of the added item is not stored. Quantities and units add up as they do when the brands are the same.
The same for "+1 dazu" of K40: the import reads "Milch", "Milch" by Weihenstephan with quantity 1 is open, I select the row and take it over → one entry "Milch" by Weihenstephan with quantity 2.
Must not: a second entry of a name that is already open on the same list.
Not decided: adding a name whose entry is ticked off ("Im Wagen"), as in K75.

### K88 – Opening the list never overwrites the stored list with a stale or empty one
Source: user decision 2026-12-11 (stale start).
When the list page opens, the app may store the household list again on its own (old entries brought into today's form, standing orders that are due again). Only a start that received the stored list and is still the current one may do so.
Given: the household list holds "Milch" and "Eier", stored in the old form that the app brings into today's form when the list opens.
When: the list page starts loading and, before it has finished, starts loading again (e.g. the household or the login changes while it loads).
Then: afterwards "Milch" and "Eier" are still stored on that household list; when the second start opens the same household, the page shows them.
The same when the first start never received the stored list: a start whose loading was stopped or replaced stores nothing, not even an unchanged list.
Must not: the household list is stored as empty, or as any list, by a start that was replaced or that never received the stored list.

## Product image on the tile (issue #1029)

### K89 – An entry put on the list from a Vorrat item shows that item's image in place of the shelf icon
Source: issue #1029; user wish 2026-11-17 and 2026-12-05 (#997 comment); K7; user decision 2026-12-16 (image source variant A: when an entry is put on the list from a Vorrat item, the entry keeps that item's image; the tile shows the kept image in place of the shelf icon; the image stays when the Vorrat item is later used up or gone; an entry typed by hand gets no image; the tile does not look in the Vorrat by name when it shows); user decisions 2026-12-16 on the follow-up questions („Ja, Bild mitnehmen“: entries from "Vorschläge", from hits "Im Vorrat aufgebraucht" and from "Für deinen Plan" take the image of their Vorrat item; „Ja, Bild übernehmen“: an entry without an image takes it when the same Vorrat item is put on again and the count rises; „Ja, mitändern“: a later or new image of the Vorrat item shows on the list too).
Changed 2026-12-16: was variant B (the tile looked in the Vorrat for an item of the same name and brand each time it showed), an assumption of the orchestrator 2026-12-09; the user picked variant A, then answered the three follow-up questions.
The entry stays tied to the Vorrat item it came from: while that item is in the Vorrat (used up included), the tile shows the item's current image; once the item is deleted, the tile keeps the last image it showed.
| How the open entry came onto the list                                                                 | Vorrat now                                              | Tile shows             |
| ----------------------------------------------------------------------------------------------------- | ------------------------------------------------------- | ---------------------- |
| from the Vorrat item "Vollmilch", brand "Weihenstephan", with an image, by its action to put it on the shopping list | unchanged                                | that image             |
| from that item by "Auf die Liste" in the question "Vorrat ist bald leer, auf Einkaufsliste setzen?" (inventory criteria) | unchanged                            | that image             |
| from the tile "Vollmilch" in "Vorschläge" (K31), tap or long press and add; the suggestion comes from that item | unchanged                                     | that image             |
| from the hit "Vollmilch" with "Im Vorrat aufgebraucht" in the add line (K26); the hit comes from that item | unchanged                                          | that image             |
| from "Vollmilch" under "Für deinen Plan" (K65); the plan uses that item                               | unchanged                                               | that image             |
| from that item by its action to put it on the shopping list                                           | the item is used up since                               | that image             |
| from that item by its action to put it on the shopping list                                           | the item is deleted since                               | that image             |
| from that item by its action to put it on the shopping list                                           | the item got a new image since                          | the new image          |
| from the Vorrat item "Vollmilch", brand "Weihenstephan", without an image                             | unchanged                                               | the item's drawn icon, else the letter (K7, changed 2026-12-22) |
| from the Vorrat item "Vollmilch", brand "Weihenstephan", without an image                             | the item got an image since                             | that image             |
| from the Vorrat item "Vollmilch", brand "Weihenstephan", with an image that fails to load             | unchanged                                               | the entry's drawn icon, else the letter (changed 2026-12-22) |
| typed by hand: "Vollmilch", brand "Weihenstephan"                                                     | "Vollmilch", brand "Weihenstephan", with an image       | the drawn icon for "Vollmilch", else the letter (changed 2026-12-22) |
| typed by hand: "Bananen" (K30)                                                                        | nothing named "Bananen"                                 | the drawn icon for "Bananen", else the letter (changed 2026-12-22) |
Given: "Vollmilch" by Weihenstephan is open on the list with count 1 and no image, because I typed it by hand.
When: I put the Vorrat item "Vollmilch" by Weihenstephan, which has an image, on the list again, and the count rises to 2.
Then: the tile shows that item's image; when the item later gets a new image, the tile shows the new one.
No screen reaches this case today: the add line (K29, K75), the item's action, the question, "Vorschläge" and the plan needs all leave out foods already open on the list. The rule holds where an entry is merged when it is added, and it is tested there at unit level, not by an acceptance test (coordinator 2026-12-16).
Must not: the tile looks up an image in the Vorrat by name or brand for an entry that never came from a Vorrat item, e.g. a typed "Vollmilch" shows the image of the Vollmilch in the Vorrat.
Source of the next line: proposal 2026-12-16, user may object. A hit "Fast leer" or "4× gekauft" in the add line comes from the same suggestions as "Vorschläge" and takes the image like a hit "Im Vorrat aufgebraucht". The same for what the plans need when it is offered after planning a recipe or in the reminder of a short plan: it takes the image of the Vorrat item the plan uses. A need for an ingredient with no Vorrat item gets no image.
Changed 2026-12-22 (#967, core widgets G1): "icon of its shelf" in the rows above became the drawn icon, else the letter. A typed entry still never takes a Vorrat item's image by name; it may take the drawn icon of a same-named item in the household (G1, step 3), which is an icon, not the image.
Phone only: how the image fills the tile and looks next to name, brand and count.
Given: the Vorrat holds two "Vollmilch" by Weihenstephan (K76): one stocked on 2026-12-01 with an old photo, one stocked on 2026-12-10 with a new photo.
When: I put "Vollmilch" on the list from its tile in "Vorschläge".
Then: the entry is tied to the item stocked on 2026-12-10 and the tile shows the new photo.
Source of this example: user decision 2026-12-16 („Zuletzt eingeräumt“). The same for a hit in the add line and for what the plans need: proposal 2026-12-16, user may object.
Not decided: whether a line that the cooking mode puts on the list when cooking pauses, or a pending row of a prepared meal, takes an image, when that line was assigned to a Vorrat item.
Not decided: a favorite (K66) or another stored entry that comes back on the list: does it bring the image it kept the last time?
Not decided: whether other places show the image too: the chips under "Im Wagen" (K5), the tiles in "Vorschläge" (K31) and "Favoriten" (K66), the hit rows of the add line (K26).
Not decided: whether a prepared meal in the Vorrat gives its photo, e.g. a cooked "Lasagne" with a photo put on the list from the Vorrat.
Not decided: whether an item eaten straight into the diary (K77), which lies in the Vorrat as used up, gives its image when it is put on the list.

### K90 – The check mark of K3 replaces the image
Source: orchestrator decision 2026-12-16 (reversible look, shown in the phone test); K3; K89.
Given: "Vollmilch" is open on the list and its tile shows the image of its Vorrat item (K89).
When: I tick it off as in K3.
Then: the check mark stands where the image was; the image is not shown under or around it.
Phone only: how the check mark looks in place of the image.

### K91 – My own photo of a Vorrat item counts like an image from the database
Source: session decision 2026-12-16 ("Selbst entschieden", user may object); K89.
| How the open entry came onto the list                                         | Image of the Vorrat item               | Tile shows          |
| ----------------------------------------------------------------------------- | -------------------------------------- | ------------------- |
| from the Vorrat item "Vollmilch" by its action to put it on the shopping list | a photo I took myself                  | that photo          |
| from the Vorrat item "Vollmilch" by its action to put it on the shopping list | an image from the database             | that image          |
| from the Vorrat item "Vollmilch" by its action to put it on the shopping list | none                                   | the item's drawn icon, else the letter (changed 2026-12-22, K7) |

### K92 – Typed text that the add line turns into a Vorrat hit takes the image
Source: session decision 2026-12-16 ("Selbst entschieden", user may object); K26; K89.
Given: the Vorrat holds "Zwiebeln" with an image, and the add line offers it as a hit.
When: I type "Zwiebel" and press Enter, and the add line puts the hit "Zwiebeln" on the list.
Then: the entry counts as a pick of that hit: it is tied to that Vorrat item and the tile shows its image, as it takes the brand and the plan of the hit.
Must not: text that the add line does not turn into a Vorrat hit takes an image (K89, typed by hand).

### K93 – An entry with an image keeps its link when another Vorrat item is put on again
Source: session decision 2026-12-16 ("Selbst entschieden", user may object); K76; K89.
Given: the Vorrat holds two "Vollmilch" by Weihenstephan (K76), item A with photo A and item B with photo B; "Vollmilch" is open on the list, tied to item A, and its tile shows photo A.
When: item B is put on the list again and the count of the open entry rises.
Then: the entry stays tied to item A and the tile still shows photo A; when item A later gets a new image, the tile shows that new one.
An entry without an image still takes the image of the item put on again (K89).

### K94 – The details sheet shows the tile's image in place of the shelf icon
Source: user decision 2026-12-16 after the phone test of #1029 („ja, Produktbild auch im Detailfenster“); K9; K89.
| Tile of the open entry                           | Details sheet after a long press (K9), next to the name |
| ------------------------------------------------ | ------------------------------------------------------- |
| shows the image of its Vorrat item (K89)         | the same image, no shelf icon                           |
| shows its drawn icon (no image, or typed)        | the same drawn icon                                     |
| shows the letter                                 | the same letter                                         |
Changed 2026-12-22 (#967, K7): the row "the icon of its shelf" became the drawn icon or the letter.
Phone only: how the image looks in the details sheet.

## Names and notes show whole (look, #1062, #1063)

### K95 (Look) – A tile shows its whole name and keeps numbers and dates whole
K95 (Look): A tile shows the name of its entry in full, wrapping at word boundaries over as many lines as it needs, with no "…"; the note line ("500 g · Für 24. Dez. · Abendessen") is cut by no "…" either, and an amount with its unit ("500 g") and a date ("24. Dez.") never split across two lines. Source: User 2026-12-17, "A: ganz zeigen" (phone test #1063, finding: "CREME CRE…", "LASAGNE BOLOGNES…").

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
**Session 2026-12-17**: the favourite toggle and the
other small changes in the details sheet do not ask (diary RA5, E22). The
shared rule is RA1–RA6 in `lib/features/diary/CRITERIA.md` (section
„Rückfrage vor Datenverlust (gemeinsame Regel)“), the session decisions
E21–E33 there. Title and sentence are a proposal of 2026-12-17
(E30), and so is the details sheet staying open (E25); the user may object.

### K96 – "Von der Liste nehmen" asks first
Source: Decision A; K12; proposal 2026-12-17 for title and sentence (E30),
and for the sheet below (E25). Changed 2026-12-19: Decision Dialog
(confirm dialog, safe button "Behalten").
Given: the open entry "Eier", quantity 10; I long-press it and its details
sheet is open (K9).
When: I tap "Von der Liste nehmen".
Then: the confirm dialog "Eier von der Liste nehmen?" opens above the
details sheet, with the sentence "Wir löschen den Eintrag von der
Einkaufsliste.", the deed button "Von der Liste nehmen" and the safe button
"Behalten".
| What I do on the question          | Expected                                                                          |
| ---------------------------------- | --------------------------------------------------------------------------------- |
| tap "Von der Liste nehmen"         | the dialog and the details sheet close; "Eier" is gone (K12)                      |
| tap "Behalten", the scrim, or back | the question closes; the details sheet of "Eier" stays open; "Eier" stays with 10 |
And: no "Rückgängig" shows, as today (diary RA3).
And: "+", "−", "Als Favorit speichern" and closing the details sheet with
× or a tap beside it still act at once without a question (K72, K73).
Must not: "Eier" is gone before the deed button is tapped; an X on the
question; a button "OK", "Ja" or "Abbrechen".
Phone only: how the question looks above the details sheet (a dialog above
a sheet) on the device.

## Drawn icons on the list (#967)

Sources: the #967 comment of 2026-12-22 (user decisions of 2026-12-21 and
2026-12-22, "So funktioniert es", step 4); mock C "Einkauf"
(https://claude.ai/artifact/RBFesxRWDqogPRMY3HZCbj, column C only);
proposals 2026-12-22, user may object. The shared rules (order, asking the
server, delivery, "Icon ändern") are G1–G15 in
`lib/core/widgets/CRITERIA.md`; tests use a fake server, and the answers
below are part of the Given.

### K97 – An entry without an image shows the drawn icon of its food
Source: decisions 2026-12-21 and 2026-12-22 (typed names get an icon; names
from the shopping list may go to the server); mock C "Einkauf"; core
widgets G1, G15; K7 (changed 2026-12-22).
Given: the fake server answers `milch` for "Milch", `hack` for
"Hackfleisch" and nothing fits for "Zaubertrank"; the Vorrat holds
"Butter" without image, with the icon `butter`.
| How the entry came onto the list                                      | Tile and details sheet (K94) show               |
| --------------------------------------------------------------------- | ----------------------------------------------- |
| typed "2 Milch" in the add line                                       | "M", then `milch` once the answer is in         |
| typed "Hackfleisch", the server cannot be reached                     | "H"                                             |
| typed "Zaubertrank"                                                   | "Z"                                             |
| from the Vorrat item "Butter" by its action to put it on the list     | `butter` at once; "Butter" is not sent          |
| imported as text "Milch, Hackfleisch", both kept in the review        | "M" and "H", then `milch` and `hack`            |
| imported as text "Mlich", renamed to "Milch" in the review (K42)      | `milch`; "Mlich" is not sent                    |
| a favorite "Milch" with `milch` that comes back (K66)                 | `milch`; "Milch" is not sent again              |
| a recipe line "200 g Hackfleisch" with `hack` put on the list (K34)   | `hack` at once                                  |
And: when "Milch" with `milch` is open and I add "Milch" again (K87), the
entry keeps `milch`.
And: the rows above are for the household list. On my private list no
name is sent until question Q4 of #967 is answered (core widgets G3): a
typed "Milch" there shows a same-named icon, else "M".
And (core widgets E60): an entry from a Vorrat item is never asked by
itself. When the Vorrat item "Quark" has no icon yet and I put it on the
list, the entry shows "Q"; once "Quark" gets its icon, the entry shows it
too, and "Quark" is not sent through the list.
Phone only: how the drawings look in the three-column tiles.

### K98 – Shelves keep their signs until they go
Source: proposal 2026-12-22, user may object (the #967 session: shelves go
with #1068; until then only the entry's picture changes).
Given: "Milch" is open under the shelf "Kühlregal" and shows `milch`.
Then: the heading "Kühlregal", the shelf picker (K19) and the shelf in the
import review keep the single-colour shelf signs they show today.
And: only the picture of the entry itself shows the drawn icon or the
letter.

### K99 – Hits in the add line never ask the server
Source: proposal 2026-12-22, user may object; core widgets G4.
Given: I type "M", "Mi", "Mil" in the add line; it offers the hits "Milch"
and "Milchreis", neither with a picture.
Then: no name is sent to the server while I type, and none for a hit that
I do not add; once I add "Milchreis" to the household list as free text,
"Milchreis" is sent (K97).
And: the hit rows show what they show today; whether they show an image or
a drawn icon stays open (K89, "Not decided").
