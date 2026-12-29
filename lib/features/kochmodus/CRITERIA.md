# Kochmodus – acceptance criteria

Criteria for the cooking mode. This file covers only the parts listed below;
the rest of Kochmodus has no criteria yet.

The sections "Kochschritt mit Zutaten" and "Vorbereiten mit Symbolen" were
added 2026-12-04 for the round "Rezeptseite weiterbauen" (#323).

Source "built rule" means: the behavior on master fd983367e, taken over as a
criterion by the caller on 2026-11-18 (no mock or user decision behind it yet).

## Zutaten unter einem Schritt

User decision 2026-11-18 ("Erstmal raus"): the app does not match a step's
text to the recipe lines at all. Any later automatic assignment runs
machine-based without fixed word lists (issue #994). K1–K8 are retired; K9
replaced them and is itself retired 2026-12-04 in favour of K10–K16.

### K1 – A step shows the lines it names
Retired 2026-11-18: no ingredient lines under a step any more (user decision 2026-11-18, issue #994); see K9.

### K2 – The step names the food by the whole word, in either number
Retired 2026-11-18: no ingredient lines under a step any more (user decision 2026-11-18, issue #994); see K9.

### K3 – A step word that ends the food's compound names it
Retired 2026-11-18: no ingredient lines under a step any more (user decision 2026-11-18, issue #994); see K9.

### K4 – Short and long name of the same food name each other
Retired 2026-11-18: no ingredient lines under a step any more (user decision 2026-11-18, issue #994); see K9.

### K5 – A step word that starts a different food does not name it
Retired 2026-11-18: no ingredient lines under a step any more (user decision 2026-11-18, issue #994); see K9.

### K6 – A food word inside a longer step word does not name it
Retired 2026-11-18: no ingredient lines under a step any more (user decision 2026-11-18, issue #994); see K9.

### K7 – Words that are not the food never name it
Retired 2026-11-18: no ingredient lines under a step any more (user decision 2026-11-18, issue #994); see K9.

### K8 – Lines set to ignore stay hidden, except the not-counted ones
Retired 2026-11-18: no ingredient lines under a step any more (user decision 2026-11-18, issue #994); see K9.

### K9 – A step shows its sentence and no recipe lines
Retired 2026-12-04: user decision 2026-12-04 (Kochschritt variant E; the AI assigns ingredients to steps, no word list); see K10–K16.

## Kochschritt mit Zutaten (Variante E)

Sources: user decisions 2026-11-25 (direction: tiles with a symbol per
ingredient, the tile shows that it should still be weighed, say "3 EL Mayo"
or tap the tile); 2026-12-04 (variant E: tiles with symbol, weight and state
below the sentence; the name stands small in the tile; a said amount
replaces the recipe amount, it is not added; the AI assigns ingredients to
steps and chooses the symbols); 2026-12-22 (the sentence always stays as in
the recipe; the amounts of this cooking stand on the tiles; a hint above
the sentence when other portions are cooked); mock G-E ("Kochschritt
E · B + C"). The part of 2026-12-04 and mock G-E that marked the amounts in
the sentence is replaced by the decision of 2026-12-22 (K11). The small
name in the tile of 2026-12-04 and mock G-E is replaced by the same
decision: amount and name are the strongest text on the tile (K10).

Which lines a step uses and each line's symbol come from the recipe's AI
assignment (cookbook_new Z1–Z5). The voice feedback line "Gehört: …" stays
as it is (user decision 2026-11-25), except that it goes when I go to
another place (K56, user 2026-12-24).
Changed 2026-12-22 (#967; correction of the #967 session 2026-12-22: no
released app reads the AI's symbols): which lines a step uses still comes
from the AI (cookbook_new Z1–Z4). A line's "symbol" in this file now means
the drawn icon of its food, else the letter, as on the recipe page
(cookbook_new I1; core widgets G1); a line with a chosen Vorrat item shows
that item's photo, else that item's icon, else the line's own drawn icon,
else the letter (core widgets G15; changed 2026-12-24, K55). The general
symbol is gone.

### K10 – A step shows one tile per line it uses
Source: user decisions 2026-11-25 and 2026-12-04; mock G-E.
Given: the recipe "Nudeln mit Mais und Thunfisch" with the lines "200 g
Nudeln", "1 Zwiebel", "1 Dose Thunfisch", "1 Dose Mais", "2 EL Mayonnaise",
and the step 2 "Zwiebel würfeln und mit Thunfisch, Mais und Mayonnaise
verrühren.", to which the AI assigned the last four lines.
When: I am at step 2 (the place "2" in the bar, K30).
Then: below the sentence stand four tiles, one each for "1 Zwiebel", "1 Dose
Thunfisch", "1 Dose Mais", "2 EL Mayonnaise", and none for "200 g Nudeln".
And: each tile shows a symbol, then the line's amount in this cooking
bold on its own line and the food's name below it ("1" over "Zwiebel",
"1 Dose" over "Thunfisch", "1 Dose" over "Mais", "2 EL" over
"Mayonnaise"), then a weight (or "Gewicht fehlt" when there is no
estimate, K17), and a state (changed 2026-12-25: before, amount and name
stood as one text; see "Amount and name on the tile").
And: below the tiles stands no tip line. Changed 2026-12-25 (K85;
proposal 2026-12-25, user may object): before, "Tipp auf eine Zutat oder
sag, was du nimmst. Ohne Wiegen schätzen wir das Gewicht." stood there.
And: a step to which the AI assigned no line shows no tile.
Phone only: that two similar symbols stay apart by the text under them.
Changed 2026-12-22 (#967, see the section note): "each tile shows a
symbol" means the line's drawn icon, else its letter. Given the fake server
answers `zwiebel` for "Zwiebel" and nothing fits for "Thunfisch", the tile
of "1 Zwiebel" shows `zwiebel` and the tile of "1 Dose Thunfisch" shows
"T". Source: mock C "Rezept"; core widgets G1.

Amount and name on the tile:
Source: user decision 2026-12-22 ("ja, bau es so um" to the sketch
"Kacheln: 4 EL Öl · 4 Zwiebeln"; the sentence stays as in the recipe, K11,
and the amounts of this cooking stand on the tiles); caller 2026-12-23 for
the wording rules below. Where marked "proposal", session choice
2026-12-23, user may object.
- The amount is the line's amount in this cooking, at its portions, also at
  the recipe's own portions. It is worded as the ingredient list words a
  line's amount; no plural is formed ("2 Zwiebel", "2 Dose Mais").
- Amount and name are the strongest text on the tile.
- Changed 2026-12-25 (user 2026-12-25, "A", tiles with a round picture,
  "amount bold, name below"; mocks N1 to N4): the "Text on the tile" of the
  table below stands on two lines: the amount bold on the first ("400 g",
  "2 EL", "1"), the food's name on the second ("Rinderhackfleisch", "Öl",
  "Zwiebel"). Where the line has no amount, the name stands alone. A
  bracket at the end of the name stands below it (K82). Layout and
  columns: K78.
- The amount is only the number and a unit the app already knows; no unit
  word is added for this (no word lists). A unit word the app does not
  know stays with the name: "1 Stange/n Lauch" shows "1" bold over
  "Stange/n Lauch". A text whose amount the app cannot read stays whole as
  the name (proposal 2026-12-25, user may object).
- A line without an amount of its own ("Petersilie"), and a line whose only
  amount is the recipe's estimated weight, show the name alone.
- Under it stand the weight and the state, as K12, K13, K17 fix them.
  Showing the amount before the name and dropping a repeated weight change
  no state: every state stays as the app shows it before this change
  (caller 2026-12-23).
- When the amount is itself the weight the tile would show, the weight is
  not shown a second time; the state stays. This holds also for an amount
  in ml whose weight is the same number (proposal: "200 ml Wasser" shows no
  "200 g" under it). An estimated weight ("≈ 48 g") always shows.
- g and ml with the same number count as the same amount in both
  directions, also after weighing: "30 g Olivenöl", weighed from a bottle
  kept in ml, shows no "30 ml" under it (session choice 2026-12-23, user may
  object).
- A weighed line whose text begins with a measure of its own that is not a
  number ("etwas Öl") shows the weight and the food alone: weighed 10 g, it
  reads "10 g Öl" (session choice 2026-12-23, user may object).
- The same holds when I set the amount of such a line in "Menge für dieses
  Kochen": my amount takes the place of the line's own measure, in the unit
  the Vorrat item keeps ("1 Prise Salz" set to 5 g reads "5 g Salz"; "etwas
  Öl" set to 2 pieces reads "2 Öl") (review of PR 1111, 2026-12-23).
- After weighing, a line whose Vorrat item counts pieces, and a line with
  no Vorrat item, keep the count as the amount, with the weighed weight under
  it ("1 Zwiebel" / "90 g"). Only a line whose Vorrat item holds g or ml
  shows the weight as the amount ("90 g Zwiebel") (session choice
  2026-12-23, user may object).
- A said amount stands as the amount ("3 EL Mayonnaise", K13).
- A line set to "weggelassen" keeps its amount and name; its state is
  "weggelassen" and it shows no weight (proposal).
| Recipe line     | Portions cooked                     | Text on the tile  | Weight line                                  | State         |
| --------------- | ----------------------------------- | ----------------- | -------------------------------------------- | ------------- |
| 2 EL Öl         | the recipe's own                    | 2 EL Öl           | its estimate with "≈", e.g. "≈ 24 g"         | wiegen        |
| 2 EL Öl         | twice the recipe's own              | 4 EL Öl           | twice that estimate, e.g. "≈ 48 g"           | wiegen        |
| 1 Zwiebel       | the recipe's own                    | 1 Zwiebel         | "≈ 80 g" (K12)                               | wiegen        |
| 1 Zwiebel       | twice the recipe's own              | 2 Zwiebel         | "≈ 160 g"                                    | wiegen        |
| 1 Dose Mais     | the recipe's own                    | 1 Dose Mais       | "≈ 285 g" (K17)                              | wiegen        |
| 1 Dose Mais     | twice the recipe's own              | 2 Dose Mais       | "≈ 570 g" (K17)                              | wiegen        |
| 240 g Reis      | the recipe's own                    | 240 g Reis        | none                                         | none (proposal, as a known weight in K14) |
| 240 g Reis      | twice the recipe's own              | 480 g Reis        | none                                         | none (proposal) |
| 200 ml Wasser   | the recipe's own                    | 200 ml Wasser     | none (proposal)                              | none (proposal) |
| 200 ml Wasser   | twice the recipe's own              | 400 ml Wasser     | none (proposal)                              | none (proposal) |
| Petersilie      | the recipe's own                    | Petersilie        | as K17: the recipe's estimate with "≈", or "Gewicht fehlt" | wiegen |
| Petersilie      | twice the recipe's own              | Petersilie        | as K17, scaled                               | wiegen        |
| 2 EL Mayonnaise | own, I said "3 EL Mayo"             | 3 EL Mayonnaise   | the estimate of 3 EL with "≈" (K13)          | statt 2 EL    |
| 2 EL Mayonnaise | twice, I said "3 EL Mayo"           | 3 EL Mayonnaise   | the estimate of 3 EL with "≈" (K13)          | statt 4 EL (session choice 2026-12-23, user may object: the recipe's amount at the portions cooked) |
| 1 Zwiebel       | own, Vorrat item "Zwiebel rot" kept in g, I said "Zwiebel 90 g" | 90 g Zwiebel | none ("90 g" is not repeated) | unchanged by this |
| 1 Zwiebel       | own, Vorrat item "Zwiebel" kept in pieces, weighed 90 g in "Wiegen" | 1 Zwiebel | "90 g" without "≈"               | unchanged by this |
| 1 Zwiebel       | own, no Vorrat item, weighed 90 g in "Wiegen" | 1 Zwiebel     | "90 g" without "≈"                           | unchanged by this |
| 2 EL Olivenöl   | own, Vorrat item "Olivenöl" kept in ml, weighed 30 g in "Wiegen" | 30 g Olivenöl | none (no "30 ml")                  | unchanged by this |
| etwas Öl        | own, weighed 10 g in "Wiegen"       | 10 g Öl           | none ("10 g" is not repeated)                | unchanged by this |
| 1 Prise Salz    | own, a Vorrat item kept in g chosen (so the line counts), set to 5 in "Menge für dieses Kochen" | 5 g Salz | none ("5 g" is not repeated) | unchanged by this |
| etwas Öl        | own, Vorrat item kept in g, set to 20 in "Menge für dieses Kochen" | 20 g Öl | none ("20 g" is not repeated) | unchanged by this |
| etwas Öl        | own, Vorrat item kept in pieces, set to 2 in "Menge für dieses Kochen" | 2 Öl | unchanged by this | unchanged by this |
| 1 TL Kümmel     | own, set to "weggelassen"           | 1 TL Kümmel       | none (proposal)                              | weggelassen   |
| 1 TL Kümmel     | twice, set to "weggelassen"         | 2 TL Kümmel       | none (proposal)                              | weggelassen   |
Must not: the name alone on a tile whose line has an amount; "2 Zwiebeln"
formed by the tile; "240 g Reis" with "240 g" under it; "30 g Olivenöl"
with "30 ml" under it; "10 g etwas Öl"; "5 g 1 Prise Salz"; "20 g etwas
Öl"; "2 etwas Öl"; "90 g Zwiebel" for a line whose Vorrat item counts pieces.
Look (proposal, user may object): number and unit never break apart ("4 EL"
/ "Öl" is allowed, "4" / "EL Öl" is not); nothing on the tile is cut at
text scale 1.3 and 2.0. Changed 2026-12-25: a tile no longer grows wider
for a long word; the word shrinks inside its column (K78).
Phone only: whether the tiles get too crowded.

### K11 – The sentence of a step reads exactly as in the recipe
Source: user decision 2026-12-22 ("Wollen wir es einfach in text nicht
ersetzen? Wir haben ja für jeden schritt die zutaten. Problem ist wenn
jemand hochskaliert aber die Anleitung bleibt gleich"; then "ja, bau es so
um"), after three reviews of issue #1093 found new sentences where
replacing amounts in the text went wrong. This replaces the user decision
of 2026-12-04 (amounts marked in the sentence) and mock G-E in that point.
Given: any step of any recipe, cooked for the recipe's own portions or for
other portions; any line of the step may be said ("3 EL Mayo"), changed in
"Wiegen", or set to "weggelassen".
When: I am at that step.
Then: the sentence reads exactly as the step's text in the recipe.
And: nothing is inserted into it, replaced, scaled, or marked; a number in
it stays as written at any portions.
And: the amounts of this cooking stand on the tiles (K10, K12, K13, K17);
the hint of K29 says so when other portions are cooked.
| Step text                                                         | Cooking                              | Sentence shown                                                    |
| ----------------------------------------------------------------- | ------------------------------------ | ----------------------------------------------------------------- |
| 2 TL Paprikapulver und 1 TL Kümmel einrühren.                     | the recipe's own portions            | 2 TL Paprikapulver und 1 TL Kümmel einrühren.                     |
| 2 TL Paprikapulver und 1 TL Kümmel einrühren.                     | twice the recipe's own portions      | 2 TL Paprikapulver und 1 TL Kümmel einrühren.                     |
| 2 TL Paprikapulver und 1 TL Kümmel einrühren.                     | own portions, I said "3 TL Paprika"  | 2 TL Paprikapulver und 1 TL Kümmel einrühren.                     |
| 2 TL Paprikapulver und 1 TL Kümmel einrühren.                     | own portions, "1 TL Kümmel" left out | 2 TL Paprikapulver und 1 TL Kümmel einrühren.                     |
| Reis aufsetzen (240 g Reis mit 480 ml Wasser).                    | the recipe's own portions            | Reis aufsetzen (240 g Reis mit 480 ml Wasser).                    |
| Reis aufsetzen (240 g Reis mit 480 ml Wasser).                    | twice the recipe's own portions      | Reis aufsetzen (240 g Reis mit 480 ml Wasser).                    |
| Zwiebel würfeln und mit Mayonnaise verrühren.                     | the recipe's own portions            | Zwiebel würfeln und mit Mayonnaise verrühren.                     |
| Zwiebel würfeln und mit Mayonnaise verrühren.                     | twice the recipe's own portions      | Zwiebel würfeln und mit Mayonnaise verrühren.                     |
| 2 große Zwiebeln (200 g) hacken.                                  | the recipe's own portions            | 2 große Zwiebeln (200 g) hacken.                                  |
| 2 große Zwiebeln (200 g) hacken.                                  | twice the recipe's own portions      | 2 große Zwiebeln (200 g) hacken.                                  |
| Auf Stufe 3 das Öl (2 EL) erhitzen.                               | the recipe's own portions            | Auf Stufe 3 das Öl (2 EL) erhitzen.                               |
| Auf Stufe 3 das Öl (2 EL) erhitzen.                               | twice the recipe's own portions      | Auf Stufe 3 das Öl (2 EL) erhitzen.                               |
| Zwiebel würfeln und mit Thunfisch, Mais und Mayonnaise verrühren. | the recipe's own portions            | Zwiebel würfeln und mit Thunfisch, Mais und Mayonnaise verrühren. |
| Alles verrühren.                                                  | twice the recipe's own portions      | Alles verrühren.                                                  |
Must not: "2 TL 2 TL Paprikapulver", "480 ml 200 ml Wasser", "1 Zwiebel
würfeln …" when the text has "Zwiebel", "4 TL Paprikapulver" or "480 g
Reis" in the sentence when cooked twice, or any part of the sentence
marked.

### K12 – The tile shows whether the weight is estimated
Source: user decision 2026-11-25 (the tile shows that the food should still
be weighed, because otherwise it is estimated); user decision 2026-12-04
(tile with weight and state); mock G-E.
Given: the step of K10; for "1 Zwiebel" no weight is weighed or said yet.
When: I am at step 2.
Then: the tile "1 Zwiebel" (K10) shows an estimated weight with "≈" (e.g.
"≈ 80 g") and the state "wiegen".

### K13 – A said amount replaces the recipe amount
Source: user decision 2026-12-04 (2 EL Mayonnaise in the recipe, the cook
says "3 EL Mayo": this replaces the 2 EL, it is not added); mock G-E; user
decision 2026-12-22 (the sentence stays as in the recipe, K11).
Given: the step of K10, with the line "2 EL Mayonnaise".
When: I say "3 EL Mayo".
Then: the line's amount in this cooking is 3 EL, not 5 EL.
And: the tile reads "3 EL Mayonnaise" (K10) and shows the estimated weight
of 3 EL with "≈" and the state "statt 2 EL".
And: what the meal counts for Mayonnaise is 3 EL.
And: the sentence does not change (K11), also when the step's text names
"2 EL Mayonnaise".
| Recipe line        | Said             | Amount afterwards |
| ------------------ | ---------------- | ----------------- |
| 2 EL Mayonnaise    | 3 EL Mayo        | 3 EL              |
| 2 EL Mayonnaise    | 1 EL Mayo        | 1 EL              |
| 1 Zwiebel (≈ 80 g) | Zwiebel 90 g     | 90 g              |

Which line a short said word names:
Source: session choice 2026-12-05 (how a short said word finds its line;
the user decided 2026-11-25 and 2026-12-04 that "say 3 EL Mayo" works).
- A said food word that is not the whole name of a line of the current
  step names a line only when it is the beginning of the food name of
  exactly one line of the current step whose amount counts in the said
  measure ("Mayo" → "Mayonnaise").
- When it is the beginning of two or more such lines, or of none, nothing
  is replaced; the said words are handled as an unknown word is today.
- Only the lines of the current step are looked at; lines of other steps
  and any list of short words play no part.
| Lines of the current step            | Said        | Afterwards                                  |
| ------------------------------------ | ----------- | ------------------------------------------- |
| 2 EL Mayonnaise, 1 Zwiebel           | 3 EL Mayo   | Mayonnaise 3 EL; Zwiebel unchanged          |
| 2 EL Sojasauce, 1 EL Sojaöl          | 3 EL Soja   | nothing replaced: 2 EL Sojasauce, 1 EL Sojaöl |
| 2 EL Mayonnaise                      | 3 EL Ketchup | nothing replaced: 2 EL Mayonnaise          |
| 2 EL Sojasauce, 200 ml Sojamilch     | 3 EL Soja   | Sojasauce 3 EL; Sojamilch unchanged         |
| 1 Zwiebel (step 1); 2 EL Mayonnaise (step 2), I am at step 1 | 3 EL Mayo | nothing replaced: 2 EL Mayonnaise |

### K14 – Tapping a tile opens "Wiegen"
Source: user decision 2026-11-25 (tap the tile and change what one really
took); user decision 2026-12-04 (Lücke 1: a tap on an ingredient tile opens
the existing sheet "Wiegen": type grams; other amounts such as "3 EL" go
through Sprechen or Schreiben); mock G-E. The sheet itself, without the key
with the estimate: K41.
Given: the step of K10; the tile "1 Zwiebel" shows an estimate with "≈" and
"wiegen" (K12).
When: I tap the tile "1 Zwiebel".
Then: the sheet "Wiegen" opens for the line "1 Zwiebel".
| In "Wiegen" I                 | Tile afterwards                            |
| ----------------------------- | ------------------------------------------ |
| type 90 g and confirm         | "1 Zwiebel" with "90 g" without "≈" under it (K10: no Vorrat item, the count stays); the line's weight is 90 g |
And: an amount in spoons or pieces, such as 3 EL instead of "2 EL
Mayonnaise", I give by Sprechen or by typing ("3 EL Mayo", K13), not in
this sheet; on a step the typing is "Zutat dazu" in the view "Zutaten"
(K86, changed 2026-12-25).

### K15 – A step that does not name its food keeps its sentence
Source: user decision 2026-12-04 (answer to criteria question 2: the
sentence stays unchanged; only the tiles show food and amount); user
decision 2026-12-22 (K11: every sentence stays as in the recipe).
Given: the recipe of K10 with the step "Alles verrühren.", to which the AI
assigned "1 Dose Thunfisch", "1 Dose Mais", "2 EL Mayonnaise".
When: I am at that step.
Then: the sentence reads exactly "Alles verrühren.", with no amount added
and nothing marked.
And: below it stand the tiles "1 Dose Thunfisch", "1 Dose Mais", "2 EL
Mayonnaise", each with its weight and state (K10, K12, K17).
| Step sentence                                                    | Sentence shown                                                    |
| ---------------------------------------------------------------- | ----------------------------------------------------------------- |
| Alles verrühren.                                                 | Alles verrühren.                                                  |
| Zwiebel würfeln und mit Thunfisch, Mais und Mayonnaise verrühren. | Zwiebel würfeln und mit Thunfisch, Mais und Mayonnaise verrühren. |
| Zwiebel würfeln, dann alles verrühren. (assigned: Zwiebel, Mais) | Zwiebel würfeln, dann alles verrühren.                            |

### K16 – A recipe without its assignment yet shows no tiles
Source: user decision 2026-12-04 (answer to criteria question 1: without
an AI answer the recipe shows the general symbol and no tiles in the
cooking step; the assignment comes later).
Given: a recipe saved while the AI gave no answer, so it has no symbols and
no step assignment yet (cookbook_new Z6).
When: I prepare and cook it.
Then: every row under "Alle Zutaten" and the card "Hast du das da?" show
the general symbol.
And: every step shows its sentence unchanged (K11) and no tile.
And: with other portions than the recipe's, such a step shows the hint as
any step without tiles does (K29).
And: cooking works to the end as with any other recipe.
Changed 2026-12-22 (#967, see the section note): without an AI answer the
rows and the card no longer show "the general symbol"; each line shows its
drawn icon or its letter (cookbook_new I1), as with an AI answer. Only the
tiles in the steps wait for the AI.

### K17 – A line in cans or packs shows the recipe's estimated weight
Source: user decision 2026-12-05 (question: "Soll eine Kachel wie „1 Dose
Mais“ ein geschätztes Gewicht zeigen („≈ … · wiegen“) – ja, schätzen, oder
nein, „Gewicht fehlt · wiegen“?"; answer: "ja schätzen, die ki hat ja schon
vorgeschätzt oder"); the tiles show the amounts of this cooking, at its
portions (user decisions 2026-12-04 and 2026-12-22); K12; session choice
2026-12-05, small thing decided by the session; the user decided only the
estimate fallback (scope: K17 changes only the tiles that would read
"Gewicht fehlt" before it).
Given: the step of K10; the line "1 Dose Mais" names no weight; when the
recipe's nutrition was estimated, the AI estimated 285 g for this line; no
weight is weighed or said for it yet; no Vorrat item with a known weight is
assigned to it (none at all, or one without a usable weight).
When: I am at step 2.
Then: the tile "1 Dose Mais" (K10) shows "≈ 285 g" and the state "wiegen";
cooked twice, it reads "2 Dose Mais" with "≈ 570 g".
| Recipe's estimate for "1 Dose Mais" | Portions cooked        | Tile                                   |
| ----------------------------------- | ---------------------- | -------------------------------------- |
| 285 g                               | the recipe's own       | "1 Dose Mais", "≈ 285 g", "wiegen"     |
| 285 g                               | twice the recipe's own | "2 Dose Mais", "≈ 570 g", "wiegen"     |
| none (the AI gave no weight for it) | the recipe's own       | "1 Dose Mais", "Gewicht fehlt", "wiegen" |
And: the same holds for "1 Dose Thunfisch" and any other line whose measure
is no weight.
And: "Gewicht fehlt" shows only when the recipe has no estimate for the line.
And: the recipe's estimate shows only when no weight comes from an assigned
Vorrat item, from the recipe editor, or from weighing or saying. A line
whose weight the cook typed in the recipe editor, and a line whose assigned
Vorrat item yields a weight (K12), show that weight as before; K17 changes
nothing for them.

### K21 to K26 – dropped
Dropped 2026-12-22, numbers not reused: they read and replaced amounts that
already stand in the step's text (issue #1093); the user decision of
2026-12-22 (K11) leaves the sentence as in the recipe, so nothing in it is
read or replaced any more.

### K27 (Look) – A number in the sentence never stands alone at a line end
K27 (Look): In the sentence of a step, a number written in digits never stands alone at the end of a line. It stays on one line with the word after it, at any text size (also 1.3 and 2.0), as far as that pair fits the width. The text after that word may wrap as before. Source: phone test 2026-12-22 #1093 (seen "… und 2 / Knoblauchzehen anbraten."), user decision 2026-12-22 ("Alle drei beheben"); every number in digits, not only a marked amount, since nothing is marked any more (K11): caller 2026-12-22.
| Number in the sentence | Allowed break                  | Must not                     |
| ---------------------- | ------------------------------ | ---------------------------- |
| 2 Knoblauchzehen       | before "2 Knoblauchzehen"      | "… und 2" / "Knoblauchzehen" |
| 2 EL Öl                | "2 EL" / "Öl"                  | "2" / "EL Öl"                |
| 10 Minuten             | before "10 Minuten"            | "10" / "Minuten"             |
| Stufe 3 das            | before "3 das"                 | "Stufe 3" / "das"            |
And: when the number and the next word together are wider than the line,
the break between them is allowed, and that word is not cut when it fits
the line alone: "2" / "Knoblauchzehen", never "2 Knoblauchzehe" / "n".
Source: review 2026-12-22, session choice, user may object.
Phone only: how the lines fall on a real phone width.

### K28 (Look) – The state word on a tile never breaks inside a word
K28 (Look): On a step's tile, the state of a line never breaks inside a word, at any text size (also 1.3 and 2.0): "weggelassen" stands whole. A state of several words ("nicht gewogen"; "zählt nicht mit" until 2026-12-25, P43) may wrap between words (on a tile it stays whole since K62, 2026-12-24; "nicht gewogen · ≈ 5 g" wraps only at "·", K62). Source: phone test 2026-12-22 #1093 (seen "weggelass / en"), user decision 2026-12-22 ("Alle drei beheben").
| State on the tile | Allowed break                    | Must not                 |
| ----------------- | -------------------------------- | ------------------------ |
| weggelassen       | none                             | "weggelass" / "en"       |
| nicht gewogen     | none, or between words ("nicht" / "gewogen") | inside "nicht" or "gewogen" |
Phone only: how the tile looks on a real phone width.

### K29 – With other portions, a hint says for whom the text's amounts are
Source: user decision 2026-12-22 ("ja, bau es so um" to the hint "Mengen im
Text gelten für 4 Portionen. Deine Mengen stehen auf den Kacheln.", shown
only when other portions than the recipe's are cooked). Steps without
tiles (first sentence only, or no hint), and what counts as a time:
session choice 2026-12-22, user may object.
Given: the recipe has 4 portions.
When: I am at a step.
Then: directly above the step's sentence stands the hint of the table.
| Portions cooked  | The step                                                                        | Hint above the sentence                                                         |
| ---------------- | ------------------------------------------------------------------------------- | ------------------------------------------------------------------------------- |
| 4 (the recipe's) | any step, with or without tiles                                                 | none                                                                            |
| 8                | has tiles: "Zwiebel würfeln und mit Thunfisch, Mais und Mayonnaise verrühren." | "Mengen im Text gelten für 4 Portionen. Deine Mengen stehen auf den Kacheln."   |
| 2                | has tiles: "Alles verrühren."                                                   | "Mengen im Text gelten für 4 Portionen. Deine Mengen stehen auf den Kacheln."   |
| 8                | no tiles, a number in digits: "Mit 500 ml Wasser aufgießen."                    | "Mengen im Text gelten für 4 Portionen." only                                   |
| 8                | no tiles, a time and another number: "Nach 10 Minuten 200 ml Sahne zugeben."    | "Mengen im Text gelten für 4 Portionen." only                                   |
| 8                | no tiles, no number: "Abschmecken und servieren."                               | none                                                                            |
| 8                | no tiles, only a time: "10 Minuten köcheln lassen."                             | none                                                                            |
| 8                | no tiles, a number written as a word: "Zwei Eier verquirlen."                   | none                                                                            |
The number in the hint is the recipe's own portions:
| Recipe's portions | Portions cooked | First sentence of the hint             |
| ----------------- | --------------- | -------------------------------------- |
| 4                 | 8               | Mengen im Text gelten für 4 Portionen. |
| 2                 | 1               | Mengen im Text gelten für 2 Portionen. |
| 1                 | 2               | Mengen im Text gelten für 1 Portion.   |
And: in English the hint reads "Amounts in the text are for 4 servings.
Your amounts are on the tiles.", with "1 serving" in the singular.
And: a step whose tiles are all "weggelassen" still has tiles and shows the
whole hint.
And: a number is part of a time when a time unit follows it directly ("10
Minuten", "1 Stunde"); every other number in digits counts, also "Stufe 3"
or "180 Grad".
And: the hint never changes the sentence (K11).
And: wherever the whole hint shows, each tile of the step shows its line's
amount in this cooking (K10), so "Deine Mengen stehen auf den Kacheln" holds.
Look: the hint is a clear notice and does not go under: a box of its own
across the page, on the app's raised card surface with its rounded corners,
with an info icon at its start and a clear gap to the step's sentence. Both
sentences stand in ink, neither is muted; the first stands stronger than the
second; both are smaller than the step's sentence. The box is neither in the
colour of the main button nor in a warning colour: it informs. At text scale
1.3 and 2.0, also 320 wide, the hint wraps, no text is cut and the number
stays on one line with its word ("4 Portionen"), in light and in dark mode.
Source: phone test 2026-12-23, user finding ("der text geht
unter irgendiwe"); box, icon and colours: session choice 2026-12-23, user
may object; strength and size of the sentences: session choice 2026-12-22,
user may object.
Phone only: whether the hint is noticed and reads well.

## Wie viel nimmst du? (Vorrat nach Gewicht)

### K18 – A food kept by weight asks how much, also when the line counts otherwise
Source: user, 2026-12-05 (emulator walkthrough of "Hast du das da?";
question: "Soll das Fenster dort trotzdem kommen, mit „Alles · 500 g“ und
„Selbst angeben“?"; answer: "ja, soll trotzdem kommen. vielleicht möchte die
person jetzt wiegen"); K14 (the sheet "Wiegen"); session choice 2026-12-05
(the answer "Beim Kochen wiegen", and what closing the sheets does).
Changed 2026-12-23: it also follows "Austauschen" (user 2026-12-23,
"Hab ich" and "Austauschen" open the same page; P11). Two foods for one
line come by "Zweite Packung" (P15).
Given: the recipe of K10; in "Hast du das da?" I answer "Hab ich" (or,
since 2026-12-23, "Austauschen", P11) for the
line "1 Zwiebel" and choose exactly one Vorrat food, "Zwiebel rot", kept in
grams with 500 g there for the line; the line has no weight yet.
When: I have chosen the food.
Then: the sheet "Wie viel nimmst du?" opens.
And: it has no answer "… · wie im Rezept".
And: its answers are, in this order, "Beim Kochen wiegen" (the main
button), "Andere Menge" and "500 g · alles". Changed 2026-12-24 (K68):
before, the order was "Alles · 500 g", "Andere Menge", "Beim Kochen
wiegen". Changed 2026-12-25 (P44): "Alles · 500 g" reads "500 g · alles",
the amount first.
| In "Wie viel nimmst du?" I            | Afterwards                                                        |
| ------------------------------------- | ----------------------------------------------------------------- |
| tap "500 g · alles"                   | the line's weight is 500 g; at step 2 the tile reads "500 g Zwiebel" (K10, food kept in g), without "≈" and not "wiegen" |
| tap "Andere Menge"                    | the sheet "Wiegen" opens for "1 Zwiebel" (K14)                     |
| tap "Andere Menge", type 90 g, confirm | the line's weight is 90 g; the tile reads "90 g Zwiebel", without "≈" |
| tap "Andere Menge", close "Wiegen" without confirming | back to "Wie viel nimmst du?"; where the flow cannot go back, nothing is stored, as closing the sheet (changed 2026-12-25, was "as "Beim Kochen wiegen"") |
| tap "Beim Kochen wiegen"              | the line has no weight; the card reads "Aus dem Vorrat. 500 g da. Gewogen wird beim Kochen."; at step 2 the tile "1 Zwiebel" shows "≈ … g" and "wiegen" (K12) |
| close the sheet (back, a tap beside it, pulling it down) | nothing is stored: the line is exactly as before the pick; no food assigned, held or added to the Vorrat (changed 2026-12-25, was "as "Beim Kochen wiegen"") |
And: a weight given here counts as a weight given in "Wiegen" while cooking.
And: "Beim Kochen wiegen" stays a real answer. Changed 2026-12-25: phone
test "Kochen und Fertig" (closing assigned the food with the line's
amount); coordinator 2026-12-25, user may object.
Must not: closing "Wie viel nimmst du?" or its keypad stores an amount, a
pick or a Vorrat food.
When the sheet opens, by the line and the chosen food:
| Line                                  | Chosen Vorrat food(s)                    | Sheet                                   |
| ------------------------------------- | ---------------------------------------- | --------------------------------------- |
| 1 Zwiebel                             | Zwiebel rot, 500 g                       | opens, no "wie im Rezept" (this criterion) |
| 2 EL Mayonnaise                       | Mayonnaise, 250 ml                       | opens, no "wie im Rezept"               |
| 1 Dose Mais                           | Mais, 285 g                              | opens, no "wie im Rezept"               |
| Salz (no amount)                      | Salz, 1000 g                             | opens, no "wie im Rezept"               |
| 1 Zwiebel, already weighed 90 g       | Zwiebel rot, 500 g                       | does not open                           |
| 1 Zwiebel                             | Zwiebel rot, 500 g, and Zwiebel weiß, 300 g | does not open                        |
| 400 g Nudeln                          | Nudeln, 500 g                            | opens with "400 g · wie im Rezept" (unchanged) |
| 200 g Nudeln                          | Nudeln, 1 kg                             | does not open (unchanged)               |
And: the rule for lines whose amount counts in the food's unit (grams on
grams, ml on ml, pieces on pieces) stays as it is: only the last two rows
show it, and K18 changes nothing there.
And: the app still never chooses a Vorrat food for the line; the sheet
opens only after my own choice (V2).

## Vorbereiten mit Symbolen (Variante B)

Sources: user decision 2026-11-25 ("so hab ich es mir vorgestellt": a
general symbol in the list and large on the card; once the cook assigns a
Vorrat item, the row shows that product's picture instead of the symbol);
mock V-B; the standing rule that the app never picks a Vorrat item itself
(user decision 2026-11-13).

### V1 – Rows and the card show the line's symbol
Source: user decision 2026-11-25; mock V-B. Changed 2026-12-23: the card has
five answers (P1; user 2026-12-23, board 3A).
Given: a recipe with the lines "200 g Nudeln", "1 Dose Thunfisch", "1 Dose
Mais", "1 Zwiebel", "2 EL Mayonnaise", and the AI gave each line a symbol.
When: I tap "Vorbereiten" and "Hast du das da?" asks for "1 Dose Mais".
Then: the card shows the symbol of "Mais" large, with "1 Dose" and "Mais",
and the answers "Hab ich", "Austauschen", "Kaufen", "Nicht wiegen",
"Weglassen" (P1).
And: every row under "Alle Zutaten" shows its line's symbol, no letter tile.
Changed 2026-12-22 (#967; Order 967: the letter is the last step, also
while no answer has come; mock C "Rezept"): the symbol is the line's drawn
icon (the AI no longer gives one), and a line without an icon shows its
letter; "no letter tile" no longer holds. Given the fake server answers
`mais` for "Mais", the card shows `mais` large with "1 Dose" and "Mais".

### V2 – Only my own choice puts a product photo on a row
Source: user decision 2026-11-25; user decision 2026-11-13 (the app never
picks a Vorrat item for a line); mock V-B (a row with a chosen item:
"Foto vom gewählten Vorrat-Artikel").
Given: the recipe of V1, and the Vorrat holds "Nudeln", "Mayonnaise" and
"Thunfisch in Öl", each with a product photo.
When: I answer each line as below.
Then:
| Line              | What I did                                              | Row in "Alle Zutaten"         |
| ----------------- | ------------------------------------------------------- | ----------------------------- |
| 200 g Nudeln      | "Hab ich", chose the Vorrat item "Nudeln"               | the product photo of "Nudeln" |
| 1 Dose Mais       | "Kaufen"                                                | the symbol                    |
| 1 Zwiebel         | "Weglassen"                                             | the symbol                    |
| 2 EL Mayonnaise   | not answered yet, although the Vorrat has "Mayonnaise"  | the symbol, no photo          |
| 1 Dose Thunfisch  | "Austauschen", chose the Vorrat item "Thunfisch in Öl" (P11) | the product photo of "Thunfisch in Öl" |
Row "Thunfisch in Öl" and that item in "Given" added 2026-12-23 for the
answer "Austauschen" (P1; proposal 2026-12-23 (criteria), user may object:
a swapped line counts as my own choice). A line set to "Nicht wiegen" shows
the symbol, as "Weglassen" does.
Changed 2026-12-22 (#967, see the section note): "the symbol" in the rows
means the line's drawn icon, else its letter. A same-named Vorrat item may
give its icon (core widgets G1, step 3), never its photo. Added row (core
widgets G15; #967 comment 2026-12-22, note for #987): a line for which I
chose a Vorrat item without a product photo shows that item's drawn icon,
else its letter.
| Line              | What I did                                                                      | Row in "Alle Zutaten" |
| ----------------- | ------------------------------------------------------------------------------- | --------------------- |
| 1 Zwiebel         | "Hab ich", chose the Vorrat item "Rote Zwiebeln" without photo, icon `zwiebel`  | `zwiebel`             |

## Drawn icons when the cooking mode puts lines on the list (#967)

### K50 – A line put on the shopping list takes its icon along
Source: core widgets G15; proposal 2026-12-22, user may object.
Given: the line "1 Dose Mais" shows `mais`.
When: I answer "Kaufen" and the line goes on the shopping list.
Then: its entry on the list shows `mais` at once; "Mais" is not sent to the
server again.

## Vorbereiten: eine Zutat, Alles bereit, Welches nimmst du? (#1028)

Package 1 ("Rezept und Vorbereiten") of issue #1028. It answers the user's
cooking walkthrough of 2026-12-16. Not here: the cooking
steps, "Mise en place", weighing and the end page (package 2), and the
recipe page with its Fassungen (cookbook_new). The card "Als Fassung
merken?" on the end page is here (P33 to P42); where it stands and when it
wins over the photo question is package 2's (K47, K48).

Sources of this section (notes folder
`side-session-notes/local_1944b9ec-9af2-4ff2-83a8-86f1f94a1ba3/`):

- **Board 3A, 4A, 4T, 5O, 5N, 5T** = boards of the canvas "Rezept und
  Vorbereiten", https://claude.ai/artifact/Cw4npP4ZesCjFg7Dsv9XMV, files
  `rezept-1028-mocks/project/*.dc.html` (generator `gen.py`): 3A =
  "Vorbereiten", "A · Vier Knöpfe"; 4A = "Bereit", "A · Tipp auf die Zeile";
  4T = "Bereit", "Nach dem Tipp auf Rinderhack"; 5O, 5N, 5T = "Auswahl",
  "Beim Öffnen, Passendes da", "Beim Öffnen, nichts Passendes", "Beim
  Tippen". Chosen by the user on 2026-12-23. Not sources: "Heute
  (nachgezeichnet)", 3B, 3C, 4B ("Doch nehmen", "Austauschen" on every row)
  and the older drafts of board 5 ("Barcode", "Neu eintragen", "Läuft bald
  ab", "… frei", "verplant" under a row). Board 2 "Bearbeiten" (accepted
  2026-12-23) is cited once for a text. Foods and numbers are examples.
- **Walkthrough Fn** = finding n of the user in
  `kochmodus-durchgang-2026-12-16.md`. Where that file says "own
  observation", it is not the user's.
- **User 2026-12-23** = the user's decisions in
  `rezept-1028-stand-und-decisions.md`, quoted where they are cited.
- **Spec 2026-10-31** = `~/dev/yamt/.claude/notes/kochmodus-spec.md` §2.1
  "Menge passt nicht" and §2.4, approved by the user on 2026-10-31; **A5,
  A9, A20** = rows of `kochmodus-mvp-decisions.md` (2026-11-08).
- **Session proposal 2026-12-23** = "Selbst entschieden" and "Auswahl als
  Fenster" of the package 1 session: proposal, user may object.
- **Agreement 2026-12-23** = agreed between the package 1 and package 2
  sessions, not seen by the user: proposal, user may object.
- **Proposal 2026-12-23 (criteria)** = small points the criteria agent
  decided, following the rest of the app: user may object.
- **#940** = `lib/features/product_search_hub/CRITERIA.md`, section "Die
  neue Suche (#940)", and **GF12 to GF16** in the same file. #940 lands on
  master before this section is built; its criteria hold here where cited
  and are not repeated.

Words used below:

- *picture* (of a line, on the card, in a row or in a sheet head; changed
  2026-12-23 for the drawn icons #967, sources: the #967 notes under V1 and
  V2, `lib/core/widgets/CRITERIA.md` G1, G2, G15, cookbook_new I1): a line
  with a pick shows the pick's product photo; a pick without a photo shows
  its drawn icon, else its letter (G15). A line without a pick shows its
  drawn icon, else its letter; a same-named Vorrat item may give its icon,
  never its photo (G1, V2). After "Austauschen" the picture follows the new
  pick; after "Auswahl zurücknehmen" it is the line's own again.
  | Line                      | What happened                                   | Picture                        |
  | ------------------------- | ----------------------------------------------- | ------------------------------ |
  | 800 g Spitzkohl, icon `kohl` | open                                         | `kohl`                         |
  | 800 g Spitzkohl           | "Austauschen", pick "Chinakohl" with a photo    | the photo of "Chinakohl"       |
  | 800 g Spitzkohl           | "Austauschen", pick "Chinakohl" without a photo, icon `kohl` | `kohl`            |
  | 800 g Spitzkohl           | "Austauschen", pick "Pak Choi" without photo or icon | the letter "P"            |
  | 800 g Spitzkohl           | "Austauschen", then "Auswahl zurücknehmen"      | `kohl`                         |
  | 1 Prise Muskat, no icon   | "Nicht wiegen"                                  | the letter "M"                 |
- *the card*: the card "Hast du das da?" on "Vorbereiten" for one open line.
- *open line*: a line with no answer yet.
- *pick*: the Vorrat food or food I tap in "Welches nimmst du?".
- *free*: what a Vorrat food holds minus what running or paused cookings
  other than this line hold of it ("verplant", A20).
- *this cooking only*: the change holds for this Kochvorgang; the Original
  or the Fassung that is cooked stays as it is (CONTEXT.md "Kochvorgang";
  user 2026-10-29 and 2026-10-31; user 2026-12-23 "ändert man was am rezept
  obe beim kochen oder sonst wo entsteht eine kopie").

### P1 – The card has "Hab ich" and four answers below it
Source: board 3A; user 2026-12-23 ("ja passt, weiter mit den vier
knöpfen", read as variant A and reported back so); walkthrough F7
("Austauschen"), F8 (an answer that is not "Weglassen"); user 2026-12-23
("Ja, zählt nicht": "Nicht wiegen" beside "Weglassen").
Given: on "Vorbereiten" the card asks for the line "800 g Spitzkohl".
Then: the card shows the line's picture large (its drawn icon, else its
letter; see *picture*), "800 g" and "Spitzkohl", the
question "Hast du das da?", the main button "Hab ich" across the card, and
below it four buttons in two columns: "Austauschen", "Kaufen", "Nicht
wiegen", "Weglassen".
Must not: an explanation line under each answer (board 3B), answers as
links (board 3C).

### P2 – What each answer does to the line, the Vorrat, the nutrition and the shopping list
Source: board 3A, 4A; user 2026-12-23 ("Hab ich" and "Austauschen" open the
same page; after "Austauschen" the line is named after the pick, "statt
…"); user 2026-12-23 ("Ja, zählt nicht": "Nicht wiegen" stays in the recipe
and the steps, takes nothing from the Vorrat, does not count in the
nutrition, the row says "zählt nicht mit"); CONTEXT.md "Austauschen",
"Nicht wiegen"; spec 2026-10-31 §2.4 (held, taken at the end).
Given: the line "800 g Spitzkohl" is open.
| Answer       | Opens                         | Line afterwards                     | Vorrat                                                     | Nutrition                    | Shopping list |
| ------------ | ----------------------------- | ----------------------------------- | ---------------------------------------------------------- | ---------------------------- | ------------- |
| Hab ich      | "Welches nimmst du?" (P13)    | after a pick: "800 g Spitzkohl", "bereit" | the pick's amount is held for this cooking and taken at the end, as today | counts with the pick's values | nothing      |
| Austauschen  | "Welches nimmst du?" (P13)    | after a pick: "800 g Chinakohl", "statt Spitzkohl" (P11) | as "Hab ich"                         | counts with the pick's values | nothing      |
| Kaufen       | nothing                       | "800 g Spitzkohl", state as today (P30) | nothing held                                           | as today (P30)               | the line comes onto the shopping list ("Kommt auf die Einkaufsliste", board 4T), when and with which amount as today (P30) |
| Nicht wiegen | nothing                       | "800 g Spitzkohl", "nicht gewogen" (P43) | with a food I chose for the line: it stays, and the line takes what it needs from it (P28); else nothing held or taken from my Vorrat, and the estimated food is used up by this cooking (P19) | counts with the estimate, "≈"; unknown until it comes (P43) | nothing  |
| Weglassen    | nothing                       | "800 g Spitzkohl", "weggelassen"    | nothing held, nothing taken                                | does not count               | nothing       |
And: a line set to "Nicht wiegen" goes into the pot: it stays in the recipe
and in the steps. A line set to "Weglassen" does not go into the pot; its
tile says "weggelassen" (K10).
And: closing "Welches nimmst du?" without a pick leaves the line open and
the card as it was.
And: every answer holds for this cooking only.
And: after an answer the card asks for the next open line, as today.
And: what "Kaufen" does stands in P30. Since 2026-12-25 no line starts
answered by itself; Salz, Pfeffer, Zucker, Wasser and a Prise start open
(P31 retired, P43).
Changed 2026-12-25 (P43): the row "Nicht wiegen" said "zählt nicht mit"
and "does not count".

### P3 – The top of "Vorbereiten": whole title, "Pause", "Noch 3 offen"
Source: board 3A, 4A; session proposal 2026-12-23 ("8 von 11 geklärt"
becomes "Noch 3 offen", "Später" becomes "Pause"); K19 (whole title);
proposal 2026-12-23 (criteria) for the text after "Pause" without anything
held (the notes of 2026-12-23 found that the text shows also when nothing is
held).
Then: the top bar shows the back arrow, the recipe's name in full as K19
fixes it ("Zuweisen" in K19 is this page), and the button "Pause"; the menu
with "Verwerfen" (D1) stays. Below it
a bar with one segment per line, answered lines filled, and below the bar
the number of open lines:
| Lines | Answered | Text under the bar          |
| ----- | -------- | --------------------------- |
| 11    | 8        | "Noch 3 offen"              |
| 11    | 10       | "Noch 1 offen"              |
| 11    | 11, none with "Kaufen" | none; all segments filled; "Alles bereit" (P6) |
A line counts as answered by any answer of P2; "Hab ich" and "Austauschen"
only after a pick. No line counts as answered from the start; Salz,
Pfeffer, Zucker, Wasser and a Prise are open until I answer them (changed
2026-12-25, P43; P31 retired).
"Pause" does what "Später" did. The text afterwards (the first row is
today's text, as the notes of 2026-12-23 quote it):
| The cooking holds of the Vorrat | Text                                   |
| ------------------------------- | -------------------------------------- |
| something                       | "Pausiert. Der Vorrat bleibt verplant." |
| nothing                         | "Pausiert."                            |
Must not: "8 von 11 geklärt", "Später", "Hack-Spitzkohl-Pfanne mit…".

### P4 – Rows on "Vorbereiten" say "bereit", not "da"
Source: board 3A; session proposal 2026-12-23 ("da" becomes "bereit"; "Im
Rezept 500 g" on every row whose amount changed); proposal 2026-12-23
(criteria) for a tap on a row.
Under the card, the rows under "Alle Zutaten" show the amount, the name, a
second line where one applies, and the state at the right:
| Line                                         | Second line         | State             |
| -------------------------------------------- | ------------------- | ----------------- |
| 500 g Rinderhack, picked, changed to 400 g   | "Im Rezept 500 g"   | "bereit"          |
| 240 g Reis (roh), picked                     | none                | "bereit"          |
| 800 g Spitzkohl, swapped to Chinakohl (P11)  | "statt Spitzkohl"   | "bereit"          |
| 1 Zwiebel, open                              | none                | "offen"           |
| 2 TL Paprikapulver, "Nicht wiegen"           | none                | "nicht gewogen" (P43; was "zählt nicht mit") |
| 1 TL Kümmel, "Weglassen"                     | none                | "weggelassen"     |
| a line answered "Kaufen"                     | none                | as today          |
The word "bereit" replaces only the state word "da" of a row. The stock
texts "560 g da" (P14), "Aus dem Vorrat. 500 g da." (K18) and those of K20
stay.
A tap on a row: an open row brings its line onto the card; an answered row
opens the sheet of P8. The rows here show no arrow (board 3A).
Changed 2026-12-28 (#1021, Session 2026-12-28 after the user's "Pfeil"
answer, user may object; P48): answered rows show the arrow, open rows
none. The row is the shared row of core widgets ZR1: the name left, the
amount right, the state under the amount, the second line under the
macros; "show the amount, the name" no longer means the amount first.
Note: board 3A shows "Im Rezept 500 g" here and board 4A "Im Rezept 500 g,
geändert auf 400 g" on "Alles bereit" (P7). Each page follows its board.
Must not: "da" as the state of a row.

### P5 – "Zutat hinzufügen" stands under the list
Source: walkthrough F1 ("ich will stattdessen einen eintrag unter den
zutaten mit ‚+ zutat hinzufügen'"), F10 ("das + oben ist immer noch
überflüssig"); board 3A, 4A; session proposal 2026-12-23 (also on "Alles
bereit"); cookbook_new T7, T8 (user decision 2026-12-04: comma and
semicolon split a typed line, "Als eine Zeile" takes it back; T7's
exceptions of 2026-12-25 hold here too), applied here
as proposal 2026-12-23 (criteria).
Then: the last row under "Alle Zutaten", on "Vorbereiten" and on "Alles
bereit", is "Zutat hinzufügen" with a plus. The top bar has no "+".
When: I tap it, type a line and add it.
Then: the typed line becomes new lines of this cooking only; each is open.
The count of P3 grows, and the card asks for them. Added from "Alles
bereit", the page shows the card again.
| Typed and added          | New lines of this cooking             | Text under the bar, 11 lines all answered before |
| ------------------------ | ------------------------------------- | ------------------------------------------------ |
| Zimt, Nelken; Muskat     | "Zimt", "Nelken", "Muskat"            | "Noch 3 offen"                                   |
| Salz, Pfeffer; Muskat    | "Salz", "Pfeffer", "Muskat"           | "Noch 3 offen" (all three start open, P43) |
| 0,5 l Milch              | "0,5 l Milch"                         | "Noch 1 offen"                                   |
| 1,5 kg Mehl, 2 Eier      | "1,5 kg Mehl", "2 Eier"               | "Noch 2 offen"                                   |
| Salz. Pfeffer            | "Salz. Pfeffer", open (P43)           | "Noch 1 offen"                                   |
| Zimt. Nelken             | "Zimt. Nelken"                        | "Noch 1 offen"                                   |
Changed 2026-12-24 (coordinator; P31 wins): the row "Salz. Pfeffer" said
"Noch 1 offen"; a full stop does not split, and the app counts this text as
not counted, so the line starts as "zählt nicht mit". The row "Zimt.
Nelken" shows that a full stop does not split a counted line either.
Changed 2026-12-25 (P43, P31 retired): "Salz, Pfeffer; Muskat" gives "Noch
3 offen" and "Salz. Pfeffer" "Noch 1 offen" again, because these lines start
open.
The split follows T7; after a split, "Als eine Zeile" takes it back as in
T8.
Must not: a new line in the Original or the Fassung; a "+" in the top bar.

### P6 – "Alles bereit" shows kcal with the three macros and "Kochen"
Source: board 4A; user 2026-12-23 ("a": variant A of board 4); walkthrough
F9 ("dann steht da alles bereit und eine nährwerttabelle etc. soweit so
gut"); proposal 2026-12-23 (criteria) for "≈", for "1 Portion" and for the
states not drawn; user 2026-12-23, search session #940 ("Fett,
Kohlenhydrate und Eiweiß sollen appweit in der reihenfolge stehen"), which
replaces board 4A's order E, K, F.
Given: every line is answered, none with "Kaufen".
Then: a card reads "Alles bereit"; below it one line with the kcal and
"F", "KH", "E" with their grams per portion, in this order ("598 kcal F 25
g KH 62 g E 34 g"), the numbers in the fixed macro colours; below it "pro Portion · 4
Portionen" ("pro Portion · 1 Portion" for one); then the button "Kochen".
And: while a value of the portion is estimated, "≈ " stands before the kcal,
as the recipe page marks estimates (board 1).
And: "Kochen" leads on to package 2's pages; where exactly is package 2's.
The switch "Mit Anleitung" stays where it is today until package 2 moves it
(source for both: proposal 2026-12-23, user may object).
And: with a line answered "Kaufen", the page behaves as today (P30).

### P7 – Rows on "Alles bereit" have a second line and an arrow
Source: board 4A; user 2026-12-23 ("a": the rows have only an arrow, the
actions come after a tap; against the recommendation B); session proposal
2026-12-23 ("Im Rezept 500 g" on every changed row, "statt Spitzkohl", the
Vorrat in the recipe's unit); board 2 "Bearbeiten" ("statt 500 g
Rinderhack") for a swapped line with another amount, applied here as
proposal 2026-12-23 (criteria).
Each row shows the picture (see *picture*), the amount in bold before the name, a second
line in muted text, and an arrow at the right; no state word at the right.
| Line and what happened                                    | Row                 | Second line                               |
| --------------------------------------------------------- | ------------------- | ----------------------------------------- |
| 500 g Rinderhack, picked, amount changed to 400 g         | "400 g Rinderhack"  | "Im Rezept 500 g, geändert auf 400 g"     |
| 800 g Spitzkohl, swapped to Chinakohl                     | "800 g Chinakohl"   | "statt Spitzkohl"                         |
| 800 g Spitzkohl, swapped to Chinakohl, changed to 600 g   | "600 g Chinakohl"   | "statt 800 g Spitzkohl"                   |
| 200 g Möhren, picked "Möhren"                             | "200 g Möhren"      | the stock as P10, e.g. "von 1.000 g"      |
| 1 Zwiebel, picked "Zwiebel"                               | "1 Zwiebel"         | as P10, e.g. "etwa 100 g von 1.000 g"     |
| 2 TL Paprikapulver, "Nicht wiegen"                        | "2 TL Paprikapulver" | "nicht gewogen" (P43; was "zählt nicht mit") |
| 1 TL Kümmel, "Weglassen"                                  | "1 TL Kümmel", struck through and muted | "weggelassen"         |
A changed amount names the recipe's amount and wins over the stock line.
Changed 2026-12-28 (#1021, Zutatenansicht 2026-12-28; P49): the row is the
shared row of core widgets ZR1, so the amount stands at the right of line
1, not in bold before the name ("Rinderhack" … "400 g" for the column
"Row" "400 g Rinderhack"); the second line stands under the macros; the
arrow and the taps stay.
Phone only: whether the tap on a row is found (user 2026-12-23: watch it at
the phone test; on 2026-12-05 it was not found).
Must not: an "Austauschen" or "Doch nehmen" button on a row (board 4B).

### P8 – A tap on a row opens a sheet with the actions for that line
Source: board 4T (a picked line with a changed amount); user 2026-12-23
("a"); session proposal 2026-12-23 ("Auswahl zurücknehmen" makes the line
open again); proposal 2026-12-23 (criteria) for the other states, which no
board draws.
When: on "Alles bereit" I tap the row "400 g Rinderhack" (P7).
Then: a sheet opens with the line's picture (see *picture*), "400 g Rinderhack" and the
row's second line ("Im Rezept 500 g, geändert auf 400 g"), and the actions,
each with its line below:
| Action               | Line below it                       |
| -------------------- | ----------------------------------- |
| Menge ändern         | "Zurück auf 500 g geht auch hier", only when the amount was changed; else none |
| Austauschen          | "Etwas anderes nehmen"              |
| Auswahl zurücknehmen | "Die Zutat ist wieder offen"        |
| Kaufen               | "Kommt auf die Einkaufsliste"       |
| Nicht wiegen         | "Kommt rein, wir schätzen die Menge" (P43; was "Kommt rein, zählt nicht mit") |
| Weglassen            | "Kommt nicht rein"                  |
Which actions show, by the state of the line ("–": not shown):
| Line                          | Menge ändern | Austauschen | Auswahl zurücknehmen | Kaufen | Nicht wiegen | Weglassen |
| ----------------------------- | ------------ | ----------- | -------------------- | ------ | ------------ | --------- |
| picked ("Hab ich")            | yes          | yes         | yes                  | yes    | yes          | yes       |
| swapped                       | yes          | yes         | yes                  | yes    | yes          | yes       |
| "Kaufen"                      | yes          | yes         | yes                  | –      | yes          | yes       |
| "Nicht wiegen"                | yes          | yes         | yes                  | yes    | –            | yes       |
| "weggelassen"                 | –            | yes         | yes                  | yes    | yes          | –         |
Each action does what P2, P9, P11 and P12 say. "Kaufen", "Nicht wiegen" and
"Weglassen" on a picked or swapped line release what it held.
The same sheet opens for an answered row on "Vorbereiten" (P4).
Closing the sheet changes nothing.

### P9 – "Menge ändern", and back to the recipe's amount
Source: walkthrough F6 ("ich weiß nicht mehr wie viel das originale rezept
verlangt hat", idea "im rezept XXX g; geändert auf YYY g"), F5; board 4A,
4T; A9 (2026-11-08, the user saw the stepper: "Gilt für dieses Kochen. Das
Rezept bleibt, wie es ist."); proposal 2026-12-23 (criteria) for other
portions and a said amount, as K10 counts "statt 4 EL".
"Menge ändern" opens "Menge für dieses Kochen" as today, with the recipe's
amount at the portions cooked as one of its choices (its text as today,
"Rezept · 500 g"; proposal 2026-12-23 (criteria), following the build).
| Recipe (4 portions) | Cooked for | Amount in this cooking            | Second line on "Alles bereit"            |
| ------------------- | ---------- | --------------------------------- | ---------------------------------------- |
| 500 g Rinderhack    | 4          | 400 g ("Menge ändern")            | "Im Rezept 500 g, geändert auf 400 g"    |
| 500 g Rinderhack    | 4          | 400 g, then "Rezept · 500 g"      | the stock line (P10); no "Im Rezept"     |
| 500 g Rinderhack    | 6          | 750 g (the portions only)         | the stock line; no "Im Rezept"           |
| 500 g Rinderhack    | 6          | 700 g ("Menge ändern")            | "Im Rezept 750 g, geändert auf 700 g"    |
| 2 EL Mayonnaise     | 4          | 3 EL, said in a step (K13)        | "Im Rezept 2 EL, geändert auf 3 EL"      |
And: the amount holds for this cooking only.

### P10 – The stock stands in the unit of the recipe line
Source: board 4A ("von 1.000 g", "etwa 100 g von 1.000 g", "10 g Öl" with
"von 670 g"); session proposal 2026-12-23 (the Vorrat in the recipe's unit;
"frei" without what other cookings hold); A20; K10 and GF14 (1 ml counts as
1 g in the Kochmodus); walkthrough 2026-12-16 own observation ("1 Zwiebel" /
"1.000 g da", "10 g Öl" / "732 ml da"); proposal 2026-12-23 (criteria) for
the rows no board shows.
The second line names the free amount of the picked food (with what this
line holds of it), in the unit of the line. When the line counts pieces and
the food is kept by weight, it names the weight of one piece with "etwa".
| Line               | Picked Vorrat food, free                          | Second line                 |
| ------------------ | ------------------------------------------------- | --------------------------- |
| 200 g Möhren       | Möhren, 1.000 g                                   | "von 1.000 g"               |
| 10 g Öl            | Öl, 670 g                                         | "von 670 g"                 |
| 10 g Öl            | Öl, 732 ml                                        | "von 732 g"                 |
| 40 ml Sojasoße     | Sojasoße, 188 g                                   | "von 188 ml"                |
| 1 Zwiebel          | Zwiebel, 1.000 g; one Zwiebel weighs 100 g as the Kochmodus counts it (K12, K17) | "etwa 100 g von 1.000 g" |
| 2 Zwiebel          | the same                                          | "etwa 200 g von 1.000 g"    |
| 1 Zwiebel          | Zwiebeln, 5 Stück                                 | "von 5 Stück"               |
| 1 Zwiebel          | Zwiebel, 1.000 g; no weight of one known ("Gewicht fehlt", K17) | "von 1.000 g"  |
| 200 g Möhren       | Möhren, 6 Stück                                   | "von 6 Stück"               |
| 2 TL Paprikapulver | Paprikapulver, 50 g; the recipe gives 1 TL = 3 g   | "etwa 6 g von 50 g"         |
Must not: "1.000 g da" under "1 Zwiebel"; "732 ml" under "10 g Öl".

### P11 – "Austauschen" gives the line the pick's name, for this cooking only
Source: walkthrough F7 ("ich habe aber chinakohl im vorrat und will es
stattdessen nehmen"); user 2026-12-23 (after "Austauschen" the line is named
after the pick, "statt …"; decided after the mock, for this cooking only);
CONTEXT.md "Austauschen"; board 4A; K18 (asked, not guessed); proposal
2026-12-23 (criteria) for the amounts when the units differ.
Given: the line "800 g Spitzkohl".
When: I tap "Austauschen" and pick "Chinakohl", kept in g, 850 g free.
Then: the line is "800 g Chinakohl" with "statt Spitzkohl" (P4, P7); it
takes 800 g of Chinakohl and counts with its values. Wherever this cooking
names the line, it says "Chinakohl".
And: the recipe still says "800 g Spitzkohl"; a new cooking of it starts
with "Spitzkohl".
And: "Hab ich" with the pick "Chinakohl" keeps the name "Spitzkohl" and
shows no "statt".
And: the new name is the pick's name as its row in "Welches nimmst du?"
showed it.
And: the new name stands at once after the pick, before anything else is
answered, everywhere this cooking names the line (phone test 2026-12-25,
user: "außerdem hab ich bei hörnhcnenudeln auf austauschen gedrückt und
fusili genommen, da steht trotzdem hörnchennudeln"):
| Line                   | "Austauschen", pick                 | Where                                   | Shows                                                   |
| ---------------------- | ----------------------------------- | --------------------------------------- | ------------------------------------------------------- |
| 250 g Hörnchennudeln   | "Fusilli Nudeln", 500 g, kept in g  | the sheet "Wie viel nimmst du?" (K18, P44), if it opens | its head names "250 g Fusilli Nudeln", "statt Hörnchennudeln" under it; never "Hörnchennudeln" as the line |
| the same               | the same, the sheet answered | the card, while other lines are open | the card asks for the next open line; the row "250 g Fusilli Nudeln" with "statt Hörnchennudeln" (P4) |
| the same               | the same                            | the rows under "Alle Zutaten" (P4)      | "250 g Fusilli Nudeln", "statt Hörnchennudeln"          |
| the same               | the same                            | "Alles bereit" (P7) and the sheet of P8 | "250 g Fusilli Nudeln", "statt Hörnchennudeln"          |
| the same               | the same                            | the tiles of the steps and "Mise en place" | "Fusilli Nudeln" (K39)                               |
| the same               | the same, then "Austauschen" again, pick "Penne" | everywhere                   | "Penne", "statt Hörnchennudeln" (the recipe's name, never "statt Fusilli Nudeln") |
| the same               | the same, then "Auswahl zurücknehmen" (P12) | everywhere                         | "250 g Hörnchennudeln", open, no "statt"                |
Must not: the recipe's name of the line anywhere but in "statt …" after
the pick, also not for a moment until the page is opened again.
Amount of the line after "Austauschen":
| Line             | Pick                          | Afterwards                                             |
| ---------------- | ----------------------------- | ------------------------------------------------------ |
| 800 g Spitzkohl  | Chinakohl, 850 g              | "800 g Chinakohl", nothing asked                       |
| 800 g Spitzkohl  | Spitzkohl, 900 g (the same name) | "800 g Spitzkohl", no "statt Spitzkohl"             |
| 200 ml Sahne     | Schmand, 200 g                | "200 ml Schmand", counted as 200 g, nothing asked      |
| 1 Zwiebel        | Schalotten, 3 Stück           | "1 Schalotten", one piece, nothing asked               |
| 1 Zwiebel        | Schalotten, 250 g             | "Wie viel nimmst du?" opens as K18                     |
| 2 EL Sojasoße    | Würze, 188 g                  | "Wie viel nimmst du?" opens as K18                     |
| 800 g Spitzkohl  | Chinakohl, 1 Stück            | "Wie viel nimmst du?" opens as K18, with "1 Stück · alles" (P44) |
Closing "Wie viel nimmst du?" stores nothing (K18): the line stays as
before "Austauschen", with its old name or its old pick (coordinator
2026-12-25, user may object).
And: "Austauschen" on a line that already has a pick releases the old pick
and holds the new one.
And: "Anderes nehmen" on a line swapped already shows the newest food's
name with "statt <the recipe's name>", never the name of the earlier swap
(coordinator 2026-12-25, user may object).
Must not: an amount the app works out from a guessed weight of the pick;
the new name in the Original or the Fassung.

### P12 – "Auswahl zurücknehmen" makes the line open again
Source: session proposal 2026-12-23 ("Auswahl zurücknehmen" makes the
ingredient open again); board 4T ("Die Zutat ist wieder offen"); proposal
2026-12-23 (criteria) for name and amount.
When: I tap "Auswahl zurücknehmen" in the sheet of P8.
Then: the line is open again, with the recipe's name and the recipe's
amount at the portions cooked; what it held is released.
And: "Alles bereit" gives way to the card, which asks for this line, with
"Noch 1 offen".
| Line before                                   | Afterwards                     |
| --------------------------------------------- | ------------------------------ |
| "400 g Rinderhack", picked, recipe 500 g      | "500 g Rinderhack", open       |
| "800 g Chinakohl", "statt Spitzkohl"          | "800 g Spitzkohl", open        |
| "2 TL Paprikapulver", "Nicht wiegen"          | open                           |
| "1 TL Kümmel", "Weglassen"                    | open                           |
| a line answered "Kaufen"                      | open; the shopping list as today when a "Kaufen" line gets another answer |
| two picks for one line (P15)                  | open; both released            |

### P13 – "Welches nimmst du?" is a sheet in the look of the new search
Source: user 2026-12-23 (board 5 in the look of #940: "passt 5 mit der
neuen Suche … können wir es angleichen?", then board 5 accepted); user
2026-12-23 ("wollen wir es wie in der aktuelle app als ein sheet darstellen
was man runter ziehen kann?"); board 5O, 5N, 5T; walkthrough F3 ("das soll
angenehmer werden artikel aus dem vorrat/barcode/ anlegen etc.
hinzufügen"), F4 ("dieses etwas anderes suchen verbirgt erst die anderen
optionen"); session proposal 2026-12-23 ("Auswahl als Fenster": a
magnifier in place of the back arrow); #940 K11, K13, K28.
Opened by "Hab ich" and "Austauschen" (on the card and in the sheet of P8)
and by "Zweite Packung" (P15), and wherever P26 says.
Then: a sheet almost as high as the screen opens over the page, with a grip
at its top. Below the grip: "Für 240 g Reis (roh)", the line's amount and
name in this cooking. Then the search field: a magnifier at its left, the
hint "Suchen" (K74), the microphone, and the scan button "Scannen"
beside it (its states as #940 K11). Then the list (P14, P17). At the bottom,
"Mit KI schätzen" and "Selbst eintragen" side by side, placed as #940 K13
places them, except that with the keyboard open and too little room they
give way to the hits (P32; changed 2026-12-23).
And: no row has a plus (#940 K28).
And: every food row is the food row "K2" of the new search #940. Source:
for #940 the user chose K2 on 2026-12-24 ("nehmen k2"); for this sheet it
is a proposal of 2026-12-24, user may object, following the user's wish of
2026-12-23 to align the sheet with the new search (see Source above; the
user's "nehmen k2" was not about this sheet, coordinator 2026-12-24).
Description `side-session-notes/…/suche-940/zeile-k2.md` with the picture
`bilder/Kcal-am-Bild.png`; its look and measures are #940's and are not
repeated here:
- at the left the picture, and directly under it the light bar with the
  kcal ("58 kcal"); changed 2026-12-28 (P46): the comparison bar with the
  kcal and its reference ("58 kcal" over "je 100 g");
- at the right, on the first line, the name, and at its right end the text
  of this sheet: "560 g da" (accent colour), "nur 180 g da" (warning
  colour), "typische Werte" or "für Risotto verplant" (grey) (P14, P17);
- on the second line "F", "KH", "E" with their values in fixed columns, in
  this order, each letter at its number;
- no plus (#940 K28); at the right end of the second line the pack size
  only for a brand hit ("500 g"), otherwise nothing (proposal 2026-12-24,
  user may object; zeile-k2.md "Unten rechts dort").
Changed 2026-12-24: before, the kcal stood with the macros in one line, as
#940 K17 drew it then.
Checked 2026-12-25 against the built search (#940 K19, K50, K85, K87):
- a Vorrat food lacking a value shows "Nährwerte fehlen" in line 2 and its
  known kcal in the bar (#940 K19); in this sheet it still shows its free
  amount at the top right (unlike #940 K50, where such a row shows no
  stock text), and a tap on the row picks it; the pencil of #940 K19 opens
  the food to fill in its values (proposal 2026-12-25, user may object);
- above text size 1.3 the name stands above the picture over the whole
  width, as #940 K87 says;
- this sheet is not the recipe search view of #940 K85 and K50 (K9,
  K44), whose rows keep their old look; this sheet shows the row "K2"
  (coordinator 2026-12-25);
- the field has the magnifier and no back arrow, unlike the top bar of the
  search; the sheet closes by pulling it down or by back (P21; coordinator
  2026-12-25).
The order kcal, F, KH, E. Source: User 2026-12-11, #350 ("auf
deutschen prudkten wird kcal, fett kohlenhydrate und dann eiweiß
angegeben"); fixed columns: User 2026-12-23, phone test #940; user
2026-12-23, search session #940 ("Fett, Kohlenhydrate und Eiweiß sollen
appweit in der reihenfolge stehen"). Board 5's order E, K, F does not hold.
Note: the hint "Suchen" (K74; coordinator 2026-12-25, user may object;
before it was board 5's "Welches nimmst du?", too long for the field on a
phone) replaces, for this sheet, the hint "Lebensmittel suchen" of #940 K9
(S56, a proposal there).
Must not: "Etwas anderes suchen"; a separate search page that hides the
Vorrat; a button "Egal, irgendeins"; a back arrow in the field.

### P14 – Before typing: "Passt vielleicht", the plain food, "Alles im Vorrat"
Source: board 5O, 5N; user 2026-12-23 (board 5 accepted; the card with the
plain food takes the place of "Egal, irgendeins"); GF12, GF14 (raw first,
the readings of a line); A20 and spec 2026-10-31 §2.4 ("verplant" is
household-wide; it comes only from running or paused cookings, user
2026-11-04); CONTEXT.md "Plan" (takes no stock); session proposal 2026-12-23
("frei"); #940 K16 for the ways a food comes into the Vorrat; proposal
2026-12-23 (criteria) for the rows no source names.
When: the sheet opens and the field is empty.
Then, from the top:
1. the heading "Passt vielleicht" with "je 100 g/ml" at its right, and the
   Vorrat foods that fit the line, only when at least one fits.
   (Changed 2026-12-28, P46: no "je 100 g/ml" at the heading; each row's
   bar says "je 100 g" or "je 100 ml".) Which foods
   fit: by name, as the table below says, and not cooked food (P22); no word list decides
   it.
2. one framed card with the plain food of the line (the first reading of
   GF14 the server knows, raw unless the line says otherwise), its kcal and
   macros per 100 g or ml, and "typische Werte" where a Vorrat row has its
   stock (at the top right of the row "K2", P13). When the server knows no
   plain food for the line, or fails, or has not answered yet, there is no card and no error; the card comes in
   when the answer does.
3. the heading "Alles im Vorrat" with the sorting (P16) at its right, and
   every other Vorrat food that has something left. A food under "Passt
   vielleicht" does not stand here again.
Under "Passt vielleicht" the foods with enough free for the line stand
before those with too little (Langkornreis "560 g da" before Basmatireis
"nur 180 g da"; coordinator 2026-12-25, user may object).
A food stands under "Passt vielleicht" only when its name resembles the
food of the line, never because of a word for how much, which measure, or
how it is cut or prepared; when nothing resembles it, the part "Passt
vielleicht" is missing. No word list. Source: phone test "Kochen und
Fertig" 2026-12-25 (for Lauch it listed Band-Nudeln, Tilsiter, Milch twice
and passierte Tomaten); coordinator 2026-12-25, user may object.
| Line                                 | Vorrat                                                          | Passt vielleicht            |
| ------------------------------------ | --------------------------------------------------------------- | --------------------------- |
| 1 Stange Lauch, in Ringe geschnitten | Band-Nudeln, Tilsiter, Milch, Milch, passierte Tomaten          | missing, no heading         |
| the same                             | Lauch, Band-Nudeln, Milch                                       | Lauch only                  |
| 400 g passierte Tomaten              | passierte Tomaten, Milch                                        | passierte Tomaten only      |
And: a Vorrat food also stands there when every word of the food in its
own name (its name's food, read as the food of a line is read, so
"Bio-Zitronen" is "Zitronen") is a word of the line, singular and plural alike; it comes after
the foods that fit the line's food. Its brand counts only when the line's
food is one or two words. Source: coordinator 2026-12-25, user may object.
| Line                                | Vorrat                                  | Passt vielleicht    |
| ----------------------------------- | --------------------------------------- | ------------------- |
| Saft einer Zitrone                  | Zitronen, Milch                         | Zitronen            |
| Abrieb einer Zitrone                | Bio-Zitronen, Milch 1 l                 | Bio-Zitronen        |
| Butter für die Form                 | Butter, Backform                        | Butter              |
| 1 Lauch in feinen Streifen          | Lauch, Putenstreifen, Speck Streifen    | Lauch               |
| 200 g Philadelphia                  | Frischkäse (brand Philadelphia), Milch  | Frischkäse          |
| 1 stange lauch in ringe geschnitten | Lauch, Tilsiter (brand Ringe)           | Lauch               |
| 200 g (only an amount)              | Tilsiter 200 g                          | missing, no heading |
Known limits, accepted (only a suggestion; every food stays under "Alles
im Vorrat"): "Unbehandelte Zitronen" for "Saft einer Zitrone", and a food
named only after a comma or in brackets, are not suggested.
| Board | Line              | Passt vielleicht           | Card                          | Alles im Vorrat starts with |
| ----- | ----------------- | -------------------------- | ----------------------------- | --------------------------- |
| 5O    | 240 g Reis (roh)  | Langkornreis, Basmatireis  | "Reis, roh", "typische Werte" | "Reis von gestern, gekocht" |
| 5N    | 800 g Spitzkohl   | none, no heading           | "Spitzkohl", "typische Werte" | "Reis von gestern, gekocht" |
Each Vorrat row shows its free amount at the top right, at the end of its
name (row "K2", P13; changed 2026-12-24):
| Vorrat food            | Held by other cookings                       | Line needs | Text at the right                   |
| ---------------------- | -------------------------------------------- | ---------- | ----------------------------------- |
| Langkornreis, 800 g    | "Risotto", running, 240 g                    | 240 g      | "560 g da", accent colour            |
| Basmatireis, 180 g     | none                                         | 240 g      | "nur 180 g da", warning colour       |
| Langkornreis, 800 g    | "Risotto", paused, 240 g                     | 240 g      | "560 g da"                           |
| Langkornreis, 800 g    | "Risotto" of another household member, on another phone, 240 g | 240 g | "560 g da"       |
| Langkornreis, 800 g    | "Risotto", finished or discarded             | 240 g      | "800 g da"                           |
| Langkornreis, 800 g    | a Plan for tomorrow, 300 g                   | 240 g      | "800 g da"                           |
| Langkornreis, 800 g    | another line of this cooking, 100 g          | 240 g      | "700 g da"                           |
| Langkornreis, 800 g    | this line itself, 240 g (opened by "Austauschen" on it) | 240 g | "800 g da"                    |
| Reis, 300 g            | "Risotto", 300 g                             | 240 g      | "für Risotto verplant", grey (today's text; proposal 2026-12-23 (criteria), following the build) |
Which Vorrat foods the list holds, by how they came into the Vorrat (rows as
#940 K16; listed when something is left):
| How the food came into the Vorrat                                  | Listed |
| ------------------------------------------------------------------ | ------ |
| a receipt scan                                                     | yes    |
| "In den Vorrat" from the search, or a barcode scan into the Vorrat | yes    |
| "Selbst eintragen" into the Vorrat                                 | yes    |
| the rest after eating from a new pack, rest kept                   | yes    |
| added by another member of my household                            | yes    |
| a new pack picked for an earlier cooking, with a rest left         | yes    |
| a plain food put into the Vorrat ("Reis, gekocht")                 | yes (as cooked, P22) |
| "Mit KI schätzen" or a plain food for a recipe line, used up by that cooking | no |
| the same, while that cooking still runs: for this cooking's other lines, and for another running or paused cooking | no; never on top, never "verplant" |
| the same, the line's own current food, when "Austauschen" or "Menge ändern" opens the sheet on that line | no; the line keeps it until I pick another (P11) |
| an estimated food I made real stock (P19's table: "Ändern" at home, or in the Vorrat) | yes |
And: these rows hold under "Passt vielleicht", under "Alles im Vorrat" and
for the hits of a word typed in the field. Source: phone test 2026-12-25
(estimated foods of running cookings stood on top as "verplant"); the
line's own food and typed hits: coordinator 2026-12-25, user may object.
| bought on the shopping list and put into the Vorrat               | yes    |
| eaten up, sorted out ("aussortiert") or deleted                    | no     |
| a meal cooked in the Kochmodus ("Gulasch")                         | no; a cooked meal is no pack (as #940 K16) |

### P15 – Too little free: take less, buy the rest, or a second food
Source: spec 2026-10-31 §2.1 "Menge passt nicht" (user 2026-10-31: "Rest
zuweisen", "150 g einkaufen" or "Nur 250 g nehmen"; one of them must be
chosen); walkthrough F5 ("‚nur 400g nehmen' klingt schon mal gut"); A5 (a
Vorrat food only once per line); board 5O ("nur 180 g da"); P9; proposal
2026-12-23 (criteria) for the second sheet and the row.
Given: the line "240 g Reis (roh)"; I pick "Basmatireis" with 180 g free.
Then: the card says what is missing and offers the three choices of the
spec, with today's texts: "Nur 180 g nehmen", "60 g kaufen", "Zweite
Packung" (the spec named the last one "Rest zuweisen"; today's text stays,
proposal 2026-12-23 (criteria)).
| I tap            | Afterwards                                                               |
| ---------------- | ------------------------------------------------------------------------ |
| Nur 180 g nehmen | the line is 180 g; on "Alles bereit" "Im Rezept 240 g, geändert auf 180 g"; 180 g held |
| 60 g kaufen      | the line stays 240 g; 180 g held; 60 g on the shopping list as today      |
| Zweite Packung   | "Welches nimmst du?" opens again with "Für 60 g Reis (roh)", without Basmatireis; I pick "Langkornreis" (560 g free): the line takes 180 g Basmatireis and 60 g Langkornreis, both held |
And: a line with two picks keeps its name ("Hab ich") and reads "von 740
g" on "Alles bereit" (P10, the free amounts together).
And: the line is not answered until one of the three is chosen (P3 counts
it open).
And: a "nicht gewogen" line is excepted: it asks nothing (P28; proposal
2026-12-26, user may object).

### P16 – "Alles im Vorrat" can be sorted
Source: walkthrough F3 ("die vorrat liste bei ‚Welches nimmst du?' soll man
sortieren können … eventuell sowas wie ‚zu letzt hinzugefügt'"); board 5O,
5N (the control "Neu dazu"); caller 2026-12-23 (the choices "Neu dazu" and
"A–Z"; no best-before date, so no such sorting); proposal 2026-12-23
(criteria) for remembering and for ties.
The control at the right of "Alles im Vorrat" offers:
| Choice   | Order of "Alles im Vorrat"                                             |
| -------- | ---------------------------------------------------------------------- |
| Neu dazu | the food that came into the Vorrat last first; several packs of one food by the newest |
| A–Z      | by the name the row shows, as the Vorrat page sorts A–Z                |
"Came into the Vorrat" is the moment the food was put into the Vorrat,
however it came; foods that came at the same moment stand A–Z:
| How the foods came                                              | Order under "Neu dazu"                         |
| --------------------------------------------------------------- | ---------------------------------------------- |
| Möhren on Monday, then Chinakohl on Tuesday                     | Chinakohl, Möhren                              |
| one receipt with Zwiebel, Möhren, Apfel, all at once            | Apfel, Möhren, Zwiebel                         |
| a receipt from last week, scanned today, after Möhren yesterday | the receipt's foods first (put in today, not by the receipt's date) |
| bought on the shopping list today, Möhren yesterday             | the bought food first                          |
| Möhren from Monday, a second pack of Möhren added today         | Möhren as added today                          |
| the rest of a pack kept after eating today, Möhren yesterday    | as when that pack came in, not today           |
| added by another member of my household today                   | as when it was added                           |
The first time, "Neu dazu" is chosen. My choice stays on this device for
every later opening, also in later cookings, apart from the sorting of the
Vorrat page.
The sorting changes only "Alles im Vorrat", not "Passt vielleicht" and not
the hits while typing.
Must not: "Läuft bald ab" or any sorting by date of expiry.

### P17 – While typing: my Vorrat, the plain foods, then brands
Source: board 5T; user 2026-12-23 (board 5 in the look of #940); session
notes 2026-12-23 ("Beim Tippen: Vorrat, allgemein, ‚Bestimmte Marke'
(Reihenfolge aus #940)"); #940 K14, K15, K17, K20, K44; GF12 (raw first);
P14 (free amount).
When: I type "chinak".
Then: first my Vorrat foods that contain the typed words (#940 K15), each
with its free amount (P14, "850 g da"); then, in one framed card, up to
three plain foods with "typische Werte", raw first (#940 K14, GF12); then
the heading "Bestimmte Marke" with "je 100 g/ml" and the brand hits (#940
K17, K20). Every row is the row "K2" of P13: the free amount or "typische
Werte" at the top right; a brand hit's pack size at the bottom right, the
other rows nothing there (changed 2026-12-24).
Changed 2026-12-28 (P46): "Bestimmte Marke" stands without "je 100 g/ml";
each row's comparison bar says its reference.
And: the "x" empties the field and the list of P14 shows again.
| I tap              | Afterwards                                       |
| ------------------ | ------------------------------------------------ |
| a Vorrat food      | it is the pick (P2, P11, K18, P15)               |
| a plain food       | P18                                              |
| a brand hit        | as the recipe search does with a product today   |

### P18 – A tap on the plain food fills the line with what it needs
Source: user 2026-12-23 (the card takes the place of "Egal, irgendeins":
the cook sees "Reis, roh" before the tap); #940 K44 (what a tap on a plain
food does, amounts as GF14, the cook asked when the weight of one piece is
unknown); GF16 (card text).
| Line              | Opened by   | I tap        | Afterwards                                                         |
| ----------------- | ----------- | ------------ | ------------------------------------------------------------------ |
| 240 g Reis (roh)  | Hab ich     | "Reis, roh"  | 240 g Reis, roh; the line keeps "Reis (roh)"; card "240 g eingetragen. Wir nehmen alles." |
| 800 g Spitzkohl   | Austauschen | "Chinakohl"  | 800 g Chinakohl; the line reads "800 g Chinakohl", "statt Spitzkohl" |
| 2 Scheiben Baguette, no weight of one known | Hab ich | "Baguette" | the page that asks how much opens (#940 K44)    |
And: the food goes into the Vorrat as a new food and this cooking uses it
up (#940 K44, S45); no AI is asked.
Must not: the app taking the plain food for the line by itself.

### P19 – "Mit KI schätzen" from "Hab ich" does what "Egal, irgendeins" did
Source: user 2026-12-23 ("‚mit ki schätzen' auf aus ‚hab ich' heraus macht
das gleiche wie das jetzige ‚Egal, irgendeins' ok?", answered yes: one tap
fills the line at once with exactly what it needs, no further page; GF14
and GF15 hold; the button "Egal, irgendeins" goes); GF16; proposal
2026-12-23 (criteria) for the texts inside the sheet and for typed text.
Given: the sheet was opened by "Hab ich" for "240 g Reis".
When: I tap "Mit KI schätzen".
Then: the line gets its food as GF14 says (the plain food first, else the
AI estimate, GF15), with exactly what it needs, at once and without another
page; the sheet closes; the card reads as GF16 says.
And: while it works, "Wir suchen typische Werte …" stands in the sheet
above the two buttons (GF16).
And: when it fails, "Die Schätzung hat nicht geklappt. Bitte versuche es
erneut." stands there (GF15); the sheet stays open and the line unchanged.
And: a word typed in the field plays no part; the line is what counts.
From "Austauschen" (source: proposal 2026-12-23, user may object; told to
the user on 2026-12-23, no objection so far; the app does not know what
comes in instead):
| Sheet opened by "Austauschen" for "800 g Spitzkohl" | I tap "Mit KI schätzen" | Afterwards |
| --------------------------------------------------- | ----------------------- | ---------- |
| "Chinakohl" typed in the field                      | at once                 | "Chinakohl" is estimated as GF14 and GF15 say, for 800 g; the line reads "800 g Chinakohl", "statt Spitzkohl"; no further page |
| nothing typed                                       | at once                 | the page "Mit KI schätzen" opens, as in the search (#940 K13); what I confirm there is the pick, named as confirmed, with "statt Spitzkohl" |
| nothing typed; I leave that page without confirming | –                       | the sheet as before; the line unchanged |
Errors and the text while it works stand in the sheet, as above.
Lines in spoons and pieces: the line takes the whole estimated food at
once; "Wie viel nimmst du?" (K18) never opens after a one-tap "Mit KI
schätzen". Source: phone test 2026-12-25 ("2 EL Butter" → "Margarine" put
in 30 g, then asked "Wie viel nimmst du? 30 g Margarine da"); P19 "at
once, without another page".
| Line              | Opened by, typed       | I tap "Mit KI schätzen" | Afterwards |
| ----------------- | ---------------------- | ----------------------- | ---------- |
| 2 EL Butter       | "Austauschen", "Margarine" | at once             | "2 EL Margarine", "statt Butter", the whole estimated food (e.g. 30 g); no "Wie viel nimmst du?" |
| 2 EL Butter       | "Hab ich", nothing     | at once                 | "2 EL Butter", the whole estimated food; no "Wie viel nimmst du?" |
| 3 Zehen Knoblauch | "Austauschen", "Schalotte" | at once             | "3 Zehen Schalotte", "statt Knoblauch", the whole estimated food; no "Wie viel nimmst du?" |
| 3 Zehen Knoblauch | "Hab ich", nothing     | at once                 | "3 Zehen Knoblauch", the whole estimated food; no "Wie viel nimmst du?" |
The same holds for "Nicht wiegen" (P43).
And: a food made by "Mit KI schätzen" for this cooking follows the
portions and "Menge ändern", also beyond its own amount, and never opens
its line for too little stock. Source: review 2026-12-26, follows from
P43, P19.
What stays in the Vorrat (coordinator 2026-12-25, user may object; the
existing mark that a food was never stocked, no new field):
| The food came from                                                     | Afterwards (finished or discarded)                    |
| ---------------------------------------------------------------------- | ----------------------------------------------------- |
| "Nicht wiegen", or a one-tap "Mit KI schätzen" (from "Hab ich", or from "Austauschen" with a typed word) | used up by this cooking whatever was taken; after "Menge ändern" to half or a weight of 2 g nothing of it stays |
| the page "Mit KI schätzen" confirmed, a scan, entered by hand, a pick from the search | real stock: the line takes what it needs, the rest stays (6 g of a 100 g jar: 94 g stay) |
| an estimated food whose amount I change with "Ändern" on its card at home, or in the Vorrat | real stock from then on                              |

### P20 – "Scannen" and "Selbst eintragen"
Source: board 5O, 5N, 5T; walkthrough F3; session proposal 2026-12-23
(search, scan and own entry always visible); #940 K11, K13; proposal
2026-12-23 (criteria) for the results.
| I tap            | and then                                                  | Afterwards                                           |
| ---------------- | --------------------------------------------------------- | ---------------------------------------------------- |
| Scannen          | scan a barcode of a food in my Vorrat with something free | that food is the pick                                |
| Scannen          | scan a barcode of a product not in my Vorrat              | as the recipe search does with a scanned product today |
| Scannen          | cancel                                                    | the sheet as before                                  |
| Selbst eintragen | save a new food                                           | that food is the pick, as a food created for a line today |
| Selbst eintragen | leave without saving                                      | the sheet as before                                  |
Phone only: the scan needs the camera.

### P21 – Pulling down changes nothing; errors stay in the sheet
Source: user 2026-12-23 (a sheet one can pull down); session proposal
2026-12-23 ("Auswahl als Fenster": pulling closes only when the list is at
its top; with the keyboard open the sheet goes to the top; errors in the
sheet, not as a snackbar; closing without a pick changes nothing).
| I                                          | Afterwards                                        |
| ------------------------------------------ | ------------------------------------------------- |
| pull down, the list at its top             | the sheet closes; the line and the card unchanged |
| pull down, the list scrolled               | the list scrolls up; the sheet stays              |
| press the phone's back                     | as pulling down at the top                        |
| tap the field                              | the keyboard opens; the sheet goes up to the top of the screen; the hits stay visible as P32 says |
| a food cannot be put into the Vorrat       | "Wir konnten das Lebensmittel nicht in den Vorrat legen." in the sheet |
| the search fails while I type              | the error of #940 K3, in the sheet                |
Must not: a snackbar for an error of this sheet.
Phone only: how pulling feels.

### P22 – Cooked food is never suggested for a raw line
Source: session proposal 2026-12-23 ("Gekochtes steht als ‚gekocht' da und
nie unter ‚Passt vielleicht', wenn das Rezept roh meint (braucht #967)");
GF14 (a recipe line means the raw form unless it says cooked; user
2026-12-22); phone test #1093 (cooked rice counted for "240 g Reis"); the
user's hard rule: no word lists.
The app knows a food is cooked only from its data: a plain food whose form
the server gives as cooked, or a Vorrat food that came from such a plain
food. It reads no word of a name for it. Any other food counts as today.
| Line                  | Vorrat food                                         | Under "Passt vielleicht" | Under "Alles im Vorrat" |
| --------------------- | --------------------------------------------------- | ------------------------ | ----------------------- |
| 240 g Reis (roh)      | "Reis, gekocht", from the plain food, 300 g         | no                       | yes                     |
| 240 g Reis            | the same                                            | no                       | yes                     |
| 240 g gekochter Reis  | the same                                            | as today's fit decides   | if not above            |
| 240 g Reis            | "Langkornreis", a brand, its form unknown           | as today's fit decides   | if not above            |
And: the card of P14 for a raw line shows the raw form ("Reis, roh"),
never the cooked one.
Open (coordinator 2026-12-25, user may object): the app stores no form
(cooked or raw) for a Vorrat food, so the rows about Vorrat foods above
wait for such a field, its own later work, not this package. What holds
now: the card of P14 shows the raw form; a cooked Vorrat food is offered
as today's fit decides, and the cook picks.
Must not: a cooked food under "Passt vielleicht" or on the card for a raw
line; a list of words such as "gekocht".

### P23 – A Vorrat food changes while the sheet is open
Source: A20 and spec 2026-10-31 §2.4 (holds come from every cooking of the
household); proposal 2026-12-23 (criteria).
| While the sheet is open, elsewhere in the household     | The sheet                                  |
| ------------------------------------------------------- | ------------------------------------------ |
| Langkornreis is eaten up                                | its row goes                               |
| Langkornreis is deleted or sorted out                   | its row goes                               |
| another cooking holds 300 g more of Langkornreis        | its free amount follows ("260 g da", or "nur … da") |
| I tap Langkornreis just as it is gone                   | "Diesen Artikel gibt es nicht mehr im Vorrat." in the sheet; nothing changes; the sheet stays open |
And: a pick that is eaten up elsewhere after I picked it shows "nur … da"
at the end of cooking, as today (spec 2026-10-31 §2.4).

### P24 – The line or the cooking changes on another device
Source: R1 (a change of an ended cooking is refused); proposal 2026-12-23
(criteria), with the app's text for a cooking that is gone, as today.
| On the other device                                | Here                                          | Afterwards                                  |
| -------------------------------------------------- | --------------------------------------------- | ------------------------------------------- |
| the line is answered "Weglassen"                   | then I pick Langkornreis for it               | the later answer holds, on both devices     |
| the line is answered while this card asks for it   | nothing                                       | the card moves on to the next open line     |
| the line is removed                                | the sheet for it is open                      | "Diese Zutat gibt es in diesem Kochen nicht mehr." in the sheet; nothing is saved |
| "Auswahl zurücknehmen" on a line                   | "Alles bereit" is open                        | the page shows the card for that line, "Noch 1 offen" |
| the cooking is finished or discarded               | any                                           | "Dieses Kochen gibt es nicht mehr." with "Zum Kochbuch", as today |
Phone only: two devices.

### P25 – Offline
Source: section "Jedes Kochen ist ein eigener Kochvorgang" (a change made
offline waits on the device); #940 K3, GF13, GF15; proposal 2026-12-23
(criteria).
| Offline, I                                                     | Afterwards                                                    |
| -------------------------------------------------------------- | ------------------------------------------------------------- |
| pick a Vorrat food, or tap any answer of P2 or action of P8    | it holds here at once; the change waits and is sent once online |
| tap "Zutat hinzufügen" and add a line                          | as online; the change waits                                   |
| open "Welches nimmst du?"                                      | "Passt vielleicht" and "Alles im Vorrat" as online; no card with the plain food |
| type a word                                                    | my Vorrat foods that fit, and the offline text of #940 K3      |
| tap "Mit KI schätzen"                                          | "Die Schätzung hat nicht geklappt. Bitte versuche es erneut." in the sheet (GF15) |

### P26 – Free cooking and every other way to "Welches nimmst du?"
Source: proposal 2026-12-23, user may object (coordinator 2026-12-23: one
card and one sheet in the whole Kochmodus).
Free cooking ("Frei kochen") and every other place in the Kochmodus that
asks for a food for a line get the same card (P1, P2) and the same sheet
(P13 to P25). If package 2 opens the sheet from a cooking step, P13 to P25
hold there too.
Without a recipe:
| Line in free cooking ("400 g Hack", said)  | I do                                 | Afterwards                          |
| ------------------------------------------ | ------------------------------------ | ----------------------------------- |
| "Menge ändern" to 300 g                    | –                                    | "300 g Hack"; no "Im Rezept …"      |
| "Austauschen", pick "Rinderhack"           | –                                    | "400 g Rinderhack"; no "statt …"    |
| "Auswahl zurücknehmen"                     | –                                    | open, as the line was said          |
| the pencil of the open line                | –                                    | "Was hast du da?" opens first, as in a recipe (coordinator 2026-12-25, user may object) |

### P27 (Look) – Text size 2.0
Source: Look rules (`architecture/widgets-and-ui.md`: large text, light and
dark); K20 (user 2026-12-17: a number and its unit never split); K19;
#940 K38, K47 for the rows of the sheet; proposal 2026-12-23 (criteria).
At text size 1.3 and 2.0, on a phone 360 dp wide, in light and dark:
- the five answers of the card show their words whole; "Nicht wiegen" and
  "Austauschen" never break inside a word; the buttons may stand one per
  row;
- every second line of P4 and P7 wraps between words, and its amounts keep
  number and unit together: "Im Rezept 500 g, geändert auf 400 g", "etwa 100
  g von 1.000 g", "statt 800 g Spitzkohl", "Noch 3 offen", "Für 240 g Reis
  (roh)", "nur 180 g da";
- the sheet of P8 scrolls when it is higher than the screen; nothing is cut;
- the rows of "Welches nimmst du?" follow #940 K38 and K47 and, for the
  row "K2" (P13), what #940 decides for large text; the text at the top
  right ("nur 180 g da") may move under the name and is never cut
  (zeile-k2.md, 2026-12-24).
Phone only: whether it still reads well.

### P28 – A "Nicht wiegen" line that is later weighed or picked counts again
Source: agreement 2026-12-23 (package 2 shows "Nicht wiegen" also in
"Wiegen"; the weight goes; weighed or picked later, the line counts
again); user 2026-12-23 ("Ja, zählt nicht"); user 2026-12-26 ("abziehen":
a pick stays).
| Line before                              | I do                                         | Afterwards                                               |
| ---------------------------------------- | -------------------------------------------- | -------------------------------------------------------- |
| "2 TL Paprikapulver", picked (my 100 g jar), 6 g held | "Nicht wiegen" (P8)             | "nicht gewogen · ≈ 6 g"; the line keeps my jar and takes 6 g from it; 94 g stay after cooking; the nutrition is that of my jar, "≈" |
| "2 TL Paprikapulver", picked, weighed 5 g | "Nicht wiegen"                              | "nicht gewogen · ≈ 6 g"; the weight goes, the pick stays, the line takes what it needs (6 g) |
| "2 TL Paprikapulver", weighed 5 g, no pick | "Nicht wiegen"                             | "nicht gewogen"; the weight goes; the estimate counts (P43) |
| "1 Handvoll Nüsse", picked, "Gewicht fehlt" | "Nicht wiegen"                            | the pick goes; an estimate counts (P43) |
| "2 TL Paprikapulver", picked, "Nicht wiegen" | "Menge ändern" to 4 TL, or double the portions | "nicht gewogen · ≈ 12 g"; takes 12 g from my jar |
| "2 TL Paprikapulver", picked, "Nicht wiegen" | "Auswahl zurücknehmen"                     | open; the jar is released, as for every pick (P12) |
| "2 TL Paprikapulver", picked, "Nicht wiegen", only 4 g of my jar free, 6 g needed (also after more portions) | – | nothing asks; the line stays answered ("nicht gewogen · ≈ 6 g", not open); the meal counts 6 g with my jar's values, "≈"; after cooking the jar is empty, never below 0; stock another cooking holds is not taken (proposal 2026-12-26, user may object: who does not weigh gets no question about a rough amount, as with an estimate today) |
| "2 TL Paprikapulver", picked, "Nicht wiegen", too little free because another cooking holds the rest of my jar | – | the other cooking keeps its amount and does not read "zu wenig da"; this line takes only what is free (proposal 2026-12-26, user may object) |
| "Nicht wiegen"                           | "Austauschen" (P8), pick "Paprika edelsüß"  | swapped, counts, held (P11)                              |
| "Nicht wiegen"                           | "Auswahl zurücknehmen"                       | open (P12)                                               |
| "Nicht wiegen"                           | weigh 5 g in a step                          | counts with 5 g, as a weighed line counts today; no "nicht gewogen", no "≈" for it |
| "Nicht wiegen"                           | pick a food in a step                        | counts with the pick, as a picked line counts today      |
Known limit (accepted 2026-12-26): in the row with too little at home,
"Auflösen" of the meal (inventory K60) gives back the full counted amount
(6 g), not the 4 g that were there.
Changed 2026-12-26: user 2026-12-26 ("abziehen": with a food I chose,
"Nicht wiegen" keeps it and takes the line's need from it); before, the
pick went and the 6 g were released.
How a step shows and offers "Nicht wiegen" is package 2's.
Changed 2026-12-25 (P43): the first two rows said "zählt nicht mit" and
"the nutrition without it".

### P29 – A cooking with a "Nicht wiegen" line stays usable in app version 3.11.1
Source: `rezept-1028-stand-und-decisions.md` "Fallen" (the cooking's lines
are read strictly; a new field breaks older versions in the same
household), "Fassung am Kochvorgang" (in 3.11.1 a cooking it cannot read
drops out, and starting the recipe there writes on the same cooking), and
question 3 (storage proposal: the line stays left out, plus a list of the
not weighed lines next to the content); caller 2026-12-23 ("the cooking
must stay readable for the old app"); proposal 2026-12-23 (criteria) for
what the old app shows.
Given: in one household phone A has the new app and phone B 3.11.1. A sets
"2 TL Paprikapulver" to "Nicht wiegen".
Then on B: the cooking stands in "Läuft" and opens; B can go on cooking and
finish. How B shows the line depends on whether its estimate has come
(P43):
| The line on A                                   | On B (3.11.1)                                                   | Meal when the cooking is finished, on A or on B |
| ----------------------------------------------- | --------------------------------------------------------------- | ------------------------------------------------ |
| "nicht gewogen", estimated food there           | an ordinary estimated food; it counts                           | counts the estimate                              |
| "nicht gewogen", no estimate (on its way, offline, failed) | as 3.11.1 shows a left-out line ("weggelassen"); counts nothing | without Paprikapulver; on A its value is unknown, "≈" and F17's note |
| On B (3.11.1) afterwards              | On A                                                     |
| ------------------------------------- | -------------------------------------------------------- |
| answer the line "Hab ich", pick Paprikapulver | "nicht gewogen" with Paprikapulver; amount and nutrition right; the row says "nicht gewogen" until I answer the line again (P43; changed 2026-12-26, proposal, user may object) |
Changed 2026-12-25 (P43, coordinator): "Nicht wiegen" stores the estimated
food as an assigned line, so 3.11.1 counts it once it is there; "weggelassen"
on B holds only without an estimate.
And: the same holds for every change of this section (a swap, a changed
amount, "Auswahl zurücknehmen", an added line): B opens and continues the
cooking. On B a swapped line may show under the recipe's name with its pick.
And: a line the recipe itself leaves out is no "+ Salz" in the changes of
a cooking stored by 3.11.1 (coordinator 2026-12-25, user may object).
Must not: the cooking drops out on B; B starts a second cooking of the
recipe over it.
Test: a cooking stored by the new app with such a line is read by the strict
reading of 3.11.1 without an error.
Phone only: two app versions in one household.

### P30 – A line answered "Kaufen" works as today
Source: proposal 2026-12-23, user may object (coordinator 2026-12-23); board
4T for the text "Kommt auf die Einkaufsliste".
A line answered "Kaufen" keeps today's state, today's counting in the
nutrition, and the moment and amount with which it reaches the shopping
list. With such a line, the page after all lines are answered behaves as
today, not as P6. This section changes nothing of it, except that "Kaufen"
is one of the four buttons (P1) and an action of P8.

### P31 – Salz, Pfeffer, Wasser and a Prise start as "zählt nicht mit"
Retired 2026-12-25: the user reversed it on the phone ("zucker und salz und
pfeffer ist auftomatisch auf zählt nicht mit. wir haben jetzt die option
"nicht wiegen". der nutzer soll selbst entscheiden ob er es rauslästt oder
nicht wiegt."). These lines start open like any line; see P43. The text
below is kept for history only.
Source: proposal 2026-12-23, user may object (coordinator 2026-12-23: stays
as today; the existing list is not extended, the user's hard rule allows no
new word lists).
A line that the app counts today as not counted by its text (Salz, Pfeffer,
Wasser, a Prise) starts as "zählt nicht mit". The card does not ask for it,
and P3 counts it as answered. It behaves and reads like a line answered
"Nicht wiegen" (P2, P4, P7, P28): nothing held, nothing in the nutrition,
its row says "zählt nicht mit", and a tap on its row opens the sheet of P8
with the actions of the row "Nicht wiegen".
| Line             | Starts as          | A tap on its row, then                     | Afterwards                         |
| ---------------- | ------------------ | ------------------------------------------ | ---------------------------------- |
| Salz             | "zählt nicht mit"  | –                                          | the card does not ask for it       |
| 1 Prise Salz     | "zählt nicht mit"  | "Austauschen", pick "Meersalz"             | "1 Prise Meersalz", "statt Salz", counts (P11) |
| 200 ml Wasser    | "zählt nicht mit"  | "Auswahl zurücknehmen"                     | open; the card asks for it         |
| Pfeffer          | "zählt nicht mit"  | "Weglassen"                                | "weggelassen"                      |
And: a cooking saved "Ins Kochbuch" keeps such a line as a normal line of
the new recipe, with its text, not as weggelassen; cooked again, it starts
as "zählt nicht mit" again (coordinator 2026-12-24).
Must not: a word added to the list for this section.

### P32 – With the keyboard open, the hits stay visible
Source: finding of the phone test of the new search #940, 2026-12-23,
reported by the orchestrator (in today's recipe search no hit is visible
while the keyboard is open); proposal 2026-12-23, user may object, for the
sizes and the order in which parts give way.
Given: a phone 360 x 640 dp; in "Welches nimmst du?" the keyboard is open
(about 280 dp high).
| Text size | Field                        | Expected                                                                 |
| --------- | ---------------------------- | ------------------------------------------------------------------------ |
| 1.0       | a typed word with hits       | the first hit stands whole above the keyboard                            |
| 1.0       | a typed word with hits       | the list scrolls so that every hit, the last included, can be brought above the keyboard |
| 2.0       | a typed word with hits       | at least the first hit's name can be brought above the keyboard by scrolling |
| 1.0, 2.0  | empty (P14)                  | the same for the rows of "Passt vielleicht", the card and "Alles im Vorrat" |
| 1.0, 2.0  | an error or the offline text (P21, P25) | the text can be brought above the keyboard                    |
When room is short, parts give way in this order:
1. "Mit KI schätzen" and "Selbst eintragen": they may scroll with the list
   or stay under the keyboard while I type; they are back at the bottom when
   the keyboard closes;
2. then the line "Für 240 g Reis (roh)".
The search field always stays visible.
Note: for this sheet P32 takes the place of #940 K13's rows "directly
above the keyboard" and its "Must not: the actions hidden while the keyboard
is open"; K13's own row for text size 2.0 (the actions at the end of the
hits) fits P32.
Must not: the keyboard open and no hit to be seen or reached.
Phone only: the real keyboard with its suggestion bar.

**"Als Fassung merken?" on the end screen (P33 to P42)**

Sources of P33 to P42, besides those of the section:

- **Board S-Karte** = board `S-Karte` ("A mit einer Frage") of the draft of
  package 2, https://claude.ai/artifact/7ShQM8fZP9z4g6tWaJBaEa: the card
  "Als Fassung merken?" with "400 g Hack statt 500 g, ohne Kümmel. Das
  Original bleibt, wie es ist." and the buttons "Merken" and "Nur dieses
  Mal". The user chose this board on 2026-12-23 ("nehmen das hier") for the
  end screen and for at most one card (K47, K48).
- **Flow 31.10.** = board "Ablauf klickbar · Stand der Entscheidungen
  31.10." of https://claude.ai/artifact/S1bKaH9L2hSoPwMnmoEp9R: after the
  cooking "Als Fassung merken?", "Diesmal anders: + 50 g Sahne. Das
  Original bleibt, wie es ist.", "Als Fassung merken", "Nur dieses Mal";
  only when the cooking differs; never after free cooking.
- **Notes "Als Fassung merken"** = section "„Als Fassung merken“ auf „Guten
  Appetit“" of `rezept-1028-stand-und-decisions.md` (2026-12-23): what
  counts as different (left out, added, swapped, another amount from 10 %
  on, against the cooked Fassung scaled to the cooked portions, by what is
  in the pot at the end) and what does not (only other portions, free
  cooking). An agreement of the package 1 and package 2 sessions the user
  has not seen: proposal, user may object. The 10 % are a start value for
  the phone test.
- **User 2026-10-29, 2026-10-31, 2026-12-23**: the Original never changes;
  changes while cooking hold for this cooking and then stand under "Wie
  letztes Mal"; "ändert man was am rezept ... entsteht eine kopie".
- **cookbook_new Fn, Zn** = the criteria of
  `lib/features/cookbook_new/CRITERIA.md`; they hold here where cited and are
  not repeated.

The example is the recipe of the section "Kochen und Fertig" (4 portions,
"240 g Reis", "800 g Spitzkohl", "1 Zwiebel", "200 g Möhren", "10 g Öl",
"500 g Hack", "2 Zehen Knoblauch", "2 TL Paprikapulver", "1 TL Kümmel",
"40 ml Sojasoße"), cooked with the Original for 4, unless a row says
otherwise. *The base* is the lines, amounts and steps the cooking started
with (cookbook_new F22): the Original, an own Fassung, or "Wie letztes
Mal", scaled to the portions the cooking has at the end.

### P33 – What counts as a change of this cooking
Source: notes "Als Fassung merken" (agreement 2026-12-23, user may object:
left out, added, swapped, another amount from 10 % on, by what is in the
pot at the end, typed, said or weighed alike, against the base; not only
other portions); Flow 31.10. ("+ 50 g Sahne"); the parts and their words
of cookbook_new F4. Lines in pieces or measures, weights on them, lines
without an amount, "Nicht wiegen" (P43; the starting "zählt nicht mit" of
P31 is retired),
"Kaufen", "Hab ich" with another product, a second food, the words for
pieces and measures: proposal 2026-12-24, user may object.
Rule: a line is a change when, at "In den Vorrat legen" (K47), compared
with the same line of the base:
- it is weggelassen and was not weggelassen in the base, or it is in the
  pot and was weggelassen in the base;
- it is swapped ("Austauschen", P11) to another food;
- it was added in this cooking and is not weggelassen;
- its amount in the pot is 10 % or more above or below the base's amount
  at the cooked portions. The amount in the pot is what the line ends with,
  however it came: typed ("Menge ändern", P9), said or typed by weight
  (K13, K51), weighed (K41), "Nur N nehmen" or "N kaufen" (P15); several
  weights of one line add up. Amounts are compared in the line's own unit
  (g with kg, ml with l). A line in pieces or in a measure ("1 Zwiebel",
  "2 Zehen", "2 TL", "1 Prise") is compared only by its count in that unit;
  a weight on such a line is never a change. A line whose text names no
  amount ("etwas Petersilie") is never a change by its amount.
What is not a change: other portions alone, a line of the base set to
"Nicht wiegen" ("nicht gewogen", P43: it stays in the pot with its
estimate; an added line stays a change), a line still on "Kaufen"
(P30) with its base amount, "Hab ich" or "Mit KI schätzen" with any product
(the line keeps its name, P19), a second food for the rest (P15), a change
that was taken back ("Auswahl zurücknehmen", P12).
Each change gives one part of *the card line* (P35), in the words of
cookbook_new F4, in the order of the base's lines, added lines at the end;
never "Für N".
| In this cooking (Original for 4, unless said)                        | A change | Part of the card line                       |
| -------------------------------------------------------------------- | -------- | ------------------------------------------- |
| nothing changed                                                      | no       | –                                           |
| Hack weighed 503 g                                                   | no       | –                                           |
| Hack weighed 455 g (9 % less)                                        | no       | –                                           |
| Hack weighed 450 g (exactly 10 % less)                               | yes      | "Hack 450 statt 500 g"                      |
| Hack weighed 549 g (9.8 % more)                                      | no       | –                                           |
| Hack weighed 550 g (exactly 10 % more)                               | yes      | "Hack 550 statt 500 g"                      |
| Hack set to 400 g with "Menge ändern"                                | yes      | "Hack 400 statt 500 g"                      |
| "400 g Hack" said                                                    | yes      | "Hack 400 statt 500 g"                      |
| Hack weighed 300 g, then 100 g more said                             | yes      | "Hack 400 statt 500 g"                      |
| Öl weighed 11 g                                                      | yes      | "Öl 11 statt 10 g"                          |
| Reis: "Nur 180 g nehmen" (P15), no second food                       | yes      | "Reis 180 statt 240 g"                      |
| Reis: 180 g of one food and 60 g of a second food (P15)              | no       | –                                           |
| Reis: "60 g kaufen" (P15), the line stays 240 g                      | no       | –                                           |
| Spitzkohl weighed 1,2 kg                                             | yes      | "Spitzkohl 1,2 kg statt 800 g" (cookbook_new R6)         |
| cooked for 6, every amount as the base makes for 6 (Hack 750 g)     | no       | –                                           |
| cooked for 6, Hack weighed 800 g (6.7 % more than 750 g)            | no       | –                                           |
| cooked for 6, Hack weighed 825 g (10 % more)                         | yes      | "Hack 825 statt 750 g"                      |
| Möhren weighed 210 g, then portions 4 → 6 (cookbook_new F16)         | yes      | "Möhren 210 statt 300 g"                    |
| "1 Zwiebel" set to 2 with "Menge ändern"                             | yes      | "Zwiebel 2 statt 1"                         |
| "1 Zwiebel" weighed 90 g                                             | no       | –                                           |
| "2 Zehen Knoblauch", "3 Zehen Knoblauch" said                        | yes      | "Knoblauch 3 statt 2 Zehen"                 |
| "2 TL Paprikapulver" weighed 5 g                                     | no       | –                                           |
| "2 TL Paprikapulver" "Nicht wiegen" (P28)                            | no       | –                                           |
| a recipe with "1 Prise Salz", set to "Nicht wiegen", "5 g Salz" said (K51) | no | – |
| a recipe with "etwas Petersilie", weighed 30 g                       | no       | –                                           |
| Kümmel "Weglassen"                                                   | yes      | "ohne Kümmel"                               |
| Kümmel "Weglassen", then "Auswahl zurücknehmen" and "Hab ich"        | no       | –                                           |
| Spitzkohl "Austauschen" to "Chinakohl", 800 g                        | yes      | "Chinakohl statt Spitzkohl"                 |
| Hack "Austauschen" to "Hähnchenhack", 400 g                          | yes      | "400 g Hähnchenhack statt 500 g Hack"       |
| Spitzkohl "Austauschen", then "Auswahl zurücknehmen"                 | no       | –                                           |
| Hack "Hab ich" with the Vorrat food "Rinderhack 5 % Fett"            | no       | –                                           |
| Reis "Mit KI schätzen" (P19)                                         | no       | –                                           |
| Sojasoße "Kaufen", not weighed                                       | no       | –                                           |
| "Zutat hinzufügen" "50 g Sahne" (P5)                                 | yes      | "+ Sahne"                                   |
| "50 g Sahne" added by "Bearbeiten" (cookbook_new F16)                | yes      | "+ Sahne"                                   |
| "50 g Sahne" added, then "Weglassen"                                 | no       | –                                           |
| "50 g Sahne" added, then "Nicht wiegen"                              | yes      | "+ Sahne"                                   |
| "5 g Zimt" said, no line has that name (K51: a new line)             | yes      | "+ Zimt"                                    |
| Hack 400 g, Kümmel weggelassen, "50 g Sahne" added                   | yes      | "Hack 400 statt 500 g · ohne Kümmel · + Sahne" |

### P34 – The card compares with the Fassung that was cooked
Source: notes "Als Fassung merken" (against the cooked Fassung; not after
free cooking; agreement 2026-12-23, user may object); Flow 31.10. (no card
after free cooking); cookbook_new F19, F22, F23, F24. The rows "Wie letztes
Mal", a deleted Fassung, a deleted recipe, 3.11.1, a Vorlage, two pots:
proposal 2026-12-24, user may object.
The card shows when the cooking has at least one change of P33 against its
base. K48 decides what shows when it has none.
| The cooking started with                                              | In this cooking                         | Card                    | The card line                     |
| --------------------------------------------------------------------- | --------------------------------------- | ----------------------- | --------------------------------- |
| the Original                                                          | as the Original                         | none (K48)              | –                                 |
| the own Fassung "Mit Hähnchenhack" (500 g Hähnchenhack, no Kümmel)   | as that Fassung                         | none (K48), although it differs from the Original | – |
| "Mit Hähnchenhack"                                                    | Hähnchenhack weighed 400 g              | "Als Fassung merken?"   | "Hähnchenhack 400 statt 500 g"    |
| "Wie letztes Mal · 22. Dez." (6 portions, Hack 850 g, Kümmel weggelassen at the start, cookbook_new F22) | as it started | none (K48) | – |
| "Wie letztes Mal · 22. Dez."                                          | Kümmel brought back ("Auswahl zurücknehmen", "Hab ich") | "Als Fassung merken?" | "+ Kümmel" |
| the own Fassung "Ohne Kümmel" (the Original without Kümmel)           | Kümmel brought back, all else as the Fassung | none (K48): the cooking equals the Original, and nothing new can be kept (cookbook_new F12) | – |
| "Mit Hähnchenhack", deleted by someone else meanwhile (F19)           | Hähnchenhack weighed 400 g              | "Als Fassung merken?"   | "Hähnchenhack 400 statt 500 g", against the lines it started with |
| "Mit Hähnchenhack", deleted meanwhile                                 | as it started                           | none (K48)              | –                                 |
| the Original, started in app version 3.11.1 and finished here (F23)   | Kümmel weggelassen                      | "Als Fassung merken?"   | "ohne Kümmel"                     |
| the Original, two pots, two meals                                     | Kümmel weggelassen                      | one card for the whole cooking | "ohne Kümmel"              |
| free cooking, also with "Ins Kochbuch" on                             | anything                                | never                   | –                                 |
| a Vorlage put in the pot (F24)                                        | anything                                | never                   | –                                 |
| the Original; the recipe was deleted while the cooking ran            | Kümmel weggelassen                      | never                   | –                                 |
Must not: a card that compares with the Original when an own Fassung or
"Wie letztes Mal" was cooked; a card for other portions alone.

### P35 – What the card shows
Source: board S-Karte (title, the line of changes, "Das Original bleibt,
wie es ist.", "Merken", "Nur dieses Mal"); Flow 31.10. (the same title,
sentence and "Nur dieses Mal"); K48 (where it stands). The card line in the
words of F4 instead of the board's "400 g Hack statt 500 g, ohne Kümmel":
proposal 2026-12-24, user may object (one way of writing changes in the
app). The sentence on its own line: proposal 2026-12-24, user may object.
Given: the cooking of the Original for 4 with Hack weighed 400 g and Kümmel
weggelassen.
When: I tap "In den Vorrat legen".
Then: under "… liegt jetzt im Vorrat." (K47, K48) the card shows, from top
to bottom: "Als Fassung merken?", "Hack 400 statt 500 g · ohne Kümmel",
"Das Original bleibt, wie es ist.", and side by side "Merken" and "Nur
dieses Mal".
And: with many changes the card line shows all parts and wraps, with no
"…" (as F4).
Must not: a title "Guten Appetit" (K47); the card as a sheet or a dialog
(K48); "Für N" on the card.

### P36 – "Merken" keeps this cooking as a new own Fassung
Source: board S-Karte ("Merken"); Flow 31.10. (there the tap saves at
once, with no sheet and a name made by the app, "Fassung „Mit Sahne“
gemerkt", and goes to the Kochbuch; the Original stays); notes "Fassungen: was schon feststeht" ("Am Ende kommt
das Angebot „Als Fassung merken“"); cookbook_new F10, F11, F14 (the sheet
"Als Fassung speichern", only "Als neue Fassung", the name field, the
messages). That "Merken" opens the sheet of F14 instead of saving at once,
the line under the card after saving, and no photo question after it:
proposal 2026-12-24, user may object (open question to the user).
Given: the card of P35.
When: I tap "Merken".
Then: the sheet "Als Fassung speichern" opens over the end screen as
cookbook_new F14 says: the difference line of the new Fassung against the
Original (F4), here "Hack 400 statt 500 g · ohne Kümmel"; the field "Name
der Fassung" with "Fassung N" (F11); only "Als neue Fassung"; "Das
Original bleibt, wie es ist.".
| What I do in the sheet                                 | Afterwards                                                                                     |
| ------------------------------------------------------ | ---------------------------------------------------------------------------------------------- |
| "Als neue Fassung" with "Fassung 1", as it started     | the own Fassung "Fassung 1" is saved (P37); the sheet closes; in the card's place stands "„Fassung 1“ gespeichert. Das Original bleibt." |
| type "Mit weniger Hack", then "Als neue Fassung"       | saved as "Mit weniger Hack"; "„Mit weniger Hack“ gespeichert. Das Original bleibt."            |
| empty field, then "Als neue Fassung"                   | saved as "Fassung 1" (F11)                                                                     |
| a name in use, "Original" or "Wie letztes Mal"         | nothing is saved; under the field "Diesen Namen hat schon eine Fassung." (F11)                 |
| the scrim, back, or dragging the sheet down            | the sheet closes; nothing is saved; the card stands as before                                  |
| the cooked own Fassung "Mit Hähnchenhack" with Hähnchenhack 400 g | the sheet shows "400 g Hähnchenhack statt 500 g Hack · ohne Kümmel" (F4 against the Original) and only "Als neue Fassung"; no "„Mit Hähnchenhack“ ändern" |
And: the Original, the cooked own Fassung and every other Fassung keep
their lines, amounts, portions and steps; "Wie letztes Mal" stays in the
menu as this cooking (F7).
And: after saving, no photo question takes the card's place (K48: at most
one card).
And: "Jetzt essen" and "Zum Kochbuch" stay where they are (K48).
And: which Fassung the recipe page opens with next is cookbook_new F6, as
it stands (here: the Fassung the cooking started with).
And: the household sees the new Fassung in its menu (F10).

### P37 – What the new Fassung holds
Source: cookbook_new F14 (the values of that cooking without "≈", "pro
Portion · zuletzt gekocht am …"), F7, Z7 (the AI only for new or swapped
lines; the user's rule "AI per version", 2026-12-23); user 2026-12-23
(every Fassung its own values). The portions, the amounts under 10 %, the
steps, and the AI for a swapped line: proposal 2026-12-24, user may
object.
The new Fassung is the base with the changes of P33:
| Line in this cooking                                | In the new Fassung                                          |
| --------------------------------------------------- | ----------------------------------------------------------- |
| as the base                                         | as the base, at the cooked portions                         |
| Hack weighed 503 g (under 10 %)                     | "500 g Hack", the base's amount                             |
| Hack weighed 400 g                                  | "400 g Hack"                                                |
| Kümmel weggelassen                                  | no line "Kümmel"                                            |
| Spitzkohl swapped to "Chinakohl", 800 g             | "800 g Chinakohl" in Spitzkohl's place                      |
| "50 g Sahne" added                                  | "50 g Sahne" after the base's lines                         |
| "2 TL Paprikapulver" "Nicht wiegen"                 | "2 TL Paprikapulver", as the base                           |
| "1 Zwiebel" weighed 90 g                            | "1 Zwiebel"                                                 |
| cooked for 6, Hack 825 g                            | 6 portions, "825 g Hack", the rest as the base makes for 6  |
And: its steps are the base's steps.
And: it shows this cooking's values without "≈", "pro Portion · zuletzt
gekocht am <date of this cooking>", as F14 says, and the Kochbuch card the
values of the Fassung cooked last (F7).
Changed 2026-12-28 (cookbook_new ZS4): with "≈" when a line of this
cooking was "nicht gewogen" (here "2 TL Paprikapulver"); without "≈" only
when no line of it was.
And: the AI is never asked for its estimate; it is asked once for the step
assignment when the cooking swapped or added a line (as Z7's rows for "Als
Fassung merken" and for a swapped line), otherwise not; the lines keep
their icons (I1, I2).
And: for the lines that are a change by P33, "Merken" keeps the same as
"Als Fassung merken" from "Wie letztes Mal" right after this cooking
(F14).

### P38 – "Nur dieses Mal", or leaving without a tap
Source: board S-Karte and Flow 31.10. ("Nur dieses Mal"); user 2026-10-31
(changes while cooking then stand under "Wie letztes Mal"); cookbook_new
F14. What the screen shows afterwards: proposal 2026-12-24, user may
object.
| What I do                                                   | Afterwards                                                                  |
| ----------------------------------------------------------- | --------------------------------------------------------------------------- |
| tap "Nur dieses Mal"                                        | the card goes; nothing in its place; no photo question; nothing is saved    |
| tap "Jetzt essen" or "Zum Kochbuch" without touching the card | as today; nothing is saved                                                |
| press the phone's back, or close the app                    | as today; nothing is saved                                                  |
And: in every row "Wie letztes Mal" is this cooking (F7), and the recipe
page offers "Als Fassung merken" for it (F14) until the recipe is cooked
again.
And: the end screen never shows the card again for this cooking.

### P39 – Two taps save one Fassung
Source: proposal 2026-12-24, user may object (as every save button of the
app).
| I                                                         | Afterwards                                   |
| --------------------------------------------------------- | -------------------------------------------- |
| tap "Merken" twice quickly                                | one sheet opens                              |
| tap "Als neue Fassung" twice quickly                      | one Fassung; one message                     |
| tap "Nur dieses Mal" and "Merken" at once                 | the first tap holds; at most one sheet; no Fassung without "Als neue Fassung" |
Must not: two Fassungen, "Fassung 1" and "Fassung 2", from one cooking by
two taps.

### P40 – Offline, and an error while saving
Source: cookbook_new F20 (a save is kept on the phone, in the menu at once,
the household sees it once online); P21 (errors stay in the sheet, no
snackbar); the app's pattern "Wir konnten … nicht speichern."; proposal
2026-12-24, user may object.
| Situation                                                    | Afterwards                                                                 |
| ------------------------------------------------------------ | -------------------------------------------------------------------------- |
| offline, the card of P35                                     | the card shows as online                                                   |
| offline, "Merken", "Als neue Fassung"                        | as online: saved on the phone, the message, in the menu at once with this cooking's values; the household sees it once my phone is online |
| offline, the cooking added "50 g Sahne"                      | the same; the step assignment of Z7 is asked once the phone is online     |
| the save is refused (for example the recipe was deleted in the meantime) | the sheet stays open; under its button "Wir konnten die Fassung nicht speichern."; the field keeps my name; "Als neue Fassung" can be tapped again |
| then "Als neue Fassung" again, and it works                  | as P36; the error is gone                                                  |
| the error, then I close the sheet                            | the card stands as before; nothing is saved                                |
Must not: a snackbar for an error of the sheet; the card or the end screen
gone because of the error.

### P41 – Other devices in the household
Source: R1 (a change of an ended cooking is refused); P24 ("Dieses Kochen
gibt es nicht mehr."); cookbook_new F11, F14, F19; proposal 2026-12-24, user
may object.
| Situation                                                          | Afterwards                                                                 |
| ------------------------------------------------------------------ | -------------------------------------------------------------------------- |
| phone A taps "In den Vorrat legen"; phone B had the cooking open   | the card shows only on A; B shows "Dieses Kochen gibt es nicht mehr." with "Zum Kochbuch", as today (P24) |
| then B opens the recipe page                                       | B can keep this cooking with "Als Fassung merken" at "Wie letztes Mal" (F14) |
| B saves "Fassung 1" that way, then A taps "Merken"                 | A's field starts with "Fassung 2" (F11); "Als neue Fassung" saves a second Fassung with the same lines |
| A's sheet is open while B saves "Fassung 1"; A leaves "Fassung 1"  | nothing is saved; "Diesen Namen hat schon eine Fassung." (F11)             |
| A saves; B has the recipe page open                                | the new Fassung appears in B's menu; B's shown Fassung stays (F19)         |
Phone only: two devices.

### P42 (Look) – The card at large text
P42 (Look): At text scale 1.3 and 2.0, also 320 dp wide, in light and dark, the card shows "Als Fassung merken?", the card line and "Das Original bleibt, wie es ist." whole; they wrap between words and are never cut, with no "…"; a number and its unit never split ("Hack 400 statt 500 g"). "Merken" and "Nur dieses Mal" show their whole words and may stand one per row; each stays at least 48 dp high. The end screen scrolls above "Jetzt essen" and "Zum Kochbuch" so that the whole card can be reached. The sheet "Als Fassung speichern" follows F21 and scrolls when it is higher than the screen. Source: K49, K20, P27; cookbook_new F21; proposal 2026-12-24, user may object. Phone only: whether it still reads well.

### P43 – "Nicht wiegen" counts the line's estimate; no line starts answered
Source: user on the phone 2026-12-25 ("zucker und salz und pfeffer ist
auftomatisch auf zählt nicht mit. wir haben jetzt die option "nicht
wiegen". der nutzer soll selbst entscheiden ob er es rauslästt oder nicht
wiegt. wenn er nicht wiegt wird es einfach von der ki vorgeschlagen wie
jetzt auch."). It replaces "Ja, zählt nicht" of 2026-12-23 for what the
line counts, and retires P31. That the estimate counts with "≈" and
nothing is taken from the Vorrat: the coordinator's reading of the user's
sentence, 2026-12-25, not yet confirmed by the user. The state word
"nicht gewogen", the line under the action, the value source and the case
without any estimate: proposal 2026-12-25, user may object.
Rules:
- Salz, Pfeffer, Zucker, Wasser and a Prise start open like any line; the
  card asks for them and they count in "Noch N offen" (P3).
- "Nicht wiegen" does what "Mit KI schätzen" does today (P19; #940 GF14
  to GF16; the user: "wie jetzt auch"): the line gets the estimated food
  (the plain food first, else the AI's estimate) with exactly what it
  needs, used up by this cooking; nothing else is held or taken from my
  Vorrat (except real stock the line already has, below).
  Changed 2026-12-25 (coordinator): no estimate of its own, no new field.
- The line is also in the existing list of not weighed lines. That list
  decides that its row and tile say "nicht gewogen" and that nobody asks
  to weigh it (K40, K41); the nutrition counts the estimated food, "≈".
- The tap answers the line at once; the card moves on; the estimate comes
  behind it. Until it comes, and when it fails or the phone is offline,
  the line is stored as before this change (left out for the old app, in
  the not weighed list), reads "nicht gewogen", and its value is unknown,
  never 0: the values of "Alles bereit", the end screen and the meal carry
  "≈" and the note of cookbook_new F17 ("Wir konnten die Nährwerte noch
  nicht schätzen.") when no line has values, else "<line>: Nährwerte
  fehlen" for each unknown line (below).
- After a failure nothing asks again by itself; "Mit KI schätzen" stays
  there for the line (in "Welches nimmst du?", P19).
- A line without an amount of its own for which the page shows a
  suggested amount (the recipe's estimated weight, "≈ 3 g Salz", K17) is
  estimated for exactly that amount, the plain food first, else the AI, as
  any other line (GF14, GF15); never the AI for a whole portion. A line
  with no amount and no suggestion gets what "Mit KI schätzen" gives such
  a line today (P19). Source: phone test 2026-12-25 (for "Salz" the
  estimate never came); coordinator 2026-12-25, user may object.
| Line, as the page shows it      | "Nicht wiegen", online                  | Row of "Vorbereiten" | Tile                         |
| ------------------------------- | --------------------------------------- | -------------------- | ---------------------------- |
| "≈ 3 g Salz" (no own amount)    | Salz, the plain food, 3 g, "≈"          | "≈ 3 g Salz", "nicht gewogen" (the amount not twice, K-tile rules above) | "Salz", "nicht gewogen · ≈ 3 g" |
| the same, no plain food known   | the AI's estimate for 3 g, "≈"          | the same             | the same                     |
| the same, offline               | unknown                                 | "≈ 3 g Salz", "nicht gewogen" | "Salz", "nicht gewogen" |
| "Salz und Pfeffer", no suggestion | as P19 gives such a line today        | "Salz und Pfeffer", "nicht gewogen" | as P19 gives it |
- "Weglassen" stays as it is: not in the pot, counts nothing.
- What a recipe marks as left out on its own stays as it is.
- A hand-picked food without a taken weight ("Gewicht fehlt") goes from
  the line with "Nicht wiegen", and an estimate counts instead; one with a
  taken weight follows the amount and the portions. A line without any
  amount ("Salz und Pfeffer"): its estimate grows with the portions, before
  and after it lands. Source: review 2026-12-26, follows from P43, P19.
- On a line that already has real stock (P19's table), "Nicht wiegen"
  takes from it what the line needs; the rest stays (coordinator
  2026-12-25, user may object).
- "Nicht wiegen" and "Weglassen", from the sheet of a row (P8) and from
  "Wiegen" (K41), drop the part of the line that was to be bought (P30);
  "Doch dazugeben" brings back the whole amount (coordinator 2026-12-25,
  user may object).
| Line                         | Situation                        | I do           | Row and tile    | Nutrition of the line                                  | Vorrat |
| ---------------------------- | -------------------------------- | -------------- | --------------- | ------------------------------------------------------ | ------ |
| 1 Prise Salz                 | –                                | nothing yet    | open ("offen")  | – (the card asks for it)                               | –      |
| 1 TL Zucker                  | online, the plain food "Zucker" known | "Nicht wiegen" | "nicht gewogen" | the plain food for 1 TL, "≈" (GF14)               | nothing held or taken from my Vorrat |
| 2 TL Paprikapulver           | online, no plain food            | "Nicht wiegen" | "nicht gewogen" | the AI's estimate for 2 TL, "≈" (GF15)                 | nothing from my Vorrat |
| the same                     | while the estimate is on its way | "Nicht wiegen" | "nicht gewogen" | unknown, never 0; "≈" and F17's note; the card has moved on | nothing |
| the same                     | offline, or the estimate failed  | "Nicht wiegen" | "nicht gewogen" | unknown, never 0; "≈" and F17's note; no second ask by itself | nothing |
| Salz und Pfeffer (no amount) | online                           | "Nicht wiegen" | "nicht gewogen" | what P19 gives such a line today, "≈"                  | nothing |
| Pfeffer                      | –                                | "Weglassen"    | "weggelassen"   | nothing                                                | nothing |
| 1 Prise Salz, "Nicht wiegen" | –                                | weigh 2 g in a step | the weight | counts with 2 g, no "≈" (P28)                          | as a weighed line |
And: on "Portionen", "Ansehen" lists the line among the estimated lines
(K40).
And: "Nicht wiegen" is no change for "Als Fassung merken?" (P33), before
and after the estimate has come.
And: once the estimate is there and has a weight, the line says how much
we assume: "nicht gewogen · ≈ 5 g", the same wording on the rows of
"Vorbereiten" and "Alles bereit", on the tiles (steps, "Mise en place"),
in the view "Zutaten" and on "Portionen"; the weight in the tile's unit
(K41). Without a weight, or while the estimate is on its way, only "nicht
gewogen", no number. The column "Row and tile" above names the state; with
a weight it reads as below. (Changed 2026-12-28, P48,
P49: on the rows of "Vorbereiten" and "Alles bereit" the weight is the
amount at the right, "≈ 5 g", and "nicht gewogen" stands alone.) Source: user on the phone 2026-12-25 ("es
steht nicht mehr wie viel geraten wird", "nicht wiegen soll sagen, dass
wir schätzen"); the wording follows the built text "nicht gewogen ·
ungefähr 5 g" with "≈" in place of "ungefähr", as the tiles write an
estimate (K62); coordinator 2026-12-25, user may object.
| Line             | Estimate                        | Shows                     |
| ---------------- | ------------------------------- | ------------------------- |
| 2 TL Paprikapulver | there, 5 g                    | "nicht gewogen · ≈ 5 g"   |
| 1 Prise Salz     | there, with its weight (e.g. 1 g) | "nicht gewogen · ≈ 1 g" |
| Salz und Pfeffer | there, but without a weight     | "nicht gewogen"           |
| 2 TL Paprikapulver | offline, or on its way        | "nicht gewogen"           |
And: in "Vorbereiten" and "Alles bereit" the way back is what the sheet of
the row offers today (P8): "Auswahl zurücknehmen" makes the line open
again; "Menge ändern", "Austauschen", "Kaufen" and "Weglassen" stand there
too. The undo on a tile ("Doch wiegen") and its menu line "Wir schätzen
das Gewicht" are package 2's, built in the session "Kochen und Fertig".
Decided by the coordinator 2026-12-25, user may object:
- A "nicht gewogen" line's value always carries "≈", also when its
  estimate is a plain food; GF16 (no "≈") holds for a food the cook picked.
- "≈" never stands before "–": when the only line is unknown, only F17's
  note shows, no "0 kcal"; known lines plus an unknown one show
  "≈ 200 kcal" and, in place of F17's note, one line per unknown food in
  the existing text "<line>: Nährwerte fehlen" ("Salz: Nährwerte fehlen"),
  on "Alles bereit", "Fertig gekocht" and the end screen. Changed
  2026-12-25: phone test 2026-12-25 (F17's note beside shown kcal
  contradicted them); the reuse of that text is a proposal, coordinator
  2026-12-25, user may object.
- An unknown value at the end: the end screen shows "≈" and the note as
  above; the stored meal gets the known lines' values only; no new field.
- An estimate that comes late never overrides a later answer: after
  "Weglassen" the line stays "weggelassen", after "Auswahl zurücknehmen"
  it stays open, after a pick or a weight that one stays.
- A change of the line's amount ("Menge ändern") or of the portions while
  the estimate is on its way, once or several times, does not drop it: as
  long as the line is still "nicht gewogen" without a food, the estimate
  lands and the line takes what it needs then, at the new amount and
  portions. Another answer (a pick, a weight, "Kaufen", "Weglassen",
  "Auswahl zurücknehmen", the line removed) drops it, and its food leaves
  nothing in the Vorrat. Source: user 2026-12-26 ("Ja, immer").
| Line, while the estimate is on its way          | Then                     | The line takes when the estimate lands |
| ----------------------------------------------- | ------------------------ | -------------------------------------- |
| "1 TL Zucker" added at 2 portions               | portions 3, then 4       | each change rounds the stored amount (1, 2, 3 TL): the line says "3 TL Zucker" and takes what 3 TL need; this holds when the two changes are applied one after the other ("Übernehmen" twice); changed from 2 to 4 portions in one go it is 2 TL |
| "1 Handvoll Nüsse"                              | "Menge ändern" to 3      | counts three handfuls                  |
| "1 TL Zucker"                                   | "Menge ändern" to 0      | counts nothing                         |
| "2 Tassen Reis" at 2 portions                   | portions 4               | twice the estimate                     |
| "2 TL Zucker" added                             | "Menge ändern" to 7 TL   | 7 TL Zucker                            |
| recipe line "≈ 3 g Salz" at 2 portions          | portions 4               | 6 g Salz                               |
| "2 TL Paprikapulver"                            | "Weglassen"              | nothing; "weggelassen"; nothing in the Vorrat |
Each row holds the same whether the change comes before or after the
estimate lands. Source of the rows "Handvoll", "0" and "Tassen": PR review
2026-12-26, following the user's "Ja, immer".
- Weighing the line at a step puts the weight on the estimated food: it
  counts with that weight, no "≈", its state is the weight (K41, P28).
  Without an estimate it behaves as today.
- If 3.11.1 later estimates a line that is in the not weighed list, the
  new app still reads it "nicht gewogen" and counts the food (accepted,
  rare); if 3.11.1 picks a Vorrat item for it, the new app reads it as
  "nicht gewogen" with that food: the amount and the nutrition are right,
  only the row says "nicht gewogen" until I answer the line again (a kept
  pick with "Nicht wiegen" is stored alike, P28; proposal 2026-12-26, user
  may object; rare: a second phone on the old app).
- "Wie letztes Mal" and the last cooking: an estimated line in the not
  weighed list reads "nicht gewogen", not as taken.
Settled, source: review 2026-12-25; coordinator 2026-12-25, user may
object:
- With two pots or more, "Fertig gekocht" shows "<line>: Nährwerte fehlen"
  only at the pot whose lines include that line; a pot whose own lines all
  have values shows no note; F17's note stands only at a pot with no values
  at all. "Alles bereit" and the end screen speak of the whole cooking.
- The estimate of a "nicht gewogen" line with a suggested amount follows the
  portions like every other estimate: "≈ 3 g Salz" at 2 portions, "Nicht
  wiegen", then 4 portions: 6 g; back to 2: 3 g. The same when the
  suggestion stands only on the recipe.
And: no new field and no rule change. In 3.11.1, once estimated, the line
reads as an ordinary estimated food and counts there too; only without an
estimate it reads "weggelassen" there and counts nothing (P29).
And: a cooking stored before this change with lines that said "zählt
nicht mit" stays readable: those lines read "nicht gewogen" and their
value is unknown.
And: a free cooking saved "Ins Kochbuch" keeps a "Nicht wiegen" line as an
ingredient of the new recipe, not as left out.
Must not: Salz, Pfeffer, Zucker, Wasser or a Prise answered without my
tap; the line counted as 0 kcal; a word list for this rule; a second ask
by itself after a failure.

### P44 – "Wie viel nimmst du?": the amount comes first
Source: user on the phone 2026-12-25 ("guck mal auf den screen. erst steht
gramm links, dann rechts. das ist verwirrend", picture `u1.png`: "250 g
Hörnchennudeln", "Fusilli Nudeln · 500 g da", "250 g · wie im Rezept",
"Alles · 500 g"); proposal 2026-12-25, user may object (the amount always
first).
On the sheet "Wie viel nimmst du?" every amount stands before its words:
| Part                    | Before                         | Now                              |
| ----------------------- | ------------------------------ | -------------------------------- |
| head (the line)         | "250 g Hörnchennudeln"         | "250 g Fusilli Nudeln", "statt Hörnchennudeln" after "Austauschen" (P11); else "250 g Hörnchennudeln" |
| the picked food         | "Fusilli Nudeln · 500 g da"    | "500 g Fusilli Nudeln da"        |
| answer with the recipe's amount | "250 g · wie im Rezept" | "250 g · wie im Rezept" (unchanged) |
| answer "all of it"      | "Alles · 500 g"                | "500 g · alles"                  |
| a food in pieces        | "Alles · 1 Stück"              | "1 Stück · alles"                |
And: the order of the answers stays as K18 and K68 say.
And: K18, K68, P11 and K20 use these texts.
Other places in "Vorbereiten" where the amount stands after its words on
the same screen (not changed here; listed for the user): "Nur 180 g
nehmen" and "Es fehlen 1,5 kg" on the card (P15, K20) beside "60 g
kaufen"; "Im Rezept 500 g, geändert auf 400 g" (P4, P7); "von 1.000 g"
and "etwa 100 g von 1.000 g" (P10); "Rezept · 500 g" on "Menge für dieses
Kochen" (P9); "Für 240 g Reis (roh)" is amount first (P13).
Must not: the amount once before and once after the food on this sheet.

### P45 – "Menge für dieses Kochen" has the keys of "Wiegen"
Source: user on the phone 2026-12-25 ("wieso unterscheidet sich diese
ansicht mit der ansicht wenn man wiegen will? wieso wird hier eine
tastatur geöffnet und dort nicht?"; asked whether this sheet gets the big
keys of "Wiegen": "Ja, gleiche Tasten"); phone test 2026-12-25 (500, then
typed "400", became "50400"; the presets came only with the keyboard);
K41 (the keys of "Wiegen"); coordinator 2026-12-25, user may object, for
the rest and for the two rows marked proposal.
Given: "Menge für dieses Kochen" opens, from "Menge ändern" on a row (P9),
from "Für dieses Kochen ändern" (cookbook_new F16), or from "Andere Menge"
in "Wie viel nimmst du?" where the line's unit counts the food ("400 g
Hackfleisch", 500 g there); else "Andere Menge" opens "Wiegen" (K18).
Then: the number, the keys 0 to 9 and ⌫, and the main button stand as in
"Wiegen" (K41), in the same places, so both read as one kind of sheet; the
phone's keyboard never opens.
And: what stays as today: the kicker, the name, "Rezept: 500 g für 2", −
and +, the presets "Vorhandenes" and "Rezept", visible from the start, the
sentence that the recipe stays, "Übernehmen", and the rule for parts of a
unit ("1/4 Zwiebel").
And: whole numbers only, as today: no comma key; the unit stays beside the
number; at most five digits, as today.
| The sheet shows | I tap                 | Number afterwards                                  |
| --------------- | --------------------- | -------------------------------------------------- |
| 500 g           | 4, 0, 0               | 400 g (the first digit replaces the number shown)  |
| 500 g           | 4, 0, 0, ⌫            | 40 g                                               |
| 500 g           | ⌫                     | empty; "Übernehmen" off, as "Wiegen" with nothing typed (proposal: "Wiegen" always opens empty, so it gives no rule for a number shown) |
| 500 g           | +                     | as today's + gives; a digit after it replaces that number again (proposal) |
| 500 g           | "Rezept"              | the recipe's amount, as today                       |
| 500 g           | 1, 2, 3, 4, 5, 6      | 12345 g (five digits at most)                      |
| 500 g           | 0, 7                  | 7 g (no leading 0, as "Wiegen")                    |
And: pulling it down or back changes nothing.
And: on a phone of 360 x 640, also at text size 2.0, the whole sheet fits
or scrolls, and "Übernehmen" can be reached.
Must not: the phone's keyboard; a digit appended to the number shown
before I typed ("50400"); a comma key.

## Erlaubnis für genaue Wecker beim Kochstart

Exact alarms exist only on Android; there, asking for them opens the system
screen "Alarms & reminders". The timer hint in a cooking step reads "Ohne
Erlaubnis für genaue Wecker kann der Timer ein paar Minuten später klingeln."
with the button "Erlauben".

"Declined" means: the cook came back from that system screen without
allowing exact alarms.

### W1 – Starting to cook asks for exact alarms
Source: user phone report 2026-11-18 ("Es gibt immer noch keine wecker
Berechtigungsabfrage beim start eines kochvorgangs"); PR #981 decision
2026-11-15 (permissions are asked at the start of cooking, not mid-step);
user decision 2026-11-18 ("Nach Ablehnen nie wieder").
Given: an Android phone where exact alarms are not allowed and the cook has
never declined them.
When: I start cooking a recipe.
Then: the system screen for exact alarms opens.
And: this happens at every start of cooking, as long as exact alarms are not
allowed and I have not declined.
And: it does not open in the middle of a step.
Phone only: that the real Android screen "Alarms & reminders" opens.

### W2 – After one decline the start never asks again
Source: user decision 2026-11-18 ("Nach Ablehnen nie wieder").
Given: at a start of cooking the exact alarm screen opened, and I came back
without allowing.
When: I start cooking again, also after the app was closed and opened again.
Then: the exact alarm screen does not open at the start.
And: the timer hint "Ohne Erlaubnis für genaue Wecker kann der Timer ein paar
Minuten später klingeln." with "Erlauben" still stands at the timer.

### W3 – Allowed exact alarms are not asked
Source: user decision 2026-11-18 (ask only while not allowed).
Given: exact alarms are allowed on the Android phone.
When: I start cooking.
Then: the exact alarm screen does not open.

### W4 – The exact alarm ask does not depend on the notification ask
Source: user phone report 2026-11-18; user decision 2026-11-18.
Given: an Android phone where the notification permission was already asked
earlier (allowed or denied, also by an older app version), exact alarms are
not allowed, and I have never declined them.
When: I start cooking.
Then: the exact alarm screen opens (W1).
And: denying notifications does not count as declining exact alarms.

### W5 – The notification permission is asked only once
Source: caller 2026-11-18 (the notification ask stays as built); PR #981
decision 2026-11-15 (asked at the start of cooking).
Given: the notification permission was asked once, at an earlier start of
cooking.
When: I start cooking again.
Then: the notification permission is not asked again.

### W6 – No exact alarm ask on iOS
Source: caller 2026-11-18 (exact alarms are always allowed on iOS).
Given: an iPhone.
When: I start cooking.
Then: nothing about exact alarms is asked.

## Jedes Kochen ist ein eigener Kochvorgang

A cooking ends when it is finished or discarded; its stored cooking is then
gone. A change made offline waits on the device until it is online again.
These criteria fix the finding "queued-update-overwrites-next-cooking-same-id"
(recipe-page sandbox review, sections D and E): the user said yes to fixing it
on 2026-12-04 and picked fix B the same day ("Nimm B").

Fix B: a household keeps one stored cooking per recipe, under the same id as
before ("recipe-<recipe id>"). Every cooking also gets its own generation, a
random value stored in plain text next to the encrypted content when the
cooking is created. A change of a cooking carries the generation of the
cooking it was made on, and the server refuses a change whose generation is
not the stored one. Old stored cookings without a generation and old app
versions that send none keep working (the rules only widen).

Tests: R1b, R2b and R3 run against the Firestore rules emulator
(functions/test/rules/*.rules.ts). R1a, R2a and R4 are Dart tests. R1 as a
whole (two devices, one offline) is Phone only.

The first draft of this section (2026-12-04, fix A: a fresh id per cooking,
a page bound to its cooking's id) was never on master and is replaced by the
criteria below.

### R1 – A waiting change of an ended cooking never changes a later cooking
Source: finding "queued-update-overwrites-next-cooking-same-id"; user
decision 2026-12-04 (fix it); user decision 2026-12-04 ("Nimm B").
Given: the household cooks the recipe "Linsensuppe". Device 1 is offline and
changes that cooking (for example marks a step done or fills a line); the
change waits on device 1.
And: device 2 finishes that cooking (or discards it), then starts
"Linsensuppe" again and fills a line in the new cooking.
When: device 1 comes online and its waiting change is sent.
Then: the new cooking of "Linsensuppe" is unchanged: it keeps what device 2
put in, and nothing of the old cooking appears in it.
And: the waiting change of the ended cooking is refused and not applied
anywhere; the ended cooking does not come back on device 1 or device 2.
And (source: review 2026-12-04, within "Nimm B"): when device 1 already
shows the new cooking and its refused waiting change comes back, the page
keeps showing the stored new cooking. It does not turn it into an unsaved
draft, and no later tap tries to store it anew.
Phone only: two devices, one of them offline with a queued change.

Testable split:

- **R1a (Dart):** a change of a cooking sends the generation of the stored
  cooking it was made on. A cooking read with generation "g1" sends "g1" with
  every change, even when another cooking of the same recipe with generation
  "g2" has been stored since.
- **R1b (rules):** the server refuses a change of a stored cooking that has
  a generation when the change carries a different generation. (Stored
  cookings without a generation: see R3.)

| Stored cooking          | The change carries | Result  |
| ----------------------- | ------------------ | ------- |
| generation "g2"         | generation "g1"    | refused |
| generation "g2"         | generation "g2"    | allowed |
| none (cooking ended)    | generation "g1"    | refused |

### R2 – Every cooking has its own generation, and changes keep it
Source: user decision 2026-12-04 ("Nimm B").

- **R2a (Dart):** starting a cooking stores a new generation with it. Two
  cookings of "Linsensuppe", one finished (or discarded) and the next one
  started, have different generations. Every change of a cooking (fill a
  line, mark a step done, any other change of the cooking) keeps the
  generation it had; only a new start brings a new one, and so does
  "Rückgängig" (see the note below).
- **R2b (rules):** a new cooking may be stored with a generation; the
  generation is stored in plain text next to the encrypted content, and the
  rest stays encrypted as before.

| Write                                         | Result  |
| --------------------------------------------- | ------- |
| new cooking with generation "g1"              | allowed |
| change of a cooking with "g1", carrying "g1"  | allowed |
| change of a cooking with "g1", carrying "g2"  | refused |

Note (caller decision 2026-12-04): "Rückgängig" after "Verwerfen" stores the
cooking again with a new generation, so a waiting change of the discarded
cooking is refused and does not land on the restored one.

### R3 – Old cookings and old app versions keep working
Source: user decision 2026-12-04 ("Nimm B": old documents without a
generation and old app versions that send none keep working; the rules only
widen); caller 2026-12-04 (within "Nimm B": a run without a generation keeps
none; a change may not remove or alter a stored generation).

| Stored cooking   | The write                                   | Result  | Stored generation afterwards |
| ---------------- | ------------------------------------------- | ------- | ---------------------------- |
| no generation    | change without a generation (old app)       | allowed | none                         |
| no generation    | change by the new app (sends none, as read) | allowed | none                         |
| generation "g1"  | change without a generation (old app)       | allowed | "g1", unchanged              |
| none             | new cooking without a generation (old app)  | allowed | none                         |
| generation "g1"  | change that removes the generation          | refused | "g1", unchanged              |
| generation "g1"  | change that sets generation "g2"            | refused | "g1", unchanged              |

Note: an old app that sends no generation is not protected; its waiting
change can still land on a later cooking. Likewise, a cooking stored
without a generation (started on the previous app version) stays unprotected
even when the new app changes it, because it keeps having none. R1 holds only
for cookings that have a generation and for app versions that send it.

### R4 – Opening a recipe opens the household's one cooking of it
Source: user decision 2026-12-04 ("Nimm B": the id stays, a household still
has one cooking per recipe, and "Zuweisen" finds it by that id).
Given: the household's stored cookings as in the table.
When: I open "Zuweisen" for "Linsensuppe".
Then: the cooking in the right column opens; a stored cooking opens with what
was already filled in, and no second cooking of "Linsensuppe" is started.

| Stored cookings of the household          | Opening "Linsensuppe" opens                  |
| ----------------------------------------- | -------------------------------------------- |
| none                                      | a new draft, id "recipe-<recipe id>"         |
| one of "Linsensuppe", with a generation   | that cooking                                 |
| one of "Linsensuppe", without a generation (older app version) | that cooking            |
| one of "Chili" only                       | a new draft, id "recipe-<recipe id>"         |

## Names show whole (look, #1063)

### K19 (Look) – The title of "Zuweisen" shows the whole recipe name
K19 (Look): The top bar of "Zuweisen" shows the name of the recipe in full, wrapping at word boundaries over as many lines as it needs, with no "…". Source: User 2026-12-17, "A: ganz zeigen" (phone test #1063, finding: the recipe name in the title is cut).

### K20 (Look) – In the cards of "Zuweisen" a number and its unit never split
K20 (Look): In the ingredient cards of "Zuweisen", every label and button that holds an amount keeps the number and its unit on one line, at any text size (also 1.3 and 2.0). The text around the amount may wrap at word boundaries; the amount itself, such as "250 g", never splits. This covers "Nur … nehmen", "… kaufen", "Es fehlen …", "… da", "nur … da", "Nur …" and the line "<Name> · … da".
| Text in the card       | Allowed break                       | Must not                     |
| ---------------------- | ----------------------------------- | ---------------------------- |
| Nur 250 g nehmen       | "Nur 250 g" / "nehmen"              | "Nur 250" / "g" / "nehmen"   |
| 150 g kaufen           | "150 g" / "kaufen"                  | "150" / "g kaufen"           |
| Es fehlen 1,5 kg       | "Es fehlen" / "1,5 kg"              | "Es fehlen 1,5" / "kg"       |
| 400 ml da              | none needed, or "400 ml" / "da"     | "400" / "ml da"              |
| 500 g Haferflocken da  | "500 g" / "Haferflocken da"         | "500" / "g Haferflocken da"  |
| 500 g · alles          | "500 g ·" / "alles"                 | "500" / "g · alles"          |
Changed 2026-12-25 (P44): the row "Haferflocken · 500 g da" reads "500 g
Haferflocken da".
Source: User 2026-12-17, "A: ganz zeigen" (rule: number and unit never split); phone test 2026-12-19 (at text size 2.0 the button broke as "Nur 250 / g / nehmen").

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
button on the right; a discarded cooking is saved data, so the safe button
is „Behalten“; no X; scrim and back act like „Behalten“. **Funde**: #323
(„Kochen verwerfen geht ohne
Rückfrage“); #980 phone test 2026-12-17 (Kochmodus „Verwerfen“ without
asking). **Session 2026-12-17**: removing a line or chip inside a running
cooking does not ask (diary RA5, E22). The shared rule is RA1–RA6 in
`lib/features/diary/CRITERIA.md` (section „Rückfrage vor Datenverlust
(gemeinsame Regel)“), the session decisions E21–E33 there. Title
and sentences are a proposal of 2026-12-17 (E30, E32); the user may object.

### D1 – "Verwerfen" asks before a cooking is discarded
Source: Decision A; Funde (#323, #980 phone test 2026-12-17); caller brief
2026-12-17 ("Rückgängig" restores only in part: what the cooking put into
the Vorrat stays gone); proposal 2026-12-17 for title and sentence (E30,
E32), and for the page below (E25). Changed 2026-12-19: Decision Dialog
(confirm dialog, safe button "Behalten").
Given: a cooking of "Linsensuppe" is running, with or without "Kokosmilch"
put into the Vorrat for it by search, barcode or KI.
| Way in                                               | Dialog title         | Deed button  | Sentence                                                                                               | Safe button |
| ---------------------------------------------------- | -------------------- | ------------ | ------------------------------------------------------------------------------------------------------ | ----------- |
| menu (⋮) on "Vorbereiten", "Verwerfen"               | "Kochen verwerfen?"  | "Verwerfen"  | "Wir löschen dieses Kochen; was du nur dafür neu in den Vorrat gelegt hast, löschen wir mit."           | "Behalten"  |
| menu (⋮) on a cooking step, "Verwerfen"              | "Kochen verwerfen?"  | "Verwerfen"  | the same                                                                                               | "Behalten"  |

Then, on the question:
| What I do on the question          | Expected                                                                                     |
| ---------------------------------- | -------------------------------------------------------------------------------------------- |
| tap "Verwerfen"                    | the cooking is discarded and its page closes; "Kochen verworfen" with "Rückgängig", as today  |
| tap "Behalten", the scrim, or back | the cooking stays as it was; "Vorbereiten" or the step stays open                            |
And: "Rückgängig" restores the cooking as today, and what the cooking put
into the Vorrat stays gone, as today; the time and undo of the snackbar
do not change (diary RA3).
Must not: the cooking is discarded before "Verwerfen" in the dialog is
tapped; the sentence promises that "Rückgängig" brings everything back; an
X; a button "OK", "Ja", "Abbrechen" or "Weiter bearbeiten".

## Kochen und Fertig (#321, Paket 2)

Sources of this section (criteria run of package 2, 2026-12-23):

- **Mocks** on the canvas "Kochen und Fertig"
  (https://claude.ai/artifact/7ShQM8fZP9z4g6tWaJBaEa). The clickable
  `Durchlauf` with its boards `W1` to `W8` shows every choice of the user;
  where it differs from the older boards, it wins (caller 2026-12-23).
  Then the chosen older boards: `Main` (row 1, A) with `A-Zutaten`,
  `A-Timer`, `A-14`, `A-Gross`, `A-Wiegen`, then `M-A`, `Utensil`, `S-A`,
  `S-Karte`, `Teilen`. Not chosen, never a source: `B-Balken`, `C-Liste`,
  `M-B`, `S-B`. `Heute` and `S-Heute` show the app before this change.
- **User 2026-12-23**: "Ja, immer Portion" (the word is always "Portion",
  also when the cook fills containers; "Stück" stays); step bar A ("wir
  nehmen an", then "a"; the user uses the old tabs to change the pot while cooking);
  then "das muss nicht fixiert sein sondern einfach links am anfang"
  ("Utensilien" is the first place of the bar and scrolls with it; the
  word stays at large text); Mise en place A ("a gefällt mir"); the end
  screen ("nehmen das hier", board `S-Karte`); through package 1: changes
  while cooking never change the recipe; through package 1 ("Ja, zählt
  nicht"): the answer "Nicht wiegen" beside "Weglassen"; through package 3:
  the area is called "Utensilien", pot tile A.
- **User 2026-12-16** (walk through, #323): swiping left and right changes
  the step, with a step display to jump; a rung timer: "fertig" drücken
  können, "Stopp ist dann doppelt"; the end screen does not say how much
  goes into each container.
- **User 2026-12-05** (#323): "Weglassen" also in the cooking step; the
  switch between step and ingredient list stands at the same place in both
  views, and the list icon confuses; the examples under "Sprechen" and
  "Schreiben" come only after a tap, each with its own examples.
- **User 2026-12-10** (#323): beside "Weglassen" an answer for "kommt rein,
  wird aber nicht gewogen", "im Kochmodus bzw. in der Vorbereitung".
- **Findings 2026-12-22 and 2026-12-23** (#323): "wiegen" in warning red
  looks like an error; "Noch zu wiegen" names ingredients of other steps;
  tile "≈ 40 ml", sheet "Etwa 40 g", the key "40 g" beside the 0 is not
  explained; "Danach in Dosen" half cut off.
- **Proposal 2026-12-23, user may object**: marked so on each criterion
  (decided by the session of package 2 or in this criteria run).

Package 1 writes the criteria for "Als Fassung merken?", for when a cooking
differs from its recipe, and for storing "Nicht wiegen"; package 3 those
for the pot tile, the sheet "Hinzufügen" and the photo question. This
section writes only what the cooking pages do with them. References to
K10–K17 and K27–K29 mean those criteria in this file. "Anders teilen" is in `lib/features/inventory/CRITERIA.md` (K82–K87).

The example recipe, unless a criterion says otherwise: "Hack-Spitzkohl-
Pfanne mit Reis", 4 portions, with the lines "240 g Reis", "800 g
Spitzkohl", "1 Zwiebel", "200 g Möhren", "10 g Öl", "500 g Hack", "2 Zehen
Knoblauch", "2 TL Paprikapulver", "1 TL Kümmel", "40 ml Sojasoße", and
seven steps:
1. "240 g Reis mit 480 ml Wasser aufsetzen."
2. "Spitzkohl in Streifen schneiden, Zwiebel würfeln, Möhren raspeln."
3. "Öl erhitzen und das Hack 8 Minuten krümelig braten."
4. "Zwiebel, Knoblauch, 2 TL Paprikapulver und 1 TL Kümmel zugeben, 2
   Minuten mitbraten."
5. "Spitzkohl und Möhren dazu, 10 Minuten garen."
6. "Mit Sojasoße ablöschen und abschmecken."
7. "Reis unterheben und servieren."
The AI assigned the lines to the steps as on board `W4`: Reis 1 and 7,
Spitzkohl 2 and 5, Zwiebel 2 and 4, Möhren 2 and 5, Öl and Hack 3,
Knoblauch, Paprikapulver and Kümmel 4, Sojasoße 6. "Mit Anleitung" is on.

### K30 – One bar of places replaces the tabs Töpfe · Kochen · Portion
Source: user 2026-12-23 (step bar A; not fixed at the left); user
2026-12-24 after the phone test ("bereitlegen und utensilien villeicht
tauschen?", then "Ja, so beheben": "Bereitlegen" before "Utensilien", as
the cooking goes); user 2026-12-16 (a step display to jump); mocks
`Durchlauf`, `W3`, `A-14`. Which places stay filled: user 2026-12-24
("Ja, so beheben": a step once visited stays filled); the rule below:
proposal 2026-12-24, user may object.
Changed 2026-12-24: the bar began with "Utensilien" ("einfach links am
anfang", 2026-12-23); the newer wish puts "Bereitlegen" first. And only
the places before the current one were filled, so a look at "Utensilien"
from step 3 made 1 to 3 look not visited.
Given: I cook the example recipe and have chosen a pot.
When: I am on any place of the cooking page.
Then: under the top bar stands one bar of places, in this order:
"Bereitlegen", "Utensilien", "1", "2", "3", "4", "5", "6", "7",
"Portionen".
And: there are no tabs "Töpfe", "Kochen" and "Portion" any more.
And: the bar scrolls sideways as one; "Bereitlegen" scrolls away with the
rest and is not fixed at the left.
And: the place I am on is marked. A place I have visited in this cooking
looks filled; a place I have not visited yet looks different.
"Visited" means: every place in the order of K32 up to the furthest
place I reached in this cooking; after the cooking is opened again, at
least every place up to the step it opens on (K38).
| I have been                                        | I am on      | Filled                              | Not visited yet      |
| -------------------------------------------------- | ------------ | ----------------------------------- | -------------------- |
| at Bereitlegen only                                | Bereitlegen  | (none before it)                    | Utensilien, 1 to 7, Portionen |
| up to step 3                                       | step 3       | Bereitlegen, Utensilien, 1, 2       | 4 to 7, Portionen    |
| up to step 3, then tapped "Utensilien"             | Utensilien   | Bereitlegen, 1, 2, 3                | 4 to 7, Portionen    |
| up to step 3, then tapped "Bereitlegen"            | Bereitlegen  | Utensilien, 1, 2, 3                 | 4 to 7, Portionen    |
| up to step 5, then "Zurück" to step 2              | step 2       | Bereitlegen, Utensilien, 1, 3, 4, 5 | 6, 7, Portionen      |
| up to step 3, closed, opened again (K38)           | step 3       | Bereitlegen, Utensilien, 1, 2       | 4 to 7, Portionen    |
| Recipe                              | Places in the bar                           |
| ----------------------------------- | ------------------------------------------- |
| the example, 7 steps                | Bereitlegen, Utensilien, 1 to 7, Portionen  |
| "Lasagne mit zwei Soßen", 14 steps  | Bereitlegen, Utensilien, 1 to 14, Portionen |
| a recipe with 1 step                | Bereitlegen, Utensilien, 1, Portionen       |
And: on a step, the line "Schritt 4 von 7" stays above the sentence
(K39).
And: a screen reader says "Schritt 4" for the place "4" in the bar, not
only the number (proposal 2026-12-23, user may object).
Phone only: whether the marked place is easy to see while cooking.

### K31 – The place I am on scrolls into view
Source: user 2026-12-23 (the current place scrolls into view); mock
`A-14`.
Given: "Lasagne mit zwei Soßen" with 14 steps, a pot chosen.
When: I come to a place by any way: a tap in the bar, the main button,
"Zurück", a swipe, or opening the cooking again.
Then: the place I am on stands wholly inside the visible part of the bar.
| I am on      | Wholly visible in the bar |
| ------------ | ------------------------- |
| Utensilien   | "Utensilien"              |
| step 9       | "9"                       |
| step 14      | "14"                      |
| Portionen    | "Portionen"               |
Phone only: that it scrolls smoothly and stands about in the middle.

### K32 – The order of the cooking: Bereitlegen, Utensilien, the steps, Portionen
Source: user 2026-12-23 (Mise en place after "Kochen" and before the
pots; the order of going is not changed by the order of the bar, caller
2026-12-23); mock `Durchlauf` (button texts, "Zurück"); README (today
"Zurück" on the first step shows the pots).
Given: the example recipe; on "Alles bereit" I tap "Kochen".
Then: the cooking page opens on "Bereitlegen" ("Mise en place", K36).
And the main button goes on:
| I am on                                  | Main button                                 | It leads to   |
| ---------------------------------------- | ------------------------------------------- | ------------- |
| Bereitlegen                              | "Alles liegt bereit"                        | Utensilien    |
| Utensilien, a pot or "Ohne Topf" chosen  | "Weiter · Kochen"                           | step 1 the first time; later the step I was last at (see below) |
| Utensilien, nothing chosen               | "Wähl einen Topf oder „Ohne Topf“", off     | nothing       |
| step 1 to 6                              | "Nächster Schritt"                          | the next step |
| step 7, the last                         | "Fertig · Portionieren"                     | Portionen     |
"Weiter · Kochen" after a step was reached (source: caller 2026-12-23;
today's app remembers the step too; this wins over the `Durchlauf`, which
leads to step 1; proposal 2026-12-23, user may object):
| Before Utensilien I was at                        | On Utensilien I                    | "Weiter · Kochen" leads to |
| ------------------------------------------------- | ---------------------------------- | -------------------------- |
| no step yet (coming from Bereitlegen the first time) | choose "Große Pfanne"           | step 1                     |
| step 4, then tapped "Utensilien"                  | change to "Großer Topf"            | step 4                     |
| step 4, then tapped "Bereitlegen", then "Alles liegt bereit" | change to "Großer Topf" | step 4                     |
| step 4, then tapped "Utensilien"                  | change nothing                     | step 4                     |
| Portionen                                | as today ("Topf wiegen" or "In den Vorrat legen") | as today |
And "Zurück":
| I am on      | "Zurück"                                                       |
| ------------ | -------------------------------------------------------------- |
| Bereitlegen  | none; the arrow in the top bar closes the page, as today       |
| Utensilien   | leads to Bereitlegen                                           |
| step 1       | leads to Utensilien                                            |
| step 4       | leads to step 3                                                |
| Portionen    | leads to step 7                                                |

### K33 – A tap on a place jumps there, also to the pots and back
Source: user 2026-12-23 (a tap jumps; the user uses the old tabs to
change the pot while cooking; "Utensilien" is not fixed, so the way to it
and back may take a scroll); mock `Durchlauf`. Keeping a changed pot
choice when leaving through the bar: proposal 2026-12-23, user may object
(today it is lost).
Given: the example recipe; I chose "Große Pfanne" and am at step 4.
| I do                                                                          | Afterwards                                          |
| ----------------------------------------------------------------------------- | --------------------------------------------------- |
| scroll the bar back where needed, tap "Utensilien"                            | "Worin kochst du?" with "Große Pfanne" chosen        |
| there, choose "Großer Topf" instead, then tap "4" in the bar                  | step 4; the cooking now uses "Großer Topf"           |
| there, choose "Großer Topf", then tap "Bereitlegen"                           | "Mise en place"; the cooking uses "Großer Topf"      |
| there, take "Große Pfanne" away so that nothing is chosen, then tap "4"       | step 4; the cooking still uses "Große Pfanne"        |
| tap "7"                                                                       | step 7                                              |
| tap "Portionen"                                                               | "Fertig gekocht"                                    |
| tap "Bereitlegen"                                                             | "Mise en place"                                     |
And: a pot choice kept by the bar counts as one kept by "Weiter ·
Kochen": "Fertig gekocht" asks for "Großer Topf mit Essen".
And: when the place I want is out of view, a scroll of the bar and a tap
reach it; no other button is needed.
And: two members of the household have the same cooking open (proposal
2026-12-23, user may object; review 2026-12-23):
| Anna, on her phone                             | Ben's open page                                                        |
| ---------------------------------------------- | ---------------------------------------------------------------------- |
| goes back, e.g. from step 4 to "Utensilien"     | stays where it is; while he is on a step, his screen stays on          |
| goes on to a later place                        | follows as today, as long as Ben has not moved his page by hand         |
| (Ben closes the cooking and opens it anew)      | opens on the stored place (K38)                                        |
Phone only: two phones in one household.

### K34 – Before a pot is chosen, the steps and Portionen are locked
Source: proposal 2026-12-23, user may object (as the tabs are today);
mock `Durchlauf` (locked places look faded).
Given: the example recipe; this cooking has no pot choice yet (neither a
pot nor "Ohne Topf" was ever taken on, by "Weiter · Kochen" or by the
bar); I am on "Mise en place" or "Worin kochst du?".
| Place in the bar | Looks  | A tap        |
| ---------------- | ------ | ------------ |
| Bereitlegen      | normal | opens it     |
| Utensilien       | normal | opens it     |
| 1 to 7           | faded  | does nothing |
| Portionen        | faded  | does nothing |
And: as soon as I choose a pot or "Ohne Topf", the steps and Portionen
open on a tap.
And: once a choice was taken on, taking every pot away on "Worin kochst
du?" locks nothing; leaving then keeps the choice from before (K33).

### K35 – Swiping changes the step, only between the steps
Source: user 2026-12-16 (swiping left and right changes the step);
proposal 2026-12-23, user may object (only between the steps, nothing
more at the first and the last; the old prototype `Main` swipes on; the
`Durchlauf` follows this rule); mock `Durchlauf`.
Given: the example recipe, a pot chosen.
| I am on                         | I swipe | Afterwards                  |
| ------------------------------- | ------- | --------------------------- |
| step 4                          | left    | step 5                      |
| step 4                          | right   | step 3                      |
| step 1                          | right   | step 1, not Utensilien      |
| step 7                          | left    | step 7, not Portionen       |
| Bereitlegen                     | either  | nothing changes             |
| Utensilien                      | either  | nothing changes             |
| Portionen                       | either  | nothing changes             |
| step 4, view "Zutaten" (K42)    | either  | nothing changes (proposal 2026-12-23) |
And: a swipe on the bar itself only scrolls the bar (proposal
2026-12-23).
And: a step reached by a swipe is marked and in view as after a tap
(K31).
Turning the page (user 2026-12-24 after the phone test, "vielleicht eine
umblätteranimation rein?", then "Ja, so beheben"; which changes slide:
proposal 2026-12-24, user may object):
Changed 2026-12-24: before, the step changed at once, without motion.
| I do                                              | Animations on the phone | Afterwards                                                     |
| ------------------------------------------------- | ----------------------- | -------------------------------------------------------------- |
| swipe left on step 4, finger still down halfway   | on                      | step 4 has moved with the finger, part of step 5 shows beside it |
| let go after that swipe                           | on                      | step 5 slides in and stands on its own                          |
| tap "Nächster Schritt" on step 4                  | on                      | step 4 slides out, step 5 slides in after it                    |
| tap "Zurück" on step 4                            | on                      | step 4 slides out the other way, step 3 slides in               |
| tap "Nächster Schritt" on step 4                  | off                     | step 5 at once, without motion                                  |
| swipe left on step 4                              | off                     | step 5 at once, without motion                                  |
| scroll a long step up or down                     | on or off               | the step scrolls; it never changes                              |
| tap "4" in the bar while on step 1                 | on or off               | step 4, as today (no slide over the steps between)              |
| "Zurück" on step 1, "Fertig · Portionieren" on step 7 | on or off           | Utensilien, Portionen, as today, without the slide              |
And: "Animations off" means the phone's setting that removes animations.
And: while a step slides, the bar already marks the new step (K31).
Phone only: whether the swipe feels right and does not fight with
scrolling; whether the slide looks like turning a page.

### K36 – "Mise en place": all ingredients and all steps on one page
Source: user 2026-12-23 ("a gefällt mir", board `M-A`); user 2026-12-16
("Mise en place – mach es wie Profis": ingredients and instructions to
read, weighing there, then the pot); mocks `Durchlauf`, `W1`. That it
shows at every cooking, without an animation, and which lines show:
proposal 2026-12-23, user may object; user 2026-12-27: the bar reads
"Bereitlegen", the heading stays "Mise en place".
Given: the example recipe; in "Was hast du da?" I set 400 g instead of
500 g Hack and left out "1 TL Kümmel"; on "Alles bereit" I tap "Kochen".
When: "Mise en place" opens.
Then: "Bereitlegen" is marked in the bar.
And: it reads "Mise en place" and "Mach es wie die Profis: Leg alles
bereit und lies einmal durch, was kommt."
And: below stands one tile per ingredient line of this cooking, each line
once ("1 Zwiebel" once, although two steps use it), in the order of the
ingredient list, each with the text, weight and state it has on a step
(K10, K12, K17, K40): "400 g Hack" with "statt 500 g", "1 Zwiebel" with
"≈ 80 g" and "wiegen", "1 TL Kümmel" with "weggelassen" (the `Durchlauf`
shows it; board `W1` leaves it out). Columns, picture, tick and menu:
K78 to K80 (changed 2026-12-25).
And: under "So geht’s" stand all seven steps, numbered 1 to 7, each
sentence exactly as in the recipe (K11).
And: one main button, "Alles liegt bereit", leads to "Worin kochst du?"
(K32).
And: a tap on a tile's picture ticks it (K79); a tap on its text opens
the menu of K80, whose "Menge ändern" opens "Wiegen" (K41). Changed
2026-12-25: before, a tap anywhere on the tile opened "Wiegen", as on a
step.
| Cooking                                 | "Mise en place"                                      |
| --------------------------------------- | ---------------------------------------------------- |
| the first cooking of the recipe         | shows                                                |
| the same recipe cooked again            | shows again                                          |
| a recipe without instructions           | shows, with the tiles and without "So geht’s"         |
| "Mit Anleitung" off on "Alles bereit"   | shows, with "So geht’s"                               |
| free cooking                            | does not exist (K37)                                 |
And: there is no animation.
And: the tip line "Tipp auf eine Zutat oder sag, was du nimmst. Ohne
Wiegen schätzen wir das Gewicht." does not stand on "Mise en place",
because one cannot speak there (proposal 2026-12-23, user may object);
since 2026-12-25 it is gone from the steps too (K10, K85).
Phone only: whether the page reads well at the stove.

### K37 – Without numbered steps the bar shows one place "Kochen"
Source: proposal 2026-12-23, user may object (free cooking has no
Bereitlegen; a recipe without instructions and free cooking show one
place "Kochen" with the ingredient list; the switch "Mit Anleitung" keeps
its effect); README (today "Mit Anleitung" off shows the cooking list,
and its button "Mit Anleitung kochen" turns the steps on).
| Cooking                                             | Places in the bar                          | "Kochen" shows             |
| --------------------------------------------------- | ------------------------------------------ | -------------------------- |
| the example, "Mit Anleitung" on                     | Bereitlegen, Utensilien, 1 to 7, Portionen | (no such place)            |
| the example, "Mit Anleitung" off on "Alles bereit"  | Bereitlegen, Utensilien, Kochen, Portionen | the cooking list, as today |
| a recipe without instructions                       | Bereitlegen, Utensilien, Kochen, Portionen | the cooking list, as today |
| free cooking                                        | Utensilien, Kochen, Portionen              | the cooking list, as today |
And: on the cooking list of the second row, the button shows the words
"Mit Anleitung kochen", not only the book icon (caller 2026-12-23;
proposal 2026-12-23, user may object), and turns the steps on as today; the bar then shows "1" to "7" in the place of
"Kochen", and I am at the step I was last at, or at step 1 when there was
none yet, as K32 says for "Weiter · Kochen" (proposal 2026-12-23, user
may object).
And: "Weiter · Kochen" on Utensilien leads to "Kochen" in these cases,
and "Zurück" on "Kochen" leads to Utensilien.
And: swiping on "Kochen" changes nothing (K35).
And: free cooking begins on "Worin kochst du?", as today.
And: on the cooking list, the row of a left-out line has the button "Doch
dazugeben" in the place of "Wiegen"; it brings the line back at once, as
in K41, and asks which Vorrat item it is where the cooking no longer
knows it; the app never picks one (proposal 2026-12-23, user may object).

### K38 – A cooking opened again opens where it was
Source: proposal 2026-12-23, user may object ("Mise en place" needs no
new stored step; a cooking stored at the pots opens there; older app
versions must still read the cooking).
Changed 2026-12-24 (phone test 2026-12-24, bug; user 2026-12-24, "Ja, so
beheben"): a look at "Utensilien" or "Bereitlegen" during the steps
counted as going back before the steps, so "Weiter" opened "Bereitlegen"
and the card said "Utensilien wählen" with a pot already chosen.
| I left the cooking on                          | Opened again with "Weiter" in the Kochbuch, it opens on | The card under "Läuft" says |
| ---------------------------------------------- | ------------------------------------------------------- | --------------------------- |
| Bereitlegen, before any step was open          | Bereitlegen                                             | as today                    |
| Utensilien, before any step was open           | Bereitlegen                                             | "Utensilien wählen"         |
| step 4                                         | step 4, as today                                        | "Kochen", as today          |
| step 3, then tapped "Utensilien", left there   | step 3                                                  | "Kochen", not "Utensilien wählen" |
| step 3, then tapped "Bereitlegen", left there  | step 3                                                  | "Kochen", not "Utensilien wählen" |
| step 3, on "Utensilien" chose "Großer Topf" too, left there | step 3; the cooking uses both pots (K33)   | "Kochen"                    |
| Portionen                                      | Portionen, as today                                     | as today                    |
And: with a timer running, the card says "Kochen · Timer bis …" as today
in the rows that say "Kochen".
And: an older app version opens a cooking left on Bereitlegen or
Utensilien on its tab "Töpfe".

### K39 – A step: what stands on it and what is gone
Source: mocks `Durchlauf`, `W3`, `A-14` (layout, "2 Min starten",
"Danach: …", what is gone); user 2026-12-05 (the switch with words, at the
same place in both views); findings 2026-12-22 and 2026-12-23 ("wiegen"
in warning red; "Noch zu wiegen" names other steps' ingredients). "Danach:
…" above the buttons, "wiegen" not in the warning colour, "Noch zu wiegen"
gone from the steps, the tip line kept: proposal 2026-12-23, user may
object.
Given: the example recipe at step 4, "1 TL Kümmel" left out.
Then, from top to bottom:
- the line "Schritt 4 von 7" with the switch "Schritt | Zutaten" at its
  right, "Schritt" chosen;
- the sentence exactly as in the recipe (K11);
- the tiles "1 Zwiebel" (≈ 80 g, wiegen), "2 Zehen Knoblauch" (≈ 6 g,
  wiegen), "2 TL Paprikapulver" (≈ 10 g, wiegen), "1 TL Kümmel"
  (weggelassen);
- the time button "2 Min starten";
- above the buttons: "Danach: Spitzkohl und Möhren dazu, 10 Minuten
  garen.";
- one row: the small microphone button "Sprechen", "Zurück", "Nächster
  Schritt" (K85).
Changed 2026-12-25 (user 2026-12-25, K85): the tip line under the tiles
and "Schreiben" are gone from the step.
| At                                  | Above the buttons                                                          |
| ----------------------------------- | -------------------------------------------------------------------------- |
| step 1                              | "Danach: Spitzkohl in Streifen schneiden, Zwiebel würfeln, Möhren raspeln." |
| step 6                              | "Danach: Reis unterheben und servieren."                                    |
| step 7, the last, a pot chosen      | "Danach: Essen wiegen und in Portionen teilen."                             |
| step 7, the last, "Ohne Topf"       | "Danach: In Portionen teilen." (nothing is weighed; caller 2026-12-23, proposal 2026-12-23, user may object) |
| step 9 of "Lasagne mit zwei Soßen"  | "Danach: Mit Salz und Muskat abschmecken."                                  |
And: before the last step, the text after "Danach:" is the next step's
sentence as in the recipe (K11).
And: with other portions than the recipe's, the hint of K29 stands above
the sentence as before (mock `A-14`).
And: the screen still stays on while cooking.
And: every step of the view "Schritt" offers a free timer, also a step
whose sentence names no time (source: user 2026-12-24 after the phone
test, "timer vielleicht raus holen, dass man ihn immer starten kann obwohl
nichts in der anleitung steht", then "Ja, so beheben"):
| At                        | Free timer | Its own time button |
| ------------------------- | ---------- | ------------------- |
| step 2 (no time named)    | yes        | none                |
| step 4 ("2 Minuten")      | yes        | "2 Min starten"     |
| step 5 ("10 Minuten")     | yes        | "10 Min starten"    |
And: the free timer asks for the time with the same input as the button
"Timer" under "Zutaten" (K42); after I set 5 minutes, the timer runs in
the timer row of K43 as a timer started there does, and counts down from
5:00.
And: the free timer starts beside a running timer of the step as the
button under "Zutaten" does today (proposal 2026-12-24, user may object).
Where the free timer sits: K58; how the timers look: K57; its name and
its sheet: K68.
And: what this list does not name stays as it is: the timer hint with
"Erlauben" (W2) and the menu with "Verwerfen" (D1). The line "Gehört: …"
goes when I go to another place (K56).
Must not, on a step: "Noch zu wiegen" with its chips; "Bildschirm bleibt
an"; the list icon; examples before a tap on "Sprechen" (K44); "Tipp auf
die Zeit startet einen Timer."; "Schreiben"; the tip "Tipp auf eine Zutat
oder sag, …".
And (Look): "wiegen" on a tile is not in the warning colour; it stands in
the colour of the other small text on the tile.
And: "Noch zu wiegen" in "Ansehen" on Portionen stays as today; only the
steps lose it.
Phone only: that the screen stays on.

### K40 – A line set to "Nicht wiegen" says "nicht gewogen"
Source: user 2026-12-23 through package 1 ("Ja, zählt nicht": "Nicht
wiegen" beside "Weglassen"; the line stays in the recipe and the steps,
takes nothing from the Vorrat, counts in no nutrition, its row says
"zählt nicht mit"); caller 2026-12-23 (what our pages show).
Given: the example recipe; I answered "Nicht wiegen" for "2 TL
Paprikapulver", in "Vorbereiten" or in "Wiegen" (K41).
| Where                               | "2 TL Paprikapulver" shows                                                   |
| ----------------------------------- | ---------------------------------------------------------------------------- |
| its tile at step 4                  | "2 TL Paprikapulver" and "nicht gewogen · ≈ 5 g" once estimated, "nicht gewogen" before (P43); never "wiegen" |
| its tile on "Mise en place"         | the same                                                                     |
| its row in the view "Zutaten" (K42) | "nicht gewogen · ≈ 5 g · Schritt 4" ("nicht gewogen · Schritt 4" before the estimate), no button "Wiegen" |
| "Ansehen" on Portionen              | among the estimated lines, "nicht gewogen · ≈ 5 g", not under "Noch zu wiegen" |
Changed 2026-12-25 (P43, coordinator, user may object): the tile said "no
weight"; it now shows the assumed weight once the estimate has one.
And: the sentence of step 4 still names it as in the recipe (K11).
Changed 2026-12-25 (user on the phone, P43): the state word was "zählt
nicht mit" and the line counted in no nutrition; now it counts with its
estimate ("≈") and reads "nicht gewogen". No line starts this way by
itself any more (Salz, Pfeffer, Zucker, Wasser and a Prise start open,
P31 retired).
Changed 2026-12-26 (P28, user "abziehen"): a line on a food I chose keeps
it with "Nicht wiegen" and takes what it needs from it; "takes nothing
from the Vorrat" above holds only for a line without such a food.
And: "Doch wiegen" in the menu of "Bereitlegen" and in "Optionen" of
"Wiegen" takes "Nicht wiegen" back (K80, K81).
Must not: the line listed anywhere as still to weigh.

### K41 – "Wiegen" says the estimate in the tile's unit and offers "Weglassen" and "Nicht wiegen"
Source: finding 2026-12-23 (tile "≈ 40 ml", sheet "Etwa 40 g"; the key
"40 g" beside the 0 is not explained); user 2026-12-05 ("Weglassen" also
in the cooking step); user 2026-12-10 ("Nicht wiegen" beside
"Weglassen", also in the Kochmodus); user 2026-12-23 through package 1
(changes while cooking never change the recipe); mocks `Durchlauf`, `W5`.
That "Nicht wiegen" stands in this sheet, how a left-out line comes back
("Doch dazugeben", as the `Durchlauf` shows), and the text for a line
without an estimate: proposal 2026-12-23, user may object.
Given: the example recipe at step 4; I tap the tile "1 Zwiebel" (≈ 80 g,
wiegen).
Then: the sheet "Wiegen" opens with the line's picture, "1 Zwiebel" and
"Wiegen ist freiwillig. Sonst rechnen wir mit ≈ 80 g."
And: below stand the number in g, the keys 0 to 9 and ⌫ and the main
button. "Austauschen" (added 2026-12-26), "Nicht wiegen" and "Weglassen"
(or "Doch dazugeben") stand behind the button "Optionen" at the top (K81), no longer under the keypad
(changed 2026-12-25; user 2026-12-25 for "Optionen"; proposal 2026-12-25,
user may object, that they stand only there).
And: the title is the line's text without a bracket at its end (K82):
"300 g Paprikaschote(n), rote", not "… (klein gewürfelt)".
And: there is no key with the estimate beside the 0.
| Line, tile                                            | Second line of the sheet                                  |
| ----------------------------------------------------- | --------------------------------------------------------- |
| "1 Zwiebel", "≈ 80 g"                                 | "Wiegen ist freiwillig. Sonst rechnen wir mit ≈ 80 g."     |
| "2 EL Sojasoße" on a food kept in ml, "≈ 30 ml"       | "Wiegen ist freiwillig. Sonst rechnen wir mit ≈ 30 ml."    |
| "40 ml Sojasoße" on a food kept in ml, its amount exact, no "≈" | "Hast du mehr oder weniger genommen?"           |
| "400 g Hack", its weight known, no "≈"                | "Hast du mehr oder weniger genommen?"                     |
| "2 TL Paprikapulver", "nicht gewogen" (by "Nicht wiegen", K40) | "Wie viel hast du genommen?" (proposal 2026-12-23, user may object) |
| "Salz", "nicht gewogen" (by "Nicht wiegen"; since 2026-12-25 no line starts so by itself, P43) | "Wie viel hast du genommen?" (proposal 2026-12-23, user may object) |
| "Petersilie", "Gewicht fehlt"                         | "Wie viel hast du genommen?" (no amount to compare with; caller 2026-12-23, wins over the `Durchlauf`; proposal 2026-12-23, user may object) |
| I type      | Main button          |
| ----------- | -------------------- |
| nothing yet | "Übernehmen", off    |
| 9, 2        | "92 g übernehmen"    |
| 9, 2, ⌫     | "9 g übernehmen"     |
| In the sheet I                    | Afterwards                                                                 |
| --------------------------------- | -------------------------------------------------------------------------- |
| type 92 and tap "92 g übernehmen" | the line weighs 92 g; its tile shows it as K10 and K14 say                  |
| tap "Optionen", then "Weglassen"  | the sheet closes; the tile shows "weggelassen"; the meal does not count the line; it takes nothing from the Vorrat at "In den Vorrat legen" |
| tap "Optionen", then "Nicht wiegen" | the sheet closes; the tile shows "nicht gewogen" (K40, P43)               |
| close it                          | nothing changes                                                            |
And: a tap on the tile of a left-out line opens the sheet; its "Optionen"
offer "Doch dazugeben" in the place of "Weglassen"; "Doch dazugeben"
brings the line back as it was before it was left out.
And: where the cooking no longer knows the Vorrat item the line had
before, "Doch dazugeben" asks which one it is ("Welches nimmst du?"); the
app never picks one (proposal 2026-12-23, user may object; the rule that
the app never picks a Vorrat item).
"The cooking still knows the item" means, here and in K37, K42: the
cooking page has stayed open since the cook's own pick was dropped, and
it remembers that pick as "Rückgängig" does; nothing of it is stored
(the stored line has no pick, package 1's P28), and the app picks
nothing. After the page was closed and opened again, the cooking knows
no item, and "Welches nimmst du?" asks (proposal 2026-12-23, user may
object).
And: "Doch dazugeben" brings back only what the line had when it was
last left out. When the line got another item in between, or was left
out elsewhere (on "Portionen", in "Vorbereiten"), the earlier item is not
brought back silently; "Welches nimmst du?" asks instead (proposal
2026-12-23, user may object).
And: a tap on the tile of a line that says "nicht gewogen" (by "Nicht
wiegen"; changed 2026-12-25, P43) opens this sheet too: with "Wie viel
hast du genommen?", the number and the main button; its "Optionen" offer
"Austauschen", "Doch wiegen" in the place of "Nicht wiegen", and
"Weglassen" (K80, K81;
proposal 2026-12-23, user may object).
And: on that sheet, a weight typed and taken over makes the line count
again with that weight, and its tile shows the weight (source: package
1's plan 2026-12-23, "wiegt oder wählt man danach etwas, zählt die Zeile
wieder", and its P28; proposal, user may object).
And: when the cooking knows no Vorrat item for such a line ("Salz" set to
"Nicht wiegen" before any pick), "Welches nimmst du?" asks right after the weight is taken
over (proposal 2026-12-23, user may object):
| Line                                         | I take over 5 g, then             | Afterwards                                                        |
| -------------------------------------------- | --------------------------------- | ----------------------------------------------------------------- |
| "Salz", "Nicht wiegen", never picked         | pick "Meersalz", an item kept in g or with a pack size | the line counts with 5 g of "Meersalz"                |
| "Salz", "Nicht wiegen", never picked         | pick "Meersalz", an item counted in packs with no pack size | the tile shows "5 g"; "In den Vorrat legen" waits, and the page says "Salz: anderes Lebensmittel wählen oder entfernen" |
| "Salz", "Nicht wiegen", never picked         | close the question without a pick | nothing changes: "nicht gewogen"; "In den Vorrat legen" never waits for it |
| "2 TL Paprikapulver", "Nicht wiegen" on my own pick that takes something | (no question) | the line counts with 5 g of my own pick, which it kept (P28); a pick with "Gewicht fehlt" went with "Nicht wiegen" (P28, P43), so there the question asks, as for a line never picked |
| the same, the cooking page closed and opened again since "Nicht wiegen" | (no question) | the same: the pick stayed with the line (P28; changed 2026-12-26, user "abziehen"; before, the question asked) |
And: in the row with the pack item and no pack size, nobody knows how much
of a pack 5 g are, so the 5 g are not left out without a word (before, they
were missing silently). Each of these lets me finish: another food for the
line ("Welches nimmst du?", an item kept in g or with a pack size), "Nicht
wiegen", "Weglassen", or removing the line; then "In den Vorrat legen" no
longer waits for it and the text is gone (proposal 2026-12-24, user may
object).
And: a line that nobody weighed ("Salz", "etwas Öl", "nicht gewogen")
never makes "In den Vorrat legen" wait, whatever its item is counted in
(proposal 2026-12-24, user may object).
And: the app picks no item itself.
And: "Weglassen" and "Nicht wiegen" hold for this cooking only: after "In
den Vorrat legen" the recipe still has "1 Zwiebel" as before.
And: the same sheet opens from "Menge ändern" in the menu of a tile on
"Mise en place" (K36, K80) and from "Wiegen" in the view "Zutaten" (K42).
Must not: "Etwa 80 g"; an estimate in g for a tile that says ml; the
recipe loses or changes a line by "Weglassen" or "Nicht wiegen".

### K42 – The switch "Schritt | Zutaten" stays in place; the list names the steps
Source: user 2026-12-05 (the switch stands at the same place in both
views; the list icon confuses); mocks `W4`, `A-Zutaten`, `Durchlauf`.
That a line no step uses is found here: proposal 2026-12-23, user may
object.
Given: the example recipe at step 4, "1 TL Kümmel" left out, 400 g Hack
instead of 500 g.
When: I tap "Zutaten" in the switch.
Then: the line above reads "10 Zutaten", and the switch stands at the
same place as on the step, with "Zutaten" chosen.
And: the list shows every line of this cooking with its amount and name,
and under it its state and the steps that use it:
| Row                                    | Under it                       | Button              |
| -------------------------------------- | ------------------------------ | ------------------- |
| 240 g Reis                             | Schritt 1, 7 (`W4` shows "Schritt 1"; the example also gives step 7, as its tiles do) | none |
| 800 g Spitzkohl                        | Schritt 2, 5                   | none                |
| 1 Zwiebel                              | ≈ 80 g · Schritt 2, 4          | Wiegen              |
| 400 g Hack                             | statt 500 g · Schritt 3        | none                |
| 2 Zehen Knoblauch                      | ≈ 6 g · Schritt 4              | Wiegen              |
| 1 TL Kümmel                            | weggelassen · Schritt 4        | Doch dazugeben      |
| a line no step uses, "1 Prise Muskat"  | its state only, no "Schritt"   | as its state needs  |
And: a tap on "Schritt" shows step 4 again; the bar marks "4" all the
time.
And: the bar and the foot row ("Sprechen" as a microphone, "Zurück",
"Nächster Schritt", K85) stay as on the step, and the bar keeps "1" to
"7": the view "Zutaten" is not "Mit Anleitung" off (K37).
And: the first row of the list is "Zutat dazu" (K86; changed 2026-12-25).
And: lines said or typed while cooking stand in the list too.
And: "Doch dazugeben" on the row of a left-out line brings the line back
at once, as in the sheet "Wiegen" (K41), and asks which Vorrat item it
is where the cooking no longer knows it (proposal 2026-12-23, user may
object).
And: the row of a line that says "nicht gewogen" has no button
"Wiegen" (K40); a tap on its text does nothing new (proposal 2026-12-23,
user may object).
And: under the last ingredient of the list stands the button "Timer". It
opens the same timer sheet as the button "Timer" on the cooking list, and
the timer then runs in the timer row of K43 (proposal 2026-12-23, user may
object: without the list icon, this keeps a free timer one tap away while
the guide is on). The view "Schritt" has a free timer too (K39).
Changed 2026-12-24 (user 2026-12-24, "Ja, so beheben"): before, a step
itself had only its own time buttons ("2 Min starten").
Must not: the list icon; the switch at another place than on the step.

### K43 – A rung timer has one button "Fertig"
Source: user 2026-12-16 ("fertig" drücken können, "Stopp ist dann
doppelt"); mocks `W6`, `Durchlauf`.
Given: at step 4 I tapped "2 Min starten".
| Timer    | The timer row shows                         | Buttons            |
| -------- | ------------------------------------------- | ------------------ |
| counting | "Schritt 4" and the time left, e.g. "1:42"  | "+1 Min", "Stopp"  |
| rung     | "Schritt 4" and "Zeit ist um"               | "+1 Min", "Fertig" |
| On the rung timer I | Afterwards                                                        |
| ------------------- | ----------------------------------------------------------------- |
| tap "Fertig"        | the timer row is gone and the alarm stops, as "Stopp" did before   |
| tap "+1 Min"        | the timer counts one more minute, as today                         |
And: after "Fertig", "2 Min starten" starts a new timer.
And: from the moment the row says "Zeit ist um", "+1 Min" looks and works
as a button that can be tapped; it is never grey or locked for a moment
(second phone test 2026-12-24: grey for about a second, then it worked;
proposal 2026-12-24, user may object).
Must not, on a rung timer: "Stopp"; the word "fertig" beside "Fertig".

### K44 – Examples show only after a tap on "Sprechen" or "Schreiben"
Source: user 2026-12-05 (the example line comes only after a tap on
"Sprechen"; "Schreiben" gets its own examples); mocks `W6`, `Durchlauf`
(texts, a second tap hides them). The cooking list: proposal 2026-12-23,
user may object.
Given: the example recipe at step 4.
| I do                   | Shows                                                                                   |
| ---------------------- | --------------------------------------------------------------------------------------- |
| nothing                | no examples                                                                             |
| tap "Sprechen"         | the microphone stands in the accent colour; above the foot row "Sag zum Beispiel „weiter“, „Timer 5 Minuten“ oder „200 g Reis“." |
| tap "Sprechen" again   | no examples; we stop listening                                                          |
| tap "Zutat dazu" in the view "Zutaten" (K86) | the typing opens with "Schreib zum Beispiel „200 g Reis“ oder „3 EL Öl“."    |
Changed 2026-12-25 (K85): "Sprechen" is a small microphone button on a
step; while we listen, it stands in the accent colour instead of reading
"Wir hören zu", and the examples stand above the foot row. On a step there
is no "Schreiben"; the typing opens from "Zutat dazu".
And: on the cooking list ("Kochen", K37) the examples also show only
after the tap; their text there is the one the list has today.
And: on the cooking list, which keeps its word buttons (K85), the button
reads "Wir hören zu" while we listen, without "…" (proposal 2026-12-23,
user may object).
Must not: an example that takes something away ("- 100 g Mais"), while
typing cannot do that.

### K45 – "Worin kochst du?" without "Danach in Dosen"
Source: user 2026-12-23 ("Ja, immer Portion"; the area is "Utensilien";
pot tile A of package 3); finding 2026-12-23 ("Danach in Dosen" half cut
off, "Großer Plastikbe…" cut); mocks `W2`, `Utensil`, `Durchlauf`.
Given: the example recipe; the Utensilien hold "Große Pfanne" (empty 1077
g), "Großer Topf" (1586 g), "Großer Plastikbehälter" (89 g) and "Weiße
Schüssel" (646 g).
When: I am on "Utensilien".
Then: it reads "Worin kochst du?" and "Wir ziehen das leere Gewicht
später ab, damit deine Portionen stimmen."
And: the pots stand as package 3's tiles (repinw/yamt#1117, U16 and U19 on
its branch): a square photo with round corners and no frame of its own,
name and weight under it, the pot icon without a photo.
And: the tiles stand two in a row, at every text size (caller 2026-12-24, as
this criterion said before; U20's three columns hold only on the page
"Utensilien").
And: all names on the step have the same text size, and each shows in full,
broken only between words (package 3's U24, caller 2026-12-24).
Changed 2026-12-24 (caller 2026-12-24, package 3 #1117: the tile lost its
frame): before, this said only "a chosen pot is marked".
| Pot                          | Chosen | Tile shows                                            | Screen reader         |
| ---------------------------- | ------ | ----------------------------------------------------- | --------------------- |
| "Große Pfanne", with a photo | yes    | a ring around the photo and a check mark on it        | reads it as chosen    |
| "Großer Topf", no photo      | yes    | a ring around the pot icon's square and a check mark  | reads it as chosen    |
| "Weiße Schüssel"             | no     | no ring, no check mark                                | reads it as not chosen |
And: when two pots are chosen (two meals, K47), both show ring and check
mark at once.
And: the check mark stands on the top right corner of the square, and ring
and check mark are in the app's accent colour (proposal 2026-12-24, user
may object).
And: choosing or un-choosing moves no tile and changes no tile's size.
And: below stand "Ohne Topf" and "Hinzufügen", then the main button
(K32). With more than four utensils, K54 shortens the tiles.
And: "Großer Plastikbehälter" stands whole (package 3's tile).
And: on the recipe page, the status of a cooking stored at the pots says
"Utensilien wählen", not "Töpfe wählen" (user 2026-12-23: the area is
called "Utensilien" everywhere).
Must not: "Danach in Dosen" or any other choice of containers; "Dose" or
"Dosen" in a text of the cooking about its meal.
Phone only: how the tiles look with real photos; that ring and check mark
are easy to see on a photo, light and dark.

### K46 – A cooking begun with "Danach in Dosen" reads "Portion"
Source: user 2026-12-23 ("Ja, immer Portion"); proposal 2026-12-23, user
may object (a cooking begun before reads "Portion" everywhere).
Given: a cooking of the example recipe begun on an older app version with
"Danach in Dosen", not finished yet; it gives 4 portions of 473 g.
When: I open it in the new app and finish it.
| Where             | Reads                                                   |
| ----------------- | ------------------------------------------------------- |
| "Fertig gekocht"  | "Wie viele Portionen sind es?", "Pro Portion: 473 g"     |
| the end screen    | "In jede Portion kommen", "4 Portionen · je 488 kcal" (K47) |
| the Vorrat        | the meal with 4 portions                                 |
Must not: "Dose", "Dosen" or "pro Dose" for this meal anywhere.

### K47 – The end screen says the grams per portion, large
Source: user 2026-12-23 ("nehmen das hier", board `S-Karte`); user
2026-12-16 ("Sagt gar nicht wie viel ich in die Dose packen soll"); mocks
`W7`, `Durchlauf` ("≈" while the pot is not weighed); macros in the fixed
macro colours (diary R8); the order kcal, fat, carbs, protein: user
2026-12-23 ("Fett, Kohlenhydrate und Eiweiß sollen appweit in der
reihenfolge stehen"), which wins over the mocks, where protein stands
first. No grams without a weight, one portion, pieces, several meals:
proposal 2026-12-23, user may object.
Given: the example recipe, cooked in "Große Pfanne", the pot weighed with
the food; the meal is 1892 g with 1952 kcal, 64 g fat, 208 g carbs and
136 g protein, in 4 portions.
When: I tap "In den Vorrat legen".
Then, from top to bottom: "In jede Portion kommen", "473 g" large, "4
Portionen · je 488 kcal", "16 g Fett", "52 g Kohlenhydrate" (where
there is room, else "52 g Kohlenh.", K65), "34 g Eiweiß"
with the numbers in the fixed macro colours, "Hack-Spitzkohl-Pfanne mit
Reis liegt jetzt im Vorrat.", at most one card (K48), "Jetzt essen" and
"Zum Kochbuch".
| Case                                                              | Shows                                                                     |
| ----------------------------------------------------------------- | ------------------------------------------------------------------------- |
| the pot weighed                                                   | "473 g"                                                                   |
| the weight only estimated ("Fertig gekocht" said "Pro Portion: ≈ 473 g") | "≈ 473 g"                                                          |
| no weight known at all                                            | no "In jede Portion kommen" and no grams; it begins with "4 Portionen · je 488 kcal" |
| 1 portion                                                         | "In die Portion kommen", "1.892 g" large, "1 Portion · 1.952 kcal" (caller 2026-12-23; proposal 2026-12-23, user may object) |
| a meal in pieces ("Ohne Topf"), 6 pieces                          | no grams; "6 Stück · je 325 kcal"; "6 Stück Hack-Spitzkohl-Pfanne mit Reis liegen jetzt im Vorrat." as today |
| two pots, two meals                                               | one block per meal, in the order of the pots, each with its own name, grams, count, kcal and macros |
| free cooking saved as a recipe                                    | also "Das Rezept steht jetzt auch im Kochbuch.", as today                   |
And: grams and kcal are whole numbers in the number format of the
locale ("1.892 g"); the macros are whole grams.
And: "Jetzt essen" opens the Vorrat page of the first meal, as today.
And: the boards `W7`, `S-A` and `S-Karte` have no title "Guten Appetit";
the screen has none.
Must not: "Dose", "Dosen", "pro Dose"; grams only on the eat page.
Phone only: that the grams read from a step away.

### K48 – At most one card on the end screen
Source: user 2026-12-23 ("nehmen das hier", board `S-Karte`: at most one
card, the version first, else the photo question); caller 2026-12-23
(package 1 writes the version card and when a cooking differs, package 3
the photo question); mocks `W7`, `S-Karte`; orchestrator and package 3,
2026-12-24 (each card lands with its own package).
Changed 2026-12-24: package 2 lands without any card on the end screen.
"Als Fassung merken?" comes with package 1 and the photo question with
package 3, each with its own landing. Until then the end screen of this
package shows no card in every row below; a missing card is not a fault of
package 2. The table is the rule those packages follow when they add their
card.
| The cooking differs from the recipe (package 1) | The recipe has a photo of its own | Card                            |
| ----------------------------------------------- | --------------------------------- | ------------------------------- |
| yes (400 g Hack instead of 500 g, no Kümmel)    | no                                | "Als Fassung merken?"           |
| yes                                             | yes                               | "Als Fassung merken?"           |
| no                                              | no                                | the photo question (package 3)  |
| no                                              | yes                               | none                            |
And: the card stands under "… liegt jetzt im Vorrat." and above "Jetzt
essen" and "Zum Kochbuch", inside the screen, not as a sheet.
And: "Jetzt essen" and "Zum Kochbuch" stay where they are, with or
without a card.
Must not: two cards at once.

### K49 (Look) – The bar, the step and the end screen at large text
K49 (Look): At text scale 1.3 and 2.0, also 320 wide, every place in the bar shows its whole word ("Utensilien", "Bereitlegen", "Portionen") or number, nothing cut and no "…"; the bar scrolls instead. The switch "Schritt | Zutaten" stays whole and may move under "Schritt 4 von 7". "Danach: …", the examples of K44, the timer row of K43 and the end screen of K47 wrap and are never cut; "473 g" never splits. Must not: the pot icon in the place of "Utensilien". Source: user 2026-12-23 ("das muss nicht fixiert sein sondern einfach links am anfang"; the word stays, caller 2026-12-23); mock `A-Gross`; the rule that a number and its unit never split (K20, K27). Phone only: how it looks at the user's own text size.

### K51 – A said or typed weight finds the line of exactly that name, also one that does not count
Source: orchestrator 2026-12-23, finding of this package (today "5 g
Salz" said while cooking makes a new line without a Vorrat item when the
recipe's "Salz" does not count, and that line blocks "In den Vorrat
legen"); the rule that the app never picks a Vorrat item; no word lists
(user rule); proposal 2026-12-23, user may object.
Rule, by "Sprechen" and by "Schreiben" alike, for an amount in g, kg, ml
or l:
- When exactly one line of this cooking has the said food as its name,
  that line is meant, at any step, also when it says "nicht gewogen" or
  "weggelassen".
- "Has the said food as its name" means: the line's food name, without
  its amount and measure, is the same word or words as the said food, not
  case sensitive. No similar name and no word list counts: "Salz" is not
  "Meersalz", and not the line "Salz, Pfeffer".
- Such a line comes before a line with a similar name.
- If that line says "nicht gewogen" or "weggelassen", it is weighed as
  if I had typed the weight
  in the sheet "Wiegen" (K41): the open cooking page takes the item it
  knows from before (K41), else "Welches nimmst du?" asks; with a pick the
  line counts with that weight; closed without a pick, nothing changes and
  no new line comes.
- If that line counts already (with or without its item), a said weight
  lands on it as today (K13; a second one adds up).
- No line, or several lines with that very name: everything stays as
  today, also how a similar name finds a line (K13), and the new line when
  nothing fits.
- Spoons and other measures ("1 TL Salz") stay as today (K13).
- The recipe does not change.
| Lines of this cooking                              | I say or type        | Afterwards                                                                 |
| -------------------------------------------------- | -------------------- | -------------------------------------------------------------------------- |
| "1 Prise Salz", "nicht gewogen" ("Nicht wiegen" before any pick), no item | say "5 g Salz" | "Welches nimmst du?" asks; pick "Meersalz" (kept in g or with a pack size): the line counts with 5 g of it; no new line; a pack item with no size waits as in K41 |
| the same                                           | type "5 g Salz"      | the same as said                                                           |
| the same                                           | say "5 g Salz", close the question without a pick | nothing changes: "nicht gewogen"; no new line; "In den Vorrat legen" does not wait for it |
| "1 Prise Salz", "Nicht wiegen" on my own pick that takes something (also after the cooking page was closed and opened again) | say "5 g Salz" | no question; the line counts with 5 g of my pick, which it kept (K41, P28); a pick with "Gewicht fehlt" went with "Nicht wiegen" (P28, P43), so there "Welches nimmst du?" asks as in the first row |
| "Salz" twice (two lines "1 Prise Salz" and "1 TL Salz") | say "5 g Salz"  | as today                                                                  |
| "1 Prise Salz" and "1 TL Meersalz"                 | say "5 g Salz"       | the line "1 Prise Salz" is meant, not "Meersalz"                            |
| "Salz, Pfeffer" only                               | say "5 g Salz"       | as today ("Salz, Pfeffer" is not the name "Salz")                           |
| "1 TL Kümmel", "weggelassen"                       | say "3 g Kümmel"     | the line comes back with 3 g, with the item the open page knows, else after "Welches nimmst du?"; closed without a pick, it stays "weggelassen" |
| "1 Prise Salz", "nicht gewogen"                    | say "1 TL Salz"      | as today (a measure, not a weight)                                          |
| no line with "Zimt"                                | say "5 g Zimt"       | as today: a new line "5 g Zimt"                                             |
| "1 Zwiebel", its item "Zwiebel rot" kept in g, weighed 90 g | say "Zwiebel 20 g" | as today: the weights add up, 110 g                                 |
And: the line "Gehört: …" shows as today, and goes when I go to another
place (K56).
Must not: a new line for a said weight when exactly one line has that
name; the app picks an item; the recipe changes.

### K52 – A swapped line carries its new name everywhere while cooking
Source: user 2026-12-23 through package 1 (P11: after "Austauschen" the
line is named after the pick, "Wherever this cooking names the line, it
says "Chinakohl"", for this cooking only; P4 and P7: "statt
Spitzkohl"); K11 (the sentence stays as in the recipe); K13 and K51 (what
a said amount means). Which state shows on a tile, the old name in
speech, and "nein", "Doch dazugeben" and "Rückgängig": proposal
2026-12-24, user may object.
Given: the example recipe; in "Vorbereiten" I swapped "800 g Spitzkohl"
for "Chinakohl" with "Austauschen" (P11).
| Place                                              | Names the line                                                |
| -------------------------------------------------- | ------------------------------------------------------------- |
| its tile on "Mise en place" (K36)                   | "800 g Chinakohl", state "statt Spitzkohl"                    |
| its tile at steps 2 and 5                           | "800 g Chinakohl", state "statt Spitzkohl"                    |
| the sentence of step 2                              | as the recipe wrote it: "Spitzkohl in Streifen schneiden, …" (K11) |
| its row in the view "Zutaten" (K42)                 | "800 g Chinakohl", "statt Spitzkohl · Schritt 2, 5"            |
| the title of "Wiegen" (K41)                         | "800 g Chinakohl"                                             |
| its row and any reason that names it on "Portionen" | "Chinakohl"                                                   |
| what the page says after an action on it            | "Chinakohl"                                                   |
| the recipe after "In den Vorrat legen"              | "800 g Spitzkohl", unchanged                                  |
Which state a tile shows, when several apply (one state per tile, as in
K10):
| The swapped line also                               | State on the tile                                 |
| --------------------------------------------------- | ------------------------------------------------- |
| nothing else                                        | "statt Spitzkohl"                                 |
| has an estimated weight ("≈ …")                     | "statt Spitzkohl"; the "≈" stays on the weight line, as for "statt 2 EL" in K10 |
| was set to another amount, 600 g                    | "600 g Chinakohl", state "statt 800 g Spitzkohl" (as P7) |
| "2 EL Mayonnaise" swapped for "Remoulade", then I said "3 EL Remoulade" | "3 EL Remoulade", state "statt 2 EL Mayonnaise" |
| is "weggelassen"                                    | "weggelassen"                                     |
| says "nicht gewogen" (P43)                          | "nicht gewogen"                                   |
| was swapped in free cooking (P26)                   | no "statt …"                                      |
By "Sprechen" and "Schreiben":
| Lines of this cooking                                  | I say or type        | Afterwards                                                     |
| ------------------------------------------------------ | -------------------- | -------------------------------------------------------------- |
| "800 g Chinakohl", "statt Spitzkohl"                   | "750 g Chinakohl"    | this line is meant (K51; it counts, so as today in K13)         |
| the same                                               | "750 g Spitzkohl"    | this line is meant too, because the sentence still says "Spitzkohl" |
| the same, and another line "200 g Spitzkohl"           | "750 g Spitzkohl"    | the line "200 g Spitzkohl" is meant, not the swapped one        |
| the same, and another line "Chinakohl"                 | "750 g Chinakohl"    | as K51 with two lines of that name: as today                    |
| "800 g Chinakohl", "statt Spitzkohl"                   | "nein" after a said amount | the line goes back to before that amount, still "Chinakohl"   |
And: "Doch dazugeben" (K41, K42) and "Rückgängig" bring the line back
swapped, as "800 g Chinakohl" with "statt Spitzkohl".
And: "Hab ich" with the pick "Chinakohl", without "Austauschen", keeps the
name "Spitzkohl" and shows no "statt" (P11).
Must not: "Spitzkohl" as the line's name on a tile, a row, a title or a
message while it is swapped; the step's sentence changed; the recipe
changed.

## Nach dem Handytest (#321, Paket 2, 2026-12-24)

Source of this section: the phone test of 2026-12-24 and the user's
answer "Ja, so beheben" (2026-12-24) to the proposals made after it.
Changes of older criteria: K30 (order of the bar, filled places), K35
(sliding), K38 (opening again after a look at "Utensilien"), K39 and K42
(free timer on a step), K51 and the note of "Kochschritt mit Zutaten"
("Gehört: …"), core widgets G15 and cookbook_new (the picture of a line).
The "Vorrat" label of a cooked meal is inventory K101.

### K53 – The page never says that a cooking that exists is gone
Source: phone test 2026-12-24 (bug: after the first "Hab ich" with "Test
Reis", "Dieses Kochen gibt es nicht mehr." with "Zum Kochbuch" stood for
about a second, then the page came back); user 2026-12-24, "Ja, so
beheben".
Given: a recipe opened in "Vorbereiten" for the first time, so its cooking
is not stored yet.
When: I answer the first line ("Hab ich", pick "Reis"), so the cooking is
stored.
Then: the page stays on "Vorbereiten" with the line answered; "Dieses
Kochen gibt es nicht mehr." never shows, not even for a moment.
| What happened to the cooking                         | "Dieses Kochen gibt es nicht mehr." |
| ---------------------------------------------------- | ----------------------------------- |
| stored by the first answer, as above                 | never                               |
| stored, and the recipe is brand new                  | never                               |
| a later answer, step change or weight while it runs   | never                               |
| finished ("In den Vorrat legen") on another phone     | shows, as today                     |
| discarded ("Verwerfen") on another phone              | shows, as today                     |
Phone only: the moment right after the first answer on a slow network.

### K54 – "Worin kochst du?" shows four pots, then "Alle zeigen"
Source: user 2026-12-24 in the phone test ("und wenn es mehr utensilien
geben sollte dann muss die liste gekürzt werden"), then "Ja, so beheben"
to four tiles, the last used first, and "Alle zeigen"; that a chosen pot
always shows: caller 2026-12-24. Which pots count as "last used" and the
order: session decision 2026-12-24, user may object.
Given: the Utensilien hold as many utensils as the first column says.
| Utensils | Chosen in this cooking            | On "Worin kochst du?"                                             |
| -------- | --------------------------------- | ----------------------------------------------------------------- |
| 4        | none                              | all 4 tiles, no "Alle zeigen", as today                            |
| 3        | none                              | all 3 tiles, no "Alle zeigen"                                      |
| 6        | none                              | 4 tiles, then "Alle zeigen"                                        |
| 6        | one that is not among the first 4 | 4 tiles, and the chosen one is one of them; then "Alle zeigen"     |
| 6        | 5 of them (two pots or more, K47) | all 5 chosen tiles, then "Alle zeigen"                             |
When: I tap "Alle zeigen".
Then: all six tiles show, and "Alle zeigen" is gone; "Ohne Topf",
"Hinzufügen" and the main button stand under the last tile.
And: a chosen pot shows as chosen in both views (K45); un-choosing a pot
in the long view does not hide its tile (proposal 2026-12-24, user may
object).
And: when the first four are not all chosen, a chosen pot that would not
be among them takes the place of the last unchosen one of the four
(proposal 2026-12-24, user may object).
And: when I leave "Worin kochst du?" and come back, it shows the short view
again (proposal 2026-12-24, user may object).
And: a pot added with "Hinzufügen" shows among the tiles at once, chosen
or not as today (proposal 2026-12-24, user may object).
The order (session decision 2026-12-24, user may object): each utensil
remembers when it was last used for cooking. That is set when a cooking
lands in the Vorrat ("In den Vorrat legen"), for every pot of that
cooking. With more than four utensils, "Worin kochst du?" shows the last
used first, then the never used ones in today's order; the same order
holds under "Alle zeigen". With up to four, today's order stays.
Given: six utensils in today's order "Große Pfanne", "Großer Topf",
"Großer Plastikbehälter", "Weiße Schüssel", "Kleiner Topf", "Wok".
| Cooked before                                                        | The four tiles of the short view                                  |
| -------------------------------------------------------------------- | ----------------------------------------------------------------- |
| nothing                                                              | "Große Pfanne", "Großer Topf", "Großer Plastikbehälter", "Weiße Schüssel" |
| on Monday in "Wok", landed in the Vorrat                             | "Wok", "Große Pfanne", "Großer Topf", "Großer Plastikbehälter"    |
| Monday in "Wok", Tuesday in "Kleiner Topf", both landed              | "Kleiner Topf", "Wok", "Große Pfanne", "Großer Topf"              |
| Monday in "Wok" and "Weiße Schüssel" (two pots), landed              | "Wok" and "Weiße Schüssel" first, then "Große Pfanne", "Großer Topf" |
| Monday in "Wok", the cooking discarded ("Verwerfen")                 | as with nothing: "Wok" does not count as used                      |
| Monday in "Wok", landed; now only four utensils remain, "Wok" among them | all four in today's order, no "Alle zeigen"                    |
And: under "Alle zeigen", the last used stand first, then the never used
ones in today's order.
And: choosing a pot on "Worin kochst du?" without landing the cooking does
not change the order.
And: the page "Utensilien" and its order do not change.
Must not: a chosen pot that does not show.

### K55 – A line whose Vorrat item has no picture shows the line's own picture
Source: phone test 2026-12-24 (Curry: the drawn spice jar while left out,
only "T" once "Test Curry" was chosen); user 2026-12-24 ("wieso geht das
bild von curry weg", then "Ja, so beheben"); core widgets G15 (changed
2026-12-24).
Given: the line "1 TL Curry" has its own drawn icon, a spice jar.
| Vorrat item chosen for the line           | Tile and recipe row show           |
| ----------------------------------------- | ---------------------------------- |
| none                                      | the spice jar                      |
| "Test Curry", with a product photo         | that photo                         |
| "Test Curry", no photo, with a drawn icon  | the item's icon                    |
| "Test Curry", no photo and no icon         | the spice jar, not "T"             |
| the same, and the line has no icon either  | the letter, as today               |
And: the same holds on every tile of the cooking page (a step, "Mise en
place"), in the view "Zutaten", and on the recipe page.
And: leaving the line out or bringing it back does not change which
picture shows, as long as the item stays the same.

### K56 – "Gehört: …" goes when I go to another place
Source: phone test 2026-12-24 ("Gehört: 5 g Salz" from step 1 still stood
at step 2 and after the timer); user 2026-12-24, "Ja, so beheben".
Changed 2026-12-24: before, the line stayed (user decision 2026-11-25;
the note of "Kochschritt mit Zutaten").
Given: at step 1 I said "5 g Salz", and "Gehört: 5 g Salz" shows.
| I then                                         | "Gehört: 5 g Salz"   |
| ---------------------------------------------- | -------------------- |
| stay on step 1                                 | still shows          |
| tap "Nächster Schritt"                         | gone at step 2       |
| swipe to step 2                                | gone                 |
| tap "Utensilien" or "Bereitlegen" in the bar   | gone                 |
| tap "Zutaten" in the switch, then "Schritt"    | still shows (the same step; proposal 2026-12-24, user may object) |
| start a timer on step 1                        | still shows (proposal 2026-12-24, user may object) |
| go back to step 1 afterwards                   | does not come back   |
And: what I said stays done: the weight of the line does not change when
the line goes.

## Aussehen nach dem Handytest (#321, Paket 2, 2026-12-24)

Source of this section: the phone test of 2026-12-24, the user's answer
"Ja, so beheben" (2026-12-24) to the proposals made after it, and his
choice of timer variant "A" from the picture with three variants.

### K57 (Look) – All running timers share one flat card
Source: user 2026-12-24 ("das sieht hässlich aus die stoppuhr anzeige",
then variant "A"); second phone test 2026-12-24 ("die timer sind etwas
groß geraten, sie verdecken den bildschirm schon bei 2 offenen", then
variant "A" of the picture `kochen-fertig-321-timer-flacher.png`, middle
column "Eine flache Zeile je Timer"). Words instead of symbols at a large
text, what shows of several timers, the row height and the large-text
layout: session decision 2026-12-24 and proposal 2026-12-24, user may
object.
Replaced 2026-12-24 (second phone test): before, each timer had its own
card, the time large with the name under it.
Given: at step 2 a 1-minute timer runs, and a free timer from step 1 runs
with 5:44 left.
Then: one rounded card at the bottom, above the foot row (K85),
holds both timers, one flat row each, with a thin rule between the rows.
And: each row shows, on one line from left to right: the time ("0:58"),
the name beside it ("Schritt 2"), then "+1 Min" and "Stopp".
And: "+1 Min" and "Stopp" look lower than the old buttons, but each keeps
a touch area at least 48 high.
And: the row with the least time left stands first.
| Timer   | Its row                                                                  |
| ------- | ------------------------------------------------------------------------ |
| counting | "0:58", "Schritt 2", "+1 Min", "Stopp", on the card's colour            |
| rung    | in the accent colour: "Zeit ist um", "Schritt 2", "+1 Min", "Fertig" dark |
| Text size, timers | What shows                                                                 |
| ----------------- | -------------------------------------------------------------------------- |
| 1.0, two          | both rows whole; the card is clearly lower than the two cards of before, each row at most 56 high |
| 1.0, three        | two rows whole; the third scrolls inside the card, the card does not grow   |
| 1.5 or 2.0, two   | the first row whole; "+1 Min" and "Stopp" (or "Fertig") may go under its time and name, inside the same row; the second row's time shows whole, the rest scrolls inside the card |
And: at every size the buttons stay words, no digit of a time is cut, and
a time never splits; the step above stays usable.
And: what the buttons do stays as in K43.
Phone only: that two timers no longer cover the step.

K58 (Look): On a step the free "Timer" is a filled button beside "1 Min starten", as high and as round as it; where there is too little room it goes onto the next line. Source: user 2026-12-24, "Ja, so beheben" (picture of variant "A").

K59 (Look): In the view "Zutaten" the button "Timer" stands apart from the last ingredient, not stuck to it. Source: phone test 2026-12-24, user 2026-12-24, "Ja, so beheben".

K60 (Look): On a tile (a step, "Mise en place") an ingredient that is left out ("weggelassen") is struck through, as on "Fertig gekocht". A line that only says "nicht gewogen" or "nicht gewogen · ≈ 5 g" (was "zählt nicht mit" until 2026-12-25, P43) is not struck. Source: phone test 2026-12-24, user 2026-12-24, "Ja, so beheben".

K61 (Look): On "Worin kochst du?" the box "Ohne Topf" has the same rounding as the utensil tiles. Source: phone test 2026-12-24, user 2026-12-24, "Ja, so beheben".

K62 (Look): An expression is not broken in the middle: "nicht gewogen" (was "zählt nicht mit" until 2026-12-25, P43) on a tile, "≈ 160 g" on a tile and on "Wiegen", "≈ 5 g" in "nicht gewogen · ≈ 5 g" (P43; at a narrow width or large text it may wrap only at "·", each part whole; changed 2026-12-25, coordinator, user may object), and "Ohne Topf" on the locked button "Wähl einen Topf oder „Ohne Topf“", which wraps before it and is not cut. Source: phone test 2026-12-24, user 2026-12-24, "Ja, so beheben".

K63 (Look): The light part of the switch "Schritt | Zutaten" lies whole inside the frame of the switch, with its own rounding; nothing of it is cut. Each half stays at least as high as a finger needs. Source: phone test 2026-12-24 ("rechts abgeschnitten"), user 2026-12-24, "Ja, so beheben".

K64 (Look): At a large text "Topf oder Pfanne hinzufügen" has air above and below its words inside the button. Source: phone test 2026-12-24, user 2026-12-24, "Ja, so beheben".

K65 (Look): On the last page after portioning the carbs are written "Kohlenhydrate" where the three macros fit on one line, else "Kohlenh."; the order and colors fat, carbs, protein stay. Source: phone test 2026-12-24 ("Kohlenh." although there was room), user 2026-12-24, "Ja, so beheben".

### K66 – A free timer is named after its step and takes any time
Source: second phone test 2026-12-24 (a free timer started on step 1 read
"Timer 1"; the sheet had only 5, 10 and 15 minutes), told to the user, no
objection; the number keys of "Wiegen" (K41). Names in the table, limits
and the button text: proposal 2026-12-24, user may object.
Name of a free timer: the names of a step's own times stay free for its
own time buttons. A step with one time keeps "Schritt 4" for it, a step
with two times "Schritt 4 · 1" and "Schritt 4 · 2", as today. A free or spoken timer
there takes the next free name, whether the own timer runs or not
(session decision 2026-12-24, user may object). The example's step 1 and
step 2 have no time; step 4 has one ("2 Minuten").
| Started                                                   | Name                       |
| --------------------------------------------------------- | -------------------------- |
| free on step 1, view "Schritt"                             | "Schritt 1"                |
| free on step 1, a second one while the first runs          | "Schritt 1 · 2"            |
| free on step 4, "2 Min starten" not running                | "Schritt 4 · 2"            |
| free on step 4, while "2 Min starten" runs                 | "Schritt 4 · 2"            |
| free on step 4, view "Zutaten"                             | "Schritt 4 · 2" (the step the bar marks) |
| said "Timer 5 Minuten" on step 4                           | "Schritt 4 · 2"            |
| then "2 Min starten" tapped on step 4                      | starts as "Schritt 4" beside it; both count |
| free on a step with two times                              | "Schritt 4 · 3"            |
| on the cooking list, without the guide (K37)               | "Timer 1", then "Timer 2", as today |
| said "Timer 5 Minuten" on step 2, guide on                 | "Schritt 2"                |
| said "Timer 5 Minuten" again on step 2, the first runs     | "Schritt 2 · 2"            |
| said "Timer 5 Minuten" on the cooking list, without the guide | no timer starts; it shows only as heard, as today |
And: a spoken timer follows the same rule as a free one, so one card never
shows two kinds of names (session decision 2026-12-24, user may object).
And: a double tap on the same own time button ("2 Min starten") still
starts only one timer, as today.
And: the phone notification carries the same name: "Schritt 1 läuft",
"Schritt 1 ist abgelaufen".
The sheet of the free timer:
| I do                                   | Afterwards                                         |
| -------------------------------------- | -------------------------------------------------- |
| tap "5 Min", "10 Min" or "15 Min"      | the timer starts at once, one tap, as today        |
| tap "Andere Zeit"                      | the number in minutes and the keys 0 to 9 and ⌫ of "Wiegen" show, with the main button |
| type 3                                 | the main button reads "3 Min starten"; a tap starts 3:00 |
| type 20                                | "20 Min starten"; a tap starts 20:00               |
| type nothing, or 0                     | the main button is off                             |
| type 999                               | "999 Min starten"                                  |
| try a fourth digit                     | nothing changes; at most 999 minutes               |
Must not: a new kind of time input (a wheel, a clock face).

### K67 (Look) – Two-line main buttons keep a margin
K67 (Look): At text size 1.5 and 2.0, when a main button at the bottom of the cooking page wraps to two lines ("Fertig · Portionieren", "In den Vorrat legen"), its words keep a visible margin above and below inside the button and never touch its edge. Source: second phone test 2026-12-24 (both buttons touched the top and bottom edge at 1.5); proposal 2026-12-24, user may object.

K68 (Look): On "Wie viel nimmst du?" without a "… · wie im Rezept" answer (a food kept by weight on a line counted otherwise, K18), the big main button is "Beim Kochen wiegen"; under it stand "Andere Menge" and then "500 g · alles" (P44; was "Alles · 500 g" until 2026-12-25) as quieter buttons. The texts and what each answer does stay as K18 says. A sheet with the recipe's amount stays as it is. Source: phone test "Kochen und Fertig" 2026-12-24, finding passed on by the orchestrator ("Alles · 500 g" as main button for "2 Zwiebeln"); proposal 2026-12-24, user may object.

### K69 (Look) – The actions in the sheet of a row have icons
K69 (Look): In the sheet of P8 every action has its icon in front of it: "Menge ändern" a pencil, "Austauschen" swap arrows, "Auswahl zurücknehmen" an undo arrow, "Kaufen" a cart, "Nicht wiegen" a scale, "Weglassen" an x. A line stands above each action, the action is bold over its muted line below, and the line's picture at the head is larger than in a row. The icons are decoration: a screen reader reads only the texts of an action. At text size 2.0 no text is cut and every action can be reached. Source: User 2026-12-25, "dieses menü hast du in der app verkackt, die icons fehlen" (comment on the mock of this sheet, board 4 "Alles bereit und eine Zutat ändern").

### K70 (Look) – "Weglassen" has the icon x everywhere
K70 (Look): Everywhere in the Kochmodus where "Weglassen" stands (the card of "Vorbereiten", the sheet of a row (K69), the sheet "Wiegen" (K41), a menu), it has the icon x in front of it. Source: coordinator 2026-12-25, user may object.

K71 (Look): On "Vorbereiten" and "Alles bereit" every row whose text begins with its amount shows that amount in bold, also a swapped line ("2 EL Margarine") and a line with a weight (also one taken with "Wie viel nimmst du?"). The text of the row stays as it is. Source: phone test 2026-12-25 (the row "2 EL Margarine" was the only one without a bold amount). Changed 2026-12-28 (#1021, P48, P49): the bold amount stands at the right end of the row, not before the name.

K72 (Look): While the values of a portion are estimated, the nutrition table on "Alles bereit" and on "Fertig gekocht" says so like the line with the values on "Alles bereit": in the column of the portion "≈" stands before the kJ and before the kcal ("≈ 4.778 kJ", "≈ 1.142 kcal"). The other values of that column carry "≈" too, as the table marks estimates; its column per 100 g stays as it is. Values that are not estimated carry none; no other nutrition table of the app changes. With two or more pots the "≈" is decided per pot, from that pot's own lines (review 2026-12-26). Source: phone test 2026-12-25 (the line said "≈ 1.142 kcal", the table the same without "≈", and no "≈" at the kJ). That the other values of the column carry "≈", and that a guessed weight also marks the table on "Fertig gekocht": proposal 2026-12-25 (small-fix), user may object.

K73 (Look): In the menu of "Vorbereiten" and of a cooking step, "Verwerfen" has the trash icon in front of it. The icon is decoration: a screen reader reads only the word. Source: phone test 2026-12-25 (the user wants icons in menus). The trash icon, as "Entfernen" has in the menu of the recipe page: proposal 2026-12-25 (small-fix), user may object.

K74 (Look): In "Welches nimmst du?" the hint of the empty field reads "Suchen" and stands whole on one line on a phone 360 wide, also at text size 1.3; the line above it already says what the food is for ("Für 400 g Hack"). Source: phone test 2026-12-25 (the hint "Welches nimmst du?" wrapped, and cut to one line it read "Welches nimm…"); coordinator 2026-12-25, user may object.

K75 (Look): On "Was kommt dazu?" the button "Hinzufügen" is off while the field holds no text (also only spaces), and on as soon as it holds some. Source: phone test 2026-12-25 (the button looked active while the field was empty).

K76 (Look): On "Fertig gekocht" a line whose amount is only suggested says "≈" before it ("≈ 3 g Salz"), as its row on "Vorbereiten" does, also while there is no estimate of its values and when it is left out. Source: phone test 2026-12-25 ("Salz 3 g" without "≈"). Changed 2026-12-28 (#1021, P50): the row is the shared row, so it reads "Salz" with "≈ 3 g" at the right; the "≈" before the amount stays.

K77 (Look): On the end screen "≈" stands before the kcal of one portion or piece ("4 Portionen · je ≈ 488 kcal") under the same condition as in the table of "Fertig gekocht" (K72): also when a weight is only guessed, and also when the cooking used the food up. Values that are not estimated carry none. With two or more pots the "≈" is decided per pot, from that pot's own lines (review 2026-12-26). Source: phone test 2026-12-25; coordinator 2026-12-25, user may object.

## Bereitlegen neu (#321, 2026-12-25)

Sources of this section: finding 2026-12-25 ("die icons sind alle
verrutscht", picture `kochen-bereitlegen-verrutscht.png`); user
2026-12-25: "okay A und man kann auf die icons drücken und bekommt eine
umrandund. das ist quasi eine optionale checkliste."; "2 sieht halt sexy
aus mit dem rahmen und dem kreis. machen wir 2."; in the steps a tap on an
ingredient opens "Wiegen" ("fand es beim kochen aber hilfreich"), on
"Bereitlegen" a menu; "außerdem will ich beim wiegen menü ein optionen
knopf haben … ohne kaufen und ohne zurücknehmen"; "lass den kleinen pfeil
nach rechts drin statt drei punkte. dann passt es." Mocks N1 to N4 on the
canvas page "Bereitlegen neu" (they still show three dots; the arrow "›"
wins). Choices of the session: marked "proposal 2026-12-25, user may
object".

The example of this section: "Hackpfanne mit Hörnchennudeln und Gemüse"
with the lines "400 g Rinderhackfleisch" (recipe 500 g), "250 g
Hörnchennudeln", "1000 ml Gemüsebrühe", "1 Stange/n Lauch (in feine
Streifen geschnitten)", "300 g Paprikaschote(n), rote (klein gewürfelt)",
"30 g Tomatenmark", "2 EL Pflanzenöl", "1 Prise(n) Zucker", "Salz und
Pfeffer, schwarzer", "Paprikapulver, edelsüßes", "Crème fraîche" (≈ 100 g)
and "Petersilie (frische, gehackt)"; step 1 "Hack im Öl krümelig braten,
Lauch und Paprika zugeben und 5 Minuten mitbraten." uses Rinderhackfleisch,
Pflanzenöl, Lauch and Paprikaschote.

### K78 – Tiles stand in equal columns with a round picture
Source: user 2026-12-25 ("A": three columns, round picture with a ring;
the steps look the same); finding 2026-12-25 ("verrutscht"). Two columns
at large text, shrinking, and which states each place shows: proposal
2026-12-25, user may object.
Given: the example on "Bereitlegen" and at step 1.
Then: the tiles stand in columns of equal width, as many as the table
below says; the pictures of a
column stand exactly below each other, whatever the length of the names.
And: each tile shows, from top to bottom: the line's picture, round, in a
ring; the amount bold; the food's name; a bracket from the end of the name
small and grey (K82); then weight and state.
And: the picture in the ring is round, with nothing of a square frame left
inside the ring, in light and in dark; also for a line that shows only its
letter (proposal 2026-12-25, user may object).
| Text size          | Columns on "Bereitlegen" | Columns at a step |
| ------------------ | ------------------------ | ----------------- |
| 1.0                | 3                        | 4; 3 on a phone narrower than 360 |
| 1.3                | 3                        | 3                 |
| 1.5 or 2.0         | 2                        | 2                 |
(A step at 1.3, and with fewer than 360 wide: proposal 2026-12-25, user
may object, so that names stay readable.)
Changed 2026-12-25 (user 2026-12-25 on variant A: "kann man 4 spalten rein
bringen?"; that "Mise en place" keeps three: proposal 2026-12-25, user may
object): a step had three columns like "Bereitlegen". With four, picture
and amount are as big as with three; a long word shrinks to stay whole.
And: a word wider than its column ("Rinderhackfleisch" at 2.0) shrinks
until it fits; the column keeps its width, the word never breaks, and the
pictures stay in line.
Which states show:
| Line                                        | On "Bereitlegen"         | At a step                    |
| ------------------------------------------- | ------------------------ | ---------------------------- |
| "400 g Rinderhackfleisch", recipe 500 g      | "statt 500 g"            | "statt 500 g"                |
| "2 EL Pflanzenöl", estimated                 | "≈ 20 ml", "wiegen"      | "≈ 20 ml", "wiegen"          |
| "Petersilie", no estimate                    | "Gewicht fehlt"          | "Gewicht fehlt"              |
| "1 TL Kümmel", left out                      | "weggelassen", struck (K60) | "weggelassen", struck     |
| "Salz und Pfeffer, schwarzer", answered "Nicht wiegen", estimate without a weight | "nicht gewogen" | "nicht gewogen" |
| "Crème fraîche", on "Nicht wiegen", estimate ≈ 100 g | "nicht gewogen · ≈ 100 g" | "nicht gewogen · ≈ 100 g" |
| "1 Prise(n) Zucker", on "Nicht wiegen", estimate on its way or without a weight | "nicht gewogen" | "nicht gewogen" |
Changed 2026-12-26 (user on the phone 2026-12-25, "es steht nicht mehr
wie viel geraten wird"; P43): a "nicht gewogen" tile on "Bereitlegen"
says the same as at a step; before, "Bereitlegen" showed nothing under
the name, and lines like Salz started as "zählt nicht mit" by themselves.
And: no line is open (unanswered) on "Bereitlegen" or at a step: a
cooking with an open line goes back to "Vorbereiten" first (as on master,
caller 2026-12-26).
And: at a step the tiles have no circle, no tick and no "›"; a tap
anywhere on a tile opens "Wiegen" at once, as today (K14, K41).
Must not: a picture that stands further left or right than the others of
its column; a tile wider than its column.
Phone only: that the columns look calm with real photos.

### K79 – On "Bereitlegen" a tap on the picture ticks it off
Source: user 2026-12-25 ("man kann auf die icons drücken und bekommt eine
umrandund. das ist quasi eine optionale checkliste"; variant 2, ring and
circle). What is kept, the left-out line and the screen reader: proposal
2026-12-25, user may object.
Given: the example on "Bereitlegen".
| I do                                              | The tile "250 g Hörnchennudeln"                              |
| ------------------------------------------------- | ------------------------------------------------------------ |
| nothing                                           | its ring plain; an empty circle at the picture's upper right  |
| tap its picture                                   | the ring green; the circle green with a tick                  |
| tap its picture again                             | ring and circle as before, no tick                            |
| tick it, go to step 1, come back to "Bereitlegen" | still ticked                                                  |
| tick it, close the cooking page, open it again    | not ticked                                                    |
| tick it on my phone                               | another phone of the household sees no tick                   |
And: "Alles liegt bereit" works at any time, with all, some or no tiles
ticked; the ticks change nothing in the cooking.
And: a left-out line ("weggelassen") has no circle; a tap on its picture
does nothing. When I leave out a ticked line, its tick goes; after "Doch
dazugeben" it is not ticked.
And: a line that says "nicht gewogen" can be ticked like any other.
And: a screen reader reads the picture as a switch that says whether the
ingredient lies ready, e.g. "250 g Hörnchennudeln, liegt bereit" or "…,
liegt nicht bereit".
Must not: the tick stored with the cooking; a tap on the picture that
opens a sheet or a menu.
Phone only: that picture and text are not too close to tap apart.

### K80 – On "Bereitlegen" the text with "›" opens the menu of the line
Source: user 2026-12-25 (the small arrow "›" in place of three dots; the
menu without "Kaufen" and "Auswahl zurücknehmen"); mock N2 (head, entries
and their small lines); user 2026-12-25 for "Nicht wiegen" (the small
line) and for taking it back; user 2026-12-25 for "Austauschen" (the menu
as on the picture, only "ohne kaufen und ohne zurücknehmen"; added
2026-12-26, now that "Welches nimmst du?" has landed). A line that
"Wiegen" cannot open: proposal 2026-12-25, user may object.
Given: the example on "Bereitlegen".
Then: amount and name of each tile carry a small arrow "›"; a tap on the
text opens the menu of that line.
And: the menu shows at its top the line's picture, as title what the tile
says now, with the amount of this cooking and without the bracket ("400 g
Rinderhackfleisch", "250 g Hörnchennudeln", "1 Stange/n Lauch"), and a
close button "×".
And: under the title stands "Im Rezept 500 g" only when the recipe's
amount differs from the one in the title (Rinderhackfleisch); otherwise
nothing, since it would repeat the title: no small line for
Hörnchennudeln, "1 Stange/n Lauch" or a line without an amount (proposal
2026-12-25, user may object; mock N2 showed it always).
And: the small line names the recipe's amount as the recipe writes it.
When that amount is a bare number whose unit word stands in the name
(K10), it says the recipe's text without the bracket (caller 2026-12-25;
proposal 2026-12-25, user may object):
| Line in the recipe                                  | This cooking  | Small line under the title     |
| --------------------------------------------------- | ------------- | ------------------------------ |
| "500 g Rinderhackfleisch"                           | 400 g         | "Im Rezept 500 g"              |
| "1 Stange/n Lauch (in feine Streifen geschnitten)"  | weighed 120 g | "Im Rezept 1 Stange/n Lauch", never "Im Rezept 1" |
| "2 Zwiebeln"                                        | weighed 150 g | "Im Rezept 2 Zwiebeln"         |
| "250 g Hörnchennudeln"                              | 250 g         | none                           |
| Line                                        | Entries, in this order                                    |
| ------------------------------------------- | --------------------------------------------------------- |
| "250 g Hörnchennudeln"                      | "Menge ändern", "Austauschen", "Nicht wiegen", "Weglassen" |
| "1 TL Kümmel", left out                     | "Menge ändern", "Austauschen", "Nicht wiegen", "Doch dazugeben" |
| "Crème fraîche", on "Nicht wiegen"          | "Menge ändern", "Austauschen", "Doch wiegen", "Weglassen" |
| "Salz und Pfeffer, schwarzer", answered "Nicht wiegen", estimate without a weight | "Menge ändern", "Austauschen", "Doch wiegen", "Weglassen" |
| a line that "Wiegen" cannot open today (its Vorrat item is gone, or it takes nothing and cannot follow a weight, K41) | "Austauschen", "Nicht wiegen", "Weglassen" |
| Entry            | Its small line                 | A tap                                                     |
| ---------------- | ------------------------------ | --------------------------------------------------------- |
| "Menge ändern"   | "Auf der Waage oder eintippen" | the menu closes and "Wiegen" of the line opens (K41)      |
| "Austauschen"    | "Etwas anderes nehmen"         | as "Austauschen" in the sheet of P8 (P11, P13): "Welches nimmst du?" opens; after a pick the tile shows the new name and "statt …" (K52); closing it without a pick changes nothing |
| "Nicht wiegen"   | "Wir schätzen das Gewicht"     | as "Nicht wiegen" in K41; the line shows as K40 says      |
| "Doch wiegen"    | "Wieder wie vorher"            | the line is again as before "Nicht wiegen" (below)        |
| "Weglassen"      | "Kommt nicht rein"             | as "Weglassen" in K41: the tile shows "weggelassen"       |
| "Doch dazugeben" | "Kommt wieder rein"            | as "Doch dazugeben" in K41                                |
And: the small line under "Nicht wiegen" is "Wir schätzen das Gewicht"
(user 2026-12-25: "nicht wiegen soll sagen, das wir schätzen"); it
replaces "Kommt rein, zählt nicht mit".
And: "Doch wiegen" stands in the place of "Nicht wiegen" on a line that
is on "Nicht wiegen" (user 2026-12-25: "wenn man ein mal nicht wiegenb
nimmt,. dann kann man es nicht rückgäng machen bzw es steht nicht mehr
wie viel geraten wird"; the words "Doch wiegen" and "Wieder wie vorher":
proposal 2026-12-25, user may object):
What "Nicht wiegen" does to the line's food is P28's (user 2026-12-26,
"abziehen"): with a food I chose, the line keeps it and takes what it
needs from it; without one, it gets the estimated food of P43.
"Doch wiegen" brings the line back as it was before "Nicht wiegen": its
food, its taken weight or estimate, its amount, its swap, what is held of
each pack, and its rest on the shopping list; the deduction of P28 is
taken back. The estimated food of a line without a food I chose goes and
leaves nothing in the Vorrat; this holds after the estimate has landed
and while it is on its way, and then the late estimate is dropped, as P43
says for another answer (caller 2026-12-26, following what the app does
now; proposal 2026-12-26, user may object). While the page still knows
how the line was:
| Before "Nicht wiegen" the line had                    | After "Doch wiegen"                                  |
| ----------------------------------------------------- | ---------------------------------------------------- |
| "2 TL Paprikapulver" on my 100 g jar, "≈ 6 g", "wiegen", 6 g held | my jar, "≈ 6 g", "wiegen"; 6 g held, 94 g stay after cooking |
| "1 Stange/n Lauch" on my 500 g pack, weighed "120 g"  | my pack, "120 g"; 120 g held, not the estimate that "Nicht wiegen" took; 380 g stay after cooking |
| "400 g Rinderhackfleisch" on my two packs of 250 g, 250 g and 150 g held | both packs, "400 g"; again 250 g and 150 g held |
| "2 TL Paprikapulver" on my 100 g jar, 6 g held, and the line "1 TL Paprikapulver" of the same cooking on the same jar, 3 g held | my jar, 6 g held for this line; the other line keeps its 3 g and its amount, unchanged; 91 g stay after cooking |
| a swap to "Chinakohl" (K52)                           | still "Chinakohl", "statt Spitzkohl"                 |
| 200 g of its amount on the shopping list (P30)        | the 200 g on the shopping list again                 |
| no answer yet (open), e.g. answered "Nicht wiegen" in "Vorbereiten" | "Welches nimmst du?" opens at once on the same page; the app never picks; closing it without a pick leaves the line "nicht gewogen"; the line never becomes open, so I stay in the step (proposal 2026-12-26, user may object) |
| no food I chose, the estimate already landed ("nicht gewogen · ≈ 5 g") | as before; the estimated food leaves nothing in the Vorrat |
| no food I chose, the estimate still on its way        | as before; the late estimate is dropped              |
And: where the page no longer knows how the line was (the cooking page was
closed and opened since, the portions of the cooking changed since "Nicht
wiegen", also when changed back, or the line changed since, here or on
another phone), "Doch wiegen" goes by the food the line has now. A line
with a food I chose comes back with that food without asking and reads
"wiegen" with its estimate for the present amount and portions, not
"nicht gewogen"; an earlier weight and an old rest on the shopping list do
not come back. "Welches nimmst du?" opens only when the line has no food I
chose (it was open, or has only the app's estimate, or none). Source:
caller 2026-12-26; proposal 2026-12-26, user may object; the portions:
review 2026-12-26.
| The line now                                          | After "Doch wiegen"                                  |
| ----------------------------------------------------- | ---------------------------------------------------- |
| "2 TL Paprikapulver", "nicht gewogen" on my 100 g jar; weighed 5 g before "Nicht wiegen"; page closed and opened since | no question; my jar, "≈ 6 g", "wiegen"; the 5 g do not come back |
| the same, the portions doubled since                  | no question; my jar, "≈ 12 g", "wiegen"              |
| "400 g Rinderhackfleisch", "nicht gewogen" on my 250 g pack; 150 g on the shopping list before "Nicht wiegen"; page closed and opened since | no question; my pack, "wiegen" with its estimate for 400 g; the 150 g do not come back to the shopping list |
| "Salz", "nicht gewogen" with only the estimated food of P43, or with none; it was open before, or its pick had "Gewicht fehlt" and went with "Nicht wiegen" (P28, "1 Handvoll Nüsse") | "Welches nimmst du?" opens; the app never picks; closing it without a pick leaves the line "nicht gewogen"; no old amount or shopping rest comes back |
And: when removing the estimated food of "Nicht wiegen" fails, it does
not stay in the Vorrat: finishing or discarding the cooking still
deletes it (review 2026-12-26; proposal 2026-12-26, user may object).
And: a line that was "nicht gewogen", then "Weglassen", then "Doch
dazugeben" is "nicht gewogen" again, as today, with the food it had: my
jar stays my jar and takes what it needs again (P28).
And: a left-out line keeps "Nicht wiegen" and "Doch dazugeben"; it shows
no "Doch wiegen".
And: a screen reader reads the text as a button that opens the options,
e.g. "250 g Hörnchennudeln, Optionen"; what stands below the name (the
note, the weight and the state, in this order) it reads as the value, joined
with " · " ("in feine Streifen geschnitten · ≈ 10 g · wiegen"); a tile with
nothing below the name has no value (review of PR 1135, 2026-12-27).
And: a tap on the text of a left-out line opens its menu too.
And: the menu follows K69 and K70: every action has its icon in front of
it ("Menge ändern" a pencil, "Austauschen" swap arrows, "Nicht wiegen" a
scale, "Doch wiegen" the scale too, "Weglassen" an x); a screen reader
reads only the texts. K69 and K70 name no icon for "Doch wiegen"; the
scale: proposal 2026-12-26, user may object.
And: "Austauschen" is offered on every line, also a left-out and a
"nicht gewogen" one, as the sheet of P8 offers it.
Must not: "Kaufen", "Auswahl zurücknehmen".

### K81 – "Wiegen" of a line has a button "Optionen"
Source: user 2026-12-25 ("beim wiegen menü ein optionen knopf … ohne
kaufen und ohne zurücknehmen"; in the steps a tap goes straight to
"Wiegen"); mock N4. That "Nicht wiegen" and "Weglassen" stand only there:
proposal 2026-12-25, user may object.
Given: at step 1 I tap the tile "300 g Paprikaschote(n), rote".
Then: "Wiegen" opens at once, with the title "300 g Paprikaschote(n),
rote" and the button "Optionen" at its top right.
When: I tap "Optionen".
Then: the menu of K80 opens without "Menge ändern": for this line
"Austauschen", "Nicht wiegen" and "Weglassen"; for a line on "Nicht
wiegen" "Austauschen", "Doch wiegen" and "Weglassen", with the same small
lines and icons as in K80 ("Austauschen" added 2026-12-26).
And: an entry does what K80 says, and the sheet "Wiegen" closes with it;
a number typed before is not taken over.
And: closing the menu with "×" leaves "Wiegen" open with what I typed.
| Keypad                                                 | "Optionen" |
| ------------------------------------------------------ | ---------- |
| "Wiegen" of a line, from a step, "Mise en place" or "Zutaten" | yes |
| weighing a pot on "Fertig gekocht"                     | no         |
| "Schätzung ändern"                                     | no         |
| "Andere Zeit" of a timer (K66)                         | no         |
Must not: "Weglassen", "Doch dazugeben" or "Nicht wiegen" under the
keypad.

### K82 – A bracket at the end of a name stands below it
Source: mocks N1 to N4 ("Lauch" over "in feine Streifen geschnitten");
the rule by form: proposal 2026-12-25, user may object; no word list.
Rule: when the food's name ends with a space, "(", text and ")", that
bracket stands small and grey below the name, without the brackets; the
name stands without it. A bracket with no space before it stays in the
name. The title of "Wiegen" and the head of the menu use the name without
the bracket.
| Name in the recipe                             | Name               | Below it, small and grey |
| ---------------------------------------------- | ------------------ | ------------------------ |
| Lauch (in feine Streifen geschnitten)          | Lauch              | in feine Streifen geschnitten |
| Paprikaschote(n), rote (klein gewürfelt)       | Paprikaschote(n), rote | klein gewürfelt      |
| Petersilie (frische, gehackt)                  | Petersilie         | frische, gehackt         |
| Paprikaschote(n)                               | Paprikaschote(n)   | nothing                  |
| Tomaten (geschält) aus der Dose                | Tomaten (geschält) aus der Dose | nothing (the bracket is not at the end) |
| Crème fraîche                                  | Crème fraîche      | nothing                  |
| Zwiebel ()                                     | Zwiebel ()         | nothing (an empty bracket stays) |
And: on a tile, "1 Stange/n Lauch (in feine Streifen geschnitten)" shows
"1" bold, then "Stange/n Lauch" (an unknown unit word stays with the name,
K10), then "in feine Streifen geschnitten" small and grey.
And: the sentence of a step and the recipe are not changed (K11).

### K83 (Look) – Real names stand in calm columns
K83 (Look): On a phone 411 wide at text size 1.0, "Bereitlegen" with "400 g Rinderhackfleisch", "250 g Hörnchennudeln", "1 Stange/n Lauch (in feine Streifen geschnitten)", "300 g Paprikaschote(n), rote (klein gewürfelt)", "Salz und Pfeffer, schwarzer" (no amount) and "Crème fraîche" shows three columns; the left edges of the pictures of each column are equal to the pixel; every name stands whole, broken only between words, none cut and no "…"; "Rinderhackfleisch" and "Hörnchennudeln" each fit their column on one line or shrink, never break; "1 Stange/n Lauch" shows "1" bold over "Stange/n Lauch" (K10); the arrow "›" stands after the text and does not push it out of its column; no circle lies over the next column. Source: finding 2026-12-25 ("verrutscht"); user 2026-12-25 ("A", variant 2, the arrow); proposal 2026-12-25, user may object, for the details. Phone only: how it looks with the user's own photos.

## Aufgeräumter Kochschritt (#321, 2026-12-25)

Sources of this section: user 2026-12-25: "Die Kochschinken mit der
Anleitung sind komplett voll, da muss man irgendwie aufräumen. Vielleicht
die schrittanzeige oben kleiner und schreiben weg und sprachen als kleinem
Knopf irgendwo." ("Kochschinken" read as Kochschritte); "Mit den großen
Icons kommte icj easy beim Kochen wiegen und gramm angeben."; on the
canvas for variant A: "a gefällt mir ansonsten gut" and "kann man 4
spalten rein bringen?". Mock: board `K-Spalten` of the canvas "Kochen und
Fertig", columns 2 to 4 (`kochen-schritt-a-vier-spalten.png`).
"Schreiben" in older criteria (K13, K51, K52) means the typing sheet; on
a step it now opens from "Zutat dazu" (K86).

### K84 (Look) – The bar and the switch are lower
K84 (Look): On every place of the cooking page the bar of places is lower than before and its text smaller; each place keeps a touch area at least 48 high, and K49 still holds (whole words, the bar scrolls). The switch "Schritt | Zutaten" is lower in the same way, each half with a touch area at least 48 high; "Schritt 1 von 4" stays beside it. Source: user 2026-12-25 ("die schrittanzeige oben kleiner"); mock `K-Spalten`.

### K85 – The foot of a step is one row with a small microphone
Source: user 2026-12-25 ("schreiben weg und sprachen als kleinem Knopf
irgendwo"); mock `K-Spalten`. The tip line gone: proposal 2026-12-25,
user may object.
Given: the example recipe at step 4.
Then: the foot is one row: a small microphone button, "Zurück", "Nächster
Schritt" (on the last step "Fertig · Portionieren", K32).
And: there is no "Schreiben" on a step, and no tip "Tipp auf eine Zutat
oder sag, …" under the tiles.
And: a screen reader reads the microphone as "Sprechen".
And: where the row does not fit (large text on a narrow phone, e.g. 360
wide at 1.5), the microphone stands above "Zurück" and the main button,
so that no word breaks (proposal 2026-12-25, user may object).
| I do                         | Afterwards                                                      |
| ---------------------------- | --------------------------------------------------------------- |
| tap the microphone           | it stands in the accent colour; we listen; the examples of K44 stand above the row |
| say "200 g Reis"             | as today (K13, K51); "Gehört: 200 g Reis" stands above the row, as today (K56) |
| tap the microphone again     | we stop listening; the examples go; the microphone looks as before |
And: the view "Zutaten" has the same foot row (K42).
And: cooking without steps (the cooking list, K37) keeps "Sprechen" and
"Schreiben" as today (proposal 2026-12-25, user may object).
Must not: "Schreiben" or the tip line on a step.

### K86 – "Zutat dazu" in the view "Zutaten" opens the typing
Source: user 2026-12-25 ("schreiben weg"); mock `K-Spalten`, column 4
("Zutat dazu" with a plus); proposal 2026-12-25, user may object, that
the typing moves here.
Given: the example recipe at step 4; I tap "Zutaten".
Then: the first row of the list is "Zutat dazu" with a plus, above the
ingredients.
When: I tap it.
Then: the same typing sheet opens as "Schreiben" opened, with "Schreib zum
Beispiel „200 g Reis“ oder „3 EL Öl“." (K44).
| I type          | Afterwards                                                    |
| --------------- | ------------------------------------------------------------- |
| "3 EL Mayo" (recipe of K13) | as K13: the line "2 EL Mayonnaise" reads "3 EL Mayonnaise", "statt 2 EL" |
| "5 g Salz"      | as K51: the line of exactly that name                         |
| "100 g Mais", no line and no item of a line of that name | a new line, as "Schreiben" made one before |
| "weiter", "zurück", "Timer 5 Minuten", "nein" | as the typing understood it before |
And: the row reads "Zutat dazu" also on a screen reader, as a button.
Must not: a second typing sheet with other rules.

### K87 (Look) – A long step sentence is one size smaller
K87 (Look): A step sentence longer than 120 characters stands one text size smaller than a short one; a sentence of up to 120 characters stands as today. "Das Öl in einer großen Pfanne erhitzen und das Hackfleisch darin krümelig braten. Lauch, Paprika und Tomatenmark zugeben und 5 Minuten mitbraten. Mit der Gemüsebrühe ablöschen und die Hörnchennudeln dazugeben." (more than 120 characters) is smaller; "Crème fraîche unterrühren und mit Petersilie bestreuen." is as today. Both still follow the user's text size, and the sentence reads exactly as in the recipe (K11). Source: user 2026-12-25 ("komplett voll, da muss man irgendwie aufräumen"); mock `K-Spalten`; the limit of 120: proposal 2026-12-25, user may object.

### K88 (Look) – "nicht gewogen · ≈ 3 g" never breaks at the dot
K88 (Look): On a tile (a step or "Bereitlegen"), "nicht gewogen · ≈ 3 g" stands on one line, or breaks as "nicht gewogen" over "≈ 3 g" without the dot; no line ever begins or ends with "·". This holds at text size 1.0, 1.3 and 2.0, in three and in four columns. "nicht gewogen" and "≈ 3 g" each stay whole (K62). Source: finding from the phone test of #1028, 2026-12-26; the way it breaks: proposal 2026-12-26, user may object.

## Nach dem Handytest vom 2026-12-27 (#321)

### K89 (Look) – The answers of "Was hast du da?" have icons
K89 (Look): In the sheet "Was hast du da?" (and "Zutat ändern") every answer has its icon in front of it, as in the sheet of a row (K69): "Hab ich" a check, "Austauschen" swap arrows, "Kaufen" a cart, "Weglassen" an x (K70). The answers look like the actions of that sheet. Their texts and what each answer does stay. At text size 2.0 no text is cut and every answer can be reached. Source: phone test 2026-12-27.

### K90 (Look) – "Wiegen" never breaks a word
K90 (Look): On "Wiegen" of a line no word of the title or of the line below it breaks in the middle, on a phone 411 wide at text size 1.0, 1.3 and 2.0: "200 g Rinderhackfleisch" keeps "Rinderhackfleisch" whole, shrunk only where the word is wider than the sheet. "Optionen" stays at the top right of the sheet (K81), whole and at least 48 high, and covers no text. Source: phone test 2026-12-27 ("Rinderhackfleisc" / "h"); "Optionen" in the row of "Wiegen": proposal 2026-12-27, user may object.

### K91 (Look) – A cut place in the bar fades
K91 (Look): Where the bar of places scrolls, an edge beyond which places are hidden fades softly into the page, so a cut word reads as "more follows"; an edge with nothing beyond it does not fade. Which place scrolls into view and what a tap does stay, also a tap on a place under the fade. Source: phone test 2026-12-27 (the first place read "ereitlegen", cut hard); the fade: proposal 2026-12-27, user may object.

## kcal am Bild (#1021, 2026-12-28)

Sources: **Indikator 2026-12-26** and **Stellen 2026-12-26** as named in
`lib/core/widgets/CRITERIA.md`, section "Two roles of the bar" (note
`side-session-notes/local_1944b9ec-9af2-4ff2-83a8-86f1f94a1ba3/kcal-am-bild.md`):
place 31 ("Welches nimmst du?", "Nutzt dieselbe Zeile wie die
Trefferliste") takes the comparison bar; places 33, 34, 35 stay without a
bar. Places 32 and 36 (the ingredient rows) are not covered here.

### P46 – "Welches nimmst du?" shows the comparison bar; the headings lose "je 100 g/ml"
Source: Stellen 2026-12-26, place 31; Indikator 2026-12-26 (it changes K2
here too); product_search_hub K88; P13, P14, P17.
Every food row of the sheet (P13) shows the comparison piece of
product_search_hub K88: "58 kcal" over "je 100 g", "47 kcal" over "je 100
ml" by the food's basis. The headings "Passt vielleicht" and "Bestimmte
Marke" stand without "je 100 g/ml". The texts at the top right of a row
("560 g da", "nur 180 g da", "typische Werte", "für Risotto verplant") and
the pack size of a brand hit stay as P13, P14 and P17 say.
| Row                                                   | Bar                              |
| ----------------------------------------------------- | -------------------------------- |
| Vorrat "Langkornreis", 349 kcal per 100 g, "560 g da" | "349 kcal" over "je 100 g"       |
| the plain food "Reis, roh", "typische Werte"          | its kcal over "je 100 g"         |
| Vorrat "Milch 1,5 %", 47 kcal per 100 ml              | "47 kcal" over "je 100 ml"       |
| a Vorrat food without a kcal value                    | no bar; "Nährwerte fehlen" (P13) |
Must not: "je 100 g/ml" at a heading; the light amount bar in this sheet.

### P47 – Places in the cooking without a kcal bar
Source: Stellen 2026-12-26, places 33, 34, 35.
Must not:
- a kcal bar on the card "eine Zutat nach der anderen" (it asks first which
  food I take);
- a kcal bar on the tiles of a cooking step (too small; only the weight
  counts there);
- a kcal bar on the ingredients while cooking, weighing, or changing during
  the cooking (a second number beside the weight is easily mistaken).
Note 2026-12-28: the rows of "Alle Zutaten" on "Vorbereiten" and "Alles
bereit" (place 32) and the rows of "Fertig gekocht" (place 36) are not
places 33 to 35; they take the shared ingredient row (P48 to P50).

## Die gemeinsame Zutatenzeile (#1021, 2026-12-28)

Sources as named in `lib/core/widgets/CRITERIA.md`, section "Eine
Zutatenzeile für alle Seiten" (**Zutatenansicht 2026-12-28**, **Pfeil
2026-12-28**, **Session 2026-12-28**, **Proposal 2026-12-28**), and
**Stellen 2026-12-26** (places 32 and 36: the amount bar; an assigned line
exact, an open one with "≈" when the AI estimated it). The row itself is
core widgets ZR1 to ZR8; these criteria say what each page puts in it.

Common example: a cooking of "Hack-Spitzkohl-Pfanne mit Reis" for 4
portions, with the line values of cookbook_new ZS1 (test data).

*Values of a row* (P48 to P50): a row shows the part its line adds to the
values of this cooking, the same part the strip of cookbook_new R3 counts
for it (cookbook_new ZS2), for the amount the row shows:
| Line in this cooking                                              | Bar               | F KH E                 | Amount     |
| ----------------------------------------------------------------- | ----------------- | ---------------------- | ---------- |
| "500 g Rinderhack", open                                          | "≈ 1.250 kcal"    | F 100 · KH 0 · E 86    | "500 g"    |
| "500 g Rinderhack", open, cooked for 6 portions (750 g)           | "≈ 1.875 kcal"    | F 150 · KH 0 · E 129   | "750 g"    |
| "800 g Spitzkohl", "Kaufen"                                       | "≈ 200 kcal"      | F 2 · KH 32 · E 12     | "800 g"    |
| "800 g Spitzkohl", swapped to my Vorrat "Chinakohl" (12 kcal, F 0,25, KH 1,5, E 1 per 100 g) | "96 kcal" | F 2 · KH 12 · E 8 | "800 g" |
| "50 g Sahne" added, I take Vorrat "Sahne" (288 kcal, F 30, KH 2, E 2 per 100 g) | "144 kcal" | F 15 · KH 1 · E 1 | "50 g" |
| "50 g Sahne" added, still open (no estimate for it)               | none (ZR4)        | none                   | "50 g"     |
| "2 TL Paprikapulver", "Nicht wiegen", its food came (6 g, 22 kcal, F 1, KH 2, E 1) | "≈ 22 kcal" | F 1 · KH 2 · E 1 | "≈ 6 g" |
| "2 TL Paprikapulver", "Nicht wiegen", its food not there yet       | none (ZR4)        | none                   | "2 TL"     |
| "1 TL Kümmel", "Weglassen"                                        | struck through as ZR5 | none               | "1 TL"     |
| any line, the cooking started from an estimate without line values (cookbook_new ZS2, ZS3 not done): open | none (ZR4) | none | its amount |
| the same, the line answered with a Vorrat food                    | that food's values, exact | its values      | its amount |
| any line, open, and another member saved other lines or portions onto the Fassung since this cooking started | none (ZR4), never the value of another line | none | its amount |
A Vorrat food whose own values carry "≈" where its Vorrat row shows them
(core widgets L15) gives "≈" here too. The app never chooses a Vorrat food
for a line (hard rule); a row only shows what the cook chose.
Source for this table: Stellen 2026-12-26; cookbook_new ZS1, ZS2; core
widgets ZR3, ZR4, ZR5; the row "Nicht wiegen" with "≈ 6 g": board A
("Butter", "≈ 20 g", "nicht gewogen"; P43); the rows for 6 portions and
the Vorrat food with "≈": proposal 2026-12-28, user may object; the row for a
Fassung saved meanwhile: review finding 2026-12-29, as the recipe page.

### P48 – "Vorbereiten": the shared row, an arrow only on answered rows
Source: Zutatenansicht 2026-12-28 (board A, column "Vorbereiten": answered
rows with a check on the picture and an arrow; the open row "Olivenöl"
without one); Session 2026-12-28 (answered rows open the sheet of P8 and
get the arrow; open rows only bring their line onto the card and get
none); Stellen 2026-12-26, place 32; P4 (states, second line, taps).
Given: the common example on "Vorbereiten".
Then: every row under "Alle Zutaten" is the shared row (core widgets ZR1),
with the values of *Values of a row*, the state of P4 under the amount and
the second line of P4 under the macros.
| Line                                         | Under the amount | Under the macros   | Arrow | A tap                       |
| -------------------------------------------- | ---------------- | ------------------ | ----- | --------------------------- |
| 500 g Rinderhack, picked, changed to 400 g   | "bereit"         | "Im Rezept 500 g"  | yes   | the sheet of P8             |
| 800 g Spitzkohl, swapped to Chinakohl        | "bereit"         | "statt Spitzkohl"  | yes   | the sheet of P8             |
| 2 TL Paprikapulver, "Nicht wiegen"           | "nicht gewogen"  | none               | yes   | the sheet of P8             |
| 800 g Spitzkohl, answered "Kaufen"           | "im Einkauf" (board A) | none         | yes   | the sheet of P8             |
| 1 TL Kümmel, "Weglassen"                     | "weggelassen", the row as ZR5 | none  | yes   | the sheet of P8             |
| 1 Zwiebel, open                              | "offen"          | none               | no    | its line comes onto the card |
And: the picture of a row answered with "Hab ich", "Austauschen" or "Nicht
wiegen" carries a check on its top right corner in the accent colour, as
board A draws it; board A draws no mark on "im Einkauf" and "offen", and
this criterion fixes none for "weggelassen".
And: the state words and the count stay as P3 and P4 say ("bereit", "Noch
3 offen" under the bar); board A's "da" and "3 von 5 bereit" were drawing
errors (Session 2026-12-28, user may object).
Must not: an arrow on an open row; "da" as a state; "3 von 5 bereit" or any
other count in the head of "Alle Zutaten".
Phone only: whether the arrow on answered rows is found and understood.

### P49 – "Alles bereit": the shared row with the second line of P7
Source: Zutatenansicht 2026-12-28; Pfeil 2026-12-28 ("Alles bereit" as
today: an arrow on every row); P7, P8; Stellen 2026-12-26, place 32.
Given: the common example on "Alles bereit".
Then: every row is the shared row (core widgets ZR1) with the values of
*Values of a row*; the second line of P7 stands under the macros; there is
no state word under the amount (P7); every row has the arrow, and a tap
opens the sheet of P8, as today.
| Line and what happened                            | Line 1                        | Under the macros                       |
| ------------------------------------------------- | ----------------------------- | -------------------------------------- |
| 500 g Rinderhack, picked, changed to 400 g        | "Rinderhack" … "400 g"        | "Im Rezept 500 g, geändert auf 400 g"  |
| 800 g Spitzkohl, swapped to Chinakohl             | "Chinakohl" … "800 g"         | "statt Spitzkohl"                      |
| 200 g Möhren, picked "Möhren"                     | "Möhren" … "200 g"            | "von 1.000 g" (P10)                    |
| 1 TL Kümmel, "Weglassen"                          | struck through as ZR5         | "weggelassen" stays the second line (P7) |
Must not: a row without the arrow; a state word at the right.

### P50 – "Fertig gekocht": the shared row; pencil, x and pot chip stay
Source: Zutatenansicht 2026-12-28 (board "Weitere", column "Fertig gekocht":
"Stift und x bleiben"; "Rispentomaten" "420 g" with "Im Rezept 400 g";
"Butter" "≈ 20 g" with "≈ 148 kcal"); Stellen 2026-12-26, place 36 (the
amount bar with the used amount); K76 ("≈" before a suggested amount); the
pot chip: proposal 2026-12-28 (board "Weitere" draws one pot), user may
object.
Given: the cooking ended its steps and "Fertig gekocht" shows its lines.
Then: every line is the shared row (core widgets ZR1): the name left, what
this cooking used at the right, the values of that used amount in the bar
and in F KH E (*Values of a row*), and at the right end the pencil and the
x as today. No arrow (ZR6). With two pots or more the chip of the line's
pot stays under the row, and a tap on it moves the line as today.
| Line                                                   | Bar           | Line 1                       | Under the macros   |
| ------------------------------------------------------ | ------------- | ---------------------------- | ------------------ |
| "4 Eier", picked, 4 used                               | its kcal, exact | "Eier" … "4"               | none               |
| "400 g Rispentomaten", picked, 420 g used              | its kcal for 420 g, exact | "Rispentomaten" … "420 g" | "Im Rezept 400 g" |
| "20 g Butter", "Nicht wiegen", its food came           | "≈ 148 kcal"  | "Butter" … "≈ 20 g"          | none               |
| "3 g Salz", suggested amount, no estimate yet           | none (ZR4)    | "Salz" … "≈ 3 g" (K76)       | none               |
| a line weggelassen                                     | as ZR5        | struck through               | "weggelassen" (ZR5, ZR8; 2026-12-29) |
| a line that holds the step back ("Nährwerte fehlen", "Gewicht fehlt") | none (ZR4) | its name … its amount | the text that holds it back, as today |
And: what the pencil, the x, "Rückgängig" and the pot chip do stays as
today.
Must not: an arrow on these rows; a bar on a row whose values are not
known.
Phone only: how the rows with pencil, x and chip fit on a small phone.

Changed criteria of this section: P4 and P7 (dated notes there).
