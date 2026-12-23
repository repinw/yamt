# Product Search Hub – Acceptance Criteria

Feature: the product search ("Suche") with its actions, also used to search a
receipt line ("Bon-Zeile suchen") and to pick a food ("Lebensmittel wählen").

Sources used in this file:

- **Atlas 2026-12-09** = the atlas run comment on issue #1021 "Einheitlicher
  Look" (master 467a239b7, 2026-12-09), finding 2: on "Suche", "Bon-Zeile
  suchen" and "Lebensmittel wählen" the actions "KI" (now "Mit KI schätzen", User 2026-12-17, #1061) and "Erstellen" show the
  same icon.
- **Brief 2026-12-10** = the orchestrator's brief (not the user): the KI icon
  is chosen from the existing theme; the only requirement is that "KI" (now "Mit KI schätzen") and
  "Erstellen" are told apart by their icons.
- **Look rules** = `architecture/widgets-and-ui.md`, section "Look", and
  `lib/core/theme/CRITERIA.md` (T9: rounded icons only, no sparkle icon).
- **User 2026-12-10 (phone test)** = the user's objection to the "Barcode"
  button in the phone test of 2026-12-10: "das ist ein QR code und kein
  barcode".
- **User 2026-12-10 (phone test, variant F)** = the user's pick of variant F
  from the KI icon mock in the phone test of 2026-12-10: a speech bubble with
  a small camera at the lower right as a badge, one combined icon; the
  cutlery icon was rejected as "nichtssagend".
- **Session decision 2026-12-10** = "Session decision 2026-12-10 (user rule:
  small things decided by the session)": one KI icon everywhere, so the user
  recognizes it.
- **Errors rule** = `architecture/errors.md`: "A failure is an exception.
  Repositories and services throw. NEVER return false, null, or an empty
  value to hide a failure." and "NEVER catch an exception without rethrowing,
  logging, or showing it."
- **Architecture review 2026-12-10** = candidate 5 of the architecture review
  of 2026-12-10 (orchestrator brief, not the user): the yamt catalog and the
  search return an empty list on any error, so a failed search looks like
  "nothing found".
- **Barcode lookup rule** = the existing rule of the barcode scan in the
  search: nothing found only means "unknown barcode" when every source
  answered; an unreachable source with no result shows the offline message,
  not "unknown".
- **Session decision 2026-12-10 (failed sources)** = "Source: proposal
  2026-12-10, user may object": the session chose the display of a failed
  search from the existing pattern (the existing error text and retry button
  of the search page).

Not sources: the code and the tests. Behaviors that no source decides are not
written here; they are open questions, marked "Not decided:".

How texts are checked: a test compares the words of a text, not its case.

## Unified look (#1021)

### K1 – "Mit KI schätzen" shows the KI icon, apart from "Erstellen"
Note: label changed to „Mit KI schätzen“ (was „KI“), User 2026-12-17 (#1061).
Source: Atlas 2026-12-09, finding 2; Look rules (T9); User 2026-12-10 (phone
test, variant F).
Rule: wherever the search shows the actions "Mit KI schätzen" (was "KI") and
"Erstellen" together, "Mit KI schätzen" shows the KI icon: one combined icon, a speech bubble with a small
camera as a badge at its lower right. "Erstellen" shows a different icon.
The atlas saw the defect on three ways into the search (atlas names, not
screen titles): "Suche", "Bon-Zeile suchen", "Lebensmittel wählen". The rule
holds for each.
Must not: the same icon on both actions; a sparkle icon for "KI" (Look rules,
T9); a cutlery icon for "KI" (rejected by the user as "nichtssagend").
The same KI icon stands wherever the app offers the AI estimate: home K15
(Hinzufügen menu) and diary L1 (Essen quick actions).
Phone only: whether the badge reads as a camera at its size.
Changed by #940 (K13): the action "Erstellen" on the search page is now
"Selbst eintragen" (mock 940 "C · Start"). The rule stays: "Mit KI schätzen"
and "Selbst eintragen" show different icons.

### K2 – The barcode action shows a barcode, not a QR code
Source: User 2026-12-10 (phone test: "das ist ein QR code und kein barcode").
| Where the search offers scanning a barcode | Icon                         |
| ------------------------------------------ | ---------------------------- |
| the quick action "Barcode"                 | a barcode with vertical bars |
| the barcode row in the recipe search       | a barcode with vertical bars |
Must not: a QR code icon (a square of dots) for scanning a barcode.
Phone only: whether the icon reads as a barcode at its size.
Note: the Bon edit sheet in the scanner feature shows the same QR icon; it
belongs to another session and is not covered here.
Changed by #940 (K11): the quick action "Barcode" is now the button "Scannen"
beside the search field (with the text at the start, icon only while typing
or collecting). The rule stays: it shows a barcode with vertical bars.

The KI icon in the Hinzufügen menu and the diary quick actions is covered in
`lib/features/home/CRITERIA.md` (K15) and `lib/features/diary/CRITERIA.md`
(L1).

## Failed sources (architecture review 2026-12-10, candidate 5)

The text search of the search page ("Suche", "Bon-Zeile suchen",
"Lebensmittel wählen") asks two sources: the yamt catalog of shared foods and
the Open Food Facts search. K3 to K5 hold for each of the three ways into the
search.

### K3 – Nothing found and a source failed: error with retry
Source: Errors rule; Architecture review 2026-12-10; Barcode lookup rule (same
principle: nothing found means "no match" only when every source answered);
Session decision 2026-12-10 (failed sources), proposal 2026-12-10, user may
object.
| Online | yamt catalog | Open Food Facts | Page shows                                                       |
| ------ | ------------ | --------------- | ---------------------------------------------------------------- |
| yes    | failed       | nothing found   | "Produktsuche fehlgeschlagen." with the button "Erneut versuchen" |
| yes    | nothing found | failed         | "Produktsuche fehlgeschlagen." with the button "Erneut versuchen" |
| yes    | failed       | failed          | "Produktsuche fehlgeschlagen." with the button "Erneut versuchen" |
| no     | any          | any             | unchanged: "Ohne Verbindung keine Suche. Sobald du online bist, wird erneut gesucht." |
Given: the page shows "Produktsuche fehlgeschlagen.".
When: I tap "Erneut versuchen".
Then: the same text is searched again in both sources, and the page shows
the new result (products, the error, or "Keine passenden Produkte
gefunden.").
Must not: a failed search shown as "Keine passenden Produkte gefunden."; raw
error text (an exception, a status code, a server message) on the page.

### K4 – One source failed, the other found products
Source: Architecture review 2026-12-10; Session decision 2026-12-10 (failed
sources), proposal 2026-12-10, user may object.
| yamt catalog     | Open Food Facts  | Page shows                               |
| ---------------- | ---------------- | ---------------------------------------- |
| failed           | found 1 product  | that product, no error                   |
| found 2 products | failed           | those 2 products, no error               |
Must not: "Produktsuche fehlgeschlagen." or any other error next to found
products.

### K5 – Both sources answered with nothing
Source: Architecture review 2026-12-10 (a real "nothing found" stays as it
is); Session decision 2026-12-10 (failed sources).
Given: I am online and search a text, e.g. "xyzqq".
When: the yamt catalog and Open Food Facts both answer and find nothing.
Then: the page shows "Keine passenden Produkte gefunden." with the create
action, unchanged.
Must not: "Produktsuche fehlgeschlagen." when both sources answered.
Changed by #940 (K13, K21): the create action is now "Selbst eintragen" at
the bottom of the page (or above the keyboard or the bar, K13). When nothing is found, "Mit KI schätzen" and
"Selbst eintragen" stand directly under "Keine passenden Produkte
gefunden.", also with the keyboard open (S26, proposal 2026-12-22, user may
object; K13). With an own pack or a generic food found, K21 holds instead
of "Keine passenden Produkte gefunden.". This note does not apply to the
recipe search view, which #940 leaves as it is.

Not covered here: when the yamt catalog fails, the receipt line
pre-suggestions in the scanner keep the suggestions of the other sources. That
belongs to the scanner feature and is checked there by a technical test.

## Foto aus dem Dokumentenscanner (#764)

Whether a photo from the document scanner arrives in the product editor.

Sources of this section:
- "issue #764" means the issue text and its comments.
- "decision 2026-12-10" means: user decision relayed by the orchestrator on
  2026-12-10: "Das Ergebnis darf nicht still verschwinden; der User sieht eine
  Meldung, wenn kein Bild ankommt." A cancel by the cook stays silent; a
  cancel is not a lost photo.
- "session decision 2026-12-10" means: small points the user told the #764
  session to decide itself on 2026-12-10.
- "decision 2026-12-12" means: user decision 2026-12-12, asked directly in
  the #764 session: when the scanner gives no answer, the app shows only the
  message; the normal camera does not open by itself.
- "session decision 2026-12-12" means: small points the user told the #764
  session to decide itself on 2026-12-12.
- "decision 2026-10-13" means: user decision 2026-10-13 that the AI check of
  the front photo shows no messages (product-photo-ai-silent).

Out of scope (session decision 2026-12-10): reporting lost photos to an error
service. A log line that the phone's logcat shows in a release build is
enough; it is not a user-visible criterion.

The cook opens the product editor (own product, or editing an item) and taps
one of the two photo tiles. The document scanner opens. It hands back an
image, or a cancel, a failure, or nothing.

Both tiles (session decision 2026-12-10): every criterion below names the
tile "Vorderseite" and holds the same way for the tile "Nährwerte" (the
nutrition-table photo). F1's "no AI message" part comes from the front-photo
decision 2026-10-13; for "Nährwerte" it holds through the session decision.

Words used below:
- *cancel*: the cook leaves the scanner, or the normal camera opened as a
  fallback, on purpose without a photo.
- *lost photo*: no image reaches the editor and the cook did not cancel: the
  scanner reports a failure, reports success with no page, gives no answer at
  all after the cook is back in the app, or the photo comes back after the
  cook left the editor.
- *message*: a text the cook sees. No source fixes its wording yet; a test
  checks only that one shows.

### F1 – A scanned front photo shows on its tile
Source: issue #764; decision 2026-10-13.
Given: I am in the product editor and tap "Vorderseite".
When: the scanner hands back an image.
Then: the image shows on the "Vorderseite" tile.
Must not: any message about the photo or about what the AI read from it
(decision 2026-10-13).

### F2 – A cancel stays silent
Source: decision 2026-12-10; session decision 2026-12-10 (fallback camera).
Given: I am in the product editor and tap "Vorderseite".
When: I leave the scanner without a photo, or I close the normal camera that
opened as a fallback (F3, F4) without a photo.
Then: no message shows, and the "Vorderseite" tile is as it was before the
tap (empty, or with the earlier photo).

### F3 – A scan that ends with no page opens the normal camera
Source: issue #764 (comment on the first step, PR #768).
Given: I am in the product editor and tap "Vorderseite".
When: the scanner reports success but hands back no page.
Then: the normal camera opens, so I can take the photo there; a photo taken
there shows on the "Vorderseite" tile.
Must not: the editor goes back to how it was with nothing happening.

### F4 – A scanner failure opens the normal camera
Source: decision 2026-12-10; session decision 2026-12-10; issue #764
(comment: a failure must not look like a cancel).
Changed 2026-12-10: was "a failure shows a message"; the camera opening is
now the visible reaction.
Given: I am in the product editor and tap "Vorderseite".
When: the scanner reports a failure instead of an image or a cancel.
Then: the normal camera opens, as in F3; a photo taken there shows on the
"Vorderseite" tile.
Must not: the editor goes back to how it was with nothing happening, as
after a cancel.

### F5 – A scanner that gives no answer shows a message
Source: decision 2026-12-10; decision 2026-12-12; issue #764 (logcat: the
scanner closes, the app is in front again, and no photo arrives).
Given: I am in the product editor and tap "Vorderseite".
When: I come back from the scanner, and within a few seconds neither an
image nor a cancel arrives.
Then: a message shows.
Must not: the normal camera opens by itself (decision 2026-12-12).
Must not: the editor waits for ever.
The exact wait is not fixed by a source.

### F6 – After a lost photo the next tap is not silent either
Source: decision 2026-12-10; session decision 2026-12-10; session decision
2026-12-12; issue #764.
Given: a front photo was lost (F3, F4 or F5) and I am still in the app.
When: I tap "Vorderseite" again.
Then: a photo arrives on the tile (by the scanner or the normal camera), or a
message shows, or the scanner or the normal camera opens and I cancel it
(silent, as in F2). The tap never does nothing.

Given: the scanner gave no answer (F5), the message showed, and I have not
restarted the app since.
When: I tap "Vorderseite" again.
Then: the normal camera opens (session decision 2026-12-12: the scanner
stays blocked until the app restarts); a photo taken there shows on the
"Vorderseite" tile, and closing the camera without a photo is silent, as in
F2.
Note: this is not the camera opening "by itself" (F5); it opens on my own
tap.

### F7 – On the phone no front photo goes missing without a word
Source: issue #764; decision 2026-12-10.
Phone only: the loss happens only with the real document scanner on a phone.
Given: a release build on the phone.
When: I take front photos in the product editor again and again, until one
does not arrive.
Then: every try ends with the photo on the tile, the normal camera, a
message, or my own cancel; none ends with nothing.

### F8 – A photo that comes back after I left the editor shows a message
Source: decision 2026-12-10; session decision 2026-12-10; decision
2026-10-13.
Given: I tapped "Vorderseite" in the product editor.
When: I close the editor while the scanner or the normal camera is still
busy, and the photo comes back after that.
Then: a message shows that the photo did not arrive.
Must not: the photo vanishes with nothing said.
Must not: a message shows when the photo already showed on the tile and
only the AI reading of it ends after I left the editor; the AI reading is
silent (session decision 2026-12-10; decision 2026-10-13).

### F9 – A late scan after the "photo lost" message still shows
Source: decision 2026-12-10; session decision 2026-12-12.
Given: I tapped "Vorderseite", and the message from F5 showed, but the
scanner was only slow (e.g. I turned the screen off and on while it was
still loading) and opens after all.
When: I scan a page while I am still in the product editor.
Then: the photo shows on the "Vorderseite" tile.
Must not: the scanned photo is dropped without a word.
If I left the editor meanwhile, F8 applies.

