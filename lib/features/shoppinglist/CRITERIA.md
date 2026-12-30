# Shopping list – acceptance criteria

Feature: the shopping list rebuild, issue #968 (bundles #299, #943, #967),
then faster adding, issue #943, and favorites at the bottom, issue #997.
Since 2026-12-22: the list as "Zuhause" and "Im Laden", issue #1068 (shelves,
cart, the finish page and the tab "Vorschläge" go). The criteria of #1068 are
K100 and on; the older criteria below are kept, changed or retired so that
none contradicts them.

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
- Issue #1068 with its comments up to 2026-12-22, cited as "issue #1068
  (date)". Its user decisions of 2026-12-12, 2026-12-16, 2026-12-20,
  2026-12-21 and 2026-12-22 (the answers to the criteria questions: plan
  needs under "Geht aus", asking before a favorite with an amount goes,
  deleting under "Zuletzt verwendet", deleting the stored shelf choices)
  are cited as "user decision <date> (#1068)". Proposals the session told
  the user on 2026-12-22 are cited as "proposal 2026-12-22 of the session,
  told to the user". Later decisions
  replace earlier ones: mock B (2026-12-21) drops the three-dot button on the
  tile, the tab bar, the three-column tiles and "N offen" at the far right;
  „schneide lange namen ab“ (2026-12-20) replaces the "show whole" of K95 for
  names. Lines the issue marks as the session's own findings or proposals
  are not sources.
- Mock B "Zuhause / Im Laden" of 2026-12-21
  (https://claude.ai/artifact/U2r4vWA1RosKnUnJCzSwmd, row „Neu gedacht, nur
  aus dem Spec“), picked by the user 2026-12-21, with the handle on the tray
  confirmed the same day („top top top!“), cited as "mock B".
- The phone prototype of #1068, commit 5fd2872e8 on
  `play/1068-list-without-shelves-and-cart`, approved by the user on the
  phone on 2026-12-22 („passt so, mach jetzt die kriterien daraus“), cited
  as "prototype 2026-12-22", with the phone screenshot or render where one
  shows it. The approval covers only what the user could see and try on the
  phone; what only its code does is a proposal here or an open question.
  User findings on the phone of 2026-12-22 (issue #1068 comments 10:22 and
  10:27) are cited as "user finding 2026-12-22".
