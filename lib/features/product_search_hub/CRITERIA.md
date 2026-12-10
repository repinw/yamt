# Product Search Hub – Acceptance Criteria

Feature: the product search ("Suche") with its actions, also used to search a
receipt line ("Bon-Zeile suchen") and to pick a food ("Lebensmittel wählen").

Sources used in this file:

- **Atlas 2026-12-09** = the atlas run comment on issue #1021 "Einheitlicher
  Look" (master 467a239b7, 2026-12-09), finding 2: on "Suche", "Bon-Zeile
  suchen" and "Lebensmittel wählen" the actions "KI" and "Erstellen" show the
  same icon.
- **Brief 2026-12-10** = the orchestrator's brief (not the user): the KI icon
  is chosen from the existing theme; the only requirement is that "KI" and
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

### K1 – "KI" shows the KI icon, apart from "Erstellen"
Source: Atlas 2026-12-09, finding 2; Look rules (T9); User 2026-12-10 (phone
test, variant F).
Rule: wherever the search shows the actions "KI" and "Erstellen" together,
"KI" shows the KI icon: one combined icon, a speech bubble with a small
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
