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
before the food's name as one text ("1 Zwiebel", "1 Dose Thunfisch", "1 Dose
Mais", "2 EL Mayonnaise"), then a weight (or "Gewicht fehlt" when there is
no estimate, K17), and a state.
And: below the tiles reads "Tipp auf eine Zutat oder sag, was du nimmst.
Ohne Wiegen schätzen wir das Gewicht."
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
text scale 1.3 and 2.0; a tile may grow wider as in K28.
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
Mayonnaise", I give by Sprechen or Schreiben ("3 EL Mayo", K13), not in
this sheet.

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
K28 (Look): On a step's tile, the state of a line never breaks inside a word, at any text size (also 1.3 and 2.0): "weggelassen" stands whole. A state of several words ("zählt nicht mit") may wrap between words (on a tile it stays whole since K62, 2026-12-24). Source: phone test 2026-12-22 #1093 (seen "weggelass / en"), user decision 2026-12-22 ("Alle drei beheben").
| State on the tile | Allowed break                    | Must not                 |
| ----------------- | -------------------------------- | ------------------------ |
| weggelassen       | none                             | "weggelass" / "en"       |
| zählt nicht mit   | none, or between words ("zählt" / "nicht mit") | inside "zählt", "nicht" or "mit" |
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
Given: the recipe of K10; in "Hast du das da?" I answer "Hab ich" for the
line "1 Zwiebel" and choose exactly one Vorrat food, "Zwiebel rot", kept in
grams with 500 g there for the line; the line has no weight yet.
When: I have chosen the food.
Then: the sheet "Wie viel nimmst du?" opens.
And: it has no answer "… · wie im Rezept".
And: its answers are "Alles · 500 g", "Andere Menge" and "Beim Kochen
wiegen".
| In "Wie viel nimmst du?" I            | Afterwards                                                        |
| ------------------------------------- | ----------------------------------------------------------------- |
| tap "Alles · 500 g"                   | the line's weight is 500 g; at step 2 the tile reads "500 g Zwiebel" (K10, food kept in g), without "≈" and not "wiegen" |
| tap "Andere Menge"                    | the sheet "Wiegen" opens for "1 Zwiebel" (K14)                     |
| tap "Andere Menge", type 90 g, confirm | the line's weight is 90 g; the tile reads "90 g Zwiebel", without "≈" |
| tap "Andere Menge", close "Wiegen" without confirming | as "Beim Kochen wiegen"                            |
| tap "Beim Kochen wiegen"              | the line has no weight; the card reads "Aus dem Vorrat. 500 g da. Gewogen wird beim Kochen."; at step 2 the tile "1 Zwiebel" shows "≈ … g" and "wiegen" (K12) |
| close the sheet                       | as "Beim Kochen wiegen"                                            |
And: a weight given here counts as a weight given in "Wiegen" while cooking.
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
Source: user decision 2026-11-25; mock V-B.
Given: a recipe with the lines "200 g Nudeln", "1 Dose Thunfisch", "1 Dose
Mais", "1 Zwiebel", "2 EL Mayonnaise", and the AI gave each line a symbol.
When: I tap "Vorbereiten" and "Hast du das da?" asks for "1 Dose Mais".
Then: the card shows the symbol of "Mais" large, with "1 Dose" and "Mais",
and the answers "Hab ich", "Kaufen", "Weglassen".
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
Given: the recipe of V1, and the Vorrat holds "Nudeln" and "Mayonnaise",
both with a product photo.
When: I answer each line as below.
Then:
| Line              | What I did                                              | Row in "Alle Zutaten"         |
| ----------------- | ------------------------------------------------------- | ----------------------------- |
| 200 g Nudeln      | "Hab ich", chose the Vorrat item "Nudeln"               | the product photo of "Nudeln" |
| 1 Dose Mais       | "Kaufen"                                                | the symbol                    |
| 1 Zwiebel         | "Weglassen"                                             | the symbol                    |
| 2 EL Mayonnaise   | not answered yet, although the Vorrat has "Mayonnaise"  | the symbol, no photo          |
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
| Haferflocken · 500 g da | "Haferflocken ·" / "500 g da"      | "… 500" / "g da"             |
Source: User 2026-12-17, "A: ganz zeigen" (rule: number and unit never split); phone test 2026-12-19 (at text size 2.0 the button broke as "Nur 250 / g / nehmen").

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
into the Vorrat stays gone, as today; the snackbar does not change (diary
RA3).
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
proposal 2026-12-23, user may object.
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
shows it; board `W1` leaves it out).
And: under "So geht’s" stand all seven steps, numbered 1 to 7, each
sentence exactly as in the recipe (K11).
And: one main button, "Alles liegt bereit", leads to "Worin kochst du?"
(K32).
And: a tap on a tile opens "Wiegen" for that line (K41), as on a step.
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
because one cannot speak there; it stays on the steps (K10, K39)
(proposal 2026-12-23, user may object).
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
- "Tipp auf eine Zutat oder sag, was du nimmst. Ohne Wiegen schätzen wir
  das Gewicht." (K10);
