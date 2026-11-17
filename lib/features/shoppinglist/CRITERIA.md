# Shopping list – acceptance criteria

Feature: the shopping list rebuild, issue #968 (bundles #299, #943, #967).

Sources used in this file:

- Issue #968 (text as of 2026-11-17).
- Mocks: canvas https://claude.ai/artifact/EbndCUDjUvss5TsNgMH1FS, cited by
  board number (1, 2, 3, 4, 5, 6, 4a, 4d, 7a, 7c, 7d, 8a, 8b, 8c, 9b). Where two
  mocks show the same screen differently, the later one counts (9b over 7a
  over 4a over 1; 5 over 2) unless a user decision says otherwise.
- User decisions with their dates, as recorded in the #968 roadmap memory.

Not sources: the building session's own choices, the slice plan's verdict, the
code, and the tests. Behaviors that only those decide are not written here;
they are open questions.

## The list

### K1 – A tap on a tile ticks it off
Source: issue #968 (decision 1, Baustein 1); mocks 4a, 7a, 9b; user decision 2026-11-14 (mock 9b).
Given: the list shows an open entry "Bananen" with quantity 6.
When: I tap its tile.
Then: the entry leaves its place among the open entries and stands under "Im Wagen".

### K2 – Ticking off keeps the quantity
Source: issue #968 (finding "Die ursprüngliche Menge ist danach weg", Baustein 1); mocks 3, 9b.
Given: an open entry "Bananen" with quantity 6.
When: I tick it off and later take it back.
Then: it still has quantity 6, both under "Im Wagen" and after it is back.

### K3 – A just-ticked tile shows a check mark before it moves
Source: mock 9b.
Given: an open entry "Gurke".
When: I tap its tile.
Then: for a short moment the tile shows a check mark in place of its letter, at its old place.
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