### F10 – A photo that arrives while the editor is busy is not used
Source: session decision 2026-12-12; decision 2026-12-10.
Given: I am in the product editor, and it is still reading a photo for
"Vorderseite", or it is saving the product.
When: another photo for "Vorderseite" arrives (a late scan as in F9, or the
camera after a new tap).
Then: the reading of the first photo, or the save, carries on unchanged; the
arriving photo is not used, and the "photo lost" message shows.
Must not: two photos are read at once for one tile, so that name, brand or
size from one photo end up with the image of the other.
Must not: the arriving photo vanishes without a word.

K6 (Look): The AI action under the search field reads "Mit KI schätzen" (not "KI"). Source: User 2026-12-17, "passt so".
Changed by #940 (K13): the action no longer stands under the search field but
at the bottom of the page, beside "Selbst eintragen" (mock 940 "C · Start"),
or above the keyboard or the bar (K13, U14).
The text "Mit KI schätzen" stays.

## Rückfrage vor Datenverlust (Issue: #1091)

Sources:

- **Decision Eingabe** (user, 2026-12-17, „Ja, mit dazu“): X/Zurück in an
  editor with typed, unsaved input asks first, with the choice sheet of
  #1040 (`lib/core/widgets/CRITERIA.md` C1–C5): the question as title, one
  red row named after the deed with one sentence of what happens, no
  „Abbrechen“; X, scrim and back: nothing happens (Decision A, user,
  2026-12-17, „a“).
- **Decision Dialog** (user, 2026-12-19; see the shared rule in the diary
  file): since 2026-12-19 the question is the confirm dialog
  (`lib/core/widgets/CRITERIA.md` C6–C11), a dialog in the middle with the
  deed button „Verwerfen“ on the left (grey, red text) and the safe button
  „Weiter bearbeiten“ on the right; no X; scrim and back act like „Weiter
  bearbeiten“.
- **Funde**: #1062 („Zurück und X schließen den Editor ohne Rückfrage,
  obwohl Name, Fotos und Nährwerte ausgefüllt sind“; „Produkt erstellen:
  Zurück schließt das ausgefüllte Formular ohne Nachfrage“); orchestrator
  tally (X/Zurück drops typed input in the Produkteditor, 2 mentions).
- **Session 2026-12-17** and **proposal 2026-12-17**: the shared rule RA1–RA6
  and the session decisions E21–E33 in `lib/features/diary/CRITERIA.md`
  (section „Rückfrage vor Datenverlust (gemeinsame Regel)“); titles and sentences are proposals (E31); the user may object.

