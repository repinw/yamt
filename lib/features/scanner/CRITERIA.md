# Scanner – acceptance criteria

Criteria for the receipt scan. This file covers only the parts listed below;
the rest of the scanner has no criteria yet.

Source "decision 2026-11-25" means: user decision 2026-11-25 in session
abgleich-suche. Source "session decision 2026-11-25" means: a small point the
user told that session to decide itself on 2026-11-25. There is no issue and
no mock for these criteria yet.

## Abgleich der Belegzeilen

What the review step offers for each receipt line after a scan, what is taken
over, and what the app learns from it. The visual layout of the review step is
redesigned elsewhere (session receipt-544); these criteria fix behavior and
state only, not layout, colours or wording.

Standing rule (decision 2026-11-25, standing project rule): the app never
picks a product for a receipt line by itself; only the cook does, now or on an
earlier receipt (B2). No fixed word lists decide a match.

Words used below:
- *printed line*: the line text as it stands on the receipt, e.g.
  "Bananen Lose MT".
- *readable name*: the name the receipt AI gives for the line, e.g.
  "Bananen lose".
- *same line*: the same printed line at the same store; case and whitespace
  do not count, so "Bananen Lose MT" and "bananen  lose mt" at the same store
  are the same line, while "Bananen Lose MT" at another store is not.
- *own exact alias*: the cook has assigned a product to the same line
  themself on an earlier receipt.
- *others' exact alias*: two or more other users have assigned the same
  product to the same line.
- *suggestion*: a product shown for a line that is not selected; the cook must
  tap it to accept it.

### B1 – The search asks with the printed line and the readable name
Source: decision 2026-11-25.
Rule: every product search the review step makes on the server for a line
sends the printed line as `raw`. It also sends the readable name as `name`,
but only when the AI gave one and it differs from the printed line.
| Printed line       | Readable name from the AI | Sent `raw`         | Sent `name`     |
| ------------------ | ------------------------- | ------------------ | --------------- |
| Bananen Lose MT    | Bananen lose              | Bananen Lose MT    | Bananen lose    |
| Bananen Lose MT    | Bananen Lose MT           | Bananen Lose MT    | (not sent)      |
| Bananen Lose MT    | (none)                    | Bananen Lose MT    | (not sent)      |
| Bananen Lose MT    | "" (empty)                | Bananen Lose MT    | (not sent)      |

### B2 – Only the cook's own exact alias pre-fills a line
Source: decision 2026-11-25; "same line" per session decision 2026-11-25.
Given: at store "REWE" I assigned "Bananen" to the printed line
"Bananen Lose MT" on an earlier receipt myself.
When: a new REWE receipt with the line "BANANEN  LOSE MT" reaches the review
step.
Then: the line already has "Bananen" as its product, without a tap from me.
Must not: any other line (no own exact alias for the same line) has a product
selected when the review step opens, however good the best candidate is. The
same printed line from another store is not pre-filled.

