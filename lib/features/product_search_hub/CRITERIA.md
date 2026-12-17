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