### K7 – A tile without an icon shows letter, name, brand and count
Source: user decision 2026-11-14 (tiles with the first letter, mock 9b); mock 9b.
For entries that have no icon:
| Entry                                                   | Tile shows                                                        |
| ------------------------------------------------------- | ----------------------------------------------------------------- |
| Bananen, no brand, quantity 6                           | letter "B", name "Bananen", count 6                               |
| Gurke, no brand, quantity 1                             | letter "G", name "Gurke", no count                                |
| Frische Bio-Alpenmilch 3,5 %, Berchtesgadener Land, 2   | letter "F", the name, brand "Berchtesgadener Land", count 2       |
The letter stands in for an icon; the decision says "until icons exist". Which entries get an icon, and which icons, is not decided (issue #968 open question on icons; user wish 2026-11-14 for product photos).

### K8 – Hint on how to use the tiles
Source: mock 9b.
Given: I open the list.
Then: a hint reads "Antippen hakt ab · gedrückt halten für Menge und mehr".
Open: when, if ever, the hint goes away is not decided (see questions).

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
Source: mock 7c; issue #968 (Baustein 5).
Given: the details of "Milch" are open.
Then: the row "Favorit" says "Bleibt gespeichert, auch wenn die Liste leer ist", and the row "Dauerauftrag" shows quantity and interval of a standing order, e.g. "2 Stück alle 7 Tage" and "nächster Termin 17.11.".

### K14 – An entry from the plan shows when it is needed
Source: mocks 1, 4 ("Für Mi · Frühstück", "Für Do · Abendessen"); user decision 2026-11-15 (plan and recipe adds carry the plan note).
Given: I put a missing ingredient on the list from a meal planned for Wednesday breakfast.
When: it lands on the list.
Then: its tile shows the note "Für Mi · Frühstück".

## Shelves

### K15 – Open entries stand under shelf headings in shop order
Source: issue #968 (decision 4, Baustein 4); mocks 4, 4a, 7a; mock 6 (order of the shelves); user decision 2026-11-17 (no sort order other than shelves, K55).
Given: open entries "Bananen" (Obst & Gemüse), "Milch" (Kühlregal) and "Haferflocken" (Trockenware).
When: I open the list.
Then: the headings read "Obst & Gemüse", "Kühlregal", "Trockenware" in this order, each above its entries.

### K16 – A shelf without open entries has no heading
Source: mock 7a.
Given: every entry of "Getränke" is ticked.
When: I look at the open entries.
Then: there is no heading "Getränke".

### K17 – The shelves and their order
Source: mock 6 (ten shelves and their order); mock 7d (place of "Drogerie" after "Süßes & Snacks", before "Sonstiges"); user decision 2026-11-16 ("Drogerie" stays).
| Place | Shelf            |
| ----- | ---------------- |
| 1     | Obst & Gemüse    |
| 2     | Kühlregal        |
| 3     | Fisch & Fleisch  |
| 4     | Brot & Backwaren |
| 5     | Trockenware      |
| 6     | Getränke         |
| 7     | Tiefkühl         |
| 8     | Süßes & Snacks   |
| –     | Drogerie         |
| –     | Haushalt         |
| last  | Sonstiges        |
Eleven shelves. "Drogerie" and "Haushalt" both come after "Süßes & Snacks" and before "Sonstiges"; no source fixes their order to each other.

### K18 – Unknown product goes to "Sonstiges"
Source: mocks 4, 5 ("Landet unter Sonstiges, Regal später wählbar"), 8c ("kommt unter Sonstiges").
Given: I add free text that is not in the catalog, e.g. "Tahini", and no shelf is remembered for it.
When: it lands on the list.
Then: it stands under "Sonstiges".

### K19 – Choosing a shelf
Source: mock 6; mock 4 ("Regal zuordnen"); mock 7c (row "Regal"); issue #968 (Baustein 4, 5).
Given: "Tahini" stands under "Sonstiges".
When: I open "Regal" in its details.
Then: a picker asks "Wo steht Tahini?", lists the shelves of K17 and says "Die Wahl gilt ab jetzt für jeden Tahini-Eintrag in deinem Haushalt."

### K20 – A chosen shelf moves the tile
Source: mock 6; issue #968 (Baustein 4 "Regal zuordnen").
Given: the picker for "Tahini" is open.
When: I pick "Trockenware" and confirm with "Für Tahini merken".
Then: "Tahini" stands under "Trockenware".

### K21 – A chosen shelf is remembered for the name in the household
Source: mock 6; issue #968 ("eigene Wahl wird pro Artikelname im Haushalt gemerkt").
Given: I picked "Trockenware" for "Tahini" and the entry is gone from the list.
When: anyone in the household adds "Tahini" again.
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
Source: mock 2 ("2 mi", "Menge erkannt: 2×", "+ 2×"); mock 1 (field hint "z. B. „2 Milch“"); mock 5 ("ban").
| Typed     | Expected                                                       |
| --------- | -------------------------------------------------------------- |
| 2 mi      | line "Menge erkannt: 2×"; each hit adds with "+ 2×"; search term "mi" |
| 2 Milch   | adds "Milch" with quantity 2                                    |
| ban       | no recognized quantity; search term "ban"                      |
No source fixes other forms ("2x Milch", "Milch 2", "0 Milch"); see questions and gaps.

### K26 – Hits come from favorites, receipts, the Vorrat and the catalog
Source: issue #968 (Baustein 3: "Treffern aus Favoriten, Belegen, Vorrat, Katalog"); mocks 2, 5.
| Hit kind            | Example from the mocks                         | Line under the name                      |
| ------------------- | ---------------------------------------------- | ---------------------------------------- |
| Favorite            | Milch, Berchtesgadener                         | Berchtesgadener · Favorit                |
| Bought before       | Mineralwasser, Gerolsteiner                    | Gerolsteiner · 4× gekauft                |
| Used up in the Vorrat | Miso-Paste                                   | Im Vorrat aufgebraucht                   |
| Catalog             | Bananen                                        | its shelf, e.g. Obst & Gemüse            |

### K27 – How hits match and in which order they stand
Source: user decision 2026-11-15 (phone test of "2 mi": catalog hit should lead; the free-text row belongs last; match word starts only); mocks 2, 5 (free-text row last, catalog hit first); user decision 2026-11-16 (catalog names in plural).
| Typed | Expected                                                                                   |
| ----- | ------------------------------------------------------------------------------------------ |
| mi    | "Milch", "Mineralwasser", "Miso-Paste" match (the word starts with "mi")                   |
| mi    | "Yunmi" does not match ("mi" only inside the word)                                        |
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
Source: user decision 2026-11-15 ("Recipe adds keep the amount in the name („1 mittlere Zwiebel“) → clean name, amount as note"); user decision 2026-11-17 (split of "1 mittlere Zwiebel"; the catalog name wins, K58; the count of pieces in the line is the quantity, K59).
When I put the missing ingredients of a recipe on the list, and the catalog has "Zwiebeln":
| Recipe line        | Entry on the list                        |
| ------------------ | ---------------------------------------- |
| 1 mittlere Zwiebel | Zwiebeln, note "1 mittlere", quantity 1× |
Two recipes with the same ingredient: K59. Lines whose number is not a count of pieces ("200 g Karotten") and lines without an amount are not decided (see questions).

### K35 – Plan and recipe adds carry the plan note
Source: user decision 2026-11-15 (adds from the plan and from the ingredient check get the note "Für Mo · Mittagessen").
Given: a recipe is planned for Monday lunch and an ingredient is missing.
When: I put the missing ingredients on the list.
Then: the entry shows the note "Für Mo · Mittagessen".

## Import

### K36 – Import a list as text
Source: issue #968 (decision 5); mock 8a.
Given: the page "Liste importieren" is open on "Text einfügen".
When: I paste a list and tap "Mit KI auslesen".
Then: the review page "Erkannte Artikel" opens; nothing is on the list yet.

### K37 – Import a list from a photo
Source: issue #968 (decision 5); mock 8b.
Given: the page "Liste importieren" is open on "Zettel scannen".
When: I take a photo of a handwritten list or pick one from the gallery.
Then: the review page "Erkannte Artikel" opens with what was read; nothing is on the list yet.
Phone only: camera, gallery and reading handwriting.

### K38 – The import page says the AI reads the list
Source: mocks 8a, 8b.
Given: the page "Liste importieren" is open.
Then: on "Text einfügen" it says "Die KI liest Artikel, Mengen und Regale heraus, wie beim Rezept.", and on "Zettel scannen" it says "Nach dem Foto prüfst du, was sie erkannt hat."

### K39 – What the review shows for a pasted list
Source: mocks 8a and 8c; issue #968 ("Mengen mit Einheit („500 g“, „Dose“) landen vorerst als Notiz").
| Line in the pasted text | Row on the review page                                  |
| ----------------------- | ------------------------------------------------------- |
| - 2x Paprika (rot)      | Paprika, rot · Obst & Gemüse · 2×                       |
| - 1 Gurke               | Gurke · Obst & Gemüse · 1×                              |
| - 500 g Hackfleisch     | Hackfleisch · Fisch & Fleisch · Notiz: 500 g · 1×       |
| - 1 Dose gehackte Tomaten | Gehackte Tomaten · Trockenware · Notiz: Dose · 1×     |
| - 3 Zwiebeln            | Zwiebeln · Obst & Gemüse · 3×                           |
| - Kreuzkümmel           | Kreuzkümmel · Trockenware · 1×                          |
| - Tahini                | Tahini · "Nicht im Katalog · kommt unter Sonstiges" · 1× |
| Hier ist deine Einkaufsliste für die Woche: | no row; listed under "3 Zeilen überlesen:" |
| **Gemüse**              | no row; listed under "3 Zeilen überlesen:"               |
| Für die Soße:           | no row; listed under "3 Zeilen überlesen:"               |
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
Source: issue #968 (decision 3, Baustein 6); mock 3; mocks 7a, 9b ("Fertig").
Given: "Hackfleisch" 1×, "Brot" 2× and "Spülmittel" 1× are under "Im Wagen", and 6 entries are open.
When: I tap "Fertig".
Then: the page "Einkauf abschließen" shows "3 Artikel erledigt", lists the three with 1×, 2×, 1×, and says "6 Artikel bleiben offen".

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
| Beide    | both, under one set of shelves | Beide Listen zusammen, für einen Gang durch den Laden. | Artikel hinzufügen       |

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

### K55 – The list is sorted by shelves only
Source: user decision 2026-11-17 ("wüsste nicht nach was man noch sortieren soll").
Given: I open the list.
Then: open entries stand under their shelves in the order of K17.
Must not: an A–Z order, or any control to pick another sort order.

### K56 – Search when adding forgives typos
Source: user decision 2026-11-17 (typos forgiven; one typo per word, typo hits after exact hits, two typos not forgiven).
One typo per word is forgiven; two typos in a word are not. Hits found through a typo stand after the exact hits (K27), and still above the row that adds the text as typed.
| Catalog has          | Typed          | Expected                                                        |
| -------------------- | -------------- | --------------------------------------------------------------- |
| Bananen              | Banna          | "Bananen" is among the hits                                     |
| Bananen              | Bonone         | "Bananen" is not among the hits (two typos)                     |
| Gehackte Tomaten     | Gehakte Tomatn | "Gehackte Tomaten" is among the hits (one typo in each word)    |
| Salz, Salat          | Salz           | "Salz" stands first; "Salat" (one letter off) stands after it   |
What counts as one typo beyond these examples (e.g. two swapped letters) is not decided.

### K57 – The add sheet shows tiles only
Source: user decision 2026-11-17 ("ja, weg damit").
Given: the add sheet is open.
Then: it shows its items as tiles.
Must not: a switch between "Kacheln" and "Liste", or a list view.

### K58 – A recipe ingredient takes the catalog name
Source: user decision 2026-11-17.
Given: the catalog has "Zwiebeln", and a recipe asks for "1 mittlere Zwiebel".
When: I put the missing ingredients of the recipe on the list.
Then: there is one entry "Zwiebeln".
Must not: an entry "Zwiebel" beside "Zwiebeln".
What happens when "Zwiebeln" is already on the list from a manual add (quantity, note) is not decided (see questions).

### K59 – Two recipes with the same ingredient add up
Source: user decision 2026-11-17.
Given: the catalog has "Zwiebeln"; one recipe asks for "1 mittlere Zwiebel", another for "2 kleine Zwiebeln".
When: I put the missing ingredients of both recipes on the list.
Then: there is one entry "Zwiebeln" with the note "1 mittlere, 2 kleine" and quantity 3×.
Must not: two entries, or quantity 2× (one per recipe).