### B3 – Every other line shows its best candidate only as a suggestion
Source: decision 2026-11-25; no threshold per session decision 2026-11-25.
Given: a line "Bananen Lose MT" for which I have no own exact alias, and the
search finds candidates.
When: the review step opens.
Then: the first candidate in the order of B8 is shown as a suggestion; the
line has no selected product and stays open until I accept the suggestion,
pick another product, or ignore the line. A server hit is suggested even when
it fits poorly (e.g. the server returns "Protein Knuspermüsli mit Bananen &
Zartbitterschokolade" for "Bananen Lose MT"); there is no threshold for server
hits.
Must not: an own or catalog product with no or too little name overlap with
the printed line (below the minimum the app uses today) is listed as a
candidate or shown as a suggestion (session decision 2026-11-25).

### B4 – Tapping a suggestion accepts it
Source: decision 2026-11-25.
Given: a line that shows a suggestion.
When: I tap the suggestion to accept it.
Then: the suggested product becomes the line's product, as if I had picked it.

### B5 – No bulk action takes over suggestions
Changed 2026-11-25: the "confirm all" action is removed (decision 2026-11-25).
Source: decision 2026-11-25.
Given: a receipt with one pre-filled line (B2), one line where I picked a
product, and one line whose suggestion I did not touch.
When: I look at the review step.
Then: there is no "Alle Vorschläge übernehmen" action or any other action that
takes over several suggestions at once. Saving works only once every line is
confirmed (pre-filled, accepted or picked) or ignored, as before; here it
stays blocked until I accept, pick or ignore the third line.

### B6 – An untouched suggestion is never learned
Source: decision 2026-11-25.
Given: a line whose suggestion I neither accepted nor replaced by my own pick
(e.g. I ignored the line).
When: I save the receipt.
Then: no learned alias is written for that line, and no selection feedback is
sent for it.

### B7 – An accepted or picked product is learned under the printed line
Source: decision 2026-11-25.
Given: on the line "Bananen Lose MT" (readable name "Bananen lose") I accept
a suggestion or pick a product myself.
When: I save the receipt.
Then: the learned alias is stored for the printed line "Bananen Lose MT", not
for the readable name, so the next receipt with "Bananen Lose MT" from the
same store is pre-filled (B2). The selection feedback for the line sends the
printed line "Bananen Lose MT" as `raw`.

### B8 – Candidates come in a fixed order of kinds
Source: decision 2026-11-25 (own alias first, source no longer wins by
itself); order of the kinds per session decision 2026-11-25.
Rule: the candidates of a line are listed in four groups, in this order; the
first candidate overall is the suggestion of B3 (or the pre-filled product of
B2).
1. my own exact alias for the line;
2. others' exact alias for the line;
3. server hits, in the order the server returned them;
4. my own and catalog hits that are not an exact alias and that share at
   least the minimum name overlap with the printed line the app uses today
   (session decision 2026-11-25); others are not listed at all.
There is no shared fit score across the groups. Server hits have no
threshold (B3).
Examples for the line "Bananen Lose MT":
| Candidates found for the line                                      | Listed order          |
| ------------------------------------------------------------------ | --------------------- |
| catalog "Bananen"; server "Bananen lose", "Bananenchips" (server order) | Bananen lose, Bananenchips, Bananen |
| server "Bananenchips", "Bananen lose" (server order)               | Bananenchips, Bananen lose |
| own exact alias "Bananen"; server "Bananen lose"                   | Bananen, Bananen lose |
| others' exact alias "Bio Bananen"; server "Bananen lose"; catalog "Bananen" | Bio Bananen, Bananen lose, Bananen |
| own exact alias "Bananen"; others' exact alias "Bio Bananen"       | Bananen, Bio Bananen  |
| only catalog "Bananen"                                             | Bananen (as suggestion) |
| only server "Protein Knuspermüsli mit Bananen & Zartbitterschokolade" | Protein Knuspermüsli mit Bananen & Zartbitterschokolade (as suggestion) |
| catalog "Protein Crunchy Müsli" (no name overlap); no server hits  | (empty; no suggestion, line stays open) |
| catalog "Protein Crunchy Müsli" (no name overlap); server "Bananen lose" | Bananen lose |
| none                                                               | (empty; no suggestion, line stays open) |

### B9 – Others' exact alias only suggests
Source: decision 2026-11-25 ("nur Bekanntes").
Given: I have never assigned the line "Bananen Lose MT" at REWE myself, and
two other users assigned "Bio Bananen" to it.
When: a REWE receipt with that line reaches the review step.
Then: "Bio Bananen" is shown as the suggestion (B8), not selected; the line
stays open until I accept, pick or ignore.

## Document scanner (#984, with #764)

Sources used below:

- **Issue** = GitHub issue text of #984 ("Dokumentscanner öffnet seit
  Paket-Upgrade nur die normale Kamera") and #764 with its comment on
  master 31940cef4 (PR #768).
- **User 2026-12-04** = the user's report: "das interface für dokument
  scannen ist seit letztem update vom dokumentscanner nicht mehr erreichbar.
  es öffnet sich die normale kamera".

The document scanner is shared: the same behavior holds wherever a scan
starts (receipt scan in the Vorrat, product photo, "Zettel scannen" in the
shopping list, ingredient list scan in the new cookbook) (issue #984).

### K1 – "Scannen" opens the document scanner, not the plain camera
Source: issue #984; issue #764 and its comment (PR #768); user 2026-12-04.
Given: I start a scan in any of the places above.
When: the scanner opens and I finish or leave it.
Then:

| Situation                                              | Expected                                                  |
| ------------------------------------------------------ | --------------------------------------------------------- |
| Device has the document scanner, it works              | The document scanner with edge detection opens; the plain camera does not |
| I scan 1 page and confirm                              | That page comes back as the photo                          |
| I cancel the scanner                                   | I am back where I started, with no photo; no camera opens  |
| The scan ends with OK but 0 pages (not a cancel)       | The plain camera opens, so the photo is not lost silently (#764) |
| Device has no document scanner, or the scanner fails   | Android: the plugin's own crop screen opens; iOS, or a failing scanner: the plain camera opens |

Must not happen: after a package upgrade, every scan falls back to the plain
camera without anyone noticing (issue #984: a test compares our scanner call
with the package's own call, and a broken call shows an error, not the camera).

Phone only: that the native scanner really shows edge detection, and the
three places named in #984 (receipt, product photo, Einkaufszettel) open it
on a real phone.