### K7 – Leaving the product editor with input asks first
Source: Decision Eingabe; Funde (#1062); diary RA4; proposal 2026-12-17 for
titles and sentences (E31). Changed 2026-12-19: Decision Dialog (confirm
dialog, deed button "Verwerfen", safe button "Weiter bearbeiten").
| Editor                                                         | What I did before X or system back                         | Leaving                                                                                                       |
| -------------------------------------------------------------- | ---------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------- |
| "Produkt erstellen" from the search                            | nothing                                                    | the editor closes, no question                                                                                |
| "Produkt erstellen" from the search                            | name "Dinkelbrot", 240 kcal per 100 g                      | asks: "Produkt verwerfen?", deed button "Verwerfen", sentence "Wir speichern das Produkt nicht."              |
| "Produkt erstellen" from the search                            | only a photo of the front                                  | asks, the same                                                                                                |
| "Produkt erstellen" from the search                            | only a scanned barcode                                     | asks, the same                                                                                                |
| "Produkt erstellen" from the search                            | typed "Dinkelbrot", then deleted it again                  | the editor closes, no question                                                                                |
| opened filled in: with the typed search text "Dinkelbrot", after an unknown barcode, from a recent item, or from a receipt line | nothing                    | the editor closes, no question                                                                                |
| opened filled in, as in the row above                          | kcal changed                                               | asks: "Produkt verwerfen?", as for a new product                                                              |
| the editor of the saved Vorrat item "Dinkelbrot"               | nothing                                                    | the editor closes, no question                                                                                |
| the editor of the saved Vorrat item "Dinkelbrot"               | kcal changed from 240 to 250                               | asks: "Änderungen verwerfen?", deed button "Verwerfen", sentence "Das Produkt bleibt, wie es war."            |

| What I do on the question                   | Expected                                                          |
| ------------------------------------------- | ----------------------------------------------------------------- |
| tap "Verwerfen"                             | the editor closes; nothing is saved                               |
| tap "Weiter bearbeiten", the scrim, or back | the editor stays open with name, photos and nutrition values as I left them |
And: "what it opened with" is what the editor shows right after it opened,
filled-in values included.
And: the editor asks wherever it opens, also from a receipt line; nothing
of the receipt pages themselves changes (E24).
And: saving, and "Fertig" on an unchanged saved item, close the editor
without a question, as today.
Must not: name, photos or nutrition values are lost without the question;
an X on the question; a button "OK", "Ja" or "Abbrechen".

### K8 – Leaving the KI search with photos or text asks first
Source: Decision Eingabe; diary RA4; proposal 2026-12-17 for title and
sentence (E31). Changed 2026-12-19: Decision Dialog (confirm dialog, safe
button "Weiter bearbeiten").
Given: I open "KI" from the search.
| What I did before X or system back                                   | Leaving                        |
| -------------------------------------------------------------------- | ------------------------------ |
| nothing                                                              | the page closes, no question   |
| took one photo                                                       | asks                           |
| typed "Teller Nudeln mit Pesto"                                      | asks                           |
| tapped the chip "Große Portion" only                                 | asks                           |
| typed "Teller", then deleted it again                                | the page closes, no question   |
| opened it to estimate a saved KI food again, with its text and photos, and changed nothing | the page closes, no question |
| opened it with the search text "Nudeln" as description, and changed nothing | the page closes, no question |
Then (when it asks): the confirm dialog "KI-Suche verwerfen?" with the
sentence "Wir speichern deine Fotos und deine Beschreibung nicht.", the
deed button "Verwerfen" and the safe button "Weiter bearbeiten".
| What I do on the question                   | Expected                                                   |
| ------------------------------------------- | ---------------------------------------------------------- |
| tap "Verwerfen"                             | the page closes; nothing is sent to the KI or saved        |
| tap "Weiter bearbeiten", the scrim, or back | the page stays open with my photos and text                |
And: the button that starts the estimate never asks; it works as today.
Must not: my photos or text are lost without the question; an X on the
question; a button "OK", "Ja" or "Abbrechen".

## Plain foods: getting them, and the recipe (issue #967)

Getting plain foods (Grundlebensmittel) from the search server, and the
recipe line "Egal, irgendeins". What the app keeps of a picked plain food,
and that it never reaches other users, stands in inventory/CRITERIA.md,
section "Plain foods (Grundlebensmittel, issue #967)", GF1 to GF11, with
its sources and words; they hold here too. How the search page shows the
hits belongs to the section "Die neue Suche (#940)" (branch
feat/940-search-hub-ui), cited as #940, "<title>".

More sources of this section:
- **Phone test #1093 (2026-12-22)** = the user's phone test of 2026-12-22:
  the recipe line "240 g Reis" became "Gekochter Reis" with 130 kcal per
  100 g by the AI estimate, and "Alles bereit" showed about 132 kcal per
  portion instead of about 272.
- **Server API** = the search server's description of its plain food part
  (ROADMAP, phase 10, live since 2026-12-22): the search answers brands and
  plain foods in one answer; a printed receipt line gets no plain foods; a
  name-only request for recipe lines answers the raw form unless the line
  says "gekocht".
- **No word lists** = the user's hard rule: no new word lists in food or
  step matchers in the app.

Example foods for the recipe (server data, per 100 g unless noted):
| Plain food   | kcal | Portions (counted ones marked *)              |
| ------------ | ---- | --------------------------------------------- |
| Reis, roh    | 351  | "1 Portion" 55 g                              |
| Reis, gekocht | 117 | "1 Portion" 160 g                             |
| Ei, roh      | 135  | "1 Stück" 55 g*                               |
| Ei, gekocht  | 144  | "1 Stück" 56 g*                               |
| Apfel        | 58   | 90 g*, 125 g* ("1 Stück, mittel"), 165 g*     |
| Zwiebel      | 34   | "1 Stück" 160 g*                              |
| Knoblauch    | 97   | "1 Zehe" 3 g                                  |
| Baguette     | 252  | "1 Scheibe (3 cm)" 30 g, "1 Stück" 300 g*     |
| Olivenöl     | 899  | "1 EL" 10 g                                   |
| Milch, 3,5 % Fett (per 100 ml) | 62 | "1 Glas, klein" 150 ml, "1 Glas" 200 ml |

### GF12 – Each way in asks for plain foods in the order it needs
Source: User 2026-12-22 (#967: "Brot" shows a plain bread instead of
brands); #967 plan, proposal ("Selbst entschieden": in the diary the cooked
form first, for recipe and Vorrat the raw one; which form is raw comes from
the server); #940, "Typed search: own packs, then generic foods, then
brands" (Essen and Kombinieren eaten first, Vorrat and Beleg raw first);
App plan 2026-12-22, Nachtrag (the search from a receipt sends store, brand
and weight; one request, not two); Server API; scanner B1 to B3 (the
automatic search of a receipt line is unchanged); proposal 2026-12-22
(criteria) for the recipe search, the meal row and "Produkt suchen".
I type "Reis". The way in asks the search server for plain foods in this
order ("eaten first" answers Reis, gekocht, then Reis, roh; "raw first" the
other way round):
| Way in                                                         | Asks for                      |
| -------------------------------------------------------------- | ----------------------------- |
| Essen (the diary search)                                       | eaten first                   |
| Kombinieren                                                    | eaten first                   |
| Vorrat, "Lebensmittel hinzufügen"                              | raw first                     |
| Beleg, "Bon-Zeile suchen" of a Lidl receipt (the search sends store "Lidl", as today) | raw first; plain foods come with the store too |
| Rezept, the search for a recipe line in the Kochmodus          | raw first                     |
| the eat page of a meal, filling an open row                    | raw first                     |
| "Produkt wechseln", then "Produkt suchen oder Barcode scannen" | raw first                     |
| a scanned or typed barcode                                     | no plain foods; the barcode lookup as today |
| the automatic suggestions of a receipt line (scanner B1 to B3) | no plain foods; the suggestions as today |
| the suggestions of "Produkt wechseln" (inventory K15)          | no plain foods; as today      |
How the plain foods show on the page is #940's (#940, "Typed search: own
packs, then generic foods, then brands"); for the recipe search, the meal
row and "Produkt wechseln" this row fixes only the order the app asks for.
Each typed search is one request to the search server, which answers the
brands and the plain foods together.
Which plain foods belong to a word, and which form is raw, come from the
server; the app has no list of its own.
Must not: a plain food set on a receipt line by itself (scanner, "the app
never picks a product for a receipt line by itself"); a second request for
the plain foods.

### GF13 – The search server fails: no plain foods and no server brands, the catalog still answers
Source: Server API (brands and plain foods come in one answer, so they fail
together); K3, K4; #940, "Without generic foods the page still works";
proposal 2026-12-22 (criteria).
| Online | yamt catalog          | Search server            | Page shows                                                         |
| ------ | --------------------- | ------------------------ | ------------------------------------------------------------------ |
| yes    | found "Apfel" (a catalog product) | failed       | that catalog product; no plain food; no error (as K4)              |
| yes    | nothing found         | failed                   | "Produktsuche fehlgeschlagen." with "Erneut versuchen" (as K3)     |
| yes    | failed                | found Apfel and brands   | Apfel and the brands; no error (as K4)                             |
| yes    | nothing found         | answered: no plain food, no brand | "Keine passenden Produkte gefunden." (K5)                 |
| yes    | nothing found         | answered: Apfel, no brand | Apfel; no error                                                   |
| no     | any                   | any                      | the offline text, as K3; "Zuletzt" still offers plain foods (inventory GF4) |
"Erneut versuchen" asks the catalog and the search server again; plain foods
come back with the brands.
Note: #940, "Without generic foods the page still works" has a row where the
plain foods fail and the server brands are found; with one answer for both
that cannot happen.

### GF14 – "Egal, irgendeins" takes the plain food in its raw form
Source: User 2026-12-22 (#967: "Egal, irgendeins" takes the plain food, "Ja,
allgemeines"; the AI estimates only what is not in the list); #967 plan,
proposal ("Selbst entschieden": a recipe means the raw form unless it says
"gekocht"; the name is not in the address of the request and not logged;
the app never takes anything from the Vorrat by itself); App plan
2026-12-22, Nachtrag (units); phone test #1093 (2026-12-22); No word lists;
per row as noted.
Given: in the Kochmodus a recipe line asks "Welche … hast du?" and I tap
"Egal, irgendeins".
Then: the app asks the search server once, with up to three readings of the
line, each only once, in this order (source: coordinator 2026-12-22,
proposal, user may object):
1. the whole text of the line without amount and measure, comma and
   bracket included ("Reis, gekocht", "Reis (gekocht)");
2. the food with the words in front of it ("gekochter Reis", "saure Sahne",
   "rote Linsen");
3. the main noun alone ("Eier" for "2 große Eier", "Zwiebel" for "1 Zwiebel,
   fein gewürfelt").
The first reading the list knows wins; when it knows none, the AI estimates
as today (GF15). The app holds no word list for this (No word lists).
The line gets that food with exactly what it needs, as a new food that goes
into the Vorrat and is used up by the cooking, as with the AI estimate
today.
| Recipe line                                        | Food taken            | The line takes                 | kcal of the line (exact) | Row source |
| -------------------------------------------------- | --------------------- | ------------------------------ | ------------------------ | ---------- |
| 240 g Reis                                         | Reis, roh (351)       | 240 g                          | 842,4                    | user; phone test #1093 |
| 240 g gekochter Reis                               | Reis, gekocht (117)   | 240 g                          | 280,8                    | #967 plan, proposal |
| 240 g Reis, gekocht                                | Reis, gekocht (117)   | 240 g                          | 280,8                    | coordinator 2026-12-22 |
| 240 g Reis (gekocht)                               | Reis, gekocht (117)   | 240 g                          | 280,8                    | coordinator 2026-12-22 |
| 200 g saure Sahne                                  | saure Sahne (119)     | 200 g                          | 238                      | coordinator 2026-12-22 |
| 100 g rote Linsen                                  | Linsen, rot (334)     | 100 g                          | 334                      | coordinator 2026-12-22 |
| 2 große Eier                                       | Ei, roh (135)         | 2 Stück of 55 g, 110 g         | 148,5                    | coordinator 2026-12-22 |
| 1 Zwiebel, fein gewürfelt                          | Zwiebel (34)          | 1 Stück of 160 g               | 54,4                     | coordinator 2026-12-22 |
| 200 ml Milch                                       | Milch, 3,5 % Fett (62 per 100 ml) | 200 ml             | 124                      | app plan |
| 50 ml Olivenöl                                     | Olivenöl (899 per 100 g) | 50 ml, counted as 50 g      | 449,5                    | app plan (1 ml as 1 g, as the Kochmodus counts today) |
| 2 EL Olivenöl                                      | Olivenöl              | 30 g (2 level EL of 15 g, as the Kochmodus counts spoons today) | 269,7 | app plan; proposal 2026-12-22 (criteria) |
| 2 EL Olivenöl, the recipe gives 1 EL = 12 g        | Olivenöl              | 24 g                           | 215,76                   | app plan |
| 2 Eier                                             | Ei, roh (135)         | 2 Stück of 55 g, 110 g         | 148,5                    | app plan |
| 2 Äpfel                                            | Apfel (58)            | 2 Stück of 125 g (the medium size), 250 g | 145           | app plan |
| 1 Zwiebel                                          | Zwiebel (34)          | 1 Stück of 160 g               | 54,4                     | app plan |
| 1 Zwiebel, the recipe gives one 80 g               | Zwiebel               | 1 Stück of 80 g                | 27,2                     | app plan |
| 3 Zehen Knoblauch, the recipe gives one Zehe 5 g   | Knoblauch (97)        | 3 Stück of 5 g, 15 g together  | 14,55                    | app plan; coordinator 2026-12-22 (pieces) |
| 2 Scheiben Baguette, the recipe gives one 30 g     | Baguette (252)        | 2 Stück of 30 g, 60 g together | 151,2                    | app plan; coordinator 2026-12-22 (pieces) |
| 3 Zehen Knoblauch, no weight in the recipe; the estimate says 4 g for one | Knoblauch (97) | 3 Stück of 4 g, 12 g together | 11,64         | user; Coordinator 2026-12-22 (b) |
| 2 Scheiben Baguette, no weight in the recipe; the estimate says 35 g for one | Baguette (252) | 2 Stück of 35 g, 70 g together | 176,4    | user; Coordinator 2026-12-22 (b) |
| 1 Knoblauch (a count; Knoblauch has no counted portion), no weight; the estimate says 50 g for one | Knoblauch (97) | 1 Stück of 50 g | 48,5 | user; Coordinator 2026-12-22 (b) |
| 1 Pandanblatt (not in the list)                    | the AI estimate, as today | as today                   | as today                 | user |
A count of pieces ("2 Eier") takes the medium size when the food has one,
else its smallest counted portion. A line in pieces or in a measure stays in
pieces, also when the weight of one piece comes from the AI estimate.

What "the recipe gives" means, and the order for the weight of one piece.
Source: User 2026-12-22 (the AI estimates only what is not in the list);
phone test 2026-12-23 (a saved recipe "2 Eier" took 50 g per egg, 68
instead of 74 kcal per egg, from the AI's weight of the line).
"The recipe gives" a weight only when the recipe itself carries it for the
line or the cook typed it for the line. A weight the AI estimated for a line
of a saved or generated recipe is an estimate, not a weight the recipe
gives.
The weight of one piece of a plain food comes from the first of these that
exists:
1. a weight the recipe gives or the cook typed for the line;
2. for a line that counts pieces, the list's counted portion: the medium
   size, else the smallest counted portion;
3. the AI weight the recipe already has for the line, divided by the
   line's count; the AI is not asked again;
4. the AI estimate asked now, as in the rows above.
Given: a saved recipe that has an AI weight for each line, as almost every
saved recipe has.
| Recipe line         | Weight the recipe holds for the line | Food taken     | The line takes                 | kcal of the line (exact) |
| ------------------- | ------------------------------------ | -------------- | ------------------------------ | ------------------------ |
| 2 Eier              | AI 100 g                             | Ei, roh (135)  | 2 Stück of 55 g, 110 g         | 148,5                    |
| 1 Zwiebel           | AI 100 g                             | Zwiebel (34)   | 1 Stück of 160 g               | 54,4                     |
| 1 Zwiebel           | typed by the cook, 80 g              | Zwiebel (34)   | 1 Stück of 80 g                | 27,2                     |
| 3 Zehen Knoblauch   | AI 15 g                              | Knoblauch (97) | 3 Stück of 5 g, 15 g together; the AI is not asked | 14,55 |
| any line above      | none                                 | as in the rows above | as in the rows above     | as in the rows above     |
Must not: an AI weight of the recipe's line replaces the counted portion of
the list.
Outside this, and as today: the amount a line takes from a normal product
or from an item already in the Vorrat, lines in spoons, lines without an
amount, and the AI estimate for a food that is not in the list ("1
Pandanblatt").
A measure ("3 Zehen", "2 Scheiben", "2 Stangen Lauch") is told apart from a
count of pieces this way (coordinator 2026-12-22, as built; user may
object): a measure is one the reading of a recipe line knows today, or a
capitalized word ahead of the food's name ("Stangen" in "2 Stangen Lauch");
a small word ahead of it ("große", "rote") leaves the line a count. The app
never matches the measure to a portion name such as "1 Zehe" (No word
lists).
The food name of the line goes in the body of the request, not in its
address.
The request carries the language of the device, as the search does today
(proposal 2026-12-22, user may object).
Must not: "240 g Reis" counted as cooked rice (phone test #1093: 130 kcal
per 100 g, about 132 kcal per portion instead of about 272); "240 g
gekochter Reis" counted as raw rice; "200 g saure Sahne" counted as Sahne
(308); "2 Eier" as Ei, gekocht; "2 Scheiben Baguette" as 2 × 300 g; a Vorrat item taken for the
line by itself.
A line in spoons counts the spoon as the Kochmodus does today (the recipe's
weight of one spoon, else a level EL of 15 g); the list's own "1 EL"
portion (10 g for Olivenöl) is not used for it, because that would mean
matching "EL" to a portion name (No word lists).
A line in pieces or in a measure that has no weight from the recipe and no
counted portion to use ("3 Zehen Knoblauch", "2 Scheiben Baguette", "1
Knoblauch"): the values come from the list, and only the weight of one piece
comes from the AI estimate, which today already gives a weight for one
portion (source: Coordinator 2026-12-22 (b) = the coordinator's decision of
2026-12-22, applying the user's "the AI estimates only what is not in the
list"; user may object). The AI is asked with the measure of the line
("Scheiben Baguette", "Zehen Knoblauch"), not with the food alone, so it
gives one slice or one clove and not a whole portion (coordinator
2026-12-22, proposal, user may object).
Must not: the kcal, fat, carbs or protein of the estimate for such a line;
"2 Scheiben Baguette" as 2 × 300 g.
Known limits (coordinator 2026-12-22, user may object):
- "getrocknete Tomaten" is not in the list but "Tomaten" is, so the line
  counts as fresh tomatoes, as the AI estimate does today; the fix is an
  entry in the server list.
- A measure in lower case or in English that the app does not know ("2 jars
  tomatoes") counts as pieces.

### GF15 – Without a plain food, "Egal, irgendeins" estimates as today
Source: User 2026-12-22 (#967: the AI estimates only what is not in the
list); App plan 2026-12-22 (also when the server does not answer);
Coordinator 2026-12-22 (b) for the weight of one piece (GF14).
| Search server for the readings of the line (GF14) | AI estimate | Expected                                               |
| --------------------------------- | ----------- | ---------------------------------------------------------------------- |
| answers with Reis, roh ("240 g Reis") | –       | Reis, roh (GF14); the AI is not asked                                  |
| answers with Knoblauch ("3 Zehen Knoblauch", no weight) | answers 4 g for one | Knoblauch, 3 Stück of 4 g, 12 g together (GF14); the AI is asked only for the weight, with "Zehen Knoblauch" |
| answers with Knoblauch ("3 Zehen Knoblauch", no weight) | fails | "Die Schätzung hat nicht geklappt. Bitte versuche es erneut." under the button, as today; nobody knows the weight |
| answers "not in the list" for every reading | answers | the AI estimate, as today                                      |
| fails or is not reachable         | answers     | the AI estimate, as today                                              |
| fails or is not reachable         | fails       | "Die Schätzung hat nicht geklappt. Bitte versuche es erneut." under the button, as today |
Must not: an error only because the search server failed while the AI
answered.

### GF16 – The Kochmodus does not call a plain food estimated
Source: inventory GF7; User 2026-12-22 (#967); proposal 2026-12-22
(criteria) for the card text and the name.
Given: "Egal, irgendeins" took Reis, roh for the line "240 g Reis" (GF14).
Then:
- the line's food is named "Reis" (the name the server gives, without its
  addition, as a search row with a single plain food shows it, inventory
  GF2);
- its card reads "240 g eingetragen. Wir nehmen alles.", the text of a new
  food that the line takes whole;
- when "240 g Reis" is the only line of a recipe for 4 portions, the line
  counts 842,4 kcal and "Alles bereit" reads "Pro Portion · 211 kcal"
  (210,6 rounded to a whole number, as the page rounds today), without "≈".
| "Egal, irgendeins" took | Card reads                                |
| ----------------------- | ----------------------------------------- |
| Reis, roh, 240 g        | "240 g eingetragen. Wir nehmen alles."    |
| Ei, roh, 2 Stück        | no "Werte geschätzt"                      |
| Knoblauch, 12 g, the weight of one Zehe estimated (GF14) | no "Werte geschätzt" (the values come from the list) |
| the AI estimate for "1 Pandanblatt" | "Werte geschätzt. Wir nehmen …" as today |
Must not: "Werte geschätzt" for a plain food.

The texts under the button "Egal, irgendeins" (source: proposal 2026-12-22,
coordinator, user may object; true for the list and for the AI estimate
alike). The button itself stays as it is.
| State                | German                                  | English                            |
| -------------------- | --------------------------------------- | ---------------------------------- |
| before the tap       | "Wir nehmen typische Werte für dich."   | "We'll use typical values for you." |
| while it works       | "Wir suchen typische Werte …"           | "Looking up typical values …"      |
Must not: "Wir schätzen die Werte für dich." or "Wir schätzen die Werte …".
## Die neue Suche (#940)

The search page gets a new layout (direction C with a plus on every hit),
and the cook can collect several foods for the diary or the Vorrat without
leaving the search.

Sources of this section (folder
`side-session-notes/local_1944b9ec-9af2-4ff2-83a8-86f1f94a1ba3/suche-940/`):

- **Mock 940 "<board>"** = a board of the canvas "Suche neu (#940)",
  https://claude.ai/artifact/BDSwJwtvx15y1SqBSvwWsz, files
  `project/<board>.dc.html`, renders in `bilder/`. Chosen boards: "C · Start"
  (Main), C-Hafer, C-Apfel, C-Brot, C-Reis, C-Hell, C-Gross, M1 to M6, V1 to
  V5, Einstiege. The A, B and D boards were not chosen and are not sources.
  The food values for Haferflocken, Birne, Banane (nutrients) and Mehl in
  the mocks are made up and are not criteria. The values for Apfel, Brot,
  Toastbrot and Reis are real.
- **U1 … U12** = the user's decisions of 2026-12-22 in `entscheidungen.md`,
  also in the comments of issue #940 (U8, U9 also in #967; U12 relayed by
  the orchestrator).
- **U13 … U15** = the user's decisions at the phone test of 2026-12-23
  (`entscheidungen.md`, section "Runde 2").
- **S1 … S76** = small points the #940 session decided on 2026-12-22 and
  2026-12-23 (`entscheidungen.md`): proposal, user may object. Not the
  user's decisions. S30 is superseded by U14, the picture part of S67 for
  brand rows by U13.
- **Proposal 2026-12-22 (criteria)** = small points the criteria agent
  decided on 2026-12-22, following the rest of the app: proposal
  2026-12-22, user may object.
- **#967 plan** = comment 7932577270 on issue #967 (generic foods). Its table
  "Entscheidungen des Users" holds user decisions; its "Vorschlag" and
  "Selbst entschieden" parts are proposals and are named as such.
- **#350 (2026-12-11)** = the user's words in #350: kcal, fat, carbs,
  protein in the order of German packs; missing values visible.
- **#523** = issue #523 (the meal can be changed at the top right as today).
- **Look rules** = `architecture/widgets-and-ui.md` (light and dark, large
  text, tap targets at least 48 by 48, icon buttons with a label) and the
  user rule "fixed macro colours on the numbers only".

Words used below:

- *way in*: where the cook opens the search from: Essen (diary), Vorrat
  (Hinzufügen), Kombinieren, Beleg (a receipt line), Rezept (a recipe line).
- *generic food*: a food without a brand from the server list of #967
  ("Apfel", "Brot", "Reis, gekocht"). The list is built elsewhere and may
  deliver nothing.
- *own pack*: a food that lies in the Vorrat with something left.
- *collect*: tap the plus on a row; the food goes into the collection, the
  search stays open, nothing is saved yet.
- *the bar*: the strip at the bottom that shows the collection.
- *the list*: the page that shows everything collected.

### K9 – No page title; the search field names the way in
Source: mock 940 "Einstiege" and "C · Start"; mock 940 M2, V1 ("Noch etwas?").
The page has no title row. At the top stands the search field with a back
arrow at its left, and the scan button beside it. The field's hint names the
way in:
| Way in                                           | Hint in the empty field        |
| ------------------------------------------------ | ------------------------------ |
| Essen                                            | "Was hast du gegessen?"        |
| Vorrat, Hinzufügen                               | "Was kommt in den Vorrat?"     |
| Kombinieren                                      | "Was kommt dazu?"              |
| Beleg, line "HAFERFL ZART"                       | "Was ist HAFERFL ZART?"        |
| Rezept, line "250 g Haferflocken"                | "Lebensmittel suchen" (S56)    |
| "Produkt wechseln", item "Haferflocken"          | "Welches Produkt ist es?" (S57) |
| Essen or Vorrat with at least one food collected | "Noch etwas?"                  |
S56, S57 (proposal 2026-12-22, user may object): the recipe search no longer
says "Welche … hast du?" (wrong gender for "Mehl", and its heading already
asks), and "Was ist …?" stays for Beleg only.
While the field is empty it shows a microphone; while I type it shows an "x"
that empties the field.
Way in Beleg (S31, proposal 2026-12-22, user may object): the search opens
with the line's name already in the field as search text, as today, so hits
stand there at once. The hint "Was ist …?" shows as soon as the field is
empty.
| Way in Beleg, line "HAFERFL ZART" | Field shows                           |
| --------------------------------- | ------------------------------------- |
| the search opens                  | the text "HAFERFL ZART", and its hits |
| I empty the field with the "x"    | the hint "Was ist HAFERFL ZART?"      |
Keyboard on opening (S32, proposal 2026-12-22, user may object; mock 940
"C · Start" shows the keyboard closed; the user was asked on 2026-12-22 and
has not answered yet): the search opens with the keyboard closed, in every
way in. The keyboard opens when I tap the field.
Must not: a page title such as "Lebensmittel essen" or "Zum Vorrat
hinzufügen" above the field.
Note: the mocks show only the top of the recipe way in. K10 to K21 do not
cover the recipe search (it has its own view, whose look stays); only this
hint, K28, the order of the product hits (K20, S35) and the generic foods
(K44) hold there. K2's row
for the recipe search stays.

### K10 – The back arrow leaves the search
Source: mock 940 "C · Start" (back arrow, label "Zurück"); S4 for the case
with something collected (K31).
Given: nothing is collected.
When: I tap the back arrow or the phone's back.
Then: the search closes and I am where I came from. Nothing is saved.

### K11 – The scan button: with its text at the start, icon only otherwise
Source: mock 940 "C · Start", C-Hafer, M2, V1, "Einstiege"; K2.
| State                          | Scan button                         |
| ------------------------------ | ----------------------------------- |
| field empty, nothing collected | barcode icon and the text "Scannen" |
| I type                         | barcode icon only                   |
| at least one food collected    | barcode icon only                   |
In every state the button has the screen reader label "Scannen" and opens
the barcode scan, as the barcode action did before.
Phone only: the scan itself needs the camera.

### K12 – The start lists "Zuletzt" with kcal and macros
Source: mock 940 "C · Start"; #350 (2026-12-11); Look rules; proposal
2026-12-22 (criteria) for the unit of a drink row.
Given: the field is empty.
Then: the page shows the heading "Zuletzt" with "je 100 g" at its right, and
below it the recently picked foods. Each row shows:
- a picture or icon at the left and the food's name;
- the kcal at the top right ("58 kcal"), and below the name "F", "KH", "E"
  with their values, in this order (fat, carbs, protein);
- at the right of the second line the stock text (K16), or else the package
  size ("400 g"), or else nothing;
- a plus at the right end (where K28 allows it).
Per 100 g or per 100 ml (S28, proposal 2026-12-22, user may object; holds
also for K17, K20, K23): a food counts per 100 ml when its package size is in
ml or l, or the Vorrat holds it in ml; otherwise per 100 g. A generic food
uses its own basis from the server.
| Food                                         | Basis      |
| -------------------------------------------- | ---------- |
| package size "1 l"                           | per 100 ml |
| package size "500 ml"                        | per 100 ml |
| package size "500 g"                         | per 100 g  |
| no package size, Vorrat holds it as "600 ml" | per 100 ml |
| no package size, not in the Vorrat           | per 100 g  |
| generic "Milch, 3,5 % Fett", server per 100 ml | per 100 ml |
A brand hit also counts per 100 ml when the server names its values per
100 ml (S66, phone test of the icons 2026-12-23, "828 kcal/100 g" on a
product with values per 100 ml; proposal, user may object). The basis rules
the row, the order (K20) and the plus (K23).
| Brand hit                                          | Right of the second line | Plus takes (Essen) |
| -------------------------------------------------- | ------------------------ | ------------------ |
| "Olivenöl", no size, server values per 100 ml, 828 kcal | "je 100 ml"         | 100 ml             |
| "Orangensaft", 1 l, server values per 100 g        | "1 l · je 100 ml", as today | –               |
| "Olivenöl", no size, server values per 100 g       | nothing (the heading says "je 100 g") | –     |
| "Avocadoöl", no size, 828 kcal, saved before in my own catalog (no basis stored), found again on the server per 100 ml with the same barcode and values | one row, "je 100 ml" | 100 ml |
The server's basis also holds when I saved the same product before (S66,
proposal 2026-12-23, user may object).
The values are per 100 g. A food whose values are per 100 ml shows
"je 100 ml" on its own row (proposal: the heading says "je 100 g", so a milk
row must not read as 100 g).
Which foods "Zuletzt" lists, and in which order, #940 does not change.
Must not: a "Nährwerte verifiziert" badge; a Vorrat icon on a food that is
not in the Vorrat.

### K13 – The two actions "Mit KI schätzen" and "Selbst eintragen" are always there
Source: mock 940 "C · Start", C-Apfel (keyboard closed); K1, K6; U14 (user
2026-12-23 at the phone test: "mit ki schätzen und selsbt eintragen soll mit
der tastatur hoch gehen", and with a food collected one could no longer
estimate or create one); S26; S70 for large text (session proposal, user may
object).
Two buttons side by side, "Mit KI schätzen" and "Selbst eintragen", are
always there. They do what "KI" and "Erstellen" did.
| Page                                   | Keyboard | Collected | The two actions                                      |
| -------------------------------------- | -------- | --------- | ---------------------------------------------------- |
| start or hits                          | closed   | nothing   | at the bottom of the page                            |
| start or hits                          | open     | nothing   | directly above the keyboard                          |
| start or hits                          | closed   | something | directly above the bar (K24)                         |
| start or hits                          | open     | something | directly above the bar, which stands above the keyboard |
| "Keine passenden Produkte gefunden."   | open or closed | any | directly under that text (S26), once, not also at the bottom |
| start or hits, text size 2.0           | open     | any       | at the end of the hits or of "Zuletzt", so rows stay visible (S70) |
At large text "Zuletzt" keeps its place when the keyboard opens or closes:
the page has the same layout with and without the actions at the end (S74,
session proposal 2026-12-23, user may object).
While something is collected, the result of either action joins the
collection, as the plus does (U14). It goes to the day and meal of the
collection, not to those of the way in (S73, a fault found in the review of
round 2 and fixed). A day or meal changed on the AI page or the own entry
page itself again holds for everything (S61, K29).
An AI estimate and an own product always join as a new food, also when one
with the same name is already collected (S76, session proposal 2026-12-23,
user may object); the plus, the scan and a row tap still keep a food only
once (S62, K29).
If the keyboard was open, it is open again once the food from either action
has joined, as after the plus (K22) and the scan (S75, session proposal
2026-12-23, user may object).
| Collected  | I do                                            | Collected after                 |
| ---------- | ----------------------------------------------- | ------------------------------- |
| Apfel 90 g | "Mit KI schätzen", the estimated food is confirmed | Apfel 90 g and the estimated food (count 2) |
| Apfel 90 g | "Selbst eintragen", a new product saved          | Apfel 90 g and the new product (count 2) |
| "Gemischter Salat" from an AI estimate | "Mit KI schätzen" again, "Gemischter Salat" confirmed | two foods "Gemischter Salat" (count 2) (S76) |
| "Skyr", Milbona, collected by the plus | "Selbst eintragen", a product "Skyr", Milbona saved | both, as two foods (count 2) (S76) |
| Apfel 90 g, keyboard open | "Mit KI schätzen", estimate confirmed  | Apfel and the estimate; the keyboard is open again (S75) |
| Apfel 90 g, for "Heute · Frühstück"; in the list changed to "Gestern · Abendessen" | "Mit KI schätzen", estimate confirmed unchanged | everything goes to "Gestern · Abendessen" (S73) |
Superseded: S30 (actions hidden with the keyboard open) and the rule that
the bar stands instead of the actions (U14 replaces them).
Must not: the actions hidden while the keyboard is open or something is
collected.

### K14 – Typed search: own packs, then generic foods, then brands
Source: U10; U9; S24; S23 (names); mock 940 C-Hafer, C-Brot, C-Reis, C-Apfel.
When I type, the hits stand in three parts:
1. on top, in one card: my own packs (K15), then the generic foods, at most
   three (U9);
2. the heading "Bestimmte Marke" with "je 100 g" at its right, only when
   at least one brand hit stands below it (S27, proposal 2026-12-22, user
   may object);
3. the brand hits (K17, K20). A brand hit that already stands on top as an
   own pack (same barcode) does not stand there again (S33, K17), unless
   that own pack lacks a value (S46, K17).
A generic food that lies in the Vorrat with something left stands on top only
once, as the own pack, not again as a generic row (S54, proposal 2026-12-22,
user may object; like S33 for brands). The order of the brand hits (K20)
still goes by it.
The Vorrat cannot be loaded (S58, proposal 2026-12-22, user may object): one
quiet line "Den Vorrat konnten wir nicht laden." stands above the hits; the
other hits show and can be collected, as new foods. In "Produkt wechseln" a
replaced item whose amount is then unknown is asked for; a portion is never
taken as its stock.
On the empty start (S68, session proposal 2026-12-23, user may object): when
the Vorrat cannot be loaded and "Zuletzt" cannot either, the start shows only
"Zuletzt ausgewählte Produkte konnten nicht geladen werden." with "Erneut
versuchen". The quiet line shows only for a typed word, or on the start
when "Zuletzt" loaded anyway.
| Field | Vorrat     | "Zuletzt"  | Page shows                                                              |
| ----- | ---------- | ---------- | ----------------------------------------------------------------------- |
| empty | not loaded | not loaded | only "Zuletzt ausgewählte Produkte konnten nicht geladen werden." and "Erneut versuchen" |
| empty | not loaded | loaded     | the quiet line, then "Zuletzt" without stock texts                      |
| "Apfel" | not loaded | any      | the quiet line, then the hits                                           |
| Way in             | Typed   | Own pack in the Vorrat | Card on top                    |
| ------------------ | ------- | ---------------------- | ------------------------------ |
| Essen              | "Apfel" | none                   | Apfel                          |
| Essen              | "Apfel" | generic Apfel, 3 Stück left | Apfel "3 Stück da" (own pack), once; no second generic row Apfel (S54) |
| Essen              | "Apfel" | the Vorrat cannot be loaded | Apfel (generic), under the line "Den Vorrat konnten wir nicht laden." (S58) |
| Essen              | "Brot"  | Bauernbrot, 320 g left | Bauernbrot, Brot, Toastbrot    |
| Essen, Kombinieren | "Reis"  | none                   | Reis, gekocht; Reis, roh       |
| Vorrat, Beleg      | "Reis"  | none                   | Reis, roh; Reis, gekocht       |
Which generic foods belong to a word, and their order, come from the server
(#967, S7, S24); the page shows them in the server's order and never more
than three.
Order per way in (#967 session, proposal 2026-12-22, user may object):
| Way in                                                         | Generic foods for "Reis"   |
| -------------------------------------------------------------- | -------------------------- |
| Essen                                                          | Reis, gekocht; Reis, roh   |
| Kombinieren                                                    | Reis, gekocht; Reis, roh   |
| Vorrat                                                         | Reis, roh; Reis, gekocht   |
| Beleg                                                          | Reis, roh; Reis, gekocht   |
| the search for a recipe line                                   | Reis, roh; Reis, gekocht   |
| the open line of a meal                                        | Reis, roh; Reis, gekocht   |
| "Produkt wechseln" (a second look for an existing food)        | Reis, roh; Reis, gekocht   |
| a scanned or typed barcode                                     | no generic foods           |
Note on the row "the search for a recipe line": how the recipe search shows
these generic foods and what a tap does stands in K44.
"Keine passenden Produkte gefunden." shows only when nothing at all was
found: no own pack, no generic food, no product (S52, proposal 2026-12-22,
user may object; GF13).
| Typed   | Found                                   | "Keine passenden Produkte gefunden." |
| ------- | --------------------------------------- | ------------------------------------ |
| "Apfel" | generic Apfel; no own pack, no brand    | no; Apfel shows                      |
| "Xyzq"  | nothing                                 | yes (K5)                             |
Must not: a label "Meine Packung" or any other heading over the card (the
mocks show none; "Meine Packung" was the user's answer about the order).

### K15 – An own pack is named by its brand only when its name is the typed word
Source: S6; S20; mock 940 C-Hafer, C-Brot; proposal 2026-12-22 (criteria)
for the matching and for several packs of one food.
| Typed          | In the Vorrat                                  | Own pack row shows |
| -------------- | ---------------------------------------------- | ------------------ |
| "Haferflocken" | "Haferflocken", brand Crownfield, 450 g left   | "Crownfield"       |
| "Brot"         | "Bauernbrot", 320 g left                       | "Bauernbrot"       |
| "brot"         | "Brot", no brand, 1 pack left                  | "Brot"             |
The name counts as the typed word when both are equal apart from case.
A Vorrat food is an own pack for a search when its name or brand contains
every typed word, apart from case. Several packs of the same food make one
row with the stock of all of them together (K16).
The own pack row shows its stock text at the right (K16), not "je 100 g".
Several different own packs that fit (S20): the one whose name is the typed
word stands first; none is hidden.
| Typed  | In the Vorrat, with something left                  | Own pack rows, in order         |
| ------ | --------------------------------------------------- | ------------------------------- |
| "Brot" | "Bauernbrot" (added first), then "Brot", brand Harry | "Harry", then "Bauernbrot"     |
| "Brot" | "Bauernbrot", "Toastbrot"                           | both, in the order of the search |

### K16 – The stock text says what is left in the Vorrat, however the food got there
Source: mock 940 "C · Start", C-Hafer, C-Brot, V1 ("450 g da", "600 ml da");
befund 2026-12-22 point 6 (what lies in the Vorrat is not marked); proposal
2026-12-22 (criteria) for the flows no source names.
A food that lies in the Vorrat with something left shows "<amount> da" in
the accent colour, in "Zuletzt" and as own pack. The amount is what the
Vorrat page shows as left for that food, all packs together, in the unit
the Vorrat holds it in. A food with nothing left shows no stock text and is
no own pack (K15).
| How "Skyr" came into the Vorrat, and what happened since                      | Stock text   | Own pack on top |
| ------------------------------------------------------------------------------ | ------------ | --------------- |
| a receipt scan, pack of 500 g, untouched                                       | "500 g da"   | yes             |
| "In den Vorrat" from this search, one pack of 500 g                            | "500 g da"   | yes             |
| collected here, 2 packs of 500 g, saved with "In den Vorrat" (K37)             | "1000 g da"  | yes             |
| barcode scan, put into the Vorrat                                              | "500 g da"   | yes             |
| 150 g eaten from a new pack of 500 g, rest question answered "Ja"              | "350 g da"   | yes             |
| picked in the search, eaten straight into the diary, no rest kept              | none         | no              |
| "Mit KI schätzen", eaten at once                                               | none         | no              |
| combined in "Kombinieren" and eaten at once                                    | none         | no              |
| "Egal, irgendeins" in a recipe line, used up by the cooking                    | none         | no              |
| a pack of 500 g, then 200 g eaten from the Vorrat                              | "300 g da"   | yes             |
| a pack eaten up completely                                                     | none         | no              |
| two packs of 500 g, one half eaten                                             | "750 g da"   | yes (one row)   |
| added by another member of my household                                        | "500 g da"   | yes             |
| sorted out ("aussortiert") or deleted                                          | none         | no              |
| a new pack picked for a recipe line in the Kochmodus, 100 g left after cooking | "100 g da"   | yes             |
| 6 apples counted in pieces                                                     | "6 Stück da" | yes             |
| a drink, 600 ml left                                                           | "600 ml da"  | yes             |
| a meal cooked in the Kochmodus ("Gulasch", in the Vorrat)                      | none         | no              |
Note on the last row: a cooked meal is not a pack; this page lists foods
(proposal 2026-12-22 (criteria), user may object).

### K17 – A hit row shows kcal, F, KH, E and its size
Source: mock 940 C-Hafer, C-Apfel, C-Brot, C-Reis, M1, M3; U11 (direction C);
#350 (2026-12-11) for the order; Look rules for the colours; #967 plan
(proposal part) for what a generic food never shows; S14 for identical rows.
| Kind of row  | Name shown                                                    | Right of the second line                               | Picture             |
| ------------ | ------------------------------------------------------------- | ------------------------------------------------------ | ------------------- |
| own pack     | as K15                                                        | stock text, e.g. "320 g da"                            | as below            |
| generic food | as below (S23)                                                | the first generic food: "je 100 g" (or "je 100 ml", basis as K12, S28); further ones: nothing | as below |
| brand hit    | see below                                                     | the package size, "1 kg"; for a drink "0,2 l · je 100 ml" | as below         |
Picture (U13, user 2026-12-23 at the phone test: "wieso sind die bilder der
produkte weg?"; S67 and S69, session proposals, user may object; icon
criteria `lib/core/widgets/CRITERIA.md` G4, G12, G13): every row has a
picture at the left, the same size in all rows: an own pack, a "Zuletzt"
row and a brand hit show the product photo; without a photo, the icon the
household already knows for the product name (my own choice first, G12);
without one, the first letter of the title the row shows. A generic food
has no photo (see below), so it shows its icon, else the letter. Never an
old symbol. The names of hits never go to the icon server.
Superseded: "brand rows without a picture" of design C and of S67 (U13
replaces them).
| Row                                   | Has                                    | Picture            |
| ------------------------------------- | -------------------------------------- | ------------------ |
| own pack "Skyr"                       | a photo                                | the photo          |
| "Zuletzt" "Apfel"                     | no photo, a known icon, my own choice another icon | my own choice |
| generic "Reis, roh"                   | a known icon                           | that icon          |
| own pack "Pandanblatt"                | no photo, no known icon                | the letter "P"     |
| brand hit "Birne", Babylove (typed "Birne") | a photo                          | the photo          |
| brand hit "Birne", Dole (typed "Birne", row shows "Dole") | no photo; the icon for "Birne" known | the pear icon |
| brand hit "Birne", Dole (typed "Birne", row shows "Dole") | no photo; no icon known for "Birne" | the letter "D" |
Every row shows the kcal at the top right and "F", "KH", "E" with their
values below the name, in this order. The numbers carry the fixed macro
colours; the letters "F", "KH", "E" do not.
Name of a generic food (S23): its addition stands in the name only when two
generic foods in the same answer have the same name.
| Generic foods in the answer (name, addition)                      | Rows show                                         |
| ----------------------------------------------------------------- | ------------------------------------------------- |
| Apfel, "roh" (alone)                                              | "Apfel"                                           |
| Brot, "Mischbrot"; Toastbrot                                      | "Brot"; "Toastbrot"                               |
| Reis, "gekocht"; Reis, "roh"                                      | "Reis, gekocht"; "Reis, roh"                      |
| Milch, "3,5 % Fett"; Milch, "fettarm, 1,5 % Fett"                 | "Milch, 3,5 % Fett"; "Milch, fettarm, 1,5 % Fett" |
The bar (K24) and the lists (K26, K34) show a generic food by the name the
row showed. A brand hit or an own pack they show by its product name, with
the brand in small below it in the lists (S29, proposal 2026-12-22, user may
object; mock V2): the row "Vergro" for "Apfel" gives the bar "Apfel, 90 g"
and the list "Apfel" with "Vergro" below.
Name of a brand hit (mock 940 C-Hafer, C-Apfel: "Unten steht nur noch die
Marke, weil dort alle Treffer gleich heißen"; for the other rows proposal
2026-12-22 (criteria), following S6):
| Typed          | Brand hit: name, brand          | Row shows               |
| -------------- | ------------------------------- | ----------------------- |
| "Apfel"        | "Apfel", Vergro                 | "Vergro"                |
| "Apfel"        | "Apfel", no brand               | "Ohne Marke"            |
| "Brot"         | "Toastbrot", Golden Toast       | "Toastbrot Golden Toast" |
| "Brot"         | "Toastbrot", no brand           | "Toastbrot"             |
| "Milch"        | "Gut & Günstig Milch", Gut & Günstig | "Gut & Günstig Milch" (S50) |
| "Milch"        | "Milch", Gut & Günstig          | "Gut & Günstig"         |
The name counts as the typed word when both are equal apart from case. When
it is not, the row shows the product name followed by the brand. A brand
that the product name already holds, apart from case, is not appended again
(S50, proposal 2026-12-22, user may object).
A generic food never shows a brand, a barcode, a photo or a package size.
Must not: the "Nährwerte verifiziert" badge; chips for salt or sugar.
Identical brand hits show once (S14): when two brand hits have the same
name, brand, kcal, F, KH, E and size, only one row stands there.
| Brand hits                                                     | Rows shown |
| -------------------------------------------------------------- | ---------- |
| "Gut & Günstig", 241 kcal, F 2,7, KH 45, E 7,5, 500 g, twice   | 1          |
| the same, but one has 380 g                                    | 2          |
| the same, but one has 229 kcal                                 | 2          |
A brand hit with the same barcode as an own pack on top is not shown again
below (S33, proposal 2026-12-22, user may object; mock 940 C-Hafer shows
Crownfield on top and not among the brands). An own pack without a barcode
hides no brand hit. An own pack that lacks kcal, fat, carbs or protein hides
no brand hit either: both rows show, and only the brand hit has the plus
(S46, proposal 2026-12-22, user may object; K19, S38).
In the same way a generic row gives way to the own pack of the same generic
food with something left (S54, K14): "Apfel" with "3 Stück da" stands once,
as the own pack.
| Own pack on top                                    | Brand hit                                          | Brand hit shown |
| -------------------------------------------------- | -------------------------------------------------- | --------------- |
| "Haferflocken", Crownfield, barcode 4056489123456  | "Haferflocken", Crownfield, barcode 4056489123456  | no              |
| "Haferflocken", Crownfield, barcode 4056489123456  | "Haferflocken", Kölln, barcode 4000540000108       | yes             |
| "Haferflocken", Crownfield, no barcode             | "Haferflocken", Crownfield, barcode 4056489123456  | yes             |
| "Haferflocken", Crownfield, barcode 4056489123456, no fat value | "Haferflocken", Crownfield, barcode 4056489123456, all values known | yes; the own pack has no plus, the brand hit has one |

### K18 – Package sizes look the same everywhere
Source: befund 2026-12-22 point 8 (raw sizes "0380 g", "1pcs", "500g");
mock 940 C-Apfel, C-Brot, C-Reis; proposal 2026-12-22 (criteria).
| Size from the source | Shown    |
| -------------------- | -------- |
| "500g"               | "500 g"  |
| "500 g"              | "500 g"  |
| "0380 g"             | "380 g"  |
| "1000 g"             | "1000 g" |
| "1 kg"               | "1 kg"   |
| "0.2 l"              | "0,2 l"  |
| "1pcs"               | nothing  |
| none                 | nothing  |

### K19 – A missing value shows "–", never 0
Source: mock 940 M3 (row "Instick": "F –", "KH –", "E –"); #350 (2026-12-11:
missing values visible); proposal 2026-12-22 (criteria) for "– kcal".
| The food has   | Row shows    |
| -------------- | ------------ |
| fat 0 g        | "F 0"        |
| no fat value   | "F –"        |
| no kcal value  | "– kcal"     |
Must not: "0" for a value the food does not have.
A row that lacks kcal, fat, carbs or protein has no plus (S38, proposal
2026-12-22, user may object; replaces S13, which named kcal only), so the bar
and the sums (K24, K26) never hold a food with a missing value, and no 0 is
saved for it. A tap on the row still opens the page for that one food
(K29), where I can fill in the value.
| The hit has                        | Plus on the row |
| ---------------------------------- | --------------- |
| kcal, fat, carbs, protein all known | yes            |
| no fat value                       | no              |
| fat 0 g, the rest known            | yes             |
| no kcal value                      | no              |
| no protein value                   | no              |

### K20 – Order of the brand hits
Source: S8 ("stark abweichend" last, "fast gleich" without brand away; no
number); S17 (only when the name is also the typed word); mock 940 M1, C-Apfel, C-Brot for the order of the groups; proposal
2026-12-22 (criteria) for the limit of 30 %, the one the mock generator
used; S34 for the order inside a group and without a generic food, S35 for
the recipe search (both proposal 2026-12-22, user may object).
With a generic food on top, the brand hits stand in this order:
1. hits in the unit of the first generic food (per 100 g when it is per
   100 g, per 100 ml for a drink; basis as K12, S28, S66) with kcal within 30 %
   of it;
2. hits in that unit with kcal more than 30 % away;
3. hits in the other unit, within 30 %;
4. hits in the other unit, more than 30 % away;
5. hits without kcal.
Inside each group, the hits whose product name equals the typed word (apart
from case) stand first, then the others; each of the two in the order of the
search (S34). A hit never changes its group because of its name: the groups
come first, the name only orders inside a group. A hit without a brand is
not shown only when its name is also the typed word (apart from case) and
its kcal is within 30 % of the first generic food (S17).
| Typed   | First generic food | Brand hit                                 | Group       |
| ------- | ------------------ | ----------------------------------------- | ----------- |
| "Apfel" | Apfel, 58 kcal     | Vergro, 52 kcal, per 100 g                | 1           |
| "Apfel" | Apfel, 58 kcal     | Marks & Spencers, 591 kcal, per 100 g     | 2           |
| "Apfel" | Apfel, 58 kcal     | Edeka, 39 kcal, per 100 ml                | 4           |
| "Apfel" | Apfel, 58 kcal     | a juice, 50 kcal, per 100 ml              | 3           |
| "Apfel" | Apfel, 58 kcal     | a hit without kcal                        | 5           |
| "Brot"  | Brot, 207 kcal     | Lieken, 219 kcal                          | 1           |
| "Brot"  | Brot, 207 kcal     | "Brot", no brand, 420 kcal (shown "Ohne Marke") | 2     |
| "Brot"  | Brot, 207 kcal     | "Brot", no brand, 210 kcal                | not shown   |
| "Brot"  | Brot, 207 kcal     | "Brot", no brand, 269 kcal (30 % away)    | not shown   |
| "Brot"  | Brot, 207 kcal     | "Brot", no brand, 270 kcal (more than 30 %) | 2         |
| "Brot"  | Brot, 207 kcal     | "Roggenbrot", no brand, 210 kcal (shown "Roggenbrot", K17) | 1 |
| "Brot"  | Brot, 207 kcal     | "Toastbrot", no brand, 261 kcal (shown "Toastbrot", K17)   | 1 |
| "Brot"  | Brot, 207 kcal     | Lieken, 219 kcal                          | 1           |
| "Brot"  | Brot, 207 kcal     | Lieken, 145 kcal (30 % away)              | 1           |
Without a generic food the same rule holds for the whole list: first the hits
whose product name equals the typed word (apart from case), then the others,
each in the order of the search (S34). Only the name is compared; there is no
word list.
With a generic food (generic "Knoblauch", 97 kcal, per 100 g):
| Brand hits in the order of the search (name, brand, kcal per 100 g)                      | Order shown                                                      |
| ---------------------------------------------------------------------------------------- | ---------------------------------------------------------------- |
| "Garnelen Knoblauch", 95 kcal; "Knoblauch", Lidl, 142 kcal; "Knoblauch", Condy, 108 kcal | Condy "Knoblauch" (group 1), "Garnelen Knoblauch" (group 1), Lidl "Knoblauch" (group 2, 46 % away) |
Without a generic food:
| Typed       | Brand hits in the order of the search (name, brand)                        | Order shown                                                                    |
| ----------- | -------------------------------------------------------------------------- | ------------------------------------------------------------------------------ |
| "Knoblauch" | "White Tiger Garnelen"; "Knoblauch", Lidl                                  | Lidl "Knoblauch", then "White Tiger Garnelen"                                  |
| "Milch"     | "Milch", Weihenstephan; "alpina Milch Schokolade"; "Milch", Gut & Günstig  | Weihenstephan "Milch", Gut & Günstig "Milch", then "alpina Milch Schokolade"   |
| "milch"     | "Haltbare Milch", Gut & Günstig; "Milch", Weihenstephan                    | Weihenstephan "Milch", then "Haltbare Milch"                                   |
The product hits of the recipe search view stand in the same order as here,
with and without a generic food (S35). Only the order holds there; its look
stays.
Must not: a hit far off in kcal (591 kcal for "Apfel") above a fitting one;
for "Knoblauch", "White Tiger Garnelen" above Lidl "Knoblauch" when both
stand in the same group, or in a list without a generic food.

### K21 – Without generic foods the page still works
Source: entscheidungen.md "Grenzen" (without #967 data the page shows pack
and brands); K3–K5; #967 session 2026-12-22 (generic foods and Open Food
Facts hits come in one server answer, so they fail together).
| Generic list on the server | Catalog and Open Food Facts   | Page shows                                                       |
| -------------------------- | ----------------------------- | ---------------------------------------------------------------- |
| no entry for the word      | found brands                  | own packs (if any), "Bestimmte Marke", the brands                || the server fails: no generic foods and no Open Food Facts hits | our own catalog found brands | own packs (if any), the catalog's brands; no error (as K4) |
| the server fails           | our own catalog found nothing | as K3                                                            |
| no entry for the word      | both answered, found nothing  | own packs if any; else "Keine passenden Produkte gefunden." (K5) |
| found "Apfel"              | both answered, found nothing  | own packs, Apfel; no error; no heading "Bestimmte Marke" (S27)   |

### K22 – The plus collects a food, and the search stays open
Source: U1; U11; mock 940 M1, M2, M3, M4.
Given: I search in the way in Essen and typed "Apfel".
When: I tap the plus on the row "Apfel".
Then: Apfel is collected; nothing is saved yet. The field is emptied and
shows "Noch etwas?", the keyboard stays open, and "Zuletzt" shows again. The
plus of every row that shows Apfel (in "Zuletzt" or in a later search) shows
a check mark instead. The bar (K24) appears above the keyboard.
When: I then type "Birne" and tap the plus on "Birne", and tap the plus on
"Banane" in "Zuletzt".
Then: three foods are collected, and each of them shows the check mark.
When: I tap the check mark on "Apfel" (S10).
Then: Apfel is taken out again, with the same result as removing it in the
list (K27): the count and the sum go down, and Apfel shows its plus again.
Source of this part: S10.
In Essen, a brand hit whose barcode lies in the Vorrat with something left is
collected as the own pack (S37, proposal 2026-12-22, user may object; K23,
K30). In the Vorrat way in its plus adds a new pack, as always (K33).

### K23 – How much the plus takes in the diary
Source: U3 ("die kleinste portion vom produkt"); S1; S3 ("Beim Essen fragt
das Plus nie"); S13; S19; #967 plan (portions: Apfel small 90 g, Banane 120 g, Reis
gekocht 160 g); proposal 2026-12-22 (criteria) for which portions count.
"Portions of the food" are the portions the food itself names: the
manufacturer's serving of a product, the portions of a generic food. An
amount I ate before is not a portion of the food.
| Food                                            | Portions of the food | Plus takes |
| ----------------------------------------------- | -------------------- | ---------- |
| Apfel (generic)                                 | 90 g, 125 g, 165 g   | 90 g       |
| Banane (generic)                                | 120 g                | 120 g      |
| Reis, gekocht (generic)                         | 160 g                | 160 g      |
| a product with a serving of 25 g                | 25 g                 | 25 g       |
| a product with servings of 1 g and 30 g         | 1 g, 30 g            | 30 g       |
| a product with a serving of 4 g                 | 4 g                  | 100 g      |
| a product with a serving of 5 g                 | 5 g                  | 5 g        |
| a product without a serving, per 100 g          | none                 | 100 g      |
| a drink without a serving, per 100 ml (K12, S28) | none                | 100 ml     |
| "Milch, 3,5 % Fett" (generic drink, 62 kcal per 100 ml; S41) | 150 ml  | 150 ml (93 kcal) |
| an own pack "Skyr", serving 150 g, 500 g left   | 150 g                | 150 g      |
| an own pack "Skyr", serving 150 g, 100 g left   | 150 g                | 100 g      |
| an own pack, no serving, per 100 g, 60 g left   | none                 | 60 g       |
A generic drink takes its smallest portion like every generic food (S41,
proposal 2026-12-22, user may object); the 100 ml row holds only for a drink
without a portion. A portion under 5 g or 5 ml still does not count.
The plus never asks anything in the diary. For an own pack it takes at most
what is left in the Vorrat (S19).
The one exception (S59, proposal 2026-12-22, user may object): for an own
pack the app cannot weigh (counted in pieces, no piece weight known), the
plus opens the page of that pack, because nobody else knows the amount.
| In Essen, the plus on                                   | Expected                                 |
| ------------------------------------------------------- | ---------------------------------------- |
| own pack "Brötchen", 4 Stück da, no piece weight        | the page of that pack opens; nothing collected yet |
| own pack "Skyr", 500 g da                               | collected at once, as above; no page       |
The amount is kept exactly, not rounded to whole grams (S64, proposal
2026-12-22, user may object; K24, K26, K30): a serving of 37,5 g at
400 kcal per 100 g is collected as 37,5 g, 150 kcal.
A hit that lacks kcal, fat, carbs or protein has no plus; only the tap on
the row works (S38, K19).
A brand hit or a scanned product whose barcode lies in the Vorrat with
something left counts as the own pack (S37, proposal 2026-12-22, user may
object): the plus takes what it takes for the own pack, at most what is left.
With several packs it takes an opened one first.
| In Essen, the plus on                                  | Vorrat holds (same barcode)               | Plus takes                     |
| ------------------------------------------------------ | ----------------------------------------- | ------------------------------ |
| brand hit "Skyr", serving 150 g                        | one pack, 500 g left                      | 150 g, from that pack          |
| brand hit "Skyr", serving 150 g                        | one pack, 100 g left                      | 100 g                          |
| brand hit "Skyr", serving 150 g                        | an opened pack 100 g left, a closed 500 g | 100 g, from the opened pack    |
| brand hit "Skyr", serving 150 g                        | nothing                                   | 150 g, not from the Vorrat     |
| brand hit "Skyr", serving 150 g, all values known      | one pack, 500 g left, without a fat value | 150 g, as a new product, not from the Vorrat (S42) |
A Vorrat pack that lacks kcal, fat, carbs or protein does not count for S37
(S42, proposal 2026-12-22, user may object): the hit is collected as a new
product.

### K24 – The bar counts, names the last food, and sums up
Source: U1; U2; U4; mock 940 M2, M4, M5, V1; proposal 2026-12-22
(criteria) for the sum and for packs in the Vorrat.
The bar shows, from left to right: the number of collected foods in a
circle, the food collected last with its amount, below it the kcal (in the
Vorrat: the amount), and the button. The food is named as K17 says for bar
and lists (S29): a brand hit by its product name ("Apfel, 90 g" for the row
"Vergro"), a generic food by the row's name ("Reis, gekocht, 160 g").
| Way in | Collected                              | Count | Line 1                 | Line 2              | Button          |
| ------ | -------------------------------------- | ----- | ---------------------- | ------------------- | --------------- |
| Essen  | Apfel 90 g                             | 1     | "Apfel, 90 g"          | "52 kcal"           | "Ins Tagebuch"  |
| Essen  | Apfel 90 g, then Reis, gekocht 160 g   | 2     | "Reis, gekocht, 160 g" | "zusammen 239 kcal" | "Ins Tagebuch"  |
| Essen  | a drink, 100 ml, 45 kcal per 100 ml    | 1     | "<name>, 100 ml"       | "45 kcal"           | "Ins Tagebuch"  |
| Vorrat | Apfel, 1 piece                         | 1     | "Apfel"                | "1 Stück, 125 g"    | "In den Vorrat" |
| Vorrat | Apfel, then a pack "Skyr" of 500 g     | 2     | "Skyr"                 | "1 Packung, 500 g"  | "In den Vorrat" |
The plus only takes foods with kcal (S13, S38); a food from its own page, an
AI estimate or an own entry may lack them (K26). The bar and the button in
the list then show the sum of the foods that have kcal, and no kcal when
none has.
The kcal sum is taken from the exact values and rounded once (52.2 + 187.2
= 239.4, shown "239").
When I change an amount in the list, the bar shows the new amount and sum.
When I remove the food collected last, the bar shows the one collected
before it. The bar stays above the keyboard while I type.
With large text and the keyboard open the bar is one line (S72, session
proposal 2026-12-23, user may object): the count, the arrow to the list and
the button; no name and no kcal, they stand in the list. So on a 360 x 640 dp
screen at text size 2.0 at least one hit row stays visible.
| Text size | Keyboard | Bar                                        |
| --------- | -------- | ------------------------------------------ |
| 1.0       | open     | as above: count, name and amount, kcal, button |
| 2.0       | closed   | as above                                   |
| 2.0       | open     | one line: count, arrow to the list, button |
The bar always names the food taken last, also when it was already in the
collection; its place in the list stays (S62, proposal 2026-12-22, user may
object). This holds for the plus, the scan and a row tap; an AI estimate or
an own product always joins as a new food (S76, K13): two estimates
"Gemischter Salat" give count 2.
| Collected, in this order | Then I take again          | Line 1               | Order in the list    |
| ------------------------ | -------------------------- | -------------------- | -------------------- |
| Apfel 90 g, Reis, gekocht 160 g | Apfel, 150 g on its page (K29) | "Apfel, 150 g"  | Apfel, Reis, gekocht |
Exact amounts (S64, K23): a serving of 37,5 g at 400 kcal per 100 g shows
"150 kcal" in the bar, the same kcal the diary gets.

### K25 – A tap on the count or the name opens the list
Source: U4; mock 940 M5, M6, V1, V2.
Given: at least one food is collected.
When: I tap the left part of the bar (count, name, amount).
Then: the list opens (K26 for the diary, K34 for the Vorrat).

### K26 – The list in the diary: amounts, macros, sum
Source: U4; mock 940 M6; #523 (meal changeable at the top right); S21; U15
and S71 for the table "Nährwerte"; proposal 2026-12-22 (criteria) for the
tap on day and meal.
The list shows:
- at the top a back arrow (label "Zurück zur Suche") and at the right the
  day and meal the foods will go to, e.g. "Heute · Frühstück"; a tap on it
  lets me change day and meal;
- one row per collected food, in the order I collected them: picture, name
  (as K17, S29: product name, the brand in small below it, e.g. "Apfel" with
  "Vergro"; a generic food by the row's name), "F", "KH", "E" for this amount, the amount in g (or ml) with its kcal
  below ("52 kcal"), and an "x" to remove it;
- a row "Noch etwas" with a plus, which goes back to the search;
- below it the app's table "Nährwerte", the same table as on the page of a
  meal, with the sum of all collected foods at the amounts set in the list:
  a column "gesamt <sum of the amounts>" and a column "je 100 g" (U15, user
  2026-12-23 at the phone test: "bei der zusammenfassung ruhig die
  nährwerttabelle einblenden aus der app mit den artikeln auf der liste").
  A value that a food lacks shows as on the page of a meal: "–" for kcal,
  F, KH or E, "mind." for the other values (S71, session proposal, user may
  object). A food without kcal, F, KH or E can only come from the page of a
  single food (K29), an AI estimate or an own entry (K13), never from the
  plus (S38);
- fixed at the bottom the button "Ins Tagebuch" with the kcal of all foods,
  e.g. "Ins Tagebuch 239 kcal".
There is no row "Zusammen" with F, KH, E any more (S71; superseded: the
"Zusammen" row of mock M6).
| Collected                            | I change            | Table "Nährwerte"                       |
| ------------------------------------ | ------------------- | --------------------------------------- |
| Apfel 100 g, Reis, gekocht 150 g     | nothing             | "gesamt 250 g", values of both together |
| Apfel 100 g, Reis, gekocht 150 g     | Apfel to 200 g      | "gesamt 350 g", values change with it   |
| I change                     | Row shows             | The button                |
| ---------------------------- | --------------------- | ------------------------- |
| Apfel from 90 g to 180 g (with Reis, gekocht 160 g) | "180 g", "104 kcal" | "Ins Tagebuch 292 kcal" (was 239) |
| Reis, gekocht from 160 g to empty | the empty amount | "Ins Tagebuch" cannot be tapped (K30) |
| own pack "Skyr" (100 g left) from 100 g to 150 g | "150 g" and "Nur noch 100 g da" | "Ins Tagebuch" cannot be tapped until I lower it to 100 g or less (S21) |
The back arrow and the phone's back go back to the search with the
collection as it is.
An amount typed with a decimal stays exact (S64, proposal 2026-12-22, user
may object): typing "12,5" gives 12,5 g, not 13 g, in the list and in the
diary (K30).

### K27 – Removing in the list
Source: mock 940 M6, V2 ("x", labels "Apfel entfernen"); proposal 2026-12-22
(criteria) for removing the last one.
When: I tap "x" on Apfel.
Then: Apfel leaves the list, the sums and the count go down, and Apfel shows
its plus again in the search.
When: I remove the only collected food.
Then: the list closes, the search shows without the bar, and the hint is the
way in's hint again (K9).

### K28 – Which ways in have the plus
Source: U11; U5; S5; S13; S15; mock 940 "Einstiege".
| Way in      | Plus on the rows                         |
| ----------- | ---------------------------------------- |
| Essen       | yes                                      |
| Vorrat      | yes                                      |
| Beleg       | no, the cook looks for exactly one food  |
| Rezept      | no, the cook looks for exactly one food  |
| Kombinieren | no, for now (S15)                        |
In every way in, a hit that lacks kcal, fat, carbs or protein has no plus
(S38, K19).

### K29 – A tap on a row opens the page for that one food
Source: S9; U12; S11; S12.
Given: the way in Essen or Vorrat.
When: I tap a row outside its plus.
Then: the page for that one food opens.
In Rezept, #940 does not change what a row tap does; in Beleg and
Kombinieren it does not change it for brand hits.
This criterion fixes nothing about that page; another session redesigns it
(U12).
A generic food that lies in the Vorrat and stands on top as an own pack while
I type is taken as the generic row is (S47, proposal 2026-12-22, user may
object; reason inventory GF6): without the product editor, and it stays a
generic food. The same holds for that food in "Zuletzt".
| Way in              | Tap on the own pack row "Apfel" (a generic food in the Vorrat) |
| ------------------- | -------------------------------------------------------------- |
| Beleg               | the line gets Apfel as the generic row would give it; no product editor |
| "Produkt wechseln"  | Apfel is taken as the generic row would take it; no product editor |
| Vorrat              | starts with 1 piece (for a food without pieces, such as Mehl: the question for the amount, K36); no product editor |
| Kombinieren         | Apfel joins as the generic row would give it; no product editor (S53, proposal 2026-12-22, user may object) |
| Essen               | eaten from the Vorrat, as today                                 |
Must not: the product editor opening for it, or the food losing its generic
kind (inventory GF6).
In the way in Vorrat, the page of a generic food counted in pieces (S51,
proposal 2026-12-22, user may object):
| Generic "Apfel" (58 kcal per 100 g, piece 125 g) | Page shows                                   |
| ------------------------------------------------ | -------------------------------------------- |
| the size line                                    | "Stück: 125 g"                               |
| the counter                                      | named "Stück"                                |
| the counter at 3                                 | the button "In Vorrat (3 Stück)"             |
| the right column of the values                   | for one piece: 73 kcal                       |
| tap "In Vorrat (3 Stück)"                        | the Vorrat holds Apfel once, 3 Stück         |
Foods with packages keep their page as it is.
Must not: 3 counted pieces saved as 3 packages.
While something is collected (S12): the page for that one food opens; the
amount I choose there joins the collection, and then the search shows again
with the bar. If that food is already collected, its amount changes to the
one I chose (not for an AI estimate or an own product, which always join as
new, S76, K13). Leaving that page without choosing changes nothing in the
collection.
| Collected before          | Row tapped, amount chosen | Collected after                         |
| ------------------------- | ------------------------- | --------------------------------------- |
| Apfel 90 g                | Reis, gekocht, 200 g      | Apfel 90 g, Reis, gekocht 200 g (count 2) |
| Apfel 90 g                | Apfel, 150 g              | Apfel 150 g (count 1)                   |
Day and meal chosen on the page of a food apply to everything collected
(S61, proposal 2026-12-22, user may object).
| Collected before, for "Heute · Frühstück" | On the page of Reis, gekocht I choose | Everything goes to   |
| ----------------------------------------- | ------------------------------------- | -------------------- |
| Apfel 90 g                                | "Heute · Mittagessen", 200 g          | "Heute · Mittagessen": Apfel 90 g and Reis, gekocht 200 g |
| Apfel 90 g, in the list changed to "Gestern · Abendessen" | "Mit KI schätzen", the estimate confirmed unchanged | "Gestern · Abendessen": Apfel and the estimate (S73, K13) |
An AI estimate or an own entry starts with the day and meal of the
collection, not those of the way in (S73, a fault fixed after the review of
round 2).
In Essen, a tap on a "Zuletzt" row whose food has something left in the
Vorrat opens the own pack and takes the amount off the Vorrat, for every food,
not only generic ones, as the plus there already does (S55, proposal
2026-12-22, user may object).
| "Zuletzt" row          | Amount chosen on its page | After saving               |
| ---------------------- | ------------------------- | -------------------------- |
| Magerquark, "250 g da" | 100 g                     | diary: Magerquark 100 g; Vorrat: "150 g da" |
A count chosen on the food's page stays on the entry (S64, proposal
2026-12-22, user may object): 2 Stück chosen there gives a diary entry that
keeps "2 Stück".
In Essen, a tap on the row of a brand hit whose barcode lies in the Vorrat
with something left opens the own pack's page; the amount chosen there joins
as the own pack and is taken off the Vorrat when saving (S39, as S37;
proposal 2026-12-22, user may object). A Vorrat pack with a missing value
does not count (S42).
| Collected before | Row tapped, amount chosen                               | Collected after              | After "Ins Tagebuch"                      |
| ---------------- | ------------------------------------------------------- | ---------------------------- | ----------------------------------------- |
| Apfel 90 g       | brand hit "Skyr", its barcode in the Vorrat with 500 g left; 150 g | Apfel 90 g, own pack Skyr 150 g (count 2) | Vorrat: "350 g da"; one Skyr in the Vorrat, no second Skyr |
Scan while something is collected (S11): the scanned product joins the
collection with the amount the plus would take (K23 in Essen, K33 and K36
in the Vorrat), and the search stays. In Essen, a scanned product whose
barcode lies in the Vorrat with something left joins as the own pack (S37,
K23); in the Vorrat way in it joins as a new pack, as the plus does (K33).
Phone only: the scan itself needs the camera; a test can start after it.

### K30 – "Ins Tagebuch" saves everything collected at once
Source: U2 ("Ins Tagebuch trägt direkt ein"); S19; S21; S25; mock 940 M2, M5, M6; proposal
2026-12-22 (criteria) for closing, an empty amount and a later day.
Given: in the way in Essen I collected Apfel 90 g and Reis, gekocht 160 g.
When: I tap "Ins Tagebuch" in the bar or in the list.
Then: both foods stand in the diary on the chosen day and meal, with these
amounts, and the search closes back to where I came from. A brand hit's
entry carries its product name, as today ("Apfel", not "Vergro"; S29).
With one collected food, the plus and "Ins Tagebuch" are all it takes.
While an amount in the list is empty or 0, "Ins Tagebuch" cannot be tapped.
Before "Ins Tagebuch", nothing collected is in the diary.
A collected own pack is taken off the Vorrat when saving, as when eating
from the Vorrat today (S19).
| Collected                                   | After "Ins Tagebuch"                       |
| ------------------------------------------- | ------------------------------------------ |
| own pack "Skyr", 500 g left, 150 g          | diary: Skyr 150 g; Vorrat: "350 g da"      |
| own pack "Skyr", 100 g left, 100 g (K23)    | diary: Skyr 100 g; Vorrat: nothing left    |
| Apfel (generic, not in the Vorrat), 90 g    | diary: Apfel 90 g; Vorrat unchanged        |
| own pack "Skyr", 100 g left, raised to 150 g in the list (K26) | nothing saved: "Ins Tagebuch" cannot be tapped (S21) |
| brand hit "Skyr", its barcode in the Vorrat, 500 g left, 150 g (S37) | diary: Skyr 150 g; Vorrat: "350 g da"; no question |
| scanned "Skyr", its barcode in the Vorrat as an opened pack 100 g left and a closed 500 g, 100 g (S37) | diary: Skyr 100 g; the opened pack is used up, the closed one stays: "500 g da" |
| brand hit "Skyr", its barcode not in the Vorrat, 150 g | diary: Skyr 150 g; Vorrat unchanged |
| a product, serving 37,5 g, 400 kcal per 100 g, 37,5 g (S64) | diary: 37,5 g, 150 kcal; the bar showed "150 kcal" |
| a food with 12,5 typed in the list (S64)   | diary: 12,5 g, not 13 g                    |
| a food with 2 Stück chosen on its page (S64) | the diary entry keeps "2 Stück"          |
The diary gets the exact amount, not rounded to whole grams; bar and diary
show the same kcal (S64, proposal 2026-12-22, user may object).
A brand hit or scanned product counts as the own pack when its barcode lies
in the Vorrat with something left (S37, proposal 2026-12-22, user may
object). In the Vorrat way in the plus still adds a new pack (K33). A Vorrat
pack that lacks kcal, fat, carbs or protein does not count (S42): the hit is
saved as a new product and the Vorrat stays unchanged.
After "Ins Tagebuch" with a collection, no question follows: neither "Rest
in den Vorrat?" nor "Vorrat ist bald leer, auf Einkaufsliste setzen?" (S25).
A single food opened by a tap on its row while nothing is collected, and
entered on its page, still gets them as today (inventory K1–K5, K48). A row
tap while collecting only joins the collection (K29), so no question comes
there either.
| How I enter                                                                   | Question afterwards |
| ----------------------------------------------------------------------------- | ------------------- |
| collected: "Skyr", new, not in the Vorrat, pack of 500 g, 150 g; "Ins Tagebuch" | none (no rest question) |
| collected: own pack "Skyr", 500 g pack, 150 g left, 100 g (falls below "Fast leer", inventory K4); "Ins Tagebuch" | none (no shopping list question) |
| nothing collected: tap on the row "Skyr", new, pack of 500 g, 150 g entered on its page | the rest question, as today |
Note: this narrows inventory K1–K2 (the "bald leer" question after eating
from the Vorrat) and the rest question for collected foods only; for a
single food they hold unchanged.

### K31 – Leaving with something collected asks first
Source: S4; the confirm dialog `lib/core/widgets/CRITERIA.md` C6–C11 (like
the section "Rückfrage vor Datenverlust" above); proposal 2026-12-22 (coordinator), user may object,
for title, sentences and buttons.
Given: at least one food is collected.
When: I tap the back arrow of the search, or the phone's back.
Then: the confirm dialog opens with the title "Gesammeltes verwerfen?", the
deed button "Verwerfen" and the safe button "Weiter bearbeiten".
| Way in | Collected | Sentence                                                |
| ------ | --------- | ------------------------------------------------------- |
| Essen  | 3 foods   | "Wir tragen die 3 Lebensmittel nicht ein."              |
| Essen  | 1 food    | "Wir tragen das Lebensmittel nicht ein."                |
| Vorrat | 3 foods   | "Wir legen die 3 Lebensmittel nicht in den Vorrat."     |
| Vorrat | 1 food    | "Wir legen das Lebensmittel nicht in den Vorrat."       |
| What I do on the question                   | Expected                                                     |
| ------------------------------------------- | ------------------------------------------------------------ |
| tap "Verwerfen"                             | the search closes; nothing is saved                          |
| tap "Weiter bearbeiten", the scrim, or back | the search stays open with everything still collected       |
Must not: the collection disappears without the question; an X on the
question; a button "OK", "Ja" or "Abbrechen".
While "Ins Tagebuch" or "In den Vorrat" is saving, the back arrow and the
phone's back do nothing (S63, proposal 2026-12-22, user may object). Saving
waits only for the app's own storage, never for the server (as K32 without a
network).

### K32 – Saving fails: nothing is lost, nothing is doubled
Source: Errors rule; proposal 2026-12-22 (criteria).
Given: I collected three foods and tap "Ins Tagebuch" (or "In den Vorrat").
When: saving fails.
Then: a message shows, the search stays open, and the foods that were not
saved stay collected with their amounts. Foods that were saved leave the
collection. Tapping the button again saves only the rest.
Must not: the same food twice in the diary or the Vorrat after a retry; a
failure that looks like a success; raw error text.
Without a network (S36, proposal 2026-12-22, user may object): "Ins
Tagebuch" and "In den Vorrat" enter everything collected, not only the first
food, and the search closes as it does today for a single food. A write that
still waits for the network does not hold up the next one.
| No network, collected                       | Tap             | Expected                                         |
| ------------------------------------------- | --------------- | ------------------------------------------------ |
| Apfel 90 g, Reis, gekocht 160 g, Skyr 150 g | "Ins Tagebuch"  | all three stand in the diary; the search closes  |
| 2 packs Skyr 500 g, Haferflocken 500 g      | "In den Vorrat" | both stand in the Vorrat; the search closes      |
| Apfel 90 g (one food)                       | "Ins Tagebuch"  | Apfel stands in the diary; the search closes     |
Note: no network alone is not a failure in the sense above; the entries stand
in the app at once and reach the server when the network is back.
Must not: only the first collected food entered; the search left open with
no word.

### K33 – In the Vorrat the plus takes the whole pack or one piece
Source: U5; U6; U7; S2; S22; U8; S3; mock 940 V1, V2, V3; #967 plan (proposal
part: a missing package size blocks until a weight is entered, #436) for a
product without size.
| Food (way in Vorrat)                           | Plus takes                         |
| ---------------------------------------------- | ---------------------------------- |
| "Skyr", pack of 500 g                          | 1 Packung, 500 g                   |
| an own pack "Skyr", 200 g left, pack of 500 g  | 1 Packung, 500 g (a new full pack) |
| Apfel (generic, medium piece 125 g)            | 1 Stück, 125 g                     |
| Banane (generic, one piece size 120 g)         | 1 Stück, 120 g                     |
| Birne (generic, pieces 145 g and 205 g, no medium) | 1 Stück, 145 g                 |
| Brot (generic, portion "1 Scheibe", the data gives no piece) | asks first (K36)     |
| Reis, gekocht (generic, portion 160 g, no piece) | asks first (K36)                 |
| Mehl (generic, no piece)                       | asks first (K36)                   |
| Reis, roh (generic, no piece)                  | asks first (K36)                   |
| a product without a package size              | asks first (K36)                   |
| an own pack "Apfel" (a generic food in the Vorrat, 3 Stück left) | 1 Stück, 125 g, like the generic row (S53) |
| an own pack "Mehl" (a generic food in the Vorrat, no piece)      | asks first (K36), like the generic row (S53) |
An own pack that is a generic food takes what the generic row takes, not a
new full pack (S53, proposal 2026-12-22, user may object).
A branded food counted in pieces takes the whole pack (U6; S60 restores it):
only a generic food takes 1 piece.
| Food (way in Vorrat)                           | Plus takes                         |
| ---------------------------------------------- | ---------------------------------- |
| "Eier", brand hit, pack of 10 Stück            | 1 Packung, 10 Stück                |
Must not: 1 Stück for a branded food counted in pieces.
The piece weight is the medium size of the food when it has one (Apfel
125 g, not the small 90 g), else its smallest countable size (Birne 145 g)
(S22). Whether a generic food is counted in pieces, and its piece
sizes, come from the #967 data. A new full pack for an own pack (row 2) is
proposal 2026-12-22 (criteria), following U6.

### K34 – The list in the Vorrat: count and unit
Source: U6; U7; S2; mock 940 V2, V4, V5; proposal 2026-12-22 (criteria)
for the sheet of a pack; the input sheet `lib/core/widgets/CRITERIA.md` I1
for the sheet of a pack (session decision 2026-12-22, user may object: all
amount sheets look alike).
The list shows one row per collected food: picture, name (the product name,
or a generic food's row name; S29), the brand below when it has one
("Milbona"), the amount at the right, an "x" to remove it
(K27), the row "Noch etwas", and at the bottom the button "In den Vorrat"
(without kcal). The Vorrat list has no table "Nährwerte" (S71, session
proposal 2026-12-23, user may object; K26).
| Collected                    | Amount shown                 |
| ---------------------------- | ---------------------------- |
| Apfel, 6 pieces              | "6 Stück", "je 125 g"        |
| Skyr, 1 pack of 500 g        | "1 Packung", "500 g"         |
| Magerquark, 2 packs of 250 g | "2 Packungen", "je 250 g"    |
| Reis, roh, 1000 g            | "1000 g"                     |
A tap on the amount opens a sheet to change it; "Übernehmen" takes the new
amount. For a pack the sheet changes the number of packs, without a switch;
it is an input sheet (I1): the field with the number and "Übernehmen"
beside it, the sheet on top of the keyboard.

### K35 – Loose food: pieces and grams can be switched
Source: U7 ("beides wechselbar"); S2; S18; mock 940 V4, V5; proposal
2026-12-22 (criteria) for rounding and an empty amount; the input sheet
`lib/core/widgets/CRITERIA.md` I1 for where field and main button stand.
Where the mocks V4, V5 differ from I1 (they show "Übernehmen" full width
below the switch), I1 wins: session decision 2026-12-22, user may object.
The sheet is an input sheet (I1): the field with the amount and the main
button "Übernehmen" beside it, the sheet on top of the keyboard; the
switch stays in the sheet.
Given: Apfel is collected for the Vorrat (medium piece 125 g).
When: I tap its amount in the list.
Then: a sheet shows "Apfel", the amount, a switch "Stück" | "Gramm", and
"Übernehmen". It starts in the unit the row has.
| Entered       | Below the name   | After switching    |
| ------------- | ---------------- | ------------------ |
| 6 Stück       | "zusammen 750 g" | 750 g              |
| 1 Stück       | "zusammen 125 g" | 125 g              |
| 750 g         | "etwa 6 Stück"   | 6 Stück            |
| 800 g         | "etwa 6 Stück"   | 6 Stück            |
| 60 g          | "etwa 1 Stück"   | 1 Stück            |
| 800 g, switched to Stück (6), nothing changed, back to Gramm | "etwa 6 Stück" | 800 g |
| 800 g, switched to Stück, changed to 7, back to Gramm | "zusammen 875 g" | 875 g |
Pieces round to the nearest whole number, at least 1.
While the amount is empty or 0, "Übernehmen" cannot be tapped.
"Übernehmen" in "Gramm" makes the row show the grams ("750 g").

### K36 – The plus asks for the amount of a food without pack or piece
Source: U8 ("Ja, nachfragen"); S3; mock 940 V3; proposal 2026-12-22
(criteria) for drinks; the input sheet `lib/core/widgets/CRITERIA.md` I1
for where field and main button stand. Where the mock V3 differs from I1
(it shows "Dazunehmen" full width below the choices), I1 wins: session
decision 2026-12-22, user may object.
The sheet is an input sheet (I1): the field and the main button
"Dazunehmen" beside it, the sheet on top of the keyboard; the choices
"500 g" and "1 kg" stay in the sheet.
Given: I am in the way in Vorrat and typed "Mehl".
When: I tap the plus on the generic food Mehl.
Then: a sheet asks "Wie viel Mehl?" with a number field in g, the choices
"500 g" and "1 kg", and the button "Dazunehmen". "Dazunehmen" cannot be
tapped while the field is empty or 0.
| I do                    | Collected     |
| ----------------------- | ------------- |
| tap "1 kg", "Dazunehmen" | Mehl, 1000 g |
| type 750, "Dazunehmen"  | Mehl, 750 g   |
| close the sheet         | nothing       |
For a food per 100 ml the field is in ml and the choices are "500 ml" and
"1 l".
The question names the food as its row shows it (S40, proposal 2026-12-22,
user may object): "Wie viel Reis, gekocht?", "Wie viel Brot?". For a brand
hit the question still names the product name, not the brand: the row
"Aurora" for the product "Weizenmehl" asks "Wie viel Weizenmehl?" (S29).
In the way in Essen the plus never asks (K23).

### K37 – "In den Vorrat" puts everything collected into the Vorrat
Source: U5; U6; U7; mock 940 V1, V2.
Given: I collected Apfel 6 Stück at 125 g, Magerquark 2 Packungen of 250 g,
and Mehl 1000 g.
When: I tap "In den Vorrat" in the bar or the list.
Then: the Vorrat holds 6 apples counted in pieces of 125 g, two packs of
Magerquark of 250 g, and 1000 g Mehl, and the search closes back to where I
came from. Their stock text shows in the search afterwards (K16).
| Apfel collected as | Vorrat holds          |
| ------------------ | --------------------- |
| 6 Stück            | 6 Stück, each 125 g   |
| 750 g (Gramm)      | 750 g                 |
K31 and K32 hold here the same way.

### K38 (Look) – Text size 2.0 on a 360 dp screen
Source: befund 2026-12-22 point 9; mock 940 C-Gross; Look rules; the user's
"show names in full" decisions in the diary and inventory look criteria
(2026-12-17 to 2026-12-19); proposal 2026-12-22 (criteria) for the bar.
At text size 1.0 and 2.0, on phones 360 and 411 dp wide, in light and dark:
- the start, a typed search, the bar, both lists and the sheets show no
  overflow;
- names, kcal, the macro values, the stock text and sizes show in full; a
  long name wraps to more lines, and the values may move below it (mock
  C-Gross);
- in the bar the count, the amount and the button stay whole; a long name
  wraps instead of ending in "…"; with the keyboard open at text size 2.0
  the bar is one line (K24, S72);
- the plus stays beside its row and is never pushed off the screen;
- the search field and the scan button stay visible and usable.
Phone only: whether a large-text row still reads well.

### K39 (Look) – Light and dark
Source: mock 940 C-Hell (light) and C-Hafer (dark); Look rules.
Every screen of this section works in light and dark mode. The macro numbers
keep their fixed colours in both, and the stock text keeps the accent
colour.
Phone only: contrast and how it looks.

### K40 (Look) – Tap targets and screen reader labels
Source: Look rules (48 by 48, labels on icon buttons); mock 940 labels in
M2, M5, M6, V1, V2, V3, C-Brot.
Every plus, check mark, "x", amount, the left part of the bar, the bar's
button, the back arrows and the scan button have a tap area of at least 48
by 48.
| Element                           | Screen reader label          |
| --------------------------------- | ---------------------------- |
| plus on "Apfel"                   | "Apfel dazunehmen"           |
| check mark on collected "Apfel"   | "Apfel ist dabei"            |
| left part of the bar, 3 collected | "Liste öffnen, 3 gesammelt"  |
| amount in the diary list          | "Menge Apfel ändern"         |
| amount in the Vorrat list         | "Anzahl Apfel ändern"        |
| "x" in the list                   | "Apfel entfernen"            |
In the lists the labels use the product name ("Menge Apfel ändern" and
"Apfel entfernen" for the row "Vergro"); plus and check mark in the hit row
stay named by the row ("Vergro dazunehmen", "Vergro ist dabei") (S29).
| back arrow of the list            | "Zurück zur Suche"           |
| back arrow of the search          | "Zurück"                     |
The plus label names the food as its row shows it ("Bauernbrot dazunehmen",
"Vergro dazunehmen").

### K41 (Look) – A long name wraps, the kcal stay at the top right
Source: Session 2026-12-22, pictures of the built page, user may object.
At text size 1.0, a row with a long name, such as "Zarte Haferflocken
Kleinblatt Bio", wraps the name to a second line. Its kcal stay at the top
right, on the first line of the name, aligned with the kcal of the other rows.
At large text (2.0) the kcal may stand below the name, as in mock C-Gross
(K38).

### K42 (Look) – A drink says size or stock, a dot, "je 100 ml"
Source: Session 2026-12-22, pictures of the built page, user may object.
In "Zuletzt" and as own pack, a drink's second line reads at the right like a
brand hit's (K17):
| The drink                  | Reads                   |
| -------------------------- | ----------------------- |
| not in stock, size "1.5 l" | "1,5 l · je 100 ml"     |
| 600 ml in the Vorrat       | "600 ml da · je 100 ml" |
The stock part keeps the accent colour (K16); the dot and "je 100 ml" do not.

### K43 (Look) – Typed search text stays on one line
Source: Session 2026-12-22, pictures of the built page, user may object.
At text size 2.0, the text I type into the search field stays on one line and
scrolls inside the field; a word such as "Haferflocken" never breaks in two.
The hint in the empty field may still wrap to two lines.

### K44 – The search for a recipe line shows typed generic foods
Source: S43; S44 (suggested by the #967 session); both proposal 2026-12-22,
user may object; GF14 for the amount of a line in pieces; GF12, K14 for the
order (raw first); K28 (no plus in Rezept).
Given: in the Kochmodus I search for a recipe line ("Welche … hast du?",
then the search) and type a word with generic foods on the server.
Then: the generic foods stand as rows below my own Vorrat foods and above the
products, raw first, at most three, without a plus. The rows there look as
the recipe search's rows look today.
| Typed  | Generic foods shown          |
| ------ | ---------------------------- |
| "Reis" | Reis, roh; Reis, gekocht     |
When: I tap a generic food.
Then: it fills the recipe line with the amount the line needs, under the
name the row showed (K17, S23). The amount follows GF14 (counts, measures,
spoons, pieces and the weight of one piece); K44 differs from GF14 only
where no weight for one piece is known: then the cook is asked, not the AI.
The rows below are examples taken from GF14.
| Recipe line                                    | Tap on            | The line gets                                   |
| ---------------------------------------------- | ----------------- | ----------------------------------------------- |
| 200 g Reis                                     | "Reis, roh"       | 200 g Reis, roh                                 |
| 200 g Reis                                     | "Reis, gekocht"   | 200 g Reis, gekocht                             |
| 2 Äpfel                                        | "Apfel"           | 2 Stück of 125 g (the medium size), 250 g Apfel |
| 2 Scheiben Baguette, the recipe gives one 30 g | "Baguette"        | 2 Stück of 30 g, 60 g together, Baguette        |
| 2 Scheiben Baguette, no weight for one known   | "Baguette"        | nothing yet: the page that asks how much opens, as for a product without a package size |
| 2 Scheiben Baguette, no weight for one known; I close that page | "Baguette" | nothing changes; the line stays as before |
After the tap the food behaves as one taken by "Egal, irgendeins" (GF14): it
goes into the Vorrat as a new food and the cooking uses it up (S45, proposal
2026-12-22, user may object).
"Egal, irgendeins" stays as GF14 and GF15 say, the AI weight of one piece
included (S44). The difference for an unknown piece weight is intended: here
the cook chose this food, so the app asks the cook.
Must not: the app choosing a generic food for the line by itself; an AI
request after a tap on a generic row; a plus on a generic row.
"Keine passenden Produkte gefunden." shows here only when nothing at all was
found (S52, proposal 2026-12-22, user may object): typed "Reis", "Reis, roh"
found and no product: no such text, "Reis, roh" shows.

### K45 (Look) – A collected food shows a green check mark
Source: mock 940 M2 (`bilder/sammeln-essen.png`), the chosen design.
The check mark of a collected food is a circle filled with the accent colour
and a dark check in it. A plus that collects nothing yet keeps its grey
circle.

### K46 (Look) – While something is collected, only the save button is green
Source: mock 940 M2 (`bilder/sammeln-essen.png`), the chosen design.
| State                                    | Scan button                        |
| ---------------------------------------- | ---------------------------------- |
| nothing collected, field empty or typed  | green (accent)                     |
| at least one food collected              | neutral, on the search field's surface |
While something is collected, "Ins Tagebuch" or "In den Vorrat" is the only
green button at the bottom and top of the page.

### K47 (Look) – At large text the kcal stand below the name
Source: Session 2026-12-22, S49, user may object.
Above text size 1.3, the kcal of every row of the search page stand below the
name, also beside a short name such as "Brot". This settles the "may" of K38
and K41.

### K48 (Look) – An empty "Zuletzt" is one quiet line
Source: Session 2026-12-22, S48, user may object.
Given: the field is empty and "Zuletzt" has no food. The heading "Zuletzt"
and "je 100 g" do not show (K12 shows them above foods).
| State                  | In place of the list                                     |
| ---------------------- | -------------------------------------------------------- |
| nothing collected      | only "Hier erscheinen später deine letzten Lebensmittel." |
| something is collected | nothing at all                                           |
The line is quiet (muted text). In English: "Your latest foods will show up
here."

### K49 (Look) – The hint "Was hast du gegessen?" stands on one line
Source: Session 2026-12-22, pictures of the built page, user may object.
At text size 1.0 on a phone 411 dp wide, the hint stands on one line. The
word "Scannen", the microphone, the tap targets of 48 by 48 and the text size
stay. On 360 dp the hint may wrap.

Not covered: the favourites of #754 do not belong to #940 (S16).
