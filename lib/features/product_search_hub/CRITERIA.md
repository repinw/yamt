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
written here.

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
And (Fund G19, round 4 part C, proposal 2026-12-24, user may object): an
editor opened filled in with values from a hit (Beleg, "Produkt wechseln",
Kombinieren, a hit that lacks only some values, K19, K54, K66) shows them as
K67 says ("0,5", not "0.5"), and that is still "what it opened with":
| Editor                                                         | What I did before X or system back                         | Leaving                                    |
| -------------------------------------------------------------- | ---------------------------------------------------------- | ------------------------------------------ |
| opened from a hit with fat 0.5 g, field shows "0,5" (K67)      | nothing                                                    | the editor closes, no question             |
| the same                                                       | fat changed from "0,5" to "0,6"                            | asks: "Produkt verwerfen?"                 |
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
| "Produkt ersetzen" on a Vorrat item (the sheet, K68)           | raw first                     |
| a scanned or typed barcode                                     | no plain foods; the barcode lookup as today |
| the automatic suggestions of a receipt line (scanner B1 to B3) | no plain foods; the suggestions as today |
Changed 2026-12-24 (round 4, K68): the row "'Produkt wechseln', then
'Produkt suchen oder Barcode scannen'" now reads as above, and the row "the
suggestions of 'Produkt wechseln' (inventory K15)" is gone: a Vorrat item
no longer opens those suggestions (inventory K15 retired).
How the plain foods show on the page is #940's (#940, "Typed search: own
packs, then generic foods, then brands"; for "Produkt ersetzen" K68 to
K72); for the recipe search and the meal row this row fixes only the order
the app asks for.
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
Given: in the Kochmodus I tap the plain-food card or "Mit KI schätzen" in
"Welches nimmst du?" for a recipe line (kochmodus P14, P19; they replace the
button "Egal, irgendeins" there, coordinator 2026-12-25); in the recipe
search view (K9, K44), which still has it, I tap "Egal, irgendeins".
What is taken is the same either way.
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
In the Kochmodus, after the plain-food card in "Welches nimmst du?", no AI
is asked for the weight of one piece: the cook is asked ("Wie schwer …",
kochmodus K44, P18). "Mit KI schätzen" and "Nicht wiegen" still estimate
it as above; the recipe search view (K9, K44) stays as above. Source:
coordinator 2026-12-25 (P18 wins, user confirmed it 2026-12-23), user may
object.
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
Given: the way in of GF14 (in the Kochmodus the plain-food card or "Mit KI
schätzen", kochmodus P14, P19) took Reis, roh for the line "240 g Reis".
Then:
- the line's food is named "Reis" (the name the server gives, without its
  addition, as a search row with a single plain food shows it, inventory
  GF2); but after the plain-food card of the Kochmodus it is named "Reis,
  roh" (kochmodus P18; coordinator 2026-12-25, P18 wins, user may object);
- its card reads "240 g eingetragen. Wir nehmen alles.", the text of a new
  food that the line takes whole;
- when "240 g Reis" is the only line of a recipe for 4 portions, the line
  counts 842,4 kcal and "Alles bereit" reads "Pro Portion · 211 kcal"
  (210,6 rounded to a whole number, as the page rounds today), without "≈".
