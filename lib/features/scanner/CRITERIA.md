# Scanner – acceptance criteria

Criteria for the receipt scan. This file covers only the parts listed below;
the rest of the scanner has no criteria yet.

Source "decision 2026-11-25" means: user decision 2026-11-25 in session
abgleich-suche. Source "session decision 2026-11-25" means: a small point the
user told that session to decide itself on 2026-11-25. There is no issue and
no mock for these criteria yet.

For B10: source "user 2026-12-11" means the user's answer of 2026-12-11,
relayed by the orchestrator ("Wenn beim Belegscan alle Quellen für die
Vorschläge einer Zeile ausfallen, steht dort ein kurzer Hinweis statt einer
leeren Zeile"; text and look left to the session). "Proposal 2026-12-11, user
may object" means a point the session settled itself on 2026-12-11. "Errors
rule" means architecture/errors.md: a failure is never hidden behind an empty
value.

## Abgleich der Belegzeilen

What the review step offers for each receipt line after a scan, what is taken
over, and what the app learns from it. The visual layout of the review step is
redesigned elsewhere (session receipt-544); these criteria fix behavior and
state only, not layout, colours or wording (except the one hint text of B10).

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
same store is pre-filled (B2). The selection feedback for the line is sent
only when the line's product has a barcode; it sends the printed line
"Bananen Lose MT" as `raw`. For a product without a barcode no feedback is
sent, not even the printed line (changed 2026-12-22: coordinator 2026-12-22,
proposal, user may object).
Changed 2026-12-22: exception for a plain food (inventory GF6; coordinator
2026-12-22, proposal, user may object).
Except: a plain food (inventory, section "Plain foods") picked for a line
with "Bon-Zeile suchen" is not learned. A learned alias is stored where all
users read it, and nothing of a plain food reaches other users (inventory
GF6), so no alias is written for that line.
Given: at REWE I picked the plain food "Reis, roh" for the line "REIS 1KG"
and saved.
When: my next REWE receipt has the line "REIS 1KG".
Then: the line is not pre-filled with "Reis, roh" (B2); I pick it again.
No suggestion offers it either: the automatic suggestions of a line never
contain plain foods (product_search_hub GF12), so I find it with "Bon-Zeile
suchen".
And (inventory GF6, nothing of a plain food reaches other users; local
review 2026-12-23): no selection feedback is sent for a line with a plain
food, neither the printed line nor a barcode, also when I typed a barcode
for it in the editor. A line with an ordinary product sends feedback as
today.
Given (coordinator 2026-12-22, proposal, user may object): I already have my
own alias "REIS 1KG" → "Langkornreis" at REWE, and on a new REWE receipt I
replace it on that line with the plain food "Reis, roh" and save.
Then: the alias stays "REIS 1KG" → "Langkornreis"; my next REWE receipt with
that line is pre-filled with "Langkornreis" (B2), and I change it again.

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

### B10 – A line whose suggestion sources failed says so
Source: user 2026-12-11; errors rule; text, look, the one-source case and the
draft case per proposal 2026-12-11, user may object.
The suggestions of a line come from the yamt catalog of shared foods and from
the product search on the server, besides the learned assignments of B2 and
B9. Here "failed" means the source gave no answer (e.g. no connection, server
error), not that it answered with no hits.
Given: a receipt reaches the review step with its lines (the analysis itself
worked).
Then, per line:
| Catalog       | Product search | Line got a candidate (B8) | Line shows                                       |
| ------------- | -------------- | ------------------------- | ------------------------------------------------ |
| failed        | failed         | no                        | hint "Vorschläge konnten nicht geladen werden."  |
| failed        | answered       | no                        | hint "Vorschläge konnten nicht geladen werden."  |
| answered      | failed         | no                        | hint "Vorschläge konnten nicht geladen werden."  |
| failed        | answered       | yes ("Bananen lose")      | the suggestion "Bananen lose", no hint           |
| answered      | failed         | yes ("Bananen")           | the suggestion "Bananen", no hint                |
| answered      | answered       | no                        | no hint; the line is simply open, as today       |
| answered      | answered       | yes                       | the suggestion (B3), no hint                     |
A line pre-filled by my own exact alias (B2) has a product and shows no hint.
The hint is a short, quiet, small text line on the line's card, without a
button. The line stays open (B3), and I can search, scan a barcode or ignore
it as today.
When: the line gets a product (I accept, pick or scan one) or I ignore it.
Then: the hint is gone.
When: I leave the receipt and open it again later via "Fortsetzen" (E3, E6).
Then: the line still shows the hint, since resuming never asks the sources
again. A draft saved before this change shows no hint on its lines.
Must not: an error dialog or snackbar for these failures; raw error text on
the card; the receipt counted as a failed analysis (the review step opens with
all lines). No retry of the suggestions is offered here; no source decides one.
Not covered: a failure of only the learned assignments (B2, B9).
Phone only: whether the hint is readable on the card and quiet enough.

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

## Belegentwurf: zwischenspeichern und fortsetzen (#962)

Sources used below:

- **Issue** = GitHub issue text of #962 ("Belegscan: Fortschritt immer
  zwischenspeichern und nach einem Fehler fortsetzen"), including its
  acceptance list.
- **Decision 2026-12-09 (n)** = user decision n in session 962-receipt-draft
  on 2026-12-09:
  1. drafts, the receipt photos and PDF included, are stored only on the
     phone, never in the account;
  2. drafts never disappear by themselves; only the cook's "Verwerfen"
     deletes a draft and its files;
  3. a shared receipt is saved as a draft at once, before the analysis, like
     camera and file picker;
  4. the resume hint shows only at the top of the Vorrat, not at app start;
  5. several drafts show as one line „N Belege noch nicht fertig“ that leads
     to a list; with one draft the hint names store and date directly;
  6. "Verwerfen" after a partial save: the app asks the cook whether the
     items already saved stay in the Vorrat (user answer "fragen");
  7. after a successful save the photos and the PDF stay on the phone (wish
     from #357); a view for them comes only with the "Beleg prüfen" rebuild;
  8. on sign-out or with another account the draft stays on the phone but
     shows only for the account that made it;
  9. "Verwerfen" asks before it deletes;
  10. a draft that can no longer be read: its hint offers "Erneut
      analysieren" and "Verwerfen";
  11. a draft without an analysis result reads „Beleg vom 09.12., 14:30
      noch nicht analysiert“ (time the receipt was taken) with "Erneut
      analysieren“ and "Verwerfen".
- **Phone test 2026-12-10 (analysis)** = the user's words in the phone test
  of 2026-12-10, also recorded in issue #357 (comment 7580749113): no
  blocking dialog while the receipt is analysed; instead the hint at the top
  of the Vorrat shows a loading indicator while the analysis runs („einfach
  einen ladeindikator in die anzeige“, corrected to the Vorrat: „vorrat
  sorry“).
- **Decision 2026-12-10 (n)** = user decision n on 2026-12-10, passed on by
  the coordinator session:
  1. the review step never opens by itself when the analysis is finished;
     everywhere in the app a bar appears at the bottom: „Analyse ist fertig“
     with "Beleg öffnen" and "Später" („okay dann mit hinweis, analyse ist
     fertig, beleg öffnen, später“; „überall“);
  2. the bar lies at the bottom, stays until one of its two buttons is
     tapped, and does not block the app; it is not a dialog („leiste
     unten“);
  3. a failed analysis shows the same bar with „Analyse fehlgeschlagen“,
     "Erneut analysieren" and "Später"; the draft stays as „noch nicht
     analysiert“ in the Vorrat hint;
  4. while the analysis runs, the Vorrat hint shows a small loading circle,
     the text „Beleg vom <TT.MM.>, <HH:MM> wird analysiert …“ and
     "Verwerfen" as its only action (asks first as in E7, and stops the
     analysis);
  5. with 2 or more drafts, the line „N Belege noch nicht fertig“ shows the
     loading circle as soon as one of them is analysed; in the list that
     draft's entry reads „wird analysiert …“;
  6. a second scan may start while an analysis runs; each receipt is its
     own draft and is analysed on its own; when two finish, their bars come
     one after the other.
- **Session decision 2026-12-10 (n)** = picked by the coordinator session
  and told to the user on 2026-12-10, who did not object (the user decided
  that day that this is built in #962, „noch in 962 bauen“):
  1. after scanning I stay where I started the scan;
  2. "Erneut analysieren" also runs without a dialog (loading circle in the
     hint, then the bar);
  3. a receipt shared from another app opens yamt in the Vorrat while the
     analysis runs;
  4. the bar of a draft goes away when I act on that draft in the Vorrat
     hint or list ("Fortsetzen", "Erneut analysieren", confirmed
     "Verwerfen");
  5. if the analysis ends while yamt is in the background, the bar is there
     when I come back;
  6. if the app was closed during the analysis, no bar shows at the next
     start; only the Vorrat hint „noch nicht analysiert“ (E4);
  7. "Beleg öffnen" opens the review step on top of whatever is open (a
     page, a sheet, a dialog, the Kochmodus); going back from the review
     step returns to exactly that place, unchanged (the coordinator's
     default; told to the user with the phone test steps);
  8. when the signed-in account changes or I sign out, every pending bar
     goes away and no bar shows for analyses started under the previous
     account; their drafts stay with their owner as in E15 (a small gap
     the coordinator decided under the user's rule „Kleinkram entscheidest
     du selbst“, reported to the user as „Entschieden“);
  9. an older analysis of a draft never speaks for a newer one: when a
     second analysis of the same draft was started, the end of the first
     one changes nothing; only the newest analysis brings the bar and the
     result;
  10. an unreadable draft (E14) that already put items into the Vorrat by a
      partial save keeps knowing those items: "Verwerfen" asks about them
      as in E7, and "Erneut analysieren" is not offered for it, because a
      new analysis followed by a save would write those items a second time
      (E11).
  Points 9 and 10 are small gaps the coordinator decided under the same
  rule, reported to the user as „Entschieden“.

Standing rules that also hold here: the app never picks a Vorrat product for
a line by itself (B2, B3); user-facing texts say "wir". The review step's
layout and its line buttons are reworked elsewhere (#544); these criteria fix
behavior and state, and name only the resume hint and the save error.

Words used below:
- *draft* ("Entwurf"): one unfinished receipt: its photos or PDF, the
  analysis result once there is one, and every change made in the review
  step.
- *resume hint*: the hint that offers "Fortsetzen" and "Verwerfen" for a
  draft (E6).
- *partial save*: a save to the Vorrat that stopped after it wrote some, but
  not all, of the receipt's products, Vorrat items and learned aliases.

### E1 – Every receipt becomes a draft before the analysis starts
Source: issue ("Nach der KI-Analyse werden die Fotos/PDF … gespeichert");
decision 2026-12-09 (3).
| How the receipt comes in                         | Expected                                                     |
| ------------------------------------------------ | ------------------------------------------------------------ |
| Camera, 1 page, confirmed                        | A draft with that photo exists before the analysis starts    |
| Camera, 3 pages of a long receipt, confirmed     | One draft with all 3 photos, in their order                  |
| File picker, one PDF                             | A draft with that PDF exists before the analysis starts      |
| File picker, 2 images                            | One draft with both images                                   |
| Shared from another app (share), app was open    | A draft with the shared file exists before the analysis starts |
| Shared from another app, app was closed          | Same; the draft exists even if the app is closed again during the analysis |
| Camera or file picker cancelled, no photo        | No draft                                                     |

### E2 – The draft keeps its own copy of the photos and the PDF
Source: issue ("Die Fotos bleiben erhalten", "Verwerfen löscht den Entwurf
und seine Fotos"); decision 2026-12-09 (1), (2).
Given: a draft made from a photo or a shared file.
When: the original file is gone later (the phone cleared its temporary
files, or I deleted the file in the app I shared it from).
Then: the draft still has its photo or PDF; "Erneut analysieren" (E4) and
"Fortsetzen" (E6) still work.

### E3 – The analysis result is kept; resuming never analyzes again
Source: issue ("damit nie zweimal analysiert werden muss"; acceptance
"Fortsetzen bringt den exakten Stand zurück, ohne neue KI-Analyse").
Given: the analysis of a receipt finished, and the app is closed (killed by
the system, crashed, or swiped away) before I saved it.
When: I tap "Fortsetzen" on its resume hint.
Then: the review step opens with the same lines, store and date as after the
analysis; no new receipt analysis is requested.

### E4 – A failed or unfinished analysis can run again with the same photos
Changed 2026-12-10: the analysis no longer runs in a blocking dialog (E18),
so the cancel row no longer assumes the dialog's cancel button; "Erneut
analysieren" runs without a dialog too (session decision 2026-12-10 (2)),
and "Verwerfen" during the analysis stops it (decision 2026-12-10 (4)).
Source: issue ("Fehler bei der KI-Analyse: Die Fotos bleiben erhalten,
„Erneut analysieren“ ohne neues Fotografieren"; acceptance "erneut
analysieren mit denselben Fotos"); decision 2026-12-09 (2); decision
2026-12-10 (3), (4); session decision 2026-12-10 (2), (6), (9).
| Situation                                                  | Expected                                                    |
| ---------------------------------------------------------- | ----------------------------------------------------------- |
| The analysis fails (no network, AI error)                  | The draft stays with its photos; "Erneut analysieren" is offered |
| The app is closed while the analysis runs                  | The draft stays with its photos; on its resume hint "Erneut analysieren" is offered; at the next start no bar of E20 shows |
| I tap "Erneut analysieren" (in the Vorrat hint or in the bar of E20) | The analysis runs again with the draft's photos or PDF; no camera or file picker opens; no blocking dialog shows; the hint shows the draft as being analysed (E19) |
| The running analysis is stopped before it ends, in any way other than "Verwerfen" | The draft stays with its photos (only "Verwerfen" deletes it) |
| I tap "Verwerfen" while the analysis runs and confirm (E7) | The analysis stops; the draft and its photos are gone; no bar of E20 shows for it |
| I tap "Verwerfen" while the analysis runs and cancel the question | The draft stays and its analysis goes on |
| "Erneut analysieren" fails again                           | The draft still stays; the bar „Analyse fehlgeschlagen“ shows again (E20); I can try again |
| My analysis runs; I sign out and in again (hint „noch nicht analysiert“, E15); I tap "Erneut analysieren"; the first analysis ends before the second | Nothing happens for the first one: no bar, no result kept from it; the hint keeps the loading circle (E19) until the second analysis ends (session decision 2026-12-10 (9)) |
| … then the second analysis ends                            | Its bar shows (E20); "Beleg öffnen" or "Fortsetzen" opens the second analysis' result |
| The first analysis fails after the second was started      | Nothing happens for it; no „Analyse fehlgeschlagen“ bar; the second analysis goes on |
Must not: a bar, the hint or the review step shows the result or the end of
an older analysis of a draft once a newer one was started (session decision
2026-12-10 (9)).

### E5 – Every change in the review step is kept at once
Source: issue ("Während der Prüfung wird jede Änderung gespeichert";
acceptance "Fortsetzen bringt den exakten Stand zurück").
Given: an open review step. I make one of the changes below, and right
after it the app is closed (killed, crashed, battery empty).
When: I open the app again and tap "Fortsetzen".
Then: the review step shows exactly the state after that change.
| Change I made just before the app closed                         | After "Fortsetzen"                                   |
| ---------------------------------------------------------------- | ---------------------------------------------------- |
| Picked "Bananen" for the line "Bananen Lose MT"                  | The line has "Bananen" as its product                |
| Accepted the suggestion of a line (B4)                           | The line has that product                            |
| Scanned a barcode for a line and took the product                | The line has that product                            |
| Changed the amount of a line from 1 to 3                         | The line shows 3                                     |
| Changed the price of a line from 1,99 € to 2,49 €                | The line shows 2,49 €                                |
| Ignored (deselected) a line                                      | The line is ignored                                  |
| Took an ignored line back in                                     | The line is not ignored                              |
| Added a line by hand                                             | The added line is there                              |
| Changed the store from "REWE" to "Edeka"                         | The store is "Edeka"                                 |
| Changed the date from 08.12. to 07.12.                           | The date is 07.12.                                   |
Must not: a line that only showed a suggestion before is selected after
"Fortsetzen" (B3, B6); a line pre-filled from my own exact alias (B2) loses
its product.
Phone only: that the state survives a real system kill, e.g. while the
camera for a barcode is open.

### E6 – A resume hint offers "Fortsetzen" and "Verwerfen"
Changed 2026-12-09: place, several drafts and the draft without analysis
settled (decisions 2026-12-09 (4), (5), (11)).
Source: issue ("Beleg von <Laden>, <Datum> noch nicht fertig. Fortsetzen /
Verwerfen"); decision 2026-12-09 (4), (5), (11).
| Drafts on the phone (my account)                              | At the top of the Vorrat                                       |
| ------------------------------------------------------------- | -------------------------------------------------------------- |
| None                                                          | No hint                                                        |
| 1 draft, store "REWE", receipt date 08.12.                    | „Beleg von REWE, 08.12. noch nicht fertig.“ with "Fortsetzen" and "Verwerfen" |
| 1 draft without analysis result, taken 09.12. at 14:30        | „Beleg vom 09.12., 14:30 noch nicht analysiert“ with "Erneut analysieren" and "Verwerfen" |
| 2 drafts                                                      | One line „2 Belege noch nicht fertig“; tapping it opens a list of both drafts |
| 3 drafts                                                      | One line „3 Belege noch nicht fertig“; tapping it opens a list of all 3 |
In the list each draft shows as the single hint would show it (store and
date, or taken time for a draft without analysis) and offers the same
actions. "Fortsetzen" opens the review step of that draft as in E3 and E5;
"Erneut analysieren" works as in E4.
Must not: the hint shows at app start or anywhere outside the Vorrat
(decision 2026-12-09 (4)).
The date in the store hint has no year („08.12.“), like the hint without
analysis (session decision 2026-12-09).
Changed 2026-12-10: a draft whose analysis is still running shows in the
hint, in the line „N Belege noch nicht fertig“ and in the list as in E19
(decision 2026-12-10 (4), (5)); the rows above describe drafts whose
analysis is not running.

### E7 – "Verwerfen" deletes the draft and its files
Changed 2026-12-09: confirmation and partial save settled (decisions
2026-12-09 (6), (9)).
Source: issue ("Bewusstes „Verwerfen“ löscht den Entwurf"; acceptance
"Verwerfen löscht den Entwurf und seine Fotos"); decision 2026-12-09 (2),
(6), (9).
| Situation                                                        | Expected                                                     |
| ---------------------------------------------------------------- | ------------------------------------------------------------ |
| I tap "Verwerfen" on a draft with 2 photos and a half-done review | The app asks first; nothing is deleted yet                   |
| I confirm                                                        | The draft, its analysis result, its review changes and its 2 photos are gone from the phone; its hint does not show again |
| I cancel the question                                            | The draft stays as it was, hint included                     |
| A partial save wrote 3 of 5 Vorrat items, then I tap "Verwerfen" | The app also asks whether the 3 saved items stay in the Vorrat |
| … and I choose that they stay                                    | The 3 items stay in the Vorrat; the draft and its files are gone |
| … and I choose that they go                                      | The 3 items are removed from the Vorrat; the draft and its files are gone |
| No partial save happened                                         | No question about Vorrat items                               |
Must not: "Verwerfen" adds anything to the Vorrat. Whether the two questions
are one dialog or two is not fixed.
The same holds for a draft that can no longer be read (E14).

### E8 – A draft never disappears by itself
Source: decision 2026-12-09 (2); issue (examples under "Problem").
| What happens to an unsaved draft                                   | Expected                          |
| ------------------------------------------------------------------ | --------------------------------- |
| I leave the review step by back gesture or its close button        | Draft stays, resume hint shows    |
| The app is closed, crashes or is killed by the system              | Draft stays, resume hint shows    |
| The phone restarts                                                 | Draft stays, resume hint shows    |
| The app is updated to a new version                                | Draft stays, resume hint shows    |
| 30 days pass without me opening it                                 | Draft stays, resume hint shows    |
| Saving to the Vorrat fails                                         | Draft stays (E10)                 |
| The analysis fails or is cancelled                                 | Draft stays (E4)                  |

### E9 – A successful save ends the draft
Changed 2026-12-09: the photos stay (decision 2026-12-09 (7)).
Source: issue ("noch nicht fertig" names only unfinished receipts); decision
2026-12-09 (7).
Given: a draft with 2 photos in the review step.
When: I save it and the save to the Vorrat succeeds.
Then: the receipt no longer shows as unfinished (no hint, not in the list of
E6, no "Fortsetzen"); its 2 photos stay on the phone.
Not in #962: a view of the kept photos; it comes with the "Beleg prüfen"
rebuild.

### E10 – A failed save keeps the draft and offers a retry
Source: issue ("Fehler beim Speichern in den Vorrat: Der Entwurf bleibt
erhalten, man kann es erneut versuchen"; acceptance "erneut versuchen ist
möglich").
Given: the review step of a receipt with 5 lines to save.
When: the save to the Vorrat fails (e.g. no network).
Then: the review step stays open with all my changes, an error shows with a
way to try again, and the draft stays (E8). Trying again saves the receipt
as in E11.
Given: the same failure, and I close the app instead of trying again.
Then: the resume hint shows, and "Fortsetzen" brings back the review step
with all my changes; saving from there works as in E11.

### E11 – Saving again after a partial save doubles nothing and undoes nothing
Source: issue ("Schon gespeicherte Zeilen dürfen dabei nicht doppelt im
Vorrat landen", "Das Speichern muss wiederholbar sein, ohne Doppelte zu
erzeugen"; acceptance "keine doppelten Vorratsartikel"; "Beim Belegscan darf
nie Arbeit verloren gehen").
Rule: after a failed or partial save, saving the same draft again leaves
each line of the receipt in the Vorrat exactly once, and leaves every change
made to an already saved item in the meantime as it is.
Example receipt: 5 lines; "Bananen Lose MT" (1 kg) picked as "Bananen",
"Hafermilch" picked as a product I created new in this review, 3 more lines
with existing products.
| What the first try wrote, and what happened before the retry                    | After the successful retry                                          |
| ------------------------------------------------------------------------------- | ------------------------------------------------------------------- |
| Nothing                                                                          | 5 Vorrat items, each once                                           |
| The new product "Hafermilch", no Vorrat items                                    | "Hafermilch" exists once as a product; 5 Vorrat items, each once     |
| 3 of the 5 Vorrat items                                                          | 5 Vorrat items, each once                                           |
| All 5 Vorrat items, but not the learned aliases                                  | 5 Vorrat items, each once; each alias written once                  |
| Everything, but the app did not learn that it worked (connection dropped at the end) | Nothing is written twice; the draft ends (E9)                    |
| "Bananen" saved; I ate 100 g from it (1 kg → 900 g)                              | "Bananen" still has 900 g, once                                     |
| "Bananen" saved; I used it in a cooked meal (Kochmodus or Mahlzeit kochen)       | "Bananen" keeps the amount after cooking, once                      |
| "Bananen" saved; I changed its amount or best-before date by hand                | My change stays                                                     |
| "Bananen" saved; I deleted it from the Vorrat                                    | "Bananen" does not come back                                        |
| "Bananen" saved; a household member ate from it or changed it                   | Their change stays                                                  |
| The alias "Bananen Lose MT" → "Bananen" (REWE) written                           | It is not written or counted a second time; the selection feedback for the line is sent once (B7) |
Phone only: the household-member row as seen on the second account.
A draft that can no longer be read after a partial save is never analysed
again, so it cannot be saved a second time (E14).

### E12 – Several drafts can be open at the same time
Changed 2026-12-09: how several drafts show settled (decision 2026-12-09
(5)).
Source: issue ("Mehrere unfertige Belege gleichzeitig sind möglich");
decision 2026-12-09 (5).
Given: an unsaved draft from REWE, 08.12.2026.
When: I scan a second receipt from Edeka, 09.12.2026, and leave it unsaved
too.
Then: both drafts exist and show as in E6 („2 Belege noch nicht fertig“);
each can be resumed and discarded on its own; resuming one shows only its
own lines and changes; "Verwerfen" or saving on one leaves the other as it
is.

### E13 – Drafts stay on the phone only
Source: decision 2026-12-09 (1).
Given: a draft with photos and a half-done review.
Then: no part of the draft (photos, PDF, analysis result, review changes) is
written to the account or the server while it is a draft. The analysis
itself still sends the photos to the AI, as before.
Phone only: that the same account on a second phone shows no resume hint.

### E14 – A stored draft that can no longer be read
Changed 2026-12-09: the hint's actions settled (decision 2026-12-09 (10)).
Source: decision 2026-12-09 (2), (10); standing rule "no backward
compatibility, strict parsing"; session decision 2026-12-10 (10).
Given: a draft stored by an older app version that the new version cannot
read, with its photos still on the phone.
Then: the draft does not disappear by itself, and no partly read state is
shown as if it were complete. Its hint offers "Erneut analysieren" (runs the
analysis again with the kept photos or PDF, as in E4) and "Verwerfen" (as in
E7).
Changed 2026-12-10: an unreadable draft after a partial save (session
decision 2026-12-10 (10)).
| Unreadable draft                                              | Expected                                                        |
| ------------------------------------------------------------- | --------------------------------------------------------------- |
| No partial save happened                                      | The hint offers "Erneut analysieren" and "Verwerfen" (as above) |
| A partial save had written 3 of its 5 Vorrat items            | The hint offers only "Verwerfen"; no "Erneut analysieren"       |
| … I tap "Verwerfen"                                           | The app asks first, and asks whether the 3 saved items stay in the Vorrat, exactly as in E7 |
| … and I choose that they stay                                 | The 3 items stay in the Vorrat; the draft and its files are gone |
| … and I choose that they go                                   | The 3 items are removed from the Vorrat; the draft and its files are gone |
Must not: the app loses track of the items a partial save already wrote
because the rest of the draft cannot be read; "Erneut analysieren" is
offered for such a draft (a new analysis and a save would write the 3 items
a second time, against E11).

### E15 – A draft shows only for the account that made it
Changed 2026-12-10: bars and running analyses on an account switch (session
decision 2026-12-10 (8)).
Source: decision 2026-12-09 (8), (1), (2); session decision 2026-12-10 (8).
| Situation                                                         | Expected                                              |
| ----------------------------------------------------------------- | ----------------------------------------------------- |
| I have a draft and sign out                                       | The draft and its photos stay on the phone            |
| Another account signs in on the same phone                        | No hint and no list entry for my draft                |
| I sign in again with my account                                   | My draft is back with its hint, in the state I left it |
| Both accounts have drafts on the same phone                       | Each account sees only its own drafts                 |
| My analysis runs or its bar (E20) is shown; I sign out or another account signs in | No bar for my draft shows to the other account, not even when my analysis ends later; my draft stays on the phone |
| … then I sign in again with my account                            | No bar; my draft's hint shows „noch nicht analysiert“ if no analysis result was stored, or store and date with "Fortsetzen" if it was (E6) |

### E16 – The list of unfinished receipts lies above the bottom bar
Source: user's phone test 2026-12-10 (the list opened behind the bottom
navigation bar and hid the second receipt; "diese leiste unten hat keinen
indikator für runterziehen oder kein x").
Given: 2 or more drafts, so the top of the Vorrat shows „N Belege noch nicht
fertig“ (E6).
When: I tap that line and the list opens.
Then: the list lies above the bottom navigation bar; every draft in it is
visible or can be reached by scrolling when the list is long; the list shows
the drag handle at its top, like the app's other bottom sheets (e.g. the
Vorrat sort sheet).
| Drafts | Expected                                                          |
| ------ | ----------------------------------------------------------------- |
| 2      | Both entries visible with their actions, none under the bottom bar |
| 3      | All 3 entries visible or reachable by scrolling                   |
| 10     | The list scrolls; the last entry and its actions can be reached   |
Must not: an entry or its actions are covered by the bottom navigation bar.
Phone only: how it looks with the real bottom bar and system navigation.

### E17 – Closing "Händler anpassen" without saving changes nothing
Source: user's phone test 2026-12-10 (opening the dialog and closing it again
crashed the app with a red error screen).
Given: the review step of a receipt with the store "REWE".
When: I tap the store name; the dialog "Händler anpassen" opens.
| What I do in the dialog                                   | Expected                                              |
| --------------------------------------------------------- | ----------------------------------------------------- |
| Tap "Abbrechen"                                           | Dialog closes; review step intact; store stays "REWE" |
| Type "Edeka", then tap "Abbrechen"                        | Dialog closes; store stays "REWE"                     |
| Tap outside the dialog                                    | Dialog closes; review step intact; store stays "REWE" |
| Close it with the system back gesture or button           | Dialog closes; review step intact; store stays "REWE" |
| Type "Edeka" and save                                     | Store is "Edeka" (and kept in the draft, E5)          |
| Open the dialog again after closing it, then close it     | Same as above; no error                               |
Must not: any of these shows an error screen or ends the review step.

### E18 – No blocking dialog while a receipt is analysed
Changed 2026-12-10: where I am after the scan settled, for a shared receipt
too (session decision 2026-12-10 (1), (3)).
Source: phone test 2026-12-10 (analysis) („keinen blockenden popup zeigen“);
decision 2026-12-09 (3); decision 2026-12-10 (1); session decision
2026-12-10 (1), (3).
Given: I confirm a receipt in one of the ways below.
When: its draft exists (E1) and the analysis starts.
Then: no dialog covers the app while the analysis runs, and I can keep using
the app (switch tabs, scroll the Vorrat, leave pages) during the analysis.
| How the receipt comes in                  | Where I am while the analysis runs                            |
| ----------------------------------------- | ------------------------------------------------------------- |
| Camera, 1 page, confirmed                 | Back on the page where I started the scan; no blocking dialog |
| Camera, 3 pages, confirmed                | Same                                                          |
| File picker, one PDF                      | Same                                                          |
| Shared from another app (app open or closed before) | In the Vorrat, where the hint shows the draft as being analysed (E19); no blocking dialog |
Must not: a dialog that blocks the app shows from the start of the analysis
until it ends; the review step opens by itself (decision 2026-12-10 (1)).

### E19 – The Vorrat hint shows a draft that is being analysed
Changed 2026-12-10: text, action and several drafts settled (decision
2026-12-10 (4), (5)).
Source: phone test 2026-12-10 (analysis) („einfach einen ladeindikator in
die anzeige“, „vorrat sorry“); decision 2026-12-10 (3), (4), (5); E4, E6
for the state after the analysis.
Given: 1 draft, taken 10.12. at 14:30, whose analysis has just started.
| Situation                                     | At the top of the Vorrat                                                    |
| --------------------------------------------- | --------------------------------------------------------------------------- |
| The analysis runs                             | A small loading circle, „Beleg vom 10.12., 14:30 wird analysiert …“, and "Verwerfen" as the only action |
| I tap "Verwerfen" while it runs               | The app asks first as in E7; on confirm the analysis stops and the draft is gone (E4) |
| The analysis fails (no network, AI error)     | No loading circle; „Beleg vom 10.12., 14:30 noch nicht analysiert“ with "Erneut analysieren" and "Verwerfen" (E4, E6) |
| The analysis succeeds and the draft is not yet saved | No loading circle; the hint shows the draft as in E6 (store and date, "Fortsetzen", "Verwerfen") |
| The app is closed while the analysis runs, then opened again | No loading circle; the hint is as after a failed analysis (E4); no bar of E20 |
With 2 or more drafts:
| Drafts                                                    | At the top of the Vorrat, and in the list (E6, E16)                    |
| --------------------------------------------------------- | ---------------------------------------------------------------------- |
| 2 drafts, one being analysed                              | The line „2 Belege noch nicht fertig“ shows the loading circle; in the list the analysed draft's entry reads „wird analysiert …“ with "Verwerfen" only; the other entry is as in E6 |
| 3 drafts, two being analysed                              | The line „3 Belege noch nicht fertig“ shows the loading circle; both analysed entries read „wird analysiert …“ |
| 2 drafts, none being analysed (any more)                  | The line shows no loading circle (E6)                                  |
Must not: the hint offers "Fortsetzen" or "Erneut analysieren" while the
analysis runs; the loading circle shows anywhere outside the Vorrat hint
(not in the diary), or stays after the analysis ended.
Phone only: how the loading circle looks and moves.

### E20 – A bar at the bottom tells me when the analysis has ended
Changed 2026-12-10: the bar after acting in the Vorrat, in the background,
after an app close, and where "Beleg öffnen" leads settled (session decision
2026-12-10 (4)–(7)).
Source: decision 2026-12-10 (1), (2), (3), (6); session decision 2026-12-10
(2), (4), (5), (6), (7), (8).
Given: a draft whose analysis runs; I am anywhere in the app (diary, Vorrat,
another tab, another page, a sheet, a dialog, the Kochmodus).
| What happens                                   | Expected                                                              |
| ---------------------------------------------- | --------------------------------------------------------------------- |
| The analysis succeeds                          | A bar at the bottom: „Analyse ist fertig“ with "Beleg öffnen" and "Später"; the review step does not open by itself |
| I tap "Beleg öffnen"                           | The review step of that draft opens on top of what is open, as with "Fortsetzen" (E3); the bar is gone |
| I go back from that review step                | I am back at exactly the place where I tapped "Beleg öffnen" (page, sheet, dialog or Kochmodus), unchanged |
| I tap "Später"                                 | The bar is gone; the draft stays in the Vorrat hint with "Fortsetzen" (E6) |
| The analysis fails (no network, AI error)      | A bar at the bottom: „Analyse fehlgeschlagen“ with "Erneut analysieren" and "Später" |
| I tap "Erneut analysieren" in that bar         | The bar is gone; the analysis runs again as in E4, without a dialog; the hint shows it as in E19 |
| I tap "Später" in that bar                     | The bar is gone; the draft stays as „noch nicht analysiert“ in the Vorrat hint (E6) |
| The bar is shown and I tap "Fortsetzen" for that draft in the Vorrat hint or list | The bar is gone; the review step opens (E3) |
| The bar is shown and I tap "Erneut analysieren" for that draft in the Vorrat hint or list | The bar is gone; the analysis runs again (E4, E19) |
| The bar is shown and I tap "Verwerfen" for that draft in the Vorrat hint or list and confirm | The bar is gone; the draft is gone (E7) |
| … and I cancel the "Verwerfen" question        | The bar stays                                                         |
| I do nothing, switch tabs, scroll              | The bar stays until I tap one of its buttons or act on the draft in the Vorrat as above; the app around it can be used |
| I left or closed the page where I started the scan before the analysis ended | The bar still shows when the analysis ends, wherever I am then |
| The analysis ends while yamt is in the background | The bar is there when I come back to yamt                          |
| The app was closed during the analysis         | No bar at the next start; only the Vorrat hint „noch nicht analysiert“ (E4) |
| Two analyses end close together                | Their bars come one after the other: the second shows once the first is closed |
| The draft was discarded during the analysis (E19) | No bar for it                                                       |
| The bar of another draft is shown and I act on this draft in the Vorrat | The other draft's bar stays                                 |
| Two analyses of the same draft run (E4) and the older one ends first | No bar for the older one; the bar comes when the newer one ends, and "Beleg öffnen" opens the newer result (session decision 2026-12-10 (9)) |
| A bar is shown and I sign out or another account signs in | The bar is gone at once; "Beleg öffnen" can no longer be reached for it (E15) |
| An analysis started under my account ends after I signed out or another account signed in | No bar shows; the draft stays with me as in E15 |
Must not: the bar is a dialog or blocks the app; it goes away by itself
after a time or because I change pages; the review step opens without
"Beleg öffnen" or "Fortsetzen"; going back from the review step lands
somewhere else than where I was.
Phone only: that the bar lies above the bottom navigation bar and the system
navigation, and is not covered by them.

### E21 – A second receipt can be scanned while one is being analysed
Source: decision 2026-12-10 (6); E12.
Given: the analysis of a REWE receipt runs.
When: I scan an Edeka receipt.
Then: the scan works; the Edeka receipt becomes its own draft (E1) and is
analysed on its own; both show in the Vorrat as in E19 („2 Belege noch nicht
fertig“ with the loading circle); each analysis ends with its own bar (E20).
| What happens next                                      | Expected                                                         |
| ------------------------------------------------------ | ---------------------------------------------------------------- |
| The REWE analysis fails, the Edeka analysis succeeds   | REWE: „Analyse fehlgeschlagen“ bar; Edeka: „Analyse ist fertig“ bar; one after the other |
| I discard the REWE draft while both run                | Only the REWE analysis stops; the Edeka analysis goes on         |
Must not: the second scan waits for the first analysis, or replaces or
mixes with the first draft.

## Selbst angelegte Produkte aus dem Beleg teilen (bug 2026-12-17)

What happens to the product of a receipt line when I save the receipt: what
goes into the yamt catalog of shared foods, what is recorded for its barcode,
and what the learned alias of the line points to. Bug: a product I created
myself in "Beleg prüfen" (search, then "Erstellen"), with a barcode, stayed a
Vorrat item only; a later barcode scan of the package did not find it.

Sources used below:

- **Rules 2026-11-02** = the user's case-by-case decisions of 2026-11-02 on
  what a picked food shares, for a new Vorrat item from the product search and
  for swapping the product: (1) an AI estimate stays private, no catalog, no
  barcode; (2) a catalog product picked unchanged: the item points at it, its
  barcode is recorded; (4) a hit from the search server: new catalog product
  and its barcode; (5) a product I typed myself goes into the catalog only
  with a barcode, without one it stays private. Reason given: private
  home-made foods (e.g. "Omas Linsensuppe") must not show in everyone's
  search; a barcode means a packaged product worth sharing.
- **User 2026-12-17 (a)** = "es soll überall erstellt werden wo man produkte
  selbst anlegt mit barcode. ohne barcode ist es eine andere sache."
- **User 2026-12-17 (b)** = "eigenen vorrat soll er nicht suchen, weil es
  theoretisch im katalog oder im suchserver vorhanden sein muss. ohne wäre es
  nie in den vorrat gekommen."
- **User 2026-12-17 (c)** = "wenn ein beleg gescannt wurde muss auch der
  alias vom beleg abgelegt werden damit andere nutzer beim scan ihres belegs
  das produkt als vorschlag bekommen."
- **Proposal 2026-12-17** = a point this criteria run settled itself (user
  rule 2026-12-10, small gaps), user may object.

Example used below: at REWE the printed line "BOOSTER MATE MANGO" has no
candidate. I search, tap "Erstellen" and type "Booster Mate-Mango", 0.5 l,
21 kcal / 100 ml, with the barcode 4260123456789.

The same rule for the other places where I create a product myself:
inventory K52.

### B11 – A receipt line's product is shared like a new Vorrat item
Source: per row.
Given: a receipt line whose product I got as in the first column.
When: I save the receipt and the save succeeds.
| How I got the line's product                          | After the save                                                                                                     | Source |
| ----------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------ | ------ |
| typed myself ("Erstellen"), with barcode 4260123456789 | a catalog product "Booster Mate-Mango" with my name, size and nutrition values exists; 4260123456789 is recorded for it; my Vorrat item points at it | User 2026-12-17 (a); rule 5 |
| typed myself, no barcode                              | no catalog product, nothing recorded for a barcode; only my Vorrat item has the product                           | rule 5; User 2026-12-17 (a) |
| a product hit from the search server (not a plain food, see the last row) | a new catalog product with the hit's data; its barcode is recorded for it; my Vorrat item points at it           | rule 4; proposal 2026-12-17 (receipt path) |
| a catalog product, picked unchanged                    | no new catalog product; my Vorrat item points at the picked one; its barcode is recorded for it                  | rule 2; proposal 2026-12-17 (receipt path) |
| an AI estimate ("KI")                                  | no catalog product, nothing recorded for a barcode; only my Vorrat item has it                                    | rule 1; proposal 2026-12-17 (receipt path) |
| a plain food from the search ("Bon-Zeile suchen")      | no catalog product, nothing recorded for a barcode; only my Vorrat item has it; no learned alias (B7, B14); its amount as in inventory GF17 | inventory GF6, GF17; coordinator 2026-12-22 (alias), proposal, user may object |
Changed 2026-12-22: row "a plain food" added, row "a hit from the search
server" narrowed to product hits (inventory GF6).
Must not: my Vorrat item points at a catalog product that does not exist.
Not decided / not covered by the fix of 2026-12-17, separate issue: a later
receipt line pre-filled from the learned alias of a private product (typed
without barcode, or AI estimate; see B14) gives a Vorrat item that points at
an id that is not in the catalog. This was so before the fix and the fix does
not change it. It waits for the open question in B14 on how a private
product's alias works.
Not covered: a catalog product I picked and then changed in the editor (rule
3 of 2026-11-02 on the receipt path).

### B12 – Nothing is shared for a line that is not saved
Source: B6; E7; E11; proposal 2026-12-17 (the catalog product and the
barcode follow the save, as the alias does); last row: proposal 2026-12-17,
user may object.
| Situation                                                                                 | Catalog and barcode                                          |
| ----------------------------------------------------------------------------------------- | ------------------------------------------------------------ |
| I created "Booster Mate-Mango" with barcode for a line, then ignored the line, and saved  | nothing written for "Booster Mate-Mango"                     |
| I created it for a line, then picked another product for that line, and saved             | nothing written for "Booster Mate-Mango"                     |
| I created it for a line, then discarded the draft ("Verwerfen", E7)                        | nothing written for "Booster Mate-Mango"                     |
| The first save failed after the catalog product was written; I save again (E10, E11)      | "Booster Mate-Mango" exists once in the catalog; its barcode is recorded once |
| Two lines of one receipt both have "Booster Mate-Mango" (created for the first, picked for the second), and I save | "Booster Mate-Mango" exists once in the catalog; its barcode is recorded once; both Vorrat items point at it |

### B13 – A later barcode scan finds the product I created on a receipt
Source: User 2026-12-17 (a), (b); inventory K2 (unchanged).
Given: I saved the receipt of the example (B11, first row).
| Where the barcode 4260123456789 is scanned later                         | Expected                                                         |
| ------------------------------------------------------------------------ | ---------------------------------------------------------------- |
| I scan it in the product search ("Barcode")                               | "Booster Mate-Mango" is found, with 0.5 l and 21 kcal / 100 ml    |
| I scan it in the product editor                                           | "Booster Mate-Mango" is found, with the same values               |
| I deleted my Vorrat item first, then scan it in the product search        | "Booster Mate-Mango" is still found                               |
| Another user, not in my household, scans it in the product search        | "Booster Mate-Mango" is found, with the same values               |
Given: I typed "Booster Mate-Mango" without a barcode on a receipt (B11,
second row), the barcode is unknown to the catalog and the search server,
and I later scan 4260123456789.
Then: it is not found through my Vorrat item; the scan answers as for any
unknown barcode.
Not decided: the barcode the user reported (4044703006392) is also known to
the search server, as a different entry without nutrition values. Which of
the two the scan shows first, or whether it shows both, is open.
Must not: a product that exists only as a Vorrat item is found by its
barcode (User 2026-12-17 (b)). What happens once a found product is in my
Vorrat (inventory K2) is unchanged.
Phone only: the camera scan itself, and the row "another user" on a real
second account (a test can check it with a second signed-in user and the
catalog).

### B14 – The learned alias of the line points to the catalog product
Source: User 2026-12-17 (c); B7; rule 5 (reason: private foods not in
everyone's search).
Given: I saved the receipt of the example (B11, first row).
Then: the learned alias for the printed line "BOOSTER MATE MANGO" at REWE
points to the catalog product "Booster Mate-Mango", the same one the barcode
finds (B13). My next REWE receipt with that line is pre-filled with it (B2).
For other users the alias counts as my assignment of that product to that
line (B9).
Not decided: B9 shows others' assignments only when two or more other users
made them, while User 2026-12-17 (c) asks that other users get the product
as a suggestion. Whether one user's assignment is enough is open.
Given: I typed a product without a barcode (B11, second row) or took an AI
estimate (fifth row) for the line, and saved.
Must not (goal): that private product is ever suggested or pre-filled on
another user's receipt.
Not decided / not covered by the fix of 2026-12-17, separate issue: today
the learned alias of such a line is stored where all users read it, with the
private product inside, so another user's receipt with the same printed line
at the same store can get it as a candidate. The "Must not" above is not
met, and was not met before the fix. No source decides yet whether the alias
of a private product is learned for me alone (then my own next receipt with
the same line is pre-filled with it, B2) or not learned at all. Open question
for the user: "Soll die Zuordnung einer Belegzeile zu einem privaten Produkt
nur für mich gelernt werden, oder gar nicht?"
This open part covers a product typed without a barcode and an AI estimate
only. A plain food is decided (changed 2026-12-22; inventory GF6;
coordinator 2026-12-22, proposal, user may object):
Given: I picked the plain food "Reis, roh" for the line "REIS 1KG" at REWE
(B11, last row) and saved.
Then: no learned alias is stored for that line, neither for me nor for all
users (B7). Another user's REWE receipt with "REIS 1KG" gets nothing of
mine for that line; my own next one is not pre-filled.
Phone only: what the other user sees on their own receipt.

### B15 – A new product for a line does not take the old product's barcode
Source: emulator test finding 2026-12-19; orchestrator decision 2026-12-19
(„der Fund gehört auf deinen Branch“); User 2026-12-17 (a) (a barcode decides
sharing); B11 „Must not“ spirit; last Given: proposal 2026-12-19, user may
object.
Given: on „Beleg prüfen“ a line already has a product, e.g. a search-server
hit with the barcode 4015637019086.
When: I open the line, tap „Produkt wechseln“ (or „Produkt suchen“), then
„Erstellen“, and type "Booster Mate-Mango".
Then: the barcode field of the editor starts empty.
| What I do with the barcode field | The new product's barcode |
| -------------------------------- | ------------------------- |
| nothing                          | none                      |
| I type 4260123456789             | 4260123456789             |
| I scan 4260123456789             | 4260123456789             |
| I tap „Hat keinen“               | none                      |
After the save, B11 applies as for any product I typed myself: with
4260123456789 it is shared under that barcode; without a barcode it stays
private.
Given: I scan a barcode for the line, nobody knows it, and I tap „Selbst
eintragen“.
Then: the editor starts with the scanned barcode filled in (the package in my
hand), as before. Changed 2026-12-29 (#350): the scan happens in the search
(B18), so the code is the one in the search field; when I type a name over it
the editor starts without a barcode.
Given: the line's product came from such a barcode scan, and I then tap
„Produkt wechseln“, then „Erstellen“.
Then: the barcode field starts empty here too; I scan or type it again if it
is the same package.
Must not: the new product is created with, shared under, or recorded for
4015637019086, the barcode of the product the line had before.

## Gezeichnete Icons im Beleg (#967)

Numbered **I1 ff.**, because B, E and K are taken. Sources: the #967
comment of 2026-12-22 (user decisions of 2026-12-21 and 2026-12-22, "So
funktioniert es", step 5 "Beleg"); proposals 2026-12-22, user may object.
The shared rules are G1–G15 in `lib/core/widgets/CRITERIA.md`; tests use a
fake server.

### I1 – A candidate without a picture shows a known icon, else the letter
Source: proposal 2026-12-22, user may object (core widgets E51); core
widgets G13.
Given: the review of a receipt; the line "H-MILCH 3,5%" offers the
candidates "H-Milch 3,5 %" and "Milchreis", both without a picture; the
Vorrat holds "H-Milch 3,5 %" with the icon `milch`.
Then: in the line's candidates and in the product picker, "H-Milch 3,5 %"
shows `milch` and "Milchreis" shows "M", in place of today's box sign.
And: neither a candidate nor the printed line is sent to the server.
And: a candidate with a picture keeps it.

### I3 – The assigned product's card shows a known icon; a plain food the icon of the list
Source: coordinator 2026-12-23, user may object; user decision 2026-12-22
("für alle gleichnamigen": an own choice holds for every item of that name
and goes before the icon of a plain food; core widgets G12); core widgets
G1 (the stored icon comes before a same-named item's icon), G13, E55;
I1, I2; inventory GF3, GF17.
The place: a product I pick with "Produkt suchen" becomes the line's
assigned product, never one of its candidates or its suggestion. It shows
in the sheet that opens when I tap the line, in the card of the assigned
product with "Produkt wechseln".
Changed 2026-12-23 (coordinator 2026-12-23): this criterion first named the
line's candidates and the candidate picker as the place; that was wrong.
Rule for that card, for every assigned product without a picture: it shows
what I1 says for a candidate (the icon the household knows for the name:
an own choice, else a same-named item's icon; else the letter), in place
of today's green box sign, so that a product looks the same in the
candidates list and in the card above it.
| Line           | Assigned product, no picture | The household holds                   | The card shows |
| -------------- | ---------------------------- | ------------------------------------- | -------------- |
| "H-MILCH 3,5%" | "H-Milch 3,5 %"              | a Vorrat item "H-Milch 3,5 %" with `milch` | `milch`   |
| "MILCHREIS"    | "Milchreis"                  | nothing named "Milchreis"             | the letter "M" |
And: an assigned product with a picture keeps its picture; the card of a
line without an assigned product keeps its question mark.
A plain food picked for a line (GF17) also brings the icon its server
list gives it. Without a picture its card shows, in this order:
1. an own choice for its name in the household (G12);
2. else the icon of the list;
3. else what I1 says: the icon of a same-named item in the household,
   else the letter.
Given: on "Beleg prüfen" I tap "Produkt suchen" for the line
"AEPFEL BOSK. LOSE" and pick the plain food "Apfel", whose search row
showed `apfel`.
When: I tap the line again.
| The household holds                                          | The card of the assigned product "Apfel" shows |
| ------------------------------------------------------------ | ---------------------------------------------- |
| nothing named "Apfel"                                        | `apfel` at once, not the letter "A"            |
| a Vorrat item "Apfel" with the icon `banane`                 | `apfel`                                        |
| an own choice `kaese` for the name "Apfel" (G12)             | `kaese`                                        |
| nothing named "Apfel"; the list gave "Apfel" no icon         | the letter "A"                                 |
| a Vorrat item "Apfel" with the icon `banane`; the list gave "Apfel" no icon | `banane`                        |
And: the line itself on "Beleg prüfen" keeps the status sign it shows
today, also for a plain food (E55, I2).
And: after the save, the Vorrat item "Apfel" shows the same icon, as GF3
and GF17 say.
Must not: "Apfel", "AEPFEL BOSK. LOSE", an assigned product's name or any
other name of the review is sent to the server (I1, G13).

### I2 – A saved line asks only with its product's name
Source: decision 2026-12-22 (names from the Vorrat may go to the server);
core widgets G3, G15; inventory K99.
Given: the line "HAEHN.BRUST 400G" is saved as the product "Hähnchenbrust"
without a picture, and nothing in the household is named so.
Then: the new Vorrat item is asked with "Hähnchenbrust"; "HAEHN.BRUST 400G"
never goes out.
And (proposal 2026-12-22, user may object; core widgets E55): the receipt
line in the review keeps the status sign it shows today.

## kcal am Bild (#1021, 2026-12-28)

Sources: **Indikator 2026-12-26** and **Stellen 2026-12-26** as named in
`lib/core/widgets/CRITERIA.md`, section "Two roles of the bar" (note
`side-session-notes/local_1944b9ec-9af2-4ff2-83a8-86f1f94a1ba3/kcal-am-bild.md`):
place 38 ("Beleg prüfen", the line: "So sieht man schnell, ob das richtige
Produkt erkannt wurde. Die kcal in der Karte darunter fallen weg.") and 39
(the suggestions: "Man vergleicht Produkte wie in der Suche, also gleiche
Zeile. Der kcal-Text fällt weg.") take the comparison bar. **Proposal
2026-12-28** = this criteria run; the user may object.

### B16 – A receipt line's picture shows the comparison bar; the kcal leave its card
Source: Stellen 2026-12-26, place 38; core widgets L8, L13;
product_search_hub K12 for per 100 g or per 100 ml; proposal 2026-12-28
for the status sign.
Given: in "Beleg prüfen" the line "ARLA SKYR NATUR" has the product "Skyr
Natur" (62 kcal per 100 g, fat, carbs and protein known).
Then: the line's picture shows the comparison bar "62 kcal" over "je 100
g"; the nutrition in the line's card shows fat, carbs and protein as today,
in this order, without the kcal.
| Line has                                         | Bar                          | Card                     |
| ------------------------------------------------ | ---------------------------- | ------------------------ |
| "Skyr Natur", 62 kcal per 100 g                  | "62 kcal" over "je 100 g"    | the macros; no kcal      |
| a drink, 21 kcal per 100 ml                      | "21 kcal" over "je 100 ml"   | the macros; no kcal      |
| a product without a kcal value                   | no bar (core widgets L13)    | as today, no kcal        |
| no product yet                                   | no bar                       | as today                 |
And: the status sign in the corner (I3, E55 of core widgets) stays on the
picture, never on the bar (proposal 2026-12-28).
And: the piece has the measures of the search row (core widgets L3, L10:
36 + 18 given), one width for all lines of the receipt (proposal
2026-12-28).
Must not: the kcal in the card as well; an amount bar here.

### B17 – Suggestions and the assigned product show the comparison bar; the kcal text goes
Source: Stellen 2026-12-26, place 39; core widgets L8, L12.
Given: the line "ARLA SKYR NATUR" offers "Skyr Natur" (62 kcal per 100 g)
and "Skyr Vanille" (74 kcal per 100 g).
Then: each suggestion, and the card of the product the line has, shows the
comparison piece ("62 kcal" over "je 100 g", "74 kcal" over "je 100 g");
the text "62 kcal" before the macros is gone; the macros stay as today, fat,
carbs, protein in this order. All pieces of one list have one width.
| Suggestion                        | Bar                          | Text beside it            |
| --------------------------------- | ---------------------------- | ------------------------- |
| "Skyr Natur", 62 kcal per 100 g   | "62 kcal" over "je 100 g"    | the macros, no kcal       |
| a suggestion without kcal         | no bar                       | its known values, no kcal |
And: the piece has the measures of the search row (core widgets L3, L10:
36 + 18 given) (proposal 2026-12-28).
And: at a text size above 1.0 "Übernehmen" stands below the name where the
two do not fit beside each other, and macros that have no room shrink; neither the name "Bananen
lose" nor a value is cut on a 360 dp phone (proposal 2026-12-29, user may
object).
Must not: "62 kcal" as a text; the macros in another order.

## #350: scanning the product of a receipt line

Source **User 2026-12-29** = "Bei Beleg scan fürs Suchen der items muss es
auch passen" (relayed by the orchestrator) and, after trying the prototype
with a test receipt, "klappt gut". The search itself: product_search_hub K92
to K98. The wish of 2026-12-29 that the user's own pre-filled product can be
replaced from the row as well waits for a grilling (#357).

### B18 – An open line has a barcode button that scans its product
Source: User 2026-12-29; which lines have it: proposal 2026-12-29, user may
object.
| Line                                        | Barcode button on its card |
| ------------------------------------------- | -------------------------- |
| no product yet                              | yes                        |
| only a suggestion                           | yes                        |
| has its product                             | no; the line's sheet has one, as before |
| ignored, such as "PFAND"                    | no                         |
When: I tap it (or the barcode button in the line's sheet).
Then: the search for this line opens with the camera open and an empty field.
When: I scan a code and tap its hit.
Then: I am back on „Beleg prüfen“ and exactly this line has the product; its
quantity and price are unchanged; no other line changed. I can go on with the
button of the next line.
Must not: the next line opening by itself; a product assigned without a tap;
a scan page of its own before the search.
Phone only: the scan itself.

### B19 – A line keeps its data when the scan finds nothing or I leave
Source: User 2026-12-29; order of the orchestrator 2026-12-29 ("unknown code
keeps name, amount and price").
Given: the line "KOELLN HAFERFL.", 2x, 3,58 €, without a product.
| I scan for it                              | The line afterwards                                       |
| ------------------------------------------ | --------------------------------------------------------- |
| an unknown code, then go back              | "KOELLN HAFERFL.", 2x, 3,58 €, still open                 |
| nothing, go back                           | the same                                                  |
| an unknown code, "Selbst eintragen", saved | my product with this barcode; 2x and 3,58 € as before     |
Phone only: no.
