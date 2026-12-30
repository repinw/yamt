# Standard-Bausteine – acceptance criteria

Criteria for issue #1040 "Standard-Bausteine: Bottom Sheet, Dialog und
Hinweisfläche": the shared sheet, the confirm dialog (until 2026-12-19 the
choice sheet), the input sheet, the progress states and the hint surface in
`lib/core/widgets/`, plus six proof call sites (U1–U6).

Sources and their short names:

- **Issue**: the text and comments of #1040, and the three #1021 comments of
  2026-12-10 that started it (Belegliste without handle and X; "die ganzen
  widgtes/dialoge … sehen kacke aus"; Belegzeile sheet stuck when the list is
  long).
- **Decision X** (user, 2026-12-10, "Ja, B"): sheets get an X top right in
  the header besides the handle; the header stays, the list scrolls inside,
  the height is limited, the scrim stays visible above.
- **Decision Wahl** (user, 2026-12-10, "Idee 3"): confirmations are a choice
  sheet from below; each choice is a large row with one sentence of what
  happens; the dangerous choice is red; no "Abbrechen" button, the way out
  is the X and the scrim. Replaced 2026-12-19 for confirmations by
  decision Dialog (C1–C5 retired, now C6–C11).
- **Decision Dialog** (user, 2026-12-19, phone test of #1091): „mach eine
  normale abfrage daraus“ and „wills ich A haben bei dialog“, pointing to
  board „Bestätigen A2“ (file project/DialogAx.dc.html) on the #1040
  canvas; „x ist gleiches wie behalten, dann brauchen wir X nicht mehr“ (no
  X; scrim and back act like the safe button); „passt so“ on the safe
  labels „Behalten“ and „Weiter bearbeiten“. All confirmations look the
  same.
- **Decision Scope** (user, 2026-12-10, "ja mach das. ich will keine 10
  entscheidungen gleichzeutig treffen"): #1040 only builds the blocks.
- **Session** (#1040 session, 2026-12-10, posted in #1040; the user may
  object): input = sheet on the keyboard (board "Eingabe B"); progress = the
  tapped button shows the spinner (board "Idee 4"), a small blocking box in
  the middle only where the page must be blocked (board "Fortschritt A");
  hint = card with an icon column, text, buttons flush below, error tinted
  red (board "Hinweis A"); a confirmation with one action uses the choice
  sheet with one row (replaced 2026-12-19 by decision Dialog).
- **Mock <name>**: a board of the #1040 canvas
  (https://claude.ai/artifact/LER3PiVAtTXyvZnjzhTMCM): "Sheet B", "Kurzes
  Sheet" variant B, "Idee 3", "Eingabe B", "Idee 4", "Fortschritt A",
  "Hinweis A", "Bestätigen A2". Texts on the boards (Beleg, Rezept, Preis) are examples, not
  fixed texts, unless a criterion says so.
- **Rule inline**: standing rule kept by the user 2026-11-19: a sheet hides
  snackbars under it, so its errors show inside the sheet.
- **Review** (reviewer agent on this branch, 2026-12-10): the progress box
  closed whatever window lay on top instead of itself and made a failed work
  look like a cancel; the error line of S8 could not be reached for a sheet
  opened the usual way; the progress button, the progress box and the hint
  card had no caller.
- **Proof sites** (session decision 2026-12-10, "Entschieden", the user may
  object): the progress box, the progress button and the hint card each get
  one proof call site in #1040, outside `lib/features/scanner/` (U4–U6).
- **Proposal**: a small gap settled while writing these criteria
  (2026-12-10), listed under "Von der Session entschieden"; the user may
  object.

Sizes and colours come from the theme (`lib/core/theme/CRITERIA.md`: T6
grid, T7 tints, T8 icon sizes, T9 rounded icons, B1 card). Pixel and hex
values on the mock boards are not criteria, except where a criterion names
one.

## In scope and excluded

In scope: the blocks in `lib/core/widgets/` and the proof call sites U1–U6.
Added 2026-12-22: the icons for items without a picture (#967, G1–G15),
with their own sources in that section.
Besides these six sites, no other sheet, dialog, busy button or hint moves
to the blocks here.

Excluded (Decision Scope): moving the other sheets (49 calls of
`showModalBottomSheet`) and dialogs to the blocks, and the rule where which
message shows (snackbar, offline band, analysis bar). Both get their own
issues. Nothing in `lib/features/scanner/` changes here (branches for #962
and #357/#544 own it), so the Vorrat draft hint, "Beleg verwerfen" and the
Belegzeile sheet are not proof sites; the mock texts about Belege only show
the look.

## Sheet

### S1 – A sheet shows a handle and an X
Source: issue (#1021 comment 2026-12-10, "nutzer weiß gar nicht dass man raus
klicken kann"); decision X; mock "Sheet B".
Given: any sheet built on the block is open.
Then: a visible drag handle stands at the top centre, and an X stands top
right in the header row, beside the title.
And: the X is a rounded close icon (T9) with a tap area of at least 48 × 48
(mock "Sheet B" note: "48 px") and the screen reader label "Schließen".

### S2 – Every way out closes the sheet without an action
Source: decision X; mock "Sheet B" notes ("Tippen dort schließt"; "Dazu weiter
Abdunklung, Griff, Zurück").
| Way out                         | Expected                           |
| ------------------------------- | ---------------------------------- |
| tap the X                       | sheet closes, returns no result    |
| tap the scrim above the sheet   | sheet closes, returns no result    |
| system back                     | sheet closes, returns no result    |
| drag the handle down            | sheet closes, returns no result    |

### S3 – A tall sheet keeps its header and scrolls inside
Source: decision X; issue (#1021 comment 2026-12-10: "man steckt fest wenn
die auswahl zu groß ist"); mock "Sheet B".
Given: a sheet whose list is longer than the screen, e.g. 30 rows.
When: I scroll the list to its end.
Then: the handle, the title and the X stay where they were; only the list
moves.
And: the last row can be reached.

### S4 – A tall sheet leaves the scrim visible above it
Source: decision X; issue (#1021 comment 2026-12-10: handle under the status
bar); mock "Sheet B"; proposal for the value.
Given: a sheet whose content is taller than the screen.
Then: the sheet is at most 85 % of the screen height; above it the scrim
shows, and the handle never sits under the status bar.

### S5 – A short sheet is only as tall as its content
Source: mock "Kurzes Sheet" variant B; proposal for the rule.
Given: a sheet with four rows and a switch, like "Sortieren".
Then: the sheet ends below its last row plus the bottom safe area; no empty
space and no "Fertig" button.

### S6 – The sheet respects the safe areas
Source: issue (safe area); #1021 comment 2026-12-10 (handle under the status
bar).
Given: a phone with a status bar and a gesture bar.
Then: the sheet's top never reaches under the status bar (S4), and its last
row or button stands above the gesture bar, not under it.

### S7 – The sheet covers the bottom bar
Source: issue ("ein einheitlicher Navigator"; useRootNavigator uneinheitlich);
proposal for what the user sees.
Given: I open a sheet from a page with the bottom navigation bar.
Then: the scrim and the sheet lie above the bottom navigation bar; the bar
cannot be tapped while the sheet is open.

### S8 – An error inside a sheet shows inside the sheet
Source: rule inline; review 2026-12-10 (the error line could not be reached
for a sheet opened the usual way); proposal for the place.
Given: a sheet opened the way every sheet opens (handle and X, S1), whose
action fails while the sheet is open, e.g. saving fails.
Then: one error line shows inside the sheet, in the error colour, directly
above the sheet's main button or, without one, below the content; the sheet
stays open.
And: a sheet with a main button keeps that button at the bottom of the
sheet, below the content; when the content scrolls (S3), the main button and
the error line above it stay in place and visible.
Must not: the error shows only as a snackbar behind the sheet.
Phone only: whether a snackbar would be hidden behind the scrim on the
device.

## Choice sheet (confirmation)

### C1 – A confirmation is a choice sheet
Retired 2026-12-19: decision Dialog; a confirmation is a dialog in the
middle (C6).

### C2 – Each choice row says what happens
Retired 2026-12-19: decision Dialog; the dialog has one sentence and two
buttons, no rows (C6, C7).

### C3 – The dangerous choice is red
Retired 2026-12-19: decision Dialog; the look of the buttons is C8.

### C4 – No "Abbrechen" button
Retired 2026-12-19: decision Dialog; the ways out are C9.

### C5 – A confirmation with one deed has one row
Retired 2026-12-19: decision Dialog; every confirmation has the deed button
and the safe button (C7).

## Confirm dialog

Every confirmation of #1091 (the RA table in
`lib/features/diary/CRITERIA.md`) and U2 uses this dialog (decision
Dialog: all confirmations look the same). The sites in diary RA6 keep
their question as it is for now (user 2026-12-20, „später als issue“).

### C6 – A confirmation is a dialog in the middle
Source: decision Dialog („mach eine normale abfrage daraus“, „wills ich A
haben bei dialog“); mock "Bestätigen A2".
Given: an action that needs a confirmation, e.g. "Entfernen" on the recipe
"Linsensuppe".
Then: a dialog opens in the middle of the screen over a dim scrim, with
rounded corners of 24 and an inner padding of 24.
And: its title is the question ("Linsensuppe entfernen?"); below the title
stands one sentence of what happens ("Wir löschen das Rezept aus dem
Kochbuch.").
Must not: a sheet from below; a handle.

### C7 – Two buttons side by side: the deed left, the safe choice right
Source: decision Dialog; mock "Bestätigen A2"; issue notes for board "Idee
3" ("Knöpfe heißen wie die Tat").
Then: below the sentence stand exactly two buttons in one row, each half
the width of the dialog's content and at least 48 high. Above text size
1.0, when a word of a label does not fit into half the width, the two
buttons stand one above the other, the deed on top, each the full width
(changed 2026-12-24: product_search_hub K31 and round 5 B5, "Verwerfe-n"
at text size 2.0; built so; was: always in one row). The left one is
the deed, named after the deed ("Entfernen"); the right one is the safe
choice (C10).
Must not: a button "OK", "Ja", "Nein" or "Abbrechen"; a third button.

### C8 – The deed is grey with red text, the safe choice is filled
Source: decision Dialog; mock "Bestätigen A2".
Rule: the deed button has a tonal grey background and its label in the
error colour; the safe button is filled in the accent colour.

### C9 – No X; the scrim and back act like the safe button
Source: decision Dialog („x ist gleiches wie behalten, dann brauchen wir X
nicht mehr“).
| What I do           | Expected                                                           |
| ------------------- | ------------------------------------------------------------------ |
| tap the deed button | the dialog closes, the deed happens                                |
| tap the safe button | the dialog closes, nothing happens; the page below stays as it was |
| tap the scrim       | the same as the safe button                                        |
| system back         | the same as the safe button                                        |
Must not: an X in the dialog; a way out other than the deed button does
the deed.

### C10 – The safe button's label
Source: decision Dialog („passt so“ on the safe labels).
| The question                                                                                                                                                                                        | Safe button         |
| --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- |
| deletes, removes, unbundles, resets or discards something saved (entry, plan, recipe, Vorlage, cooking, utensil, meal, shopping entry, weight, tile layout, meal shares), e.g. "Linsensuppe entfernen?", "Kochen verwerfen?" | "Behalten"          |
| the leave guard of an editor with unsaved input, "… verwerfen?", e.g. "Schnelleintrag verwerfen?", "Änderungen verwerfen?"                                                                          | "Weiter bearbeiten" |
Note: "Kochen verwerfen?" discards a saved cooking, so it takes "Behalten",
not "Weiter bearbeiten".
Exception: "Gesammeltes verwerfen?" in the search takes "Weiter sammeln"
(product_search_hub K31; proposal 2026-12-23, user may object).
Exception: "Banane durch Apfel ersetzen?" in the sheet "Produkt ersetzen"
(product_search_hub K72; user 2026-12-24, "ich nehme c" on
`bilder/Ersetzen.png`, version C). It differs from C6, C7, C8 and C10 in
this, and only this: above the title stand the two pictures with an arrow
between them; the left button is "Abbrechen", quiet (tonal grey, text in the
normal text colour, not the error colour); the right button is the deed
"Ersetzen", filled in the accent colour. When stacked (C7, C11), "Ersetzen"
is on top (proposal 2026-12-24, user may object). Corners, inner padding,
the scrim, the height of at least 48, the ways out of C9 (they act like
"Abbrechen") and the wrapping of C11 hold unchanged.
And: a question that takes nothing away, "Anna zum Admin machen?", has the
safe button „Nicht jetzt“ (orchestrator decision 2026-12-20, user may
object; U2).

### C11 – A long button label wraps
Source: proposal 2026-12-19, user may object (E34).
Given: a label too long for half the width, e.g. "Von der Liste nehmen"
beside "Behalten" on a small phone.
Then: the label wraps between its words to a second line inside its
button; both buttons keep half the width and the same height. When a
single word does not fit into half the width (above text size 1.0, e.g.
"Verwerfen" at 2.0), the buttons stand one above the other instead (C7;
changed 2026-12-24, was: the label always wraps inside half the width).
Must not: a label is cut with "…"; a word broken inside ("Verwerfe-n").

## Input sheet

### I1 – An input sits on the keyboard
Source: session; mock "Eingabe B" ("Sheet sitzt direkt auf der Tastatur. Ein
Feld, ein Knopf daneben").
Given: an action that asks for one value, e.g. a new name.
When: it opens.
Then: a sheet with the title, one field and the main button beside the field
opens; the field has focus and the keyboard is open; the sheet's bottom edge
sits on the top of the keyboard, so the field and the button are visible.
Phone only: how it looks with the real keyboard of the device.

### I2 – The input sheet has handle and X like every sheet
Source: decision X; proposal (mock "Eingabe B" shows no X; the user decision
for all sheets wins over the session board).
Then: the input sheet shows the handle and the X of S1, and every way out of
S2 closes it without saving.
Must not: an "Abbrechen" button (mock "Eingabe B": "Abbrechen = Abdunklung
oder Zurück").

### I3 – The main button and the keyboard key both save
Source: mock "Eingabe B" (one button beside the field); proposal for the
keyboard key.
| What I do                          | Expected                     |
| ---------------------------------- | ---------------------------- |
| tap the main button                | sheet closes, value returned |
| press the done key of the keyboard | sheet closes, value returned |

Note for tests (review 2026-12-10): the input sheet has no options for a
hint text in the field or for the keyboard type; no criterion asks for
them, so no test sets them.

## Progress

### P1 – The tapped button shows the progress
Source: session; mock "Idee 4" ("Kein Dialog, keine Abdunklung. Der Knopf,
den man getippt hat, zeigt den Fortschritt").
Given: I tap a button whose work takes a while, e.g. "Teilen" in the data
export (U5).
Then: the same button shows a spinner before its label; the page stays
readable and no scrim shows.
And: while it runs, the button cannot be tapped again (proposal).
Must not: a dialog opens for the progress.

### P2 – A blocking progress is a small box with "Abbrechen"
Source: session; mock "Fortschritt A" ("Mitte, blockiert. Kleiner, klarer
Kasten mit Abbrechen"); review 2026-12-10 for the failure and the window
above; proposal where marked.
Given: work during which the page must not be used.
Then: a small box in the middle of the screen over a scrim shows a spinner,
one line of what runs, and a text button "Abbrechen".
| What happens                                        | Expected                                                                 |
| --------------------------------------------------- | ------------------------------------------------------------------------ |
| tap "Abbrechen"                                     | box closes, the work stops; the page goes on as if I had not started it: no result, no error message |
| tap the scrim                                       | nothing happens (proposal)                                               |
| system back                                         | same as "Abbrechen" (proposal)                                           |
| work ends with a result                             | box closes by itself; the page goes on with the result                   |
| work fails                                          | box closes by itself; the page shows the same error it shows for that failure without the box |
| work ends after "Abbrechen"                         | nothing more closes or opens; the result is dropped                      |
| another window opened above the box meanwhile (a page or a second dialog), then the work ends | only the box closes; the window above stays open as it was |
Must not: a failed work closes the box with nothing following, like
"Abbrechen"; the end of the work closes any window other than the box.

## Hint surface

### H1 – A hint is a card with an icon column, text, and buttons below
Source: session; mock "Hinweis A" ("Karte mit Symbol links, Knöpfe darunter");
issue ("„Verwerfen“ steht nicht bündig unter dem Text").
Given: a hint at the top of a page with a text and one or two buttons.
Then: the card shows the icon in a column on the left, the text to its right,
and the buttons in a row below the text.
And: the left edge of the first button lines up with the left edge of the
text.
And: a long text wraps; it is never cut with "…".

### H2 – The first button is the main action
Source: mock "Hinweis A" ("Hauptaktion Akzent"); proposal for "at most two".
Rule: a hint has none, one or two buttons. The first is filled in the accent
colour, the second is tonal. A button row too wide for the card wraps to a
second line.

### H3 – Info and error look different
Source: session ("Fehler rot getönt"); mock "Hinweis A".
| Tone  | Surface                    | Icon colour  | Main button         |
| ----- | -------------------------- | ------------ | ------------------- |
| info  | card look of B1            | text colour  | accent              |
| error | error container (red tint) | error colour | filled in error red |

### H4 – A running hint shows the spinner in the icon column
Source: issue ("Der Ladekreis im Entwurf-Hinweis ist sehr klein und sitzt weit
links"); mock "Hinweis A" (state "läuft"); proposal for the size.
Given: a hint whose work is still running.
Then: a spinner stands in the icon column, in the place of the icon and at
least 20 px wide; text and buttons keep their place.

## Proof call sites

Each block has at least one proof call site in #1040 (Proof sites): the
sheet in U1, the confirm dialog in U2, the input sheet in U3, the progress box
in U4, the progress button in U5, the hint card in U6. None lies in
`lib/features/scanner/`. At each site only the look and the way of the block
change; texts and actions stay as today unless a criterion says otherwise.
The running hint (H4), the error tone (H3) and hint buttons (H2) have no
proof site; their tests run on the block alone.

### U1 – "Sortieren" in the Vorrat uses the sheet
Source: caller brief 2026-12-10 (proof site); mock "Kurzes Sheet" variant B.
Given: I open "Sortieren" from the Vorrat list.
Then: the sheet shows the handle, the title "Sortieren" and the X beside it
(S1), is only as tall as its content (S5), and has no "Fertig" button.
And: its rows and switches and what they do stay as they are today; every
change still applies at once.

### U2 – Household confirmations use the confirm dialog
Source: caller brief 2026-12-10 (proof site); decision Dialog (C6–C10).
Changed 2026-12-19: from the choice sheet with one row to the confirm
dialog, so all confirmations look the same; proposal 2026-12-19 for the
deed colour of "Zum Admin machen" (E12); orchestrator decision 2026-12-20
(listed in the PR under „Selbst entschieden“, user may object): the safe
button of "Anna zum Admin machen?" reads „Nicht jetzt“, and "Haushalt
verlassen?" stays as it is, because it is a choice, not a yes-no question.
Given: I am admin of a household with the member "Anna".
| I tap                      | Dialog title             | Deed button (left)                                  | Safe button (right)          |
| -------------------------- | ------------------------ | --------------------------------------------------- | ---------------------------- |
| "Entfernen" on Anna        | "Mitglied entfernen?"    | "Entfernen", tonal grey, label in error red (C8)    | "Behalten"                   |
| "Zum Admin machen" on Anna | "Anna zum Admin machen?" | "Zum Admin machen", tonal grey, label in text colour (E12) | "Nicht jetzt"                |
Then: below the title stands one sentence of what happens (wording may
change with the l10n agent; today's message texts are the starting point).
| What I do                            | Expected                              |
| ------------------------------------ | ------------------------------------- |
| tap the deed button                  | the action runs, as today             |
| tap the safe button, scrim, or back  | nothing happens, Anna stays as she is |
Must not: an "Abbrechen" button; an X; a sheet from below.
Not here: "Haushalt verlassen?" (its own dialog with the pick of who leads
next and "Abbrechen") stays as it is (orchestrator decision 2026-12-20).

### U3 – "Name ändern" in the shopping import uses the input sheet
Source: caller brief 2026-12-10 (proof site); session; mock "Eingabe B".
Given: I review an import and tap to rename the product "Haferflocken".
Then: the input sheet opens with the title "Name ändern", the field filled
with "Haferflocken" and focused, the keyboard open, and the button
"Speichern" beside the field (I1).
| I do                                  | Expected                                 |
| ------------------------------------- | ---------------------------------------- |
| type "Haferflocken zart", "Speichern" | the product is named "Haferflocken zart" |
| type "  Dinkel  ", done key           | the product is named "Dinkel"            |
| clear the field, "Speichern"          | the name stays "Haferflocken"            |
| tap X, scrim or back                  | the name stays "Haferflocken"            |
Must not: an "Abbrechen" button.

### U4 – Reading a recipe link uses the progress box
Source: proof sites; mock "Fortschritt A" (box "Rezept wird gelesen …" with
"Abbrechen"); P2; the link flow as it is today (cookbook_new B5 "Aus Link");
proposal for "Abbrechen" (E16, E17).
Given: a recipe link is read in one of three ways: "Aus Link" in the
Kochbuch menu, a link shared from another app, or "Nochmal versuchen" on the
card "Von dieser Seite konnten wir nichts lesen" in the editor.
While: the page is read.
Then: the box of P2 shows the spinner, the line "Rezept wird gelesen …" and
"Abbrechen"; the page below cannot be used; a tap on the scrim does nothing.
| Way in              | How the reading ends                                   | Expected                                                                                                   |
| ------------------- | ------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------- |
| "Aus Link"          | page read, it has ingredient lines                     | box closes, the review of the recipe opens with the typed name and portions, as today                       |
| "Aus Link"          | page cannot be read, has no ingredient lines, or the reading fails | box closes, the editor of a new recipe opens with the link as source, the typed name and portions, and the card "Von dieser Seite konnten wir nichts lesen", as today |
| "Aus Link"          | "Abbrechen" or system back                             | box closes; I stay on the page where I started; no review, no editor, no message                           |
| shared link         | page read, it has ingredient lines                     | box closes, the review opens, as today                                                                      |
| shared link         | page cannot be read, has no ingredient lines, or the reading fails | box closes, the editor with the link and the card opens, as today                                |
| shared link         | "Abbrechen" or system back                             | box closes; I stay where I was; nothing opens, no message                                                   |
| "Nochmal versuchen" | page read, it has ingredient lines                     | box closes, the review opens; the saved recipe replaces the editor, as today                                |
| "Nochmal versuchen" | page cannot be read, has no ingredient lines, or the reading fails | box closes; the editor stays with its card; the message "Rezeptdaten konnten nicht importiert werden." shows, as today |
| "Nochmal versuchen" | "Abbrechen" or system back                             | box closes; the editor stays as it was, card included; no message                                          |
And: after "Abbrechen", a page that finishes reading later opens nothing.
And: a text shared from another app while the box shows opens its editor
above the box; when the reading ends, only the box goes, the editor stays,
and the link's review opens above the editor, as today.
Must not: "Abbrechen" opens the editor with the card or shows "Rezeptdaten
konnten nicht importiert werden."; a failed reading closes the box with
nothing following.

### U5 – "Teilen" in the data export shows its progress in the button
Source: proof sites; session; mock "Idee 4"; P1; proposal for the colour
(E19).
Given: I am on the data export page and the period is loaded; the main
button at the bottom reads "Teilen", or "Speichern" for the export for
myself.
When: I tap it and the files are being made.
Then: a spinner stands before the label; the label stays; the button keeps
its filled look and does not grey out; a second tap does nothing; no dialog
and no scrim show.
And: when the work ends, the spinner goes and the messages stay as today,
e.g. "Export konnte nicht erstellt werden." when it fails.
And: "Kopieren" beside it stays as it is; this criterion covers only the tap
on "Teilen" or "Speichern".

### U6 – The guest hint on the household card uses the hint card
Source: proof sites; session; mock "Hinweis A"; H1–H3.
Given: I am admin of my household and use a guest account that is not
linked to Google or E-Mail.
When: I open the household page.
Then: in place of "Mitglieder einladen" a hint card in the info tone (H3)
shows an info icon in its icon column and the text "Um andere Personen in
deinen Haushalt einzuladen, verknüpfe dein Gastkonto mit Google oder E-Mail
& Passwort.", wrapped, never cut (H1).
And: the card has no button, as today.
And: when the card shows stays as today:
| I am                       | Expected                                   |
| -------------------------- | ------------------------------------------ |
| admin with a guest account | the hint card, no "Mitglieder einladen"    |
| admin with a linked account| "Mitglieder einladen", no hint card        |
| member, not admin          | neither                                    |

## Icons für Artikel ohne Bild (#967)

Shared behavior of the drawn icons of issue #967 (app part): every item
without a product picture shows a drawn icon for its food, else its initial.
Numbered **G1 ff.**, because S, C, I, P, H, U, B and E are taken here. The
features only add where each place shows it (see the #967 criteria in
`lib/features/{shoppinglist,inventory,diary,cookbook_new,kochmodus,scanner}/CRITERIA.md`).

Sources and their short names:

- **Decision <date>**: a dated row of the table "Entscheidungen des Users" in
  the #967 comment of 2026-12-22
  (https://github.com/repinw/yamt/issues/967#issuecomment-7931047736).
- **Order 967**: the section "So funktioniert es" of that comment, worked out
  with the user on 2026-12-21/22: a picture stays; else the first hit of
  (1) the own choice (valid in the household, always first), (2) the icon
  stored at the item, (3) the icon of a same-named item in the household
  (works offline), (4) the server's answer, (5) the initial, also while no
  answer has come.
- **Delivery 967**: step 4 of that comment, "Neue Icons nachliefern (Ja des
  Users 2026-12-22)": the server names the state of the drawings with every
  answer; with another state the app fetches the package once and keeps it;
  until then an unknown icon shows the initial; the icon name stays at the
  item and does not change by itself, only the drawing behind it can be new.
- **Mock C**: column C of the #967 mock
  (https://claude.ai/artifact/RBFesxRWDqogPRMY3HZCbj), boards "Main",
  "Einkauf", "Rezept", "Tagebuch" and "Aendern" ("Icon ändern"). Columns
  "Heute", A and B are not sources. Names and amounts on the boards are
  examples.
- **Proposal 2026-12-22**: a choice of the #967 session or of this criteria
  run, listed under "Von der Session entschieden (#967)" below; the user may
  object.
- **User 2026-12-28**: "Ja, Schalter bauen", the user's answer to the
  coordinator's question on a switch that turns icon requests off per
  person (quoted in G19). **Proposal 2026-12-28**: the coordinator's
  choices for that switch (E76 to E81); the user may object.

Words used below: an **item** is a Vorrat item, an entry of the shopping
list, or a recipe line. Its **name** is the food name the user sees, without
brand, amount and unit. The **letter** is the placeholder of theme B5 (calm
surface with the muted initial). **The server** is yamt's own icon service;
no criterion, test, atlas run or agent ever asks the real one: every test
uses a fake server.

Handle for tests: a drawn icon is told apart by its icon name as the server
gives it. The names are the names of the drawn set, e.g. `milch`, `oel`,
`ei`, `tomate`, `zwiebel`, `paprika`, `gewuerz`, `kartoffel`, `bruehe`,
`haehnchen`, `reis`, `frischkaese`, `joghurt`, `kaese`, `butter`, `hack`,
`banane`, `muesli`, `gericht`. Which icon fits which food is never a
criterion here: the fake server's answer is part of the Given.

### G1 – A picture first, then the own choice, the stored icon, the household, the server, the letter
Source: Order 967; decision 2026-12-21 (icon set C); proposal 2026-12-22
for the last two rows (E35).
Given: the item "Milch", and the fake server answers `joghurt` for
"Milch" unless the row says otherwise.
| The item "Milch" has                                                        | The household holds                       | Shows                                              |
| --------------------------------------------------------------------------- | ----------------------------------------- | -------------------------------------------------- |
| a product picture, my own choice `kaese`, the stored icon `milch`           | –                                         | the picture                                        |
| no picture, my own choice `kaese`, the stored icon `milch`                  | –                                         | `kaese`                                            |
| no picture, the stored icon `milch`; no choice on this item                 | an own choice `kaese` for the name "milch " (G12) | `kaese`; the server is not asked           |
| no picture, the stored icon `milch`                                         | a Vorrat item "Milch" with icon `butter`  | `milch`; the server is not asked                   |
| no picture, nothing stored                                                  | a Vorrat item "Milch" with icon `butter`  | `butter` at once; the server is not asked          |
| no picture, nothing stored                                                  | nothing named "Milch"                     | the letter "M", then `joghurt` once the answer is in |
| no picture, nothing stored; the server answers "nothing fits" (G5)          | nothing named "Milch"                     | the letter "M"                                     |
| a product picture that fails to load, the stored icon `milch`               | –                                         | `milch`                                            |
| a product picture that fails to load, nothing stored                        | nothing named "Milch"                     | the letter "M"; the server is not asked            |
Rule: "same-named" compares the names without regard to upper and lower
case and to spaces at the start and end (E36).
Changed 2026-12-22 (user 2026-12-22, "für alle gleichnamigen"; G12): the
own choice belongs to the name, not to one item. Step 1 of the order is
"an own choice for this name in the household", before the stored icon,
a same-named item's icon and the server's answer.
Must not: an icon in place of a product picture that loads; a picture of a
shelf or a single-colour sign in place of the drawn icon.
Changed 2026-12-28 (user 2026-12-28, "Ja, Schalter bauen"; G19): while my
switch "Icons für Artikel ohne Bild" (settings Q17) is off, step 4 is
left out: the rows that show `joghurt` show the letter "M" instead; every
other row stays.

### G2 – The drawn icon stands where the letter stood
Source: mock C ("Main", "Tagebuch", "Rezept", "Einkauf"); theme B5.
Given: an item without a picture that shows the icon `milch`.
Then: the drawing stands in colour on the same calm surface, with the same
size and radius, where the letter of B5 would stand.
And: the same drawing shows in the light and in the dark theme.
And (source: agreement of the #967 and #1068 sessions 2026-12-22, proposal,
user may object): the picture, the drawing and the letter fill the space
their place gives them, also when it is not square, e.g. 72 × 58. A product
picture fills the whole space; a drawing stands whole and undistorted in
the middle of it.
Phone only: how the drawing reads at each size, light and dark.

### G3 – Only the name leaves the phone
Source: decision 2026-12-22 ("nur der Name"; names from the shopping list,
the Vorrat and recipe lines may go to the server); proposal 2026-12-22 for
the recipe line (E37) and for keeping names out of the address (E38).
| Item                                                                             | Sent to the server             |
| -------------------------------------------------------------------------------- | ------------------------------ |
| Vorrat item "Frische Bio-Alpenmilch 3,5 %", brand "Berchtesgadener Land", 2 packs | "Frische Bio-Alpenmilch 3,5 %" |
| shopping list entry "Bananen", count 6, note "bio"                                | "Bananen"                      |
| recipe line "2 EL Olivenöl"                                                      | "Olivenöl"                     |
| recipe line "400 g Rispentomaten"                                                | "Rispentomaten"                |
| recipe line "500 g Weizenmehl Type 405"                                          | "Weizenmehl Type"; the row shows "W", then the drawing (E58) |
| recipe line "ca. 500 g Hackfleisch"                                              | the line without "500" and "g": "ca. Hackfleisch" (E58) |
| recipe line "200 g" (nothing but an amount)                                      | nothing (E58)                  |
Rule (E58): for a recipe line, every number in the food, and a unit
directly after it, is left out of the name that is sent; the rest is
asked. This holds only for recipe lines: a Vorrat item or a list entry is
sent with its whole name ("Frische Bio-Alpenmilch 3,5 %" stays as it is).
Must not: the account, the household, an amount, a unit, a brand, a note,
a photo or a barcode goes out; a name stands in the address of the request.
Must not (until question Q1 of #967 is answered): a name goes out for a
diary entry typed by hand or estimated by the AI, for the title of a meal
or a recipe, for a printed receipt line, or for text typed into a search.
Such an item shows its stored icon or the icon of a same-named item in the
household (G1), else the letter.
Changed 2026-12-23 (phone test 2026-12-23, session decision, user may
object; E70): a Vorrat item that is a known product is asked with its
name also when that name equals its printed receipt line. Its name is
then the product's name, not the printed text. "Known product" means: it
points at a product of the shared catalog, or it has a barcode. The
"Must not" above still holds for every other item called like its
printed line, because its name can be the printed text itself; question
Q1 stays open for those.
Vorrat item saved from a receipt line (E70). "Called like its printed
line" means the same text exactly, apart from spaces at the start and
end; upper and lower case count, as built today.
| Item saved from the receipt line                                                        | Sent to the server           |
| --------------------------------------------------------------------------------------- | ---------------------------- |
| printed "Rispentomaten", saved as the catalog product "Rispentomaten", no picture        | "Rispentomaten"              |
| printed "Rispentomaten", saved as a product "Rispentomaten" with a barcode, no picture   | "Rispentomaten"; never the barcode |
| printed "Rispentomaten", saved as my own product "Rispentomaten", no catalog product, no barcode | nothing; it shows a same-named icon or "R" |
| printed "RISPENTOMATEN", saved as my own product "Rispentomaten", no catalog product, no barcode | "Rispentomaten", as today: someone gave it a readable name |
| printed "Rispentomaten", saved as a catalog product "Rispentomaten" with a product picture | nothing; it shows the picture |
| an item the AI estimated, called like its printed line, also with a barcode               | nothing, as before (question Q1) |
| printed "HAEHN.BRUST 400G", saved as "Hähnchenbrust", known or my own                     | "Hähnchenbrust", never "HAEHN.BRUST 400G" |
| an item from a receipt line, then "Produkt ersetzen" (the search sheet, product_search_hub K68) to a product named like that line | the rows above, for the new product |
And: only the name goes out, as in every row of this criterion.
And for the food of a Vorlage (review 2026-12-23, session decision, user
may object; E70): the rule of the table holds there too. A Vorlage food
whose Vorrat item may not be asked (called like its printed line and no
known product, or estimated by the AI) is not asked from the Vorlage
either; it shows the stored icon, the icon of a same-named item, or the
letter. Several packs of the same food count as one line; when one of
its items may not be asked, the line is not asked.
| Vorlage food, from the Vorrat item                                                       | Sent when I open the Vorlage |
| ---------------------------------------------------------------------------------------- | ---------------------------- |
| "GURKEN", saved as my own product "GURKEN" from the line "GURKEN", no catalog product, no barcode | nothing; it shows a same-named icon or "G" |
| "GURKEN", saved as the catalog product "GURKEN" from the line "GURKEN", no picture        | "GURKEN"                     |
| "Mozzarella 125 g", a piece food estimated by the AI                                      | nothing; it shows a same-named icon or "M" |
| two packs "GURKEN": one the catalog product, one my own product as above                  | nothing for that line        |
Must not (until question Q4 of #967 is answered; coordinator 2026-12-22,
can be taken back): a name goes out for an entry on my private shopping
list. It shows its stored icon or the icon of a same-named item, else the
letter, and the household learns nothing of it either way. Reason: the
decision on names from the shopping list did not name the private list,
and a sent name cannot be taken back.
And (E60): a list entry that came from a Vorrat item is never asked by
itself; it takes the icon of its Vorrat item, also when that icon comes
later (G15).
Changed 2026-12-28 (user 2026-12-28; G19, G22): the rows above say what
goes out while my switch "Icons für Artikel ohne Bild" (settings Q17) is
on. While it is off, or while the app does not know my choice yet, no
name goes out at all.

### G4 – Names are asked in the background, collected, each once
Source: Order 967 (the letter shows while no answer has come); proposal
2026-12-22 (E39, E40, E41).
| What happens                                                               | Requests to the server                          |
| -------------------------------------------------------------------------- | ----------------------------------------------- |
| 120 items with 120 different names, without picture and icon, come to exist or are shown | 3 requests: 50, 50 and 20 names   |
| "Milch" is on the shopping list and in the Vorrat, neither has an icon     | "Milch" is sent once                            |
| I type "M", "Mi", "Mil", "Milch" in the add line, then add "Milch"         | only "Milch", after it is added                 |
| hits in a search list or the add line, "Zuletzt ausgewählt", the suggestions of the add line, receipt candidates | none (G13)  |
| a name of 100 characters                                                   | sent                                            |
| a name of 101 characters, or a name that is empty                          | never sent; the item shows the letter           |
| an item with a product picture                                             | not sent                                        |
| an item that already has an icon, or got "nothing fits" (G5)               | not sent                                        |
| an item whose name has an own choice (G12)                                 | not sent                                        |
Then: the page shows the letter at once and does not wait; the icon takes
the letter's place when the answer is in, without a tap and without leaving
the page.
And: items that existed before this version and have no icon are asked
once, the same way, without the user doing anything.
Must not: a spinner, a price tag, a box or a message while the app asks.
Changed 2026-12-28 (user 2026-12-28; G19 to G22): this table holds while
my switch "Icons für Artikel ohne Bild" (settings Q17) is on and the app
knows it. While it is off, every row sends nothing; turning it on asks
the open names by these rules (G21).

### G5 – "Nothing fits" is kept until the drawings change
Source: proposal 2026-12-22 (E42), after the server contract.
Given: the server answered "nothing fits" for "Pandanblatt" while it named
the state of its list as generation 1.
| Later                                                        | "Pandanblatt"                          |
| ------------------------------------------------------------ | -------------------------------------- |
| the app starts again; every answer still says generation 1   | shows the letter; is not asked again   |
| an answer names generation 2                                 | is asked once more; shows what comes back |
| phone A stored "nothing fits" of generation 2; phone B of the same household still knows only generation 1 (E68) | phone B neither asks it again nor overwrites A's result; the phones never overwrite each other in turn |

### G6 – "Later" is asked again at the next start
Source: issue comment 2026-12-22 (the server cannot answer now: the
letter stays and the app asks later); proposal 2026-12-22 for when
(E43).
Given: the server answered "later" for "Pandanblatt".
Then: it shows the letter.
When: the app is started the next time.
Then: "Pandanblatt" is asked once more; not before that start.

### G7 – Offline and failures stay silent
Source: issue comment 2026-12-22 (the letter stays, the app asks later);
proposal 2026-12-22 (E43, E44).
| Case                                                         | Shows      | Message | Asked again          |
| ------------------------------------------------------------ | ---------- | ------- | -------------------- |
| no network                                                   | the letter | none    | at the next start    |
| the server answers with an error                             | the letter | none    | at the next start    |
| the server answers something the app cannot read             | the letter | none    | at the next start    |
| the server does not answer in time                           | the letter | none    | at the next start    |
And: every page works as without icons; nothing else waits for the answer.
And: a same-named item in the household gives its icon offline too (G1).

### G8 – An icon stays with its item
Source: Delivery 967 ("ändert sich nicht von selbst"); Order 967 (step 2
before step 4); proposal 2026-12-22 for renaming (E45).
Given: the Vorrat item "Milch" has the icon `milch`.
| Later                                                              | "Milch" shows |
| ------------------------------------------------------------------ | ------------- |
| the server would now answer `joghurt` for "Milch"                  | `milch`       |
| the app starts again, also offline                                 | `milch`       |
| new drawings come (G9), among them a new drawing for `milch`       | the new drawing of `milch` |
| I rename the item to "Hafermilch"                                  | `milch`       |
| I choose `pflanzendrink` myself (G11)                              | `pflanzendrink` |
Given instead: a new Vorrat item "Milch" got `milch` from a same-named
shopping list entry (G1, step 3), or from the server.
Then: `milch` is now its own stored icon: it still shows `milch` after
that entry is deleted, after a restart and offline.
Must not: a stored icon changes because the server's answer, the household
or the drawings changed.
And: an own choice for the item's name shows in front of the stored icon
(G12) without changing it; the stored icon shows again only if no choice
for that name exists.
A recipe line typed anew is the exception: it is a new line, not a
renamed item (cookbook_new I2).

### G9 – New drawings come later and stay
Source: decision 2026-12-22 ("Es braucht ein System, das neue Icons
nachliefert"); Delivery 967; proposal 2026-12-22 (E46).
Given: the app carries its drawings of state "A"; the item "Halloumi" has the
icon `halloumi`, which state "A" does not draw.
| Situation                                                                  | "Halloumi" shows                    |
| -------------------------------------------------------------------------- | ------------------------------- |
| no answer has named another state yet                                      | the letter "H"                  |
| an answer names state "B"; the app has fetched the drawings of "B"         | `halloumi`                          |
| after that the app starts again without network                            | `halloumi`                          |
| the fetch of "B" failed                                                    | the letter "H"; the app fetches again when an answer next names "B" |
| a fetched drawing cannot be drawn                                          | the letter "H"                  |
| the app has no name to ask (the icon `halloumi` came from another member's phone) and is started | `halloumi` once the app has checked the state at that start and fetched "B" |
And: when an item shows an icon the app cannot draw, the app checks the
state of the drawings once at each start, also when it has no name to ask
(E53).
And: once the drawings of "B" are fetched, an answer naming "B" again
fetches nothing; a fetched drawing of an icon the app already carried
takes the place of the carried one.
Must not: a message or a wait while drawings are fetched.
And (proposal 2026-12-28, user may object; E77): the check of the state
and the fetch of drawings carry no name, so they go on while my switch
"Icons für Artikel ohne Bild" (settings Q17) is off (G19).

"Icon ändern" brings the newest drawings. Source: phone test 2026-12-23,
session decision, user may object (E71).
Changed 2026-12-23: besides the checks above, opening "Icon ändern" (G11)
checks the state of the drawings. This is a named exception to G7 and
E43: a failed check of this kind may run again at the next opening, not
only at the next start.
Given: the app carries the drawings of state "A"; the server has state
"B", which adds the icons `tabak`, `gemuesemix` (place 38 in the
server's order) and `tomatenmark` (place 86, in front of `oel`) and
redraws `milch`; no answer has named "B" yet in this start, because no
new name was asked.
Rule (session decision 2026-12-23, user may object; E71): while the sheet
is open, every tile keeps its place, and icons that arrive stand at the
end of the grid; the next time the sheet opens, the grid has the
server's order. A redrawn icon changes its drawing in place.
| Situation                                                                                   | Expected                                                    |
| ------------------------------------------------------------------------------------------- | ----------------------------------------------------------- |
| I open "Icon ändern"                                                                        | the sheet opens at once with the drawings of "A"; the app asks the server for its state and fetches "B" |
| the drawings of "B" arrive while the sheet is open                                          | `tabak`, `gemuesemix` and `tomatenmark` stand at the end of the grid to pick; every other tile keeps its place, `oel` included; the frame, my pick and the visible part of the grid stay where they were |
| the drawings of "B" arrive while the sheet is open and `milch` is visible                   | the `milch` tile shows its new drawing in the same place     |
| I close the sheet and open it again                                                           | the grid has the server's order: `gemuesemix` at place 38, `tomatenmark` at place 86 |
| the check of the state                                                                       | no name, no item and nothing of the household goes out      |
| the check succeeded and "B" is fetched; I close the sheet and open it again in the same start | no new check; `tabak` is there                              |
| the check or the fetch of "B" failed, or the phone is offline                               | no message; the grid shows the drawings of "A"; the next opening checks again |
| this start already learned the state, by an answer that named it or by the start check of E53, and its drawings are on the phone | opening the sheet does not check again        |
| the app starts again                                                                         | the next opening may check again                            |
| an item that shows `milch`, once "B" is fetched                                              | the new drawing of `milch`, also outside the sheet (G8)     |
| an item with the icon `tabak` that showed its letter, once "B" is fetched                    | `tabak`                                                     |
| the sheet is open for an item that shows its letter because its stored icon is only in "B"  | once "B" is fetched, that icon shows in the grid framed, and in the header unless I already picked; the grid does not move (E73) |
Must not: the sheet waits for the check, or shows a spinner or a message
for it.
Phone only: that nothing jumps when new drawings arrive on a real
connection.

### G10 – An older app in the household does not cost the icon for good
Source: proposal 2026-12-22 (E47; an older app drops fields it does not
know when it saves an item).
Given: the Vorrat item "Milch" shows `milch`; another member of the
household saves the item with an older app version, which drops the icon.
When: I see the item in this version.
Then: it shows `milch` again, from a same-named item or by asking the
server once more; no message.
Given instead: I chose `kaese` myself for "Milch" (G11), and the other
member saves the item with the older app version.
Then: "Milch" still shows `kaese` in this version.
Given instead: the household shopping list holds "Milch" with `milch`
and "Butter" with my own choice `kaese`; the other member saves the list
with the older app version, which rewrites the whole list without icons.
Then: "Milch" shows `milch` again, as above, and "Butter" still shows
`kaese`.
Changed 2026-12-28 (G19): while my switch "Icons für Artikel ohne Bild"
(settings Q17) is off, the icon comes back only from a same-named item;
without one, "Milch" shows "M" and is not asked.
Phone only: the older app version on a second phone.

### G11 – "Icon ändern": I choose the icon myself
Source: decision 2026-12-22 ("Man kann ein Icon selbst ändern"); mock C
"Aendern"; proposal 2026-12-22 for frame, list and buttons (E48, E49).
Given: the sheet "Icon ändern" is open for the item "Olivenöl", which
shows `oel`.
Then: the header shows the item's current icon, the name "Olivenöl" and
the line "Welches Icon passt?".
Changed 2026-12-23 (phone test 2026-12-23, session decision, user may
object; E74): the header shows the current icon only until I tap a tile;
from then on it shows my pick (see the table below).
And: below stand the drawn icons as tiles in a grid, in the order the
server delivers them, all of the set; the grid scrolls inside the sheet
(S3); the current icon `oel` is framed. Changed 2026-12-23 (G9, E71):
the server's order holds when the sheet opens; icons that arrive while
it is open stand at the end of the grid until it opens again.
And: at the bottom stands the button "Fertig".
And: the sheet has handle and X like every sheet (S1).
| What I do                                      | Expected                                                   |
| ---------------------------------------------- | ---------------------------------------------------------- |
| tap `tomate`                                   | the frame moves to `tomate` and the header shows `tomate` at once; nothing is saved yet; "Olivenöl" still shows `oel` outside the sheet |
| tap `tomate`, then `ei`                         | frame and header show `ei`                                 |
| tap `tomate`, then "Fertig"                    | the sheet closes; every item named "Olivenöl" shows `tomate` (G12) |
| tap `tomate`, then X, the scrim or back        | the sheet closes; "Olivenöl" still shows `oel` (S2); opened again, the header shows `oel` |
| tap "Fertig" without changing                  | the sheet closes; nothing changes                          |
| the sheet is open for an item that shows only its letter, and I tap `tomate` | the header shows `tomate` in place of the letter; nothing is saved yet |
Changed 2026-12-23 (E74): the first row added "the header shows
`tomate`"; before, only the frame moved.

Where the grid opens. Source: phone test 2026-12-23, session decision,
user may object (E75). "The first visible part" is the part of the grid
that stands on the screen without scrolling when the sheet opens.
| When the sheet opens                                                         | The grid                                                      |
| ---------------------------------------------------------------------------- | ------------------------------------------------------------- |
| the current icon stands below the first visible part, e.g. `oel` (place 87 of 131) | opens scrolled so that the framed `oel` tile stands fully visible inside the grid, not cut and not under "Fertig" |
| the current icon stands in the first visible part, e.g. `banane` (place 2)  | opens at the top                                             |
| the item shows only its letter: no icon, or an icon the app cannot draw yet (G9) | opens at the top; nothing is framed                         |
| after it opened: I tap a tile, new drawings arrive (G9), or a save fails      | the grid stays where it is; only I scroll it                  |
Changed 2026-12-23: before, the grid always opened at the top, and the
framed icon could stand about two screens below.
Where it opens. Source: user 2026-12-22, "Ja" (to: a tap on the picture
opens "Icon ändern", for items without a photo, on the Vorrat page of the
item and in the details sheet of the shopping list); proposal 2026-12-22
for the rows marked P (E61).
| Place and item                                                                          | A tap on the picture                       |
| --------------------------------------------------------------------------------------- | ------------------------------------------ |
| the Vorrat page of an item without a photo that shows an icon or a letter               | opens "Icon ändern"                        |
| the page of a used-up Vorrat item, when it shows the same header                        | opens "Icon ändern"                        |
| the details sheet of a shopping list entry without a photo (K9)                         | opens "Icon ändern"                        |
| an item or entry with a product photo                                                   | does nothing, as today                     |
| an item whose product photo fails to load and that shows its icon or letter instead (P) | does nothing, as for an item with a photo  |
| a cooked meal or a Vorlage in the Vorrat                                                 | does what it does today; not in this release |
| everywhere else: tiles, rows, recipe lines, cooking mode, diary, receipt, search        | does what it does today, never this sheet  |
And: where the tap opens the sheet, the picture has the screen reader name
"Icon ändern" and a touch area of at least 48 × 48 dp.
And: for an item that shows only its letter, the sheet opens with the
letter in its header and no icon framed in the grid. Changed 2026-12-23
(E74): after the first tap the header shows the picked icon.
Offline or on a failed save. Source: coordinator 2026-12-22 (as other
choices of the household behave: the shelf choice of the shopping list
fails with a message); S8; proposal 2026-12-22 (E62).
Given: the sheet is open for "Olivenöl", I tap `tomate`, and the phone is
offline or the save fails.
When: I tap "Fertig".
Then: the choice is not saved; an error line shows inside the sheet (S8),
the sheet stays open with `tomate` framed and `tomate` in the header,
and "Olivenöl" still shows `oel` outside the sheet. Changed 2026-12-23
(E74): the header keeps my pick after a failed save.
Must not: the error shows only behind the sheet; the choice is queued and
applied later without me.
Changed 2026-12-28 (user 2026-12-28, "'Icon ändern' geht weiter von
Hand"; G19): everything in this criterion works the same while my switch
"Icons für Artikel ohne Bild" (settings Q17) is off, the newest drawings
of G9 included.
Phone only: how the grid looks and scrolls, light and dark; that the
header changes without a flicker and the grid opens without a visible
jump.

### G12 – My own choice wins and holds in the household
Source: Order 967 (own choice valid in the household, always first);
decision 2026-12-22 (a product picture stays); proposal 2026-12-22 for a
private entry (E50).
Given: I chose `oel` for the Vorrat item "Olivenöl" (G11).
| Then                                                                   | "Olivenöl" shows |
| ---------------------------------------------------------------------- | ---------------- |
| for me, also after a restart and offline                               | `oel`            |
| for another member of my household                                     | `oel`            |
| the item gets a product picture later                                  | the picture      |
| the server would answer something else                                 | `oel`            |
And: in this release my own choice is not sent to the server (proposal
2026-12-22, E54; whether it should improve the server's list is open in
the #967 comment).
Given: I choose `seife` for the entry "Deo" on my private shopping list.
Then: no other member of the household sees that choice anywhere.
A way back to the automatic icon is not part of this release; I can
choose another icon instead.

The choice holds for every item of that name. Source: user 2026-12-22,
"für alle gleichnamigen" (asked: for every "Olivenöl" in the household,
also one bought later, or only for this one item); proposal 2026-12-22 for
the rows marked P (E63–E67).
Given: I chose `oel` for "Olivenöl" (G11); "same-named" as in G1.
| Situation                                                                                    | Shows                                                    |
| -------------------------------------------------------------------------------------------- | -------------------------------------------------------- |
| any item named "olivenöl" or " Olivenöl " without a photo: shopping list, Vorrat, a recipe line with the food "Olivenöl", the cooking mode, a diary entry, a receipt candidate | `oel`, also where that item had another stored icon |
| any item named "Olivenöl" with a product photo                                               | the photo                                                |
| an "Olivenöl" bought next month (P, E63)                                                    | `oel` at once; "Olivenöl" is not sent to the server       |
| "Natives Olivenöl extra"                                                                     | untouched: its own icon or letter                        |
Changed 2026-12-23 (user 2026-12-23, "erst mit der neuen suche"; G13):
"a search hit" left the first row: hits of the product search,
"Zuletzt ausgewählt" and the suggestions of the add line show drawn
icons only with #940 and #1068. Rows that already show drawn icons stay
as built, among them the rows of the recipe food pick (G13); nothing is
taken out.
| I rename my "Olivenöl" to "Rapsöl" (P, E64)                                                  | the other "Olivenöl" keep `oel`; "Rapsöl" follows the rules for its own name and keeps what it had stored (G8) |
| another member later chooses `essig` for "Olivenöl" (P, E65)                                 | `essig` for everyone: the later choice wins              |
| I choose `oel` for "Olivenöl" while another member chooses `butter` for "Butter" (P, E65)    | both choices stay                                        |
Private list (E50, E66): a choice I make on an entry of my private list
holds for the same-named entries of my private list only and stays
private. A household choice for that name also shows on my private
entries, unless I made a private one for that name.
Older app versions (E67): a member on an older app version keeps seeing
what that version shows; no choice is lost through that version (G10).
Phone only: what a second account sees; two members choosing at the same
time.

### G13 – Receipt candidates only show what is already known
Source: proposal 2026-12-22 (E51); user 2026-12-23 for what is out of
this work.
Given: the candidates for a receipt line; the candidate "Milch" has no
picture.
| The household holds                       | The hit "Milch" shows |
| ----------------------------------------- | --------------------- |
| a Vorrat item "Milch" with icon `milch`   | `milch`               |
| nothing named "Milch"                     | the letter "M"        |
| nothing named "Milch", but an own choice `joghurt` for "Milch" (G12) | `joghurt`        |
| a Vorrat item "Milch" with icon `milch`, and the candidate has a picture after all | the picture |
Rule for receipt candidates, and later for search hits and suggestions:
a picture, else the icon the household already knows for that name (an
own choice, else a same-named item's icon), else the letter.
The card of a receipt line's assigned product, in the sheet that opens on
a tap on the line, follows the same rule in place of its green box sign; a
plain food assigned there also brings the icon of the server list, which
stands after an own choice and before a same-named item's icon. The line
itself keeps its status sign (E55). See scanner I3 (coordinator 2026-12-23,
user may object).
Must not: a candidate's name is sent to the server; a hit of a search or
of the add line is sent to the server (G4).
Changed 2026-12-23 (user 2026-12-23, "erst mit der neuen suche", asked
whether search hits and the suggestions of the shopping list's add line
should show drawn icons already now; E51): everything this work already
shows with drawn icons stays as built; nothing is taken out. Only the
places that still show the old white symbols wait: hits of the product
search and "Zuletzt ausgewählt" get drawn icons with #940, the
suggestions of the shopping list's add line with #1068; until then they
look as today. The rule above and the "Must not" hold for them then too.
Already built and staying (source: coordinator 2026-12-23, as built;
user may object):
| Place                                                                                       | A row "Milch" without a picture shows |
| ------------------------------------------------------------------------------------------- | ------------------------------------- |
| a receipt line's candidates and the receipt's candidate picker                              | the rule above                        |
| the food pick for a recipe line ("Welches … hast du?"): its Vorrat hits, its search hits and the rows of its Vorrat sheet | the rule above: `milch` when the household knows it, else "M" |
| the diary's entries and its Vorrat picker (diary I1, I2)                                     | as written there                      |
Must not: a name from any of these rows is sent to the server. No other
criterion covered the rows of the recipe food pick before 2026-12-23.

### G14 – The app has no list of names for icons
Source: decision 2026-12-21 ("am besten ohne feste Liste in der App");
decision 2026-12-22 (a word list would need one per language); standing
rule of no word lists in matchers.
Given: the server cannot be reached, and nothing in the household is named
"Brot", "Bread" or "Хлеб".
When: I add each of them to the shopping list.
Then: each shows its letter ("B", "B", "Х") until the server answers.
Must not: the app picks an icon from the name by itself.

### G15 – Where an item's icon comes from in each flow
Source: Order 967; decision 2026-12-22 (which names may go out);
issue comment 2026-12-22, note for #987 (a line with a Vorrat item shows
that item's picture or icon); proposal 2026-12-22 for the rows marked P
(E52).
"Takes along" means: the new item gets the picture or the icon of the item
it came from, without asking. "Asks" means: G1 steps 3 to 5 for its name;
while my switch "Icons für Artikel ohne Bild" (settings Q17) is off, only
steps 3 and 5 (G19; changed 2026-12-28). "Takes along" works the same
with the switch off.
In every row, an own choice for the new item's name (G12) shows first,
and then the name is not asked (E63).
| Flow                                                                                   | The new item                                         |
| -------------------------------------------------------------------------------------- | ---------------------------------------------------- |
| shopping list: free text typed in the add line                                          | asks                                                 |
| shopping list: anything put on my private list                                           | does not ask (G3, question Q4); stored, same-named or taken-along icon, else the letter |
| shopping list: a hit, a suggestion, a plan need or the low-stock question from a Vorrat item | never asks by itself; takes along from the Vorrat item, also an icon the item gets later (picture: K89; E60) |
| shopping list: a catalog hit                                                             | asks with the catalog name                           |
| shopping list: a favorite or standing order that comes back                              | takes along the icon it had (P)                      |
| shopping list: a list imported as text or from a photo                                   | asks, with the name as it stands after the review    |
| shopping list: recipe lines put on the list, or "Kaufen" in the cooking mode             | takes along from the recipe line (P)                 |
| shopping list: adding a name that is already open (K87)                                  | the open entry keeps its icon                        |
| Vorrat: a product created or picked by hand, without picture                             | asks                                                 |
| Vorrat: a barcode scan                                                                   | the product picture; without one it asks             |
| Vorrat: a receipt line saved as a Vorrat item                                            | asks with the product's name, never the printed line; a name equal to the printed line is asked only for a known product (G3, E70; changed 2026-12-23) |
| Vorrat and diary: a plain food from the server list, by any way of inventory GF6 or picked for a receipt line (GF17) | takes along the icon the list gives it and is not asked (inventory GF3, scanner I3; coordinator 2026-12-23, user may object) |
| Vorrat: a cooked meal, a Vorlage, a meal estimated by the AI                              | does not ask (G3, question Q1); shows a same-named icon or the letter |
| Vorrat: a rest put back after eating (rest question)                                      | takes along from the item it came from (P)           |
| Vorrat: a deleted item restored, or an undo                                              | keeps its icon (P)                                   |
| Vorrat: "Produkt ersetzen" to another product (the search sheet, product_search_hub K68; was "Produkt wechseln" through the old sheet "Produkt auswählen", changed 2026-12-24) | the new product's picture; without one it asks (P); a plain food: the row of plain foods above |
| recipe: a line from any way a recipe comes to exist or is edited                         | asks with the line's food                            |
| recipe: a line with a Vorrat item chosen for it                                          | shows that item's picture, else that item's icon, else the line's own icon, else the letter (changed 2026-12-24: before, the letter came right after the item's icon; user 2026-12-24 "Ja, so beheben", kochmodus K55) |
| diary: eating from a Vorrat item, also in a combined meal                                | takes along from the Vorrat item                     |
| diary: a product picked or scanned and eaten straight into the diary (it lies in the Vorrat as used up) | the used-up Vorrat item asks like any Vorrat item; the entry takes its icon (P) |
| diary: planning, a plan eaten, or copying from another day                               | takes along from what it came from (P)               |
| diary: an entry typed by hand or estimated by the AI, or a recipe eaten                   | does not ask (G3, question Q1); shows a same-named icon or the letter |
Phone only: none; each row is checked where its feature shows the item.

### G16 – Storing an icon never undoes what someone did
Source: review finding 2026-12-22; G4 and G8 (storing an icon is no change
by the user); proposal 2026-12-22, user may object (E59).
Rule: icons are stored in the background, without a tap, so nothing else
changes with them. This holds for the shopping list, the Vorrat, recipes
and diary entries.
| While my phone stores icons                                                                 | Expected                                                                 |
| ------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------ |
| another member ticks, changes or deletes "Brot" while my phone stores the icon of "Eier"    | "Brot" stays as the other member left it; a deleted "Brot" does not come back |
| another member changes the amount of "Eier" itself at that moment                           | the new amount stays; the icon is added or left out                      |
| "Eier" is deleted at that moment                                                            | "Eier" does not come back                                                |
| my phone is offline                                                                         | a known icon shows; nothing is stored, and nothing is queued that would later overwrite the others' changes; it is stored once I am online again |
| I eat, tick or edit something while icons are stored, also with a bad connection            | my change is saved at once and does not wait for the icons               |
| the first start with 300 Vorrat items without a picture                                     | the icons are stored in groups: one write per answer of the server, not one per item |
| I remove an entry from the household list or my private list while its icon is stored (E69) | the entry stays removed                                                  |
| I change the amount of a diary entry while its icon is stored (E69)                         | my amount stays everywhere, also when I open the entry right after       |
Phone only: two phones of one household at the same moment.

### G19 – With my switch off, no name leaves my phone for an icon
Source: user 2026-12-28, "Ja, Schalter bauen" (asked: "Hat ein Artikel
kein Bild, schickt die App seinen Namen an unseren Server … Mit dem
Schalter könnte jeder das für sich abstellen. Neue Artikel ohne Bild
zeigen dann den Anfangsbuchstaben, und 'Icon ändern' geht weiter von
Hand."); proposal 2026-12-28, user may object, for which flows and what
still works (E76, E77).
Words: **my switch** is the row "Icons für Artikel ohne Bild" in
Einstellungen (settings Q17). An **icon request** is a question to the
server that carries names (G3, G4).
Given: my switch is off and the app knows it (G22); the fake server
would answer `milch` for every name and counts every icon request.
| What happens on my phone                                                                         | Icon requests | The item shows                                   |
| ------------------------------------------------------------------------------------------------ | ------------- | ------------------------------------------------ |
| I type "Hafermilch" in the add line of the household list                                        | none          | "H"                                              |
| a list is imported as text: "Brot, Eier"                                                         | none          | "B" and "E"                                      |
| I add the catalog hit "Skyr" to the household list                                               | none          | "S"                                              |
| I create the Vorrat product "Halloumi" by hand, without a picture                                | none          | "H"                                              |
| I scan the barcode of "Skyr", which has no product picture                                       | none          | "S"                                              |
| I scan the barcode of a product with a picture                                                   | none          | the picture                                      |
| a receipt line is saved as the catalog product "Rispentomaten", no picture (G3, E70)            | none          | "R"                                              |
| I save a recipe with the line "2 EL Olivenöl"                                                    | none          | "O"                                              |
| I open the Vorlage with the food "GURKEN" (the catalog product, G3)                              | none          | "G"                                              |
| I pick "Skyr" in the search and eat it straight into the diary (it lies in the Vorrat as used up) | none          | "S", in the diary and in the Vorrat              |
| items from before this version without an icon, at the start                                     | none          | their letters                                    |
| "Pandanblatt" got "later" (G6); the app starts again                                             | none          | "P"                                              |
| an older app dropped the icon of "Milch" (G10); nothing else is named "Milch"                    | none          | "M"                                              |
| I add "Milch" to the list; the Vorrat holds "Milch" with icon `butter`                           | none          | `butter` (G1 step 3)                             |
| the list entry "Milch" has the stored icon `milch`                                               | none          | `milch` (G1 step 2)                              |
| I chose `kaese` for "Quark" (G12); a new "Quark" comes into the Vorrat                           | none          | `kaese` (G1 step 1)                              |
| a Vorrat item "Butter" showed `butter` before I turned the switch off                            | none          | `butter`; icons already there stay               |
| a Vorrat item that came from a household list entry with `milch` (takes along, G15)             | none          | `milch`                                          |
| the plain food "Banane" from the server list goes into the Vorrat (inventory GF3)               | none          | the icon the list gives it, e.g. `banane`        |
Then: every page works as with the switch on; nothing waits and no
message shows.
And (E77): the check of the drawings' state and the fetch of new drawings
go on (G9): an item with the icon `halloumi` from another member's phone
shows `halloumi` once "B" is fetched, and "Icon ändern" (G11) offers the
newest drawings; my pick there saves and holds as in G12.
Must not: a name goes out for an icon by any way while my switch is off.
Not covered: the product search and the lookup of plain foods (the
server list of inventory GF3). They work as without this switch; the
switch turns off only icon requests.

### G20 – Turning my switch off counts at once
Source: proposal 2026-12-28, user may object (E78).
Given: my switch is on.
| When I turn it off                                                                                    | Then                                                                                 |
| ----------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------ |
| 30 names are collected and not yet sent, e.g. "Hafermilch" and "Halloumi"                            | none of them is sent, not in this start, not after a restart, not once online        |
| the phone is offline; "Pandanblatt" waits for the next start (G7)                                    | the switch is off at once; "Pandanblatt" is not sent, also when the phone is online again |
| an icon request with "Milch" is already on its way; its answer `milch` comes after I turned it off    | not checked: "Milch" may show and store `milch`, or keep "M"                        |
| right after, I add "Brot" to the list                                                                 | no icon request; "B"                                                                  |
And: the items keep the letter or the icon they show; nothing is taken away.
Phone only: a request already on its way on a real connection.

### G21 – Turning my switch on asks the open names without a restart
Source: proposal 2026-12-28, user may object (E79); G4 to G7.
Given: my switch is off; the Vorrat holds "Hafermilch" and "Halloumi"
without an icon; "Pandanblatt" got "nothing fits" of generation 1 before
(G5); every answer still says generation 1.
When: I turn my switch on.
| Then                                                                       | Expected                                                            |
| -------------------------------------------------------------------------- | ------------------------------------------------------------------- |
| without leaving Einstellungen and without a restart                         | "Hafermilch" and "Halloumi" are asked once, in the background (G4)   |
| when the answers are in                                                    | the icons take the letters' place, without a tap and without a message |
| "Pandanblatt"                                                              | not asked (G5)                                                       |
| 120 open names                                                             | 3 icon requests: 50, 50 and 20 names (G4)                            |
| the phone is offline, or the server fails                                  | the letters stay, no message; asked again at the next start (G7)      |
| I turn it off and on again three times in a row                            | each open name is sent at most once while it waits for its answer (G4) |

### G22 – No name goes out until the app knows my choice
Source: proposal 2026-12-28, user may object (E80); user 2026-12-28 (a
person's own choice).
Rule: the app sends icon requests only once it has read my switch for
the account I am signed in with and it says on. A switch this phone has
already read for this account counts, also offline. An account that never
set the switch counts as on (settings Q17), but only once the account has
said so.
| Situation                                                                                      | Icon requests                                           | Message |
| ---------------------------------------------------------------------------------------------- | ------------------------------------------------------- | ------- |
| the app starts; my choice is on and is read after a while; "Hafermilch" waits                  | none before the choice is read; then "Hafermilch"       | none    |
| the app starts; my choice is off and is read after a while                                     | none, before or after                                   | none    |
| I sign in on a new phone; my choice is still being read                                        | none until it is read                                   | none    |
| a new phone is offline at first and has never read my choice                                   | none                                                    | none    |
| this phone read "on" for my account before and is offline now                                  | as with the switch on; nothing goes out while offline (G7) | none |
| my choice cannot be read (an error)                                                            | none; once it is read later as on, in this start or a later one, the open names are asked (G21) | none |
| I sign out; account B, which never set the switch, signs in on this phone after my "off"       | B's names are asked once B's choice is read; my "off" does not count for B | none |
| account B is on; I sign in after B on this phone, my choice is off                             | none for me; B's "on" does not count for me             | none    |
And: the items show what G1 steps 1 to 3 give, else the letter, while the
choice is not known.
Must not: a name goes out before the choice of this account is known; a
message, a spinner or a wait because the choice is not known yet.

### G23 – My switch is mine; the household's icons still reach me
Source: user 2026-12-28 ("jeder für sich abstellen"); proposal
2026-12-28, user may object (E81).
Given: my switch is off; the switch of Anna, a member of my household, is
on; the household list holds "Milch" without an icon, added by me.
| Then                                                                         | Expected                                                     |
| ---------------------------------------------------------------------------- | ------------------------------------------------------------ |
| Anna's phone                                                                 | asks "Milch", as G3 and G4 say; my switch changes nothing there |
| once Anna's phone has stored `milch` at "Milch"                              | I see `milch` too, on my phone                               |
| a new "Milch" comes into my Vorrat later                                     | `milch` from the same-named item (G1 step 3); my phone sends nothing |
| an entry on my private list "Deo"                                            | asked by no phone (G3, question Q4 of #967); "D"             |
| Anna turns her switch off                                                    | my switch stays as I set it                                  |
Phone only: what a second account sees and sends.

## Bild mit kcal-Leiste (#940, #1062)

One shared piece: a food's picture with a bar of its kcal directly below
it. Numbered **L1 ff.**, because S, C, I, P, H, U, B, E, G, O and V are
taken here. The search row (`lib/features/product_search_hub/CRITERIA.md`
K85) and the eat page (#1062) only say where they use it and with which
measures; this section says how it looks and acts.

Sources and their short names:

- **K2** = the user's choice for the search row, 2026-12-24, "nehmen k2"
  (picture `side-session-notes/local_1944b9ec-9af2-4ff2-83a8-86f1f94a1ba3/suche-940/bilder/Kcal-am-Bild.png`,
  middle and right column; note `suche-940/zeile-k2.md`; the user's words:
  "kcal neben fett, kh und eiweiß?", "b2 aber mit kcal statt packung").
  Measures from the picture: picture 36 dp high, bar 18 dp, corners 10 dp,
  width after the longest kcal text (about 54 dp, about 64 dp with
  "3.480 kcal").
- **Essen-Seite** = the user's answers to the #1062 session, reported by
  that session (the eat page, #1062) to the search session (#940) on
  2026-12-24: "Ja, mit Leiste" (the list of ingredients,
  picture `essen-seite-mocks/zutaten-a-und-a2.png`, right half) and "auch
  oben, da fehlt kcal" (the large picture in the head, picture
  `essen-seite-mocks/kopf-mit-kcal.png`). Measures of the head from the
  #1062 session: 112 dp wide, picture 88 dp, bar 28 dp, corners 16 dp.
- **Proposal 2026-12-24** = what neither the user nor the pictures fix,
  settled by the search session or this criteria run: user may object.

Words used below: the **piece** is picture and bar together; the
**caller** is the screen that shows it (the search row, the list of
ingredients, the head of the eat page).

### L1 – Picture on top, the kcal bar directly below, one shape
Source: K2; Essen-Seite (both pictures); proposal 2026-12-24 for "the
caller gives the picture".
The caller gives the picture: a product photo, a drawn icon, the letter
(G1, G2), or the tile of four for a meal (`essen-seite-mocks`, "Chili sin
Carne"). The picture fills the whole picture area (a photo is cut to fill
it, never stretched or shown small with a border), and the bar never
covers any of it. Directly below the picture, without a gap, stands the bar
with the kcal text. Picture and bar are one shape: the outer corners are
round (top corners at the picture, bottom corners at the bar), and the
line between picture and bar is straight.
| Caller gives                         | Piece shows                                              |
| ------------------------------------ | -------------------------------------------------------- |
| photo of "Speisequark", "68 kcal"    | the photo over the full width, below it the bar "68 kcal" |
| the drawn icon of "Apfel", "58 kcal" | the icon on its calm surface, below it the bar "58 kcal"  |
| the letter "B", "154 kcal"           | the letter on its calm surface (theme B5), below it "154 kcal" |
| the tile of four, "157 kcal"         | the four tiles, below them "157 kcal"                     |
Must not: the bar laid over the picture (as K1 of the picture, not chosen);
a gap between picture and bar; a picture cut short by the bar.
The picture area has the hairline of the calm surface (theme B5) along the
outer shape of the piece: at its top, left and right, and all around where
there is no bar (L2). Also over a photo. No line runs between picture and
bar, around the bar, or around a single tile of the four (proposal
2026-12-24, user may object).
Phone only: how a photo looks when cut to fill.

### L2 – Without a kcal text there is no bar
Source: K2 note ("Lebensmittel ohne Nährwerte: Bild ohne kcal-Leiste");
proposal 2026-12-24 for the height. The note means a food whose kcal are
unknown: a caller gives a kcal text whenever the kcal are known, also when
another value is missing (search K19, orchestrator 2026-12-24).
When the caller gives no kcal text, the piece shows only the picture, with
round corners all around. It keeps the width and the whole height of the
piece with a bar (picture height plus bar height), so it lines up with
the pieces with a bar beside it and a row or list does not move or jump
(proposal 2026-12-24, user may object).
| Measures given                 | kcal text  | Piece                                                     |
| ------------------------------ | ---------- | --------------------------------------------------------- |
| 54 wide, 36 + 18, corners 10   | "58 kcal"  | picture 54 × 36, bar 54 × 18, corners 10 outside          |
| 54 wide, 36 + 18, corners 10   | none       | picture 54 × 54, corners 10 all around, no bar            |
| 112 wide, 88 + 28, corners 16  | none       | picture 112 × 116, corners 16 all around, no bar          |
Must not: an empty bar, "– kcal" or "0 kcal" in place of a missing value.

### L3 – The caller sets the measures
Source: K2 (list); Essen-Seite (head, measures from the #1062 session); the
text sizes are proposal 2026-12-24, user may object.
The caller gives the width, the picture height, the bar height and the
corner radius. The kcal text is bold, in a size that fits the bar height.
| Use                                    | Width                                  | Picture | Bar  | Corners | kcal text           |
| -------------------------------------- | -------------------------------------- | ------- | ---- | ------- | ------------------- |
| search row, list of ingredients        | after the longest kcal text (L6), about 54 | 36   | 18   | 10      | bold, about 11 sp   |
| head of the eat page                   | 112                                    | 88      | 28   | 16      | bold, about 17 sp   |
The kcal text stands in the middle of the bar, on one line.
Phone only: whether the sizes read well.

### L4 – The bar's colours come from the theme
Source: K2 and Essen-Seite (dark pictures: light bar, dark text); proposal
2026-12-24, user may object, for the light theme and the rule.
The bar has the theme's text colour, the kcal text the theme's page
background colour. So in the dark theme the bar is light with dark text, in
the light theme dark with light text. The text on the bar has a contrast of
at least 4.5 : 1, in both themes and in the user's own colours (own
design). No fixed colour is used.
| Theme                       | Bar                    | kcal text               |
| --------------------------- | ---------------------- | ----------------------- |
| dark (app default)          | light (text colour)    | dark (background colour) |
| light                       | dark (text colour)     | light (background colour) |
| the user's own colours      | its text colour        | its background colour, at least 4.5 : 1 |
Phone only: how the bar looks over a photo in both themes.
Changed 2026-12-28 (#1021, Indikator 2026-12-26, see L8): the bar of L1 to
L7 is the **amount bar**. A caller may instead ask for the **comparison
bar** (L8); its colours are L9, not this table.

### L5 – At large text the bar grows and the text stays whole
Source: Look rules (`architecture/widgets-and-ui.md`, large text); proposal
2026-12-24, user may object.
The bar grows in height with the text size; the kcal text stays on one
line, and is never cut and never shortened with "…". Where the given width
is too small for the text at that size, the piece grows wider so the text
fits. The picture keeps its height.
| Text size | Measures given          | kcal text    | Expected                                        |
| --------- | ----------------------- | ------------ | ----------------------------------------------- |
| 1.0       | 54 wide, 36 + 18        | "154 kcal"   | one line, whole, bar 18 high                    |
| 2.0       | 54 wide, 36 + 18        | "154 kcal"   | one line, whole; bar higher than 18; piece wider where needed |
| 2.0       | 112 wide, 88 + 28       | "3.480 kcal" | one line, whole                                 |
Must not: "3.4…", "kc…", a kcal text on two lines, an overflow.

### L6 – One width for all pieces of a list
Source: K2 ("alle Leisten der Seite gleich breit, nach dem längsten
kcal-Wert"); proposal 2026-12-24, user may object, for the room and for the
use of a single piece.
A caller can ask for one width for a list from all kcal texts of that list:
the longest text fits with some room on both sides, and every piece of the
list has that width, also one without a bar (L2). A single piece (the head)
takes the width it is given.
| kcal texts of the list                   | Width of every piece                        |
| ---------------------------------------- | ------------------------------------------- |
| "58 kcal", "154 kcal", "900 kcal"        | the width for "900 kcal" with room (about 54) |
| "58 kcal", "3.480 kcal"                  | the width for "3.480 kcal" with room (about 64) |
| "58 kcal" and a food without kcal        | the width for "58 kcal"; the one without a bar as wide |
Must not: pieces of one list in different widths.

### L7 – The screen reader reads the kcal, not the picture
Source: Look rules (labels); proposal 2026-12-24, user may object.
The picture is not read. The kcal text is read ("58 kcal"), except when
the caller reads it itself as part of its row; then the piece reads
nothing, so nothing is read twice.
| Caller                                         | Read from the piece |
| ---------------------------------------------- | ------------------- |
| head of the eat page, "170 kcal"               | "170 kcal"          |
| search row that reads its whole row (K40)      | nothing             |
| a piece without a kcal text                    | nothing             |
Phone only: no.

## Snackbar unten (#1021)

The app's snack bar (`showAppSnackBar`) moves from the top of the screen to
the bottom. Mock: https://claude.ai/artifact/91Ars4NfF4geGScmhdk6mm, boards
`WahlGriff`, `WahlUebersicht`, `WahlDunkel`, `WahlHell`.

Sources and their short names:

- **User 2026-12-09** (comment in #1021): a floating card above the bottom
  bar with a round picture and a coloured ring, "<Name> eingetragen", below it
  "<Menge> · gerade eben", at the right a coloured button "Rückgängig"; for
  the whole app.
- **User 2026-12-28**: "A gefällt mir", with the frame for the menu from D
  ("nur ein rahmen mit schatten für das menü"); "wenn snackbar und menü
  zeitgleich zu sehen sind dann schmiegt sich die snackbar leicht ans menü
  ran"; "der schatten verschwindet an der stelle wie snackbar sitzt"; "Mit
  Griff"; "Go, bau die Snackbar".
- **Session 2026-12-28**: a gap settled by the building session; the user may
  object.

This replaces the user decision of 2026-10-07 (#557, snack bars at the top).
Its reason still holds: a snack bar never covers a button at the bottom (SB2).
"The card" means the snack bar on screen.

### SB1 – The card nestles against the menu
Source: User 2026-12-28; mock `WahlUebersicht`.
Given: I am in a tab with the bottom menu.
When: a snack bar comes.
Then: the card sits directly on the top edge of the menu's frame (home K24),
narrower than the frame, in the same colour and without a gap, so both look
like one surface. The shadow runs around the outside of both; none lies
between them or on the menu.
And: the card rises from behind the frame and goes back behind it. It never
moves over the menu.
Phone only: whether the edge between card and frame is invisible.

### SB2 – The card docks at the bottom and covers nothing there
Source: #557 (the reason for the top); User 2026-12-29 (phone test of the page
of a logged entry: "snackbar soll sich unten andocken wie sie es mit menü
macht"; it replaces the floating card of the mock boards); Session 2026-12-28
for the sheet, the fixed bars and the side menu.
| What is at the bottom                                            | Where the card is                              |
| ---------------------------------------------------------------- | ---------------------------------------------- |
| the menu                                                         | on its frame (SB1)                             |
| a bar with a surface of its own, e.g. "Nochmal eintragen" on the page of an entry, the foot of the shopping list | on its top edge, in the colour of the bar, without a gap or a seam |
| a button on the page itself, e.g. "Hinzufügen" on the meal page  | on the top edge of the button's row, without a gap to it |
| nothing                                                          | on the edge of the screen; its surface fills the room of the system navigation, its text and button stand above it |
| the open keyboard without a bar                                  | floating above it, with a small gap            |
| an open bottom sheet                                             | floating above the sheet, below the status bar |
Then: a docked card is solid, open at the bottom, with round corners only at
the top. It rises from behind the edge it stands on and goes back behind it,
as at the menu, and never moves over the bar.
And: a bar that stands on the keyboard, as on the amount page, is a bar: the
card docks to it.
And: the button, the bar, the keyboard and the sheet stay visible and can be
tapped while the card shows.
And: a dialog or menu that opens is never covered: the card goes away until
it closes (SB9).
And: in landscape the card stays clear of the notch and of the system
navigation at the side.
Exception (Session 2026-12-28): the tray of the shopping list is a list, not a
button. The card stands over the tray's lowest tiles and leaves its input
free; with the keyboard open it stands on the tray.
And: a floating card has round corners on all sides and its own shadow
(proposal 2026-12-29 to keep it over the keyboard and a sheet, user may
object).
And: when the bottom changes while the card shows, the card never moves
there. What it does instead: SB9.
And (Session 2026-12-28): when I open the side menu or the actions of the lime
button, the card goes away.
Must not: the card over "Hinzufügen", "Weiter", "Speichern" or a sheet's
button.

### SB3 – What the card shows
Source: User 2026-12-09; mock `WahlDunkel`.
| Message                      | Left, in a round frame with a ring | Text                              | Right        |
| ---------------------------- | ---------------------------------- | --------------------------------- | ------------ |
| one food or meal, e.g. eaten | its picture, icon or initial       | the text, below it the amount line | its button  |
| another success              | a check mark                       | the text                          | its button, if any |
| a notice                     | an "i", ring in grey               | the text                          | its button, if any |
| an error                     | a "!", ring in the error colour    | the text                          | its button, if any |
And: a long name shows in full over as many lines as it needs, never with
"…".

### SB4 – A logged food is named with its amount
Source: User 2026-12-09 ("<Name> eingetragen", "<Menge> · gerade eben");
Session 2026-12-28 for the kcal rows and the last two rows.
| What I log                                   | First line                            | Second line                    |
| -------------------------------------------- | ------------------------------------- | ------------------------------ |
| "Banane" 120 g                               | "Banane eingetragen"                  | "120 g · gerade eben"          |
| "Milch" 250 ml                               | "Milch eingetragen"                   | "250 ml · gerade eben"         |
| "Curry", 1 of 4 portions of a cooked meal    | "Curry eingetragen"                   | "1 von 4 Portionen · gerade eben", the amount written as in the diary row |
| quick entry "Kuchen" 350 kcal, no amount     | "Kuchen eingetragen"                  | "350 kcal · gerade eben"       |
| several foods as one entry, 640 kcal         | "<name of the entry> eingetragen"     | "640 kcal · gerade eben"       |
| a plan ticked off, eaten from the Vorrat     | "<Name> eingetragen"                  | its amount as above            |
| "Nochmal essen"                              | "<Name> eingetragen"                  | its amount as above            |
| a plan whose food is no longer in the Vorrat | "Eingetragen – nicht mehr im Vorrat", as today | its amount as above   |
| a recipe plan that takes nothing from the Vorrat | "Eingetragen – Vorrat nicht abgezogen", as today | its amount as above   |
| "Nochmal essen", the Vorrat did not suffice  | the longer text as today              | its amount as above            |
In English: "Banane logged", "120 g · just now".
And: a food sorted out (inventory K71 to K73) and a deleted entry keep their
text and get their picture, no amount line.
And: "Rückgängig" does what it does today.

### SB5 – The handle, the swipe, the time
Source: User 2026-12-28 ("Mit Griff"); mock `WahlGriff`.
Then: a small handle stands at the top edge of the card, centred.
| What happens                                   | Expected                                              |
| ---------------------------------------------- | ----------------------------------------------------- |
| I swipe the card down                          | it goes away, nothing is undone                       |
| 4 seconds pass                                 | it goes away, also with a button                      |
| a second message comes                         | it takes the place of the first at once               |
| a screen reader is on and the card has a button | it stays until I use or close it (as today)          |

### SB6 – Large text
Source: mock board "Große Schrift (160 %)".
| System font | "Rückgängig"                              |
| ----------- | ----------------------------------------- |
| 1.0         | right of the text                         |
| 1.3         | right of the text                         |
| 1.6, 2.0    | below the text, over the width of the card |
Then: text and button are whole at every size.

### SB8 – Menu, main button and keyboard stay free
Source: #557 (user, 2026-10-07: at the bottom the snack bar was in the way of
the thumb, the navigation and the buttons), kept with User 2026-12-28.
Given: a card with "Rückgängig" shows, also after something was deleted.
| I want to                                | While the card shows                    |
| ---------------------------------------- | --------------------------------------- |
| change the tab or tap the lime button    | both are whole and work                 |
| tap the main button of a page            | it is whole and works                   |
| type                                     | the whole keyboard is free              |
| tap the page beside or above the card    | the page takes the tap                  |
Must not: I have to wait for the card or close it first.

### SB9 – The card never travels over the screen
Source: User 2026-12-29 ("Die Snackbar springt wild hin und her wenn man Z.b
einen Gegenstand isst und dann ein neues wählt und die Tastatur aufgeht"; after
the phone test of a gliding card: "die snackbar fliegt"; "ja" to: it never
moves over the screen, comes right at the menu, and fades out when a new page
or a question opens; "Rückgängig" is then gone there); #1055.
| What happens                                             | The card                                  |
| -------------------------------------------------------- | ----------------------------------------- |
| I log a food with the keyboard open and its page closes  | waits until the keyboard is gone, then comes at the menu |
| I open a page or a sheet                                 | fades out and does not come back          |
| I tap a text field and the keyboard opens                | fades out and does not come back          |
| a dialog or menu opens, e.g. "Auf die Liste?"            | fades out; comes back when it closes      |
| the page, the sheet or the keyboard below it closes      | fades out, comes back at its new place    |
| I change the tab                                         | stays                                     |
Then: as long as anything of the card shows, it stays in one place. Only
where it docks it rises from behind that edge and goes back behind it (SB1,
SB2).
And: a card that comes back shows for its whole time again.
And: while the card fades out, it takes no tap: the button below it works.
And: a message without an end time, and with a screen reader one with a button
(SB5), always comes back, also on a new page (proposal 2026-12-29, user may
object).
And: a message from an open dialog shows while the dialog is open.
And: a page counts as opened also inside a tab, such as the page of a meal, and
when it takes the place of another one. A message that has not shown yet when
the page opens shows there, so none is lost (proposal 2026-12-29, user may
object).
And: a keyboard that belongs to no text field counts as closing; the card
waits for it at most one second.
And: a keyboard that comes up late by itself does not end the card, because I
tapped no field after the message: neither one whose page is already closed,
nor one of a field that had the focus before. The card fades out and comes
back at its new place, so no "Rückgängig" and no error is lost (CI runs of
2026-12-29, #473; proposal 2026-12-30, user may object).
And (User 2026-12-29, "Die Animation müssen appweit gleich smooth gebaut
werden"): the card comes and goes with `AppDurations.move` and
`AppCurves.move`.
Phone only: whether it looks calm with the real keyboard.

### SB7 – Errors in a sheet stay in the sheet
Source: rule inline (S8), unchanged.
Then: an action that fails inside an open sheet shows its error there, not
as a card.
Phone only: an entry whose saving fails in a sheet shows its error in the
sheet; S8 has the tests of the rule.

### Two roles of the bar: amount bar and comparison bar (#1021, 2026-12-28)

Written 2026-12-28 for issue #1021 ("kcal am Bild"). The places that use the
piece name their role in their own CRITERIA.md (diary, inventory,
product_search_hub, cookbook_new, scanner, kochmodus). Sources and their
short names:

- **Indikator 2026-12-26** = the user's rule and its picture. User: "nach
  kontext mit einem indikator? denk dir einen aus und zeig ihn mir", then
  "Ja, nehmen" to the picture `kcal-am-bild/v_Indikator.png` in
  `side-session-notes/local_1944b9ec-9af2-4ff2-83a8-86f1f94a1ba3`: a light
  bar with one line, "228 kcal", holds for the amount in the row; a dark bar
  with two lines, "350 kcal" and below it "je 100 g", "je 100 ml", "pro
  Portion" or "für 1 kg", is a comparison value. "Damit fällt „je 100 g/ml“
  rechts neben der Überschrift weg." The picture is a source for the bar
  only, not for the rest of its rows.
- **Stellen 2026-12-26** = the user's answers to the 40 places of the note
  `kcal-am-bild.md` ("Ja, alle so", "rest passt", 2026-12-26), with the
  changes since master 9404772a3 in `kcal-am-bild/abgleich-2026-12-28.md`.
- **Proposal 2026-12-28** = settled by this criteria run; the user may
  object.

Words: the **amount bar** is the bar of L1 to L7 (light in the dark theme,
dark in the light theme, L4). The **comparison bar** is the bar of L8 to
L15. The user calls them "hell" and "dunkel"; the criteria name them by
role, because the amount bar is dark in the light theme.

### L8 – The caller chooses the role: amount bar or comparison bar
Changed 2026-12-29 (L16): the reference is read, not shown; every bar has one
line. Kcal for a typed amount are the kcal of an amount: amount bar
(product_search_hub K88, proposal 2026-12-29, user may object).
Source: Indikator 2026-12-26; product_search_hub K62 for how an amount is
written ("für 1500 ml" for 1,5 l).
The **amount bar** shows the kcal of the amount the row means (eaten,
planned, collected, a portion): one line, as L1 to L7. The **comparison
bar** shows the kcal of a fixed reference, where no amount is meant: two
lines, on top the kcal, below it what they hold for. The caller gives the
kcal text, the role, and for the comparison bar the reference.
| Caller gives                                   | Role       | Bar, line 1  | Bar, line 2   |
| ---------------------------------------------- | ---------- | ------------ | ------------- |
| 228 kcal, eaten 65 g                           | amount     | "228 kcal"   | –             |
| 350 kcal per 100 g                             | comparison | "350 kcal"   | "je 100 g"    |
| 47 kcal per 100 ml                             | comparison | "47 kcal"    | "je 100 ml"   |
| 388 kcal per portion                           | comparison | "388 kcal"   | "pro Portion" |
| 129 kcal per piece (a meal kept in pieces; added 2026-12-28, Session 2026-12-28, user may object) | comparison | "129 kcal" | "pro Stück" |
| 3480 kcal for a typed 1 kg                     | comparison | "3.480 kcal" | "für 1 kg"    |
| 116 kcal for a typed 200 g                     | comparison | "116 kcal"   | "für 200 g"   |
| 930 kcal for a typed 1,5 l                     | comparison | "930 kcal"   | "für 1500 ml" |
| a known 0 kcal per 100 ml ("Cola Zero")        | comparison | "0 kcal"     | "je 100 ml"   |
Must not: a comparison bar without its second line; an amount bar with a
second line; "je 100 g/ml" in one bar (each bar says g or ml).
Phone only: whether the two roles are told apart at a glance.

### L9 – The comparison bar is a calm grey with the text colour
Source: Indikator 2026-12-26 (dark theme: a mid grey bar, light text, both
lines in the same light colour); proposal 2026-12-28, user may object, for
the light theme, the own colours and the values.
The comparison bar is a calm grey in both themes, with both lines in the
theme's normal text colour. It differs clearly from the amount bar (L4) and
from the calm surface behind a drawn icon or letter (theme B5), so the end
of the picture shows also without a photo. Both lines have a contrast of at
least 4.5 : 1 against the bar.
| Theme                  | Amount bar (L4)                | Comparison bar                                                  |
| ---------------------- | ------------------------------ | --------------------------------------------------------------- |
| dark (app default)     | light, dark text               | grey of about #4A4B4B, lighter than the calm surface; light text (text colour) |
| light                  | dark, light text               | grey of about #D6D6D2, darker than the calm surface; dark text (text colour) (proposal) |
| the user's own colours | its text colour, its background colour | a grey between its background and its text colour; text in its text colour, at least 4.5 : 1 (proposal) |
The hairline of L1 holds as for the amount bar.
Must not: the comparison bar in the colours of the amount bar; a second
line in a paler grey under 4.5 : 1; a fixed colour in the own colours.
Phone only: how the grey looks over photos in both themes.

### L10 – The comparison piece keeps its outer size; the bar takes two lines
Changed 2026-12-29 (L16): the comparison piece has the measures of the amount
piece; nothing below about two lines holds any more.
Source: Indikator 2026-12-26 (the dark piece as large as the light one, its
picture shorter, its bar taller); proposal 2026-12-28, user may object, for
the sizes.
The comparison piece has the width and the whole height the caller gives
(picture height plus bar height, L3). Its bar is as high as its two lines
need; the picture gives that room up. Line 1 is the kcal text, bold, as L3;
line 2 is regular, about four fifths of line 1's size. Both lines stand in
the middle of the bar, each on one line.
| Caller gives (L3)               | Amount piece                  | Comparison piece (text size 1.0)        |
| ------------------------------- | ----------------------------- | --------------------------------------- |
| 54 wide, picture 36, bar 18     | picture 36, bar 18            | picture about 26, bar about 28          |
| 68 wide, picture 44, bar 20     | picture 44, bar 20            | picture about 34, bar about 30          |
A list whose criteria name no measures uses those of the search row (L3:
picture 36, bar 18, corners 10, width by L6 and L12), in either role
(proposal 2026-12-28, user may object).
Must not: line 2 beside line 1; a comparison piece taller than the caller's
whole height at text size 1.0; a picture covered by the bar (L1).
Phone only: whether a picture 26 high still shows the food.

### L11 – At large text both lines stay whole
Changed 2026-12-29 (L16): only the kcal line is left; L5 holds for it.
Source: L5; proposal 2026-12-28, user may object.
L5 holds for the comparison bar with both lines: the bar grows in height
with the text size, each line stays on one line, whole, never "…"; where
the width is too small, the piece grows wider. The picture keeps the height
it has at text size 1.0.
| Text size | Width | Bar                              | Expected                                  |
| --------- | ----- | -------------------------------- | ----------------------------------------- |
| 1.0       | 360   | "350 kcal", "je 100 g"           | two lines, whole                          |
| 2.0       | 360   | "350 kcal", "je 100 g"           | two lines, whole; "je 100 g" not split    |
| 2.0       | 360   | "3.480 kcal", "für 1 kg"         | two lines, whole; the piece wider         |
| 2.0       | 360   | "≈ 324 kcal", "pro Portion"      | two lines, whole; "≈" before the number on line 1 |
Must not: "pro Por…", "je 100" on one line and "g" on the next, line 1 on
two lines, an overflow.

### L12 – One width for a list counts both lines
Changed 2026-12-29 (L16): the reference texts no longer count.
Source: L6; proposal 2026-12-28, user may object.
L6 holds for comparison pieces, but the width comes from the widest text of
the list in either line, the kcal texts and the reference texts. A caller's
own minimum (product_search_hub K85: never narrower than for "888 kcal")
still holds.
| Bars of the list                                  | Width of every piece                  |
| ------------------------------------------------- | ------------------------------------- |
| "58 kcal"/"je 100 g", "68 kcal"/"je 100 g"        | the width for "je 100 g", with room   |
| "47 kcal"/"je 100 ml", "350 kcal"/"je 100 g"      | the width for "je 100 ml", with room  |
| "324 kcal"/"pro Portion", "≈ 290 kcal"/"pro Portion" | the width for "pro Portion", with room |
| "3.480 kcal"/"für 1 kg", "58 kcal"/"für 1 kg"     | the width for "3.480 kcal", with room |
| "58 kcal"/"je 100 g" and a food without kcal      | the width for "je 100 g"; the one without a bar as wide (L2) |
Must not: pieces of one list in different widths; a reference line cut to
fit a width taken from the kcal texts alone.

### L13 – Without kcal there is no bar, in either role
Source: L2; Stellen 2026-12-26 (place 2: "Fehlen Nährwerte, gibt es keine
Leiste").
L2 holds for both roles: when the kcal are unknown, the piece shows only the
picture over its whole height, also when the reference is known. A known 0
is a value: it shows "0 kcal" with its reference (L8).
| kcal          | Reference   | Piece                               |
| ------------- | ----------- | ----------------------------------- |
| unknown       | "je 100 g"  | picture only, no bar                |
| unknown       | none        | picture only, no bar                |
| 0, known      | "je 100 ml" | "0 kcal" over "je 100 ml"           |
Must not: "0 kcal" or "– kcal" for an unknown value; a bar with only "je 100
g".

### L14 – The screen reader reads the reference too
Source: L7; proposal 2026-12-28, user may object, for the reading of "≈".
L7 holds: the picture is not read. A comparison piece that reads itself
reads both lines as one text; a caller that reads its whole row reads the
reference with the kcal (its own criteria say where), and the piece reads
nothing. "≈" is read as "ungefähr" (English "about").
| Piece                                   | Read from the piece           |
| --------------------------------------- | ----------------------------- |
| "350 kcal", "je 100 g"                  | "350 kcal je 100 g"           |
| "≈ 324 kcal", "pro Portion"             | "ungefähr 324 kcal pro Portion" |
| "≈ 255 kcal", amount bar                | "ungefähr 255 kcal"           |
| a caller that reads its whole row       | nothing                       |
| no bar (L13)                            | nothing                       |
Must not: the kcal read without the reference; "je 100 g" read twice.

### L15 – "≈" before estimated kcal, in either role
Source: Stellen 2026-12-26 (place 2: "Das „≈“ steht dann in der Leiste";
place 23: "Geschätzt: „≈“ in der Leiste"); Indikator 2026-12-26 (picture:
"≈ 290 kcal" over "pro Portion", "≈ 28 kcal" in an amount bar).
When the caller says the kcal are estimated, "≈" and a space stand before
the number on line 1, in both roles. "≈" and the number never split; the
width of L6 and L12 counts the "≈".
| Caller gives                          | Bar                              |
| ------------------------------------- | -------------------------------- |
| 255 kcal, estimated, amount           | "≈ 255 kcal"                     |
| 324 kcal per portion, estimated       | "≈ 324 kcal" over "pro Portion"  |
| 3480 kcal per portion, estimated      | "≈ 3.480 kcal" over "pro Portion", line 1 whole |
| 324 kcal per portion, not estimated   | "324 kcal" over "pro Portion", no "≈" |
Must not: "~" in place of "≈"; "≈" on line 2; "≈" alone on a line.

### L16 – The comparison bar has one line; only the colour tells the roles apart
Source: phone test 2026-12-29, the user on the Vorrat list: "das ist so
redundant das je 100g", "und das halbe bild wird verdeckt. mir gefällt es
doch nicht. lass nur die farbe anders". It corrects L8, L10, L11 and L12 and
every place that writes a comparison bar as two lines.
The comparison bar shows only the kcal, as high as the amount bar, in the
grey of L9. What the kcal hold for ("je 100 g", "je 100 ml", "pro Portion",
"pro Stück") is not shown on the picture; the screen reader still reads it
(L14). Where a place's criteria write "350 kcal" over "je 100 g", only
"350 kcal" shows and the rest is read.
| Caller gives (54 wide, picture 36, bar 18) | Bar                  | Picture | Read                   |
| ------------------------------------------ | -------------------- | ------- | ---------------------- |
| 350 kcal, comparison, "je 100 g"           | grey, "350 kcal", 18 | 36      | "350 kcal je 100 g"    |
| 388 kcal, comparison, "pro Portion"        | grey, "388 kcal", 18 | 36      | "388 kcal pro Portion" |
| 228 kcal, amount                           | L4, "228 kcal", 18   | 36      | "228 kcal"             |
| 116 kcal for a typed 200 g                 | L4, "116 kcal", 18   | 36      | "116 kcal für 200 g"   |
| 0 kcal, comparison, "je 100 ml"            | grey, "0 kcal", 18   | 36      | "0 kcal je 100 ml"     |
| ≈ 1324 kcal, comparison, text size 2.0     | grey, whole, one line, higher; the piece wider | 36 | "ungefähr 1.324 kcal pro Portion" |
And: the width of a list counts the kcal texts alone (L6): "1.324 kcal" and "≈
1.290 kcal" give both pieces the width for "≈ 1.290 kcal".
And: in L13 to L15 as well, what stands "over" a reference shows alone.
Must not: a second line in any bar; a comparison piece with a shorter
picture than an amount piece; both roles in the same colour.
Phone only: whether the food on a photo can be told again.

## Eine Zutatenzeile für alle Seiten (#1021, 2026-12-28)

One shared ingredient row for every page that lists the ingredients of a
recipe, a cooking or a meal. It lives here, beside the piece of L1 to L15,
because three features use it (inventory, cookbook_new, kochmodus) and none
of them owns the others' pages. Each page's own CRITERIA.md says which rows
it shows, what a tap does, which states and buttons it has, and where the
values come from; this section says how one row looks and reads. Numbered
**ZR1 ff.** Sources and their short names:

- **Zutatenansicht 2026-12-28** = the user's choice "A." on the canvas
  "Gemeinsame Zutatenansicht" (board `zutaten-ansicht/v_Main.png` in
  `side-session-notes/local_1944b9ec-9af2-4ff2-83a8-86f1f94a1ba3`): "Menge
  rechts wie auf der Essen-Seite, auf allen Seiten mit Zutaten"; name left,
  amount right, the kcal under the picture, F, KH, E below the name, the
  state of a cooking under the amount. Board `v_Weitere.png` draws the same
  row on the other pages, `v_Hell.png` in the light theme. Variant B
  ("Menge vorn", `v_MengeVorn.png`) is rejected. Foods, amounts and values
  on the boards are examples.
- **Pfeil 2026-12-28** = the user: "Verschwindet der Pfeil nach rechts? Er
  soll bleiben als Indikator für offenbar". The arrow stands at the right of
  every row whose tap opens something, else not.
- **Session 2026-12-28** = what the session decided after these answers
  (note `zutaten-ansicht/entscheidungen.md`); the user may object.
- **Proposal 2026-12-28** = this criteria run; the user may object.
- inventory K134 is the earlier form of this row on the eat page (list A);
  this section takes it over for all pages.

### ZR1 – One row: picture with the amount bar, name left, amount right, F KH E under the name
Source: Zutatenansicht 2026-12-28; L1 to L15 (the amount bar, L8); inventory
K134 (measures, columns, rounding); macro order F, KH, E (user 2026-12-23).
Every ingredient row is built the same way:
1. at the left the piece of L1 with the **amount bar** (L8): the picture the
   page gives (photo, drawn icon or letter), below it the kcal of the amount
   the row shows; measures as inventory K134 (picture 36, bar 18, corners
   10, one width for the list, L6);
2. right of it, line 1: the name; at the right end of line 1 the amount,
   bold ("400 g", "2 Zehen", "4", "1 Prise");
3. line 2, level with the bar: "F", "KH", "E" with their values, in this
   order, in fixed columns from row to row, the letters grey, the numbers in
   the fixed fat, carbs and protein colours, without "g"; at most one
   decimal, a whole value whole (K97 of inventory);
4. at the right end of line 2, under the amount, the state where the page
   has one (ZR2);
5. under line 2, at the left, a muted second line where the page has one
   ("statt rote Paprika", "Im Rezept 400 g") (ZR2);
6. at the very right the arrow (ZR6) or the page's buttons (pencil, x).
| Row (board A)                                  | Bar           | Line 1                    | Line 2                 |
| ---------------------------------------------- | ------------- | ------------------------- | ---------------------- |
| "Eier", 4, estimated                           | "≈ 329 kcal"  | "Eier" … "4"              | F 22 · KH 4 · E 29     |
| "Rispentomaten", 400 g, estimated              | "≈ 76 kcal"   | "Rispentomaten" … "400 g" | F 1 · KH 14 · E 4      |
| "Knoblauch", 2 Zehen, estimated                | "≈ 8 kcal"    | "Knoblauch" … "2 Zehen"   | F 0 · KH 2 · E 0       |
| "Salz", 1 Prise, estimated 0                   | "≈ 0 kcal"    | "Salz" … "1 Prise"        | F 0 · KH 0 · E 0       |
| "Spitzpaprika", 1, a picked food (exact)       | "43 kcal"     | "Spitzpaprika" … "1"      | F 0 · KH 8 · E 1       |
In the light theme the amount bar is dark with light text (L4, board
`v_Hell.png`).
Must not: the amount before the name ("2 Zehen Knoblauch", variant B); kcal
beside the amount or in line 2; the macros in another order; a comparison
bar in an ingredient row.
Phone only: how the rows look, light and dark.

### ZR2 – The state stands under the amount; "statt …" and "Im Rezept …" under the macros
Source: Zutatenansicht 2026-12-28 ("Der Stand beim Kochen steht unter der
Menge"; board A: "bereit", "im Einkauf", "offen", "weggelassen", "nicht
gewogen" under the amount, "statt rote Paprika" under the macros; board
"Fertig gekocht": "Im Rezept 400 g" under the macros).
The state word of a row stands at the right end of line 2, under the
amount, muted, right-aligned with the amount. Which words a page shows is
that page's (cookbook_new R1, kochmodus P4, P7). A second line ("statt …",
"Im Rezept …", the stock line of kochmodus P10) stands under line 2 at the
left, below the macros.
| Row                                                   | Under the amount | Under the macros     |
| ----------------------------------------------------- | ---------------- | -------------------- |
| "Spitzpaprika", swapped from rote Paprika, picked      | "bereit"         | "statt rote Paprika" |
| "Rispentomaten", on the shopping list                  | "im Einkauf"     | –                    |
| "Rispentomaten", 420 g used, the recipe said 400 g     | –                | "Im Rezept 400 g"    |
| a page without states                                  | –                | –                    |
Must not: the state left of the amount or under the name; the second line
at the right.

### ZR3 – "≈" marks every estimated value of the row
Source: Zutatenansicht 2026-12-28 (board A: "„≈“ heißt: von der KI
geschätzt"; "Mit gewähltem Lebensmittel steht der genaue Wert da"; "≈ 20 g"
for an amount not weighed); L15; cookbook_new R3 ("≈" whenever any part is
estimated); proposal 2026-12-28 for an estimated piece weight.
The page says for each row whether its values are estimated or exact, by the same rule
its page uses for "≈" on the meal's values (cookbook_new R3, kochmodus K72):
the recipe's estimate per line and an estimated food are estimated; a
picked food for its amount is exact. Estimated kcal show "≈" in the bar (L15).
An amount that is only estimated shows "≈" before it ("≈ 20 g"). The
macros carry no sign of their own; the "≈" of the bar holds for the row.
While cooking, a picked food whose weight is only a guess ("nicht gewogen ·
≈ 20 g") is estimated until the cook weighs it (K72; emulator test
2026-12-29).
| Row                                                          | Bar          | Amount   |
| ------------------------------------------------------------ | ------------ | -------- |
| an open recipe line, values from the estimate                 | "≈ 76 kcal"  | "400 g"  |
| a picked food, 4 Eier with a known piece weight               | "329 kcal"   | "4"      |
| while cooking, "2 EL Olivenöl" from a bottle kept in g, not weighed | "≈ 166 kcal" | "2 EL" |
| "Butter", "Nicht wiegen", its estimated food came             | "≈ 148 kcal" | "≈ 20 g" |
Must not: "≈" on an exact value; an estimated value without "≈".

### ZR4 – A row without values has no bar and no macro line
Source: L13; inventory K134 (a food without kcal); proposal 2026-12-28 for
a row with no value at all.
| Values of the row                         | Bar                                 | Line 2                   |
| ----------------------------------------- | ----------------------------------- | ------------------------ |
| none (an old estimate without line values, an added line not answered yet, an estimate still on its way) | none: the picture fills the piece, the list's width kept (L2) | empty; the state stays under the amount |
| kcal known, fat missing                   | the kcal                            | "F –" · KH · E (K134)    |
| kcal unknown, the macros known            | none                                | F · KH · E               |
The row keeps the height of a row with values, so the list does not jump
when the values come.
Must not: "0 kcal", "– kcal" or "F 0" for a value that is not known.

### ZR5 – A left-out row is struck through and pale
Source: Zutatenansicht 2026-12-28 (board A, "Zwiebel": no bar, name and
amount struck through, the picture pale, "weggelassen" under the amount);
kochmodus K60 and P7 (struck through and muted).
A row whose line is left out ("weggelassen") shows its picture pale and
without a bar, its name and amount struck through and muted, and no macro
line. "weggelassen" stands where the page puts its state: under the amount
where the page shows state words (ZR2), else as the second line (kochmodus
P7 on "Alles bereit"). The arrow or buttons of the page stay.
| Row                         | Picture | Bar  | Name, amount        | Line 2 | Under the amount |
| --------------------------- | ------- | ---- | ------------------- | ------ | ---------------- |
| "Zwiebel", 1, weggelassen, recipe page while cooking | pale | none | struck, muted | none | "weggelassen" |
| "1 TL Kümmel", weggelassen, "Alles bereit" | pale | none | struck, muted | none; "weggelassen" as the second line under it | none |
| "Butter", "nicht gewogen"   | as usual | "≈ 148 kcal" | not struck | F 16 · KH 0 · E 0 | "nicht gewogen" |
Must not: a "nicht gewogen" row struck through (kochmodus K60).

### ZR6 – The arrow stands only where a tap on the row opens something
Source: Pfeil 2026-12-28; Session 2026-12-28 (an underlined amount needs no
arrow).
At the right end of a row whose tap opens something (a page, a sheet, a
card) stands an arrow "›", centred on the row. A row whose tap opens nothing
has none. A row whose page offers its own buttons (pencil, x) or an
underlined amount that opens a field shows those, and no arrow. Which rows
open something is each page's: cookbook_new R2 and R14 to R19, kochmodus
P48 to P50, inventory K167 and K168.
| Row's tap                                  | At the right end      |
| ------------------------------------------ | --------------------- |
| opens a sheet, a page or a card            | "›"                   |
| opens nothing                              | nothing               |
| the amount is underlined and opens a field | the x of the page; no "›" |
| the page has a pencil and an x             | pencil and x; no "›"  |
Must not: an arrow on a row that opens nothing; an arrow beside a pencil or
an x.

### ZR7 – Long names and large text: nothing is cut
Source: inventory K134 (large text), K58; cookbook_new F21, B14; proposal
2026-12-28 for where amount and state go when they do not fit.
A long name wraps between words, shows every word, never "…", and never
breaks inside a word that fits the width. The amount stays on one line,
number and unit together. The bar follows L5. At text size 2.0 on a phone
320 dp wide, when name and amount do not fit side by side, the amount and
the state go under the macros, at the right; F, KH, E wrap only between
their groups ("KH 14" whole); the arrow or buttons stay beside the row.
| Text size | Width  | Row                                     | Expected                                     |
| --------- | ------ | --------------------------------------- | -------------------------------------------- |
| 1.0       | 360 dp | "Rispentomaten", "400 g", "im Einkauf"  | as ZR1, one line 1                           |
| 1.0       | 360 dp | "Ägyptische Koshari-Linsen, rot", "2 Zehen" | the name on two lines beside "2 Zehen"   |
| 1.0       | 360 dp | "Frühlingszwiebeln", "2" to tap, then two buttons ("Bearbeiten") | the name whole on one line; where it does not fit beside the amount, name and macros of every row stand under the picture (review finding 2026-12-29) |
| 1.0       | 411 dp | "Paprika", "1" to tap, F 0,3 KH 9,6 E 1,6, then two buttons ("Bearbeiten") | F, KH and E on one line; they may use the room under the amount (phone test 2026-12-29: E stood alone on a second line) |
| 2.0       | 320 dp | "Rispentomaten", "400 g", "im Einkauf"  | nothing cut; "Rispentomaten" whole; "400 g" and "im Einkauf" whole, under the macros where needed |
| 2.0       | 320 dp | "≈ 1.250 kcal" in the bar               | whole on one line; the piece wider; every piece of the list as wide (L5, L6) |
Must not: "…"; "Rispento-" / "maten"; "400" and "g" on two lines; an
overflow; the arrow pushed out of the row.
Phone only: whether a row at 2.0 still reads well.

### ZR8 – The screen reader reads a row once
Source: L7, L14; proposal 2026-12-28, user may object, for the order.
A row is read as one text, in this order: the name, the amount, the kcal
(L14, "ungefähr" for "≈"), "Fett", "Kohlenhydrate", "Eiweiß" with their
values, the second line, the state. The picture and the letters F, KH, E
are not read on their own; what a row does not show is not read. A
struck-through row reads "weggelassen". A row with an arrow is read as a
button. Pencil and x keep their own labels.
| Row                                                       | Read as |
| --------------------------------------------------------- | ------- |
| "Rispentomaten", 400 g, ≈ 76 kcal, F 1, KH 14, E 4, "im Einkauf" | "Rispentomaten, 400 g, ungefähr 76 kcal, Fett 1, Kohlenhydrate 14, Eiweiß 4, im Einkauf" |
| "Spitzpaprika", 1, 43 kcal, F 0, KH 8, E 1, "statt rote Paprika", "bereit" | "Spitzpaprika, 1, 43 kcal, Fett 0, Kohlenhydrate 8, Eiweiß 1, statt rote Paprika, bereit" |
| "Zwiebel", 1, weggelassen                                 | "Zwiebel, 1, weggelassen" |
| a row without values, "offen"                             | "<name>, <amount>, offen" |
Must not: the kcal read twice; "F", "KH", "E" read as letters.

## Von der Session entschieden

Small gaps settled while writing (2026-12-10). The user may object to each.

- E1 (S4) A tall sheet takes at most 85 % of the screen height: mock "Sheet
  B" starts the sheet at about 86 %; the scrim above must stay a tap target.
- E2 (S5) A short sheet is as tall as its content: mock "Kurzes Sheet" B
  shows it so; no empty space.
- E3 (S7) The sheet covers the bottom bar: the Vorrat sort sheet and the
  dashboard sheet already do; one way for all.
- E4 (S8) The error line stands directly above the main button, which stays
  fixed at the bottom of the sheet: it is where the eye is after the tap, and
  a long list cannot push it out of view.
- E5 (I2) The input sheet gets the X too: the user decided the X for all
  sheets; the board without X was a session board.
- E6 (I3) The keyboard's done key saves like the button: today's input
  dialogs do it.
- E7 (P1) A button with a spinner cannot be tapped twice: else the work runs
  twice.
- E8 (P2) Tapping the scrim of the progress box does nothing, back cancels:
  a stray tap must not stop the work; back is the usual way to cancel.
- E9 (H2) At most two buttons in a hint: the mock shows two at most.
- E10 (H3) The info hint uses the card look of B1: one card look in the app.
- E11 (H4) The spinner is at least 20 px: the smallest icon size of T8.
- E12 (U2) "Zum Admin machen" is not red: nothing is deleted; you stay a
  member. Changed 2026-12-19: in the confirm dialog its deed button keeps
  the tonal grey of C8, with its label in the text colour, not red.
- E13 (U3) An empty name changes nothing and spaces are trimmed: as the
  rename does today.
- E14 (U4–U6) The progress box, the progress button and the hint card each
  get one proof site outside the scanner: unused code is not allowed, and
  the scanner belongs to other branches.
- E15 (P2) A failed work closes the box and the page shows the error it
  shows without the box; the box closes only itself, never a window above
  it: review 2026-12-10, a failure looked like a cancel and the wrong window
  closed.
- E16 (U4) "Abbrechen" while a link is read closes the box, imports nothing,
  opens no editor and shows no message; I stay where I started: as the flow
  does today when I close the link sheet or the review.
- E17 (U4) System back now cancels the reading (before, it did nothing): the
  same for every progress box (E8).
- E18 (U5) The proof site for the progress button is "Teilen"/"Speichern" in
  the data export: a filled button with only a label and its own busy state;
  no site needs a tonal progress button.
- E19 (U5) A busy button keeps its filled colour and its label, with the
  spinner before it (today the spinner replaced the label and the button
  greyed out): P1 puts the spinner before the label.
- E20 (U6) The proof site for the hint card is the guest hint on the
  household card: icon and text, no button, so it fits the card without a
  product change.

- E34 (C11, 2026-12-19) A label too long for half the width wraps inside
  its button and is never cut: the hint card wraps the same way (H1); both
  buttons keep half the width as on "Bestätigen A2".

### Von der Session entschieden (#967)

Settled 2026-12-22 by the #967 session or by its criteria run. The user may
object to each.

- E35 (G1) A product picture that fails to load falls back to the stored or
  same-named icon, else the letter, and the item is not asked: an item with
  a picture is never asked (#967 session).
- E36 (G1) "Same-named" ignores case and spaces at the ends: the shopping
  list already treats the name like this ("Milch ist Milch").
- E37 (G3) A recipe line sends only its food ("Olivenöl", not "2 EL
  Olivenöl") (#967 session).
- E38 (G3) Names travel in the body of the request, never in its address:
  the search server logs addresses (#967 comment, "Privates").
- E39 (G4) At most 50 names per request, each name once; empty names and
  names over 100 characters never go out: the server refuses such a request
  as a whole (#967 session).
- E40 (G4) The app asks in the background, never per typed letter and never
  for search hits; the letter shows meanwhile (#967 session).
- E41 (G4) Items from before this version are asked once without the user:
  as the recipes got their AI assignment once (cookbook Z4).
- E42 (G5) "Nothing fits" is kept until the server names another
  generation: the server's contract.
- E43 (G6, G7) "Later", no network and failures are asked again at the next
  start, not sooner: the server's contract for "later"; one rule for all.
- E44 (G7) No message, spinner or price tag while asking or on failure
  (#967 session).
- E45 (G8) Renaming an item keeps its icon: the icon "does not change by
  itself"; the own choice (G11) fixes a wrong one.
- E46 (G9) A fetched drawing takes the place of the carried one; a drawing
  that cannot be drawn shows the letter (#967 session).
- E47 (G10) An icon lost to an older app comes back by itself; my own
  choice survives the older app's save: v3.11.1 drops unknown fields
  (coordinator 2026-12-22).
- E48 (G11) The sheet "Icon ändern" has handle and X (S1) and shows all
  icons in the server's order in a scrolling grid: every sheet has them
  (decision X); the mock shows a cut of 20. Changed 2026-12-23 (E71):
  icons that arrive while the sheet is open stand at the end until it
  opens again.
- E49 (G11) A tap only moves the frame; "Fertig" saves; X, scrim and back
  save nothing: the mock has "Fertig", and S2 says a way out does nothing.
  Changed 2026-12-23 (E74): a tap moves the frame and changes the header
  to my pick; it still saves nothing.
- E50 (G12) An own choice on my private shopping list stays private (#967
  session).
- E51 (G13) Search hits and receipt candidates show an icon only when the
  household already knows it, else the letter; they are never asked (#967
  session). Changed 2026-12-23 (user 2026-12-23, "erst mit der neuen
  suche"): what this work already shows with drawn icons stays as built
  (receipt candidates, the rows of the recipe food pick, the diary;
  G13); nothing is taken out. Only what still shows the old white
  symbols waits: hits of the product search and "Zuletzt ausgewählt"
  follow with #940, the suggestions of the add line with #1068, by the
  same rule and never asked.
- E52 (G15) Favorites, restored items, recipe lines put on the list,
  "Kaufen" in the cooking mode, plans and copied diary entries take their
  icon along; "Produkt ersetzen" on a Vorrat item (called "Produkt
  wechseln" here before 2026-12-24) takes the new product's: they are the same
  food, so asking again would only cost. A rest put back takes the icon of
  its item; a product eaten straight into the diary is asked like any
  Vorrat item, because it is one (shopping K77).
- E53 (G9) With an icon it cannot draw, the app checks the state of the
  drawings once per start even with nothing to ask: else a phone that only
  receives icons from others would never learn of new drawings.
  Changed 2026-12-23 (E71): opening "Icon ändern" also checks, once per
  start; a successful start check counts for it.
- E54 (G12) In this release an own choice stays in the household and does
  not go to the server: the #967 comment leaves that point open.
- E55 (inventory K98, scanner I2) The Vorrat Verlauf keeps its action signs
  and a receipt line keeps its status sign: the user did not order icons
  there; small scope for the next release.
- E56 Kitchen helpers (Küchenhelfer) are not food: they keep their letter
  and are never asked.
- E57 (cookbook_new Z1, Z4, Z6, Z7) A recipe or Vorlage without steps is
  never sent to the AI, not at saving, not in the fill-in, not after an
  edit: without symbols the AI has nothing left to give, and a failed ask
  would show a pointless notice.
- E58 (G3; coordinator 2026-12-22) A recipe line sends its food without any
  number and without a unit directly after a number ("500 g Weizenmehl
  Type 405" sends "Weizenmehl Type"; "200 g" sends nothing): no amount may
  leave the phone, the app cannot tell "405" from an amount for sure, and
  leaving such lines out would mean flour never gets an icon. Vorrat items
  and list entries keep their whole name.
- E59 (G16) Storing an icon never undoes, brings back or holds up what a
  user did, and offline nothing is queued that could overwrite others
  later: icons are stored in the background without a tap, so nothing else
  may change with them (review finding 2026-12-22).
- E60 (G3, G15) A list entry that came from a Vorrat item is never asked by
  itself; it takes its Vorrat item's icon, also a later one: so a Vorrat
  item named only as its receipt line is printed is not sent through the
  list either. Changed 2026-12-23 (E70): this holds for a Vorrat item
  called like its printed line that is no known product; a known product
  is asked through the Vorrat, and the list entry takes its icon along.
  Known limit (session decision 2026-12-23, user informed, may object):
  when a food runs short while a Vorlage is cooked, the meal keeps an
  open row; if I put that row on the shopping list myself, it is a list
  entry like any other and its name is asked, also when it is the
  printed text of my own product.
- E61 (G11) An item whose photo fails to load acts like an item with a
  photo: a tap does nothing. The rule stays "has a photo or not", and a
  photo that loads later would hide the chosen icon anyway.
- E62 (G11) A failed or offline "Fertig" keeps the sheet open with my pick
  framed and shows the error inside it; nothing is queued: like the shelf
  choice, and the user can try again at once. Changed 2026-12-23 (E74):
  the header keeps my pick too.
- E63 (G12) A new item whose name has an own choice is not sent to the
  server: the answer would never show.
- E64 (G12) Renaming an item does not move or drop the choice of its old
  name; the renamed item keeps what it had stored (G8).
- E65 (G12) Two choices for the same name: the later one wins; choices for
  different names never touch each other.
- E66 (G12) A private choice holds for my private list only; a household
  choice shows there too unless I made a private one: E50 keeps private
  things private, and the household choice is still the best guess.
- E67 (G12) An older app version shows what it shows; it never erases a
  choice (G10).
- E68 (G5; proposal 2026-12-22) A stored "nothing fits" of a newer
  generation is never asked again or overwritten by a phone that knows an
  older one: two phones may know different generations and must not
  overwrite each other in turn.
- E69 (G16; proposal 2026-12-22) An entry removed from either list while
  its icon is stored stays removed, and a diary amount changed meanwhile
  stays everywhere: the G16 rule, made explicit after a review of the
  storing code.
- E70 (G3, G15; phone test 2026-12-23, session decision, user may object)
  A Vorrat item called like its printed receipt line is asked when it is
  a known product (a product of the shared catalog, or a barcode);
  otherwise it stays unasked, and an item the AI estimated stays unasked
  in any case; the same holds for that item as the food of a Vorlage
  (review 2026-12-23, session decision, user may object), and a Vorlage
  line with several packs is not asked when one of them may not be.
  Only the name goes out, never the barcode. "Called like"
  is the exact comparison built today, apart from spaces at the ends;
  this change makes the rule less strict, never stricter. Reason:
  "Rispentomaten" kept its letter on the phone, presumably for this
  reason (its data could not be read there); the rule was too strict in
  any case, because a receipt line can only be saved with a chosen
  product.
- E71 (G9; phone test 2026-12-23, session decision, user may object)
  Opening "Icon ändern" checks the state of the drawings once per start
  and fetches another state; it sends no name and never makes the sheet
  wait. A failed or offline check may run again at the next opening.
  Proposal 2026-12-23: the start counts as checked once an answer of
  this start named the state, or the start check of E53 succeeded, and
  the drawings of that state are on the phone; a check whose drawings
  fail to arrive counts as failed. Reason: one check per start is enough,
  and a failed one must not cost the new drawings until the next start.
  The answer to this check carries only the state of the drawings and the
  drawings, no generation, so it never makes a "nothing fits" outdated;
  such names are asked again only as G5 says, when an answer to a name
  question names a newer generation. While the sheet is open, every tile
  keeps its place and icons that arrive stand at the end of the grid; the
  next opening shows the server's order; a redrawn icon changes in place
  (session decision 2026-12-23, user may object). Reason: the new state
  puts `gemuesemix` at place 38 and `tomatenmark` at place 86, in front
  of `oel`, so the tiles would shift under my finger even with the same
  scroll offset.
- E73 (G9, G11; proposal 2026-12-23) When the sheet is open for an item
  whose stored icon the app could not draw yet and that drawing arrives,
  that tile is framed and shows in the header, unless I already picked
  one; the grid does not scroll to it. Reason: the frame shows the
  current icon, and the visible part must not jump (decision 4 of the
  phone test).
- E74 (G11; phone test 2026-12-23, session decision, user may object) The
  header of "Icon ändern" shows my pick at once, also after a failed save
  and for an item that showed its letter; nothing is saved before
  "Fertig". Reason: on the phone the header kept the old icon while the
  frame moved.
- E75 (G11, G17; phone test 2026-12-23, session decision, user may
  object) "Icon ändern" opens with the framed tile fully visible when it
  stands below the first visible part; else at the top; after that only
  I scroll. Reason: the grid opened at the fruit, and the framed icon
  stood about two screens below.
- E76 (G19, settings Q17; coordinator 2026-12-28, user may object) With
  my switch "Icons für Artikel ohne Bild" off, no icon request leaves my
  phone from any flow (Vorrat, household list, recipe lines, Vorlagen,
  start, older-app repair, "later"); the own choice, the stored icon, a
  same-named item's icon, taken-along icons and plain foods' list icons
  still show, and icons already there stay. Reason: the user decided
  "off means no names go out" and "the letter shows"; what the phone
  knows without the server costs nothing.
- E77 (G9, G11, G19; coordinator 2026-12-28) The check of the drawings'
  state and their fetch go on with the switch off: they carry no name,
  and "Icon ändern" must keep the newest drawings.
- E78 (G20; coordinator 2026-12-28) Turning the switch off counts at
  once, also offline, and drops every name still waiting; the answer to a
  request already on its way may still be used (not checked): it cannot be
  called back.
- E79 (G21; coordinator 2026-12-28) Turning the switch on asks the open
  names at once, without a restart, by G4 to G7; "nothing fits" stays
  kept. Reason: the user expects icons right after turning it on.
- E80 (G22; coordinator 2026-12-28) Until the app has read the choice of
  the signed-in account, no name goes out; a failed read sends nothing,
  without a message, until a later read says on. A choice this phone
  already read for this account counts offline. This differs from the
  rest question, which asks when its read fails: there, asking once too
  many is harmless; a sent name cannot be taken back.
- E81 (G23; coordinator 2026-12-28) The switch belongs to my account and
  changes nothing for the other members: their phones still ask shared
  items, and I see the icons they store. Reason: the user's "jeder für
  sich".

## Offene Fragen

None. (Q1 and Q2 of 2026-12-19 were settled by the orchestrator on
2026-12-20, see U2.)

### Offene Fragen (#967)

Cited in the #967 criteria as "question Q1/Q2/Q3/Q4 of #967".

- Q1 Dürfen auch Namen an den Server gehen, die du nicht freigegeben hast:
  von Hand getippte Tagebuch-Einträge ("Cappuccino"), Titel von Mahlzeiten
  und Rezepten ("Hähnchen mit Reis") und Belegzeilen ("HAEHN.BRUST 400G")?
  Bis zur Antwort geht keiner davon hinaus (G3).
  Narrowed 2026-12-23 (E70): a Vorrat item that is a known product is
  asked with its name even when that name equals its printed line; Q1
  stays open for every other printed line.
- Q2 answered by the user 2026-12-22 ("Ja"): a tap on the picture opens
  "Icon ändern" on the Vorrat page and in the details sheet; see G11.
- Q3 answered by the user 2026-12-22 ("für alle gleichnamigen"): an own
  choice holds for every item of that name in the household; see G12.
- Q4 Dürfen auch Namen von deiner privaten Einkaufsliste an den
  Icon-Server? Bis zur Antwort geht keiner hinaus (G3).

G17 (Look): in "Icon ändern" (G11) the scrolled grid never touches the picture at the top left: a fixed gap stays visible between that picture and the top edge of the scrolling grid, and likewise above "Fertig"; before I scroll, the first row stands no farther from the picture than that gap. Source: User 2026-12-23, phone test ("das steckt im anderen drin"); the gap of about 12 dp is a proposal 2026-12-23, user may object. Changed 2026-12-23 (G11, E75): "before I scroll" now means when the grid opens at the top; when it opens scrolled to the framed tile, only the gaps hold.

G18 (Look): when the save of "Icon ändern" fails (G11), the error line reads "Das Icon konnte nicht gespeichert werden. Prüfe deine Verbindung und versuche es noch einmal." and in English "Could not save the icon. Check your connection and try again." Source: session, phone test 2026-12-23, user may object (offline, trying again alone does not help).
