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
as it is (user decision 2026-11-25) and has no criterion here.
Changed 2026-12-22 (#967; correction of the #967 session 2026-12-22: no
released app reads the AI's symbols): which lines a step uses still comes
from the AI (cookbook_new Z1–Z4). A line's "symbol" in this file now means
the drawn icon of its food, else the letter, as on the recipe page
(cookbook_new I1; core widgets G1); a line with a chosen Vorrat item shows
that item's photo, else that item's icon (core widgets G15). The general
symbol is gone.

### K10 – A step shows one tile per line it uses
Source: user decisions 2026-11-25 and 2026-12-04; mock G-E.
Given: the recipe "Nudeln mit Mais und Thunfisch" with the lines "200 g
Nudeln", "1 Zwiebel", "1 Dose Thunfisch", "1 Dose Mais", "2 EL Mayonnaise",
and the step 2 "Zwiebel würfeln und mit Thunfisch, Mais und Mayonnaise
verrühren.", to which the AI assigned the last four lines.
When: I am on the tab "Kochen" at step 2.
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
- A line without an amount of its own ("Salz"), and a line whose only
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
| Salz            | the recipe's own                    | Salz              | as K17: the recipe's estimate with "≈", or "Gewicht fehlt" | wiegen |
| Salz            | twice the recipe's own              | Salz              | as K17, scaled                               | wiegen        |
| 2 EL Mayonnaise | own, I said "3 EL Mayo"             | 3 EL Mayonnaise   | the estimate of 3 EL with "≈" (K13)          | statt 2 EL    |
| 2 EL Mayonnaise | twice, I said "3 EL Mayo"           | 3 EL Mayonnaise   | the estimate of 3 EL with "≈" (K13)          | statt 4 EL (session choice 2026-12-23, user may object: the recipe's amount at the portions cooked) |
| 1 Zwiebel       | own, Vorrat item "Zwiebel rot" kept in g, I said "Zwiebel 90 g" | 90 g Zwiebel | none ("90 g" is not repeated) | unchanged by this |
| 1 Zwiebel       | own, Vorrat item "Zwiebel" kept in pieces, weighed 90 g in "Wiegen" | 1 Zwiebel | "90 g" without "≈"               | unchanged by this |
| 1 Zwiebel       | own, no Vorrat item, weighed 90 g in "Wiegen" | 1 Zwiebel     | "90 g" without "≈"                           | unchanged by this |
| 2 EL Olivenöl   | own, Vorrat item "Olivenöl" kept in ml, weighed 30 g in "Wiegen" | 30 g Olivenöl | none (no "30 ml")                  | unchanged by this |
| etwas Öl        | own, weighed 10 g in "Wiegen"       | 10 g Öl           | none ("10 g" is not repeated)                | unchanged by this |
| 1 Prise Salz    | own, Vorrat item kept in g, set to 5 in "Menge für dieses Kochen" | 5 g Salz | none ("5 g" is not repeated) | unchanged by this |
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
the existing sheet "Wiegen": type grams or take the estimate; other amounts
such as "3 EL" go through Sprechen or Schreiben); mock G-E.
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
K28 (Look): On a step's tile, the state of a line never breaks inside a word, at any text size (also 1.3 and 2.0): "weggelassen" stands whole. A state of several words ("zählt nicht mit") may wrap between words. Source: phone test 2026-12-22 #1093 (seen "weggelass / en"), user decision 2026-12-22 ("Alle drei beheben").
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

### K21 – A line put on the shopping list takes its icon along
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