- Orchestrator rule of 2026-12-21 (#1068): the live template
  `shopping-list-import-template` is not changed. Its first part (the 34
  old item icons and their mapping from the name stay for #967) is void
  since #967 (commit f84a5cca6) gives recipe lines the drawn icons: the old
  icons go with the shelves (proposal 2026-12-22 of the session, user may
  object). The catalog names and the name lookup stay (K26, K58, K123).
- Mock A of the canvas "Regelmäßig kaufen, neu" of 2026-12-23 (one of three
  drawn after the phone test of 2026-12-23, where the user said of the old
  window „10e sieht kacke aus“ and „eingabefelder sollen appweit nicht mehr
  mit nur einem strich dargestellt werden“), cited as "mock A 2026-12-23".
  The session told the user it builds A unless they object; it is the
  session's choice, the user may object. Its sample item "Butter" and its
  sample date (today 23 December 2026) are not sources.

Not sources: the building session's own choices, the slice plan's verdict, the
code, and the tests. Behaviors that only those decide are not written here;
they are open questions, marked "Not decided:".

How texts are checked: a test compares the words of a text, not its case. The
mocks draw headings in capitals by styling; that is look, not text.

Words used from K100 on: "the list" is the open entries of the view picked
(K47); "Zuhause" and "Im Laden" are the two states of the page (K100); "the
tray" is the panel at the foot of "Zuhause" with the input (K114); "Zuletzt
verwendet" is the entries ticked off (K115). An entry under "Zuletzt
verwendet" is not on the list. "The stand-in" is what an item without a
photo shows by `lib/core/widgets/CRITERIA.md` G1 and G2 (#967): its drawn
icon, else, as the last step, the first letter of its name. A test of #1068
asserts the letter only for a name that has no icon (e.g. the fake icon
server answers "nothing fits").

K97–K99 are the criteria of #967 (drawn icons, section "Drawn icons on the
list (#967)"); #1068 starts at K100. Both are in this file: K97 and K99 are
worded for the new page (the tray in place of the add line), and K98 is
retired because shelves go; the changed row of K7 went with K7.

## The list

### K1 – A tap on a tile ticks it off
Retired 2026-12-22: at home a tap on a tile opens its details (K105); ticking
off happens only "Im Laden" (K108) (mock B; prototype 2026-12-22).

### K2 – Ticking off keeps the quantity
Retired 2026-12-22: "Im Wagen" is gone (user decision 2026-12-16 (#1068)).
What ticking off keeps: K109 ("Zurückholen" keeps everything) and K117 (put
back from "Zuletzt verwendet" comes without the old amount).

### K3 – A just-ticked tile shows a check mark before it moves
Retired 2026-12-22: replaced by K108 (the circle of the row in "Im Laden").

### K4 – A chip under "Im Wagen" takes an entry back
Retired 2026-12-22: the cart goes (user decision 2026-12-16 (#1068)); taking
back is K109.

### K5 – Chip label under "Im Wagen"
Retired 2026-12-22: the cart goes (user decision 2026-12-16 (#1068)).

### K6 – Progress instead of key figures
Retired 2026-12-22: the cart goes; the count is "N offen" under the title
(K100; mock B).

### K7 – A tile shows the icon of its shelf, the name, brand and count
Retired 2026-12-22: shelves go (user decision 2026-12-20 (#1068)); what a
tile shows is K102.

### K8 – Hint on how to use the tiles
Retired 2026-12-22: the progress line goes (K6); the hint "Im Laden" is K108.

### K9 – A tap opens the details of an entry
Source: user decision 2026-11-14 ("details by long press"); issue #968 (Baustein 5); mock 7c; user decisions 2026-11-25 ("In den Wagen" goes; "Dauerauftrag" stays; a favorite is made with "Als Favorit speichern" in this sheet); user decision 2026-12-20 (#1068) (idea 9: a note in the sheet); mock B ("oben antippen öffnet das Ändern-Sheet"); prototype 2026-12-22 (render 06_sheet); user decision 2026-12-23: the row is named „Regelmäßig kaufen“. Changed 2026-11-25. Changed 2026-12-22: a tap at home opens the sheet (no long press), the row "Regal" goes, the note field and "Fertig" come.
Given: an open entry "Milch", brand "Berchtesgadener", quantity 2, not a favorite.
When: on "Zuhause" I tap its tile.
Then: a sheet opens with the name "Milch", the brand "Berchtesgadener", the quantity 2 with "−" and "+", the note field of K106, the row "Regelmäßig kaufen", the button "Als Favorit speichern", the action "Von der Liste nehmen" and the button "Fertig".
Must not: an action "In den Wagen" or a row "Regal" in this sheet.
How the sheet closes: K72.
At large text the top of this sheet shows the picture above and the name,
brand and note over the full width, so that no word breaks inside without a
hyphen (Changed 2026-12-23; source: rendered pictures of the session, proposal 2026-12-23, user may object: „Protei/nkorn“).

### K10 – Changing the quantity in the details
Source: mock 7c; issue #968 (Baustein 5). Changed 2026-12-22: the tile shows the amount line of K102.
Given: the details of "Milch" with quantity 2 are open.
When: I tap "+".
Then: the sheet shows 3, and the tile of "Milch" shows "3×".

### K11 – "In den Wagen" in the details ticks the entry off
Retired 2026-11-25: the user dropped "In den Wagen" from the long-press sheet, because a tap on the tile already ticks it off (K1, K9).

### K12 – "Von der Liste nehmen" removes the entry
Source: mock 7c. Changed 2026-12-17 (Rückfrage vor Datenverlust, K96):
"Von der Liste nehmen" asks first; the entry goes after the row in that
question. Changed 2026-12-22: no cart any more.
Given: the details of an open entry "Eier" are open.
When: I tap "Von der Liste nehmen", then the button "Von der Liste nehmen"
in the question (K96).
Then: "Eier" is not on the list, and it does not stand under "Zuletzt
verwendet" either (proposal 2026-12-22, user may object).

### K13 – Favorite and standing order in the details
Source: mock 7c; issue #968 (Baustein 5); user decision 2026-11-17 (the favorite sentence is dropped; the mock's exact wording is not a decision); user decisions 2026-11-25 (favorite by "Als Favorit speichern", K73). Changed 2026-11-25: the row "Favorit" became the button of K9 and K73.
Given: the details of "Milch" are open; "Milch" has a standing order of 2 pieces every 7 days, next due on 17 November.
Then: the row "Regelmäßig kaufen" shows the amount "2 Stück", the interval "jede Woche" and the next date as day and month "17.11.", and there is the button "Als Favorit speichern".
The interval in the row uses the words of the picks of K139 (Changed 2026-12-23; source: the session's decision 2026-12-23, user may object; mock A 2026-12-23; phone test finding of #1063 of 2026-12-23: "alle 7 / Tage" broke in the row):
| Days stored | The row reads   |
| ----------- | --------------- |
| 1           | jeden Tag       |
| 7           | jede Woche      |
| 10          | alle 10 Tage    |
| 14          | alle 2 Wochen   |
| 28          | alle 4 Wochen   |
| 365         | alle 365 Tage   |
At the normal text size an amount and its word ("2 Stück"), the interval ("alle 2 Wochen", "alle 10 Tage") and the date ("17.11.") never break across two lines; the row may wrap only between these parts.
Must not: "alle 7 Tage", "alle 14 Tage", "alle 28 Tage" or "alle 1 Tage" in the row.
Must not: the sentence "Bleibt gespeichert, auch wenn die Liste leer ist".
Not decided: the exact words and layout of the row around these parts (mock 7c: "2 Stück alle 7 Tage · nächster Termin 17.11."): capital letters, a colon, whether a year follows the date.
A tap on the row opens the window "Regelmäßig kaufen" of K139, where the standing order is set, changed or ended; after "Speichern" there, the row shows the new values (Changed 2026-12-23: the old window with "Intervall in Tagen" goes; source: mock A 2026-12-23).
„Nächster Termin:“ and its date stay together on one line; only where that
is wider than the row (large text) „Nächster“ may stand above „Termin: 2.1.“
(Changed 2026-12-23; source: rendered pictures of the session, proposal 2026-12-23, user may object: the date stood alone in the second line).

### K14 – An entry from the plan shows when it is needed
Source: mocks 1, 4 ("Für Mi · Frühstück", "Für Do · Abendessen"); user decision 2026-11-15 (plan and recipe adds carry the plan note); mock B (the tile at home shows the amount under the name); prototype 2026-12-22 (screenshot 07, render 22). Changed 2026-12-22: the plan note stands "Im Laden" only.
Given: I put a missing ingredient on the list from a meal planned for Wednesday breakfast.
When: it lands on the list.
Then: "Im Laden" its row shows "Für Mi · Frühstück" under the name (K107); its tile on "Zuhause" does not.
Changed 2026-12-29 (diary GP16): for a plan without a meal the row says only "Für Mi".

## Shelves

### K15 – Open entries stand under shelf headings in shop order
Retired 2026-12-22: shelves go completely (user decision 2026-12-20 (#1068)); the order is K101.

### K16 – A shelf without open entries has no heading
Retired 2026-12-22: shelves go (user decision 2026-12-20 (#1068)).

### K17 – The shelves and their order
Retired 2026-12-22: shelves go (user decision 2026-12-20 (#1068)).

### K18 – Unknown product goes to "Sonstiges"
Retired 2026-12-22: shelves go (user decision 2026-12-20 (#1068)).

### K19 – Choosing a shelf
Retired 2026-12-22: shelves go (user decision 2026-12-20 (#1068)).

### K20 – A chosen shelf moves the tile
Retired 2026-12-22: shelves go (user decision 2026-12-20 (#1068)).

### K21 – A chosen shelf is remembered for the name in the household
Retired 2026-12-22: shelves go (user decision 2026-12-20 (#1068)). What
happens to the stored choices: K130.

## Adding

### K22 – The add line stays open after each add
Retired 2026-12-22: the add line becomes the input of the tray (K114, K122;
mock B). The row "+ Bananen" above the input goes (prototype 2026-12-22).

### K23 – A tap on "+ Bananen" above the input takes the add back
Retired 2026-12-22: the row "+ Bananen" goes (mock B; prototype
2026-12-22); an add is taken back by "Von der Liste nehmen" in its details
(K12).

### K24 – × closes the add line
Retired 2026-12-22: the tray stays at the foot of "Zuhause" (K114); there is
no add line to close.

### K25 – A leading number becomes the quantity
Retired 2026-12-22: replaced by K123 (a count in front or at the end, an
amount as the note; user decision 2026-12-20 (#1068), idea 1).

### K26 – Hits come from favorites, receipts, the Vorrat and the catalog
Source: issue #968 (Baustein 3: "Treffern aus Favoriten, Belegen, Vorrat, Katalog"); mocks 2, 5; mock B (hits as tiles in the tray); prototype 2026-12-22 (screenshot 11: hits "Äpfel", "Apfelsaft", "Apfelschorle", "Apfel Pink Lady", "Granatapfel" with no line, "Apfel" with "neu"; render 08). Changed 2026-12-22: hits are tiles; the line under the name is the brand, or "neu" (K122); the words "Favorit", "4× gekauft" and "Im Vorrat aufgebraucht" of the user decision 2026-11-17 and the shelf no longer stand under a hit (the user approved the prototype without them).
| Hit kind              | Example                         | Line under the name |
| --------------------- | ------------------------------- | ------------------- |
| Favorite              | Milch, Berchtesgadener          | Berchtesgadener     |
| Bought before         | Mineralwasser, Gerolsteiner     | Gerolsteiner        |
| Used up in the Vorrat | Miso-Paste, no brand            | nothing             |
| Catalog               | Bananen                         | nothing             |
| The typed text, when no product has that name (K122) | Zaubertrank | neu |
Until the Vorrat items and the plan needs have both loaded once, typing offers no hits from the Vorrat yet, while favorites, ticked entries and the catalog show at once; when they load again later, the known hits stay (proposal 2026-12-22 of the session after the review, user may object).
Must not: a shelf name or a shelf icon on a hit.

### K27 – How hits match and in which order they stand
Source: user decision 2026-11-15 (phone test of "2 mi": catalog hit should lead; the free-text row belongs last); user decision 2026-11-17 (word starts only for one or two typed letters, inside-word hits from three letters on, word-start hits first; replaces "match word starts only" of 2026-11-15); mocks 2, 5 (free-text row last, catalog hit first); user decision 2026-11-16 (catalog names in plural). Changed 2026-12-22: the free-text row is the tile "neu" (K122).
With one or two typed letters, only word starts match. From three typed letters on, a hit inside a word counts too, and word-start hits stand before inside-word hits.
| Typed | Expected                                                                                   |
| ----- | ------------------------------------------------------------------------------------------ |
| mi    | "Milch", "Mineralwasser", "Miso-Paste" match (the word starts with "mi")                   |
| mi    | "Yunmi" does not match ("mi" only inside the word, two letters)                            |
| an    | "Bananen" does not match ("an" only inside the word, two letters)                          |
| ana   | "Bananen" matches ("ana" inside the word, three letters)                                   |
| ana   | "Ananas" (word start) stands above "Bananen" (inside the word)                             |
| mi    | the catalog hit "Milch" stands before branded products such as "Nesquick" or "Kit Kat"     |
| mi    | the tile "neu" that adds "mi" as typed stands last, after all hits                         |
| ban   | the catalog hit "Bananen" stands first                                                     |
Typos are forgiven on top of this (K56).

### K28 – "Mehr aus" chips under a catalog hit
Retired 2026-11-25: the user dropped the "Mehr aus …" chips (user decision 2026-11-25: „weg“).

### K29 – With an empty input the add line offers favorites and suggestions
Retired 2026-12-22: with an empty input the tray shows its three tabs
(K114–K119; mock B).

### K30 – Free text is added as typed
Source: mocks 2, 5; mock B ("der getippte Name steht als „neu“ am Ende"). Changed 2026-12-22: the tile "neu"; no shelf.
Given: I type "ban".
When: I tap the tile "ban" with the line "neu".
Then: an entry "ban" is on the list, as the newest (K101).

## Suggestions

### K31 – Suggestions come from the Vorrat
Retired 2026-12-22: the tab "Vorschläge" goes (user decision 2026-12-20
(#1068)); Vorrat items that run out stand under "Geht aus" and "Zuletzt
verwendet" (K115, K118).

### K32 – × sends a suggestion to the end of the queue
Retired 2026-12-22: the tab "Vorschläge" goes (user decision 2026-12-20
(#1068)); tray tiles have no × (mock B).

### K33 – A tap on a suggestion puts it on the list
Retired 2026-12-22: replaced by K118 (a tap on a tile under "Geht aus").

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
| 1 1/2 EL 1 Dose Mais | Mais, note "1 1/2 EL, 1 Dose", quantity 1× |
| 1 1/2 TL Zucker    | Zucker, note "1 1/2 TL", quantity 1×     |
| 2 ½ Tassen Mehl    | Mehl, note "2 ½ Tassen", quantity 1×     |
| 200g Mehl          | Mehl, note "200 g", quantity 1× (as "200 g Mehl"; source: decision of the session 2026-12-23 for K123, user may object) |
Source of the last three rows: reviewer finding of 2026-12-05 on the second-amount rule, proposal 2026-12-22, user may object. A mixed number ("1 1/2", "2 ½") is one amount, and it goes whole into the note; it is never split into a quantity and a rest of the name. Must not: an entry "1/2 TL Zucker" or "½ Tassen Mehl", or quantity 2× from "2 ½ Tassen Mehl".
Two recipes with the same ingredient: K59. The same item already on the list: K58.
The pinch row: phone test finding F16 and user decision 2026-12-05 (on "Soll ‚1 Prise Salz' auf der Liste als ‚Salz' mit der Notiz ‚1 Prise' stehen?": „Ja, sauberer Name"). Must not: an amount stays in the name, e.g. an entry "1 Prise Salz".
Not decided: lines without an amount.
A line with two amounts: user decision 2026-12-05 (on the open question of PR #1022: "Die Notiz soll auch das Gewicht zeigen, also beide Mengen"). The note keeps both amounts in the order of the line, joined by a comma. Changed 2026-12-05: before, the note kept only the amount next to the product ("1 Prise") and dropped the weight. Must not: the weight is missing from the note. When the entry is on the list already (K58), the note takes in only the amounts it does not name yet: "1 g, 1 Prise" added twice stays "1 g, 1 Prise".
Not decided: a bare count in front of a second amount ("2 400 g Dosen Tomaten"); the code takes the count as the quantity (2×) and "400 g Dosen" as the note.

### K35 – Plan and recipe adds carry the plan note
Source: user decision 2026-11-15 (adds from the plan and from the ingredient check get the note "Für Mo · Mittagessen"). Changed 2026-12-22: where the note shows is K14.
Given: a recipe is planned for Monday lunch and an ingredient is missing.
When: I put the missing ingredients on the list.
Then: "Im Laden" the entry shows "Für Mo · Mittagessen" under its name.

## Import

### K36 – Import a list as text
Source: issue #968 (decision 5); mock 8a ("Mit KI auslesen"); criteria note 2026-11-16 (K10). Changed 2026-12-22: the import opens from the tray (K114).
Given: the page "Liste importieren" is open on "Text einfügen".
When: I paste a list and tap "Mit KI auslesen".
Then: the review page "Erkannte Artikel" opens; nothing is on the list yet.
Look of the text field on the import page (Changed 2026-12-23; source: user
decision 2026-12-23/24 on the input fields, canvas „Eingabefelder“, variant 1,
relayed by the orchestrator): the form of the note field of K106, which is
theme F1 to F3 since 2026-12-27. Must not: a field with only a line under its
text.

### K37 – Import a list from a photo
Source: issue #968 (decision 5); mock 8b.
Given: the page "Liste importieren" is open on "Zettel scannen".
When: I take a photo of a handwritten list or pick one from the gallery.
Then: the review page "Erkannte Artikel" opens with what was read; nothing is on the list yet.
Phone only: camera, gallery and reading handwriting.

### K38 – The import page says what is read
Source: mocks 8a, 8b; user decision 2026-11-17 (the app speaks as "wir"; the text-mode sentence; the mock's exact wording around it is not a decision); user decision 2026-12-20 (#1068) (shelves go everywhere). Changed 2026-12-22: "und Regale" goes from the sentence; the new words are a proposal 2026-12-22, user may object.
Given: the page "Liste importieren" is open.
Then: on "Text einfügen" it says "Wir lesen Artikel und Mengen heraus"; on "Zettel scannen" it says that after the photo I check what was read.
Fixed: the words "Wir lesen Artikel und Mengen heraus" in text mode; the meaning of the scan-mode sentence.
Must not: the word "Regale" or "Regal" on the import page.
Not decided: what stands before or after those words in text mode (mock 8a goes on ", wie beim Rezept."); the exact words of the scan-mode sentence (mock 8b: "Nach dem Foto prüfst du, was sie erkannt hat.", where "sie" is the AI, which the "wir" voice replaces).

### K39 – What the review shows for a pasted list
Source: mocks 8a and 8c; issue #968 ("Mengen mit Einheit („500 g“, „Dose“) landen vorerst als Notiz"); user decision 2026-12-20 (#1068) (shelves go everywhere). Example name changed 2026-11-17: the mocks use "Tahini", which the catalog knows. Changed 2026-12-22: no shelf in the rows.
| Line in the pasted text | Row on the review page                                  |
| ----------------------- | ------------------------------------------------------- |
| - 2x Paprika (rot)      | Paprika, rot · 2×                                       |
| - 1 Gurke               | Gurke · 1×                                              |
| - 500 g Hackfleisch     | Hackfleisch · Notiz: 500 g · 1×                         |
| - 1 Dose gehackte Tomaten | Gehackte Tomaten · Notiz: Dose · 1×                   |
| - 3 Zwiebeln            | Zwiebeln · 3×                                           |
| - Kreuzkümmel           | Kreuzkümmel · 1×                                        |
| - Zaubertrank           | Zaubertrank · 1×                                        |
| Hier ist deine Einkaufsliste für die Woche: | no row; listed under "3 Zeilen überlesen:" |
| **Gemüse**              | no row; listed under "3 Zeilen überlesen:"               |
| Für die Soße:           | no row; listed under "3 Zeilen überlesen:"               |
Must not: a shelf name, a shelf icon, or the words "Nicht im Katalog · kommt unter Sonstiges" in a row. A shelf that the reading still returns is ignored (orchestrator rule 2026-12-21: the live template stays as it is).
When I take the rows over, they stand on the list as its newest entries, in the order of the review page (proposal 2026-12-22, user may object).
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
Retired 2026-12-22: the finish page "Einkauf abschließen" goes (user decision 2026-12-12 (#1068)).

### K44 – Finishing removes the ticked entries only
Retired 2026-12-22: the finish page goes (user decision 2026-12-12 (#1068)); ticked entries stay under "Zuletzt verwendet" (K115).

### K45 – No receipt scan at the finish
Retired 2026-12-22: the finish page goes (user decision 2026-12-12 (#1068)). Still true: the shopping list offers no receipt scan and no matching of products to a receipt (user decision 2026-11-15).

### K46 – A ticked favorite stays a favorite
Retired 2026-12-22: the finish page goes; favorites stay under "Favoriten" whether on the list or not (K119).

## Household and private list

### K47 – Switch between "Haushalt", "Privat" and "Beide"
Source: issue #968 (decision 6, Baustein 8); mock 7d; prototype 2026-12-22 (render 19). Changed 2026-12-22: the counts are open entries; ticked ones do not count (the cart goes).
Given: I share a household with someone else; the household list holds 6 open entries and 2 ticked ones, my private list 3 open entries.
When: I open the list.
Then: a switch shows "Haushalt · 6", "Privat · 3" and "Beide · 9", above the recipe chips (K112), on "Zuhause" and "Im Laden".

### K48 – What each view shows and says
Source: mock 7d; user decision 2026-11-17 (K54); prototype 2026-12-22 (render 19). Changed 2026-12-22: the add buttons go; the input of the tray (K114) adds to the list named in the last column.
| View     | Entries shown             | Line under the switch                                     | The tray input adds to |
| -------- | ------------------------- | --------------------------------------------------------- | ---------------------- |
| Haushalt | household entries only    | Geteilt mit allen in deinem Haushalt.                     | the household list     |
| Privat   | my private entries only   | Nur du siehst diese Liste.                                | my private list        |
| Beide    | both, in one order (K101)  | Beide Listen zusammen, für einen Gang durch den Laden.    | the household list (K54) |
The same view holds for "Im Laden" and for the tiles of "Zuletzt verwendet" and "Favoriten" (proposal 2026-12-22, user may object: the tray shows what belongs to the view picked).
Must not: the buttons "Zum Haushalt hinzufügen", "Privat hinzufügen" or "Artikel hinzufügen".

### K49 – Private entries carry a lock in "Beide"
Source: mock 7d; prototype 2026-12-22. Changed 2026-12-22: tiles at home.
Given: "Deo" is on my private list and "Milch" on the household list.
When: I pick "Beide".
Then: on "Zuhause" the tile of "Deo" shows a lock; the tile of "Milch" does not.

### K50 – A private entry lands only on the private list
Source: issue #968 (decision 6); mock 7d. Changed 2026-12-22: added in the tray.
Given: the view "Privat" is picked.
When: I type "Proteinriegel" in the tray and press OK.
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
Then: the app opens on the shopping list, on "Zuhause" (K100).
Must not: an own tab for the list, or a long press on the Vorrat tab that opens it.
Phone only: launcher shortcut and pinning to the home screen.

### K53 – Open count on the cart icon in the Vorrat
Source: user decision 2026-11-14 ("open-count badge on the Vorrat cart icon").
Given: 6 entries are open on the list, and 3 more stand under "Zuletzt verwendet".
When: I open the Vorrat.
Then: its cart icon shows the badge 6.

## Decisions of 2026-11-17

### K54 – In "Beide" a new item goes to the household list
Source: user decision 2026-11-17; mock 7d. Changed 2026-12-22: added in the tray.
Given: I share a household, and the view "Beide" is picked.
When: I type "Joghurt" in the tray and press OK.
Then: "Joghurt" counts under "Haushalt", not under "Privat", and its tile in "Beide" shows no lock.
The same for a tile I tap in the tray in "Beide": it goes to the household list, unless it is my private entry put back from "Zuletzt verwendet", which stays private (proposal 2026-12-22, user may object).

### K55 – A button switches between "Nach Regal" and "A–Z"
Retired 2026-12-22: shelves go (user decision 2026-12-20 (#1068)); the list has one order, by the time of adding (K101; user decision 2026-12-20 (#1068)).

### K56 – Search when adding forgives typos
Source: user decision 2026-11-17 (typos forgiven; one typo per word, typo hits after exact hits, two typos not forgiven; two swapped neighboring letters count as one typo). Changed 2026-12-22: the free-text row is the tile "neu".
One typo per word is forgiven; two typos in a word are not. Hits found through a typo stand after the exact hits (K27), and still before the tile "neu" that adds the text as typed.
| Catalog has          | Typed          | Expected                                                        |
| -------------------- | -------------- | --------------------------------------------------------------- |
| Bananen              | Banna          | "Bananen" is among the hits                                     |
| Bananen              | Bonone         | "Bananen" is not among the hits (two typos)                     |
| Gehackte Tomaten     | Gehakte Tomatn | "Gehackte Tomaten" is among the hits (one typo in each word)    |
| Salz, Salat          | Salz           | "Salz" stands first; "Salat" (one letter off) stands after it   |
| Milch                | Mlich          | "Milch" is among the hits (two swapped neighboring letters are one typo) |
| Äpfel                | Äpfelmus       | "Äpfel" is not among the hits (three letters more is more than one typo) |
| Test (a favorite)    | Qqtest         | "Test" is not among the hits (two letters more is more than one typo) |
Source of the last two rows: K56's rule of one typo per word, applied to cases the code accepted (tester finding 2026-12-22); proposal 2026-12-22, user may object. Favorites, ticked entries and the Vorrat are searched by the same rule as the catalog.
Not decided: what counts as one typo beyond these examples.

### K57 – The add line shows its items as rows only
Retired 2026-12-22: the tray shows its items as tiles (mock B: "Kacheln wie in der Liste"; user decision 2026-12-20 (#1068): tiles under "Zuletzt verwendet", no chips).

### K58 – A recipe ingredient takes the catalog name and joins the entry on the list
Source: user decision 2026-11-17 (the catalog name wins; an entry from a manual add takes the recipe line in). Changed 2026-12-22: the open point about a ticked entry is decided (user decision 2026-12-20 (#1068)).
When I put the missing ingredients of a recipe that asks for "1 mittlere Zwiebel" on the list, and the catalog has "Zwiebeln":
| On the list before                       | Entry after                                  |
| ---------------------------------------- | -------------------------------------------- |
| nothing                                  | Zwiebeln, note "1 mittlere", quantity 1×     |
| Zwiebeln 2×, added by hand, no note      | Zwiebeln, note "1 mittlere", quantity 3×     |
| Zwiebeln 2×, ticked, under "Zuletzt verwendet", note "500 g" | Zwiebeln, note "1 mittlere", quantity 1×, on the list as the newest; gone from "Zuletzt verwendet" |
Must not: an entry "Zwiebel" beside "Zwiebeln", or a second entry "Zwiebeln".
A line without an addition raises the quantity too (user decision 2026-11-25, „Ja, erhöhen“: a line such as "2 Zwiebeln" raises the quantity when the item is already open on the list; before, it was skipped; the same source twice still does not double). When the recipe asks for "2 Zwiebeln":
| On the list before                                          | Entry after                    |
| ----------------------------------------------------------- | ------------------------------ |
| Zwiebeln 2×, open, added by hand, no note                    | Zwiebeln, no note, quantity 4× |
| Zwiebeln 2×, open, put there earlier from this same meal     | Zwiebeln, quantity 2× (unchanged) |
Must not: the line is skipped because "Zwiebeln" is already open on the list.
Source of the ticked row: user decision 2026-12-20 (#1068) (a ticked entry is off the list; what comes back on it is the newest); that the old note and quantity do not carry over: proposal 2026-12-22, user may object (as K117).
Not decided: what counts as "the same source" beyond the same meal, e.g. the same cooking run on another day.

### K59 – Two recipes with the same ingredient add up
Source: user decision 2026-11-17; user decision 2026-11-25 (the count of pieces comes from the recipe's structured line, amount with the unit "Stück", not from its text; no word list for size words, so it holds the same in every language; lines in g or ml and lines typed by hand stay as they are). Made precise 2026-11-25.
Given: the catalog has "Zwiebeln"; one recipe has the line "1 mittlere Zwiebel" with amount 1 and unit "Stück", another the line "2 kleine Zwiebeln" with amount 2 and unit "Stück".
When: I put the missing ingredients of both recipes on the list.
Then: there is one entry "Zwiebeln" with the note "1 mittlere, 2 kleine" and quantity 3×.
Must not: two entries, or quantity 2× (one per recipe).
The quantity is the sum of the amounts in "Stück" of the recipe lines; the words "mittlere" and "kleine" play no part in it (project rule: no word lists in matchers).
Lines in g or ml (K34: "200 g Karotten" gives 1× with the note "200 g") and lines typed by hand stay as before.
The recipe chips of such an entry: K113.
Not decided: the line of a missing ingredient of a prepared meal carries only text, with no amount and no unit; whether and how it counts toward the quantity is open.

## Added 2026-11-17 from the criteria note

### K60 – Suggestions have their own tab, not a strip on the list
Retired 2026-12-22: the tab "Vorschläge" goes (user decision 2026-12-20 (#1068)).

### K61 – The app never puts a Vorrat item on the list by itself
Source: criteria note 2026-11-16 (K8: "Die App wählt nie selbst einen Vorrat-Artikel aus"); user rule of 2026-11-13 (the app never picks a Vorrat item itself). Changed 2026-12-22: "Geht aus" and "Zuletzt verwendet" in place of the tab "Vorschläge".
Given: "Skyr" is used up in the Vorrat and stands under "Geht aus" and "Zuletzt verwendet" (K115, K118).
When: I open the list and do not tap it.
Then: "Skyr" is not on the list; it stands only in the tray.

### K62 – A suggestion from the meal plan keeps its note on the list
Retired 2026-12-22: the tab "Vorschläge" with the plan's suggestions goes (user decision 2026-12-20 (#1068)). What the plan needs now stands under "Geht aus" and keeps its note when tapped: K118 (user decision 2026-12-22 (#1068)).

### K63 – Tiles sit in three columns
Retired 2026-12-22: mock B has four tiles in a row (K103).

## Decisions of 2026-11-25 (#943 faster add, #997 favorites at the bottom)

### K64 – Three tabs at the bottom: "Liste", "Vorschläge", "Favoriten"
Retired 2026-12-22: mock B drops the tab bar; the tray has "Zuletzt verwendet", "Favoriten" and "Geht aus" (K114).

### K65 – "Für deinen Plan" comes first in "Vorschläge"
Retired 2026-12-22: the tab "Vorschläge" and shelves go (user decisions 2026-12-20 (#1068)). The plan's needs stand first under "Geht aus": K118.

### K66 – A tap on a favorite tile puts 1 on the list
Retired 2026-12-22: replaced by K119 (favorites stay in their tab and toggle; user decisions 2026-12-20 (#1068)).

### K67 – "Fertig" shows only while something is in the cart
Retired 2026-12-22: the cart and the finish page go (user decisions 2026-12-12 and 2026-12-16 (#1068)).

### K68 – "Artikel hinzufügen" grows into the add line
Retired 2026-12-22: the input is always in the tray (K114; mock B).

### K69 – Comma and Enter add the first hit
Source: user decisions 2026-11-25 (a comma separates items; at the comma the item lands on the list at once and the input waits for the next; comma or Enter takes the first hit of the search, "Banane" hits "Bananen" from the catalog; an own item only when there is no hit; solved through the existing search, no word list); live mock 2026-11-25; mock B ("OK nimmt den ersten Treffer (umrandet)"). Changed 2026-12-22: Enter is the OK key of the keyboard or the send button of the tray (K122); "+ Bananen" and "Sonstiges" go.
The first hit is the one that stands first by K27 and K56. When the catalog has "Bananen" and "Gurke" and nothing else matches:
| Typed in the tray              | Expected                                                                                   |
| ------------------------------ | ------------------------------------------------------------------------------------------ |
| "Banane,"                      | "Bananen" is on the list with quantity 1; the input is empty                               |
| "Banane, Gurke", then OK       | "Bananen" and "Gurke" are on the list, "Gurke" as the newest                               |
| "Banane", then OK              | "Bananen" is on the list; no entry "Banane"                                                |
| "Zaubertrank", then OK         | no hit: an own entry "Zaubertrank"                                                         |
| OK with an empty input         | nothing is added; the keyboard closes                                                      |
Must not: an entry "Banane" beside "Bananen". "Banane" finds "Bananen" through the search of K27, never through a list of word forms (project rule: no word lists in matchers).
Only a hit by K27 or K56 is taken: K122.

### K70 – While the add line is open, "Import" takes the place of the sort button in the head
Retired 2026-12-22: the import opens from the button beside the tray input (K114); the sort button goes (K55).

### K71 – Adding from another tab goes to "Liste" first
Retired 2026-12-22: the tabs go (K64).

### K72 – The details sheet applies at once
Source: user decisions 2026-11-25 (the amount sheet has no "Speichern"; plus and minus count at once; it closes by a tap beside it and by the × at the top right); live mock 2026-11-25; prototype 2026-12-22 (render 06_sheet: the button "Fertig"). Changed 2026-12-22: "Fertig" comes back as a third way to close; it saves nothing more than the other two.
Given: "Milch" with quantity 2 is on the list.
When: I tap its tile, tap "+" and then the × at the top right of the sheet.
Then: the sheet is closed and the tile of "Milch" shows "3×".
The same holds when I close the sheet by tapping beside it, and when I tap "Fertig".
Must not: a button "Speichern" in this sheet.
Given: "Skyr" stands in the tray and is not on the list (under "Geht aus", "Zuletzt verwendet" or "Favoriten").
When: I press and hold its tile, tap "+" twice and close the sheet with ×.
Then: "Skyr" is not on the list.
When: I press and hold it again, tap "+" twice and tap "Auf die Liste".
Then: "Skyr" is on the list with quantity 3, and the sheet is closed.
Source of this part: user decision 2026-11-25 (a tile not yet on the list gets on it only with "Auf die Liste", not with plus: „auf die liste“); live mock 2026-11-25 (the sheet starts at 1 and closes on "Auf die Liste"). The long press on a tray tile: K121.

### K73 – "Als Favorit speichern" keeps the sheet open
Source: user decisions 2026-11-25 (a favorite is still made by "Als Favorit speichern", no other way in the tab "Favoriten"; the sheet does not close on it); live mock 2026-11-25 (the button then reads "Favorit entfernen"); user decision 2026-12-20 (#1068) (favorites stay in their tab while on the list). Changed 2026-12-22: the sheet opens by a tap; the favorite shows under "Favoriten" at once.
Given: "Reis" with quantity 1 is on the list and is not a favorite.
When: I tap its tile and tap "Als Favorit speichern".
Then: the sheet stays open, and the button now reads "Favorit entfernen".
When: I tap "+" and close the sheet with ×.
Then: "Reis" has quantity 2 and is a favorite: it stands under "Favoriten" in the tray, with the check of K119.
Must not: a way of its own in the tab "Favoriten" to create a favorite (user 2026-11-25, asked „wie fügt man denn in favoriten ein?“, answered „ah über gedrückt halten“).

### K74 – What the list says when it is empty
Retired 2026-12-22: replaced by K111 (the texts on "Zuhause" and "Im Laden").

### K75 – Typing an item that is already on the list raises its quantity
Source: user decision 2026-11-25 (typing an item that is already on the list raises its quantity by 1, „wenn du selbst eintrippst macht man counter hoch“; no second entry, no other hit). Changed 2026-12-22: the open point about a ticked entry is K124.
Given: "Milch" with quantity 2 is open on the list, and the catalog also has "Milchreis".
When: I type "Milch" in the tray and press OK.
Then: "Milch" has quantity 3; there is one entry "Milch", and "Milchreis" is not on the list.
Must not: a second entry "Milch".
The same when the open entry has a brand, e.g. "Milch" by Weihenstephan (K87).
When "Milch" is ticked and stands under "Zuletzt verwendet": K124.

### K76 – "Geht aus" shows each item once, whatever the brand
Source: phone findings of the user 2026-11-25 (decision note): „vorschläge sind massiv überfüllt“, „item sind nicht zusammengefasst. räucherlachs von 3 unterschiedlichen marken, skyr in sämtlichen varianten, ganz viel magerquark von sämtlichen anbietern“, „4x lasagne“. Changed 2026-12-22: "Geht aus" and "Zuletzt verwendet" in place of the tab "Vorschläge".
Given: the Vorrat had "Räucherlachs" from 3 different brands, "Magerquark" from 4 different brands and "Lasagne" 4 times, all of them used up, and none of them is on the list or under "Zuletzt verwendet".
When: I open "Geht aus" in the tray, and then "Zuletzt verwendet".
Then: in each, "Räucherlachs", "Magerquark" and "Lasagne" stand as one tile each, and "Alle N" (K116) counts each of them once.
Must not: two tiles of the same item side by side, e.g. "Lasagne" four times.
Not decided: the name of the tile when the Vorrat items differ in more than the brand. Proposal of the building session (the decision note marks it as not yet confirmed): the catalog name under which the item would land on the list (K58).
Not decided: whether sorts become one tile, e.g. "Skyr Vanille" and "Skyr Natur" as one tile "Skyr".
Not decided: the line under the name (K118) of a merged tile. Proposal of the coordinator, not confirmed by the user: "Leer" only when no pack of any brand of the item is left in the Vorrat; otherwise "Fast leer", or no tile at all.
Not decided: which brand lands on the list when I tap a merged tile (K118). Proposal of the coordinator, not confirmed by the user: no brand.

### K77 – What I eat straight into the diary is never offered
Source: bug report of the user 2026-12-02 (every AI scan of a meal created a shopping suggestion); user decision 2026-12-02 („Ja, nie vorschlagen“ to the rule put to the user: only what was really put into the Vorrat, by receipt or "In den Vorrat", is suggested; what is eaten straight into the diary without keeping a rest never counts as used up). Changed 2026-12-22: "Geht aus" and "Zuletzt verwendet" in place of "Vorschläge" and the menu of the empty add line.
| What I did with "Lasagne", which is not on the list                                   | "Lasagne" under "Geht aus" as "Leer" | "Lasagne" under "Zuletzt verwendet" |
| ------------------------------------------------------------------------------------- | ------------------------------------ | ----------------------------------- |
| ate it straight into the diary from an AI estimate by photo, no rest kept             | no                                   | no                                  |
| ate it straight into the diary from an AI estimate by text, no rest kept              | no                                   | no                                  |
| ate it straight into the diary as a product from the search, no rest kept             | no                                   | no                                  |
| ate it straight into the diary after a barcode scan, not in the Vorrat, no rest kept  | no                                   | no                                  |
| put it into the Vorrat by receipt, then ate it all from the Vorrat                    | yes (K118)                           | yes (K115)                          |
| put it into the Vorrat with "In den Vorrat", then ate it all from the Vorrat          | yes (K118)                           | yes (K115)                          |
Must not: a tile in the tray created by eating something straight into the diary.
What I ate before this change is treated the same.
Source of this part: orchestrator decision of 2026-12-03 under the user's standing rule "no backward compatibility, old data is fixed by a temporary migration" (architecture.md §12); the user is informed and may object. It is not a direct user answer. Old Vorrat items carry no mark, so a one-time migration marks them: an old item counts as eaten straight into the diary when it was added by hand, not from a receipt, nothing of it is left, and it was used up at the moment it was added.
| Old Vorrat item of "Lasagne", from before this change, not on the list                   | "Lasagne" under "Geht aus" as "Leer" |
| ---------------------------------------------------------------------------------------- | ------------------------------------ |
| added by hand, no receipt, nothing left, used up at the moment it was added              | no                                   |
| added by hand, no receipt, nothing left, last use 30 seconds after adding                | no                                   |
| added by hand, no receipt, nothing left, last use at breakfast time, added in the evening | no                                  |
| added by hand, no receipt, nothing left, last use 2 minutes after adding                 | yes (K118)                           |
| added by hand, no receipt, nothing left, used up later than the moment it was added      | yes (K118)                           |
| added from a receipt, nothing left                                                       | yes (K118)                           |
| added by hand, no receipt, some of it still left                                         | not as "Leer" (not used up)          |
Known and accepted: food I really put into the Vorrat by hand and ate up completely at the same moment is no longer offered either.
"At the moment it was added" means: the last use is not later than one minute after the item was added. A last use before the adding time counts too (a meal logged for an earlier time of day or an earlier day carries that time). A last use later than one minute after adding means it was really stocked, and it stays offered (K118). Source: coordinator decision of 2026-12-03 (a small point the user leaves to the coordinator, "Decide small things yourself"; the user was told "in derselben Minute" in the question of 2026-12-02 and may object).
Not decided: when I keep a rest while eating straight into the diary and that rest is used up later. Proposal of the coordinator, not confirmed by the user: it then lay in the Vorrat and is offered.
The question "Auf die Einkaufsliste setzen?" for these cases: inventory criteria, K6.

### K78 – A product with a brand is not put on a shelf by a word in its name
Retired 2026-12-22: shelves go (user decision 2026-12-20 (#1068)).

## "Steht schon auf der Liste"

K79–K86 hold for every entry that is open on the list, on the household list.
An entry under "Zuletzt verwendet" is not on the list (user decision
2026-12-20 (#1068)). Not decided here: whether an entry on the private list
counts (open in inventory K5 and K75).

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
| Milch, no brand, ticked, under "Zuletzt verwendet" only | Milch, no brand | no            |
The same holds on every page of K80–K86; no page may answer one of these rows differently.
Source of the last row: user decision 2026-12-20 (#1068).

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
Source: user decision 2026-12-11 (brand) (the question named „überall“); K79. Changed 2026-12-22: "Für deinen Plan" in the tab "Vorschläge" becomes the plan need under "Geht aus" (K118; user decision 2026-12-22 (#1068)).
Given: tomorrow's plan needs "Milch", which the Vorrat knows as "Milch" by Weihenstephan and cannot cover, and "Milch" by Alpro is open on the list.
Then: "Milch" is not among the missing ingredients in any of these places:
| Place                                                                 | "Milch" shows |
| --------------------------------------------------------------------- | ------------- |
| the reminder about missing ingredients for tomorrow                   | no            |
| the plan needs under "Geht aus" (K118)                                | no            |
When "Milch" is not on the list in any brand, it shows in both places.
Changed 2026-12-27: the row "the dialog of missing ingredients right after I plan a recipe" goes; that dialog no longer comes after planning (cookbook_new P5; User 2026-12-27).
Must not: "Milch" shows in one place but not in another.
Phone only: the reminder is a notification; a test can check only the list of missing ingredients it is built from.

### K83 – The tray leaves out what is on the list in any brand
Source: user decision 2026-12-11 (brand); K76; K79. Changed 2026-12-22: "Geht aus" and "Zuletzt verwendet" in place of "Vorschläge".
Given: "Räucherlachs" by two brands is used up in the Vorrat, and "Räucherlachs" by a third brand is open on the list.
When: I open "Geht aus" and "Zuletzt verwendet" in the tray.
Then: no tile "Räucherlachs" stands in either, and "Alle N" (K116) does not count it.
Given: "Räucherlachs" without a brand is on the list instead.
Then: the same.
Given: a planned meal needs "Räucherlachs" too (K118).
Then: the same: no plan need "Räucherlachs" under "Geht aus".
"Favoriten" is the exception: a favorite stays there with a check (K119).

### K84 – The low-stock question does not come when the name is on the list
Source: user decision 2026-12-11 (brand) (the question's own example); inventory K1, K5; K79.
Given: "Milch" without a brand is open on the list.
When: an eat leaves "Milch" by Weihenstephan running low in the Vorrat.
Then: the question "Auf die Einkaufsliste setzen?" of inventory K1 does not come.
Given: "Milch" by Alpro is open on the list instead.
Then: the question does not come either.
Given: only "Milchreis" is on the list.
Then: the question comes.

### K85 – Typed hits and the tray decide "on the list" by the name
Source: user decision 2026-12-11 (brand); K79; K83. Changed 2026-12-22: the menu of the empty add line goes; its rule moves to the tray (K83) and stays for typed hits.
Given: "Milch" by Weihenstephan and "Skyr" by Ehrmann are used up in the Vorrat, and "Milch" by Alpro is open on the list.
When: I open "Zuletzt verwendet" and "Geht aus" with an empty input.
Then: the tile "Skyr" shows; no tile "Milch" shows, in any brand.
Given: "Milch" without a brand is on the list instead of "Milch" by Alpro.
Then: the same.
Not decided: whether typed hits leave out items already on the list (typing such an item raises it, K75).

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
Source: building session 2026-12-11 (merge) (re-decided the same day on the orchestrator's delegation, "Selbst entschieden", user may object; reason: K75 says an item on the list never gets a second entry, and user decision 2026-12-11 (brand) „Milch ist Milch. marke ist egal“); K40; K75; K79. Changed 2026-12-22: the open point about a ticked entry is K124.
| Open on the same list                       | I add                       | Afterwards on the list                              |
| ------------------------------------------- | --------------------------- | --------------------------------------------------- |
| Milch by Weihenstephan, 1                   | Milch by Weihenstephan, 1   | one entry Milch by Weihenstephan, 2                 |
| Milch by Weihenstephan, 1                   | Milch without brand, 1 (typed "Milch" + OK) | one entry Milch by Weihenstephan, 2 |
| Milch by Weihenstephan, 1                   | Milch by Alpro, 1           | one entry Milch by Weihenstephan, 2                 |
| Milch without brand, 1                      | Milch by Alpro, 1           | one entry Milch without brand, 2                    |
| Milch without brand, 2                      | Milch without brand, 1      | one entry Milch, 3 (K75)                            |
| Milch, 1, and Milch by Alpro, 1             | Milch by Alpro, 1           | Milch, 1, and Milch by Alpro, 2 (same brand wins)   |
| Milch by Alpro, 1, then Milch, 1 (in this order) | Milch by Weihenstephan, 1 | Milch by Alpro, 2, and Milch, 1 (no same brand: the first in list order) |
| Milch on the household list, 1              | Milch on my private list, 1 | two entries, one on each list                       |
The entry that is raised keeps its own name, brand, other details and its place in the order (K101); the brand of the added item is not stored. Quantities and units add up as they do when the brands are the same.
The same for "+1 dazu" of K40: the import reads "Milch", "Milch" by Weihenstephan with quantity 1 is open, I select the row and take it over → one entry "Milch" by Weihenstephan with quantity 2.
Must not: a second entry of a name that is already open on the same list.
Source of "keeps its place": proposal 2026-12-22, user may object.

### K88 – Opening the list never overwrites the stored list with a stale or empty one
Source: user decision 2026-12-11 (stale start).
When the list page opens, the app may store the household list again on its own (old entries brought into today's form, standing orders that are due again). Only a start that received the stored list and is still the current one may do so.
Given: the household list holds "Milch" and "Eier", stored in the old form that the app brings into today's form when the list opens.
When: the list page starts loading and, before it has finished, starts loading again (e.g. the household or the login changes while it loads).
Then: afterwards "Milch" and "Eier" are still stored on that household list; when the second start opens the same household, the page shows them.
The same when the first start never received the stored list: a start whose loading was stopped or replaced stores nothing, not even an unchanged list.
Must not: the household list is stored as empty, or as any list, by a start that was replaced or that never received the stored list.

## Product image on the tile (issue #1029)

### K89 – An entry put on the list from a Vorrat item shows that item's image in place of the stand-in
Source: issue #1029; user wish 2026-11-17 and 2026-12-05 (#997 comment); user decision 2026-12-16 (image source variant A: when an entry is put on the list from a Vorrat item, the entry keeps that item's image; the tile shows the kept image; the image stays when the Vorrat item is later used up or gone; an entry typed by hand gets no image; the tile does not look in the Vorrat by name when it shows); user decisions 2026-12-16 on the follow-up questions („Ja, Bild mitnehmen“: entries from suggestions, from hits "Im Vorrat aufgebraucht" and from "Für deinen Plan" take the image of their Vorrat item; „Ja, Bild übernehmen“: an entry without an image takes it when the same Vorrat item is put on again and the count rises; „Ja, mitändern“: a later or new image of the Vorrat item shows on the list too).
Changed 2026-12-16: was variant B (the tile looked in the Vorrat for an item of the same name and brand each time it showed), an assumption of the orchestrator 2026-12-09; the user picked variant A, then answered the three follow-up questions.
Changed 2026-12-22 (#1068): without an image the tile shows the stand-in (drawn icon, else the first letter; user decision 2026-12-20 (#1068), idea 3; prototype 2026-12-22, screenshot 01; core widgets G1) in place of the shelf icon; the tile under "Geht aus" takes the place of the tile in "Vorschläge"; the tiles of the tray and the rows "Im Laden" show the image too (prototype 2026-12-22, screenshots 01, 05, 07).
The entry stays tied to the Vorrat item it came from: while that item is in the Vorrat (used up included), the tile shows the item's current image; once the item is deleted, the tile keeps the last image it showed.
| How the open entry came onto the list                                                                 | Vorrat now                                              | Tile shows             |
| ----------------------------------------------------------------------------------------------------- | ------------------------------------------------------- | ---------------------- |
| from the Vorrat item "Vollmilch", brand "Weihenstephan", with an image, by its action to put it on the shopping list | unchanged                                | that image             |
| from that item by "Auf die Liste" in the question "Auf die Einkaufsliste setzen?" (inventory criteria) | unchanged                            | that image             |
| from the tile "Vollmilch" under "Geht aus" (K118), tap or long press and add; the tile comes from that item | unchanged                                    | that image             |
| from the typed hit "Vollmilch" that comes from that item (K26, K92)                                    | unchanged                                               | that image             |
| from that item by its action to put it on the shopping list                                           | the item is used up since                               | that image             |
| from that item by its action to put it on the shopping list                                           | the item is deleted since                               | that image             |
| from that item by its action to put it on the shopping list                                           | the item got a new image since                          | the new image          |
| from the Vorrat item "Vollmilch", brand "Weihenstephan", without an image                             | unchanged                                               | the stand-in (G1)      |
| from the Vorrat item "Vollmilch", brand "Weihenstephan", without an image                             | the item got an image since                             | that image             |
| from the Vorrat item "Vollmilch", brand "Weihenstephan", with an image that fails to load             | unchanged                                               | the stand-in (G1)      |
| typed by hand: "Vollmilch", brand "Weihenstephan"                                                     | "Vollmilch", brand "Weihenstephan", with an image       | the stand-in (G1), never that image |
| typed by hand: "Bananen" (K30)                                                                        | nothing named "Bananen"                                 | the stand-in (G1)      |
Given: "Vollmilch" by Weihenstephan is open on the list with count 1 and no image, because I typed it by hand.
When: I put the Vorrat item "Vollmilch" by Weihenstephan, which has an image, on the list again, and the count rises to 2.
Then: the tile shows that item's image; when the item later gets a new image, the tile shows the new one.
No screen reaches this case today: the item's action, the question, "Geht aus" and the plan needs all leave out foods already open on the list. The rule holds where an entry is merged when it is added, and it is tested there at unit level, not by an acceptance test (coordinator 2026-12-16).
Must not: the tile looks up an image in the Vorrat by name or brand for an entry that never came from a Vorrat item, e.g. a typed "Vollmilch" shows the image of the Vollmilch in the Vorrat.
Changed 2026-12-22 (#967, core widgets G1): a typed entry still never takes a Vorrat item's image by name; it may take the drawn icon of a same-named item in the household (G1, step 3), which is an icon, not the image (K97).
Source of the next line: proposal 2026-12-16, user may object. A tile "Fast leer" takes the image like a tile "Leer". What the plans need when it is offered in the reminder of a short plan (changed 2026-12-27: no longer after planning a recipe, cookbook_new P5) takes the image of the Vorrat item the plan uses. A need for an ingredient with no Vorrat item gets no image.
An entry put back from "Zuletzt verwendet" (K117) or a favorite put on again (K119) brings the image it had (prototype 2026-12-22, screenshot 05).
Source of the next lines: proposal 2026-12-23 of the session, user may object (storing a changed picture must not undo what another household member does at the same time, as in K131).
When the picture of a Vorrat item changed and I open the list, only the picture of the entries of that item is stored; every other entry, and everything else on those entries, stays as it is stored at that moment.
Given: "Milch" is on the list with the picture of its Vorrat item, and that picture was changed.
When: I open the list while my phone still knows an old state, and meanwhile another member's phone sets the quantity of "Milch" to 3, ticks "Eier", deletes "Brot" and adds "Salz".
Then: "Milch" has the new picture and quantity 3, "Eier" stays ticked, "Brot" stays gone, and "Salz" stays on the list, on both phones.
| Case                                                         | Expected                                                    |
| ------------------------------------------------------------ | ----------------------------------------------------------- |
| the other member deleted "Milch" meanwhile                    | "Milch" stays gone                                          |
| no connection when I open the list                            | nothing is stored, no message; the next opening with a connection stores it |
Must not: another member removes "Milch" while my phone stores its new picture, and "Milch" stays on the list because of that.
Phone only: how the image fills the tile and looks next to the name and amount.
Given: the Vorrat holds two "Vollmilch" by Weihenstephan (K76): one stocked on 2026-12-01 with an old photo, one stocked on 2026-12-10 with a new photo.
When: I put "Vollmilch" on the list from its tile under "Geht aus".
Then: the entry is tied to the item stocked on 2026-12-10 and the tile shows the new photo.
Source of this example: user decision 2026-12-16 („Zuletzt eingeräumt“). The same for a typed hit and for what the plans need: proposal 2026-12-16, user may object.
Not decided: whether a line that the cooking mode puts on the list when cooking pauses, or a pending row of a prepared meal, takes an image, when that line was assigned to a Vorrat item.
Not decided: whether a prepared meal in the Vorrat gives its photo, e.g. a cooked "Lasagne" with a photo put on the list from the Vorrat.
Not decided: whether an item eaten straight into the diary (K77), which lies in the Vorrat as used up, gives its image when it is put on the list.

### K90 – The check of a ticked row stands in its circle
Source: orchestrator decision 2026-12-16 (reversible look, shown in the phone test); mock B ("Kreis zum Abhaken"); prototype 2026-12-22 (render 13). Changed 2026-12-22: the check mark moves from the picture into the circle of the row "Im Laden" (K108); the picture stays.
Given: "Vollmilch" is open on the list and its row "Im Laden" shows the image of its Vorrat item (K89).
When: I tap the row.
Then: its circle fills and shows a check mark; the image stays as it was until the row goes.
Phone only: how the check mark looks in the circle.

### K91 – My own photo of a Vorrat item counts like an image from the database
Source: session decision 2026-12-16 ("Selbst entschieden", user may object); K89. Changed 2026-12-22: the stand-in in place of the shelf icon.
| How the open entry came onto the list                                         | Image of the Vorrat item               | Tile shows          |
| ----------------------------------------------------------------------------- | -------------------------------------- | ------------------- |
| from the Vorrat item "Vollmilch" by its action to put it on the shopping list | a photo I took myself                  | that photo          |
| from the Vorrat item "Vollmilch" by its action to put it on the shopping list | an image from the database             | that image          |
| from the Vorrat item "Vollmilch" by its action to put it on the shopping list | none                                   | the stand-in (G1)   |

### K92 – Typed text that the tray turns into a Vorrat hit takes the image
Source: session decision 2026-12-16 ("Selbst entschieden", user may object); K26; K89.
Given: the Vorrat holds "Zwiebeln" with an image, and the tray offers it as a hit.
When: I type "Zwiebel" and press OK, and the tray puts the hit "Zwiebeln" on the list.
Then: the entry counts as a pick of that hit: it is tied to that Vorrat item and the tile shows its image, as it takes the brand and the plan of the hit.
Must not: text that the tray does not turn into a Vorrat hit takes an image (K89, typed by hand).

### K93 – An entry with an image keeps its link when another Vorrat item is put on again
Source: session decision 2026-12-16 ("Selbst entschieden", user may object); K76; K89.
Given: the Vorrat holds two "Vollmilch" by Weihenstephan (K76), item A with photo A and item B with photo B; "Vollmilch" is open on the list, tied to item A, and its tile shows photo A.
When: item B is put on the list again and the count of the open entry rises.
Then: the entry stays tied to item A and the tile still shows photo A; when item A later gets a new image, the tile shows that new one.
An entry without an image still takes the image of the item put on again (K89).

### K94 – The details sheet shows the tile's image or stand-in
Source: user decision 2026-12-16 after the phone test of #1029 („ja, Produktbild auch im Detailfenster“); K9; K89; prototype 2026-12-22 (render 06_sheet). Changed 2026-12-22: the stand-in (G1) in place of the shelf icon.
| Tile of the open entry                           | Details sheet (K9), next to the name |
| ------------------------------------------------ | ------------------------------------ |
| shows the image of its Vorrat item (K89)         | the same image                       |
| shows its stand-in (G1)                          | the same stand-in                    |
| "Zaubertrank", no icon: the letter "Z"           | the letter "Z"                       |
Must not: a shelf icon in the sheet.
Phone only: how the image looks in the details sheet.

### K137 (Look) – In the sheets the name stands in the middle of the picture's height
Source: phone test finding 2026-12-23 (#1063); proposal 2026-12-23, user may object.
In the details of an entry (K94) and in the sheet of an offer, name, brand and note stand as one block, vertically centered beside the picture; when the block is taller than the picture, the picture is centered beside the block. Nothing is cut or overlaps, and the cross stays at the top right.

## Names and notes show whole (look, #1062, #1063)

### K95 (Look) – Notes are not cut, numbers and dates stay whole
Source: User 2026-12-17, "A: ganz zeigen" (phone test #1063, finding: "CREME CRE…", "LASAGNE BOLOGNES…"). Changed 2026-12-22: names no longer show whole; they follow K104 (user decision 2026-12-20 (#1068), „schneide lange namen ab“).
A note is never cut by "…", and an amount with its unit ("500 g") and a date ("24. Dez.") never split across two lines. Where notes and amounts show now: K102, K107.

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
**Session 2026-12-17**: the favourite toggle and the
other small changes in the details sheet do not ask (diary RA5, E22). The
shared rule is RA1–RA6 in `lib/features/diary/CRITERIA.md` (section
„Rückfrage vor Datenverlust (gemeinsame Regel)“), the session decisions
E21–E33 there. Title and sentence are a proposal of 2026-12-17
(E30), and so is the details sheet staying open (E25); the user may object.

### K96 – "Von der Liste nehmen" asks first
Source: Decision A; K12; proposal 2026-12-17 for title and sentence (E30),
and for the sheet below (E25). Changed 2026-12-19: Decision Dialog
(confirm dialog, safe button "Behalten"). Changed 2026-12-22: the sheet
opens by a tap (K9) and has "Fertig" (K72).
Given: the open entry "Eier", quantity 10; I tap it on "Zuhause" and its
details sheet is open (K9).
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
And: "+", "−", the note (K106), "Als Favorit speichern" and closing the
details sheet with ×, "Fertig" or a tap beside it still act at once without
a question (K72, K73).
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
below are part of the Given. Changed 2026-12-22 (#1068): worded for the
page "Zuhause" / "Im Laden" (K100); the add line is the tray input (K114,
K122).

### K97 – An entry without an image shows the drawn icon of its food
Source: decisions 2026-12-21 and 2026-12-22 (typed names get an icon; names
from the shopping list may go to the server); mock C "Einkauf"; core
widgets G1, G15; K7 (changed 2026-12-22, retired with #1068). Changed
2026-12-22 (#1068): typed in the tray; the picture shows in every place
below.
Given: the fake server answers `milch` for "Milch", `hack` for
"Hackfleisch" and nothing fits for "Zaubertrank"; the Vorrat holds
"Butter" without image, with the icon `butter`.
| How the entry came onto the list                                      | Its picture shows                               |
| --------------------------------------------------------------------- | ----------------------------------------------- |
| typed "2 Milch" in the tray                                           | "M", then `milch` once the answer is in         |
| typed "Hackfleisch", the server cannot be reached                     | "H"                                             |
| typed "Zaubertrank"                                                   | "Z"                                             |
| from the Vorrat item "Butter" by its action to put it on the list     | `butter` at once; "Butter" is not sent          |
| imported as text "Milch, Hackfleisch", both kept in the review        | "M" and "H", then `milch` and `hack`            |
| imported as text "Mlich", renamed to "Milch" in the review (K42)      | `milch`; "Mlich" is not sent                    |
| a favorite "Milch" with `milch` that comes back (K119)                | `milch`; "Milch" is not sent again              |
| a recipe line "200 g Hackfleisch" with `hack` put on the list (K34)   | `hack` at once                                  |
"Its picture" is the same in each of these places: the tile on "Zuhause"
(K102), the row "Im Laden" (K107), the tile in the tray once the entry is
ticked or a favorite (K115, K119), and the details sheet (K94).
And: when "Milch" with `milch` is open and I add "Milch" again (K87), the
entry keeps `milch`.
And: the rows above are for the household list. On my private list no
name is sent until question Q4 of #967 is answered (core widgets G3): a
typed "Milch" there shows a same-named icon, else "M".
And (core widgets E60): an entry from a Vorrat item is never asked by
itself. When the Vorrat item "Quark" has no icon yet and I put it on the
list, the entry shows "Q"; once "Quark" gets its icon, the entry shows it
too, and "Quark" is not sent through the list.
Phone only: how the drawings look in the tiles of K102 and the rows of
K107.

### K98 – Shelves keep their signs until they go
Retired 2026-12-22: shelves go with #1068 (K130).

### K99 – Typing and hits in the tray never ask the server
Source: proposal 2026-12-22, user may object; core widgets G4, G13.
Changed 2026-12-22 (#1068): the tray in place of the add line; a hit is a
tile (K122).
Given: I type "M", "Mi", "Mil" in the tray; it offers the hits "Milch" and
"Milchreis", neither with a picture; the household holds a Vorrat item
"Milch" with the icon `milch` and nothing named "Milchreis".
Then: no name is sent to the server while I type, and none for a hit that
I do not add; once I add "Milchreis" to the household list as free text,
"Milchreis" is sent (K97).
And: the hit tile "Milch" shows `milch`, the icon the household already
knows; the hit tile "Milchreis" shows the letter "M".
Must not: a typed text or a hit is sent to the server before it is on the
list.

## Zuhause und Im Laden (issue #1068)

### K100 – The page has two states, "Zuhause" and "Im Laden"
Source: user decision 2026-12-21 (#1068) (mock B); mock B ("Umschalter „Zuhause / Im Laden“ rechts neben dem Titel, darunter „N offen“"); prototype 2026-12-22 (screenshots 01, 07). The page opening on "Zuhause" each time: prototype 2026-12-22.
Given: 4 entries are open on the list and 2 stand under "Zuletzt verwendet".
When: I open the shopping list.
Then: the title reads "Einkauf", under it "4 offen", and beside it a switch "Zuhause" | "Im Laden" with "Zuhause" picked.
When: I tap "Im Laden".
Then: "Im Laden" is picked, the same 4 entries show as rows (K107), and the title still reads "4 offen".
"N offen" counts the open entries of the view picked (K47), whatever recipe chip is picked (K112) (proposal 2026-12-22, user may object).
Must not: a tab bar, the tab "Vorschläge", a sort button, a progress line "… im Wagen", the heading "Im Wagen", a button "Fertig" on the page, the page "Einkauf abschließen", or a three-dot button on a tile.

### K101 – The list stands in the order of adding, the oldest first
Source: user decision 2026-12-20 (#1068) („oben die ältesten Einträge, unten die neuesten“); user decisions 2026-12-20 (#1068) (an entry put back from "Zuletzt verwendet" comes last, as the newest). Rows marked "proposal" below: proposal 2026-12-22, user may object.
The same order holds on "Zuhause" and "Im Laden".
| What happened, in this order                                                     | Order on the list                       |
| -------------------------------------------------------------------------------- | --------------------------------------- |
| I add "Milch", then "Eier", then "Brot"                                           | Milch, Eier, Brot                        |
| as above, then I raise "Milch" by typing it again (K75)                           | Milch (2×), Eier, Brot (proposal: a raised entry keeps its place) |
| as above, then I tick "Eier" "Im Laden" and later put it back from "Zuletzt verwendet" (K117) | Milch, Brot, Eier          |
| as above, then I tick "Eier" and tap "Zurückholen" at once (K109)                 | Milch, Eier, Brot (proposal: it keeps its place) |
| "Butter" has a standing order that comes due after "Brot" was added               | …, Brot, Butter (proposal: a due standing order comes as the newest) |
| "Zwiebeln" and "Brot" stored before this change, without a time of adding, and then "Käse" added | Brot, Zwiebeln, Käse (proposal: the old entries first, by name A to Z; today's stored list has no order of its own) |
Where the list scrolls (proposal 2026-12-22 of the session after the review, user may object):
| What happens                                                          | The list on "Zuhause"                                  |
| --------------------------------------------------------------------- | ------------------------------------------------------ |
| I add an entry on this phone (tray, sheet, import)                     | scrolls to the newest entry, so it shows               |
| another household member adds an entry                                | stays where it is                                      |
| I switch between "Haushalt", "Privat" and "Beide" (K47)                | stays where it is (no scroll to the newest)            |
| I add an entry with reduced motion turned on                           | jumps to the newest entry, no gliding                  |

### K102 – What a tile on "Zuhause" shows
Source: mock B ("kleine Bildkacheln …, Menge unter dem Namen"); user decision 2026-12-20 (#1068) (idea 3: a letter in place of the shelf icon; idea 4: the amount at the tile); issue #1068 (2026-12-22 01:18: notes made of words stand only "Im Laden", as in the mock); prototype 2026-12-22 (screenshot 01, render 06). The rule "a note that starts with a number and has at most 9 characters is an amount": proposal 2026-12-22, user may object.
A tile shows the picture of K89, else the stand-in (G1; for a name without an icon, e.g. "Zaubertrank", the first letter as a capital, "Z"); under it the name (K104); under the name one line with the amount.
| Entry                                               | Line under the name on the tile |
| --------------------------------------------------- | ------------------------------- |
| Gurke, quantity 1, no note                          | none                            |
| Bananen, quantity 6, no note                        | 6×                              |
| Hackfleisch, quantity 1, note "500 g"               | 500 g                           |
| Kidneybohnen, quantity 2, note "400 g"              | 2 × 400 g                       |
| Petersilie, quantity 1, note "½ Bund"               | ½ Bund                          |
| Zahnpasta, quantity 1, note "die blaue ohne Minze"  | none                            |
| Zahnpasta, quantity 3, note "die blaue ohne Minze"  | 3×                              |
| Spaghetti, quantity 1, note "200 g, 1 Packung"      | none (the note shows "Im Laden", K107) |
| Milch, brand "Weihenstephan", quantity 1            | none (the brand shows "Im Laden", K107) |
| Eier, planned for Wednesday breakfast, quantity 1   | none (the plan shows "Im Laden", K14) |
Must not: the brand, a note made of words, or the plan on the tile; a shelf icon.
Phone only: the colors and the size of the stand-in and the amount.

### K103 – Four tiles stand in a row
Source: mock B ("vier je Reihe"); prototype 2026-12-22 (screenshot 01). Fewer columns at large text: prototype 2026-12-22 (render 21), the limit of two: proposal 2026-12-22, user may object.
Given: six open entries, on a phone 390 px wide at the normal text size.
When: I open "Zuhause".
Then: the tiles stand four in a row, and the tiles of the tray too.
At a larger text size a row holds fewer tiles, never fewer than two.

### K104 – A long name breaks at a syllable and is cut after two lines
Source: user decision 2026-12-20 (#1068) (idea 2: names break at syllables; „schneide lange namen ab“); prototype 2026-12-22 (screenshots 01, 05, render 22); issue #1068 (2026-12-22 10:16: a line with only "…" is a fault); user rule (no word lists in matchers). Changed 2026-12-23 (phone test #1068, build cfb74ec75): the rows "Eiweißbrot - Proteinkorn mit Leinsamen" and "Paprikaschote(n), rote (klein gewürfelt)", no lone dash, no punctuation before the "…"; source of the punctuation rule: phone test finding of the session, proposal 2026-12-23, user may object.
On a tile and in a row "Im Laden" a name stands in at most two lines.
| Name, in a width where it does not fit on one line | Shows                                                        |
| -------------------------------------------------- | ------------------------------------------------------------ |
| Leberwurst fein                                    | "Leberwurst" / "fein" (a word that fits on a line stays whole) |
| Käseaufschnitt                                     | broken at a syllable with a hyphen, e.g. "Käseauf-" / "schnitt" |
| Hackfleisch                                        | "Hack-" / "fleisch"; never "Hackf-" / "leisch"                |
| Rahmspinat                                         | broken at a syllable, e.g. "Rahmspi-" / "nat"; never inside a letter group such as "Rahmsp-inat" |
| LASAGNE BOLOGNESE (needs three lines)              | two lines, the second ending in "…", e.g. "LASAGNE" / "BOLO…"  |
| Eiweißbrot Proteinkorn (needs three lines)         | two lines; the second line holds letters before the "…", e.g. "Eiweißbrot" / "Protein…" |
| Eiweißbrot - Proteinkorn mit Leinsamen (a dash with a space on both sides) | two lines; the second line holds letters of "Proteinkorn" before the "…", e.g. "Eiweißbrot -" / "Proteinkorn…"; never "Eiweißbrot" / "…" |
| Paprikaschote(n), rote (klein gewürfelt)           | e.g. "Paprika-" / "schote(n)…"; never "schote(n),…"            |
| Milch                                              | "Milch", one line, no hyphen, no "…"                          |
Must not: a line that holds only "…"; a line that holds only a dash ("-", "–"); a break with a hyphen where the name fits whole; a third line; a comma, semicolon, colon, dash or opening bracket right before the "…" (the "…" follows a letter, a digit or a closing bracket); a list of words or syllables for the breaks (the breaks come from the general German hyphenation patterns, not from a list of product names).
Phone only: where exactly a given name breaks at a given width and font.

### K105 – On "Zuhause" a tap on a tile opens its details; on "Im Laden" a tap ticks off
Source: mock B ("oben antippen öffnet das Ändern-Sheet"; "Im Laden: … Kreis zum Abhaken"); prototype 2026-12-22.
| Where I tap                         | What happens                                       |
| ----------------------------------- | -------------------------------------------------- |
| a tile of the list on "Zuhause"     | the details sheet of the entry opens (K9)          |
| a row on "Im Laden"                 | the entry is ticked off (K108)                     |
| a tile in the tray                  | it goes on the list or off it (K117–K119, K122)    |
Must not: a tap on a tile of the list on "Zuhause" ticks it off.

### K106 – A note in the details sheet
Source: user wish 2026-12-20 (#1068) („ich soll eine notiz hinterlassen können wie gram“); user decision 2026-12-20 (#1068) (idea 9: note with the picks 250 g, 500 g, 1 kg); prototype 2026-12-22 (render 06_sheet).
Given: the details sheet of "Hackfleisch", quantity 1, no note, is open.
Then: it shows a note field labeled "Notiz, z. B. 500 g" and the picks "250 g", "500 g" and "1 kg".
| What I do                                           | Afterwards                                   |
| --------------------------------------------------- | -------------------------------------------- |
| tap "500 g"                                         | the note is "500 g"; the field shows "500 g"; the tile shows "500 g" |
| type "die magere" and press OK on the keyboard      | the note is "die magere"                     |
| type "die magere" and close the sheet with × while the keyboard is open | the note is "die magere" |
| type "die magere" and tap "Fertig"                  | the note is "die magere"                     |
| clear the field and leave it                        | no note                                      |
| type "  500 g  "                                    | the note is "500 g"                          |
| tap the note field, close the keyboard with the back button, open "Regelmäßig kaufen" (K139) and close it with × (Changed 2026-12-23: the new window has no "Abbrechen") | back in the sheet: the note field has no focus and no keyboard comes up; the typed note is kept |
| type in the note field, open "Icon ändern" (G11) from this sheet, then close it | back in the sheet: the note field has no focus and no keyboard comes up; the typed note is kept |
The same for every way to close "Regelmäßig kaufen" or "Icon ändern" (a button such as "Speichern", ×, back, a tap beside it). Source of these two rows: phone test finding 2026-12-23 (#1068, build cfb74ec75: the keyboard came up again by itself), proposal 2026-12-23, user may object.
A pick replaces the note; it does not add to it (prototype 2026-12-22).
Must not: a "Speichern" button for the note; a note lost because the sheet was closed while typing; the keyboard comes up by itself after a window opened from this sheet closes.
Look of the note field (Changed 2026-12-23; source: user decision
2026-12-23/24 on the input fields, canvas „Eingabefelder“, variant 1, relayed
by the orchestrator): filled, slightly rounded, a thin border all round, a
thicker one while I type, the label small inside the field above the text.
Changed 2026-12-27: the look is theme F1 to F3 (fill "track" in light and
"tile" in dark, corners 12, the focus line green: "accentText" in light,
"accent" in dark; the label in "ink" in light, "muted" in dark, the same with
focus); before, the fill was the tile colour in both designs and the focus
line "the accent colour". Must not: a field with only a line under its text.

### K107 – What a row "Im Laden" shows
Source: mock B ("große Zeilen mit Bild, Name, Menge und Kreis zum Abhaken"); issue #1068 (2026-12-22 01:18: notes made of words stand only "Im Laden"); prototype 2026-12-22 (screenshot 07, render 22); K95 (User 2026-12-17: notes and amounts are not cut). The amount on its own line at large text: issue #1068 (2026-12-22 01:18, session finding), proposal 2026-12-22, user may object. The note wrapping instead of being cut: K95; the prototype cut it after one line, which the user did not see with a long note.
A row shows the picture of K89 or the stand-in, the name (K104), at the right the amount as on the tile (K102), and an empty circle. Under the name stand, joined by " · ": the brand, a note that is not an amount (K102), and the plan (K14).
| Entry                                                                 | Under the name                                  | Amount at the right |
| --------------------------------------------------------------------- | ----------------------------------------------- | ------------------- |
| Mozzarella, brand "Galbani", quantity 2                               | Galbani                                         | 2×                  |
| Zahnpasta, note "die blaue ohne Minze"                                | die blaue ohne Minze                            | none                |
| Hackfleisch, note "500 g"                                             | nothing                                         | 500 g               |
| Eier, brand "Bio", note "Größe M", planned for Wednesday breakfast   | Bio · Größe M · Für Mi · Frühstück              | none                |
| Spaghetti, note "200 g, 1 Packung"                                    | 200 g, 1 Packung                                | none                |
A long line under the name wraps onto more lines; it is not cut by "…".
At the largest text size, when the amount and the name do not fit side by side, the amount stands on a line of its own under the name, and the name keeps the width of the row (render 22 shows the fault: "Kid-ney…" beside "2 × 400 g").
Must not: a name cut to fewer letters because of the amount; an amount or a date split across two lines.

### K108 – Ticking off "Im Laden"
Source: mock B ("Unten links liegt das zuletzt Abgehakte zum Zurückholen"); user decisions 2026-12-20 (#1068) (a ticked entry goes to the top of "Zuletzt verwendet"); prototype 2026-12-22 (screenshot 07, renders 13–15).
Given: "Im Laden" shows "Milch", "Eier" and "Brot", none ticked yet since I opened the page.
Then: the foot reads "Antippen, was du eingepackt hast." and has the button "Ergänzen".
When: I tap the row "Eier".
Then: its circle shows a check (K90); a moment later the row is gone and the rows below close the gap; the foot shows the picture and the name "Eier" with "Zurückholen"; on "Zuhause" "Eier" is no longer a tile, and it stands first under "Zuletzt verwendet".
And: the title reads "2 offen".
The name in the foot stands on one line; when it is too long it ends in "…", by the "…" rule of K104 (no comma, dash or the like right before it). The foot has the same height with a short name ("Eier") and a long one ("LASAGNE BOLOGNESE nach italienischer Art mit Schweinefleisch") at the same text size, and a screen reader reads the whole name. Changed 2026-12-23; source: phone test finding 2026-12-23 (#1068, build cfb74ec75: the long name took four lines and the foot grew over a row), proposal 2026-12-23, user may object.
Must not: the foot grows over a row of the list because of the name.
Phone only: how long the check shows before the row goes, and how the gap closes.
„Zurückholen“ and „Ergänzen“ are never broken inside the word; when they do
not fit beside each other, „Ergänzen“ stands below (Changed 2026-12-23; source: rendered pictures of the session, proposal 2026-12-23, user may object: text size 2.0 on a
360 dp phone broke „Zurüc/khole/n“). At the normal text size the foot stays as
it is.

### K109 – "Zurückholen" brings back the entry ticked last, with everything
Source: mock B ("das zuletzt Abgehakte zum Zurückholen"); prototype 2026-12-22 (render 16); the user was told before the test that "Zurückholen" keeps amount, note, plan and recipe. That the foot names only an entry ticked while the page is open: proposal 2026-12-22, user may object.
Given: "Kidneybohnen", quantity 2, note "400 g", for the recipe "Chili con Carne", planned for Friday dinner, and then "Eier" were ticked "Im Laden".
Then: the foot shows "Eier" with "Zurückholen".
When: I tap it.
Then: "Eier" is open again at its old place in the order (K101), and the foot shows "Kidneybohnen" with "Zurückholen".
When: I tap it.
Then: "Kidneybohnen" is open again with quantity 2, the note "400 g", the chip "Chili con Carne" (K112) and "Für Fr · Abendessen"; the foot reads "Antippen, was du eingepackt hast." again.
Given: I leave the list and open it again.
Then: the foot reads "Antippen, was du eingepackt hast."; what I ticked before stands under "Zuletzt verwendet".
Where the list scrolls after "Zurückholen" (Changed 2026-12-23; source: phone test finding 2026-12-23 (#1068, build cfb74ec75: the entry came back out of sight and the foot showed the one before, so it looked as if the wrong one came back), proposal 2026-12-23, user may object):
| The returned row at its old place (K101)  | The list                                         |
| ----------------------------------------- | ------------------------------------------------ |
| below or above the visible part           | scrolls so that the returned row is visible       |
| already visible                           | does not scroll                                  |
The foot meanwhile shows the entry ticked before it, as above. With reduced motion turned on, the list jumps instead of gliding (as K101).

### K110 – "Ergänzen" goes to "Zuhause"
Source: mock B (rechts „Ergänzen“); prototype 2026-12-22 (screenshot 07).
Given: "Im Laden" is picked.
When: I tap "Ergänzen".
Then: "Zuhause" is picked, with the tray (K114).

### K111 – What the page says when nothing is open
Source: prototype 2026-12-22 (render 17_all_bought); texts "Noch nichts auf der Liste." (live mock 2026-11-25, K74) and "Alles gekauft." (prototype 2026-12-22).
| State                                                              | Text above the tiles or rows |
| ------------------------------------------------------------------ | ---------------------------- |
| "Zuhause", no open entry                                            | Noch nichts auf der Liste.   |
| "Im Laden", no open entry, nothing ticked since I opened the page   | Noch nichts auf der Liste.   |
| "Im Laden", the last open entry ticked just now                     | Alles gekauft.               |
| the last open entry ticked "Im Laden", then at once "Zuhause" picked | Noch nichts auf der Liste., right away (proposal 2026-12-22 of the session after the review, user may object) |
On "Zuhause" the tray stays with its tiles (K114). The title reads "0 offen".

### K112 – Recipe chips filter the list
Source: user idea 2026-12-20 (#1068) („Alle“, „Rezept XYZ“, „Rezept ZZZ“); user decision 2026-12-20 (#1068) (idea 8 not picked: no count on the chip, no color dot on the tile); prototype 2026-12-22 (render 06, 19, 22: chips "Alles", "Lasagne", "Chili con Carne" on both states). The chip going back to "Alles" after an add and when its recipe has no open entry left: prototype 2026-12-22, proposal 2026-12-22, user may object.
Given: "Hackfleisch" and "Lasagneplatten" are open for the recipe "Lasagne", "Kidneybohnen" for "Chili con Carne", and "Zahnpasta" for no recipe.
Then: on "Zuhause" and "Im Laden" a row of chips reads "Alles", "Lasagne", "Chili con Carne", and "Alles" is picked.
When: I pick "Lasagne".
Then: only "Hackfleisch" and "Lasagneplatten" show, as tiles on "Zuhause" and as rows "Im Laden"; the title still reads "4 offen".
When: I add "Zahnbürste" in the tray.
Then: "Alles" is picked again, and "Zahnbürste" shows.
When: I tick "Hackfleisch" and "Lasagneplatten" "Im Laden" while "Lasagne" is picked.
Then: the chip "Lasagne" is gone, "Alles" is picked, and the other open entries show.
When: I tap "Zurückholen" for "Lasagneplatten" (K109).
Then: the chip "Lasagne" is back, and "Alles" stays picked (proposal 2026-12-22 of the session after the review, user may object: the filter never changes without a tap or an add of mine).
Every add in the tray picks "Alles" again, also "Auf die Liste" in the sheet of a tray tile (K121), so that the new entry shows (proposal 2026-12-22 of the session after the review, user may object).
An import counts as an add of mine: with "Lasagne" picked, once I take rows over from the import (K42), "Alles" is picked, so that the imported entries show (proposal 2026-12-22 of the session after the review, user may object).
Given: no open entry belongs to a recipe.
Then: there are no chips, not even "Alles".
An entry for two recipes shows under both chips.
Must not: a count on a chip; a color dot on a tile.

### K113 – Which ways onto the list give an entry its recipe
Source: user idea 2026-12-20 (#1068) (the entries per recipe they stand on the list for); prototype 2026-12-22 (the cooking mode and the prepared meal give the recipe's name). Rows marked "proposal": proposal 2026-12-22, user may object.
| How "Zwiebeln" came onto the list                                                         | Chip it shows under |
| ----------------------------------------------------------------------------------------- | ------------------- |
| the cooking mode of "Lasagne" pauses because "Zwiebeln" is missing                         | Lasagne             |
| the missing row "Zwiebeln" of the prepared meal "Lasagne", put on the list from its page   | Lasagne             |
| the cooking mode of "Lasagne", then of "Chili con Carne", both missing "Zwiebeln" (K59)    | Lasagne and Chili con Carne |
| typed by hand while it was open for "Lasagne" (raised, K75)                                | Lasagne (proposal)  |
| typed in the tray, or picked from a tile of the tray                                       | none                |
| put back from "Zuletzt verwendet" (K117), also when it was for "Lasagne" last time         | none                |
| taken back with "Zurückholen" (K109) when it was for "Lasagne"                              | Lasagne             |
| the import (K41)                                                                           | none                |
| the action of a Vorrat item, or "Auf die Liste" in the low-stock question                  | none (proposal)     |
| a standing order that comes due                                                            | none (proposal)     |
| the reminder of a short plan, for the planned recipe "Lasagne"                              | Lasagne             |
| the plan need "Zwiebeln" for the planned recipe "Lasagne" under "Geht aus" (K118)           | Lasagne             |
| the reminder or "Geht aus" for a planned food that is no recipe, e.g. "Skyr" for breakfast | none     |
Source of the three plan rows: proposal 2026-12-22 of the session, told to the user, user may object. Changed 2026-12-27: the row "the dialog of missing ingredients after I plan the recipe" goes; that dialog no longer comes after planning (cookbook_new P5; User 2026-12-27).

### K114 – The tray at the foot of "Zuhause"
Source: mock B ("unten eine Ablage mit Eingabefeld und „Zuletzt verwendet / Favoriten / Geht aus“"); user wishes 2026-12-21 (#1068) (a handle on the tray); prototype 2026-12-22 (screenshots 01, 05, render 19). The import button: user decision 2026-12-04 (K70: the import is reached from where one adds); prototype 2026-12-22.
Given: "Zuhause" is picked and nothing is typed.
Then: at the foot stands the tray: a handle, an input with the hint "Was fehlt? z. B. Hack 500 g", beside it a button that opens the page "Liste importieren" (K36), and under them the words "Zuletzt verwendet", "Favoriten" and "Geht aus", with "Zuletzt verwendet" picked, and its tiles.
When: I type a letter.
Then: the button beside the input becomes the send button (K122), and the three words give way to the hint line of K122.
On "Im Laden" there is no tray.
Must not: a button "Artikel hinzufügen"; an "Import" in the head of the page.
Look of the input "Was fehlt?" (Changed 2026-12-27; source: User 2026-12-23 „nein bleibt nicht rund“; theme F1): a filled field as theme F1 to F3 with corners 12, not round like the prototype; the round button beside it stays as it is (theme F1).
Must not: the input "Was fehlt?" fully round (pill).
Phone only: the look of the tray, the handle and the picked word (the look stays as in the prototype, user 2026-12-22; the input follows theme F1, see above).

### K115 – "Zuletzt verwendet": what was ticked, then what runs out
Source: user decisions 2026-12-20 (#1068) (ticked entries go to their own list "Zuletzt verwendet"; it remembers everything; the last ticked stands at the top; while an entry is on the list it is missing there; tiles, no chips; Vorrat items that just went empty or nearly empty go there too); mock B; prototype 2026-12-22 (screenshot 01: "Leer" under a Vorrat item). Rows marked "proposal": proposal 2026-12-22, user may object.
Given, in this order: I ticked "Brot", then "Milch"; "Skyr" is used up in the Vorrat; "Butter" is nearly empty; "Quark" is used up and was ticked earlier; "Eier" is used up and open on the list.
When: I open "Zuletzt verwendet".
Then: the tiles stand in this order: "Milch", "Brot", "Quark", "Skyr" with "Leer", "Butter" with "Fast leer".
| Rule                                                                  | Example above                        |
| --------------------------------------------------------------------- | ------------------------------------ |
| ticked entries first, the last ticked first                           | Milch, Brot, Quark                   |
| then the Vorrat items that are used up ("Leer"), then the nearly empty ones ("Fast leer") (proposal for this order) | Skyr, Butter |
| a name that is ticked and runs out shows once, as a ticked entry      | Quark, without "Leer" (proposal)     |
| a name that is on the list shows not at all (K83)                     | no Eier                              |
| an entry ticked many months ago still shows                           | —                                    |
Ticked entries show no amount and no note. Their name looks paler (prototype 2026-12-22); their picture shows in full color, drawn without fading (not see-through, not grey), as every picture in the tray (K118, K119). Changed 2026-12-23: the picture is no longer faded; source: user question 2026-12-23 in the phone test („warum sind die items unten in grau? bzw weniger farben?“) and the session's proposal 2026-12-23, told to the user, user may object.
Entries ticked before this change: all of them stand after every entry ticked since, and among themselves by name A to Z (K131; proposal 2026-12-22, user may object).
A ticked entry with a standing order stands under "Zuletzt verwendet" until its next date; then it comes back on the list as the newest with the amount of its standing order (K101) (proposal 2026-12-22, user may object).
Until the Vorrat items and the plan needs have both loaded once, "Zuletzt verwendet" shows only the ticked entries; the tiles with "Leer" and "Fast leer" come after them once both are loaded. When they load again later, the tiles already shown stay (proposal 2026-12-22 of the session after the review, user may object).
When nothing is there: the text "Was du abhakst, liegt danach hier." (proposal 2026-12-22 from the prototype's text, user may object).
Phone only: how pale the name looks.

### K116 – The tray shows 40 tiles until I unfold it
Source: user decision 2026-12-20 (#1068) („unendlich aufklappbar aber nur 40 zugeklappt“; „alle anzeigen wandert rechts neben zuletzt verwendet“); prototype 2026-12-22 (screenshot 01: "Alle 116").
Given: "Zuletzt verwendet" holds 116 tiles.
Then: 40 tiles show, and at the right of the three words stands "Alle 116".
When: I tap "Alle 116".
Then: all 116 tiles show, and the word reads "Weniger" (proposal 2026-12-22 from the prototype's text, user may object).
When: I tap "Weniger".
Then: 40 tiles show again.
| Tiles in the picked word | Shows                        |
| ------------------------ | ---------------------------- |
| 40                       | 40 tiles, no "Alle"          |
| 41                       | 40 tiles and "Alle 41"       |
The same for "Favoriten" and "Geht aus". Picking another word folds the tray again (proposal 2026-12-22, user may object). While something is typed, all hits show and there is no "Alle".

### K117 – A tap under "Zuletzt verwendet" puts the entry back, fresh
Source: user decisions 2026-12-20 (#1068) (a tap puts it back on the list, at the end as the newest; it leaves "Zuletzt verwendet"); mock B ("Unten antippen setzt auf die Liste"); prototype 2026-12-22; the user was told before the phone test that it comes back without the old amount, note, plan and recipe (issue #1068 finding 6 of 2026-12-20, settled so).
Given: "Kidneybohnen" by "Kaufland", quantity 2, note "400 g", for the recipe "Chili con Carne", planned for Friday dinner, with the image of its Vorrat item, was ticked and stands under "Zuletzt verwendet".
When: I tap its tile.
Then: "Kidneybohnen" is open on the list as the newest entry, with quantity 1, no note, no plan, no recipe chip, the brand "Kaufland" and the same image; its tile is gone from "Zuletzt verwendet".
And: it lands on the list it was on before (household or private) (proposal 2026-12-22, user may object).
When: I tick it again later.
Then: it stands first under "Zuletzt verwendet" again.

### K118 – "Geht aus": what the plan needs, then Vorrat items that run out
Source: issue #968 (decision 2: "fast leer, aufgebraucht"); user decisions 2026-11-25 (a tap puts 1 piece on the list at once); mock B ("Geht aus"); issue #1068 (2026-12-22 01:18: "Aufgebraucht" does not fit under a tile, so "Leer"); prototype 2026-12-22 (screenshot 01); user decision 2026-12-22 (#1068) (what the plan needs stays visible, „Ja, unten zeigen“); criteria note 2026-11-16 (K9) and user decision 2026-11-15 (a plan need keeps its note on the list, as the retired K62). The place, the line "Für Mi" and the order: proposal 2026-12-22 of the session, told to the user, user may object. Rows marked "proposal" below: proposal 2026-12-22, user may object.
Given: a meal planned for Wednesday breakfast needs "Eier", which the Vorrat cannot cover; "Skyr" is used up in the Vorrat; "Butter" is nearly empty; none is on the list.
When: I pick "Geht aus".
Then: the tiles stand in this order: "Eier" with "Für Mi", "Skyr" with "Leer", "Butter" with "Fast leer".
When: I tap the tile "Eier".
Then: "Eier" is on the list as the newest entry with quantity 1 and the plan note "Für Mi · Frühstück" (shown "Im Laden", K14), and its tile is gone from "Geht aus".
When: I tap the tile "Skyr".
Then: "Skyr" is on the list as the newest entry with quantity 1, and its tile is gone from "Geht aus" and "Zuletzt verwendet".
| Case                                                                          | Under "Geht aus"                                   |
| ----------------------------------------------------------------------------- | -------------------------------------------------- |
| "Milch" is needed for Wednesday's plan and is used up in the Vorrat            | one tile "Milch" with "Für Mi"; no tile "Milch" with "Leer" |
| "Milch" is needed for Wednesday and for Friday                                 | one tile "Milch" with "Für Mi" (the earliest meal; proposal) |
| two plan needs, for Friday and for Wednesday                                   | the Wednesday one first (by date of the meal; proposal) |
| a plan need whose name is on the list in any brand (K82, K83)                  | no tile                                            |
| a plan need for a meal on a day before today                                   | no tile (proposal)                                 |
| a plan need for a meal earlier today, e.g. breakfast seen at noon              | its tile shows (proposal)                          |
The line under a plan need names the day only, without the meal, by the day rule of the plan note "Im Laden" (K107): today and the six days after show the short weekday ("Für Mi"); a meal exactly one week ahead or later shows the date ("Für 31. Dez."), because "Für Mo" on a Monday would read as today (proposal 2026-12-22, user may object; the plan reaches 14 days ahead).
| Today is Monday 16 November; the meal is on | Line under the tile |
| ------------------------------------------- | ------------------- |
| Sunday 22 November                          | Für So              |
| Monday 23 November                          | Für 23. Nov.        |
A plan need does not show under "Zuletzt verwendet" (proposal).
The image of a plan need's tile: K89 (the image of the Vorrat item the plan uses; none for an ingredient without a Vorrat item). Its recipe chip once on the list: K113.
When nothing is needed and nothing runs out: the text "Im Vorrat geht gerade nichts aus." (proposal 2026-12-22 from the prototype's text, user may object). While the Vorrat items or the plan needs are still loading, "Geht aus" shows no tiles and not this text; the text comes only once both have loaded (proposal 2026-12-22 of the session after the review, user may object).
Must not: a step to pick the quantity between the tap and the add; the word "Aufgebraucht" under a tile; a ×; a heading "Für deinen Plan".
The pictures of its tiles show in full color, drawn without fading (as K115; Changed 2026-12-23, same source).
Which Vorrat items count: K76, K77, K83. When they cannot be loaded: K132.

### K119 – "Favoriten" keeps every favorite and toggles it
Source: user decisions 2026-12-20 (#1068) (favorites stay in their tab while on the list and show their picture; a favorite with a check is on the list, another tap takes it off); issue #1068 (2026-12-20 finding 5: the check must not hide the picture); prototype 2026-12-22 (screenshot 05). The amount it comes with: as K66 and the standing order (K13); proposal 2026-12-22 for the standing order amount, user may object.
Given: "Käseaufschnitt" and "Leberwurst fein" are favorites on the list, "Eiweißbrot" is a favorite not on the list.
When: I pick "Favoriten".
Then: all three stand there; "Käseaufschnitt" and "Leberwurst fein" show their picture or stand-in with a small check over its corner; "Eiweißbrot" shows no check; its name looks paler, its picture shows in full color, drawn without fading (Changed 2026-12-23, source as in K115).
When: I tap "Eiweißbrot".
Then: "Eiweißbrot" is on the list as the newest entry with quantity 1 (or the amount of its standing order), and its tile stays in its place, now with a check.
When: I tap "Leberwurst fein", which is on the list with quantity 1 and no note.
Then: "Leberwurst fein" is off the list, and its tile stays in its place, without the check; it is still a favorite.
A favorite on the list with more than one piece, a note, a plan or a recipe: K120.
When there is no favorite: the text "Noch keine Favoriten. Tippe oben auf einen Artikel und speichere ihn als Favorit." (proposal 2026-12-22, user may object; the prototype said "Den Stern findest du beim Antippen eines Artikels oben.").
The favorites stand by name, A to Z (proposal 2026-12-22, user may object).
Must not: the check in place of the picture; a favorite tile leaves the tab when it goes on the list; a faded or grey picture on a tile in the tray (Changed 2026-12-23).
Phone only: how pale the name of a favorite that is not on the list looks.

### K120 – Taking a favorite with an amount or a note off the list asks first
Source: user decision 2026-12-20 (#1068) (a tap on a favorite with a check takes it off the list); user decision 2026-12-22 (#1068) („Ja, nachfragen“: with an amount or a note it asks first, without it goes at once); Decision A (#1091, diary RA1, RA2); K96. That a plan or a recipe counts the same: proposal 2026-12-22 by Decision A, user may object.
| The favorite "Hackfleisch" on the list             | A tap on its tile under "Favoriten"                                    |
| -------------------------------------------------- | ---------------------------------------------------------------------- |
| quantity 1, no note, no plan, no recipe            | off the list at once, no question                                      |
| quantity 2                                         | the confirm dialog of K96: "Hackfleisch von der Liste nehmen?"          |
| quantity 1, note "500 g"                           | the confirm dialog of K96                                              |
| quantity 1, planned for Wednesday                  | the confirm dialog of K96                                              |
| quantity 1, for the recipe "Lasagne"               | the confirm dialog of K96                                              |
The dialog is that of K96: the sentence "Wir löschen den Eintrag von der Einkaufsliste.", the deed button "Von der Liste nehmen" and the safe button "Behalten".
| What I do on the question          | Expected                                                              |
| ---------------------------------- | --------------------------------------------------------------------- |
| tap "Von der Liste nehmen"         | "Hackfleisch" is off the list; its tile stays, without the check       |
| tap "Behalten", the scrim, or back | "Hackfleisch" stays on the list with everything; its tile keeps the check |
After it is off the list, it is still a favorite.
Must not: the amount or note is lost before the deed button is tapped.

### K121 – A long press on a tile of the tray opens its sheet; a ticked entry can be deleted there
Source: user decisions 2026-11-25 (K72: a tile not yet on the list gets on it with "Auf die Liste"; "Als Favorit speichern" in the sheet); prototype 2026-12-22 (a long press on a tile under "Geht aus" or "Favoriten" opens this sheet; a Vorrat item can become a favorite there); user decision 2026-12-22 (#1068) („Ja, löschbar“: an entry under "Zuletzt verwendet" can be deleted for good, by long press, then delete, with a short question); Decision Dialog (`lib/core/widgets/CRITERIA.md` C6–C11; C10: "Behalten" for deleting something saved). The shape (the action "Löschen" in this sheet), the title, the sentence and what stays of a favorite or standing order: proposal 2026-12-22 of the session, told to the user, user may object.
Given: "Skyr" stands in the tray and is not on the list.
When: I press and hold its tile.
Then: a sheet opens with the name "Skyr", its picture or stand-in, the quantity 1 with "−" and "+", the button "Als Favorit speichern" (or "Favorit entfernen" for a favorite), and the button "Auf die Liste".
What the buttons do: K72, K73. "Auf die Liste" for a ticked entry brings it back fresh, as K117, with the quantity of the sheet.
Which tile has the action "Löschen":
| Tile                                                          | "Löschen" in its sheet |
| ------------------------------------------------------------- | ---------------------- |
| a ticked entry under "Zuletzt verwendet", e.g. "Zwiebel"       | yes                    |
| a Vorrat item with "Leer" or "Fast leer" (under "Zuletzt verwendet" or "Geht aus") | no |
| a plan need under "Geht aus"                                   | no                     |
| a favorite under "Favoriten"                                   | no                     |
Given: "Zwiebel" is ticked and stands under "Zuletzt verwendet"; I press and hold its tile.
When: I tap "Löschen".
Then: the confirm dialog "Zwiebel löschen?" opens above the sheet, with the sentence "Wir löschen den Artikel aus „Zuletzt verwendet“.", the deed button "Löschen" on the left and the safe button "Behalten" on the right.
| What I do on the question          | Expected                                                                         |
| ---------------------------------- | -------------------------------------------------------------------------------- |
| tap "Löschen"                      | the dialog and the sheet close; "Zwiebel" is gone from "Zuletzt verwendet" for good, also after a restart |
| tap "Behalten", the scrim, or back | the question closes; the sheet stays open; "Zwiebel" stays                         |
| "Zwiebel" is a favorite, tap "Löschen" | gone from "Zuletzt verwendet"; still under "Favoriten", without a check        |
| "Zwiebel" has a standing order, tap "Löschen" | gone from "Zuletzt verwendet"; it comes back on the list when it is due (K13) |
| two ticked entries of the name that the tile stands for, "Zwiebel" and "Zwiebel" by "Bio" (K124), tap "Löschen" | both are gone; no older "Zwiebel" shows up in its place (proposal 2026-12-22 of the session after the review, user may object) |
| view "Beide", "Zwiebel" is ticked on my private list and on the household list, one tile (K115), tap "Löschen" | both are gone; no "Zwiebel" of either list shows up in its place (proposal 2026-12-22 of the session after the review, user may object) |
| view "Beide", "Zwiebel" as above, and the Vorrat item "Zwiebel" is used up, tap "Löschen" on the ticked tile | the ticked entries are gone; the tile "Zwiebel" with "Leer" may still show, without "Löschen" (proposal 2026-12-22 of the session after the review, user may object) |
"Löschen" removes every ticked entry of that name that the tile stands for: in the views "Haushalt" and "Privat" on that list only; in the view "Beide" on my private list and on the household list (proposal 2026-12-22 of the session after the review, user may object). Open entries, favorites and standing orders of the name stay as the rows above say.
Must not: the words "Von der Liste nehmen" in this sheet or dialog; an X on the dialog; "Löschen" on a tile that is no ticked entry; a "Rückgängig" after deleting (diary RA3).

### K122 – Typing in the tray
Source: mock B ("OK nimmt den ersten Treffer (umrandet), der getippte Name steht als „neu“ am Ende"); user decision 2026-12-20 (#1068) (idea 1: the input always visible at the bottom; a preview shows what the text becomes before adding); prototype 2026-12-22 (screenshot 11, renders 07–09). The new words of the hint line: proposal 2026-12-22 of the session, told to the user, user may object (the prototype read "OK nimmt das Umrandete").
Given: the catalog has "Milch" and "Milchreis", nothing is on the list.
When: I type "Milch 2" in the tray.
Then: the hits show as tiles in place of the three words: "Milch" first, with a frame; "Milchreis" after it, without a frame.
And: the hint line above the tiles reads "Mit OK auf die Liste: 2× Milch".
When: I press OK on the keyboard (or the send button beside the input).
Then: "Milch" is on the list with quantity 2; the input is empty; the keyboard stays open for the next item.
When: I type "Milch" again and tap the tile "Milchreis" instead.
Then: "Milchreis" is on the list with quantity 1; the input is empty.
The hint line names the framed tile with what OK would put on the list:
| Typed (catalog has "Milch", "Hackfleisch") | Hint line                                   |
| ------------------------------------------ | ------------------------------------------- |
| Milch                                      | Mit OK auf die Liste: Milch                 |
| Milch 2                                    | Mit OK auf die Liste: 2× Milch              |
| Hackfleisch 500 g                          | Mit OK auf die Liste: Hackfleisch · 500 g   |
| Zaubertrank (no hit, the tile "neu" is framed) | Mit OK auf die Liste: Zaubertrank       |
A hint line too long for one line is cut with "…" at its end.
Must not: the words "Umrandete" or "Umrandetes".
The brand under a hit tile (K26) stands on one line; when it is too long it ends in "…", by the "…" rule of K104: "Mestemacher" in a tile too narrow for it shows e.g. "Mestema…", never "Mestemache" cut off hard. Changed 2026-12-23; source: phone test finding 2026-12-23 (#1068, build cfb74ec75), proposal 2026-12-23, user may object.
When a hit is taken, the tray shows its three words again.
Must not: a hit that the frame does not mark is taken by OK.

### K123 – What a typed text becomes
Source: user decision 2026-12-20 (#1068) (idea 1: „Hack 500 g“ becomes name plus note, „Milch 2“ becomes quantity 2; the user chose it knowing that the existing amount words of recipe lines are used for it, no new word list); K25 (a leading number); K69 (comma); K27, K56, K69 (only a hit is taken); issue #1068 finding 1 of 2026-12-20 („Qqtest 500 g“ put „Test“ on the list). The catalog has "Bananen", "Gurke", "Milch", "Hackfleisch"; "Test" is a favorite and stands under "Zuletzt verwendet"; nothing else matches.
| Typed, then OK          | On the list                                                   |
| ----------------------- | ------------------------------------------------------------- |
| Milch                   | Milch, 1                                                      |
| 2 Milch                 | Milch, 2                                                      |
| Milch 2                 | Milch, 2                                                      |
| 3x Milch                | Milch, 3                                                      |
| Hackfleisch 500 g       | Hackfleisch, 1, note "500 g"                                  |
| 500 g Hackfleisch       | Hackfleisch, 1, note "500 g"                                  |
| Banane                  | Bananen, 1 (K69)                                              |
| Banane, Gurke           | Bananen, 1, and Gurke, 1 (K69)                                |
| Zaubertrank             | Zaubertrank, 1 (no hit)                                       |
| Qqtest 500 g            | a new entry Qqtest, 1, note "500 g"; the tile "Qqtest" with "neu" was framed; "Test" is no hit (K56), stays under "Zuletzt verwendet" and is not on the list |
| 200g Hackfleisch        | Hackfleisch, 1, note "200 g" (with a space)                   |
| Hackfleisch 200g        | Hackfleisch, 1, note "200 g"                                  |
| Milch 1,5l              | Milch, 1, note "1,5 l"                                        |
| 2 Milch 500ml           | Milch, 2, note "500 ml" (as "2 Milch 500 ml")                 |
| 7up                     | 7up, 1 (no amount: "up" is no amount word)                    |
| Milch 3,5%              | Milch 3,5%, 1 (no amount: "%" is no amount word)              |
Source of the six rows above: phone test finding 2026-12-23 (#1068, build cfb74ec75: "200g Apfel" stayed one name); decision of the session 2026-12-23, user may object (the list keeps its own reader and shows the amount as typed, "1,5 l", never converted to "1500 ml"; it learns the form without a space only for the amount words it already knows). Changed 2026-12-23.
Must not: a product that is no hit by K27 or K56 is put on the list in place of what I typed (finding 1: "Qqtest" became "Test"); a new list of words for amounts or units; a word split whose letters after the number are no known amount word ("7up", "3,5%").
When the catalog already knows the typed text as another form of one of its names (the same name lookup that turns a recipe line "1 mittlere Zwiebel" into "Zwiebeln", K58), no tile "neu" shows for it (proposal 2026-12-22 of the session, told to the user, user may object):
| Typed, catalog has "Äpfel", "Apfelsaft", "Bananen" | Tiles                                          | OK puts on the list |
| ------------------------------------------------- | ---------------------------------------------- | ------------------- |
| Apfel                                             | "Äpfel" framed, "Apfelsaft"; no tile "Apfel" with "neu" | Äpfel, 1   |
| Banane                                            | "Bananen" framed; no tile "Banane" with "neu"  | Bananen, 1          |
| Apfe                                              | "Apfelsaft" framed (word start, K27), last the tile "Apfe" with "neu" | Apfelsaft, 1 |
| Äpfelmus                                          | no hit ("Äpfel" is three letters off, K56); only the tile "Äpfelmus" with "neu", framed | Äpfelmus, 1 |
Must not: a typo rule or a new word list for this (project rule: no word lists in matchers).

### K124 – Typing a name that stands under "Zuletzt verwendet" brings it back as the newest
Source: user decisions 2026-12-20 (#1068) (a ticked entry is off the list; what comes back stands last, as the newest; while on the list it is missing under "Zuletzt verwendet"); K75 (open point closed); that the typed amount and note replace the old ones: proposal 2026-12-22, user may object (as K117).
Given: "Milch", quantity 2, note "1 l", was ticked and stands under "Zuletzt verwendet"; "Eier" is open.
When: I type "Milch 3" and press OK.
Then: "Milch" is open on the list after "Eier", with quantity 3 and no note; it is gone from "Zuletzt verwendet".
Must not: two entries "Milch".
The same for every other way onto the list while "Milch" is ticked: the entry comes back as the newest with what the new way brings (amount, note, plan, recipe), not with the old ones, and leaves "Zuletzt verwendet" (proposal 2026-12-22, user may object):
| Way onto the list                                                         | "Milch" afterwards                                       |
| ------------------------------------------------------------------------- | -------------------------------------------------------- |
| typed "Milch 3" (above)                                                    | open, newest, 3, no note                                 |
| the import, row "Milch" taken over with 2                                  | open, newest, 2                                          |
| the action of the Vorrat item "Milch" to put it on the shopping list       | open, newest, 1                                          |
| "Auf die Liste" in the question "Auf die Einkaufsliste setzen?" | open, newest, 1                                   |
| the reminder of a short plan, same need                                    | open, newest, 1, "Für Mi · Frühstück"                    |
| the cooking mode of "Milchreis-Rezept" pauses, line "500 ml Milch"         | open, newest, 1, note "500 ml", chip "Milchreis-Rezept" (K58, K113) |
| the missing row "Milch" of a prepared meal                                 | open, newest, 1, its recipe chip (K113)                  |
| a standing order of "Milch" comes due (2 every 7 days)                     | open, newest, 2                                          |
| its tile under "Favoriten" (a favorite)                                    | open, newest, 1 or the standing order amount (K119)      |
Changed 2026-12-27: the row "the dialog of missing ingredients after planning" goes; that dialog no longer comes after planning (cookbook_new P5; User 2026-12-27).
The brand, when the ticked entry has one (proposal 2026-12-22, user may object; K79, K87):
| Ticked, under "Zuletzt verwendet" only     | I add                         | Afterwards                                                                 |
| ------------------------------------------ | ----------------------------- | -------------------------------------------------------------------------- |
| Milch by Weihenstephan                      | Milch without brand (typed)   | Milch by Weihenstephan comes back, open, newest; it keeps its brand        |
| Milch by Weihenstephan                      | Milch by Weihenstephan        | Milch by Weihenstephan comes back, open, newest                            |
| Milch by Weihenstephan                      | Milch by Alpro (e.g. from the Vorrat item) | a new open entry Milch by Alpro, newest; Milch by Weihenstephan stays ticked and does not show under "Zuletzt verwendet" while "Milch" is on the list (K115) |
| Milch by Weihenstephan, open as well as ticked | anything named Milch       | the open entry is raised by K87; the ticked one stays ticked               |
So the list never holds two open entries "Milch" (K87), and "Zuletzt verwendet" never shows "Milch" while it is on the list.

### K125 – The tray has three sizes and a handle
Source: user wish 2026-12-21 (#1068) (a handle to pull the tray up and down); user finding 2026-12-22 („unter leiste etwas kleiner machbar machen, dass ich am regler runter ziehe und es wird kompakter“); prototype 2026-12-22 (renders 23, 31, 33). The tray opening at the normal size each time: proposal 2026-12-22, user may object.
| Size     | What the tray shows                                              |
| -------- | ---------------------------------------------------------------- |
| compact  | the handle and the input with its button; no words, no tiles     |
| normal   | the handle, the input, the three words and the first rows of tiles |
| large    | as normal, with more rows; of the list above only its last row stays in sight |
| What I do                                   | From      | To        |
| ------------------------------------------- | --------- | --------- |
| open the list                               | —         | normal    |
| pull the handle down                        | normal    | compact   |
| pull the handle down                        | large     | normal, or compact when pulled far |
| pull the handle up                          | compact   | normal, or large when pulled far |
| pull the handle up                          | normal    | large     |
| tap the handle                              | compact   | normal    |
| tap the handle                              | normal    | large     |
| tap the handle                              | large     | normal    |
| pull the tiles down from their first row    | large     | normal    |
| pull the tiles down from their first row    | normal    | normal (never compact) |
A quick pull goes on to the next size in its direction. Pulling to compact closes the keyboard.
Phone only: how the pull feels; how far is "far".

### K126 – Typing in the compact tray opens it for the hits
Source: user finding 2026-12-22 (the compact tray); issue #1068 (2026-12-22 10:27: the session's proposal, told to the user, not objected).
Given: the tray is compact.
When: I tap the input and type "Mil".
Then: the tray has the normal size and shows the hits.
When: I press OK, and then close the keyboard.
Then: the tray is compact again.
"Close the keyboard" includes the phone's back button or back gesture, after which the input may still have the cursor: the tray is compact again as soon as the keyboard is gone (proposal 2026-12-22 of the session after the review, user may object).

### K127 – The tray stands still while a sheet opens or closes
Source: user finding 2026-12-22 („wenn ich ein item auswähle und wieder schließe springt das untere menü ein mal“); issue #1068 (2026-12-22 10:22: the tray does not move while a sheet opens or closes; the input gets no focus afterwards); prototype 2026-12-22.
| What I do                                                                     | The tray                          | The tray input afterwards         |
| ----------------------------------------------------------------------------- | --------------------------------- | --------------------------------- |
| tap a tile of the list, then close the sheet with ×                           | stays in place, at the same size  | no focus, no keyboard             |
| tap a tile while the tray input has the keyboard open, then close the sheet   | stays in place                    | no focus, no keyboard             |
| tap a tile, type in the note field (K106), close the sheet with the keyboard open | does not move up behind the sheet or after it | no focus, no keyboard |
| press and hold a tray tile, then close its sheet                              | stays in place                    | no focus, no keyboard             |
Must not: the tray moves up and down once when a sheet opens or closes.
Phone only: that no jump is seen while the sheet slides.

### K128 – The tray moves with the keyboard, without bouncing
Source: user finding 2026-12-22 („beim öffnen der tastatur springt das untere menü auch etwas ruckartig hoch und runter bis es offen ist“); issue #1068 (2026-12-22 10:27: the tray moves with the keyboard and never in the other direction).
Given: the tray is normal and the keyboard is closed.
When: I tap the input.
Then: the tray rises with the keyboard until the keyboard is open, never moving down on the way; the input stays above the keyboard; the tray never gets taller than the room above the keyboard.
When: I close the keyboard.
Then: the tray goes down with it, never moving up on the way.
Phone only: the motion itself; a test can check only where the tray ends.

### K129 – Pictures fly where the entry goes
Source: user decision 2026-12-20 (#1068) (a tile moves visibly when it comes up from "Zuletzt verwendet" or goes down on ticking); mock B ("Bilder wandern beim Hinzufügen, Abhaken und Umschalten sichtbar mit"); prototype 2026-12-22 (renders 02, 11, 14, 24). No flight with reduced motion: proposal 2026-12-22, user may object (the app's rule for reduced motion). Changed 2026-12-23: the first row names the three words and the favorite (phone test #1068, build cfb74ec75: a favorite's picture did not fly); no flight when a favorite goes off the list: today's behavior, proposal 2026-12-23, user may object.
| What I do                                              | The picture flies from               | to                         |
| ------------------------------------------------------ | ------------------------------------ | -------------------------- |
| tap a tile in the tray that puts it on the list: under "Zuletzt verwendet", "Favoriten" or "Geht aus", or a hit while typing | the tray tile; a favorite's tile stays in its place (K119) while a copy of its picture flies | its new tile in the list   |
| tap a favorite with a check, which takes it off the list (K119, K120) | nothing flies                 | —                          |
| tick a row "Im Laden"                                   | the row                              | the foot ("Zurückholen")   |
| tap "Zurückholen"                                       | the foot                             | its row                    |
| switch between "Zuhause" and "Im Laden"                 | each tile                            | its row, and back          |
With reduced motion turned on in the phone settings, nothing flies: the entry is at once in its new place.
Phone only: how the flights look and how long they take.

### K130 – No shelves anywhere
Source: user decision 2026-12-12 (#1068); user decision 2026-12-20 (#1068) („regale sollen komplett verschwinden. aus dem code und jegliche logik dazu. nicht in vorschlägen und auch nicht sonst wo“); orchestrator rule 2026-12-21 (#1068).
Must not, on every page of the shopping list (list, tray, hits, details sheet, tray sheet, import, review): a shelf name ("Obst & Gemüse", "Kühlregal", "Sonstiges" as a shelf), a shelf heading, a shelf icon, a row "Regal", a shelf picker, the hints "Noch kein Regal · antippen zum Zuordnen", "Landet unter Sonstiges, das Regal wählst du später" or "Nicht im Katalog · kommt unter Sonstiges", or a sort "Nach Regal".
The 34 old item icons go with the shelves: since #967 the cookbook and the cooking mode show drawn icons (proposal 2026-12-22 of the session, user may object). The catalog names and the name lookup stay (K26, K58, K123). A shelf that the import reading returns is ignored, and the live template is not changed.
The stored shelf choices of the household are deleted: user decision 2026-12-22 (#1068) („Ja, löschen“). How: proposal 2026-12-22 of the session, user may object; that it runs when the shopping list is opened, not at the app start: proposal 2026-12-22, user may object.
| Case                                                                       | Expected                                                                 |
| -------------------------------------------------------------------------- | ------------------------------------------------------------------------ |
| first opening of the shopping list after the update, online, with a version that is new enough | the app deletes the household's stored shelf choices once, by itself, with no message |
| the app does not know yet whether its version is new enough, or its version is below the minimum version | nothing is deleted; the list works as usual; the cleanup is tried again at a later opening (proposal 2026-12-22 of the session, user may object; the migration rule of `architecture/hygiene.md`) |
| the same household, later openings of the list                             | nothing is deleted again                                                 |
| first opening offline, or the cleanup fails                                 | the list opens and works as usual, no message; the cleanup is tried again at a later opening of the list |
| any case                                                                    | entries, ticked entries, favorites and standing orders stay unchanged    |
Must not: the list waits for the cleanup, shows an error for it, or loses an entry or a favorite by it.

### K131 – The list on the day of the update
Source: proposal 2026-12-22, user may object (K101, K115 applied to stored data). Note for the reader: the old page "Einkauf abschließen" deleted ticked entries that were no favorite and no standing order, so they cannot come back.
| Stored before the update                                 | After the update                                                         |
| -------------------------------------------------------- | ------------------------------------------------------------------------ |
| "Milch" and "Eier" open, without a time of adding          | on the list, "Eier" before "Milch" (by name A to Z), before anything added later (K101) |
| "Brot" ticked, in the cart                               | under "Zuletzt verwendet", after the entries ticked since the update, with its amount and note kept until it is put back |
| "Zucker" and "Butter" ticked, in the cart                 | under "Zuletzt verwendet", "Butter" before "Zucker" (by name A to Z), after those ticked since the update |
| "Zucker" ticked before the update, "Apfel" ticked after it | "Apfel" first, then "Zucker": all entries ticked before the update stand after all entries ticked since, and among themselves by name A to Z (proposal 2026-12-22, user may object) |
| a favorite taken off the list by the old finish page      | under "Favoriten", without a check (K119)                                |
| a standing order taken off the list by the old finish page, no favorite | not in the tray; it comes back on the list as the newest when it is due |
| an entry deleted by the old finish page                   | nowhere                                                                  |
Today's stored list has no order of its own, so the old entries stand by name.
Opening the list for the first time after the update writes no entry of the list: the old entries show in their order (K101, K115) by reading alone; the new times are stored only with the next change that I make (proposal 2026-12-22 of the session, user may object: rewriting the whole list at the first opening could undo what another household member does at the same time). An old standing-order date that comes due at the opening still puts its entry on the list (K13).
Given: while I open the list for the first time after the update, and my phone still knows the old state, another member's phone ticks "Milch", deletes "Brot" and adds "Salz".
Then: "Milch" stays ticked, "Brot" stays gone, and "Salz" stays on the list, on both phones (proposal 2026-12-22 of the session, user may object).
Must not: a tick, a deletion, a new entry or a quantity of another member gets lost by opening the list.

### K132 – When the Vorrat items cannot be loaded
Source: proposal 2026-12-22, user may object; architecture/errors.md (a failure must not look like "nothing found"); the retry text "Erneut versuchen" that the list page already shows when the list fails to load. Changed 2026-12-22 (session, told to the user): no "Vorschläge" in the button, because the tab of that name is gone.
Given: the Vorrat items that run out, or the plan needs, fail to load.
When: I pick "Geht aus".
Then: it shows the button "Erneut versuchen" in place of its tiles; a tap loads them again.
When: I pick "Zuletzt verwendet".
Then: the ticked entries show; under them the same button.
Must not: the text "Im Vorrat geht gerade nichts aus." while the load failed or is still running (K118); the word "Vorschläge" on the button.

### K133 – The household switch in the new page
Source: K47–K51, K54; prototype 2026-12-22 (render 19).
Given: I share a household and pick "Privat".
Then: "Zuhause" shows my private open entries, "Zuletzt verwendet" my private ticked entries, and "Im Laden" my private open entries; "N offen" counts them.
When: I type "Deo" and press OK.
Then: "Deo" is on my private list (K50).
When: I pick "Beide".
Then: household and private entries stand together in the order of K101, the private ones with a lock on "Zuhause" (K49).

### K134 (Look) – The frame of the tile that OK takes follows the corners of the picture box
Source: proposal 2026-12-22 of the session, user may object (the frame of K122 was rounder than the box under it, so the box stuck out at its four corners).
Given: I type in the tray and a tile carries the frame (K122).
Then: the frame has the same corners as the picture box under it; the box sticks out at none of them.
And: the highlight of a tap on a tile has these corners too.
Phone only: the look of the highlight.

### K135 (Look) – At large text the switch never touches the title
Source: proposal 2026-12-22 of the session, user may object (at text size 1.3 on a phone 390 px wide, "Einkauf" touched the switch).
| Title and switch                                        | Shows                                                               |
| ------------------------------------------------------- | ------------------------------------------------------------------- |
| fit side by side with a gap (the normal text size)       | as in K100: the switch beside the title                              |
| do not fit side by side with a gap (e.g. large text)     | the switch on its own line under the title and "N offen", at the right |
Must not: the title and the switch touch; "Einkauf", "N offen", "Zuhause" or "Im Laden" cut.

### K136 (Look) – At large text the words of the tray are not cut
Source: proposal 2026-12-22 of the session, user may object (at text size 1.3 "Geht aus" was cut to "G" because "Alle 52" took the room).
| The three words and "Alle N" / "Weniger" (K114, K116)    | Shows                                                                |
| -------------------------------------------------------- | -------------------------------------------------------------------- |
| fit into one line (the normal text size)                  | as before: one line, "Alle N" at the right end                       |
| do not fit into one line                                  | "Alle N" on the line below the words, at the right end               |
| the three words alone do not fit into one line            | the words wrap into further lines; "Alle N" below them, at the right |
Must not: a word cut or hidden behind "Alle N"; a word that I must scroll sideways to see.

### K138 (Look) – Above the keyboard "Fertig" shows whole or not at all
Source: phone test finding 2026-12-23 (#1068, build cfb74ec75: with the keyboard open a thin green strip of "Fertig" showed above it); proposal 2026-12-23, user may object; `lib/core/widgets/CRITERIA.md` S8 (a sheet keeps its main button at the bottom and visible).
Given: the details sheet of an entry is open (K9) and I tap the note field (K106), so the keyboard opens.
Then: the button "Fertig" lies whole above the top of the keyboard, or no part of it shows above the keyboard.
Must not: a strip of "Fertig" between the content and the keyboard.
Phone only: how it looks with the real keyboard height of the phone.

### K139 – The window "Regelmäßig kaufen"
Source: mock A 2026-12-23 (the session's choice, told to the user, user may object); K13 (the stored standing order: a number of days from 1 to 365, an amount from 1 to 999, the next date); `lib/core/widgets/CRITERIA.md` S2, S3, S8 (a sheet's ways out, scrolling, errors inside it). Rows and lines marked "proposal": proposal 2026-12-23 of the session, user may object.
Given: today is Wednesday, 23 December 2026; the details of "Butter", quantity 1, no standing order, are open (K9).
When: I tap the row "Regelmäßig kaufen" (K13).
Then: a sheet opens over the details sheet with the picture or stand-in of "Butter", the title "Regelmäßig kaufen", under it "Butter kommt dann von selbst wieder auf die Liste.", and × at the top right; then "Wie oft?" with the picks "Jede Woche", "Alle 2 Wochen", "Alle 4 Wochen" and "Andere"; "Wie viel?" with "−", the amount and "+"; the row "Zum ersten Mal" with the date "Mi, 30. Dez."; and the button "Speichern".
"Jede Woche" is picked, the amount is 1.
Must not: the sentence "Fällige Artikel werden beim Öffnen dieser Liste wieder hinzugefügt. Bereits offene Artikel werden nicht verdoppelt."; the words "Intervall in Tagen" and "Erstmals am"; a button "Abbrechen"; "Nicht mehr regelmäßig kaufen" for an entry without a standing order.

What the window shows when it opens:
| The entry                                                        | Picked          | Wie viel? | Zum ersten Mal |
| ---------------------------------------------------------------- | --------------- | --------- | -------------- |
| "Butter", quantity 1, no standing order                           | Jede Woche      | 1         | Mi, 30. Dez.   |
| "Butter", quantity 3, no standing order                           | Jede Woche      | 3 (proposal: the quantity of the entry, as before this change) | Mi, 30. Dez. |
| "Milch", standing order 2 every 7 days, next 2 January 2027       | Jede Woche      | 2         | Sa, 2. Jan.    |
| "Milch", standing order 1 every 14 days, next 6 January 2027      | Alle 2 Wochen   | 1         | Mi, 6. Jan.    |
| "Milch", standing order 1 every 28 days, next 20 January 2027     | Alle 4 Wochen   | 1         | Mi, 20. Jan.   |
| "Milch", standing order 1 every 10 days, next 2 January 2027      | Andere, and the row "Alle − 10 + Tage" | 1 | Sa, 2. Jan. |
Which pick is marked: proposal (a stored 7, 14 or 28 marks its pick; any other number marks "Andere" with that number).
An entry with a standing order also shows the button "Nicht mehr regelmäßig kaufen", below "Speichern" (proposal for the place).

How often:
| What I do (no standing order yet, today 23 December 2026)    | Picked        | Days | Zum ersten Mal |
| ------------------------------------------------------------- | ------------- | ---- | -------------- |
| nothing                                                       | Jede Woche    | 7    | Mi, 30. Dez.   |
| tap "Alle 2 Wochen"                                           | Alle 2 Wochen | 14   | Mi, 6. Jan.    |
| tap "Alle 4 Wochen"                                           | Alle 4 Wochen | 28   | Mi, 20. Jan.   |
| tap "Andere"                                                  | Andere; the row "Alle − 7 + Tage" shows | 7 | Mi, 30. Dez. |
| tap "Andere", then "+" three times                            | Andere        | 10   | Sa, 2. Jan.    |
| tap "Andere", then "−" six times                              | Andere; the row reads "Alle − 1 + Tag" | 1 | Do, 24. Dez. |
| tap "Andere", then "−" seven times                            | Andere        | 1 (minus stops at 1) | Do, 24. Dez. |
| tap "Andere", tap the number of days, type "90"               | Andere        | 90   | Di, 23. März   |
| tap "Andere", tap the number of days, type "400"              | Andere        | 365 (proposal: a typed number above 365 becomes 365) | Do, 23. Dez. |
| tap "Andere", tap the number of days, clear it or type "0", leave it | Andere | 7 (proposal: the number before stays) | Mi, 30. Dez. |
| tap "Andere", then "+" seven times                            | Andere stays picked, "Alle 2 Wochen" is not marked (proposal) | 14 | Mi, 6. Jan. |
| tap "Andere", then "Jede Woche"                               | Jede Woche; the row "Alle … Tage" is gone | 7 | Mi, 30. Dez. |
At 365 days "+" does nothing more (proposal).
Long intervals are reached by typing (proposal, the simplest that a test can drive: the number between "−" and "+" can be tapped and typed with the number keyboard, at most three digits; no press and hold).
"Tag" for 1, "Tage" for every other number.

The date (proposal):
| What I do                                                                | Zum ersten Mal                       |
| ------------------------------------------------------------------------ | ------------------------------------ |
| no standing order yet; change the interval                               | follows: today plus the days (table above) |
| no standing order yet; tap "Zum ersten Mal", pick 15 January, then tap "Alle 4 Wochen" | Fr, 15. Jan. (a date I picked stays) |
| standing order every 7 days, next 2 January; tap "Alle 4 Wochen"         | Sa, 2. Jan. (the stored date stays)  |
| standing order every 7 days, next 2 January; pick 10 January              | So, 10. Jan.                         |
| tap "Zum ersten Mal" and close the date picker without a date            | unchanged                            |
The date picker offers days from today up to five years ahead (as before this change). The date shows as short weekday, day and short month ("Mi, 30. Dez."), without a year (as mock A).

The amount:
| What I do on "Wie viel?" (amount 1) | Amount               |
| ----------------------------------- | -------------------- |
| tap "+" twice                       | 3                    |
| tap "−"                             | 1 (minus stops at 1) |
At 999 "+" does nothing more (proposal).

Ways out:
| What I do                                   | Afterwards                                                                 |
| ------------------------------------------- | -------------------------------------------------------------------------- |
| pick "Alle 2 Wochen", amount 2, tap "Speichern" | the window closes; I am back in the details sheet; its row "Regelmäßig kaufen" shows "2 Stück", "alle 2 Wochen" and the date of 6 January (K13); the standing order stays after a restart |
| tap "Nicht mehr regelmäßig kaufen"           | the window closes; the row shows no amount, interval or date; the entry stays on the list as it was (proposal: no question first, as before this change) |
| tap ×                                        | the window closes; nothing is saved; the details sheet stays open          |
| system back                                  | as ×                                                                       |
| tap beside the window                        | as ×                                                                       |
| drag the window down                         | as × (S2)                                                                  |
After every way out, the note field of the details sheet has no focus and no keyboard comes up (K106).

When saving fails (proposal; S8, project rule: a sheet's errors show inside it):
Given: "Alle 4 Wochen" and amount 2 are picked, and saving the list fails.
When: I tap "Speichern" (or "Nicht mehr regelmäßig kaufen").
Then: the window stays open, with "Die Einkaufsliste konnte nicht gespeichert werden." as one error line directly above "Speichern"; "Alle 4 Wochen", amount 2 and the date stay as I picked them; the row of the details sheet is unchanged.
Must not: the error only as a snackbar behind the sheets; the window closes and my choices are lost.

Where the window opens: only from the row "Regelmäßig kaufen" in the details sheet of an entry on the list (K9), a favorite on the list included. The sheet of a tray tile (K121), so a ticked entry under "Zuletzt verwendet" or a favorite not on the list, has no such row (as before this change).

Large text (proposal): at text size 2.0 on a phone 360 × 640 dp, for "Eiweißbrot - Proteinkorn mit Leinsamen" with a standing order every 10 days:
Then: no text is cut and nothing overflows; the sentence under the title stands whole over several lines; the picks wrap to more rows; "Speichern" and "Nicht mehr regelmäßig kaufen" can be reached (the window scrolls, S3).
Phone only: how the window feels with the real keyboard and date picker.

### K140 (Look) – No underlined field in "Regelmäßig kaufen"; the picked pick looks like a picked recipe chip
Source: user finding 2026-12-23 in the phone test („eingabefelder sollen appweit nicht mehr mit nur einem strich dargestellt werden“); mock A 2026-12-23 (the picked pick filled, with a coloured border); K112 (the recipe chips are the picks on this page that have a picked state; the note picks of K106 have none). Proposal 2026-12-23 of the session, user may object.
Given: the window of K139 is open, "Andere" is picked, and I tap the number of days to type it.
Then: no field in the window is drawn with only a line under the text: not the number of days while I type it, not the date.
And: the picked pick looks like the picked recipe chip of K112; the other picks look like a recipe chip that is not picked.
Must not: an underlined date such as "Erstmals am: 30.12.2026"; a text field with only a line below it.
Phone only: the colours in light and dark mode.
Also (Changed 2026-12-23; source: rendered pictures of the session, proposal 2026-12-23, user may object): the title does not crowd the drag handle above it; above
„Speichern“ there is as much room as above the main button of the details
sheet; at large text (2.0) the date stands below „Zum ersten Mal“, not beside
it in narrow lines.
