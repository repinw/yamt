# Standard-Bausteine – acceptance criteria

Criteria for issue #1040 "Standard-Bausteine: Bottom Sheet, Dialog und
Hinweisfläche": the shared sheet, the choice sheet, the input sheet, the
progress states and the hint surface in `lib/core/widgets/`, plus six proof
call sites (U1–U6).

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
  is the X and the scrim.
- **Decision Scope** (user, 2026-12-10, "ja mach das. ich will keine 10
  entscheidungen gleichzeutig treffen"): #1040 only builds the blocks.
- **Session** (#1040 session, 2026-12-10, posted in #1040; the user may
  object): input = sheet on the keyboard (board "Eingabe B"); progress = the
  tapped button shows the spinner (board "Idee 4"), a small blocking box in
  the middle only where the page must be blocked (board "Fortschritt A");
  hint = card with an icon column, text, buttons flush below, error tinted
  red (board "Hinweis A"); a confirmation with one action uses the choice
  sheet with one row.
- **Mock <name>**: a board of the #1040 canvas
  (https://claude.ai/artifact/LER3PiVAtTXyvZnjzhTMCM): "Sheet B", "Kurzes
  Sheet" variant B, "Idee 3", "Eingabe B", "Idee 4", "Fortschritt A",
  "Hinweis A". Texts on the boards (Beleg, Rezept, Preis) are examples, not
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
Source: decision Wahl; mock "Idee 3".
Given: an action that needs a confirmation.
Then: a sheet from below opens (S1–S7 hold), with the question as its
title, an optional lead line in the muted text colour, and one large row per
choice.
Must not: a dialog in the middle of the screen.

### C2 – Each choice row says what happens
Source: decision Wahl; mock "Idee 3"; issue notes for board "Idee 3" ("Knöpfe
heißen wie die Tat").
Rule: a row shows the name of the deed in the title weight, and below it one
sentence in the muted text colour that says what then happens. The whole row
is one tap target.
Example (mock "Idee 3", look only): "Artikel behalten" / "Wir löschen nur den
Beleg und seine Fotos."
Must not: a row labelled "OK", "Ja" or "Nein".

### C3 – The dangerous choice is red
Source: decision Wahl; mock "Idee 3".
Rule: the name of a choice that deletes or removes something shows in the
error colour; the other names show in the text colour. The sentence below
stays muted in both.

### C4 – No "Abbrechen" button
Source: decision Wahl; mock "Idee 3" ("Kein „Abbrechen“-Knopf: das X und die
Abdunklung sind der Ausweg").
| What I do                | Expected                                   |
| ------------------------ | ------------------------------------------ |
| tap a choice row         | sheet closes, that choice happens          |
| tap X, scrim, back, drag | sheet closes, nothing happens (S2)         |
Must not: an "Abbrechen" button or row.

### C5 – A confirmation with one deed has one row
Source: session ("eine einfache Nachfrage mit nur einer Tat nutzt dasselbe
Wahl-Sheet mit einer Zeile").
Given: a confirmation with only one deed, e.g. "Löschen?".
Then: the choice sheet shows exactly one row; not doing it is the way out of
C4.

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
sheet in U1, the choice sheet in U2, the input sheet in U3, the progress box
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

### U2 – Household confirmations use the choice sheet with one row
Source: caller brief 2026-12-10 (proof site); decision Wahl; session (C5).
Given: I am admin of a household with the member "Anna".
| I tap                      | Sheet title              | Row name           | Row colour |
| -------------------------- | ------------------------ | ------------------ | ---------- |
| "Entfernen" on Anna        | "Mitglied entfernen?"    | "Entfernen"        | error red  |
| "Zum Admin machen" on Anna | "Anna zum Admin machen?" | "Zum Admin machen" | text       |
Then: below the row name stands one sentence of what happens (wording may
change with the l10n agent; today's message texts are the starting point).
| What I do            | Expected                              |
| -------------------- | ------------------------------------- |
| tap the row          | the action runs, as today             |
| tap X, scrim or back | nothing happens, Anna stays as she is |
Must not: an "Abbrechen" button; a dialog in the middle.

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
  member.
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

## Offene Fragen

None.