| "Egal, irgendeins" took | Card reads                                |
| ----------------------- | ----------------------------------------- |
| Reis, roh, 240 g        | "240 g eingetragen. Wir nehmen alles."    |
| Ei, roh, 2 Stück        | no "Werte geschätzt"                      |
| Knoblauch, 12 g, the weight of one Zehe estimated (GF14; in the Kochmodus only by "Mit KI schätzen" or "Nicht wiegen"; after the card the cook gives it, K44) | no "Werte geschätzt" (the values come from the list) |
| the AI estimate for "1 Pandanblatt" | "Werte geschätzt. Wir nehmen …" as today |
Must not: "Werte geschätzt" for a plain food.
And: a line set to "Nicht wiegen" keeps "≈" also with a plain food
(kochmodus P43, coordinator 2026-12-25).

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
- **S77 … S92** = the decisions of round 3 after the second phone test of
  2026-12-23 (`auftrag-runde-3.md`), each with its origin in the phone test
  notes `handytest-940.md`, section "Funde". Cited here as "Fund F5" to
  "Fund F27", so they are not mixed up with the criteria F1 to F10 of this
  file. Where the user decided, the criterion quotes the user's words with
  the date 2026-12-23; the rest is "proposal 2026-12-23, user may object".
  Split ones: S87 (the marking is the user's, the text and the pencil are a
  proposal), S92 (the idea is the user's, the rules are a proposal). S77
  replaces S11, S87 changes S38, S89 changes S62.
- **Proposal 2026-12-23 (criteria)** = small points the criteria agent
  settled on 2026-12-23 while writing round 3, following the rest of the
  file: user may object.
- **Round 4** = the order `auftrag-runde-4.md` after the phone test of
  2026-12-24 (`handytest-940.md`, findings "G1" to "G22", cited here as
  "Fund G4" to "Fund G19", so they are not mixed up with the icon criteria
  G4, G12, G13 of `lib/core/widgets/CRITERIA.md`). Its section "KORREKTUR
  02:50" wins over the rest of it. Parts used here:
  - **A1** (a typed amount) and **A2** (no typed amount, package size behind
    the name): user decision "A" (2026-12-24, after the picture
    `bilder/vorschlag-kcal.png`, column "A: umgerechnet"; the user's words:
    "wie können wir das versändlicher machen, dass das nicht die kcal von
    der eingabe sind sinder auf 100g?", "wieso steht bei booster ml aber
    nichts davor?", "da steht auch wieder je 100ml und beim zweiten steht
    nichts"). The detailed rules are proposal 2026-12-24, user may object.
    A1 and A2 are built and committed one after the other. A row or
    sentence tagged "(A1)" or "(A2)" holds once that part is built; the
    file is meant to be right once both are built. Until A2 is built, a
    sentence tagged "(A2)" describes what comes, and the words "was …" in
    it say what holds until then.
  - **C**: Fund G13 ("Hat keinen" lost when the form comes back) and Fund
    G19 ("0.5 g" with a point in the form); proposal 2026-12-24, user may
    object.
  - **B** ("Produkt ersetzen", K68 to K77): Fund G17, G18, G20, G21, G22,
    pictures `build/phone-shots/s7-blatt.png`, `s7-blatt3.png` (the old
    sheet), `s7-hub.png`, `s7-zuletzt.png` (the search as it opened from
    it), `s7-form.png` (the form). User decisions 2026-12-24: "produkt
    ersetzen sieht komisch aus. kann man da die neue suche einabuen
    irgendwie?" and "aber ersetzen ist dann die suche ohne
    mehrfachauswahl und als sheet". Everything else in B is proposal
    2026-12-24, user may object; the KORREKTUR wins over B's first draft
    (no "Rückgängig", a generic food shows its values first; that values
    page is replaced by the short question of K72).
- **Round 5** = `auftrag-runde-5.md` (the session's order of
  2026-12-24 after the second phone test, `nachtest-940.md`, findings N1 to
  N15), part A: A1 a replace bar instead of the values page (N4, N5, N7;
  superseded the same day, see the next point), A2 the item's page closes
  after "Ersetzen" (N6), A3 "Noch etwas" (N10), A4 "1pcs" without a weight
  is no package size (N11), A5 size and stock together, the size in the
  name's style (N13, N14; picture `bilder/Groesse.png`, version 1). The
  user's words are quoted where used; for `Groesse.png` the user was shown
  the picture and chose no other version, so those rules are proposal
  2026-12-24, user may object.
- **User 2026-12-24, "ich nehme c"** = the user's comment on the picture
  `bilder/Ersetzen.png` (three versions for replacing by a generic food):
  version C, "Kurze Frage", a dialog with both pictures, the question,
  one sentence and "Abbrechen" / "Ersetzen" (K72). It supersedes A1's
  replace bar. What the picture does not show is proposal 2026-12-24, user
  may object.
- **User 2026-12-24, "nehmen k2"** = the user's choice of the new hit row,
  note `zeile-k2.md` and picture `bilder/Kcal-am-Bild.png`, middle and right
  column "K2" (board "kcal am Bild: K2 gewählt am 24.12.",
  `project/Kcal7.dc.html`); the left column "K1" was not chosen and is no
  source. The user's words: "kcal neben fett, kh und eiweiß?", "alles
  untereinander weiterhin", "dann können wir den platz neben dem + / haken
  für was anderes neutzen", "ich hab angst dass bei größeren zahlen es keinen
  platz mehr gibt", "nutzer soll sofort mit der verpackung vergleichen können
  und da steht kcal, fett, kh, eiweiß", "b2 aber mit kcal statt packung",
  "nehmen k2". The measures (picture 36 dp, bar 18 dp, corners 10 dp, row
  about 65 dp) are those of the picture. The foods and values in the picture
  (Zucker "1 kg", Olivenöl "750 ml", the heading "Treffer") are mock data and
  are no criteria. What the picture does not show is "proposal 2026-12-24
  (Zeile K2), user may object". Cited as "Zeile K2", so it is not mixed up
  with the criterion K2 of this file. The criteria K85 to K87 hold the row;
  K50 says what stands at its right ends; the shared piece of picture and
  kcal bar is `lib/core/widgets/CRITERIA.md` L1 to L7.
- **Proposal 2026-12-24 (criteria)** = small points the criteria agent
  settled on 2026-12-24 while writing round 4: user may object.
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
- *"Produkt wechseln"* (the way in, in criteria written before round 4,
  among them K7, K14, K17 to K19, K50, K51, K54, K55, K61, K62, K67): the
  search opened for a Vorrat item, whose button on the item's page reads
  "Produkt ersetzen". Since round 4 it opens directly as a sheet (K68 to
  K77); the old sheet "Produkt auswählen" and its entry "Produkt suchen
  oder Barcode scannen" are gone there. Every such mention now means this
  sheet. The receipt's own button "Produkt wechseln" (Beleg) is another
  thing and stays as it is.

### K9 – No page title; the search field names the way in
Source: mock 940 "Einstiege" and "C · Start"; mock 940 M2, V1 ("Noch etwas?");
user 2026-12-24, "Essen suchen, Vorrat auffüllen" (the hints of Essen and
Vorrat).
The page has no title row. At the top stands the search field with a back
arrow inside it at its left, in place of the magnifier, the text about 8 dp
after the arrow (theme F7, changed 2026-12-28), and the scan button beside
it. The field's hint names the
way in:
| Way in                                           | Hint in the empty field        |
| ------------------------------------------------ | ------------------------------ |
| Essen                                            | "Essen suchen"                 |
| Vorrat, Hinzufügen                               | "Vorrat auffüllen"             |
| Kombinieren                                      | "Was kommt dazu?"              |
| Beleg, line "HAFERFL ZART"                       | "Was ist HAFERFL ZART?"        |
| Rezept, line "250 g Haferflocken"                | "Lebensmittel suchen" (S56)    |
| "Produkt ersetzen" (the sheet, K68), item "Haferflocken" | "Womit ersetzen?" (K68)  |
| Essen or Vorrat with at least one food collected | "Noch etwas?"                  |
Changed 2026-12-24 (round 4, Fund G21: the hint wrapped to two lines): the
row "'Produkt wechseln' … 'Welches Produkt ist es?' (S57)" is superseded by
"Womit ersetzen?" (K68). In the "Produkt ersetzen" sheet the back arrow at
the left of the field closes the sheet (K69).
Both hints "Essen suchen" and "Vorrat auffüllen" stand on one line at text
size 1.0 on 384 dp (K49). In English: "Search foods" and "Fill up your
stock".
S56, S57 (proposal 2026-12-22, user may object): the recipe search no longer
says "Welche … hast du?" (wrong gender for "Mehl", and its heading already
asks), and "Was ist …?" stays for Beleg only. (S57's own words are
superseded, see above; "Was ist …?" still stays for Beleg only.)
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
Changed 2026-12-27 (theme F7): the search field of the recipe search is no
longer part of that own look; it follows theme F7 like every other search
field. The rest of the recipe view's look stays.
Phone only: no.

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
| the camera is open (K92)       | an "x" on a neutral tile, screen reader label "Kamera schließen" |
In every other state the button has the screen reader label "Scannen" and
opens the barcode scan. Changed 2026-12-29 (#350): the camera opens under
the search field (K92), not on a page of its own; the last row is new. What the page shows
after a scan: K51 (a scan never collects by itself, S77).
Phone only: the scan itself needs the camera.

### K12 – The start lists "Zuletzt" with kcal and macros
Source: mock 940 "C · Start"; #350 (2026-12-11); Look rules; proposal
2026-12-22 (criteria) for the unit of a drink row.
Given: the field is empty.
Then: the page shows the heading "Zuletzt" with "je 100 g/ml" at its right
(user 2026-12-23, Fund F7: "schreib oben je 100g/ml und schreib einfach ml
hin"), and below it the recently picked foods. Each row is the row of K85
(user 2026-12-24, "nehmen k2"):
- at the left the picture with the kcal bar below it ("58 kcal");
- the food's name, and at the right end of its first line the stock text
  ("1,5 kg da", K16, K50);
- in the second line "F", "KH", "E" with their values, in this order (fat,
  carbs, protein), in fixed columns (K57), and at its right end what the
  plus takes (K50: "90 g" in Essen, "500 g" in the Vorrat);
- a plus at the right end (where K28 allows it), or the pencil of K19.
Superseded (Zeile K2, 2026-12-24): the kcal at the top right and the second line
holding only the stock text at its right end.
"Zuletzt" shows only with an empty field, so it never has a typed amount:
K62 (A1) never changes it.
Changed 2026-12-28 (K88, Indikator 2026-12-26): "je 100 g/ml" no longer
stands at the right of "Zuletzt"; each row's comparison bar says "je 100 g"
or "je 100 ml" itself.
Superseded (A2, round 4, user decision "A" 2026-12-24): the part "schreib
einfach ml hin" of Fund F7. The heading "je 100 g/ml" stays; the single
"ml" in a row goes (user 2026-12-24: "wieso steht bei booster ml aber
nichts davor?").
Per 100 g or per 100 ml (S28, proposal 2026-12-22, user may object; holds
also for K17, K20, K23, K50): a food counts per 100 ml when its package size
is in ml or l, or the Vorrat holds it in ml; otherwise per 100 g. A generic
food uses its own basis from the server. A food made only for eating keeps
the basis it was eaten with, though it has no package size (S81, K54).
| Food                                         | Basis      |
| -------------------------------------------- | ---------- |
| package size "1 l"                           | per 100 ml |
| package size "500 ml"                        | per 100 ml |
| package size "500 g"                         | per 100 g  |
| no package size, Vorrat holds it as "600 ml" | per 100 ml |
| no package size, not in the Vorrat, never known per 100 ml | per 100 g  |
| made only for eating, eaten as 330 ml of a drink per 100 ml (K54) | per 100 ml |
| generic "Milch, 3,5 % Fett", server per 100 ml | per 100 ml |
A brand hit also counts per 100 ml when the server names its values per
100 ml (S66, phone test of the icons 2026-12-23, "828 kcal/100 g" on a
product with values per 100 ml; proposal, user may object). The basis rules
the row (K50), the order (K20) and the plus (K23).
| Brand hit                                          | Right end of the second line (K50), Essen | Vorrat way in | Plus takes (Essen) |
| -------------------------------------------------- | ------------------------------------- | ------------- | ------------------ |
| "Olivenöl", no size, server values per 100 ml, 828 kcal | "100 ml" (Zeile K2; what the plus takes) | nothing (the plus asks, K36) | 100 ml |
| "Orangensaft", 1 l, server values per 100 g, no serving | "100 ml" (1 l counts per 100 ml, S28) | "1 l" (Zeile K2; was "· 1 l" behind the name) | 100 ml |
| "Olivenöl", no size, server values per 100 g       | "100 g"                                | nothing (the plus asks, K36) | 100 g |
| "Avocadoöl", no size, 828 kcal, saved before in my own catalog (no basis stored), found again on the server per 100 ml with the same barcode and values | one row; "100 ml" | one row; nothing | 100 ml |
The basis decides the order (K20), the plus (K23) and with it the amount at
the right end (K50), and with a typed amount whether a row is converted or
says "je 100 ml" (K62, A1). Changed 2026-12-24 (Zeile K2): the column "Right of
the second line" said "nothing" in Essen, as the amount the plus takes did
not stand in the row then.
The server's basis also holds when I saved the same product before (S66,
proposal 2026-12-23, user may object).
(D) Names in "Zuletzt" (G2, phone test 2026-12-24: two rows "Birne", only the
picture told them apart; proposal 2026-12-24, user may object): a row shows
its name alone, as before. Only when another row in "Zuletzt" has the same
name (apart from case) does it show name, comma, brand ("Birne, Babylove"),
as K17 does for generic foods (S23). A row without a brand shows its name
alone; the brand of the other row already tells them apart. A brand that
the name already holds, apart from case, is not appended again (S50). A
generic food never shows a brand (K17). Two rows with the same name and the
same brand: whether "Zuletzt" holds them as one row or two this criterion
does not change (see the list of "Zuletzt" below); should two stand, both
keep the same title and nothing is hidden.
| Rows in "Zuletzt" (name, brand)                     | Rows show                                  |
| --------------------------------------------------- | ------------------------------------------ |
| "Birne", Babylove; "Apfel", Vergro                  | "Birne"; "Apfel"                           |
| "Birne", Babylove; "Birne", Dole                    | "Birne, Babylove"; "Birne, Dole"           |
| "Birne", Babylove; generic "Birne"                  | "Birne, Babylove"; "Birne"                 |
| "Birne", Babylove; "birne", no brand                | "Birne, Babylove"; "birne"                 |
| "Milch", Weihenstephan; "Gut & Günstig Milch", Gut & Günstig | "Milch"; "Gut & Günstig Milch" (names differ) |
| "Babylove Birne", Babylove; "Babylove Birne", no brand | "Babylove Birne"; "Babylove Birne" (S50: the brand is in the name) |
| "Birne", no brand, twice                            | "Birne"; "Birne"                           |
The plus label, the check mark and the bar name the row as it shows
("Birne, Babylove dazunehmen"; bar "Birne, Babylove, 100 g", S89, K24, K40);
the lists keep the product name with the brand in small below it (S29).
Which foods "Zuletzt" lists, and in which order, #940 does not change.
Phone only: no.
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
user may object); the plus and a row tap still keep a food only once (S62,
K29). A scan joins nothing by itself (S77, K51).
While something is collected, the page that confirms the food after either
action has the main button "Hinzufügen" and no "Planen" (S78, S79, K52).
While nothing is collected, that page keeps its main button and "Planen"
as today and has a second button "Noch etwas", which starts a collection
with that food (round 5, A3; changed 2026-12-24, was: the page only
entered at once; the rule and its rows are in K52).
If the keyboard was open, it is open again once the food from either action
has joined, as after the plus (K22) (S75, session proposal 2026-12-23, user
may object). The same holds when I leave without a food: when the form of
"Selbst eintragen" opened again (K55) and I close it, the keyboard is open
again too (S86, Fund F9, proposal 2026-12-23, user may object).
| Keyboard before | I do                                                                                   | Keyboard after |
| --------------- | -------------------------------------------------------------------------------------- | -------------- |
| open, Apfel collected | "Selbst eintragen", product saved, its page closed, the form opens again, I close the form ("Verwerfen" on its question, K55) | open (S86) |
| open, Apfel collected | "Mit KI schätzen", I close the AI page without an estimate                              | open           |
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
How high the two buttons and the bar are with the keyboard open: K58 (S90).
Must not: the actions hidden while the keyboard is open or something is
collected.
Phone only: no (the real keyboard height is checked in K58).

### K14 – Typed search: own packs, then generic foods, then brands
Source: U10; U9; S24; S23 (names); mock 940 C-Hafer, C-Brot, C-Reis, C-Apfel.
When I type, the hits stand in three parts:
1. on top, in one card: my own packs (K15), then the generic foods, at most
   three (U9);
2. the heading "Bestimmte Marke" with "je 100 g/ml" at its right (user
   2026-12-23, Fund F7), only when at least one brand hit stands below it
   (S27, proposal 2026-12-22, user may object); with a typed amount it may
   read "für 200 g" there instead (K62, A1);
3. the brand hits (K17, K20). A brand hit that already stands on top as an
   own pack (same barcode) does not stand there again (S33, K17), unless
   that own pack lacks a value (S46, K17).
A generic food that lies in the Vorrat with something left stands on top only
once, as the own pack, not again as a generic row (S54, proposal 2026-12-22,
user may object; like S33 for brands). The order of the brand hits (K20)
still goes by it.
The Vorrat cannot be loaded (S58, proposal 2026-12-22, user may object): one
quiet line "Den Vorrat konnten wir nicht laden." stands above the hits; the
other hits show and can be collected, as new foods. In "Produkt ersetzen"
(K68) a replaced item whose amount is then unknown is asked for; a portion
is never taken as its stock (where the question comes: K73).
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
| "Produkt ersetzen" (a second look for an existing food, K68)   | Reis, roh; Reis, gekocht   |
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
mocks show none; "Meine Packung" was the user's answer about the order;
Fund F7: the card has no heading).
Changed 2026-12-24 (round 4, user decision "A"; picture
`bilder/vorschlag-kcal.png`, column A): above the card, at its right, stands
one short quiet line that says what the values of the card are for, at the
same right edge as "je 100 g/ml" beside "Bestimmte Marke". It is no heading:
there is still no text at its left.
| Typed                         | Line above the card                                 |
| ----------------------------- | --------------------------------------------------- |
| a word with an amount, "200g apfel" | "für 200 g" or "je 100 g/ml", as K62 says (A1) |
| a word without an amount, "apfel"   | (A2) "je 100 g/ml" (was: no line)             |
| any, and the card is empty          | no line, as there is no card                  |
Changed 2026-12-28 (K88, Indikator 2026-12-26): neither the line above the
card nor "je 100 g/ml" or "für 200 g" beside "Bestimmte Marke" stand any
more (point 2 and the table above); each row's comparison bar says what its
kcal hold for.
A scanned barcode fills the same parts with the hits for that code (K51).
Phone only: no.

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
The own pack row shows its stock text at the right end of its first line
(K16, K50; Zeile K2, 2026-12-24), and never "je 100 g" there (with a typed amount
whose unit does not fit the pack: K50, K62).
For a searched barcode an own pack is titled with name and brand ("Skyr
Milbona"), as K51 says; this criterion holds for typed words. (D) In
"Zuletzt" (empty field) a row is named as K12 (D) says: the brand only when
another "Zuletzt" row has the same name (G2, proposal 2026-12-24, user may
object).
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
no own pack (K15). From 1000 g or ml on it reads in kg or l, "1,5 kg da",
where that says the amount exactly (K60; round 5, B3, changed 2026-12-24).
| How "Skyr" came into the Vorrat, and what happened since                      | Stock text   | Own pack on top |
| ------------------------------------------------------------------------------ | ------------ | --------------- |
| a receipt scan, pack of 500 g, untouched                                       | "500 g da"   | yes             |
| "In den Vorrat" from this search, one pack of 500 g                            | "500 g da"   | yes             |
| collected here, 2 packs of 500 g, saved with "In den Vorrat" (K37)             | "1 kg da" (K60) | yes          |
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
The stock text stands at the right end of the row's first line, beside the
name, in the accent colour (user 2026-12-24, "nehmen k2"; picture
`bilder/Kcal-am-Bild.png`: "1,5 kg da"; was: at the right end of the second
line). That it gives way when the food lacks a value is K50 (S87): such a
row shows no "… da". It still counts as an own pack for K15.
The stock text never gets "· je 100 ml" after it (user 2026-12-23, Fund F7:
"da steht ml extra dahinter. soll nicht"): "600 ml da".
With a typed amount whose unit does not fit the food ("200g milch" and a
pack of milk with 600 ml left), the row shows "je 100 ml" at the right end
of its second line and no stock text (K62, A1, round 4 KORREKTUR; kept
after Zeile K2, proposal 2026-12-24 (Zeile K2), user may object). With a fitting typed
amount the stock text stays ("200g apfel": "3 Stück da").
Changed 2026-12-28 (K88): "je 100 ml" stands in the row's bar, not at the
right end of its second line; that row still shows no stock text.
Phone only: "added by another member of my household" needs a second
account.

### K17 – A hit row shows kcal, F, KH, E and its size
Source: mock 940 C-Hafer, C-Apfel, C-Brot, C-Reis, M1, M3; U11 (direction C);
#350 (2026-12-11) for the order; Look rules for the colours; #967 plan
(proposal part) for what a generic food never shows; S14 for identical rows.
The row is built as K85 says; what stands at its right ends is K50
(changed 2026-12-24, Zeile K2: the stock text moved to the first line, and the
second line ends with what the plus takes; was: the stock text at the end
of the second line, and the package size behind the name).
| Kind of row  | Name shown                                                    | Right end of the first line | Right end of the second line (K50)       | Picture             |
| ------------ | ------------------------------------------------------------- | --------------------------- | ---------------------------------------- | ------------------- |
| own pack     | as K15                                                        | the stock text, "320 g da", "231 ml da" | Essen: what the plus takes ("150 g"); Vorrat: the size of a new pack ("500 g") | as below |
| generic food | as below (S23)                                                | nothing                     | Essen: its portion ("90 g"); Vorrat: "1 Stück" or nothing (K33, K36) | as below |
| brand hit    | see below                                                     | nothing (stock only as own pack, S33, S37) | Essen: its serving or "100 g"; Vorrat: its package size ("1 kg"); never "0,2 l" (K18, B2) | as below |
Changed 2026-12-24 (round 4): the sentence "The generic food row is the one
place where 'je 100 g' or 'je 100 ml' still stands in a row: the card on top
has no heading" (Fund F7) is superseded. With a typed amount the card gets
its line and the generic row loses "je 100 g" (K62, A1); without one the
line "je 100 g/ml" stands above the card and no row says "je 100 g" or
"je 100 ml" (K14, K50, A2; user 2026-12-24: "da steht auch wieder je 100ml
und beim zweiten steht nichts"). The only row that still says "je 100 ml"
or "je 100 g" is one whose unit does not fit a typed amount (K62, A1).
Changed 2026-12-28 (K88): every row says "je 100 g", "je 100 ml" or "für
200 g" in its comparison bar; no group line and no row text says it.
Picture (U13, user 2026-12-23 at the phone test: "wieso sind die bilder der
produkte weg?"; S67 and S69, session proposals, user may object; icon
criteria `lib/core/widgets/CRITERIA.md` G4, G12, G13): every row has a
picture at the left, the same size in all rows: an own pack, a "Zuletzt"
row and a brand hit show the product photo; without a photo, the icon the
household already knows for the product name (my own choice first, G12);
without one, for a brand hit, the icon of the generic food with the same
name in the same answer (Fund F10; G13, user 2026-12-23: "erst mit der
neuen suche"; proposal 2026-12-23, user may object); without one, the first
letter of the title the row shows. A generic food has no photo (see below),
so it shows its icon, else the letter. Never an old white symbol. The names
of rows never go to the server. The icon shows the first time the hits show,
not only after it was loaded once (Fund F10).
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
| brand hit "Birne", Dole (typed "Birne", row shows "Dole") | no photo; no icon known for "Birne"; the generic "Birne" with the pear icon in the same answer | the pear icon, the first time |
| brand hit "Birne", Dole (typed "Birne", row shows "Dole") | no photo; no icon known for "Birne"; no generic "Birne" in the answer | the letter "D" |
Every row shows the kcal in the bar below its picture and "F", "KH", "E"
with their values in its second line, in this order, in fixed columns (K57,
K85). The numbers carry the fixed macro colours; the letters "F", "KH", "E"
do not. A row that lacks one of the four values shows "Nährwerte fehlen"
instead; its picture has a bar only when the kcal are known (K19).
Superseded (Zeile K2, 2026-12-24): "the kcal at the top right".
The values are per 100 g or 100 ml, or for a typed amount where K62 (A1)
converts the row.
Name of a generic food (S23): its addition stands in the name only when two
generic foods in the same answer have the same name.
| Generic foods in the answer (name, addition)                      | Rows show                                         |
| ----------------------------------------------------------------- | ------------------------------------------------- |
| Apfel, "roh" (alone)                                              | "Apfel"                                           |
| Brot, "Mischbrot"; Toastbrot                                      | "Brot"; "Toastbrot"                               |
| Reis, "gekocht"; Reis, "roh"                                      | "Reis, gekocht"; "Reis, roh"                      |
| Milch, "3,5 % Fett"; Milch, "fettarm, 1,5 % Fett"                 | "Milch, 3,5 % Fett"; "Milch, fettarm, 1,5 % Fett" |
The lists (K26, K34) show a generic food by the name the row showed. A brand
hit or an own pack they show by its product name, with the brand in small
below it (S29, proposal 2026-12-22, user may object; mock V2): the row
"Vergro" for "Apfel" gives the list "Apfel" with "Vergro" below.
The bar in Essen names the food as the tapped row showed it (S89, K24): the
row "Vergro" gives the bar "Vergro, 90 g". The Vorrat bar stays with the
product name (S29).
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
(D) This table holds for typed words. A row in "Zuletzt" has no typed word;
it is named as K12 (D) says: "Birne, Babylove" only when another "Zuletzt"
row is also called "Birne" (G2, proposal 2026-12-24, user may object).
A generic food never shows a brand, a barcode, a photo or a package size.
Must not: the "Nährwerte verifiziert" badge; chips for salt or sugar.
Identical brand hits show once (S14): when two brand hits have the same
name, brand, kcal, F, KH, E and size, only one row stands there.
| Brand hits                                                     | Rows shown |
| -------------------------------------------------------------- | ---------- |
| "Gut & Günstig", 241 kcal, F 2,7, KH 45, E 7,5, 500 g, twice   | 1          |
| the same, but one has 380 g, way in Vorrat (and Beleg, "Produkt wechseln", Kombinieren) | 2 |
| the same, but one has 380 g, way in Essen                      | 1, the first in the order of the search |
| the same, but one has 229 kcal                                 | 2          |
In Essen no package size shows (K50), so two brand hits with the same title
and the same values that differ only in package size are one row there, the
first in the order of the search; in the other ways in they stay two rows
(proposal 2026-12-23, user may object). The plus of that row takes what K23
says for it.
For a searched barcode, a hit with other values than the own pack does stand
below it (K51); the rest of this paragraph holds for typed words.
A brand hit with the same barcode as an own pack on top is not shown again
below (S33, proposal 2026-12-22, user may object; mock 940 C-Hafer shows
Crownfield on top and not among the brands). An own pack without a barcode
hides no brand hit. An own pack that lacks kcal, fat, carbs or protein hides
no brand hit either: both rows show; the own pack shows "Nährwerte fehlen"
and the pencil, the brand hit its values and the plus (S46, proposal
2026-12-22, user may object; K19, S87).
In the same way a generic row gives way to the own pack of the same generic
food with something left (S54, K14): "Apfel" with "3 Stück da" stands once,
as the own pack.
| Own pack on top                                    | Brand hit                                          | Brand hit shown |
| -------------------------------------------------- | -------------------------------------------------- | --------------- |
| "Haferflocken", Crownfield, barcode 4056489123456  | "Haferflocken", Crownfield, barcode 4056489123456  | no              |
| "Haferflocken", Crownfield, barcode 4056489123456  | "Haferflocken", Kölln, barcode 4000540000108       | yes             |
| "Haferflocken", Crownfield, no barcode             | "Haferflocken", Crownfield, barcode 4056489123456  | yes             |
| "Haferflocken", Crownfield, barcode 4056489123456, no fat value | "Haferflocken", Crownfield, barcode 4056489123456, all values known | yes; the own pack shows "Nährwerte fehlen" and the pencil, the brand hit has the plus |
Phone only: no.

### K18 – Package sizes look the same everywhere
Source: befund 2026-12-22 point 8 (raw sizes "0380 g", "1pcs", "500g");
mock 940 C-Apfel, C-Brot, C-Reis; proposal 2026-12-22 (criteria).
| Size from the source | Shown    |
| -------------------- | -------- |
| "500g"               | "500 g"  |
| "500 g"              | "500 g"  |
| "0380 g"             | "380 g"  |
| "1000 g"             | "1 kg" (K60) |
| "2000 ml"            | "2 l" (K60)  |
| "1250 g"             | "1250 g" |
| "1 kg"               | "1 kg"   |
| "0.2 l"              | "200 ml" (B2) |
| "1pcs"               | nothing (no package size at all, K33 round 5 A4) |
| "1pcs" with the weight 400 g from the source | "400 g" (round 5, A4) |
| none                 | nothing  |
(D) Centilitres read as millilitres, like every other size (G15, phone test
2026-12-24: "33 cl" stood beside "330 ml" and "0,5 l"; proposal 2026-12-24,
user may object). A whole number of litres reads "l" (K60).
(B2) A size under 1 litre or 1 kilogram reads in ml or g (round 5, B2, phone
test 2026-12-24, finding N2: "Booster Absolute Zero · 0,33 l" beside
"330 ml" on the other cans; changed 2026-12-24: was "Litres with a decimal
stay"; proposal 2026-12-24, user may object).
| Size from the source | Shown       |
| -------------------- | ----------- |
| "33 cl"              | "330 ml"    |
| "33cl"               | "330 ml"    |
| "33 CL"              | "330 ml"    |
| "75 cl"              | "750 ml"    |
| "37,5 cl"            | "375 ml"    |
| "100 cl"             | "1 l" (K60) |
| "150 cl"             | "1500 ml" (K60) |
| "0,33 l"             | "330 ml" (B2) |
| "0.5 l"              | "500 ml" (B2) |
| "0,5 l"              | "500 ml" (B2) |
| "0,5 kg"             | "500 g" (B2)  |
| "6 x 0,33 l"         | "6 × 330 ml" (B2) |
| "1,5 l"              | "1,5 l"       |
| "330 ml"             | "330 ml"    |
Must not: "cl" anywhere a size shows.
Where a size shows at all is K50: at the right end of the second line, in
the Vorrat where the plus takes a pack, and in Beleg, "Produkt ersetzen"
and Kombinieren when known; in the rows of Essen never as a package size
(Fund F11), there the right end holds the portion the plus takes (user
2026-12-24, "nehmen k2"). A food made only for eating has no size (S81,
K54). Superseded (Zeile K2, 2026-12-24): the size behind the name, "Vergro ·
1 kg" (A2, round 5 A5).
Phone only: no.

### K19 – A row with a missing value says "Nährwerte fehlen" and has a pencil
Changed 2026-12-23 (S87): was "a missing value shows '–'" and "no plus".
Source: S87 (user 2026-12-23, Fund F23: "müssen produkte markieren, die nicht
die passenden nährwrte in der suche mitliefern."; the text "Nährwerte
fehlen" and the pencil are proposal 2026-12-23, user may object); #350
(2026-12-11: missing values visible); S38 (never on the list, stays).
Holds for every row of the search page in every way in except the recipe
search view (S87): "Zuletzt", the own packs and generic foods of the card,
the brand hits, and the hits of a scanned barcode (K51), also in Beleg,
Kombinieren and "Produkt wechseln".
A row whose food lacks kcal, fat, carbs or protein shows "Nährwerte fehlen"
in its second line instead of "F", "KH", "E" and their values. Known kcal
stay in the bar below the picture, as before at their new place (proposal
2026-12-24 (Zeile K2), user may object; the user wants to compare kcal with
the pack, so a known value is not hidden). When the kcal are unknown, the
picture has no bar (`lib/core/widgets/CRITERIA.md` L2; note `zeile-k2.md`:
"Bild ohne kcal-Leiste"), and never "– kcal". A picture without a bar keeps
the width of the bars of the page, so the name starts where it starts in
the other rows (K85). At the right end of the second line it shows nothing
in Essen and Vorrat, except "je 100 ml" or "je 100 g" under a line "für …"
whose unit does not fit (below); in Beleg, Kombinieren and "Produkt
ersetzen" its known package size (K50).
At the right end of the first line it shows no stock text (K50). Where the
plus would stand, it shows a pencil. The pencil and a tap on the row both open
what a tap on that row opens today: the page of the food, or the form to
fill in the missing values.
| The hit has                         | Second line                  | In the place of the plus |
| ----------------------------------- | ---------------------------- | ------------------------ |
| kcal, fat, carbs, protein all known | "F 2,7  KH 45  E 7,5" (K57)  | plus              |
| fat 0 g, the rest known             | "F 0  KH 45  E 7,5"          | plus              |
| no fat value                        | "Nährwerte fehlen"           | pencil            |
| no protein value                    | "Nährwerte fehlen"           | pencil            |
| no kcal value                       | "Nährwerte fehlen"; no "– kcal" anywhere | pencil |
| own pack "Energydrink", 330 ml da, no fat value | "Nährwerte fehlen"; no "330 ml da" (K50) | pencil |
With a typed amount (K62, A1; round 4 KORREKTUR: "Nährwerte fehlen bleibt,
wie es ist") the row keeps "Nährwerte fehlen" and the pencil. Known kcal in
the bar follow the line above its group, so they never say something
false: under "für 200 g" they are the kcal for 200 g. When the unit does
not fit, the kcal stay per 100 and the row says "je 100 ml" (or
"je 100 g") at the right end of the second line, like every such row (K50,
K62; round 4, A1, kept at the new place, proposal 2026-12-24 (Zeile K2),
user may object).
| Way in, typed, line above the group | The hit has                       | Bar below the picture | Second line                           |
| ----------------------------------- | --------------------------------- | --------------------- | ------------------------------------- |
| Essen, none                         | 42 kcal, no fat value             | "42 kcal"             | "Nährwerte fehlen", nothing at the right end |
| Essen, none                         | no kcal value, fat known          | none (L2)             | "Nährwerte fehlen", nothing at the right end |
| Essen, "200g apfel", "für 200 g"    | 42 kcal per 100 g, no fat value   | "84 kcal"             | "Nährwerte fehlen", nothing at the right end |
| Essen, "200g apfel", "für 200 g"    | no kcal value, per 100 g          | none (L2)             | "Nährwerte fehlen", nothing at the right end |
| Essen, "200g apfel", "für 200 g"    | 42 kcal per 100 ml, no fat value  | "42 kcal"             | "Nährwerte fehlen", "je 100 ml" at the right end |
Changed 2026-12-28 (K88): the reference stands in the comparison bar ("84
kcal" over "für 200 g", "42 kcal" over "je 100 ml"); no group line says
"für 200 g", and a row whose unit does not fit shows nothing at its right
end instead of "je 100 ml" (proposal 2026-12-28, user may object).
| Vorrat, brand hit "Energydrink", 330 ml, no fat value | 42 kcal         | "42 kcal"             | "Nährwerte fehlen", nothing at the right end (the pencil takes nothing) |
| Beleg, brand hit "Energydrink", 330 ml, no fat value | 42 kcal          | "42 kcal"             | "Nährwerte fehlen", "330 ml" at the right end (K50) |
| Beleg, brand hit "Energydrink", 330 ml, no values at all | –            | none (L2)             | "Nährwerte fehlen", "330 ml" at the right end (K50) |
Superseded (Zeile K2, 2026-12-24): known kcal at the top right of such a row
(coordinator 2026-12-23); they now stand in the bar. Withdrawn 2026-12-24:
a first draft of this change hid known kcal ("no bar, also when the kcal
are known"); the orchestrator took it back the same day.
In Beleg, Kombinieren and "Produkt wechseln", which have no plus (K28), the
pencil stands at the right end in the same way (S87: "an der Stelle des
Plus"; proposal 2026-12-23 (criteria), user may object).
A food with a missing value never joins the collection by the plus or the
pencil (S38, stays), so the bar and the sums (K24, K26) never hold it from
the search rows, and no 0 is saved for it. After I filled in the values in
the form, the food is complete and goes on as any complete food (K55).
Must not: "0" for a value the food does not have; "– kcal", "F –", "KH –" or
"E –" in a search row (S87); a row with a missing value and no mark.
The list of the collected foods (K26) still shows "–" for a value a food
lacks, as the table "Nährwerte" does (S71); only the search rows change.
Superseded: the "no plus" sentence of S38 and the earlier rows "F –" and
"– kcal" of this criterion (S87).
Phone only: whether the pencil reads as "fill in" (look checked by the user
on a picture, Fund F23).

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
The order goes by the basis (K12), not by what the row shows at its right
end; that is K50 (the stock text or nothing; (A2) was "ml" or nothing in
Essen). A typed amount does not change the order: the 30 % are compared per
100 g or 100 ml, also when K62 (A1) shows the rows for 200 g (proposal
2026-12-24, user may object). A hit with "Nährwerte fehlen"
(K19) and kcal unknown is in group 5.
Phone only: no.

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
Under a searched code, a hit whose values differ from the own pack is a
product of its own and is not collected as the own pack (K51).
The same holds for the hits of a scanned barcode: a scan only shows them,
the plus collects (S77, K51).
Phone only: no.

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
A hit that lacks kcal, fat, carbs or protein has the pencil instead of the
plus (S87, K19); it collects nothing.
The amount the plus takes stands at the right end of the row's second line
(K50; user 2026-12-24, "nehmen k2"; changed 2026-12-24, was: "it is not the
amount the plus takes"): the drink row without a serving shows "100 ml";
the row "Dole", pack 460 g, serving 150 g, shows "150 g", never "460 g"
(Fund F11). With a typed amount the plus takes what K62 says; the row
values are then for the typed amount, and the row shows the typed amount;
in Essen, where the plus takes less because less is left, the row shows
what the plus takes ("1 Stück", "100 g"; K50, K62; user 2026-12-24, "Ja,
ändern", phone test finding P1; was: the typed amount also there).
A brand hit whose barcode lies in the Vorrat with something left counts as
the own pack (S37, proposal 2026-12-22, user may object): the plus takes
what it takes for the own pack, at most what is left. Under a searched code
this holds only for a hit with the same values; a hit with other values is
a product of its own (K51).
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
Phone only: no.

### K24 – The bar counts, names the last food, and sums up
Source: U1; U2; U4; mock 940 M2, M4, M5, V1; proposal 2026-12-22
(criteria) for the sum and for packs in the Vorrat; S89 (Fund F12, F17,
proposal 2026-12-23, user may object; changes S62) for line 1 in Essen.
The bar shows, from left to right: the number of collected foods in a
circle, the food collected last with its amount, below it the kcal (in the
Vorrat: the amount), and the button.
Line 1 in Essen (S89): the food as the row I tapped named it ("Babylove"),
then a comma and the amount. A long name wraps to more lines and shows in
full; the amount never breaks inside ("250 g", "1 Stück" stay on one line
each); a short name stays on one line (user rule 2026-12-17, "A: ganz
zeigen": names in full, a number with its unit stays whole; review
2026-12-25). Superseded: "It is always one line: a long name is cut with
'…'" (S89, a session proposal the user never confirmed); which name the bar
shows (S89) stays. Count, kcal and button stay whole. A generic food is named by
its row ("Reis, gekocht, 160 g"). Line 2 stays as it was ("84 kcal",
"zusammen 178 kcal").
A word of the name never breaks inside while a line of its own has room for
it: when the longest word of the name (with its comma, if it is the last one)
or the whole amount does not fit beside the button, the button stands below
the text, as at large text; no hyphenation. The Vorrat bar does the same for
its name (review 2026-12-25, look of the wrapped name, proposal, user may
object).
The kcal in line 2 read with the thousands dot, as the table "Nährwerte" and
the hit rows do: "1.250 kcal", "zusammen 1.345 kcal"; in English "1,345"
(phone test 2026-12-24, finding P3).
In the Vorrat the bar stays as it was: the product name (S29), below it the
amount ("1 Stück, 125 g").
| Way in | Collected                              | Count | Line 1                 | Line 2              | Button          |
| ------ | -------------------------------------- | ----- | ---------------------- | ------------------- | --------------- |
| Essen  | Apfel 90 g (row "Apfel")               | 1     | "Apfel, 90 g"          | "52 kcal"           | "Ins Tagebuch"  |
| Essen  | Apfel 90 g, then Reis, gekocht 160 g   | 2     | "Reis, gekocht, 160 g" | "zusammen 239 kcal" | "Ins Tagebuch"  |
| Essen  | a drink, 100 ml, 45 kcal per 100 ml    | 1     | "<row name>, 100 ml"   | "45 kcal"           | "Ins Tagebuch"  |
| Essen  | the brand hit "Apfel", Vergro, 90 g (row "Vergro") | 1 | "Vergro, 90 g"   | "52 kcal"           | "Ins Tagebuch"  |
| Essen  | Birne 145 g, then "Birne", Babylove 100 g (row "Babylove") | 2 | "Babylove, 100 g" | "zusammen 146 kcal" | "Ins Tagebuch" |
| Essen  | an AI estimate "Gemischter Salat", 250 g, on a 384 dp phone | 1 | "Gemischter Salat, 250 g" in full, wrapping where needed, "250 g" never split (review 2026-12-25; was "Gemischter Sa…, 250 g") | "170 kcal" | "Ins Tagebuch" |
| Vorrat | Apfel, 1 piece                         | 1     | "Apfel"                | "1 Stück, 125 g"    | "In den Vorrat" |
| Vorrat | Apfel, then a pack "Skyr" of 500 g     | 2     | "Skyr"                 | "1 Packung, 500 g"  | "In den Vorrat" |
An AI estimate or an own product is named by the name it got, as it has no
row (proposal 2026-12-23 (criteria), user may object). A food that joined
from its own page (K29) is named as the row I tapped (S89).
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
object; named by the row as S89 says). This holds for the plus and a row
tap; a scan collects nothing by itself (S77, K51); an AI estimate or an own
product always joins as a new food (S76, K13): two estimates "Gemischter
Salat" give count 2.
| Collected, in this order | Then I take again          | Line 1               | Order in the list    |
| ------------------------ | -------------------------- | -------------------- | -------------------- |
| Apfel 90 g, Reis, gekocht 160 g | Apfel, 150 g on its page (K29) | "Apfel, 150 g"  | Apfel, Reis, gekocht |
Exact amounts (S64, K23): a serving of 37,5 g at 400 kcal per 100 g shows
"150 kcal" in the bar, the same kcal the diary gets.
How a whole kilogram or litre reads in the bar: K60. With a later day
chosen, the button reads "Einplanen" instead of "Ins Tagebuch" (K53).
Superseded: the bar naming a brand hit by its product name ("Apfel, 90 g"
for the row "Vergro", S29 for the bar) and a long name wrapping in the bar
(K38); S89 replaces both.
(D) An own pack counted in pieces reads in pieces (G9, phone test
2026-12-24: "Frische Eier", "3 Stück da", came as "55 g" in bar and list;
proposal 2026-12-24, user may object). What the plus takes does not change
(K23, K62): only how the amount reads. In Essen, for an own pack counted in
pieces whose piece weight is known (also a brand hit that counts as that own
pack, S37, and an own pack that is a generic food lying in the Vorrat in
pieces, S53), the amount reads "<n> Stück, <grams>" in the list when the
amount taken is a whole number of pieces, the same words as the Vorrat bar
("1 Stück, 125 g"); otherwise it reads in grams as before. The grams are the
whole amount, not the piece weight. "Stück" stays the same for one and more.
The bar in Essen names such a food with the pieces alone, "Bunte Eier,
1 Stück" (round 5, B4, phone test 2026-12-24, finding N8: "Bunte…, 1 Stück,
50 g" cut the name; changed 2026-12-24: the bar said the grams too; proposal
2026-12-24, user may object). The grams stand in the list. The bar in the
Vorrat stays as it was.
Line 2 (kcal) and what the diary gets do not change.
| Collected in Essen                                       | Amount taken | Bar line 1                       | List row amount     |
| -------------------------------------------------------- | ------------ | -------------------------------- | ------------------- |
| own pack "Frische Eier", 3 Stück da, piece 55 g, serving 55 g | 55 g    | "Frische Eier, 1 Stück"          | "1 Stück, 55 g"     |
| the same, serving 110 g                                  | 110 g        | "Frische Eier, 2 Stück"          | "2 Stück, 110 g"    |
| the same, no serving (K23: 100 g, at most what is left)  | 100 g        | "Frische Eier, 100 g"            | "100 g"             |
| the same, typed "eier 110 g" (K62)                       | 110 g        | "Frische Eier, 2 Stück"          | "2 Stück, 110 g"    |
| the same, typed "eier 200 g" (K62), 3 Stück da = 165 g   | 165 g (at most what is left) | "Frische Eier, 3 Stück"        | "3 Stück, 165 g" |
| own pack "Apfel", 3 Stück da at 125 g, typed "200g apfel" (K62) | 200 g | "Apfel, 200 g"                 | "200 g"             |
| own pack "Brötchen", 4 Stück da, no piece weight (S59: the plus opens its page) | what I enter on its page | as before; this rule does not touch it (cautious) | as before |
| generic Apfel (90 g), Banane (120 g), not in the Vorrat  | 90 g; 120 g  | "Apfel, 90 g"; "Banane, 120 g"   | "90 g"; "120 g"     |
| brand hit "Eier", pack of 10 Stück, not in the Vorrat    | as K23       | in grams as before               | in grams as before  |
A generic food that is not in the Vorrat stays in grams, also where its
portion equals one piece (Banane 120 g). In the list, when I change the
amount, its field stays in grams as today, starting with the old grams
selected (K56; "55"); no switch to pieces is added (cautious reading). After
"110" the row reads "2 Stück, 110 g", after "80" it reads "80 g". The
table "Nährwerte" (K26) keeps "gesamt <grams>". The screen reader reads the
amount as it shows ("1 Stück, 55 g"); the label of the amount stays "Menge
Frische Eier ändern" (K40).
The bar must still fit (K38): a long name wraps and shows in full, and
"<n> Stück" stays whole on one line ("Frische Eier, 1 Stück"; review
2026-12-25, user rule 2026-12-17 "A: ganz zeigen"; was: the name cut with
"…", "Frische E…, 1 Stück", S89);
with the keyboard open at text size 2.0 the bar is one line without name and
amount (S72). In the list the amount and the kcal end on one right edge
(K59) and show in full (K38); a long name wraps.
Phone only: no.

### K25 – A tap on the count or the name opens the list
Source: U4; mock 940 M5, M6, V1, V2.
Given: at least one food is collected.
When: I tap the left part of the bar (count, name, amount).
Then: the list opens (K26 for the diary, K34 for the Vorrat).

### K26 – The list in the diary: amounts, macros, sum
Source: U4; mock 940 M6; #523 (meal changeable at the top); S80 for the top
row (user 2026-12-23); S21; U15 and S71 for the table "Nährwerte"; proposal
2026-12-22 (criteria) for the tap on day and meal.
The list shows:
- at the top the same row as the eat page (S80, user 2026-12-23, Fund F16:
  "lass uns da auch einen plan knopf hin bauen und die anzeige für den
  tagauswahl nach links schieben", "wie beim neuen Essen-Seite mock"): the
  back arrow (label "Zurück zur Suche"), directly beside it on the left the
  day and meal the foods will go to, e.g. "Heute · Snack", and at the right
  "Planen" with its arrow for several days (K53). A tap on the day and meal
  lets me change them. Superseded: day and meal at the right (#523 for the
  list);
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
The lines of a row (phone test 2026-12-24, finding P2: with "1 Stück, 125 g"
the macros broke, E on a line of its own; user: "alle E sollen untereinander
stehen"): the first line has the name at the left and the amount at the right,
a brand stays below the name. The last line of the row has "F", "KH", "E" at
the left, in their columns, and the kcal at the right, below the amount. So the
amount takes no room from the macros: at text size 1.0 on 360 and 384 dp they
stand on one line, also beside "10 Stück, 1250 g" and "1.250 kcal" with
"F 7,5 KH 240 E 45". Totals too wide for that wrap as K64 says. A row without
a brand is no higher than one with a brand. "Nur noch … da" stands below the
kcal line. At large text the amount stays below the row, as before (K38).
The kcal of a row and of the button read with the thousands dot, "1.250 kcal"
and "Ins Tagebuch 1.345 kcal" (phone test 2026-12-24, finding P3).
Changed 2026-12-28 (K89, Stellen 2026-12-26, place 13): a row's kcal stand
in the amount bar under its picture, no longer "below the amount" or "at
the right, below the amount"; the amount stays at the right, "Nur noch … da"
below it.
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
When I tap an amount to change it, the old number is selected (K56). Amount
and kcal of a row end on one right edge (K59). A whole kilogram or litre
reads as K60 says.
(D) An own pack counted in pieces with a known piece weight reads "1 Stück,
55 g" when a whole number of pieces is taken, else grams (K24 (D), G9).
There is no "Planen" at the bottom; the button "Ins Tagebuch" stays fixed
there (S80; Fund F16: the eat page mock puts "Planen" at the top, so no
second button at the bottom).
A food in pieces without a known weight, e.g. "Eier", shows in the list as
"2 Stück" without kcal and stays out of the total. Typing more than the
stock holds shows "Nur noch 10 Stück da" above the number. Changing the
count takes exactly that many pieces from the stock (session decision
2026-12-24, user may object).
Phone only: no.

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
| "Produkt ersetzen" (the sheet, K68) | no, and no bar and no collecting (user 2026-12-24: "die suche ohne mehrfachauswahl") |
In every way in except the recipe search view, a hit that lacks kcal, fat,
carbs or protein shows the pencil instead of a plus, also where the way in
has no plus (S87, K19).
Phone only: no.

### K29 – A tap on a row opens the page for that one food
Source: S9; U12; S12; S77 (replaces S11), S78, S79, S82 for the parts
marked with them.
Given: the way in Essen or Vorrat.
When: I tap a row outside its plus.
Then: the page for that one food opens.
In Rezept, #940 does not change what a row tap does; in Kombinieren it does
not change it for brand hits. In Beleg a tap on a brand hit with all four
values gives it to the receipt line at once (K97, changed 2026-12-29). In "Produkt ersetzen"
a row tap is K71 (the form, its button "Ersetzen") and K72 (a generic food
opens a short question with "Ersetzen"; user 2026-12-24 "ich nehme c")
(round 4, 2026-12-24).
This criterion fixes nothing about that page; another session redesigns it
(U12).
A generic food that lies in the Vorrat and stands on top as an own pack while
I type is taken as the generic row is (S47, proposal 2026-12-22, user may
object; reason inventory GF6): without the product editor, and it stays a
generic food. The same holds for that food in "Zuletzt".
| Way in              | Tap on the own pack row "Apfel" (a generic food in the Vorrat) |
| ------------------- | -------------------------------------------------------------- |
| Beleg               | the line gets Apfel as the generic row would give it; no product editor |
| "Produkt ersetzen"  | the short question opens, as for the generic row, and only its "Ersetzen" replaces (K72; changed 2026-12-24, user "ich nehme c", was: the replace bar); no product editor. When the amount cannot be known (the Vorrat cannot be loaded, or the replaced item names no amount), "Ersetzen" asks "Wie viel Apfel?" first and never takes 1 Stück (K73) |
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
| the counter at 3, nothing collected              | the button "In Vorrat (3 Stück)"             |
| the counter at 3, something collected            | the button "Hinzufügen" (S78, K52)           |
| the right column of the values                   | for one piece: 73 kcal                       |
| tap "In Vorrat (3 Stück)"                        | the Vorrat holds Apfel once, 3 Stück         |
Foods with packages keep their page as it is.
Must not: 3 counted pieces saved as 3 packages.
While something is collected (S12): the page for that one food opens; its
main button reads "Hinzufügen" and it has no "Planen" (S78, S79, K52); the
amount I choose there joins the collection, and then the search shows again
with the bar. While nothing is collected the page is as today: "Ins
Tagebuch" enters at once (S78). If that food is already collected, its amount changes to the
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
does not count (S42). Under a searched code, a hit with other values than
the own pack opens its own page and joins as a product of its own (K51).
| Collected before | Row tapped, amount chosen                               | Collected after              | After "Ins Tagebuch"                      |
| ---------------- | ------------------------------------------------------- | ---------------------------- | ----------------------------------------- |
| Apfel 90 g       | brand hit "Skyr", its barcode in the Vorrat with 500 g left; 150 g | Apfel 90 g, own pack Skyr 150 g (count 2) | Vorrat: "350 g da"; one Skyr in the Vorrat, no second Skyr |
A tap on a hit that lacks a value opens the form to fill it in, as today
(K19). After "Erstellen" there, the page of the food opens; when I close
that page, the form is not lost: K55 (S82).
Scan: a scan never collects by itself, with or without a collection; it
shows the hits for the barcode, and a tap on one of them works as here
(S77, K51). Superseded: S11 (the scanned product joined by itself).
Phone only: no.

### K30 – "Ins Tagebuch" saves everything collected at once
Source: U2 ("Ins Tagebuch trägt direkt ein"); S19; S21; S25; mock 940 M2, M5, M6; proposal
2026-12-22 (criteria) for closing, an empty amount and a later day.
Given: in the way in Essen I collected Apfel 90 g and Reis, gekocht 160 g.
When: I tap "Ins Tagebuch" in the bar or in the list.
Then: both foods stand in the diary on the chosen day and meal, with these
amounts, and the search closes back to where I came from. A brand hit's
entry carries its product name, as today ("Apfel", not "Vergro"; S29).
From the list (S83, Fund F18, proposal 2026-12-23, user may object): I stay
on the list while it saves, and its button shows that it is saving; then
the search closes back to where I came from, without showing the search
page in between. The search with its keyboard does not show again, and the
bar does not count down. The same holds for "In den Vorrat" in the Vorrat
list (K37). How the button shows the saving is not fixed.
| I tap                          | While saving                                | After saving                     |
| ------------------------------ | ------------------------------------------- | -------------------------------- |
| "Ins Tagebuch 348 kcal" in the list, 3 foods, came from the diary | the list stays, the button shows it is saving | the diary, with all three |
| "In den Vorrat" in the list, 2 foods, came from the Vorrat | the list stays, the button shows it is saving | the Vorrat, with both |
Must not: the search page or its keyboard showing for a moment after the
tap in the list; the bar counting 3, 2, 1.
With one collected food, the plus and "Ins Tagebuch" are all it takes.
While an amount in the list is empty or 0, "Ins Tagebuch" cannot be tapped.
A plus still running is not lost (review 2026-12-25, proposal, user may
object): while the app still looks up the food of a plus or of a tapped
row (while collecting), for example whether a brand hit's barcode lies in
the Vorrat (S37), the save button cannot be tapped, in the bar and in the
list, also as "Einplanen" and "Planen" (K53), and in the Vorrat as "In den
Vorrat" (K37). As soon as the food has joined, or the lookup ended without
a food or failed, the button works again. Nothing new shows for it: no
spinner, no text.
| Collected, Essen                 | I do                                                        | Expected |
| -------------------------------- | ----------------------------------------------------------- | -------- |
| Apfel 90 g (the bar shows)       | the plus on the brand hit "Skyr" with a barcode; the Vorrat lookup still runs; I tap "Ins Tagebuch" in the bar | the tap does nothing; nothing is saved, the search stays |
| the same                         | the lookup ends, Skyr joins (count 2); I tap "Ins Tagebuch" | both Apfel and Skyr stand in the diary |
| the same                         | the lookup fails, Skyr joins as a new food (S58, count 2); I tap "Ins Tagebuch" | the button works again; Apfel and Skyr stand in the diary |
| Apfel 90 g                       | a plus whose lookup still runs, then at once the list opened; there "Ins Tagebuch" or "Planen" | cannot be tapped until the lookup ended; then the list holds both |
Must not: a save that starts while a plus still runs and leaves that food
neither in the diary nor collected, without a word.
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
| "Skyr" scanned (K51), then the plus on its own pack row; the Vorrat holds an opened pack 100 g left and a closed 500 g; 100 g (S37) | diary: Skyr 100 g; the opened pack is used up, the closed one stays: "500 g da" |
| brand hit "Skyr", its barcode not in the Vorrat, 150 g | diary: Skyr 150 g; Vorrat unchanged |
| a product, serving 37,5 g, 400 kcal per 100 g, 37,5 g (S64) | diary: 37,5 g, 150 kcal; the bar showed "150 kcal" |
| a food with 12,5 typed in the list (S64)   | diary: 12,5 g, not 13 g                    |
| a food with 2 Stück chosen on its page (S64) | the diary entry keeps "2 Stück"          |
The diary gets the exact amount, not rounded to whole grams; bar and diary
show the same kcal (S64, proposal 2026-12-22, user may object).
A brand hit, also one found by a scan, counts as the own pack when its
barcode lies in the Vorrat with something left (S37, proposal 2026-12-22,
user may object); under a searched code only when its values are the own
pack's, else it is saved as a new product (K51). In the Vorrat way in the plus still adds a new pack (K33). A Vorrat
pack that lacks kcal, fat, carbs or protein does not count (S42): the hit is
saved as a new product and the Vorrat stays unchanged.
After "Ins Tagebuch" with a collection, no question follows: neither "Rest
in den Vorrat?" nor "Auf die Einkaufsliste setzen?" (S25).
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
"Planen" in the list instead of "Ins Tagebuch", and "Einplanen" in place of
"Ins Tagebuch" when a later day is chosen: K53.
Phone only: whether the step from the list to the diary feels calm (Fund
F18).

### K31 – Leaving with something collected asks first
Source: S4; the confirm dialog `lib/core/widgets/CRITERIA.md` C6–C11 (like
the section "Rückfrage vor Datenverlust" above); proposal 2026-12-22 (coordinator), user may object,
for title, sentences and buttons.
Given: at least one food is collected.
When: I tap the back arrow of the search, or the phone's back.
Then: the confirm dialog opens with the title "Gesammeltes verwerfen?", the
deed button "Verwerfen" and the safe button "Weiter sammeln", in Essen and
in the Vorrat (Fund F19: "Weiter bearbeiten" wrapped to two lines on
384 dp; proposal 2026-12-23, user may object). Changed 2026-12-23: was
"Weiter bearbeiten". This is an exception to the leave guard row of
`lib/core/widgets/CRITERIA.md` C10, for this one dialog; the leave guards of
K7 and K8 keep "Weiter bearbeiten".
| Way in | Collected | Sentence                                                |
| ------ | --------- | ------------------------------------------------------- |
| Essen  | 3 foods   | "Wir tragen die 3 Lebensmittel nicht ein."              |
| Essen  | 1 food    | "Wir tragen das Lebensmittel nicht ein."                |
| Vorrat | 3 foods   | "Wir legen die 3 Lebensmittel nicht in den Vorrat."     |
| Vorrat | 1 food    | "Wir legen das Lebensmittel nicht in den Vorrat."       |
| What I do on the question                   | Expected                                                     |
| ------------------------------------------- | ------------------------------------------------------------ |
| tap "Verwerfen"                             | the search closes; nothing is saved                          |
| tap "Weiter sammeln", the scrim, or back    | the search stays open with everything still collected       |
Must not: the collection disappears without the question; an X on the
question; a button "OK", "Ja" or "Abbrechen"; "Weiter sammeln" on two lines
at text size 1.0 on 384 dp.
With enlarged text (above 1.0), where a word of a button does not fit half
the width, as "Verwerfen" at text size 2.0, the two buttons stand one above
the other, "Verwerfen" above "Weiter sammeln", each as wide as the question;
no word breaks inside. Otherwise they stand side by side as before (round 5,
B5, phone test
2026-12-24, finding N15: "Verwerfe-n"; proposal 2026-12-24, user may object).
The same holds for every confirm dialog of the app.
While "Ins Tagebuch" or "In den Vorrat" is saving, the back arrow and the
phone's back do nothing (S63, proposal 2026-12-22, user may object). Saving
waits only for the app's own storage, never for the server (as K32 without a
network). The same holds while "Planen" plans (K53).
Phone only: no.

### K32 – Saving fails: nothing is lost, nothing is doubled
Source: Errors rule; proposal 2026-12-22 (criteria).
Given: I collected three foods and tap "Ins Tagebuch" (or "In den Vorrat").
When: saving fails.
Then: a message shows, the page I tapped on stays open (the search when I
tapped the bar, the list when I tapped in the list, S83), and the foods
that were not saved stay collected with their amounts. Foods that were saved
leave the collection. Tapping the button again saves only the rest. The
message is the one of today.
| Tapped in | 3 foods; saved before the failure | Page after                                    |
| --------- | --------------------------------- | --------------------------------------------- |
| the bar   | only the first                    | the search with the bar, count 2, the message |
| the list  | only the first                    | the list with the two rows left, the message  |
Must not: the same food twice in the diary or the Vorrat after a retry; a
failure that looks like a success; raw error text.
A save cannot start while a plus or a row tap still looks up its food (K30;
review 2026-12-25, proposal, user may object), so no food is lost between
the plus and the save.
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
Phone only: no.

### K33 – In the Vorrat the plus takes the whole pack or one piece
Source: U5; U6; U7; S2; S22; U8; S3; mock 940 V1, V2, V3; #967 plan (proposal
part: a missing package size blocks until a weight is entered, #436) for a
product without size.
| Food (way in Vorrat)                           | Plus takes                         |
| ---------------------------------------------- | ---------------------------------- |
| "Skyr", pack of 500 g                          | 1 Packung, 500 g                   |
| an own pack "Skyr", 200 g left, pack of 500 g  | 1 Packung, 500 g (a new full pack) |
| an own pack "Skyr" without a package size, found by its code; the hit with that code has 500 g (K51) | 1 Packung, 500 g (proposal 2026-12-23, user may object) |
| the same own pack, found by the typed word "Skyr" | asks first (K36)                |
| two brand hits "Haferflocken", same values, packs of 380 g and 500 g, plus on both | 2 packs: 1 Packung, 380 g and 1 Packung, 500 g; each plus ticks alone (K51; proposal 2026-12-24, user may object) |
| Apfel (generic, medium piece 125 g)            | 1 Stück, 125 g                     |
| Banane (generic, one piece size 120 g)         | 1 Stück, 120 g                     |
| Birne (generic, pieces 145 g and 205 g, no medium) | 1 Stück, 145 g                 |
| Brot (generic, portion "1 Scheibe", the data gives no piece) | asks first (K36)     |
| Reis, gekocht (generic, portion 160 g, no piece) | asks first (K36)                 |
| Mehl (generic, no piece)                       | asks first (K36)                   |
| Reis, roh (generic, no piece)                  | asks first (K36)                   |
| a product without a package size              | asks first (K36)                   |
| "Lasagne Bolognese", Betty Bossi, 120 kcal, the source's size only "1pcs", no weight (a product without a package size, rule below) | asks first (K36): "Wie viel Lasagne Bolognese?"; never "1 Packung" |
| "Zuletzt" "Birne", Babylove, made only for eating (pack 190 g on the server, 100 g eaten; S81, K54) | asks first (K36): "Wie viel Birne?"; never "1 Packung, 100 g" |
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
The hits of a scanned barcode (K51) take the same as these rows; a scan in
the Vorrat never adds by itself (S77).

A size of "one piece" without a weight is no package size (round 5, A4;
user 2026-12-24 at the phone test, N11: "produkte ohne packungsgewicht
sollen nicht als stück angegeben werden. beispiel lasagne gescannt aber die
nährwerte fehlten -> da stand packung hat 1 stück."; the details proposal
2026-12-24 by the session, user may object; changed 2026-12-24: such a
hit took "1 Packung" with the plus and filled the form with "1 Stück").
A hit whose size from the source says only one piece ("1pcs") and that
names no weight has no known package size. It is then a product without a
package size everywhere, exactly as a hit whose source gives no size at all
("none" in K18). This holds also when the source gives the size as a
number and a unit apart: the number 1 with the unit "pcs", or the number 1
without a unit, and no weight (Review 2026-12-24, proposal, user may
object):
- the product form: the field "Packungsgröße" is empty, and it counts as
  missing and is named as missing, as for no size at all (K66, K73);
- the plus in the Vorrat asks "Wie viel …?" (K36, row above);
- the row shows no size and, in the Vorrat, nothing at the right end (K18, K50);
- a receipt line ("Bon-Zeile suchen") that gets it: the size is missing,
  so a weight on the line wins, and without one the line stays without a
  weight with the hint "Noch offen: Packungsgröße" (as K54 says for a food
  without a package size), never "1 Stück".
| Hit or input                                                                  | Package size        | Vorrat row      | Vorrat plus                      | Form "Packungsgröße" |
| ----------------------------------------------------------------------------- | ------------------- | --------------- | -------------------------------- | -------------------- |
| "Lasagne Bolognese", Betty Bossi, 120 kcal, size "1pcs", no weight            | none                | nothing at the right end (K50) | asks "Wie viel Lasagne Bolognese?" | empty, named as missing |
| the same Lasagne, found by a scan of its barcode (K51), in Essen or Vorrat   | none                | nothing at the right end | asks (Vorrat)                    | empty, named as missing |
| the same Lasagne without values, its pencil in Essen (K19)                    | none                | –               | –                                | empty, named as missing; never "1 Stück" |
| the same Lasagne picked for the receipt line "LASAGNE", 1 ×, no weight        | none                | –               | –                                | the line: "Noch offen: Packungsgröße" |
| a hit with size "1pcs" and the weight 400 g from the source                   | 400 g               | "400 g" at the right end (K50) | 1 Packung, 400 g                 | 400 g                |
| "Eier", brand hit, pack of 10 Stück                                           | 10 Stück            | "10 Stück" at the right end (K50) | 1 Packung, 10 Stück (above)      | 10 Stück             |
| a brand hit with size "6pcs"                                                   | 6 Stück (a real count, as "2pcs" to "9pcs") | "6 Stück" at the right end (K50) | 1 Packung, 6 Stück, no question, as for "Eier" | 6 Stück |
| "1 Stück" that I type myself into "Packungsgröße" in the form                 | 1 Stück, kept       | –               | –                                | 1 Stück, as typed    |
| generic "Apfel", piece 125 g                                                  | not a pack          | –               | 1 Stück, 125 g (above)           | –                    |
The amounts after "Produkt ersetzen" (K73) do not change by this rule.
Must not: "1 Stück" or "1 Packung" as the package size of a hit that names
no weight; the plus taking such a hit without asking. No word list decides
this (user rule): only the source's own size "one piece" without a weight.
Phone only: no.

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
| Reis, roh, 1000 g            | "1 kg" (K60; was "1000 g")   |
| Mehl, 1250 g                 | "1250 g" (K60)               |
A tap on the amount opens a sheet to change it; "Übernehmen" takes the new
amount. The old number in its field is selected (K56). For a pack the sheet changes the number of packs, without a switch;
it is an input sheet (I1): the field with the number and "Übernehmen"
beside it, the sheet on top of the keyboard.
Phone only: no.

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
When the sheet opens, the old number is selected (K56).
Phone only: no.

### K36 – The plus asks for the amount of a food without pack or piece
Source: U8 ("Ja, nachfragen"); S3; mock 940 V3; proposal 2026-12-22
(criteria) for drinks; the input sheet `lib/core/widgets/CRITERIA.md` I1
for where field and main button stand. Where the mock V3 differs from I1
(it shows the main button full width below the choices), I1 wins: session
decision 2026-12-22, user may object. S78 for the word "Hinzufügen" (Fund
F5: one word for one thing; proposal 2026-12-23, user may object); S84 for
a tap on a choice (Fund F21, proposal 2026-12-23, user may object).
Changed 2026-12-23: the main button was "Dazunehmen", and a tap on a choice
only filled the field.
The sheet is an input sheet (I1): the field and the main button
"Hinzufügen" beside it, the sheet on top of the keyboard; the choices
"500 g" and "1 kg" stay in the sheet.
Given: I am in the way in Vorrat and typed "Mehl".
When: I tap the plus on the generic food Mehl.
Then: a sheet asks "Wie viel Mehl?" with a number field in g, the choices
"500 g" and "1 kg", and the button "Hinzufügen". "Hinzufügen" cannot be
tapped while the field is empty or 0.
A tap on a choice collects the food at once with that amount and closes the
sheet; the field is for other amounts.
| I do                       | Collected     |
| -------------------------- | ------------- |
| tap "1 kg"                 | Mehl, 1000 g, at once; the sheet closes |
| tap "500 g"                | Mehl, 500 g, at once; the sheet closes  |
| type 750, "Hinzufügen"     | Mehl, 750 g   |
| close the sheet            | nothing       |
For a food per 100 ml the field is in ml and the choices are "500 ml" and
"1 l"; a tap on "1 l" collects 1000 ml at once.
Must not: "Dazunehmen" on this sheet.
The question names the food as its row shows it (S40, proposal 2026-12-22,
user may object): "Wie viel Reis, gekocht?", "Wie viel Brot?". For a brand
hit the question still names the product name, not the brand: the row
"Aurora" for the product "Weizenmehl" asks "Wie viel Weizenmehl?" (S29).
In the way in Essen the plus never asks (K23).
With a typed amount in the food's unit ("mehl 1kg", "skyr 200 g" for an own
pack without a package size, "olivenöl 500 ml" for a brand hit without a
size) the plus does not ask: it takes the typed amount (K62, K50; Review
2026-12-24, proposal, user may object).
The sheet also asks for a food made only for eating, which has no package
size (S81, K54): "Wie viel Birne?" for "Zuletzt" "Birne", Babylove.
Phone only: no.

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
At text size 1.0 and 2.0, on phones 360, 384 and 411 dp wide (384 dp: the
user's phone, Fund F6), in light and dark:
- the start, a typed search, the bar, both lists and the sheets show no
  overflow;
- names, kcal, the macro values, the stock text and the amounts at the
  right end show in full; a long name wraps to more lines; how the hit row
  holds at small widths and at large text is K86 and K87 (changed
  2026-12-24, Zeile K2: was "the values may move below it", mock C-Gross);
- in the bar the count, the amount and the button stay whole; the name in
  line 1 wraps and shows in full, the amount never splits (K24; changed
  2026-12-25, review, user rule 2026-12-17 "A: ganz zeigen"; was: cut with
  "…" so line 1 stays one line, S89); with the keyboard open at text size 2.0
  the bar is one line (K24, S72);
- the top row of the diary list (K26, K53) cuts nothing, as inventory K59
  says for the eat page;
- the plus stays beside its row and is never pushed off the screen;
- the search field and the scan button stay visible and usable.
Phone only: whether a large-text row still reads well.

### K39 (Look) – Light and dark
Source: mock 940 C-Hell (light) and C-Hafer (dark); Look rules.
Every screen of this section works in light and dark mode. The macro numbers
keep their fixed colours in both, and the stock text keeps the accent
colour. The kcal bar of a hit row takes its colours from the theme, with a
contrast of at least 4.5 : 1, also in the user's own colours, as
`lib/core/widgets/CRITERIA.md` L4 says (proposal 2026-12-24 (Zeile K2), user may
object).
Phone only: contrast and how it looks.

### K40 (Look) – Tap targets and screen reader labels
Source: Look rules (48 by 48, labels on icon buttons); mock 940 labels in
M2, M5, M6, V1, V2, V3, C-Brot.
Every plus, check mark, pencil (K19), "x", amount, the left part of the bar,
the bar's button, the back arrows and the scan button have a tap area of at
least 48 by 48. The pencil's screen reader label names the row; its words
are not fixed by a source (proposal 2026-12-23 (criteria): "<row>
ergänzen", e.g. "Energydrink ergänzen", user may object).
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
The labels of plus, check mark and pencil name the row without any amount
("Vergro dazunehmen", "Vergro ist dabei", "Vergro ergänzen"). Superseded
(Zeile K2, 2026-12-24): the title read with the size behind the name ("Vergro ·
1 kg"); no size stands there any more.
(D) The screen reader reads an amount as it shows, also "1 Stück, 55 g"
(K24 (D), G9); the label "Menge Frische Eier ändern" does not change.
| back arrow of the list            | "Zurück zur Suche"           |
| back arrow of the search          | "Zurück"                     |
The plus label names the food as its row shows it ("Bauernbrot dazunehmen",
"Vergro dazunehmen").
What the screen reader reads for a hit row (changed 2026-12-24 for the Zeile K2
row, K85; the order is the user's, "nutzer soll sofort mit der verpackung
vergleichen können und da steht kcal, fett, kh, eiweiß"; the words and the
rest proposal 2026-12-24 (Zeile K2), user may object): the row is read once, as
one text, in this order: the name, the kcal, "Fett", "Kohlenhydrate",
"Eiweiß" with their values, the amount at the right end of the second line
(K50), the stock text. The letters "F", "KH", "E" and the picture are not
read on their own, the kcal bar does not read its text a second time
(`lib/core/widgets/CRITERIA.md` L7), and what a row does not show is not
read. The line above a group ("für 200 g") is not part of the row: a row
converted for a typed amount reads its amount as "für 200 g", a row whose
unit does not fit reads "je 100 ml" (K50, K62). Where the plus takes less
than typed (Essen, K50, P1), the row reads "für 200 g" after the values,
then the amount at the right end as it shows: "Skyr, 126 kcal, Fett 0,4,
Kohlenhydrate 8, Eiweiß 22, für 200 g, 100 g, 100 g da" (proposal
2026-12-24, user may object). The plus, the check mark
and the pencil keep their own labels (above).
| Way in, typed | Row                                                    | Read as |
| ------------- | ------------------------------------------------------ | ------- |
| Essen         | "Apfel", 58 kcal, F 0,5, KH 11,7, E 0,4, plus takes 90 g | "Apfel, 58 kcal, Fett 0,5, Kohlenhydrate 11,7, Eiweiß 0,4, 90 g" |
| Vorrat        | "Speisequark Magerstufe", 68 kcal, F 0,2, KH 4,1, E 12, pack 500 g, 1,5 kg da | "Speisequark Magerstufe, 68 kcal, Fett 0,2, Kohlenhydrate 4,1, Eiweiß 12, 500 g, 1,5 kg da" |
| Vorrat        | generic "Mehl" (the plus asks, nothing at the right end) | "Mehl, 348 kcal, Fett 1, Kohlenhydrate 72, Eiweiß 10" |
| Essen, "200g apfel" | "Apfel" converted, 116 kcal, F 1, KH 23,4, E 0,8 | "Apfel, 116 kcal, Fett 1, Kohlenhydrate 23,4, Eiweiß 0,8, für 200 g" |
| Essen, "200g apfel" | "Edeka", 39 kcal per 100 ml (unit does not fit)  | "Edeka, 39 kcal, Fett 0,1, Kohlenhydrate 9, Eiweiß 0,1, je 100 ml" |
| Essen, "2 kg apfel" | "Apfel", 1.160 kcal, F 10, KH 234, E 8           | "Apfel, 1.160 kcal, Fett 10, Kohlenhydrate 234, Eiweiß 8, für 2 kg" |
| Essen         | "Energydrink", 42 kcal, no fat value (K19)             | "Energydrink, 42 kcal, Nährwerte fehlen" |
| Essen         | "Energydrink", no kcal value (K19)                     | "Energydrink, Nährwerte fehlen" |
| Essen, "200g apfel" | "Apfelchips", 42 kcal per 100 g, no fat value (K19) | "Apfelchips, 84 kcal, Nährwerte fehlen" |
| Essen, "200g apfel" | "Apfelchips", 42 kcal per 100 ml, no fat value (unit does not fit) | "Apfelchips, 42 kcal, Nährwerte fehlen, je 100 ml" |
Must not: the kcal or an amount read twice; "F", "KH" or "E" read as
letters.
Superseded (Zeile K2, 2026-12-24): "116 kcal für 200 g" read as one item beside
the row (round 4, A1).
Changed 2026-12-28 (K88, proposal 2026-12-28, user may object): every row
reads the reference of its bar right after its kcal ("58 kcal je 100 g",
"116 kcal für 200 g", "39 kcal je 100 ml"), and no longer at the end; the
rows of the table above read so.
The plus on the converted row is still read "Apfel dazunehmen".

### K41 (Look) – A long name wraps, the kcal stay at the top right
Retired 2026-12-24: the kcal no longer stand at the top right and no size
stands behind the name (user 2026-12-24, "nehmen k2"); how a long name
wraps in the new row is K86. The text below is kept for the record.
Source: Session 2026-12-22, pictures of the built page, user may object.
At text size 1.0, a row with a long name, such as "Zarte Haferflocken
Kleinblatt Bio", wraps the name to a second line. Its kcal stay at the top
right, on the first line of the name, aligned with the kcal of the other rows.
At large text (2.0) the kcal may stand below the name, as in mock C-Gross
(K38).
(A2) The package size behind the name ("Vergro · 1 kg", K50) is part of
the name's text: it wraps with the name and never pushes the kcal off the
top right (round 4: "Lange Namen brechen um wie heute"; proposal
2026-12-24, user may object). The size itself ("1 kg") is not split over
two lines.

### K42 (Look) – A drink says size or stock, a dot, "je 100 ml"
Retired 2026-12-23: the user wants no "· je 100 ml" after the amount (Fund
F7: "da steht ml extra dahinter. soll nicht. schreib oben je 100g/ml und
schreib einfach ml hin"). What a drink's row shows at its right end is now
K50 ("600 ml da"; (A2) the size "1,5 l" moves behind the name in the Vorrat
way in, and the single "ml" goes, user 2026-12-24: "wieso steht bei booster
ml aber nichts davor?").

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
| the camera is open (K92)                 | neutral, as an "x"                 |
Changed 2026-12-29 (#350, K95): where nothing was found, "Selbst eintragen"
is green too, also while something is collected.
Otherwise, while something is collected, "Ins Tagebuch" or "In den Vorrat" is the only
green button at the bottom and top of the page.

### K47 (Look) – At large text the kcal stand below the name
Retired 2026-12-24: the kcal stand in the bar below the picture at every
text size (user 2026-12-24, "nehmen k2"); large text is K87. The text
below is kept for the record.
Source: Session 2026-12-22, S49, user may object.
Above text size 1.3, the kcal of every row of the search page stand below the
name, also beside a short name such as "Brot". This settles the "may" of K38
and K41.

### K48 (Look) – An empty "Zuletzt" is one quiet line
Source: Session 2026-12-22, S48, user may object.
Given: the field is empty and "Zuletzt" has no food. The heading "Zuletzt"
and "je 100 g/ml" do not show (K12 shows them above foods). (Changed
2026-12-28, K88: "je 100 g/ml" no longer shows at all; the heading
"Zuletzt" still does not show here.)
| State                  | In place of the list                                     |
| ---------------------- | -------------------------------------------------------- |
| nothing collected      | only "Hier erscheinen später deine letzten Lebensmittel." |
| something is collected | nothing at all                                           |
The line is quiet (muted text). In English: "Your latest foods will show up
here."

### K49 (Look) – The hints "Essen suchen" and "Vorrat auffüllen" stand on one line
Source: Session 2026-12-22, pictures of the built page, user may object;
Fund F6 (the user's phone is 384 dp wide, both hints wrapped there; proposal
2026-12-23, user may object). Changed 2026-12-23: was 411 dp and only the
Essen hint. Changed 2026-12-24: user, "Essen suchen, Vorrat auffüllen" (were
"Was hast du gegessen?" and "Was kommt in den Vorrat?", too long for one
line).
At text size 1.0 on a phone 384 dp wide, the hint of the empty field stands
on one line, in the way in Essen ("Essen suchen") and in the Vorrat
("Vorrat auffüllen"). The word "Scannen", the microphone,
the tap targets of 48 by 48 and the text size stay. The shorter sentences are
these, never a smaller font. On 360 dp the hint may wrap.
Must not: a smaller text size for the hint.
Phone only: no (a test at 384 dp checks it).

### K50 – What stands at the right ends of a hit row
Changed 2026-12-24 (Zeile K2; user 2026-12-24, "nehmen k2", picture
`bilder/Kcal-am-Bild.png`, middle and right column; the user's words: "dann
können wir den platz neben dem + / haken für was anderes neutzen", "b2 aber
mit kcal statt packung"; note `zeile-k2.md`: "Im Vorrat die Packungsgröße
(„500 g", „10 Stück", bei Losem „1 Stück"), in Essen die Portion („90 g",
„100 ml", „1 Stück")"): the stock text moves to the right end of the first
line; the right end of the second line shows what the plus takes; the
package size moves back from behind the name to that place.
Superseded (Zeile K2, 2026-12-24): the stock text at the right end of the second
line; the package size behind the name, "Vergro · 1 kg", in the name's text
style (round 4 A2, round 5 A5); "after A2 the right end shows the stock
text or nothing". Still valid: no single "ml", no "je 100 g" or "je 100 ml"
in a row without a typed amount (A2); in Essen never a package size (Fund
F11); sizes read as K18 and K60 say (round 5 B2, B3); "1pcs" without a
weight is no size (K33, round 5 A4).
Source: as above; S81, S87 and Fund F7, F11 (`auftrag-runde-3.md`, section
B); K23, K33, K36, K62 for what the plus takes; the rows marked (P) are
proposal 2026-12-24 (Zeile K2), user may object.
Holds for the rows of "Zuletzt", of the card on top (own packs, generic
foods), of "Bestimmte Marke" and of a scanned barcode (K51), in every way
in except the recipe search view (K9, K44: its rows keep their look). The
"Produkt ersetzen" sheet uses the same row (K68). K12, K15 to K20, K23,
K33, K54 and K62 point here.

**Right end of the first line**: the stock text ("1,5 kg da", K16), in the
accent colour, beside the first line of the name. A row whose food lacks
kcal, fat, carbs or protein shows none (S87, K19); with a typed amount whose
unit does not fit the food, none either (K16, K62). Else nothing.

**Right end of the second line**, in bold (picture: "kräftig"):
*what the plus takes*. The reading (user 2026-12-24, note `zeile-k2.md`):
this amount is not the package size and not the amount the values are for;
it is the amount one tap on the plus collects. The values stay per 100 g
or 100 ml, as the line "je 100 g/ml" above the group says, or for the typed
amount under "für 200 g" (K62). So the portion "90 g" in Essen does not
break K50's earlier rule "no package size in Essen" (Fund F11): it is the
portion the plus takes (K23), not the pack.
One rule, read from the top; the first row that fits wins:
| Case                                                         | Essen                                    | Vorrat                                   | Beleg, Kombinieren, "Produkt ersetzen" (no plus, K28) |
| ------------------------------------------------------------ | ---------------------------------------- | ---------------------------------------- | ------------------------------------------- |
| the food lacks kcal, fat, carbs or protein (K19)             | nothing; but "je 100 ml" or "je 100 g" when its kcal are known and its unit does not fit a line "für …" above it (K19) | the same as Essen                        | its package size when known (P), else nothing |
| a row whose unit does not fit the typed amount, in a group under a line "für …" (K62); under "je 100 g/ml" this row does not apply | "je 100 ml" or "je 100 g" (P)            | "je 100 ml" or "je 100 g" (P; only in the card under "für …") | – (no typed amount there, K62)              |
| a typed amount the row is converted for (K62)                | the typed amount, "200 g"; but where the packs the plus takes from hold less than the typed amount (an own pack, or a brand hit that counts as it, S37), what the plus takes, written as without a typed amount: "1 Stück", "3 Stück" for a food counted in pieces with a piece weight, else the weight, "100 g" (user 2026-12-24, "Ja, ändern", phone test finding P1; was: the typed amount also there, P). The own pack counted in pieces without a piece weight stays "200 g" | the typed amount, "500 g" (also an own pack whose plus takes a new pack, P) | – |
| a row without a known package size, under "je 100 g/ml", and a typed amount in its unit: the plus takes the typed amount without asking (K62, K36) (Review 2026-12-24, proposal, user may object) | – (covered by the rows above)            | the typed amount, "200 g"; the values stay per 100 | –                                           |
| the plus opens a page or asks the amount (K23 S59, K36), also a brand hit without a barcode whose plus opens the form in the Vorrat (Review 2026-12-24, proposal, user may object) | nothing                                  | nothing                                  | –                                           |
| else                                                         | what the plus takes (K23), read as the bar reads it (K24 (D)) | what the plus takes (K33): the package size, or "1 Stück" | its package size when known (K18), else nothing (P) |
With the check mark (collected) the right end keeps the amount it showed
before; a change of the amount in the list does not change the row; the
bar and the list show the collected amount (P).
| Way in | Row                                                               | First line, right end | Second line, right end |
| ------ | ----------------------------------------------------------------- | --------------------- | ---------------------- |
| Essen  | generic "Apfel" (portions 90 g, 125 g, 165 g)                    | nothing               | "90 g"                 |
| Essen  | generic "Milch, 3,5 % Fett", portion 150 ml                      | nothing               | "150 ml"               |
| Essen  | brand hit "Booster Exotic", 330 ml, no serving, per 100 ml        | nothing               | "100 ml"               |
| Essen  | brand hit "Lasagne Bolognese", no serving, per 100 g             | nothing               | "100 g"                |
| Essen  | brand hit "Birne", Dole, pack 460 g, serving 150 g               | nothing               | "150 g" (never "460 g", Fund F11) |
| Essen  | own pack "Skyr", serving 150 g, 500 g left                       | "500 g da"            | "150 g"                |
| Essen  | own pack "Skyr", serving 150 g, 100 g left                       | "100 g da"            | "100 g" (at most what is left, S19) |
| Essen  | own pack, no serving, per 100 g, 60 g left                       | "60 g da"             | "60 g"                 |
| Essen  | own pack "Speisequark Magerstufe", 1,5 kg left, no serving       | "1,5 kg da"           | "100 g"                |
| Essen  | own pack "Bunte Eier", 9 Stück da, piece 55 g, serving 55 g      | "9 Stück da"          | "1 Stück" (as the bar, K24 (D)) |
| Essen  | own pack "Brötchen", 4 Stück da, no piece weight (the plus opens its page, S59) | "4 Stück da" | nothing          |
| Essen  | brand hit "Skyr" whose barcode lies in the Vorrat, 100 g left, serving 150 g (S37) | nothing (P: the brand row has no stock text; it does not stand when the own pack stands, S33) | "100 g" |
| Essen  | "Zuletzt" "Birne", Babylove, made only for eating, serving 100 g (S81, K54) | nothing  | "100 g"                |
| Essen  | "Zuletzt" "Milch", Weihenstephan, 231 ml left, no serving         | "231 ml da"           | "100 ml"               |
| Vorrat | brand hit "Skyr", pack 500 g, with a barcode                      | nothing               | "500 g"                |
| Vorrat | brand hit "Skyr", pack 500 g, without a barcode (the plus opens the form; Review 2026-12-24, proposal, user may object) | nothing | nothing |
| Beleg, Kombinieren, "Produkt ersetzen" | the same hit without a barcode (no plus) | nothing      | "500 g"                |
| Vorrat | own pack "Speisequark Magerstufe", pack 500 g, 1,5 kg left        | "1,5 kg da"           | "500 g" (a new full pack, K33) |
| Vorrat | own pack "Milch", pack 1 l, 231 ml left                           | "231 ml da"           | "1 l"                  |
| Vorrat | brand hit "Eier", pack of 10 Stück, 9 Stück in the Vorrat as own pack | "9 Stück da"      | "10 Stück"             |
| Vorrat | generic "Apfel" (medium piece 125 g)                              | nothing               | "1 Stück"              |
| Vorrat | own pack "Apfel" (the generic food, 3 Stück left, S53)            | "3 Stück da"          | "1 Stück"              |
| Vorrat | generic "Mehl", "Reis, roh", "Reis, gekocht" (the plus asks, K36) | nothing               | nothing                |
| Vorrat | brand hit "Olivenöl", no size (the plus asks)                     | nothing               | nothing                |
| Vorrat | brand hit "Lasagne Bolognese", size "1pcs", no weight (K33 A4)    | nothing               | nothing                |
| Vorrat | "Zuletzt" "Birne", Babylove, made only for eating (K54)           | nothing               | nothing                |
| Vorrat | "Zuletzt" "Skyr", a pack of 500 g eaten up (K54)                  | nothing               | "500 g"                |
| Vorrat | two brand hits "Haferflocken", same values, 380 g and 500 g (K51) | nothing               | "380 g"; "500 g"       |
| Vorrat | brand hit "Booster", source size "0,33 l" (K18, B2)                | nothing               | "330 ml"               |
| Vorrat | brand hit "Reis", source size "1000 g" (K60)                      | nothing               | "1 kg"                 |
| Vorrat | brand hit "Energydrink", 330 ml, no fat value (K19)               | nothing               | nothing                |
| Beleg  | own pack "Skyr", pack 500 g, 300 g left                           | "300 g da"            | "500 g"                |
| Beleg  | brand hit "Haferflocken", Kölln, 500 g                            | nothing               | "500 g"                |
| Beleg  | generic "Apfel"                                                   | nothing               | nothing                |
| Beleg  | brand hit "Energydrink", 330 ml, no fat value (K19)               | nothing               | "330 ml" (P)           |
| Kombinieren | brand hit "Toastbrot", Golden Toast, 500 g                   | nothing               | "500 g"                |
| "Produkt ersetzen" | own pack "Apfelmus", pack 710 g, 710 g left (K70)     | "710 g da"            | "710 g"                |
| "Produkt ersetzen" | "Zuletzt" "Birne", Babylove, made only for eating (K54) | nothing             | nothing                |
With a typed amount (K62; the user's picture, right column: "„1 kg"
getippt", "für 1 kg", Mehl "3.480 kcal" with "1 kg"):
| Way in | Typed          | Row                                                       | First line, right end | Second line, right end |
| ------ | -------------- | --------------------------------------------------------- | --------------------- | ---------------------- |
| Vorrat | "mehl 1kg"     | generic "Mehl", converted, "3.480 kcal"                   | nothing               | "1 kg"                 |
| Vorrat | "mehl 1kg"     | own pack "Erdnussmus", 1,5 kg left, per 100 g, converted  | "1,5 kg da"           | "1 kg" (P; its plus takes a new pack, K62) |
| Essen  | "200g apfel"   | generic "Apfel", converted, "116 kcal"                    | nothing               | "200 g"                |
| Essen  | "200g apfel"   | own pack "Apfel", 3 Stück da at 125 g (375 g, enough), converted | "3 Stück da"   | "200 g"                |
| Essen  | "200g apfel"   | own pack "Apfel", 1 Stück da at 125 g, converted "116 kcal" (the plus takes 1 Stück, 125 g) | "1 Stück da" | "1 Stück" (P1; was "200 g") |
| Essen  | "400g apfel"   | own pack "Apfel", 3 Stück da at 125 g, converted "232 kcal" (the plus takes 3 Stück, 375 g) | "3 Stück da" | "3 Stück" (P1) |
| Essen  | "skyr 200 g"   | own pack "Skyr", 100 g da, converted "126 kcal" (the plus takes 100 g) | "100 g da" | "100 g" (P1; was "200 g", P) |
| Essen  | "skyr 200 g"   | own pack "Skyr": an opened pack with 100 g, a closed one with 500 g (the plus takes 200 g from the closed one, K62) | "600 g da" | "200 g" (enough left) |
| Essen  | "skyr 200 g"   | brand hit "Skyr" whose barcode lies in the Vorrat with 100 g left (S37), converted "126 kcal" (the plus takes 100 g) | nothing | "100 g" (P1) |
| Essen  | "200 g brötchen" | own pack "Brötchen", 4 Stück da, no piece weight (the plus opens its page, S59) | "4 Stück da" | "200 g" (unchanged by P1) |
| Vorrat | "apfel 500 g"  | own pack "Apfel" (the generic food), 1 Stück da            | "1 Stück da"          | "500 g" (unchanged: P1 holds only in Essen; the plus adds 500 g, K62) |
| Essen  | "200g apfel"   | brand "Apfelsaft", Edeka, per 100 ml (unit does not fit)  | nothing               | "je 100 ml" (P)        |
| Essen  | "200g milch"   | own pack "Milch", 600 ml da (unit does not fit)           | nothing (K16)         | "je 100 ml" (P)        |
| Essen  | "apfel 200 ml" | generic "Apfel" in a group with no fitting row ("je 100 g/ml" above) | nothing    | "90 g" (as without a typed amount) |
| Vorrat | "skyr 200 g"   | brand hit "Skyr", Ehrmann, pack 450 g ("je 100 g/ml" above) | nothing             | "450 g"                |
| Vorrat | "skyr 200 g"   | own pack "Skyr", no package size, no generic food in the card ("je 100 g/ml" above), values per 100 g | its stock text | "200 g"; the plus takes Skyr, 200 g, without a question (Review 2026-12-24, proposal, user may object) |
| Vorrat | "olivenöl 500 ml" | brand hit "Olivenöl", per 100 ml, no size ("je 100 g/ml" above) | nothing          | "500 ml"; the plus takes 500 ml (Review 2026-12-24, proposal, user may object) |
| Vorrat | "olivenöl 500 ml" | brand hit "Olivenöl", per 100 ml, pack 750 ml, beside it    | nothing               | "750 ml"; the plus takes 1 Packung, 750 ml |
Superseded (Review 2026-12-24): a row without a package size under
"je 100 g/ml" showing nothing at its right end while its plus takes the
typed amount (an earlier reading after Fund G7).
Lines above the groups without a typed amount (user 2026-12-23, Fund F7;
round 4 A2), unchanged:
| Group             | Line at its right                     |
| ----------------- | ------------------------------------- |
| "Zuletzt"         | "je 100 g/ml"                         |
| the card on top   | "je 100 g/ml"                         |
| "Bestimmte Marke" | "je 100 g/ml"                         |
With a typed amount: K62 (A1).
Must not: a package size at the right end of a row in Essen; a package size
behind the name; "· je 100 ml" after an amount; "je 100 g", "je 100 ml" or
a single "ml" in a row without a typed amount; an amount at the right end
of a row whose plus asks or opens a page; the stock text in the second line.
Phone only: whether the bold amount reads as "what the plus takes" (the
user chose the picture).
Changed 2026-12-28 (K88, Indikator 2026-12-26): the lines above the groups
("je 100 g/ml", "für …") are gone; the values are per 100 or for the typed
amount as each row's comparison bar says. A row whose unit does not fit a
typed amount shows at its right end what its plus takes (the row "else"),
and nothing when it lacks a value; no longer "je 100 ml" or "je 100 g"
(proposal 2026-12-28, user may object). The table rows with "je 100 ml"
(P) read so.

### K51 – A scan shows the hits for its barcode; it never collects by itself
Source: S77 (user 2026-12-23, Fund F25: "ne, es soll bei beiden das produkt
zum auswählen kommen. und wenn es mehrere zu einem barcode gibt, dann auch
mehrere (also wenn die nährwerte sich unterscheiden). vor allem beim vorrat
ist es doch wichtig dass man das richtige produkt hunzufügt"); replaces S11;
Barcode lookup rule (unchanged); S33, S37 for the own pack.
Holds in the ways in Essen and Vorrat, with and without something
collected. The recipe search keeps what a scan does there today (not raised
by the user); Beleg, Kombinieren and "Produkt wechseln" are not changed by
S77. Changed 2026-12-29 (#350): in Beleg the hits of a code come from every
source too, and a tap on one is K97. Changed 2026-12-24 (round 4, K70, K74): in "Produkt ersetzen" a scan
shows the hits for its code as here, without a plus and without the item
being replaced; nothing is replaced before "Ersetzen".
Given: I tap "Scannen" and the camera reads the code 4012345678901.
Then: the code stands in the search field, and the page shows the hits for
that code, as for a typed search (K14): an own pack on top, the other
products below. Nothing is collected and nothing is saved. I pick with the
plus (K22, K23, K33) or by a tap on the row (K29).
| The code is known as                                                     | Page shows                                                         |
| ------------------------------------------------------------------------ | ------------------------------------------------------------------ |
| one product, "Cola Zero", 0 kcal, all values known                       | one row "Cola Zero" with its plus; nothing collected               |
| two products: from the yamt catalog 42 kcal, from the search server 45 kcal | two rows, one for each                                          |
| both "Cola Zero": from the yamt catalog 42 kcal, from the search server 45 kcal; no own pack has the code; plus on both | two rows; each plus counts and ticks alone; count 2, both on the list with their own values (proposal 2026-12-24, user may object) |
| two products with the same kcal, fat, carbs and protein, names "Energy" and "Energy Drink" | one row                                    |
| "Skyr", Milbona, which lies in the Vorrat with 300 g left (Essen); the hit has the same values | the own pack "Skyr Milbona" "300 g da" on top; the hit not again below (S33); its plus takes from the Vorrat (S37) |
| the same, way in Vorrat                                                  | the own pack "Skyr Milbona" on top; its plus adds a new full pack, 1 Packung, 500 g (K33) |
| "Skyr", Milbona, in the Vorrat with 300 g left (61 kcal); the search server knows the code with 65 kcal | the own pack "Skyr Milbona" on top, and below it the hit with 65 kcal |
| "Skyr", Milbona, in the Vorrat without a package size; the hit with the same code has 500 g (way in Vorrat) | the own pack on top; its plus adds 1 Packung, 500 g, the size of the hit |
| one product without values ("Energydrink", name and barcode only), nothing else | its row with "Nährwerte fehlen" and the pencil (K19); a tap opens the form with name and barcode, as today |
| "Energydrink" without values from one source, and with all four values from another | only the row with the values |
| "Energydrink" without values from the search server; an own pack "Energydrink" with all values | only the own pack |
| nothing: every source answered and none knows the code                   | "Keine passenden Produkte gefunden." with "Mit KI schätzen" and "Selbst eintragen" below it, as for a typed word (K13, S26); the form does not open by itself; "Selbst eintragen" opens the form with 4012345678901 as the barcode, not as the name (proposal 2026-12-23, user may object) |
| nothing, a source could not be reached                                   | as today (Barcode lookup rule): the offline message, not "unknown" |
Two products count as the same when kcal, fat, carbs and protein are the
same (S77: "wenn die nährwerte sich unterscheiden"); the row that shows is
the first in the order of the search (proposal 2026-12-23 (criteria), user
may object).
The rules for a searched code (proposal 2026-12-23, user may object):
- Title: an own pack found by its code is titled like a hit, name and brand
  ("Skyr Milbona"), not by K15's rule for a typed word.
- Own pack against S33: a hit for the code whose kcal, fat, carbs or protein
  differ from the own pack's stands below the own pack (user 2026-12-23,
  Fund F25: "wenn es mehrere zu einem barcode gibt, dann auch mehrere (also
  wenn die nährwerte sich unterscheiden)"). A hit with the same values does
  not stand there again. For a typed name S33 stays as it is.
- Such a hit with other values is a product of its own, not the own pack
  (against S37; for typed words S37 stays as it is). In Essen its plus
  collects it with its own values and takes nothing from the Vorrat; the own
  pack's plus takes from the Vorrat (S37). Each plus counts and ticks alone,
  also when name and brand are the same, so both can be on the list. In the
  Vorrat its plus adds a new pack with its own values. Saving treats it as a
  new product (K16, K30).
  | Essen; own pack "Skyr Milbona", 61 kcal, 300 g da; below it the hit "Skyr Milbona", 65 kcal | Collected | After "Ins Tagebuch" |
  | ------------------------------------------- | ------------------------------------------- | -------------------- |
  | plus on the hit (serving 150 g)             | count 1: the hit, 150 g at 65 kcal per 100 g; the hit ticked, the own pack not | diary: Skyr 150 g at 65 kcal per 100 g; Vorrat still "300 g da" |
  | then also the plus on the own pack          | count 2: the hit 150 g and the own pack 150 g; both ticked | diary: both; Vorrat "150 g da" (only the own pack's 150 g taken) |
- Two hits of one code with other values are two products also when no own
  pack has the code: each plus counts and ticks alone, also with the same
  name and brand, so both can be on the list (proposal 2026-12-24, user may
  object; row "both Cola Zero" above).
- A hit that lacks one of the four values does not show when another row
  for the same code has all four (an own pack or a hit). Alone it shows with
  "Nährwerte fehlen" (K19). An own pack that lacks a value still shows
  (S46).
- An own pack without a package size takes the size of the hit with the
  same code for a new pack in the Vorrat (1 Packung, 500 g; K33): the first
  hit in the order of the search that has this code and a package size. A typed
  name does not do this; there K33 asks as before (K36).
Two products with the same values but different package sizes (380 g and
500 g) stand as two rows in the Vorrat, where the plus takes the whole pack,
and as one row in Essen, where no size shows (K50) (proposal 2026-12-23,
user may object), as for typed hits (K17, S14).
| Way in | Code known as "Haferflocken" 380 g and 500 g, same values | Rows |
| ------ | --------------------------------------------------------- | ---- |
| Essen  | both                                                      | 1    |
| Vorrat | both                                                      | 2: "380 g" and "500 g" at the right end of the second line (K50; Zeile K2 2026-12-24, was behind the name) |
In the Vorrat the two are two packs: each plus counts and ticks alone, for a
searched code and for typed words, so both can be collected (proposal
2026-12-24, user may object; K33).
| Vorrat, I tap                      | Collected                                        |
| ---------------------------------- | ------------------------------------------------ |
| the plus on "380 g"                | count 1: 1 Packung, 380 g; only "380 g" ticked   |
| then the plus on "500 g"           | count 2: 1 Packung, 380 g and 1 Packung, 500 g; both ticked |
The merging of equal values and the hiding of a hit without values for a
searched code (above) hold in Beleg, Kombinieren and "Produkt wechseln" too;
what a scan or a tap does there stays as it was (proposal 2026-12-24, user
may object), except in "Produkt ersetzen", where K70 to K74 hold since
2026-12-24.
The hits come from every source that knows the code: the yamt catalog, the
search server, and codes that others assigned to a product (Fund F25).
| Collected before the scan | After the scan               | After the plus on "Cola Zero"     |
| ------------------------- | ---------------------------- | --------------------------------- |
| Apfel 90 g (count 1)      | count 1; the hits of the code | count 2: Apfel, Cola Zero         |
| nothing                   | no bar; the hits of the code | count 1: Cola Zero                |
Must not: a scanned product joining the collection or the diary or the Vorrat
by itself, also with exactly one hit with full values (S11 did that).
Phone only: the scan itself needs the camera; a test can start once the code
is read.

### K52 – While collecting, the page of a food says "Hinzufügen" and has no "Planen"
Source: S78 (user 2026-12-23, Fund F5: "wenn man ein produkt wählt und es ist
das einzige, dann geht es dirtekt ins tagebuch. wenn man ein produkt mit +
genommen hat und dann ein produkt wählt, dann soll beim produkt detilas stat
"ins tagebuch" "hinzufügen" stehen."); S79 (proposal 2026-12-23, user may
object: planning happens in the list, for everything at once, K53); S61 for
day and meal.
While at least one food is collected, in Essen and in the Vorrat, every page
that confirms a single food has the main button "Hinzufügen", which puts the
food on the list (it joins the collection, K29). The page has no "Planen" and
no arrow. Day and meal stay choosable on the page and apply to everything
collected (S61).
| Collected | Page                                                        | Main button              | "Planen" |
| --------- | ----------------------------------------------------------- | ------------------------ | -------- |
| nothing   | page of "Apfel" after a row tap, Essen                      | "Ins Tagebuch", enters at once, as today | as today (inventory K38) |
| Apfel 90 g | page of "Reis, gekocht" after a row tap, Essen             | "Hinzufügen"             | none     |
| Apfel 90 g | the page after "Mit KI schätzen"                           | "Hinzufügen"             | none     |
| Apfel 90 g | the page after "Selbst eintragen" and "Erstellen"          | "Hinzufügen"             | none     |
| Apfel 1 Stück, Vorrat | page of generic "Apfel" at 3 Stück, Vorrat      | "Hinzufügen" (not "In Vorrat (3 Stück)") | none |
| Apfel 90 g | page of "Reis, gekocht", Fr., 25. Dez. chosen at the top    | "Hinzufügen", never "Einplanen"; everything collected moves to that day (S61) | none |
The amount sheet of the Vorrat (K36) uses the same word.
A page that the plus opens only collects, also while nothing is collected
yet, so its main button reads "Hinzufügen" too, without "Planen" (proposal
2026-12-23, user may object). A page opened by a row tap while nothing is
collected stays "Ins Tagebuch" (first row above).
| Collected | Page opened by                                                  | Main button    | "Planen" |
| --------- | --------------------------------------------------------------- | -------------- | -------- |
| nothing   | the plus on the own pack "Brötchen", 4 Stück da, no piece weight (S59, K23) | "Hinzufügen" | none |
| nothing   | the plus on a hit without a barcode that opens its page          | "Hinzufügen"   | none     |
| nothing   | a tap on the row "Brötchen"                                     | "Ins Tagebuch" | as today |

"Noch etwas" on the first food that has no plus (round 5, A3; user
2026-12-24 at the phone test, N10: "wenn man als erstes artikel ein ki
Produkt erstellt, dann kann man nur in den vorrat legen und das
zusammenfinden anderer Produkte wird nicht mehr angeboten"; against it the
user's wish of 2026-12-22 that one food needs no extra tap, so two buttons:
proposal 2026-12-24 by the session, user may object; changed
2026-12-24: these pages entered at once and offered no collecting).
While nothing is collected, in Essen and in the Vorrat, three pages get a
second, quiet button "Noch etwas" at the left of the main button: the page
after "Mit KI schätzen" (the AI page with its estimate), the page after
"Selbst eintragen" and "Erstellen", and the page after a hit without values
was completed in the form and "Erstellen" (K19, K55; such a hit has no
plus). The main button and "Planen" stay as today and still enter at once.
"Noch etwas" puts the food, with the amount, day and meal chosen on the
page, into the collection (as K29, S61), closes every page back to the
search, and the search shows the bar with count 1. What joins is what the
page has chosen: on the AI page, which has no counter, its grams; on the
page after "Selbst eintragen", its amount, and in the Vorrat the number of
packs or pieces chosen there. Nothing is in
the diary or the Vorrat yet: "Ins Tagebuch" or "In den Vorrat" in the bar
saves it (K30, K37), and leaving asks first (K31). The keyboard is open
again if it was open before (S75, K13).
| Way in | Collected | Page                                                                  | Buttons                                          | After "Noch etwas"                                                       |
| ------ | --------- | --------------------------------------------------------------------- | ------------------------------------------------ | ------------------------------------------------------------------------ |
| Essen, "Heute · Mittagessen" | nothing | AI page, estimate "Gemischter Salat", 250 g, 170 kcal | "Noch etwas", "Ins Tagebuch", "Planen" as today | the search with the bar: count 1, "Gemischter Salat, 250 g" (in full; on a narrow phone it wraps as K24 says, "250 g" never split; was: cut to "Gemischter Sa…, 250 g"), "170 kcal", "Ins Tagebuch"; the diary has no entry yet |
| Essen  | nothing   | page of "Testbrot" (pack 500 g) after "Selbst eintragen" and "Erstellen"; the amount starts as inventory K110 says (changed 2026-12-25, coordinator, user "Ja, zuletzt": was "starts with the pack"), I type 75 | "Noch etwas", "Ins Tagebuch", "Planen" as today  | the bar: count 1, "Testbrot, 75 g"                                       |
| Essen  | nothing   | typed "energydrink"; the hit "Energydrink", brand Bullo, no values, shows as the row "Bullo" (K17); its page after the values were filled in and "Erstellen" (K55), 250 ml chosen on it | "Noch etwas", "Ins Tagebuch", "Planen" as today | the bar: count 1, "Bullo, 250 ml", named as the tapped row showed it (S89; changed 2026-12-24, was "Energydrink") |
| Vorrat | nothing   | the AI page, estimate "Gemischter Salat", 400 g chosen on it          | "Noch etwas" and the main button as today        | the bar: count 1, "Gemischter Salat" with 400 g; the Vorrat unchanged yet |
| Vorrat | nothing   | the page after "Selbst eintragen" and "Erstellen" ("Testbrot", pack 500 g), 2 packs chosen on it | "Noch etwas" and the main button as today | the bar: count 1, "Testbrot" with 2 packs of 500 g; the Vorrat unchanged yet |
| Essen  | nothing   | then, after "Noch etwas", the plus on "Apfel" (90 g)                  | –                                                | count 2: "Gemischter Salat" and Apfel; "Ins Tagebuch" saves both          |
| Essen  | Apfel 90 g | AI page                                                              | "Hinzufügen" only, no "Planen", no "Noch etwas" (rows above) | –                                                        |
| Essen  | nothing   | page of "Apfel" after a tap on its row (the row has a plus)           | "Ins Tagebuch", "Planen" as today; no "Noch etwas" (user 2026-12-23, S78: "wenn man ein produkt wählt und es ist das einzige, dann geht es dirtekt ins tagebuch"; the plus is the way to collect) | – |
| Essen  | nothing   | page opened by the plus (rows above)                                  | "Hinzufügen"; no "Noch etwas"                    | –                                                                        |
When the main button cannot be tapped because something is missing (for
example an empty amount), "Noch etwas" cannot be tapped either: both are
grey and do nothing, without a text, as inventory K107 and K139 say
(changed 2026-12-25, coordinator, user may object; retired: "and the same
hint shows").
"Noch etwas" also stands when I start directly on the AI page, without
the search, from a quick action or a widget: the AI page with its estimate
has "Noch etwas" beside its main button as above, and after "Noch etwas"
the search opens with the bar, count 1, the estimated food in it, in the way
in Essen (proposal 2026-12-24, user may object).
| Start                                          | AI page with the estimate "Gemischter Salat", 250 g | After "Noch etwas" |
| ---------------------------------------------- | -------------------------------------------------- | ------------------ |
| the quick action or widget for the AI estimate | "Noch etwas", "Ins Tagebuch", "Planen" as today     | the search with the hint "Noch etwas?" and the bar: count 1, "Gemischter Salat, 250 g", "170 kcal"; the diary has no entry yet |
"Noch etwas" is not offered in Beleg, Kombinieren, Rezept, the cooking
mode, or "Produkt ersetzen" (K28: no collecting there; there the AI page
and the form end in "Ersetzen", K71).
Look: on the AI page and on the page after "Selbst eintragen", at text
size 1.0 on phones 360 and 384 dp wide, "Noch etwas" and the main button
stand on one line and neither is cut; at text size 2.0 nothing overflows.
With three buttons at the bottom (the icon button for the Vorrat or the
diary, "Noch etwas", the main button) the main button has no kcal tag, as the
kcal stand in the table of the page, and at text size 1.0 on 360 and 384 dp
"Ins Tagebuch" and "In Vorrat" stand in full size, as large as "Noch etwas";
with one or two buttons the main button has no kcal tag either (changed
2026-12-25: user 2026-12-24, "ja, kcal auf dem knopf weg", inventory K139:
no main button of a page with the head shows kcal; these pages have it,
inventory K125; retired: "with one or two buttons the tag stays").
A main button without a kcal tag shows its label in the middle, with any
number of buttons (proposal 2026-12-24, user may object).

"Neu analysieren" moves into the content (proposal of the session
2026-12-24, user may object; reason: the second button place at the bottom
of the AI page held "Neu analysieren", which "Noch etwas" now needs).
On the AI page with its estimate, in every way in (Essen, Vorrat, while
collecting, "Produkt ersetzen", Beleg, and wherever its button reads
"Übernehmen"), "Neu analysieren" no longer stands among the buttons at the
bottom. It stands in the content as a quiet text button, on the same
wrapping line behind the choice of the portion ("mager", "normal",
"reichhaltig"), in the scrolling content: it may lie below the visible
edge of the page, and I scroll to it (proposal 2026-12-24, user may
object). It does the same as before: it goes back to the AI input
with its photos and text. At the bottom stand at most "Noch etwas" and the
main button, and "Noch etwas" only where the rows above say so.
It is a text link with a tap target at least 48 dp high (changed
2026-12-25, coordinator, user may object: the comparison with "+ diese
Menge als Portion merken" is retired, inventory K149 removed that link), and wrapped to a line of its own it starts at the left
edge of the chip "mager", as the other links of the page do (proposal
2026-12-24, user may object).
| Way in, AI page with an estimate | Bottom of the page                     | "Neu analysieren"                          |
| -------------------------------- | -------------------------------------- | ------------------------------------------ |
| Essen, nothing collected         | "Noch etwas", "Ins Tagebuch" ("Planen" as today) | behind "mager", "normal", "reichhaltig" |
| Essen, Apfel collected           | "Hinzufügen"                           | the same place                             |
| "Produkt ersetzen" (K71)         | "Ersetzen"                             | the same place                             |
| Beleg                            | "Übernehmen" (K97; changed 2026-12-29, was "In Vorrat") | the same place            |
| any way in: tap "Neu analysieren" | –                                     | the AI input opens with its photos and text, as before |
Must not: "Neu analysieren" among the bottom buttons; its place changing
with the way in.
Must not: "Ins Tagebuch", "In Vorrat …", "Planen" or "Einplanen" on such a
page while something is collected (Fund F5: after "Selbst eintragen" it said
"Ins Tagebuch"); "Noch etwas" while something is collected or on a page
opened by a row that has a plus; "Noch etwas" saving anything to the diary
or the Vorrat by itself.
Phone only: no.

### K53 – "Planen" in the list plans everything collected
Source: S80 (user 2026-12-23, Fund F16: "lass uns da auch einen plan knopf
hin bauen und die anzeige für den tagauswahl nach links schieben", and "wie
beim neuen Essen-Seite mock die gerade gebaut wird"); inventory K29 to K47
for "Planen", the arrow and a later day ("genauso machen", S80); inventory
K59 for large text; K32 for a failure.
Given: in the way in Essen I collected foods; the list (K26) shows at the top
the back arrow, "Heute · Snack" beside it and "Planen" with its arrow at the
right. Today is Wed., 23 Dec. 2026.
When: I tap "Planen".
Then: every collected food becomes a plan for the day and meal at the top,
with its amount, instead of a diary entry; nothing is taken out of the
Vorrat. Then the search closes, as after "Ins Tagebuch" (K30, S83).
While a plus or a row tap still looks up its food, "Planen" and "Einplanen"
cannot be tapped, as K30 says for "Ins Tagebuch" (review 2026-12-25,
proposal, user may object).
| Collected (all for "Heute · Snack")                                   | After "Planen"                                                   |
| --------------------------------------------------------------------- | ---------------------------------------------------------------- |
| generic "Apfel" 90 g                                                  | plan 2026-12-23, Snack: Apfel 90 g; diary: no entry               |
| own pack "Skyr" 150 g, 500 g left                                     | plan: Skyr 150 g; Vorrat still "500 g da" (inventory K37)          |
| brand hit "Skyr" whose barcode lies in the Vorrat, 150 g (S37)        | plan: Skyr 150 g; Vorrat unchanged                                |
| AI estimate "Gemischter Salat" 250 g                                  | plan: Gemischter Salat 250 g                                      |
| own product "Test" 75 g (from "Selbst eintragen")                     | plan: Test 75 g                                                   |
| all five above together                                               | five plans on 2026-12-23, Snack; Vorrat unchanged; diary unchanged |
| own pack "Skyr" raised to 150 g, 100 g left (S21: "Ins Tagebuch" cannot be tapped) | "Planen" can be tapped; plan Skyr 150 g; a plan takes no stock (inventory K37; proposal 2026-12-23, user may object) |
| Apfel with an empty amount                                            | "Planen" cannot be tapped, as "Ins Tagebuch" (K30; proposal 2026-12-23 (criteria), user may object) |
The day at the top decides what "Planen" does, as on the eat page:
| Top of the list              | "Planen" part                 | Result                                                |
| ---------------------------- | ----------------------------- | ----------------------------------------------------- |
| "Heute · Snack"              | "Planen" and the arrow        | plans for 2026-12-23, Snack (inventory K30)           |
| "Gestern · Abendessen"       | "Planen" and the arrow        | "Planen" plans for today, Abendessen (inventory K30); "Ins Tagebuch" still enters for yesterday |
| "Fr., 25. Dez. · Mittagessen" (a later day) | no "Planen" part, no arrow (inventory K39) | the button at the bottom of the list and the button of the bar both read "Einplanen" and plan everything for 2026-12-25, Mittagessen, as on the eat page (inventory K39; proposal 2026-12-23, user may object) |
Several days: the arrow opens "Für welche Tage?" with the grid of today and
the next 13 days (inventory K31, K32, K42, K43); the button counts the days
(inventory K34). Every collected food gets one plan on every picked day,
with its amount and the meal at the top (inventory K35).
| Collected                       | Picked days                     | Plans                                              |
| ------------------------------- | ------------------------------- | -------------------------------------------------- |
| Apfel 90 g, Skyr 150 g (own pack, 500 g left) | Thu 24, Sat 26, Mon 28 Dec., "3 Tage planen" | 6 plans: Apfel 90 g and Skyr 150 g on each of the three days, in Snack; Vorrat still "500 g da" |
| the same                        | none                            | the button reads "Tage wählen" and cannot be tapped (inventory K34) |
| the same; I close the sheet     | –                               | nothing planned; the list stays open with both    |
After the single "Planen" (one day), the message and what opens are as on
the eat page (inventory K30, K45); with one collected food: "Apfel für heute
geplant".
After planning several days through the sheet, the sheet and the list close,
one message with one "Rückgängig" shows, which removes all plans of this
action, and the diary does not jump to a planned day (inventory K40).
With several collected foods the message counts them, and the sheet "Für
welche Tage?" reads "Planen · 3 Lebensmittel"; with one food both name it
(proposal 2026-12-23, user may object; the day part follows inventory K40
and K45):
| Collected                    | Planned for            | Message                               | Sheet             |
| ---------------------------- | ---------------------- | ------------------------------------- | ----------------- |
| Apfel                        | today ("Planen")       | "Apfel für heute geplant"             | –                 |
| Apfel, Skyr, Gemischter Salat | today ("Planen")      | "3 Lebensmittel für heute geplant"    | –                 |
| Apfel, Skyr, Gemischter Salat | 3 days (sheet)        | "3 Lebensmittel für 3 Tage geplant"   | "Planen · 3 Lebensmittel" |
| Apfel                        | 3 days (sheet)         | "Apfel für 3 Tage geplant"            | "Planen · Apfel"  |
The message about one food shows its picture, icon or initial in the ring
(inventory K45, user 2026-12-30); the one about several foods keeps the
check mark (session decision 2026-12-30, user may object: one picture would
stand for foods it does not show).
No question follows: neither "Rest in den Vorrat?" nor the shopping list
question (S25; a plan takes no stock).
Planning fails (K32, proposal 2026-12-23 (criteria), user may object): a
message shows, the list stays open with the foods that were not planned,
and "Planen" again plans only those; no food has two plans for the same day
after a retry. Without a network the plans stand in the app at once and the
search closes (as K32, S36).
| 3 foods, "Planen"            | Result                                              |
| ---------------------------- | --------------------------------------------------- |
| planning fails after the first | the list with the other two and the message; "Planen" again: the two are planned, the first not twice |
| then "Rückgängig" after the second "Planen" | the two plans of the second tap are removed; the first plan stays (proposal 2026-12-24, user may object) |
Tapping "Planen" again after a failure is a new action: its "Rückgängig"
removes only the plans of that second tap (proposal 2026-12-24, user may
object).
| no network                   | three plans in the app; the search closes           |
Planning several days fails (proposal 2026-12-23, user may object): the list
stays open with every food that is not planned on all picked days; a retry
plans only what is missing, nothing twice.
| Apfel and Skyr, 3 days picked | Planned before the failure | List after       | Retry plans                         |
| ----------------------------- | -------------------------- | ---------------- | ----------------------------------- |
| Thu 24, Sat 26, Mon 28 Dec.   | Apfel on all three, Skyr on Thu 24 | Skyr, the message | Skyr on Sat 26 and Mon 28; Apfel not again, Skyr not again on Thu 24 |
While "Planen" plans, back does nothing (K31, S63).
The Vorrat list (K34) gets none of this: no day and meal, no "Planen". The
bar has no "Planen" pill; only its button reads "Einplanen" for a later day
(above). The eat page of a single food stays as it is today
(inventory K29 to K47).
Text size 2.0 and 384 dp: the top row cuts nothing (inventory K59, K38); the
"Planen" pill is as high as the day and meal pill (inventory K46).
Must not: an entry in the diary from "Planen"; anything taken out of the
Vorrat by a plan; a second plan button at the bottom of the list.
Phone only: whether the top row reads like the new eat page (look checked on
a picture, Fund F16).
Changed 2026-12-29 (diary GP3): the plans are for the day at the top and have no meal; the meals named here are only for eating.

### K54 – A food made only for eating has no package size
Source: S81 (Fund F20, a fault: "Zuletzt" showed "100 g" for Babylove, whose
pack has 190 g; it was the eaten amount); K36 for the question; K16 for the
list of flows; proposal 2026-12-23, user may object.
A food that was made only to be eaten (it never lay in the Vorrat as a pack)
has no package size: its weight is the amount eaten, not a pack. "Zuletzt"
shows no size for it (K50), and in the Vorrat the plus asks for the amount
(K36). Whether it counts per 100 g or per 100 ml stays known (K12).
The right ends follow K50 (changed 2026-12-24, Zeile K2: the second line ends with
what the plus takes; the stock text stands in the first line; was: the size
behind the name in the Vorrat). The Essen column assumes no serving unless
named, so the plus takes 100 g or 100 ml (K23).
| How the food came to "Zuletzt"                                                       | Essen row, second line right end | Vorrat row: first line / second line, right ends | Vorrat plus                 |
| ------------------------------------------------------------------------------------ | -------------------- | --------------------- | --------------------------- |
| brand hit "Birne", Babylove (pack 190 g on the server), row tap, 100 g eaten on its page | "100 g" (100 g per 100 g, never the eaten amount as a size) | nothing / nothing | asks "Wie viel Birne?"      |
| the same, collected with the plus at 100 g and "Ins Tagebuch"                        | "100 g"              | nothing / nothing     | asks "Wie viel Birne?"      |
| a scanned product (K51), pack 330 ml, 250 ml eaten                                   | "100 ml"             | nothing / nothing     | asks, field in ml           |
| "Mit KI schätzen", "Gemischter Salat", 250 g eaten                                   | "100 g"              | nothing / nothing     | asks "Wie viel Gemischter Salat?" |
| combined in "Kombinieren" and eaten                                                  | "100 g"              | nothing / nothing     | asks                        |
| generic "Apfel", 90 g eaten                                                          | "90 g" (its portion, K23) | nothing / "1 Stück" | 1 Stück, 125 g (K33; a generic food has its pieces) |
| "Skyr", a pack of 500 g from the Vorrat, eaten up                                    | "100 g" (never "500 g": no size in Essen) | nothing / "500 g" | 1 Packung, 500 g (K33) |
| a new pack "Skyr" of 500 g eaten 150 g, rest question answered "Ja" (K16)             | "100 g"; "350 g da" in the first line | "350 g da" / "500 g" | 1 Packung, 500 g (K33)      |
| the same, rest question answered "Nein" (nothing went into the Vorrat, as for Babylove) | "100 g"           | nothing / nothing     | asks "Wie viel Skyr?"       |
| a new pack picked for a recipe line in the Kochmodus, 100 g left (K16)               | "100 g"; "100 g da" in the first line | "100 g da" / its package size | 1 Packung of its size (K33) |
| "Egal, irgendeins" in a recipe line, used up by the cooking (K16)                    | its portion, as the generic food (K23) | as the generic food (K50) | as the generic food (K33)   |
| "Selbst eintragen" with a package size of 330 ml typed in the form, 250 ml eaten (proposal 2026-12-23, user may object) | "100 ml" | nothing / nothing | asks, field in ml |
The eaten amount is nowhere a package size, so this holds in every way in
(proposal 2026-12-23, user may object): a tap on such a "Zuletzt" row hands
over the food without a package size. In Beleg and "Produkt wechseln" a tap
on a brand product opens the product form first, as today (K29: #940 does
not change that tap); the form opens with an empty package size, never with
the eaten 100 g. In Kombinieren a food with all values opens its own page,
as today, and the eaten 100 g are not offered as a pack; only a food that
lacks values opens the form, with an empty package size. What each way in does afterwards with a
product without a package size stays as today.
| Way in, tap on "Zuletzt" "Birne", Babylove | What happens                                                    |
| ------------------------------------------ | --------------------------------------------------------------- |
| Beleg ("Bon-Zeile suchen")                  | the form opens, package size empty; afterwards a weight on the receipt line wins, without one the line stays without a weight with the hint "Noch offen: Packungsgröße" (inventory, receipt lines with a plain food), never 100 g |
| "Produkt ersetzen" (K68)                    | the form opens, package size empty, its button "Ersetzen" (K71); afterwards as today |
| Kombinieren                                 | its own page opens, as today; 100 g is not offered as a pack. Without all values: the form opens, package size empty |
Must not: the eaten amount shown as a package size ("100 g" for Babylove in
the Vorrat way in); "1 Packung, 100 g" from the plus; "100 g" as the size of
a receipt line or of a replaced item.
Phone only: no.

### K55 – A completed hit is not lost when its page is closed
Source: S82 (Fund F24, part 1, a fault: after "Erstellen" the photos and
values were gone without a question when the eat page was closed; user
2026-12-23: "ich habe gerade das produkt mit ki bildern erstellt nährwrte
etc alles da. dann hieiß es erstellen. aber erneute suche liefert das
erstelle produkt nicht."); proposal 2026-12-23, user may object; "as after
'Selbst eintragen' today" (S82).
Given: in Essen I tap the hit "Energydrink" (barcode 4012345678901, no
values, K19); the form opens with name and barcode. I add the values and a
photo of the front and tap "Erstellen"; the page of the food opens.
When: I close that page without entering (X or back).
Then: the form opens again with the name, the barcode, all values and the
photo, as it does today after "Selbst eintragen".
| Collected | I do on the page of "Energydrink"                    | Then                                              |
| --------- | ---------------------------------------------------- | ------------------------------------------------- |
| nothing   | close it                                             | the form again, with all values and the photo     |
| nothing   | close it, then "Erstellen" again, then "Ins Tagebuch" | the diary holds Energydrink                      |
| Apfel 90 g | close it                                            | the form again, with all values and the photo; Apfel still collected |
| Apfel 90 g | close it, then close the form                       | the form asks first, because there is something to lose (the photo, the values), as any changed form does today (K7: "Produkt verwerfen?"); after "Verwerfen": the search with the bar, count 1; the keyboard open again if it was (S86, K13) (proposal 2026-12-23, user may object) |
| Apfel 90 g | "Hinzufügen" (K52)                                  | count 2: Apfel, Energydrink                       |
| nothing   | "Noch etwas" (K52, round 5 A3)                       | the search with the bar, count 1; line 1 names the food as the tapped row showed it, with the amount of the page (S89): the row "Energydrink" gives "Energydrink, 250 ml", a row "Bullo" gives "Bullo, 250 ml" (K52) |
For K7 the reopened form counts as changed: what I typed and added before
"Erstellen" is input to lose, not what it opened with.
The form comes back with every choice I made in it, also "Hat keinen" at
the barcode, so "Erstellen" can be tapped again at once (Fund G13, a fault
in the phone test of 2026-12-24: "Hat keinen" was no longer chosen and
"Erstellen" was blocked; round 4 part C, proposal 2026-12-24, user may
object). This holds for the form of "Selbst eintragen" (K13, S86) as for a
completed hit:
Given: in Essen, nothing collected, I tap "Selbst eintragen", type the name
"Testbrot", a package size of 500 g and all values, choose "Hat keinen" at
the barcode, and tap "Erstellen"; the page of "Testbrot" opens.
| I do on the page of "Testbrot"              | Then                                                                   |
| ------------------------------------------- | ---------------------------------------------------------------------- |
| close it                                    | the form again with "Testbrot", 500 g, all values, and "Hat keinen" chosen; "Erstellen" can be tapped |
| close it, then "Erstellen" without a change | the page of "Testbrot" opens again; no question about a barcode        |
| close it, then "Erstellen", then "Ins Tagebuch" | the diary holds Testbrot                                           |
| the same in the way in Vorrat, then "Hinzufügen" or the page's main button | "Hat keinen" chosen when the form comes back, as above |
Must not: the form coming back with "Hat keinen" unchosen, or with
"Erstellen" blocked though nothing in it changed.
When the reopened form is saved again without a change to photos, name or
barcode, the photos are not uploaded a second time; with a changed name or
barcode they are (proposal 2026-12-23, user may object).
The form comes back in the ways in Essen and Vorrat. In Beleg, Kombinieren,
Rezept and "Produkt wechseln" a row tap stays as it is today (K29)
(proposal 2026-12-23, user may object).
Must not: values or photos lost when the page is closed.
This criterion does not need K61.
Phone only: no.

### K56 – Changing an amount starts with the old number selected
Source: S85 (Fund F15: the cursor stood behind the old number, which had to
be deleted first; also in the Vorrat); proposal 2026-12-23, user may object.
When I tap an amount to change it, its field opens with the old number
selected, so the first digit I type replaces it. Holds for the amount in the
diary list (K26) and for the sheets of the Vorrat list (K34, K35).
| Field before | I type | Field after |
| ------------ | ------ | ----------- |
| 145 g (diary list, Birne) | "200"  | 200 g      |
| 6 Stück (Vorrat sheet, Apfel) | "3" | 3 Stück   |
| 2 Packungen (Vorrat sheet, Magerquark) | "1" | 1 Packung |
Must not: the new digits put behind the old number ("145200").
Phone only: no.

### K57 (Look) – F, KH and E stand in fixed columns
Source: S88 (user 2026-12-23, Fund F8: "kannst du die makros bitte
unteraindner schreiben und noch linksbündig? also alle E sollen
untereinander stehen"; the order fat, carbs, protein: user 2026-12-11 in
#350 and 2026-12-23).
In "Zuletzt", the card on top, "Bestimmte Marke" and the diary list (K26),
"F", "KH" and "E" stand in fixed columns, each left-aligned and in this
order, so within a group F stands under F, KH under KH and E under E.
(D) The groups are "Zuletzt", the card on top, "Bestimmte Marke" and the
list. The card on top keeps its inset of 12 dp (as in the picture "A" the
user chose, 2026-12-24), so its columns and its plus stand further in than
those of the brand rows below it (Fund G6: stays); the columns line up
within each group, not across card and brand rows (proposal 2026-12-24,
user may object). In the rows
of the search the column width is set by the widest value that can stand
there ("KH 88,8"); in the list of the collected foods the widest value of
the list sets it (K64; proposal 2026-12-24, user may object).
In the hit rows the columns stand in the second line, at the height of the
kcal bar, so kcal, F, KH and E read from left to right as on a pack (user
2026-12-24, "nehmen k2": "kcal neben fett, kh und eiweiß?", "alles
untereinander weiterhin"). With a typed amount (K62, A1) the values are for
that amount and can be wider than "88,8" ("KH 723,5" in the picture, "KH 720" for "mehl 1kg" in K62). Then
each column is as wide as its widest value among the hit rows on the page,
never narrower than for "88,8", so F stays under F, KH under KH and E under
E within each group (D). At text size 1.0 on 360 and 384 dp, values up to
"KH 723,5" stay on one line beside the amount at the right end, also beside
"10 Stück" and next to "3.480 kcal" in the bar (note `zeile-k2.md`: "passt
auf 384 und auf 360 dp, auch mit „3.480 kcal", „KH 723,5" und „10 Stück"";
K86). Wider values ("F 514,3", "KH 1234,5", "6.230 kcal") show in full too;
where they do not fit on one line, the amount at the right end goes to a
line of its own below, F, KH, E stay in their order, nothing is cut and
nothing overflows (proposal 2026-12-24 (Zeile K2), user may object). The kcal
show in full in the bar, with the thousands dot ("1.160 kcal"; K85).
Superseded (Zeile K2, 2026-12-24): "a value too wide for one line wraps as at
large text" for values up to "KH 723,5", and "the kcal at the top right".
| Typed        | Rows                                                      | Then                                               |
| ------------ | --------------------------------------------------------- | -------------------------------------------------- |
| "2 kg apfel" | Apfel "1.160 kcal", F 10, KH 234, E 8; brand rows below   | all values whole, columns aligned within each group (D), each row's second line on one line at text size 1.0 on 360 and 384 dp |
| "mehl 1kg" (Vorrat) | generic Mehl "3.480 kcal", F 10, KH 720, E 100, "1 kg" | one line beside "1 kg", on 360 and 384 dp |
| "2 kg apfel" | an own pack "Apfel", "3 Stück da", the same values         | the values whole on one line; "3 Stück da" in the first line; at the right end "3 Stück", what the plus takes, as 3 Stück at 125 g are less than 2 kg (K50, P1) |
| Row          | Values                | Columns                                            |
| ------------ | --------------------- | -------------------------------------------------- |
| "Birne"      | F 0,3  KH 12  E 0,4   | "KH" starts where "KH" starts in the row below     |
| "Haferflocken" | F 7  KH 58,7  E 13,5 | the same columns                                  |
| own pack "Apfel", "3 Stück da", Vorrat | F 0,4 KH 14 E 0,3 | the columns as above, and "1 Stück" still fits beside them on 360 dp at text size 1.0 |
At large text the row follows K87.
Phone only: whether the columns read well.

### K58 (Look) – With the keyboard open, three whole hits show while collecting
Source: S90 (Fund F13: with the keyboard open only two to three rows showed;
proposal 2026-12-23, user may object).
With the keyboard open, the buttons "Mit KI schätzen", "Selbst eintragen" and
the bar take less height: the buttons are 48 dp high, and the gaps around
the buttons and the bar are 8 dp.
Given: a phone 384 dp wide at text size 1.0; the keyboard leaves the screen
visible down to 473 dp from the top (the user's phone); something is
collected; I typed "Birne".
Then: at least three whole hit rows stand between the search field and the
two buttons. The rows of the card on top (own packs, generic foods) count
as hit rows, as do the brand rows (proposal 2026-12-23, user may object).
This still holds with the line above the card (round 4: "K58 gilt weiter";
proposal 2026-12-24, user may object):
| Typed          | Line above the card     | Whole hit rows with the keyboard open |
| -------------- | ----------------------- | ------------------------------------- |
| "200g birne"   | "für 200 g" (K62, A1)   | at least three                        |
| "birne"        | (A2) "je 100 g/ml" (K14) | at least three                       |
The hit row is about 65 dp high since Zeile K2 (was about 57 dp; user 2026-12-24,
"nehmen k2", the picture measured 65; K85). The three whole rows still
hold with it: three rows take about 195 dp instead of 171 dp, and the
heights of buttons, gaps and bar above stay as said here (proposal
2026-12-24 (Zeile K2), user may object). The row keeps its height of about
65 dp (the user's choice); the room for the three rows comes from the
heights K58 and K83 already set, not from a smaller row.
| Typed          | Rows                                              | Whole hit rows with the keyboard open |
| -------------- | ------------------------------------------------- | ------------------------------------- |
| "birne"        | Zeile K2 rows, one name on one line each                | at least three                        |
| "200g birne"   | Zeile K2 rows, "für 200 g" above the card               | at least three                        |
Phone only: the real keyboard's height on the user's phone.
Changed 2026-12-28 (K88): no line stands above the card any more ("für 200
g" and "je 100 g/ml" stand in each row's comparison bar); the three whole
rows still hold, with the rows of K88.

### K59 (Look) – Amount and kcal end on one right edge in the list
Source: Fund F14 ("116 kcal" stood a few pixels past the underlined amount);
proposal 2026-12-23, user may object.
In the diary list (K26), the amount ("200 g") and the kcal below it ("116
kcal") end on the same right edge in every row.
Phone only: no.
Retired 2026-12-28: the kcal of a row moved into the amount bar under its
picture (K89); no kcal stand below the amount any more.

### K60 (Look) – Whole kilograms and litres read "kg" and "l"
Source: Fund F22 ("1000 g" in list and bar, "1 kg" on the button); proposal
2026-12-23, user may object.
In the lists (K26, K34), the bar (K24), the choices of the amount sheet
(K36), the stock text (K16, K50), the amount at the right end of a row
(K18, K50; Zeile K2) and the line "für …" above a group (K62, A1: "für 2 kg";
changed 2026-12-28: now line 2 of a row's comparison bar, K88) an amount
reads the same: whole kilograms and litres read "kg" and
"l"; everything else stays in g or ml (proposal 2026-12-23, user may
object). A size the server already writes as "1 kg" stays "1 kg".
The stock text alone (K16) also reads "kg" or "l" for a broken amount from
1000 on, with a decimal comma, where at most two decimals say it exactly:
"1,5 kg da", "1,25 kg da", but "1234 g da" (round 5, B3, phone test
2026-12-24, finding N12: "1500 g da" beside "1 kg da"; changed 2026-12-24:
was "1500 g da"; proposal 2026-12-24, user may object). A size under 1000
that the server writes in litres or kilograms reads in ml or g (K18, B2).
| Amount  | Reads    | As stock text |
| ------- | -------- | ------------- |
| 999 g   | "999 g"  | "999 g da"    |
| 1000 g  | "1 kg"   | "1 kg da"     |
| 1250 g  | "1250 g" | "1,25 kg da"  |
| 1500 g  | "1500 g" | "1,5 kg da"   |
| 1234 g  | "1234 g" | "1234 g da"   |
| 2000 g  | "2 kg"   | "2 kg da"     |
| 1000 ml | "1 l"    | "1 l da"      |
| 2000 ml | "2 l"    | "2 l da"      |
| 1500 ml | "1500 ml" | "1,5 l da"   |
| Package size from the source | Vorrat row shows (at the right end of the second line, K50; Zeile K2 2026-12-24, was behind the name) |
| ---------------------------- | ---------------- |
| "1000 g"                     | "1 kg"           |
| "2000 ml"                    | "2 l"            |
| (D) "100 cl"                 | "1 l" (K18 (D), G15) |
| (D) "33 cl"                  | "330 ml" (K18 (D), G15) |
| "1 kg"                       | "1 kg"           |
| "1250 g"                     | "1250 g"         |
Pieces in English (review 2026-12-25): one piece reads "1 piece", more
than one "<n> pieces", never "1 Pieces" or "1 pieces". This holds wherever
the search says an amount in pieces: the right end of a row (K50, K57), the
bar (K24), the lists (K26, K34), the note in the amount sheet (K35), and
what the screen reader reads (K40). The unit switch in the sheet (K35)
keeps its label "Pieces". German stays "Stück" in all cases ("1 Stück",
"3 Stück").
| Place                                   | German               | English              |
| --------------------------------------- | -------------------- | -------------------- |
| right end of a row (K50)                | "1 Stück"            | "1 piece"            |
| right end of a row (K50)                | "3 Stück"            | "3 pieces"           |
| bar, Essen (K24)                        | "Bunte Eier, 1 Stück" | "Bunte Eier, 1 piece" |
| bar, Vorrat (K24), line 2               | "1 Stück, 125 g"     | "1 piece, 125 g"     |
| diary list (K26)                        | "2 Stück, 110 g"     | "2 pieces, 110 g"    |
| Vorrat list (K34)                       | "6 Stück", "je 125 g" | "6 pieces", English of "je 125 g" as today |
| amount sheet note (K35)                 | "etwa 1 Stück"       | "about 1 piece"      |
| amount sheet note (K35)                 | "etwa 6 Stück"       | "about 6 pieces"     |
| screen reader, a row ending "1 Stück" (K40) | "…, 1 Stück"     | "…, 1 piece"         |
| unit switch in the sheet (K35)          | "Stück"              | "Pieces" (unchanged) |
Must not: "1 Pieces", "1 pieces".
Phone only: no.

### K66 – "Produkt ersetzen" takes everything from the new product, nothing from the old item
Source: a fault found in the code by the #967 session, handed over by the
orchestrator on 2026-12-24; proposal 2026-12-24, user may object. Changed
2026-12-24 (round 4, part B): the way there is the sheet of K68 (was: "Produkt
wechseln", the old sheet, then its last entry); the form's button reads
"Ersetzen" (K71); "After saving" means after "Ersetzen".
Given: in the Vorrat I open an item, tap "Produkt ersetzen", in the search
sheet (K68) search or scan, and tap a brand hit (or a food in "Zuletzt"
that is not a generic food, K72).
Then: the product form shows the name, brand, package size, nutrition
values, barcode and picture of the hit, never those of the old item. A value
the hit does not know is empty in the form, not the old one. After saving,
the item, and what goes to the shared catalog, has the hit's values under
the hit's barcode.
| Old item                                   | Tapped hit                                      | Form shows                                    | After saving                                  |
| ------------------------------------------ | ----------------------------------------------- | --------------------------------------------- | --------------------------------------------- |
| "Haferflocken", 370 kcal, code A, a photo  | "Skyr Milbona", 63 kcal, code B, 500 g, a photo | Skyr, Milbona, 500 g, 63 kcal, code B, the Skyr photo | the item is Skyr Milbona, 63 kcal, code B, 500 g; the catalog gets these values under code B, nothing under code A |
| "Haferflocken", 370 kcal, code A           | "Energydrink", code C, no values                | Energydrink, code C, every value empty (not 370 kcal) | the values I typed, under code C          |
| "Haferflocken", 370 kcal, code A, a photo  | "Dole", code D, no picture                      | Dole's values, code D, no picture (not the Haferflocken photo) | no picture, or the one I took        |
| "Haferflocken", 370 kcal, code A           | "Zuletzt" "Birne", Babylove                     | Babylove's name, brand and values; package size empty (K54) | Babylove's values                     |
| "Haferflocken", 370 kcal, code A, 500 g    | "Lasagne Bolognese", Betty Bossi, 120 kcal, size "1pcs", no weight (round 5, A4, K33) | Lasagne's name, brand and values; package size empty and named as missing, never "1 Stück", not the old 500 g | the size I enter (K73) |
Unchanged: editing an item (without "Produkt ersetzen") keeps its own
corrected values; a receipt line keeps what is printed on it (its name for
the line, its weight).
Must not: a name, brand, size, value, barcode or picture of the old item in
the form or on the saved item after "Produkt ersetzen".
Phone only: what the shared catalog shows to a second account.

### K63 (Look) – F, KH and E stand apart
Source: Fund F8 (user 2026-12-23: "kannst du die makros bitte unteraindner
schreiben und noch linksbündig?"); at least 8 dp: coordinator 2026-12-23,
where it fits beside "3 Stück da" (since Zeile K2 beside the amount at the
right end, below); proposal, user may object.
At text size 1.0 on phones 360 and 384 dp wide, at least 8 dp stand
between F, KH and E, also behind the widest values, and the three still
stand on one line beside the amount at the right end of the second line,
also beside "10 Stück" (changed 2026-12-24, Zeile K2: the stock text moved to the
first line, K50; was "beside '3 Stück da' and '12 Stück da'" on 384 dp; at
least 4 dp before the amount, proposal 2026-12-24 (Zeile K2), user may object).
| Way in | Row                                  | Values                  | Right end  | Then                                      |
| ------ | ------------------------------------ | ----------------------- | ---------- | ----------------------------------------- |
| Vorrat | brand hit "Eier", pack of 10 Stück   | F 88,8  KH 88,8  E 88,8 | "10 Stück" | 8 dp between the columns, all on one line |
| Essen  | own pack "Apfel", "12 Stück da"      | F 88,8  KH 88,8  E 88,8 | "90 g"     | the same; "12 Stück da" in the first line |
| Vorrat | "Mehl Type 405", typed "mehl 1kg", for 1 kg (the picture) | F 10,2  KH 723,5  E 102,8 | "1 kg" | the same (K57)                            |
Wider values may wrap as K57 says.
Phone only: whether the columns read well.

### K64 (Look) – In the list of the collected foods F, KH and E line up also with large totals
Source: K57 ("in every row F stands under F, KH under KH and E under E");
coordinator 2026-12-23; proposal, user may object.
The values in the list are those of the whole amount, so they can be wider
than "88,8". There each column is as wide as its widest value in the list,
and never narrower than in the rows of the search ("88,8"), so F, KH and E
stand under each other in all rows and the columns do not jump between
small values (K57; proposal 2026-12-24, user may object).
Values too wide for one line wrap, as at large text (K38).
| Rows                                     | Then                                              |
| ---------------------------------------- | ------------------------------------------------- |
| "Apfel" 90 g and "Haferflocken" 200 g (KH 117,4) | KH and E start at the same place in both rows |
| a total such as "KH 1234,5"              | all three values show, nothing cut                |
Phone only: no.

### K65 (Look) – The microphone in the search field takes a tap in 48 by 48
Source: K49 ("the tap targets of 48 by 48 ... stay"); coordinator 2026-12-23.
A tap anywhere in a square of 48 by 48 around the microphone starts the voice
search. The hint of the empty field starts about 8 dp after the magnifier
or the back arrow, as theme F7 says (changed 2026-12-28, User 2026-12-28;
before: "starts where it started").
Phone only: no.

Not covered: the favourites of #754 do not belong to #940 (S16).

## #940, round 3: "Erstellen" saves to the shared catalog (S91)

This section stands alone: it can be left out or land in its own commit.
No other criterion of this file depends on it.

### K61 – "Erstellen" saves a product with a barcode in the shared catalog at once
Source: S91 (Fund F24, part 2; the rule of 2026-11-02 from #1092: "Überall,
wo man ein Produkt selbst anlegt und einen Barcode angibt, kommt es in den
Katalog, und der Barcode wird zugeordnet."; user 2026-12-23: "okay also
erstellen alleine reicht nicht, man muss ins tagebuch hinbzufügen damit es
übernmimmen wird anscheinend"); proposal 2026-12-23, user may object.
In the ways in Essen and Vorrat, "Erstellen" in the product editor saves a
product with a barcode at once in the shared catalog and assigns the barcode to it, also when nothing is
entered afterwards. A new search and a scan then find it with its values.
Without a barcode the product stays private and is saved only when it is
entered, as today.
"Erstellen" shares at once only in the ways in Essen and Vorrat, where the
search saves itself. In Kombinieren and in the recipe search the search only
hands a food back, so the product reaches the catalog when the meal or the
recipe line is saved, as before; that keeps the rule of 2026-11-02
("Überall"). Beleg and "Produkt wechseln" stay as they are: they share when
they are saved (proposal 2026-12-24, user may object).
One created product counts once for its barcode, however often "Erstellen"
is tapped and also when it is entered (proposal 2026-12-24, user may
object).
Limits (proposal 2026-12-24, user may object): the catalog overwrites
nothing. A value changed after the form came back (K55) stays on the cook's
own copy; a changed name or brand makes a second catalog entry. A product
created without a network and never entered does not reach the catalog.
Every way a product with a barcode is made in the search:
| How the product is made                                                            | After "Erstellen", nothing entered                       | Then entered                         |
| ---------------------------------------------------------------------------------- | -------------------------------------------------------- | ------------------------------------ |
| "Selbst eintragen", "Testdrink", barcode 4012345678901 scanned in the form          | in the catalog; typing "Testdrink" and scanning the code find it with its values | still one catalog entry |
| a hit without values ("Energydrink", barcode 4012345678901) completed in the form   | in the catalog with the values, the code assigned to it  | still one catalog entry              |
| the form after an unknown barcode, filled in                                        | in the catalog, the code assigned                        | still one catalog entry              |
| "Selbst eintragen" in the way in Vorrat, with a barcode                             | in the catalog                                           | "In den Vorrat": still one catalog entry |
| while collecting, with a barcode; then the collection discarded ("Verwerfen", K31)  | stays in the catalog                                     | –                                    |
| "Erstellen", page closed, the form again (K55), "Erstellen" again unchanged         | one catalog entry                                        | still one                            |
| the same, kcal changed in the form before the second "Erstellen"                    | one catalog entry with the first values; the new kcal on my own copy | still one                 |
| the same, name or brand changed before the second "Erstellen"                       | two catalog entries                                      | still two                            |
| a new product made with "Erstellen" in Kombinieren, with a barcode                  | not yet in the catalog; it gets there when the meal is saved, as before | one catalog entry          |
| a new product made with "Erstellen" in the recipe search, with a barcode            | not yet in the catalog; it gets there when the recipe line is saved, as before | one catalog entry   |
| "Erstellen" with a barcode without a network, never entered                         | not in the catalog                                       | –                                    |
| "Bon-Zeile suchen" or "Produkt wechseln", with a barcode                            | as today: shared when the receipt or the item is saved   | as today                             |
| "Selbst eintragen", "Testbrot", no barcode                                          | not saved; a new search does not find it                 | saved privately when entered, as today |
| a receipt line (#1092)                                                              | as today, unchanged                                      | as today                             |
Must not: two catalog entries for one product made and then entered, or
saved again with the same name and brand; a catalog entry overwritten by a
later change; a product without a barcode in the shared catalog.
Phone only: that another household finds it (needs a second account).

## #940, round 3: an amount typed with the food (S92)

This section was built in round 3. Since round 4 (A1) other criteria point
to it for what the rows show with a typed amount: K14, K16, K17, K19, K20,
K23, K40, K50, K57, K58, K60. Where it changes K23, K33 or K36, the change
holds only with this section.

### K62 – An amount typed before or after the name is taken by the plus and the page
Source: S92 (the user's idea in #350 and Fund F26, 2026-12-23: "was ist wenn
man in der suche eingibt: 200g apfel. oder apfel 200g. oder milch 400ml. soll
dann das + nicht autoamtisch die menge anpassen?"); the rules are proposal
2026-12-23, user may object; No word lists (units only).
Changed 2026-12-24 (round 4, A1; user decision "A" 2026-12-24 after the
picture `bilder/vorschlag-kcal.png`, column "A: umgerechnet"; the user's
words: "man gibt gewicht hinter den namen ein und bein + steht je 100g kcal.
wie können wir das versändlicher machen, dass das nicht die kcal von der
eingabe sind sinder auf 100g?"; the rules below are the session's, round 4
KORREKTUR "A1", proposal 2026-12-24, user may object). Superseded: "the row
shows it", the typed amount at the right end of the second line ("58 kcal"
above "200 g" read like "200 g = 58 kcal", Fund G7), and the kcal staying
per 100 g or 100 ml beside it (proposal 2026-12-23).
When the typed text has an amount with g, kg, ml or l before or after the
name, only the name is searched. The plus and the page of a food start with
that amount. A number without a unit and a percentage stay in the search
word. When the unit does not fit the food, the plus takes its usual amount
(K23, K33). Where the plus takes something else than the typed amount (a
whole pack in the Vorrat, at most what is left of an own pack), the row
still shows what K62 says below; the plus is not changed by this. One
exception, in Essen only: where the packs the plus takes from hold less
than the typed amount, the right end of line 2 shows what the plus takes
("1 Stück", "100 g"), while the line above, kcal, F, KH, E and the stock
text stay as for the typed amount (K50; user 2026-12-24, "Ja, ändern",
phone test finding P1; was: the typed amount also there).
This holds only in the ways in Essen and Vorrat.

What the rows show with a typed amount (A1). The rule: the line at the
right above a group must be true for every row under it. There are two
groups: the card on top (own packs, generic foods) and "Bestimmte Marke".
"Zuletzt" never has a typed amount (the field is empty there). A row *fits*
when the typed unit is its basis (K12): g or kg for a food per 100 g, ml
or l for a food per 100 ml.
| Way in | Group             | When                                              | Line at the group's right | Rows that fit                                 | Rows that do not fit |
| ------ | ----------------- | ------------------------------------------------- | ------------------------- | --------------------------------------------- | -------------------- |
| Essen  | card on top       | at least one row of the card fits                 | "für 200 g"               | kcal, F, KH, E for 200 g; second line ends with "200 g"; the stock text in the first line (K50) | kcal, F, KH, E per 100; second line ends with "je 100 ml" (or "je 100 g"); no stock text |
| Essen  | "Bestimmte Marke" | at least one brand row fits                       | "für 200 g"               | the same                                      | the same             |
| Essen  | either            | no row of the group fits                          | "je 100 g/ml"             | –                                             | per 100; the second line ends with what the plus takes, as K50 without a typed amount ("90 g") |
| Vorrat | card on top       | a generic food of the card fits (its plus takes the typed amount) | "für 500 g" | all fitting rows of the card for 500 g, own packs too; second line ends with "500 g"; the stock text in the first line (K50) | as in Essen |
| Vorrat | card on top       | no generic food of the card fits                  | "je 100 g/ml"             | per 100; the second line ends with what the plus takes (K50) | the same |
| Vorrat | "Bestimmte Marke" | always (the plus takes the whole pack, U6)        | "je 100 g/ml"             | per 100; the second line ends with the package size, or, for a row without a known size, with the typed amount its plus takes (K50; Review 2026-12-24, proposal, user may object) | the same |
Changed 2026-12-24 (Zeile K2; user 2026-12-24, "nehmen k2", picture right
column: "für 1 kg" above Mehl "3.480 kcal" ... "1 kg"): a row converted for
the typed amount ends its second line with that amount, as the values are
for it (K50); the stock text stands in the first line. Superseded: "The
typed amount itself no longer stands in a row" (A1). In the table "The
rows, A1" below, a converted row's "nothing" or stock text at the right end
now reads: the typed amount at the right end of the second line, the stock
text at the right end of the first line; a row per 100 under "je 100 g/ml"
ends with what the plus takes (K50). The line reads the
amount as K60 does: "für 200 g" for "200g", "für 2 kg" for "2kg", "für
1500 ml" for "1,5 l", "für 0,4 g" for "0,4 g". "Nährwerte fehlen" stays as
it is (K19); known kcal in such a row follow the line (K19, A1). How the
screen reader reads a converted row: K40. Wide values: K57.
Rounding as everywhere: kcal whole, with the thousands dot ("1.160 kcal");
F, KH, E with at most one decimal, without a trailing ",0" ("F 1", "KH 25");
a value under 0,05 shows "0". The values are computed from the exact
per-100 values and rounded once. In Beleg, Kombinieren,
Rezept and "Produkt wechseln" the whole text is searched, as today, so a
receipt line such as "HAFERFL ZART 500G" is still searched whole (proposal
2026-12-23, user may object).
What is searched and what the plus takes (round 3; the column "Rows" is A1
and replaces the column "Right end of the second line"):
| Way in | Typed           | Searched for   | Plus takes                                  | Rows (A1)                    |
| ------ | --------------- | -------------- | ------------------------------------------- | ---------------------------- |
| Essen  | "200g apfel"    | "apfel"        | Apfel, 200 g                                | "für 200 g"; see the table below |
| Essen  | "apfel 200 g"   | "apfel"        | Apfel, 200 g                                | the same as "200g apfel"     |
| Essen  | "milch 400ml"   | "milch"        | Milch, 3,5 % Fett, 400 ml                   | "für 400 ml"; see below      |
| Essen  | "milch 1,5 l"   | "milch"        | 1500 ml                                     | "für 1500 ml" (K60); Milch, 3,5 % Fett "930 kcal", F 52,5, KH 72, E 49,5 |
| Essen  | "apfel 200 ml"  | "apfel"        | 90 g (the unit does not fit; K23)           | see below                    |
| Essen  | "2 eier"        | "2 eier"       | as without an amount (K23)                  | as without an amount (K50)   |
| Essen  | "milch 3,5 %"   | "milch 3,5 %"  | as without an amount                        | as without an amount (K50)   |
| Essen  | "skyr 200 g", own pack Skyr with 100 g left | "skyr" | 100 g, at most what is left (S19) | values for 200 g, "100 g da", right end "100 g" (P1); see below |
| Essen  | "200g apfel", own pack Apfel with 1 Stück left at 125 g | "apfel" | 1 Stück, 125 g, at most what is left (S19) | values for 200 g, "1 Stück da", right end "1 Stück" (P1) |
| Vorrat | "mehl 1kg"      | "mehl"         | Mehl, 1000 g, without the sheet (K36 not asked) | card "für 1 kg" (K60); generic Mehl (348 kcal, F 1, KH 72, E 10 per 100 g) "3.480 kcal", F 10, KH 720, E 100 |
| Vorrat | "apfel 500 g"   | "apfel"        | Apfel, 500 g, without a question            | see below                    |
| Vorrat | "skyr 200 g", brand hit pack 500 g | "skyr" | 1 Packung, 500 g (a pack stays a whole pack, U6) | "Bestimmte Marke" "je 100 g/ml", the hit per 100 g as K50; see below |
| Essen  | "200g apfel", tap on the row "Apfel" | "apfel" | the page starts with 200 g          | the row as below             |
| Essen  | "nüsse 12,5 g"  | "nüsse"        | 12,5 g, exactly (S64)                       | "für 12,5 g"; a hit "Walnüsse" (600 kcal, F 60, KH 12, E 16 per 100 g) "75 kcal", F 7,5, KH 1,5, E 2 |
| Essen  | "0,4 g salz"    | "salz"         | 0,4 g, exactly                              | see below                    |
| Essen  | "200g apfel", tap on the own pack "Apfel", 3 Stück da at 125 g | "apfel" | its page counts in pieces and starts with the count that gives 200 g, 1,6 Stück, not rounded; saving eats 200 g | the row as below |
| Essen  | "skyr 200 g", own pack Skyr: an opened pack with 100 g and a closed one with 500 g | "skyr" | 200 g from the pack that holds 200 g, the closed one (S19) | values for 200 g, "600 g da" (K16) |
Decimals count exactly, pieces follow the typed weight, and the pack comes
from the one that holds the amount (proposal 2026-12-24, user may object).
The field keeps the text as I typed it. The unit is read apart from case
("200G") and with or without a space (proposal 2026-12-23 (criteria), user
may object).

The rows, A1. Example values per 100 g or 100 ml (the Apfel values are the
real ones of the mocks; the others are fixtures for the test): generic Apfel
58 kcal, F 0,5, KH 11,7, E 0,4; Vergro 52, F 0,5, KH 11,2, E 0,5; Trimm 43,
F 0,1, KH 10,2, E 0,1; Gala Bio Demeter 54, F 0,2, KH 12,5, E 0,3 (the
three from the picture, column A); "Apfelsaft", Edeka, 39 kcal, F 0,1, KH 9,
E 0,1 per 100 ml; own pack "Skyr", Milbona, 63 kcal, F 0,2, KH 4, E 11;
own pack "Brötchen", 270 kcal, F 2, KH 52, E 9, counted in pieces, no piece
weight; generic "Milch, 3,5 % Fett" 62 kcal, F 3,5, KH 4,8, E 3,3 per
100 ml; brand "Milch", Weihenstephan, 64 kcal, F 3,5, KH 4,8, E 3,4 per
100 ml; brand "Milchbrötchen", 330 kcal, F 9, KH 52, E 9 per 100 g;
"Kräutersalz", 25 kcal, F 0,5, KH 4, E 1 per 100 g.
| Way in | Typed | Everything the page holds | Line above the card | Line beside "Bestimmte Marke" | Rows show (kcal in the bar; F, KH, E; right end of line 2; stock text in line 1) (changed 2026-12-24, Zeile K2: the right ends follow K50; the brand rows without a serving take 100 g or 100 ml, K23) |
| ------ | ----- | ------------------------- | ------------------- | ----------------------------- | ------------------------------------- |
| Essen  | "200g apfel" | card: generic Apfel; brands: Vergro, Trimm, Gala Bio Demeter | "für 200 g" | "für 200 g" | Apfel "116 kcal", F 1, KH 23,4, E 0,8, "200 g"; Vergro "104 kcal", F 1, KH 22,4, E 1, "200 g"; Trimm "86 kcal", F 0,2, KH 20,4, E 0,2, "200 g"; Gala Bio Demeter "108 kcal", F 0,4, KH 25, E 0,6, "200 g" (the values from the picture, column A) |
| Essen  | "200g apfel" | card: own pack "Apfel" (the generic Apfel in the Vorrat, 3 Stück da at 125 g); brands: Vergro | "für 200 g" | "für 200 g" | Apfel "116 kcal", F 1, KH 23,4, E 0,8, "200 g", "3 Stück da" in line 1; Vergro as above. The plus on Apfel takes 200 g (at most what is left, S19) |
| Essen  | "200 g brötchen" | card: own pack "Brötchen", 4 Stück da, no piece weight | "für 200 g" | – (no brand) | Brötchen "540 kcal", F 4, KH 104, E 18, "200 g", "4 Stück da" in line 1. The plus opens its page, which starts as without a typed amount: it counts pieces, and without a piece weight 200 g cannot be turned into pieces (S59, K23; Review 2026-12-24, proposal, user may object) |
| Essen  | "skyr 200 g" | card: own pack "Skyr", Milbona, 100 g da | "für 200 g" | as the brands found | Skyr "126 kcal", F 0,4, KH 8, E 22, "100 g" at the right end, "100 g da" in line 1. The plus takes 100 g; the values stay for 200 g (K50; user 2026-12-24, "Ja, ändern", P1; was: "the row stays at 200 g", P) |
| Essen  | "200g apfel" | card: own pack "Apfel" (the generic Apfel in the Vorrat, 1 Stück da at 125 g); brands: Vergro | "für 200 g" | "für 200 g" | Apfel "116 kcal", F 1, KH 23,4, E 0,8, "1 Stück" at the right end, "1 Stück da" in line 1; Vergro "104 kcal", "200 g". The plus on Apfel takes 1 Stück, 125 g (S19; P1) |
| Essen  | "200g apfel" | card: generic Apfel; brands: Vergro, "Apfelsaft" Edeka (per 100 ml) | "für 200 g" | "für 200 g" | Apfel and Vergro as above; Edeka "39 kcal", F 0,1, KH 9, E 0,1, "je 100 ml". The plus on Edeka takes its usual amount (K23) |
| Essen  | "milch 400ml" | card: generic "Milch, 3,5 % Fett"; own pack "Milch", Weihenstephan, 231 ml da; brands: "Milchbrötchen" | "für 400 ml" | "je 100 g/ml" (no brand row fits) | own pack Milch "256 kcal", F 14, KH 19,2, E 13,6, "231 ml" at the right end, "231 ml da" in line 1, its plus takes 231 ml; the values stay for 400 ml (K50; user 2026-12-24, "Ja, ändern", P1; was: "400 ml"); Milch, 3,5 % Fett "248 kcal", F 14, KH 19,2, E 13,2, "400 ml"; Milchbrötchen "330 kcal", F 9, KH 52, E 9, "100 g" (what its plus takes) |
| Essen  | "milch 400ml" | card: generic "Milch, 3,5 % Fett"; brands: Weihenstephan "Milch", "Milchbrötchen" | "für 400 ml" | "für 400 ml" | Milch, 3,5 % Fett as above; Weihenstephan "256 kcal", F 14, KH 19,2, E 13,6, "400 ml"; Milchbrötchen "330 kcal", F 9, KH 52, E 9, "je 100 g" |
| Essen  | "apfel 200 ml" | card: generic Apfel; brands: Vergro, Trimm (all per 100 g) | "je 100 g/ml" | "je 100 g/ml" | Apfel "58 kcal", F 0,5, KH 11,7, E 0,4, "90 g" (no "je 100 g"); Vergro "52 kcal", F 0,5, KH 11,2, E 0,5, "100 g"; Trimm per 100 g, "100 g". The plus on Apfel takes 90 g |
| Essen  | "apfel 200 ml" | card: generic Apfel; brands: Vergro, "Apfelsaft" Edeka (per 100 ml) | "je 100 g/ml" | "für 200 ml" | Apfel per 100 g, "90 g"; Edeka "78 kcal", F 0,2, KH 18, E 0,2, "200 ml"; Vergro "52 kcal", F 0,5, KH 11,2, E 0,5, "je 100 g" |
| Essen  | "200g apfel" | brand hit "Apfelchips", 42 kcal per 100 g, no fat value | as the card | "für 200 g" | Apfelchips "84 kcal" in the bar, "Nährwerte fehlen", nothing at the right end, the pencil (K19) |
| Essen  | "0,4 g salz" | card: none; brand: "Kräutersalz" | none (the card is empty) | "für 0,4 g" | Kräutersalz "0 kcal", F 0, KH 0, E 0, "0,4 g" |
| Essen  | "2 kg apfel" | card: generic Apfel; brands: Vergro | "für 2 kg" | "für 2 kg" | Apfel "1.160 kcal", F 10, KH 234, E 8, "2 kg"; Vergro "1.040 kcal", F 10, KH 224, E 10, "2 kg"; all whole in their columns (K57) |
| Vorrat | "apfel 500 g" | card: generic Apfel, also lying in the Vorrat with 3 Stück (one row, S54); brands: Vergro, pack 1 kg | "für 500 g" | "je 100 g/ml" | Apfel "290 kcal", F 2,5, KH 58,5, E 2, "500 g", "3 Stück da" in line 1, its plus takes Apfel 500 g without a question; Vergro "52 kcal", F 0,5, KH 11,2, E 0,5, "1 kg" at the right end (K50), its plus 1 Packung, 1 kg |
| Vorrat | "skyr 200 g" | card: own pack "Skyr", Milbona, pack 500 g, 300 g da, no generic food in the answer; brands: "Skyr", Ehrmann, pack 450 g | "je 100 g/ml" (no generic food takes the amount) | "je 100 g/ml" | own pack Skyr "63 kcal", F 0,2, KH 4, E 11, "300 g da", "500 g" at the right end, plus 1 Packung, 500 g; Ehrmann per 100 g, "450 g" at the right end (K50), plus 1 Packung, 450 g |
| Vorrat | "skyr 200 g" | the same, and the answer also holds a generic "Skyr" | "für 200 g" | "je 100 g/ml" | the generic Skyr for 200 g, "200 g", its plus Skyr 200 g; own pack Skyr "126 kcal", F 0,4, KH 8, E 22, "200 g" (P), "300 g da" in line 1, its plus still 1 Packung, 500 g |
Above an empty card (no own pack, no generic food) no line stands, with or
without a typed amount, as no card stands (proposal 2026-12-24, user may
object).
| Way in | Typed          | Row "Apfel" (generic, 58 kcal)                       |
| ------ | -------------- | ---------------------------------------------------- |
| Essen  | "200g apfel"   | "für 200 g" above the card; "116 kcal", F 1, KH 23,4, E 0,8; "200 g" at the right end of the second line (Zeile K2; was nothing) |
| Beleg  | "200g apfel"   | the whole text "200g apfel" is searched, as today; no line "für …" (A1 changes nothing in Beleg, Kombinieren, Rezept, "Produkt wechseln") |
Must not: a word list of foods; the amount sent to the search server as part
of the name; (Zeile K2) a converted row without the typed amount at its right
end; kcal per 100 g under a line "für 200 g" without "je 100 g" in that row;
"für 200 g" above a group none of whose rows is for 200 g; a stock text and
"je 100 ml" in one row.
Phone only: no.
Changed 2026-12-28 (K88, Indikator 2026-12-26): the column "Line at the
group's right" and the columns "Line above the card" and "Line beside
'Bestimmte Marke'" no longer show; what they said stands in each row's
comparison bar: "für 200 g" for a converted row, "je 100 g" or "je 100 ml"
for a row per 100. Which rows are converted stays as the tables say. A row
that does not fit ends line 2 with what its plus takes (K50, proposal
2026-12-28), not "je 100 ml". The "Must not" reads: kcal per 100 g in a
row whose bar says "für 200 g"; a bar "für 200 g" on a row not converted;
a stock text in a row whose unit does not fit.

## #940, round 4: the form (part C)

### K67 – Values from a hit stand in the form with a decimal comma and are saved exactly
Source: Fund G19 (phone test 2026-12-24: "0.5 g", "0.1 g" with a point in
the form when the values came from a hit, picture s7-form.png); round 4
part C; K7 for the question on leaving; proposal 2026-12-24, user may
object, for the rest.
Wherever the product form opens filled in with values from a hit (a brand
hit or "Zuletzt" in Beleg, "Produkt wechseln" and Kombinieren, K54, K66; a
hit that lacks some values in Essen or Vorrat, K19, K55), each number
stands as the app writes numbers in the app's language: in German with a
comma. A whole number has no decimals. The value is shown exactly as the
hit has it, not rounded.
| The hit has    | Field shows, German | Field shows, English |
| -------------- | ------------------- | -------------------- |
| fat 0.5 g      | "0,5"               | "0.5"                |
| salt 0.1 g     | "0,1"               | "0.1"                |
| protein 7.25 g | "7,25"              | "7.25"               |
| 52 kcal        | "52"                | "52"                 |
| carbs 45.0 g   | "45"                | "45"                 |
| no fat value   | empty               | empty                |
| I do in the form (German, opened from a hit with fat 0.5 g, salt 0.1 g) | Then |
| ------------------------------------------------------------------- | ---- |
| close it without a change                                           | it closes, no question (K7) |
| save it without a change                                            | the saved product has fat 0.5 g and salt 0.1 g exactly (not 5 g, not 0 g, not 1 g) |
| change fat to "0,6", save                                           | fat 0.6 g                       |
| change fat to "0,6", close                                          | asks "Produkt verwerfen?" (K7)  |
| change fat to "0,6", then back to "0,5", close                      | no question (K7: as it opened)  |
Must not: "0.5" with a point in the German form; a question on leaving an
unchanged form; a value changed by opening and saving the form.
Phone only: no.

## #940, round 4: Produkt ersetzen (part B)

Sources of this section: round 4 part B with its KORREKTUR (see the source
list at the top of "Die neue Suche"). The user decided on 2026-12-24 that
"Produkt ersetzen" opens the new search, as a sheet, without collecting:
"produkt ersetzen sieht komisch aus. kann man da die neue suche einabuen
irgendwie?" and "aber ersetzen ist dann die suche ohne mehrfachauswahl und
als sheet". Every other rule here is proposal 2026-12-24, user may object.
Older criteria of this file that say "Produkt wechseln" for this way in
mean this sheet (see "Words used below").
Example data used below:
| Food                                   | Values per 100 g or 100 ml          | Note                                |
| -------------------------------------- | ----------------------------------- | ----------------------------------- |
| Vorrat item "Apfel" (the one replaced) | 52 kcal, F 0, KH 13,8, E 0,3        | 1 Stück left, a photo               |
| brand hit "Skyr", Milprima             | 58 kcal, F 0,5, KH 4                | pack 500 g, barcode 23922181, photo |
| generic food "Banane"                  | 79 kcal, F 0,4, KH 15,89, E 1,32    | "1 Stück" 120 g                     |
| generic food "Milch, 3,5 % Fett"       | 62 kcal per 100 ml                  | a drink                             |

### K68 – "Produkt ersetzen" opens the search as a sheet, filled in with the item's name
Source: user 2026-12-24 (both sentences above); Fund G17 (the old sheet,
pictures s7-blatt.png, s7-blatt3.png), Fund G21 (the hint wrapped, picture
s7-zuletzt.png); K9 (S31: the search opens with the text in the field, as
Beleg does; S32: keyboard closed); proposal 2026-12-24, user may object,
for the hint's words and the rest.
Given: in the Vorrat I open the item "Apfel" (1 Stück left, nothing used
up).
When: I tap "Produkt ersetzen" on its page.
Then: the search opens at once as a sheet from the bottom, above the item's
page. The field holds the text "Apfel", and the hits for "Apfel" stand
there at once, as for a typed "Apfel" (K14, with K70). The keyboard is
closed (S32).
The sheet has, from top to bottom:
- a drag handle;
- the search field with the back arrow of the search at its left ("Zurück";
  it closes the sheet, K69; changed 2026-12-24, (D) proposal, user may
  object, was: a closing "X", which stood beside the "x" as a second equal
  one) and, while it holds text, the "x" that empties it (K9); beside it the
  scan button (K11);
- the hits (own packs and generic foods in one card, then "Bestimmte
  Marke", K14), or "Zuletzt" while the field is empty (K12);
- "Mit KI schätzen" and "Selbst eintragen" (K13).
A tap on a generic food opens a short question above the sheet (K72).
| The field                        | Shows                                     |
| -------------------------------- | ----------------------------------------- |
| when the sheet opens             | the text "Apfel", and its hits            |
| I empty it with the "x"          | the hint "Womit ersetzen?", and "Zuletzt" |
| I type "skyr"                    | the hits for "skyr"                       |
The hint "Womit ersetzen?" stands on one line at text size 1.0 on phones
360 and 384 dp wide, as K49 asks for the hints of Essen and Vorrat. In
English: "Replace with what?".
Must not: a plus, a check mark, the collection bar with a count (K24) or
the list (K28: no collecting); any bar at the bottom of the sheet, also no
replace bar (superseded 2026-12-24 by K72, user "ich nehme c");
the hint "Noch etwas?"; a second title above the field (no "Produkt
ersetzen", no "Produkt auswählen", no item name as a subtitle); the old
sheet "Produkt auswählen" with its guessed candidates and its entry
"Produkt suchen oder Barcode scannen"; a closing "X" at the left of the
field.
Superseded: the old sheet "Produkt auswählen" as the first step of
"Produkt ersetzen" (inventory K15 retired), and S57's hint "Welches Produkt
ist es?" (K9). The old sheet "Produkt auswählen" is deleted: only
"Produkt ersetzen" ever opened it. The receipt is unchanged: its button
"Produkt wechseln" goes its own way, as before (proposal 2026-12-24, user
may object). "Neu schätzen" (the same search
started on the AI page) stays a full page.
Phone only: no.

### K69 – The sheet: its height, the keyboard, and the ways to close it
Source: user 2026-12-24 ("als sheet"); round 4 part B ("Das Blatt schließt
mit X, Wisch nach unten, Zurück; der Artikel bleibt dann unverändert");
K13 and K58 for the actions above the keyboard; proposal 2026-12-24, user
may object, for the height, the dimmed strip and the rest. Changed
2026-12-24, (D) proposal, user may object: where round 4 says "mit X", the
back arrow of the search closes the sheet, because two equal "X" stood in
one field.
Height: the sheet reaches from the bottom of the screen up to 90 % of the
screen height below the status bar, so a strip of the item's page stays
visible, dimmed, above it. Its top edge stays where it is when the hits
load, when the field is emptied, and when the keyboard opens or closes.
With the keyboard open, the search field stays visible at the top of the
sheet, and "Mit KI schätzen" and "Selbst eintragen" stand directly above
the keyboard (K13); the hits scroll between them.
| I do                                                      | Then                                                  |
| --------------------------------------------------------- | ----------------------------------------------------- |
| tap the back arrow at the left of the field               | the sheet closes; the item's page shows "Apfel" unchanged |
| drag the sheet down by its handle or its search row       | the sheet closes; "Apfel" unchanged                   |
| press the phone's back, keyboard closed                   | the sheet closes; "Apfel" unchanged                   |
| press the phone's back, keyboard open                     | the keyboard closes; the sheet stays, with its text and hits |
| tap the dimmed strip of the item's page above the sheet   | the sheet closes; "Apfel" unchanged                   |
| swipe down inside the hits while they are scrolled down   | the hits scroll up; the sheet stays                   |
| tap the "x" in the field                                  | only the field empties (K68); the sheet stays         |
"Unchanged" means: the item keeps its name, brand, picture, values and
amount, and nothing is written to the shared catalog. Closing asks nothing,
also with text typed: nothing is lost but the search text.
Must not: the item changed, or anything saved, by closing the sheet; the
sheet jumping in height while I type.
Phone only: how the drag feels; the real keyboard height (K58).

### K70 – The item being replaced never stands in the sheet as a food to pick
Source: Fund G20 (picture s7-hub.png: the search showed the item itself as
"1 Stück da"); round 4 part B ("Andere eigene Packungen bleiben"); K14
(S33, S54), K16 (several packs make one row), K51 for a scan; proposal
2026-12-24, user may object, for the rows below.
The item I opened the sheet from is left out of the own packs, of
"Zuletzt" and of the hits of a scan. Everything else stands as K12, K14,
K16 and K51 say. Because the item no longer stands on top, a hit that K14
hides only because of it (S33 for the same barcode, S54 for the same
generic food) stands in its normal place, without a stock text.
| The item replaced                                     | In the Vorrat besides it                       | The field or action  | The sheet shows                                                             |
| ----------------------------------------------------- | ---------------------------------------------- | -------------------- | --------------------------------------------------------------------------- |
| "Apfel", 1 Stück, a photo, no barcode                 | nothing else named Apfel                       | "Apfel"              | no own pack "Apfel"; the generic "Apfel" and the brand hits as usual         |
| "Apfel", 1 Stück                                      | another item "Apfel" of the same food, 3 Stück | "Apfel"              | the own pack "Apfel" with "3 Stück da" (only the other item; not "4 Stück da") |
| "Apfel", 1 Stück                                      | an item "Apfelmus", 710 g                      | "Apfel"              | the own pack "Apfelmus", "710 g da"                                         |
| "Skyr", Milbona, barcode B, 500 g                     | nothing else                                   | "Skyr"               | no own pack "Skyr"; the brand hit "Skyr Milbona" with barcode B under "Bestimmte Marke", without a stock text |
| "Skyr", Milbona, barcode B                            | nothing else                                   | a scan of barcode B  | the hits of barcode B, none as an own pack, none with "… da"                |
| the generic food "Apfel", 1 Stück of 125 g            | nothing else                                   | "Apfel"              | no own pack; the generic row "Apfel" from the server, 58 kcal, without a stock text |
| "Apfel", 1 Stück (it was picked from the search once) | nothing else of that food                      | the field emptied    | "Zuletzt" without a row for that Apfel                                      |
| "Apfel", 1 Stück (picked once)                        | another item of the same food, 3 Stück         | the field emptied    | "Zuletzt" with that Apfel, "3 Stück da"                                     |
Must not: the item itself as a row with its own stock ("1 Stück da"); its
stock counted into the stock text of another row.
Phone only: no.

### K71 – A brand hit, a "Zuletzt" food, "Selbst eintragen" and an AI estimate end in "Ersetzen"
Source: Fund G18 (picture s7-form.png: the form's button said "Erstellen"
though I replace); round 4 part B ("der Knopf heißt 'Ersetzen' statt
'Erstellen'"); K66 for what the form holds; K19 for a hit without values;
K13 for the two actions; proposal 2026-12-24, user may object, for the
own pack and the AI page.
The steps stay as they are today for this way in; only the word on the
button that finishes them changes. Wherever such a step ends in the
product form or on the AI page, the button that hands the food back for
the replace (K74) reads
"Ersetzen" (English: "Replace"), never "Erstellen".
| In the sheet I tap                                              | Opens                                                         | The finishing button |
| --------------------------------------------------------------- | ------------------------------------------------------------- | -------------------- |
| the brand hit "Skyr", Milprima                                  | the form with Skyr, Milprima, 500 g, 58 kcal, barcode 23922181, its photo (K66) | "Ersetzen" |
| a "Zuletzt" food that is not a generic food ("Birne", Babylove) | the form with its values, package size empty (K54, K66)       | "Ersetzen"           |
| an own pack that is not a generic food (another item "Skyr")    | the form with that product's values (as K66)                  | "Ersetzen"           |
| a hit with "Nährwerte fehlen", or its pencil ("Energydrink")    | the form to fill in the values (K19, K66)                     | "Ersetzen"           |
| "Selbst eintragen"                                              | the form, filled in with the item's own name and values to change (inventory GF9: "keep the AI's values", "'Gramm pro Stück' left at 125") | "Ersetzen" |
| "Mit KI schätzen"                                               | the AI page (K8); once it has estimated, its button that takes the estimate | "Ersetzen"     |
| a generic food                                                  | no page: the short question above the sheet (K72; changed 2026-12-24, user "ich nehme c", was: the replace bar) | "Ersetzen" in the question |
K66's "nothing from the old item" holds for picked hits and "Zuletzt"
foods; "Selbst eintragen" starts from the item itself, as inventory GF9
describes.
Given: "Apfel" (1 Stück, 52 kcal) replaced by "Skyr", Milprima, with
"Ersetzen" in the unchanged form.
Then: the sheet closes (K74); once the item's page has saved, it closes
too, and the Vorrat list shows the item as "Skyr", Milprima, 58 kcal per
100 g, with the Skyr photo and nothing of Apfel (K66). (Changed 2026-12-24,
round 5 A2, proposal by the session, user may object: was "the item's
page shows" the new food; built so on master.)
Must not: "Erstellen" on any step of this way in; the item replaced by a
tap on a brand hit, a "Zuletzt" food, a generic food or a pencil alone,
before "Ersetzen".
Phone only: no.

### K72 – A tap on a generic food asks a short question; only its "Ersetzen" replaces
Source: user 2026-12-24 on the picture of three versions
(`bilder/Ersetzen.png`): "ich nehme c" (version C, "Kurze Frage": the two
pictures with an arrow, the question "Banane durch Apfel ersetzen?", the
sentence "Danach steht 1 Stück Apfel im Vorrat, 58 kcal je 100 g.", the
buttons "Abbrechen" and "Ersetzen"); Fund G22 (picture s7-banane.png:
"Banane" replaced at once); round 4 KORREKTUR ("erst der Knopf ersetzt");
K29 (S47) for a generic own pack and "Zuletzt"; core widgets C6, C7, C11
for the dialog; proposal 2026-12-24, user may object, where marked (P).
Superseded 2026-12-24 (user, "ich nehme c"): the replace bar with the
picked row and its border (round 5 A1, version A); before it the values
page (round 4) and the immediate replace (Fund G22).
When: in the sheet I tap a generic food: a generic row, a generic food that
stands as an own pack (S47), or a generic food in "Zuletzt".
Then: the keyboard closes, and a dialog in the middle opens above the sheet
(core widgets C6, with the exception named there). From top to bottom:
- the picture of the item, an arrow, the picture of the new food; each
  picture as the row and the item's page show it, without one the usual
  sign of that food (core widgets G15) (P for the rule);
- the question "Banane durch Apfel ersetzen?" (English: "Replace Banane
  with Apfel?");
- one sentence with the amount the item will have (K73) and the kcal of the
  new food per 100 g, or per 100 ml for a drink (table below);
- two buttons side by side: at the left "Abbrechen", quiet (tonal grey, text
  in the normal text colour); at the right "Ersetzen", filled in the accent
  colour (English: "Cancel", "Replace").
Names stand as the rows name them. Kcal are whole numbers, as in the rows;
a whole kilogram or litre reads "kg" or "l" (K60).
In the sentence a line never breaks inside the amount ("1,5 kg", "6 Stück"),
between the kcal number and "kcal", nor between "100" and "g" or "ml"
(proposal 2026-12-24, user may object).
The sentence (P for every row but the first; the rule: "steht" when the
number shown is exactly 1, else "stehen"):
| Item replaced                         | Tapped                                  | Sentence                                                              |
| ------------------------------------- | --------------------------------------- | --------------------------------------------------------------------- |
| "Banane", 1 Stück                     | generic "Apfel", 58 kcal per 100 g      | "Danach steht 1 Stück Apfel im Vorrat, 58 kcal je 100 g."             |
| "Apfel", 6 Stück                      | generic "Banane", 79 kcal per 100 g     | "Danach stehen 6 Stück Banane im Vorrat, 79 kcal je 100 g."           |
| "Reis, roh", 1000 g                   | generic "Apfel"                         | "Danach steht 1 kg Apfel im Vorrat, 58 kcal je 100 g."                |
| "Mehl", 500 g                         | generic "Apfel"                         | "Danach stehen 500 g Apfel im Vorrat, 58 kcal je 100 g."              |
| "Reis, roh", 1500 g                   | generic "Apfel"                         | "Danach stehen 1,5 kg Apfel im Vorrat, 58 kcal je 100 g."             |
| "Milch", 1000 ml                      | generic "Milch, 3,5 % Fett", 62 kcal per 100 ml | "Danach steht 1 l Milch, 3,5 % Fett im Vorrat, 62 kcal je 100 ml." |
| "Milch", 250 ml                       | generic "Milch, 3,5 % Fett"             | "Danach stehen 250 ml Milch, 3,5 % Fett im Vorrat, 62 kcal je 100 ml." |
| "Milch", 1000 ml                      | generic "Apfel" (counted in g, K73)     | "Danach steht 1 kg Apfel im Vorrat, 58 kcal je 100 g."                |
| an item whose amount cannot be known (K73), "Banane" | generic "Apfel"          | "Apfel hat 58 kcal je 100 g."                                         |
| "Banane", 1 Stück                     | the own pack "Apfel" (S47)              | as the first row                                                      |
| "Banane", 1 Stück                     | generic "Apfel" in "Zuletzt"            | as the first row                                                      |
The question with a name that has a comma: "Reis, roh durch Milch, 3,5 %
Fett ersetzen?", without quotes around the names (P).
English (P): "Afterwards 1 piece of Apfel is in stock, 58 kcal per 100 g.",
"Afterwards 6 pieces of Banane are in stock, 79 kcal per 100 g.",
"Afterwards 1 kg of Apfel is in stock, …", "Afterwards 500 g of Apfel are in
stock, …"; amount unknown: "Apfel has 58 kcal per 100 g."
What I do while the question is open:
| I do                                                         | Then                                                        |
| ------------------------------------------------------------ | ----------------------------------------------------------- |
| tap "Ersetzen"                                               | the dialog and the sheet close and hand the generic food back; the item's page saves it, then closes too (K74) |
| tap "Ersetzen" while the amount cannot be known (K73)        | the dialog closes and "Wie viel Apfel?" opens (K36); after the answer, as the row above; closing that question hands back nothing and shows the sheet as before the tap, nothing replaced, no dialog again (P) |
| tap "Abbrechen"                                              | the dialog closes; the sheet stands as before the tap: the same text, the same hits, the keyboard closed; nothing replaced (P for the keyboard) |
| tap beside the dialog (also on the dimmed strip of the item's page, K69) | the same as "Abbrechen": only the dialog closes, not the sheet (P) |
| press the phone's back                                       | the same as "Abbrechen" (P)                                 |
| tap the row twice quickly                                    | one dialog opens, not two (P)                               |
| tap "Ersetzen" twice quickly                                 | the item is replaced once (P)                               |
A brand hit, a "Zuletzt" food that is not a generic food, a hit without
values, "Mit KI schätzen" and "Selbst eintragen" open no dialog; they work
as K71 says, with the form or the AI page and its button "Ersetzen", and no
second question comes after that "Ersetzen" (P).
After "Ersetzen" the item is the generic food as K29 (S47) and inventory
GF6, GF9 say: no product editor, it stays a generic food, private.
Large text (P): long names wrap in the question and the sentence; nothing is
cut and no "…". At text size 2.0 on a 360 dp phone every word is readable;
when the text does not fit, it scrolls inside the dialog and both buttons
stay visible below it. The buttons follow core widgets C7 and C11: side by
side, at least 48 high; when a word of a label does not fit into half the
width, they stand one above the other, "Ersetzen" on top, each the full
width; no word broken inside, no "…".
Screen reader (P): the dialog is announced with its question ("Banane durch
Apfel ersetzen?"); the sentence is read after it; the two pictures and the
arrow are not read; the buttons read "Abbrechen" and "Ersetzen".
Must not: the item replaced by the tap on the row, or by any way out of the
dialog but "Ersetzen"; a bar at the bottom of the sheet, a border, or a row
that stays picked; a page with the values of the generic food; an amount
field, a counter, "Planen", a day or meal choice in the dialog; the product
form for a generic food; an X in the dialog (core widgets C9).
Phone only: whether the dialog reads as "this one will replace that one",
and how the pictures look.

### K73 – The amount after replacing
Source: K29 (S47: a generic food is taken "as the generic row would"),
K14 (S58: "Beim Tausch ohne bekannte Menge wird dann gefragt, nie eine
Portion als Bestand genommen"), K66 (the hit's package size), inventory GF9
("The amount stays 1000 g, as for any swap today"); proposal 2026-12-24,
user may object, for the rows and for the rule between K66 and GF9.
Round 4 changes the way to the replace; for the amount it settles only
what the older criteria left open:
- a generic food (K72): an amount in g or ml keeps its number and takes
  the unit of the new food (1000 ml replaced by a food counted in g is
  1000 g); pieces stay pieces of the new food, and become their weight where
  it counts none; a portion of the generic food is never taken as its stock
  (S58);
- a product with its own package size in the form (K71): the item takes
  that size (K66) and keeps its count;
- a product without a package size, also a hit whose size says only one
  piece without a weight ("1pcs", K33 round 5 A4): the form asks for the
  size before it can be finished (K66), and the item takes the size I
  enter there (proposal 2026-12-24, user may object);
- the amount cannot be known, either because the Vorrat cannot be loaded
  (S58) or because the Vorrat item names no amount: the question "Wie viel
  …?" comes after "Ersetzen"; one piece is never taken (proposal
  2026-12-24, user may object; superseded: a Vorrat item without an amount
  took "1 Stück, 125 g" of Apfel, a guess about the stock).
| Item replaced                              | Replaced by (with "Ersetzen")             | Item afterwards                                     |
| ------------------------------------------ | ----------------------------------------- | --------------------------------------------------- |
| "Reis, roh", 1000 g                        | generic "Apfel"                           | "Apfel", 1000 g                                     |
| "Apfel", 6 Stück                           | generic "Banane"                          | "Banane", 6 Stück                                   |
| "Apfel", 1 Stück                           | brand hit "Skyr", Milprima, size 500 g    | "Skyr", count 1, package size 500 g                 |
| "Reis, roh", 1000 g                        | brand hit "Langkornreis", Ja!, no size; the form asks for the size, I enter 1000 g | "Langkornreis", package size 1000 g (K66) |
| any item, the Vorrat cannot be loaded (S58) | generic "Banane"                         | as the next row                                     |
| a Vorrat item that names no amount         | generic "Apfel"                           | a tap on "Ersetzen" asks "Wie viel Apfel?" (K36); never "1 Stück, 125 g" |
| an item whose amount cannot be known (either case above) | generic "Banane"            | the short question's sentence reads only "Banane hat 79 kcal je 100 g." (K72); its "Ersetzen" first opens the question for the amount (K36, "Wie viel Banane?"); only after it is answered does the sheet close and hand the food back (K74); closing that question hands back nothing and shows the sheet as before, nothing replaced (changed 2026-12-24, user "ich nehme c": was "from the replace bar") |
Must not: a portion of the new food ("1 Stück" of 120 g, 100 g) taken as
the item's stock (S58).
Phone only: no.

### K74 – Form, scanner and AI page open above the sheet; "Ersetzen" closes everything
Source: round 4 KORREKTUR ("über dem Blatt als ganze Seite, Zurück führt
ins Blatt mit Suchtext"; "KEIN 'Rückgängig', keine neue Meldung"); proposal
2026-12-24, user may object, for the rest. Changed 2026-12-24 (round 5):
the values page is gone (K72: a generic food is replaced from a short
question above the sheet; user "ich nehme c" 2026-12-24); after a successful save the item's page closes too
(A2, proposal by the session, user may object; built so on master;
was: "the item's page shows the new food at once").
The form (K71), the barcode scanner (K11) and the AI page (K13) open as
full pages above the sheet. The sheet stays below them. A generic food
opens no page, only the short question (K72).
| From the sheet with "Apfel" in the field, I open | then I leave it by                 | Then                                                         |
| ------------------------------------------------ | ---------------------------------- | ------------------------------------------------------------ |
| the form of "Skyr", Milprima                     | its "X", unchanged (K7: no question) | the sheet with "Apfel" and its hits, as I left it          |
| the form of "Skyr", a value changed              | its "X", "Verwerfen" on the question (K7) | the sheet with "Apfel" and its hits                   |
| the scanner                                      | the phone's back, nothing scanned  | the sheet with "Apfel" and its hits                          |
| the scanner                                      | a scan of 23922181                 | the sheet with the code in the field and its hits (as K51, without a plus); nothing replaced yet |
| the AI page                                      | its back, nothing estimated        | the sheet with "Apfel" and its hits                          |
| any of these, or the short question of a generic food (K72) | "Ersetzen"     | the sheet and every page above it close at once and hand the food back; the item's page saves the replace, as today, and then closes too |
"Ersetzen" closes everything at once; the save happens afterwards on the
item's page, as today (session decision, proposal 2026-12-24, user may
object: a failing save is rare, writes work offline). When that save
fails: K76 (the item's page stays open with the message). The one exception
is the question for the amount (K73): it opens from the short question's
"Ersetzen" before the food is handed back.
After a successful save the item's page closes as well, and the Vorrat list
shows the item as the new food, with nothing of the old one: "Skyr",
Milprima, 58 kcal per 100 g, the Skyr photo; or "Banane", its icon, 79 kcal
per 100 g (round 5, A2).
What is not offered: no "Rückgängig" and no other new message after
replacing (KORREKTUR: nobody asked for it, and a product written to the
shared catalog could not be taken back).
Must not: a "Rückgängig" or any new message after replacing; the item's
page covered by a sheet that stays open after "Ersetzen"; the item's page
still open with the old food after a successful save; the search text lost
when I come back from one of these pages.
Phone only: the scan itself needs the camera.

### K75 – An item that is partly used up cannot be replaced
Source: the order of round 4 part B (2026-12-24: "an item that is partly
used up cannot be replaced: message as today, no sheet"); the message's
text as the app shows it today; proposal 2026-12-24, user may object.
| Item                                       | I tap "Produkt ersetzen"                 |
| ------------------------------------------ | ---------------------------------------- |
| "Apfel", 1 Stück, untouched                | the sheet opens (K68)                    |
| "Skyr", Milbona, 500 g, 150 g eaten (350 g left) | no sheet; the message "Du kannst den Kandidaten nur tauschen, solange der Artikel noch vollständig vorhanden ist." shows, visible on the item's page; the item stays unchanged |
Phone only: no.

### K76 – Errors show where I can see them, never behind the sheet
Source: round 4 KORREKTUR ("Fehler stehen im Blatt, keine Meldung unten
(sie läge verdeckt)"); K3 to K5 and K14 (S58) for the search; the text
"Aktion fehlgeschlagen. Bitte erneut versuchen." as the app shows it today
when replacing fails; proposal 2026-12-24, user may object; session
decision 2026-12-24 (proposal, user may object) for the failed save: the
sheet is closed by then (K74), so today's message on the item's page is
visible.
| What fails                                         | Shows                                                                           | Where                                          |
| -------------------------------------------------- | ------------------------------------------------------------------------------- | ---------------------------------------------- |
| the product search (both sources)                  | "Produktsuche fehlgeschlagen." with "Erneut versuchen" (K3)                      | in the sheet, in place of the hits             |
| no connection                                      | "Ohne Verbindung keine Suche. Sobald du online bist, wird erneut gesucht." (K3)  | in the sheet                                   |
| the Vorrat cannot be loaded                        | the quiet line "Den Vorrat konnten wir nicht laden." (K14, S58)                  | in the sheet, above the hits                   |
| saving the replace, after "Ersetzen" (from the form, the short question of K72 or the AI page) | "Aktion fehlgeschlagen. Bitte erneut versuchen." | on the item's page, as today; the sheet and the pages above it are already closed (K74) |
After a failed save the item is unchanged: its name, brand, picture,
values and amount stay as before.
Must not: a search error as a message at the bottom while the sheet covers
it; the failed save shown anywhere but on the item's page (no form or sheet
that stays or opens again for it); raw error text; the item
changed by a failed save.
Phone only: no.

### K77 (Look) – The sheet in light and dark, at large text, for the screen reader
Source: K38, K39, K40, K43, K49; proposal 2026-12-24, user may object, for
what differs.
Changed 2026-12-24 (user "ich nehme c"): the replace bar and the picked
row's border are gone; the short question of K72 has its own rules for
large text and the screen reader there.
K38 to K40 hold for the sheet as for the search page.
Its hit rows, "Zuletzt" and the hits of a scan are the row of K85 to K87,
with the right ends of K50 for "Produkt ersetzen" (user 2026-12-24, "nehmen
k2"; the same row everywhere is proposal 2026-12-24 (Zeile K2), user may object).
Only these differ:
- Text size 2.0 on a 360 dp phone: the sheet, the short question (K72) and
  the form show no overflow, and nothing is cut off. The hint "Womit
  ersetzen?" may wrap at text size 2.0 (K43); at 1.0 it stays on one line
  (K68).
- Light and dark: the sheet's surface, its dimmed strip and the short
  question follow the theme; "Ersetzen" in the question is filled in the
  accent colour in both.
- Tap areas of at least 48 by 48: the back arrow of the sheet and both
  buttons of the short question.
| Element                              | Screen reader label   |
| ------------------------------------ | --------------------- |
| back arrow at the left of the field  | "Zurück"              |
| "x" that empties the field           | as it is today (K9)   |
| drag handle                          | not read on its own   |
| the short question (K72)             | announced with its question, "Banane durch Apfel ersetzen?" |
| the two pictures and the arrow in it | not read              |
| its buttons                          | "Abbrechen", "Ersetzen" |
Phone only: contrast, and how the sheet and the question look over the
item's page.

### K78 (Look) – The list ends softly above the two buttons
Source: phone test 2026-12-24, finding G1 (a thin grey edge of the next
row's plus showed above "Mit KI schätzen" and "Selbst eintragen"); (D)
proposal 2026-12-24, user may object.
Where the list scrolls behind the two buttons or the bar, it fades into the
page colour over its last 8 dp. The fade takes no room of its own, so K58
holds unchanged, and a whole row that ends the list shows in full.
Must not: a sliver of the next row standing sharp above the buttons.
Phone only: whether the list's end looks calm.

### K79 (Look) – The plus ends on the right end of the lines
Source: phone test 2026-12-24, finding G3 (the circle of the plus ended 2 dp
before the right end of the divider); (D) proposal 2026-12-24, user may
object.
The circle of the plus, the check mark and the pencil ends at its right
exactly where the row's divider ends, and in "Zuletzt" and "Bestimmte Marke"
where "je 100 g/ml" ends. The tap area stays 48 by 48.
Phone only: no.

### K80 (Look) – The empty field says that we are listening
Source: phone test 2026-12-24, finding G8 (only the small microphone changed
its colour); the wording of the cooking mode's "Wir hören zu …"; (D)
proposal 2026-12-24, user may object.
While the microphone of the search field listens, the empty field shows "Wir
hören zu …" ("We are listening …") in place of its hint. When listening ends,
the hint is back.
Phone only: no.

### K81 (Look) – "Ersetzen" stands in the middle of its button
Retired 2026-12-24: the values page is gone; "Ersetzen" now stands in the
short question of K72 (user "ich nehme c"). The text below is kept for the
record.
Source: picture of the built values page, 2026-12-24 ("Ersetzen" stood at
the left of the wide button, with nothing at its right); (D) proposal
2026-12-24, user may object.
On the values page of a plain food (K72) the word "Ersetzen" stands in the
middle of its wide button.
Phone only: no.

### K82 (Look) – The package size stays with the last word of the name
Retired 2026-12-24: no package size stands behind the name any more; it
stands at the right end of the second line (user 2026-12-24, "nehmen k2";
K50). The text below is kept for the record.
Source: picture of the built search, 2026-12-24 ("Apfel Gala Bio Milprima" /
"· 750 g": the size wrapped alone to a line that starts with a dot); (D)
proposal 2026-12-24, user may object.
Where a name with its package size behind it (K50) wraps, the dot and the
size take the last word of the name with them: "Apfel Gala Bio" / "Milprima
· 750 g". Where that last word and the size do not fit on one line together,
as with a very long word at large text, the dot and the size wrap without it,
and the size is still not split (K41).
Phone only: no.

### K83 (Look) – Room between the search field and the list
Source: phone test 2026-12-24, finding N1 (round 5, B1); user 2026-12-24:
"eingabefeld und die produkte schneiden sich. da bisschen margin oder padding
rein"; the 8 dp and the soft edge are proposal 2026-12-24, user may object.
In the search and in the sheet "Produkt ersetzen", 8 dp of room lie between
the search field with the scan button and the first thing of the list: a row,
the card on top, "für 200 g" or "je 100 g/ml". While the list scrolls, it
fades into the page colour over its first 8 dp as it does at its end (K78),
so no row, plus or line touches the field or the button. Where "Zuletzt"
stands on top, the 8 dp are the room above its heading. K58 holds unchanged:
for it, the room above the search field and above the headings "Zuletzt" and
"Bestimmte Marke" is 4 dp smaller.
Phone only: whether the list's top looks calm.

### K84 – An open search keeps its way in, and its result still arrives
Source: phone test of the eat page 2026-12-24 (after the eat page of Apfel
was closed, the same search said "Vorrat auffüllen" instead of "Essen
suchen", and a tap on Banane opened the Vorrat page; the cause, proven by
the session: the app refreshes its pages in the background, for example
when the sign-in renews its key, and rebuilt the open pages without what
they were opened with); the rule and the rows are proposal of the session
2026-12-24, user may object.
When sign-in, the data key, the version check or the calorie goal reports
something in the background and the app does not have to go anywhere else,
every open page stays as it is: the same way in, the same text, the same
collection, and the result of a search still goes where it was asked for.
| Open when the background report comes                                  | Afterwards                                                                 |
| ---------------------------------------------------------------------- | -------------------------------------------------------------------------- |
| the search from Essen, Apfel collected, "Heute · Mittagessen"          | the hint still "Noch etwas?" (empty field) or "Essen suchen" (nothing collected), never "Vorrat auffüllen"; the bar with Apfel, count 1; day and meal "Heute · Mittagessen"; a tap on the row Banane opens the eat page of Banane, not the Vorrat page |
| the search from Essen, below an open eat page of Apfel                  | after I close the eat page: the same search from Essen, as above           |
| the sheet "Produkt ersetzen" of the item "Banane" (K68)                | still a sheet over the item's page with its text; "Ersetzen" afterwards really replaces the item (K72, K74) |
| "Bon-Zeile suchen" for a receipt line                                  | the food I pick afterwards goes to that receipt line                       |
| the search for a recipe line                                           | the food I pick afterwards goes to that recipe line                        |
Counter-check: these still lead at once to their own page, as before:
| Background report            | Then                                     |
| ---------------------------- | ---------------------------------------- |
| signed out                   | the sign-in page, as today               |
| an update is needed          | the update page, as today                |
| the data key is missing      | its page, as today                       |
Must not: an open search changing its way in, its hint, its collection, or
day and meal by itself; a picked food going to another way in than the one
the search was opened for.
Phone only: a real renewal of the sign-in key (a test triggers the report
directly).

## #940: the hit row "Zeile K2" (user 2026-12-24)

Source of this section: user 2026-12-24, "nehmen k2" (see the source list
at the top of "Die neue Suche"): picture `bilder/Kcal-am-Bild.png`, middle
and right column, note `zeile-k2.md`. The shared piece of picture and kcal
bar is `lib/core/widgets/CRITERIA.md` L1 to L7; this section says how the
search uses it. What neither the user nor the picture fixes is "proposal
2026-12-24 (Zeile K2), user may object".
Superseded by this section (Zeile K2, 2026-12-24): the kcal at the top right
(K12, K17, K41), the stock text at the right end of the second line (K16,
K50), the package size bold behind the name (K50 round 5 A5, K82), the
kcal below the name at large text (K47).

### K85 – A hit row: picture with kcal bar, name, stock, F KH E, what the plus takes
Source: as above; the measures are those of the picture; the rows marked
(P) are proposal 2026-12-24 (Zeile K2), user may object.
Every row of the search page that shows a food (K12 "Zuletzt", K14 the card
on top and "Bestimmte Marke", K51 the hits of a scan, K70 the "Produkt
ersetzen" sheet with its "Zuletzt", its own packs and its brand hits) is
built the same way, in every way in except the recipe search view (K9,
K44):
1. At the left the piece of `lib/core/widgets/CRITERIA.md` L1: the
   picture (K17: photo, icon or letter) 36 dp high, directly below it the
   kcal bar 18 dp high, one shape with corners of 10 dp; nothing covers the
   picture.
2. Right of it, line 1: the name (K15, K17, K12 (D)); at the right end of
   line 1 the stock text in the accent colour ("1,5 kg da", K16, K50). Above
   text size 1.3 line 1 stands above the piece instead (K87).
3. Line 2, at the height of the kcal bar: "F", "KH", "E" with their values
   in this order, the letters grey, the numbers in the fixed macro colours,
   in fixed columns (K57); at the right end of line 2, bold, what the plus
   takes (K50).
4. At the right end of the row the plus, the check mark (K45) or the pencil
   (K19), unchanged (K79).
5. "je 100 g/ml", "für 1 kg" stand at the right of the heading, as before
   (K14, K50, K62).
   Retired 2026-12-28 (K88, Indikator 2026-12-26): no line stands at the
   right of a heading; the reference stands in each row's comparison bar.
Changed 2026-12-28 (K88): the bar of point 1 is the comparison bar of
`lib/core/widgets/CRITERIA.md` L8 to L15 (two lines, calm grey, picture
about 26 and bar about 28 in the given 36 + 18), no longer the light bar.
Line 2 of the row (F, KH, E and the amount) stands level with the middle of
the taller bar (K86, K87 read "level with the kcal bar" so; proposal
2026-12-28, user may object). The width table below counts both lines of
every bar (core widgets L12), never narrower than for "888 kcal".
The row is about 65 dp high at text size 1.0 with a one-line name (picture;
was about 57 dp; K58).
**kcal in the bar**: a whole number with the thousands dot, then "kcal",
rounded as everywhere (K62):
| kcal of the row (per 100, or for a typed amount) | Bar          |
| ------------------------------------------------ | ------------ |
| 58                                               | "58 kcal"    |
| 57,6                                             | "58 kcal"    |
| 0                                                | "0 kcal"     |
| 0,4                                              | "0 kcal"     |
| 900                                              | "900 kcal"   |
| 1160                                             | "1.160 kcal" |
| 3480                                             | "3.480 kcal" |
| 6230                                             | "6.230 kcal" |
| 42, but fat missing (K19)                        | "42 kcal" (with "Nährwerte fehlen" in line 2) |
| unknown (K19)                                    | no bar (L2), never "– kcal" |
**One width for all bars of the page** (user: "Alle Leisten der Seite sind
gleich breit, nach dem längsten kcal-Wert", note `zeile-k2.md`): every
piece on the page, in "Zuletzt", the card on top and "Bestimmte Marke"
alike, has the same width, set by the longest kcal text among the rows on
the page (L6); a row without a bar has the same width (L2), so every name
starts at the same distance from the piece. Within the card on top, which
keeps its inset (K57 (D)), the names start further in, as its columns do.
Never narrower than for "888 kcal" (P: the width does not jump between
pages with only small values; the picture shows about 54 dp for it).
| Rows on the page                                   | Width of every piece (picture)    |
| -------------------------------------------------- | --------------------------------- |
| "58 kcal", "154 kcal", "900 kcal"                  | the width for "900 kcal", about 54 dp |
| "58 kcal", "68 kcal"                               | the width for "888 kcal" (P)      |
| "3.480 kcal", "6.230 kcal"                         | the width for the longer one, about 64 dp |
| "58 kcal" and "Energydrink" without a kcal value (K19) | the width for "888 kcal"; Energydrink's picture as wide, no bar |
| "58 kcal" and "Energydrink", 42 kcal, no fat value (K19) | the width for "888 kcal"; Energydrink's bar "42 kcal" |
| after a new search, the hits change from "3.480 kcal" to "58 kcal" | the width for "888 kcal" again |
The same row in each place (the order's point 9; P where the picture does
not show the place):
| Place                                                       | Row                                         |
| ----------------------------------------------------------- | ------------------------------------------- |
| "Zuletzt" in Essen and Vorrat                               | as above (picture)                          |
| typed hits: own packs, generic foods, brand hits            | as above (picture, right column)            |
| the hits of a scanned barcode (K51)                         | as above (P)                                |
| the sheet "Produkt ersetzen" (K68 to K77)                   | as above, without a plus; right ends as K50 (P) |
| Beleg, Kombinieren                                          | as above, without a plus; right ends as K50 (P) |
| the list of the collected foods (K26, K34), the bar (K24)   | unchanged, as they are                      |
| the recipe search view (K44)                                | unchanged, its own look                     |
Must not: a kcal number at the top right; a package size behind the name;
the stock text in line 2; a bar laid over the picture (K1 of the picture,
not chosen); bars of different widths on one page; "3.4…" or a kcal text on
two lines; the heading "Treffer" over the card (K14: no heading; the
picture's word is mock data).
Phone only: how the row looks, and whether the bar reads as the kcal of
that food.

### K86 (Look) – Long names wrap, nothing is cut, and small widths hold
Changed 2026-12-29 (phone test, shown to the user in the test's summary):
with a name on more lines than one the piece stands in the middle of the row,
as in the Vorrat list, no longer at its bottom; line 2 is then not level with
the bar. Up to text size 1.3; above it K87 holds unchanged.
Source: note `zeile-k2.md` ("Mit der Schrift der App gemessen: passt auf
384 und auf 360 dp, auch mit „3.480 kcal", „KH 723,5" und „10 Stück""); the
picture (Speisequark Magerstufe, Apfel-Aprikosenmark REWE Bio on two
lines); K38 ("show names in full"); the rows marked (P) proposal 2026-12-24
(Zeile K2), user may object.
A long name wraps to more lines; nothing in the row is cut or shortened with
"…". Where the name has a stock text beside it, the name wraps before it.
Line 2 with F, KH, E and the amount stays at the height of the kcal bar:
with a name on two lines, the piece moves down with line 2, so the bar and
line 2 stay level (picture: "Speisequark Magerstufe") (P for the rule).
Above text size 1.3 K87 says where the piece and line 2 stand.
At text size 1.0 on phones 360 and 384 dp wide, kcal, F, KH, E and the
amount at the right end stand in one line, the bar's text whole:
| Width  | Row                                                                   | Then |
| ------ | --------------------------------------------------------------------- | ---- |
| 384 dp | "Apfel", "58 kcal", F 0,5, KH 11,7, E 0,4, "90 g"                      | one line 2, nothing cut |
| 360 dp | "Mehl Type 405", "3.480 kcal", F 10,2, KH 723,5, E 102,8, "1 kg"       | one line 2, nothing cut |
| 360 dp | "Bunte Eier", "154 kcal", F 11, KH 0,8, E 13, "10 Stück", "9 Stück da" | one line 2; "9 Stück da" in line 1 |
| 360 dp | "Speisequark Magerstufe", "1,5 kg da"                                 | the name on two lines beside "1,5 kg da", both whole; line 2 level with the bar |
| 360 dp | "Apfel-Aprikosenmark REWE Bio", "360 g da", "360 g"                    | the name wraps; nothing cut |
| 384 dp | "Erdnussmus", "6.230 kcal", F 514,3, KH 119,2, E 264,1, "1 kg", "1,5 kg da" | one line 2, all whole (the picture, right column) |
| 360 dp | the same "Erdnussmus"                                                  | all whole; where line 2 does not fit, the amount goes to a line of its own below (K57) (P) |
Must not: "…" in a name, a value, the stock text or the amount; an amount
split over two lines; an overflow.
Phone only: whether a two-line row still reads well.

### K87 (Look) – At large text the row stays readable, the kcal stay first
Source: K38 (text size 2.0, 360 dp, nothing cut); the user's order of
reading, "nutzer soll sofort mit der verpackung vergleichen können und da
steht kcal, fett, kh, eiweiß"; proposal 2026-12-24 (Zeile K2), user may object,
for the rule. Replaces K47 (retired). Changed 2026-12-24, proposal
2026-12-24 (Zeile K2), user may object (was: "Above text size 1.3 the row
keeps its build (K85)"; at 2.0 on 360 dp the name broke inside a word).
Above text size 1.3 the name with the stock text stands on top, over the
whole width of the row left of the plus; below it, after a small gap, the
piece (picture with kcal bar), and beside the piece F, KH, E and the amount.
F, KH and E in one line stand level with the kcal bar; an amount that does
not fit beside them goes below the row, at the right. F, KH and E that wrap
start at the top of the piece, the amount below them beside the piece.
Every row of the page is built this way, a short name's too. The stock text
stands at the right beside the name where it fits, otherwise below it. No
word of a name that fits into the whole width breaks inside the word. Up to
text size 1.3 the row is built as K85 says. The kcal stay in the bar
below the picture, left of F, KH and E. The bar grows with the text, the
kcal text stays on one line and whole, and the piece grows wider where it
must (L5); all pieces of the page keep one width (L6). F, KH and E keep
their order; when they do not fit beside the amount, the amount goes to a
line of its own below them, at the right; when F, KH, E do not fit on one
line, they wrap in their order (F before KH before E). The name wraps to
more lines, nothing is cut (K86). The plus stays beside its row (K38).
| Text size | Width  | Row                                                  | Then |
| --------- | ------ | ---------------------------------------------------- | ---- |
| 1.0       | 384 dp | "Apfel", 58 kcal, "90 g"                              | as K85 |
| 1.3       | 360 dp | "Speisequark Magerstufe", "1,5 kg da"                 | as K85: the name right of the picture (P) |
| 1.4, 2.0  | 360 dp | "Speisequark Magerstufe", "1,5 kg da"                 | the name above the picture, "Speisequark" on one line; F, KH, E and "500 g" beside the piece (P) |
| 1.4, 2.0  | 360 dp | "Apfel" without stock; a food without a kcal value     | built the same way: the name above the picture (P) |
| 2.0       | 360 dp | "Apfel", 58 kcal, F 0,5, KH 11,7, E 0,4, "90 g"       | "58 kcal" whole in the bar; F, KH, E in order; "90 g" whole, if need be on its own line; no overflow |
| 2.0       | 360 dp | "Mehl Type 405", "3.480 kcal", "1 kg"                 | "3.480 kcal" whole on one line in a wider bar; every piece of the page as wide |
| 2.0       | 360 dp | "Energydrink", 42 kcal, no fat value (K19)            | "42 kcal" whole in the bar, "Nährwerte fehlen" whole, the pencil beside it |
| 2.0       | 360 dp | "Energydrink", no kcal value (K19)                    | the picture without a bar, "Nährwerte fehlen" whole, the pencil beside it |
Must not: the kcal behind F, KH or E, or below them; any value cut or
shortened; a value laid over the picture; above text size 1.3 a name beside
the picture, or a word such as "Speisequark" broken over two lines.
Phone only: whether a large-text row reads well.

## kcal am Bild (#1021, 2026-12-28)

The hit row gets the comparison bar, with its reference in the bar; the
collected list gets the amount bar. The piece is
`lib/core/widgets/CRITERIA.md` L1 to L15 (roles: L8). Sources:

- **Indikator 2026-12-26** = the user's rule, core widgets section "Two
  roles of the bar": "Dunkle Leiste mit zwei Zeilen … = Vergleichswert.
  Damit fällt „je 100 g/ml“ rechts neben der Überschrift weg. Das ändert K2"
  (K2 = the row of K85).
- **Stellen 2026-12-26** = the user's answers to the 40 places of
  `side-session-notes/local_1944b9ec-9af2-4ff2-83a8-86f1f94a1ba3/kcal-am-bild.md`
  ("Ja, alle so", "rest passt"): place 12 (hits, "je 100 g/ml, bei getippter
  Menge für diese"), 13 (the collected list in Essen, amount bar, "Die kcal
  ziehen von rechts unter das Bild. Rechts bleibt die Menge."), 15 (a
  barcode with several products, "Das kcal-Schild fällt weg"); without a bar
  14, 16, 17, 18.
- **Proposal 2026-12-28** = this criteria run; the user may object.

### K88 – A hit row shows the comparison bar with its own reference; the groups lose their line
Changed 2026-12-29 (core widgets L16, phone test): no bar has a second line;
the reference is only read. Colour alone tells the basis, so a row converted
for a typed amount (K62, below "over „für …“") has the amount bar, light as in
the collected list (K89), and a row per 100 g or 100 ml the grey one
(proposal 2026-12-29, user may object). This replaces the two-line bars of the
table, "counts both lines" for the width and "an amount bar in a hit row" under
Must not.
Source: Indikator 2026-12-26; Stellen 2026-12-26, place 12; K12 (S28) for
the basis; K62 for converted rows and how an amount is written; proposal
2026-12-28 for the right end of a row whose unit does not fit, and for
the screen reader.
Every row of K85 (all places of its table, the sheet "Produkt ersetzen"
and the sheet "Welches nimmst du?" of kochmodus P13 included) shows the
comparison piece. Line 2 of the bar says what the kcal of that row hold
for: "je 100 g" or "je 100 ml" by the row's basis (K12), or for a row
converted for a typed amount (K62) "für 200 g". No line stands at the right
of "Zuletzt", of "Bestimmte Marke", or above the card: neither "je 100 g/ml"
nor "für 200 g".
| Way in, typed      | Row                                                       | Bar                            | Right end of line 2 (K50) |
| ------------------ | --------------------------------------------------------- | ------------------------------ | ------------------------- |
| Essen, empty field | "Zuletzt" generic "Apfel", 58 kcal per 100 g              | "58 kcal" over "je 100 g"      | "90 g"                    |
| Essen, empty field | brand hit "Booster Exotic", 330 ml, per 100 ml            | "… kcal" over "je 100 ml"      | "100 ml"                  |
| Vorrat, "mehl 1kg" | generic "Mehl", converted                                 | "3.480 kcal" over "für 1 kg"   | "1 kg"                    |
| Vorrat, "mehl 1kg" | brand hit under "Bestimmte Marke" (whole pack, U6)        | its kcal over "je 100 g"       | its package size          |
| Essen, "200g apfel" | generic "Apfel", converted                               | "116 kcal" over "für 200 g"    | "200 g"                   |
| Essen, "200g apfel" | brand "Apfelsaft", Edeka, 39 kcal per 100 ml (unit does not fit) | "39 kcal" over "je 100 ml" | what its plus takes, as K50's row "else" ("100 ml" without a serving) (proposal 2026-12-28; was "je 100 ml") |
| Essen, "200g milch" | own pack "Milch", 600 ml da (unit does not fit)          | its kcal over "je 100 ml"      | what its plus takes (K50, row "else") (proposal 2026-12-28; was "je 100 ml"); no stock text, as before (K16) |
| Essen, "apfel 200 ml" | generic "Apfel" (no row of the group fits)             | "58 kcal" over "je 100 g"      | "90 g"                    |
| Essen, "milch 1,5 l" | generic "Milch, 3,5 % Fett", converted                  | "930 kcal" over "für 1500 ml"  | "1500 ml"                 |
| Essen, "0,4 g salz" | brand "Kräutersalz", converted                           | "0 kcal" over "für 0,4 g"      | "0,4 g"                   |
| any                | "Energydrink", no kcal value (K19)                        | no bar (core widgets L13)      | as K50                    |
| Essen, "200g apfel" | "Apfelchips", 42 kcal per 100 g, no fat value, converted (K19) | "84 kcal" over "für 200 g" | nothing (K19)             |
| Essen, "200g apfel" | "Apfelchips", 42 kcal per 100 ml, no fat value (unit does not fit) | "42 kcal" over "je 100 ml" | nothing (proposal 2026-12-28; was "je 100 ml") |
And: one width for all pieces of the page counts both lines of every bar
(core widgets L12), never narrower than for "888 kcal" (K85).
And: what is converted, what the plus takes and the stock text stay as K16,
K50 and K62 say; only the place of the reference moves into the bar.
And: the screen reader reads a row as K40 says, with the bar's reference
read right after the kcal: "Apfel, 58 kcal je 100 g, Fett 0,5,
Kohlenhydrate 11,7, Eiweiß 0,4, 90 g"; "Apfel, 116 kcal für 200 g, Fett 1,
Kohlenhydrate 23,4, Eiweiß 0,8, 200 g" (proposal 2026-12-28).
Must not: "je 100 g/ml", "je 100 g", "je 100 ml" or "für 200 g" beside a
heading or above the card; "je 100 ml" as a text at the right end of a row;
an amount bar in a hit row; a reference read twice.
Phone only: whether the reference in the bar reads well beside the macros.

### K89 – The collected list in Essen shows the amount bar; the amount stays at the right
Source: Stellen 2026-12-26, place 13; core widgets L8, L13; proposal
2026-12-28 for the place of "Nur noch … da" and the width.
Given: I collected in Essen "Apfel" 90 g (52 kcal), "Reis, gekocht" 160 g
and "Eier" 2 Stück without a known weight.
When: the list of K26 opens.
Then: each row shows at the left the amount piece with the kcal of the
collected amount; the amount stands at the right of the first line; the
kcal no longer stand below the amount.
| Row                                  | Bar          | Right                 |
| ------------------------------------ | ------------ | --------------------- |
| "Apfel", 90 g                        | "52 kcal"    | "90 g"                |
| "Apfel", changed to 180 g            | "104 kcal"   | "180 g"               |
| "Reis, gekocht", 160 g               | its kcal for 160 g | "160 g"         |
| "Eier", 2 Stück, no weight (K26)     | no bar       | "2 Stück"             |
| own pack "Bunte Eier", 1 Stück, 55 g | its kcal     | "1 Stück, 55 g" (K26 (D)) |
| "10 Stück, 1250 g", 1.250 kcal       | "1.250 kcal" | "10 Stück, 1250 g"    |
And: "Nur noch … da" stands at the right below the amount (proposal
2026-12-28).
And: all pieces of the list have one width (core widgets L6).
Must not: the kcal at the right as well; a comparison bar here.

### K90 – "Produkt auswählen" for a barcode shows the comparison bar; the kcal chip goes
Source: Stellen 2026-12-26, place 15 ("Die kcal unterscheiden die Treffer am
schnellsten. Das kcal-Schild fällt weg."); core widgets L8.
Given: in "Selbst eintragen" I scan a barcode that several products have;
the sheet "Produkt auswählen" with "Zu diesem Barcode wurden mehrere
passende Produkte gefunden." opens (this sheet of the form's scan, not the
retired sheet of "Produkt ersetzen", K68); it offers two products, 42 and
45 kcal per 100 ml.
Then: each product's picture has the comparison bar ("42 kcal" over "je 100
ml", "45 kcal" over "je 100 ml"); the chip with the kcal is gone; the other
chips stay.
| Product                         | Bar                        | Chips                       |
| ------------------------------- | -------------------------- | --------------------------- |
| "Cola Zero", 0 kcal per 100 ml  | "0 kcal" over "je 100 ml"  | the others, no kcal chip    |
| a product without kcal          | no bar                     | the others, no kcal chip    |
Must not: a kcal chip; an amount bar.

### K91 – Places without a kcal bar
Source: Stellen 2026-12-26, places 14, 16, 17, 18.
Must not:
- a kcal bar in the collected list for the Vorrat (only the package size
  stands there; the kcal stood in the hits just before);
- a kcal bar in the head of "Selbst eintragen" (the number is being typed
  there);
- a kcal bar on my photos in "Mit KI schätzen" (no kcal are known before the
  estimate);
- a kcal bar on the two pictures of the question "Ersetzen?" (its sentence
  names the kcal).

## #350: the barcode scan inside the search

Sources of this section:

- **User 2026-12-29** = "barcode knopf öffnet die Suche und der barcode
  scannen ist da integriert drin unter dem suchfeld", and the picks from the
  mocks "Barcode in der Suche #350": medium camera ("1b"), typing closes the
  camera ("3a"), a normal search opens it only by the button ("4a").
- **User 2026-12-29 (5)** = "wenn nichts gefunden wird dann selbst eintragen
  in akzent. mit ki schätzen soll ohne promt rein, weil mit dem barcode die
  ki nichts anfangen kann."
- **User 2026-12-29 (6)** = "mit ki schätzen nimmt hier den rohen namen vom
  bon produkt."
- **Prototype 2026-12-29** = the user tried the prototype on the phone:
  "kamera geht wieder auf", and for the receipt "klappt gut".
- **User 2026-12-29 (receipt)** = "nach ki scan steht " in vorrat" wenn man
  produkt schätzt. aber es geht ja in den beleg und nicht in den vorrat".

K92 to K94 hold in the ways in Essen, Vorrat, Kombinieren and Beleg. Rezept,
the Kochmodus sheet and "Produkt ersetzen" keep the scan page they have; the
user was asked on 2026-12-29 whether they follow and has not answered yet.

### K92 – The camera stands under the search field
Source: User 2026-12-29; keyboard and "Zuletzt": the chosen mock.
Given: the search is open and I tap "Scannen".
Then: the camera picture opens under the search field, 220 dp high, with
"Barcode ins Bild halten", a frame and the lamp. The search field stays
above it, "Zuletzt" or the hits stay below it, and no other page opens.
When: the camera reads the code 4012345678901.
Then: the camera closes, the code stands in the field, and the page shows
the hits for it (K51). Nothing is collected or saved by itself.
Must not: a code counted that the camera saw on one frame only (it needs two
in a row, as before); "Barcode ins Bild halten" on two lines or inside the
frame, also at text size 2.0 on 360 dp (proposal 2026-12-30, user may object).
On a low page (phone turned to landscape, 640 x 360 dp, or large text on
360 x 640 dp, where the hint of the field takes three lines) nothing overflows: the
search field stays at the top, the whole frame (at text size 2.0 at least its
lower three quarters), the hint and the lamp (K98: the button "Kamera
erlauben") are in view, and "Mit KI schätzen" and "Selbst
eintragen" stay in reach below. What does not fit, such as the receipt line,
scrolls (review of PR 1162; proposal 2026-12-30, user may object).
With the keyboard open there and a word in the field, the whole search field
stays above the list.
The lamp is read out in the language of the app.
Phone only: the picture, the lamp and reading a real code.

### K93 – When the camera opens and closes
Source: User 2026-12-29 ("3a", "4a"); the rows "leave", "another page" and
"background": order of the orchestrator 2026-12-29; back and "x": proposal
2026-12-29, user may object.
| I do                                                       | Camera                                         |
| ---------------------------------------------------------- | ---------------------------------------------- |
| open the search with "Suchen" or "Essen suchen"            | stays closed                                   |
| open the search with a barcode button (diary, Vorrat, home screen widget, a receipt line) | open at once, field empty |
| tap "Scannen"                                              | opens; an open keyboard closes                 |
| tap the "x" that stands in place of "Scannen"              | closes; the search stays, also when it was opened with a barcode button |
| tap the search field, type, or speak                       | closes                                         |
| open a food, the list, "Mit KI schätzen" or "Selbst eintragen" while it is open | off while that page is on top, on again when I come back |
| put the app into the background and come back              | off in the background, on again afterwards     |
| tap the back arrow or the phone's back                     | the search closes (K10), and the camera with it |
Phone only: that the camera of the phone is really released.

### K94 – After a scanned food is collected, the camera opens again
Source: Prototype 2026-12-29; proposal 2026-12-29 (the user tried it and did
not object), user may object.
| The food in the field came from | I collect it                                      | Camera afterwards |
| ------------------------------- | ------------------------------------------------- | ----------------- |
| a scan                          | with the plus                                     | open              |
| a scan                          | on its page with "Hinzufügen" or "Noch etwas"     | open              |
| a scan with nothing found       | with "Selbst eintragen"                           | open              |
| typed or spoken words           | with the plus                                     | closed; the keyboard as in K22 |
| a scan, then I closed the camera or typed | with the plus                           | closed            |
Must not: the camera opening again after a food was taken out of the
collection.
Phone only: no.

### K95 – Nothing found: "Selbst eintragen" stands out
Source: User 2026-12-29 (5).
| Page                                                     | "Selbst eintragen" | "Mit KI schätzen" |
| -------------------------------------------------------- | ------------------ | ----------------- |
| "Keine passenden Produkte gefunden.", for a code or a word | green (accent)   | neutral           |
| start, hits, or a search that is still running           | neutral            | neutral           |
Phone only: no.

### K96 – "Mit KI schätzen" gets words, never a barcode
Source: User 2026-12-29 (5), (6).
| Way in                                              | Field             | Text on the AI page  |
| --------------------------------------------------- | ----------------- | -------------------- |
| Essen                                               | "4012345678901"   | empty                |
| Essen                                               | "Linsensuppe"     | "Linsensuppe"        |
| Beleg, printed line "KOELLN HAFERFL.", readable name "Kölln Haferflocken" | "4012345678901" | "KOELLN HAFERFL." |
| the same                                            | "Kölln Haferflocken" | "KOELLN HAFERFL." |
Phone only: no.

### K97 – A search for a receipt line gives its food to the line
Source: User 2026-12-29 (receipt); Prototype 2026-12-29; the strip: the
chosen mock; a hit with a missing value: K19 (its pencil means "fill in"),
proposal 2026-12-29, user may object.
Given: the search for the line "KOELLN HAFERFL.", 2x, 3,58 €.
Then: under the search field stands "Vom Bon" with "KOELLN HAFERFL.", "2x"
and "3,58 €", also while the camera is open.
| I do                                               | Then                                              |
| -------------------------------------------------- | ------------------------------------------------- |
| tap a brand hit with kcal, fat, carbs and protein, scanned or typed | the search closes and the line has this food; no form, no "Erstellen" |
| tap a brand hit that lacks one of the four          | the form opens to fill it in, as before (K19)     |
| "Mit KI schätzen", then an estimate                 | its main button reads "Übernehmen"; no day and meal ("Heute · Snack") at the top and no gap for them, also at text size 2.0 |
A hit without a package size goes to the line as well; the line names what is
missing, as before.
Must not: a food given to the line without my tap, also with exactly one hit;
"In Vorrat" or a day and meal on the AI page of a receipt line (the second:
phone test 2026-12-30); a value of the hit lost on the
way (kcal, all nutrients, piece weight, package size, barcode).
Phone only: no.

### K98 – The camera is not allowed or does not start
Source: mock "Barcode in der Suche #350" (the card); the second row:
architecture/errors.md; wording proposal 2026-12-29, user may object.
| Case                                | In place of the camera picture                                              |
| ----------------------------------- | --------------------------------------------------------------------------- |
| I did not allow the camera          | "Zum Scannen brauchen wir die Kamera." and the button "Kamera erlauben", which asks again, or opens the phone's settings when it may not ask |
| the camera does not start           | "Die Kamera geht gerade nicht. Schließ sie und versuch es noch einmal."      |
The search field and "Selbst eintragen" stay usable in both cases.
Phone only: the phone's own question and its settings.