- the time button "2 Min starten";
- above the buttons: "Danach: Spitzkohl und Möhren dazu, 10 Minuten
  garen.";
- "Sprechen", "Schreiben", "Zurück", "Nächster Schritt".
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
its sheet: K66.
And: what this list does not name stays as it is: the timer hint with
"Erlauben" (W2) and the menu with "Verwerfen" (D1). The line "Gehört: …"
goes when I go to another place (K56).
Must not, on a step: "Noch zu wiegen" with its chips; "Bildschirm bleibt
an"; the list icon; examples before a tap on "Sprechen" or "Schreiben"
(K44); "Tipp auf die Zeit startet einen Timer.".
And (Look): "wiegen" on a tile is not in the warning colour; it stands in
the colour of the other small text on the tile.
And: "Noch zu wiegen" in "Ansehen" on Portionen stays as today; only the
steps lose it.
Phone only: that the screen stays on.

### K40 – A line set to "Nicht wiegen" says "zählt nicht mit"
Source: user 2026-12-23 through package 1 ("Ja, zählt nicht": "Nicht
wiegen" beside "Weglassen"; the line stays in the recipe and the steps,
takes nothing from the Vorrat, counts in no nutrition, its row says
"zählt nicht mit"); caller 2026-12-23 (what our pages show).
Given: the example recipe; I answered "Nicht wiegen" for "2 TL
Paprikapulver", in "Vorbereiten" or in "Wiegen" (K41).
| Where                               | "2 TL Paprikapulver" shows                                                   |
| ----------------------------------- | ---------------------------------------------------------------------------- |
| its tile at step 4                  | "2 TL Paprikapulver" and "zählt nicht mit"; no weight, no "≈", never "wiegen" |
| its tile on "Mise en place"         | the same                                                                     |
| its row in the view "Zutaten" (K42) | "zählt nicht mit · Schritt 4", no button "Wiegen"                            |
| "Ansehen" on Portionen              | neither under "Noch zu wiegen" nor among the estimated lines                 |
And: the sentence of step 4 still names it as in the recipe (K11).
And: a line that the app counts as not counted by its text (Salz,
Pfeffer, Wasser, a Prise) starts this way by itself, as package 1 keeps
today's rule; its tile, its row and its sheet "Wiegen" look as those of
a line set to "Nicht wiegen" (package 1, 2026-12-23; proposal 2026-12-23,
user may object). No word is added to that list.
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
And: below stand the number in g, the keys 0 to 9 and ⌫, the main
button, "Weglassen" and "Nicht wiegen".
And: there is no key with the estimate beside the 0.
| Line, tile                                            | Second line of the sheet                                  |
| ----------------------------------------------------- | --------------------------------------------------------- |
| "1 Zwiebel", "≈ 80 g"                                 | "Wiegen ist freiwillig. Sonst rechnen wir mit ≈ 80 g."     |
| "2 EL Sojasoße" on a food kept in ml, "≈ 30 ml"       | "Wiegen ist freiwillig. Sonst rechnen wir mit ≈ 30 ml."    |
| "40 ml Sojasoße" on a food kept in ml, its amount exact, no "≈" | "Hast du mehr oder weniger genommen?"           |
| "400 g Hack", its weight known, no "≈"                | "Hast du mehr oder weniger genommen?"                     |
| "2 TL Paprikapulver", "zählt nicht mit" (by "Nicht wiegen", K40) | "Wie viel hast du genommen?" (proposal 2026-12-23, user may object) |
| "Salz", "zählt nicht mit" by itself (K40)             | "Wie viel hast du genommen?" (proposal 2026-12-23, user may object) |
| "Petersilie", "Gewicht fehlt"                         | "Wie viel hast du genommen?" (no amount to compare with; caller 2026-12-23, wins over the `Durchlauf`; proposal 2026-12-23, user may object) |
| I type      | Main button          |
| ----------- | -------------------- |
| nothing yet | "Übernehmen", off    |
| 9, 2        | "92 g übernehmen"    |
| 9, 2, ⌫     | "9 g übernehmen"     |
| In the sheet I                    | Afterwards                                                                 |
| --------------------------------- | -------------------------------------------------------------------------- |
| type 92 and tap "92 g übernehmen" | the line weighs 92 g; its tile shows it as K10 and K14 say                  |
| tap "Weglassen"                   | the sheet closes; the tile shows "weggelassen"; the meal does not count the line; it takes nothing from the Vorrat at "In den Vorrat legen" |
| tap "Nicht wiegen"                | the sheet closes; the tile shows "zählt nicht mit" (K40)                    |
| close it                          | nothing changes                                                            |
And: a tap on the tile of a left-out line opens the sheet with "Doch
dazugeben" in the place of "Weglassen"; "Doch dazugeben" brings the line
back as it was before it was left out.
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
And: a tap on the tile of a line that says "zählt nicht mit", by itself
or by "Nicht wiegen", opens this sheet too: with "Wie viel hast du
genommen?", the number, the main button and "Weglassen", and without
"Nicht wiegen", which holds already (proposal 2026-12-23, user may
object).
And: on that sheet, a weight typed and taken over makes the line count
again with that weight, and its tile shows the weight (source: package
1's plan 2026-12-23, "wiegt oder wählt man danach etwas, zählt die Zeile
wieder", and its P28; proposal, user may object).
And: when the cooking knows no Vorrat item for such a line ("Salz" from
the start), "Welches nimmst du?" asks right after the weight is taken
over (proposal 2026-12-23, user may object):
| Line                                         | I take over 5 g, then             | Afterwards                                                        |
| -------------------------------------------- | --------------------------------- | ----------------------------------------------------------------- |
| "Salz", "zählt nicht mit" from the start     | pick "Meersalz", an item kept in g or with a pack size | the line counts with 5 g of "Meersalz"                |
| "Salz", "zählt nicht mit" from the start     | pick "Meersalz", an item counted in packs with no pack size | the tile shows "5 g"; "In den Vorrat legen" waits, and the page says "Salz: anderes Lebensmittel wählen oder entfernen" |
| "Salz", "zählt nicht mit" from the start     | close the question without a pick | nothing changes: "zählt nicht mit"; "In den Vorrat legen" never waits for it |
| "2 TL Paprikapulver", "Nicht wiegen" on my own pick, the cooking page open ever since | (no question) | the line counts with 5 g of my own pick from before |
| the same, but the cooking page was closed and opened again since "Nicht wiegen" | the question asks; pick "Paprika edelsüß" | the line counts with 5 g of "Paprika edelsüß"; closing it changes nothing |
And: in the row with the pack item and no pack size, nobody knows how much
of a pack 5 g are, so the 5 g are not left out without a word (before, they
were missing silently). Each of these lets me finish: another food for the
line ("Welches nimmst du?", an item kept in g or with a pack size), "Nicht
wiegen", "Weglassen", or removing the line; then "In den Vorrat legen" no
longer waits for it and the text is gone (proposal 2026-12-24, user may
object).
And: a line that nobody weighed ("Salz", "etwas Öl", "zählt nicht mit")
never makes "In den Vorrat legen" wait, whatever its item is counted in
(proposal 2026-12-24, user may object).
And: the app picks no item itself.
And: "Weglassen" and "Nicht wiegen" hold for this cooking only: after "In
den Vorrat legen" the recipe still has "1 Zwiebel" as before.
And: the same sheet opens from a tile on "Mise en place" (K36) and from
"Wiegen" in the view "Zutaten" (K42).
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
And: the bar, "Sprechen", "Schreiben", "Zurück" and "Nächster Schritt"
stay as on the step, and the bar keeps "1" to "7": the view "Zutaten" is
not "Mit Anleitung" off (K37).
And: lines said or typed while cooking stand in the list too.
And: "Doch dazugeben" on the row of a left-out line brings the line back
at once, as in the sheet "Wiegen" (K41), and asks which Vorrat item it
is where the cooking no longer knows it (proposal 2026-12-23, user may
object).
And: the row of a line that says "zählt nicht mit" has no button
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
| tap "Sprechen"         | the button reads "Wir hören zu"; above it "Sag zum Beispiel „weiter“, „Timer 5 Minuten“ oder „200 g Reis“." |
| tap "Sprechen" again   | no examples; we stop listening                                                          |
| tap "Schreiben"        | the typing opens with "Schreib zum Beispiel „200 g Reis“ oder „3 EL Öl“."                |
And: on the cooking list ("Kochen", K37) the examples also show only
after the tap; their text there is the one the list has today.
And: on the cooking list too, the button reads "Wir hören zu" while we
listen, without "…", so both places say the same (proposal 2026-12-23,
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
  that line is meant, at any step, also when it says "zählt nicht mit" or
  "weggelassen".
- "Has the said food as its name" means: the line's food name, without
  its amount and measure, is the same word or words as the said food, not
  case sensitive. No similar name and no word list counts: "Salz" is not
  "Meersalz", and not the line "Salz, Pfeffer".
- Such a line comes before a line with a similar name.
- If that line says "zählt nicht mit" or "weggelassen", it is weighed as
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
| "1 Prise Salz", "zählt nicht mit", no item         | say "5 g Salz"       | "Welches nimmst du?" asks; pick "Meersalz" (kept in g or with a pack size): the line counts with 5 g of it; no new line; a pack item with no size waits as in K41 |
| the same                                           | type "5 g Salz"      | the same as said                                                           |
| the same                                           | say "5 g Salz", close the question without a pick | nothing changes: "zählt nicht mit"; no new line; "In den Vorrat legen" does not wait for it |
| "1 Prise Salz", "Nicht wiegen" on my own pick, the cooking page open ever since | say "5 g Salz" | no question; the line counts with 5 g of my pick from before (K41) |
| "Salz" twice (two lines "1 Prise Salz" and "1 TL Salz") | say "5 g Salz"  | as today                                                                  |
| "1 Prise Salz" and "1 TL Meersalz"                 | say "5 g Salz"       | the line "1 Prise Salz" is meant, not "Meersalz"                            |
| "Salz, Pfeffer" only                               | say "5 g Salz"       | as today ("Salz, Pfeffer" is not the name "Salz")                           |
| "1 TL Kümmel", "weggelassen"                       | say "3 g Kümmel"     | the line comes back with 3 g, with the item the open page knows, else after "Welches nimmst du?"; closed without a pick, it stays "weggelassen" |
| "1 Prise Salz", "zählt nicht mit"                  | say "1 TL Salz"      | as today (a measure, not a weight)                                          |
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
| says "zählt nicht mit"                              | "zählt nicht mit"                                 |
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
Then: one rounded card at the bottom, above "Sprechen" and "Schreiben",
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

K60 (Look): On a tile (a step, "Mise en place") an ingredient that is left out ("weggelassen") is struck through, as on "Fertig gekocht". A line that only "zählt nicht mit" is not struck. Source: phone test 2026-12-24, user 2026-12-24, "Ja, so beheben".

K61 (Look): On "Worin kochst du?" the box "Ohne Topf" has the same rounding as the utensil tiles. Source: phone test 2026-12-24, user 2026-12-24, "Ja, so beheben".

K62 (Look): An expression is not broken in the middle: "zählt nicht mit" on a tile, "≈ 160 g" on a tile and on "Wiegen", and "Ohne Topf" on the locked button "Wähl einen Topf oder „Ohne Topf“", which wraps before it and is not cut. Source: phone test 2026-12-24, user 2026-12-24, "Ja, so beheben".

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
