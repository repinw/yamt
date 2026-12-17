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
the width of the dialog's content and at least 48 high. The left one is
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
And: a question that takes nothing away, "Anna zum Admin machen?", has the
safe button „Nicht jetzt“ (orchestrator decision 2026-12-20, user may
object; U2).

### C11 – A long button label wraps
Source: proposal 2026-12-19, user may object (E34).
Given: a label too long for half the width, e.g. "Von der Liste nehmen"
beside "Behalten" on a small phone.
Then: the label wraps to a second line inside its button; both buttons keep
half the width and the same height.
Must not: a label is cut with "…".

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

## Offene Fragen

None. (Q1 and Q2 of 2026-12-19 were settled by the orchestrator on
2026-12-20, see U2.)
