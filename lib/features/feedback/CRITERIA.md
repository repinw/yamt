# Feedback – acceptance criteria

Criteria for sending feedback with pictures from the app, the list "Verlauf", and the admin web app where the developer reads and answers (issue #502). A message a user sends is a **Meldung** (`FeedbackReport`).

Sources and their short names:

- **Issue**: #502 with its decision comments of 2026-12-16.
- **User 2026-12-16**: "1a und 1b. 2b 31 und 3b und später wenn alles steht 3c
  als neue issue" (31 read as 3a, told to the user); "Yes, off" (no picture at
  the start); "ja, ohne chips"; "ja, später" (1c); "ja, nur die Account-ID";
  "ja" to an admin web app instead of GitHub issues.
- **User 2026-12-22**: "Ja, übernehmen" (copy the painter of `feedback` 3.2.0,
  add blacking out and gallery pictures; the package itself stays out).
- **User 2026-12-29**: "quetsche es auch noch vor dem release ein".
- **User 2026-12-29**: "Ja, danach" (the admin web app of the mock comes in a
  pull request of its own after 3.12.0, with its criteria W1 to W6; until then
  the developer reads in the Firebase console).
- **Mocks**: canvas "Feedback #502 Varianten", boards Einstieg (1a, 1b), Blatt
  (2b), Ablauf, Antwort (3a, 3b), Webapp.
- **Proposal 2026-12-29**: a small choice of the session, user may object.
- **UI rules**: `architecture/widgets-and-ui.md`.

Not part of this, both later: the button "Fehler melden" in error messages
(1c) and the support chat (3c).

## Einstieg

### K1 – The menu has "Feedback senden"
Source: User 2026-12-16 (1a); mock Einstieg.
Given: the side menu is open.
When: I look at the section "App".
Then: "Feedback senden" stands directly after "Über die App", and a tap closes the menu and opens the feedback sheet.

### K2 – Shaking asks first
Source: User 2026-12-16 (1b); mock Einstieg.
Given: I am signed in and on a page of the app.
When: I shake the phone.
Then: a sheet asks "Etwas klemmt?" with "Feedback senden" and "Nein". "Feedback senden" opens the feedback sheet, "Nein" closes the question and sends nothing.

### K3 – When shaking does nothing
Source: mock Einstieg ("kann beim Gehen und Kochen falsch auslösen"); Proposal 2026-12-29 for each row.
| Situation                                         | Shaking        |
| ------------------------------------------------- | -------------- |
| Tagebuch, Vorrat, Kochbuch, Fortschritt, settings | asks           |
| cooking mode                                      | does nothing   |
| sign-in, onboarding, update page                  | does nothing   |
| the question or the feedback sheet is open        | does nothing   |
| the page that shows the recovery key              | does nothing   |
| the app is in the background                      | does nothing   |
| switch of K4 is off                               | does nothing   |

### K4 – A switch turns shaking off
Source: mock Einstieg ("Vorschlag: ein Schalter"); Proposal 2026-12-29.
Given: I open the settings.
When: I look at the rows for the app.
Then: there is a switch "Schütteln für Feedback". It is on at first, and my choice stays after a restart. It holds for this phone.

### K5 – What counts as shaking
Source: mock Einstieg; Proposal 2026-12-29.
A push starts when the acceleration without gravity rises above 15 m/s²; as long as it stays above, it is one push. Pushes less than 100 ms apart count once. Shaking is three pushes within one second.
| Pushes at (ms)        | Shaking |
| --------------------- | ------- |
| 0                     | no      |
| 0, 300                | no      |
| 0, 300, 600           | yes     |
| 0, 500, 1000          | yes     |
| 0, 600, 1200          | no      |
| 0, 50, 90             | no      |
| 0, 600, 1200, 1500    | yes     |
One hard move that stays above for 500 ms is one push. After a hit, the next one needs three new pushes.
Phone only: whether walking or putting the phone down stays quiet, and whether a normal shake is enough.

## Feedback-Blatt

### K6 – The sheet starts empty and without a picture
Source: User 2026-12-16 ("Yes, off", "ja, ohne chips"); mock Ablauf 1.
Given: I open the feedback sheet.
Then: it shows the field "Was ist passiert oder was wünschst du dir?", the buttons "Diese Seite" and "Aus Galerie", what goes along (K13), and "Senden". No picture is attached, there is no choice between bug and wish, and no field for an e-mail address.

### K7 – "Senden" needs text
Source: mock Ablauf 1 (button off while empty); Proposal 2026-12-29 (limit).
| Text                  | "Senden" |
| --------------------- | -------- |
| empty                 | off      |
| only spaces           | off      |
| empty, one picture    | off      |
| "Scanner geht nicht"  | on       |
| 2000 characters       | on       |
The field takes no more than 2000 characters. Spaces around the text are not sent.

### K8 – "Diese Seite" attaches the page behind the sheet
Source: User 2026-12-16 (2b); mocks Einstieg (1a), Blatt.
| I came from                     | The picture shows                     |
| ------------------------------- | ------------------------------------- |
| shaking on the page Vorrat      | Vorrat, without the question or sheet |
| the menu, opened over Tagebuch  | Tagebuch, without the menu            |
The page can be attached once; while it is attached, only a gallery picture can be added.

### K9 – "Aus Galerie" attaches an own picture
Source: Issue ("Bilder einfügen"); User 2026-12-22; mock Ablauf 2.
Given: the sheet is open.
When: I tap "Aus Galerie" and pick a picture.
Then: it is attached. When I pick none, nothing changes. When the picture cannot be read, the sheet says so and keeps text and pictures. While a picked picture is still being read, "Senden" waits for it.

### K10 – Up to three pictures, each can go again
Source: mock Ablauf 2 ("höchstens drei Bilder"); Proposal 2026-12-29.
Given: pictures are attached.
Then: they stand side by side as small previews, each with a × that takes it away. With three pictures nothing more can be added; after a × it can.

### K11 – Mark and black out
Source: User 2026-12-22; mock Ablauf 3.
Given: a page picture or a gallery picture is attached.
When: I tap its preview.
Then: it opens large with "Markieren" (a free line), "Schwärzen" (a black bar over the area I drag), "Rückgängig" (takes back the last step) and "Fertig" (back to the sheet, whose preview shows the result). Leaving with back changes nothing. When "Fertig" fails, "Erneut versuchen" brings back the picture with its marks.

### K12 – A blacked out area cannot be recovered
Source: mock Ablauf 3 ("Geschwärztes wird fest ins Bild gerechnet").
Given: I blacked out an area.
When: the picture is sent.
Then: the sent picture holds only black pixels there, and the original picture is not sent. Location, device and time of a gallery picture are not sent either.

### K13 – The sheet names what goes along
Source: User 2026-12-16 ("ja, nur die Account-ID"); mock Blatt.
Given: the sheet is open.
Then: it says "Mit dabei: Version 3.12.0 · Android · Tagebuch · Deutsch" with the real values, and "diese Seite" for a page without a name of its own, such as a recipe (Proposal 2026-12-29). It also says "Text und Bild können wir lesen. Dein Tagebuch bleibt verschlüsselt und geht nicht mit."
Sent are exactly: text, pictures, app version, platform, page, language, time, account ID. Never the e-mail address, the name, or ids of recipes, meals or entries in the page.

### K14 – Closing with content asks first
Source: Proposal 2026-12-29 (same pattern as `AppLeaveGuard`).
Given: I typed text or attached a picture.
When: I close the sheet without sending.
Then: the app asks before it throws the content away. An empty sheet closes at once. While it sends, the sheet stays open until it is done, so nothing that was thrown away arrives (Proposal 2026-12-29).

### K15 – Sending
Source: User 2026-12-16 (3a); mock Ablauf 4.
Given: I wrote text.
When: I tap "Senden".
Then: the button shows that it works and a second tap sends nothing more. After it, the sheet says "Danke dir!" and "Wir lesen jede Meldung. Unsere Antwort findest du im „Verlauf“.", with "Fertig" and "Verlauf ansehen".

### K16 – Sending fails
Source: mock Blatt ("Fehler beim Senden zeigt das Blatt selbst an, nicht als Snackbar").
Given: there is no network, or the server refuses.
When: I tap "Senden".
Then: the sheet itself says that the feedback could not be sent. Text and pictures stay, and "Senden" works again. Nothing half sent shows in "Verlauf", and a second try creates one Meldung, not two. If only the server's answer got lost, the sheet thanks me. If I changed something before the second try and the first one had arrived after all, the changed one goes as its own Meldung, so nothing I wrote or blacked out is lost.

## Verlauf

### K17 – The way to the list
Source: User 2026-12-16 (3b); User 2026-12-29, "zu sehr versteckt. nenn es verlauf oder so und deutlicher"; Proposal 2026-12-29 (in the sheet, so the menu gets one entry only).
Given: I have sent a Meldung before.
When: I open the feedback sheet.
Then: the first thing below the title is a button over the whole width, with an icon and "Verlauf" on the left and an arrow at the right end. Without a Meldung there is no button. When my Meldungen cannot be loaded, the button shows, and the list names the error.

### K18 – The list
Source: User 2026-12-16 (3b); mock Antwort.
Given: I have sent several.
When: I open "Verlauf".
Then: I see only my own, newest first, each with its state, my text and the day, and below it our answer ("Wir: …") when there is one.
| Stored state               | Shown             |
| -------------------------- | ----------------- |
| new                        | Gesendet          |
| read                       | Gelesen           |
| fixed, version 3.12        | Behoben in 3.12   |

### K19 – A point shows news
Source: mock Antwort ("Ein Punkt am Menüeintrag zeigt Neues beim nächsten Öffnen"); Proposal 2026-12-29 (which changes count).
| Since I last opened the list    | Point at "Feedback senden" and at "Verlauf" |
| ------------------------------- | ------------------------------------------ |
| nothing changed                 | no                                         |
| new answer, or answer changed   | yes                                        |
| became "Behoben"                | yes                                        |
| became "Gelesen" only           | no                                         |
Opening the list takes the point away. There is no push.

### K20 – Guests, other accounts, deleted accounts
Source: Issue (account ID only); notes of #502 ("delete-user-data.ts must also delete the new paths").
| Case                          | Result                                             |
| ----------------------------- | -------------------------------------------------- |
| guest without a linked account | can send and sees the own list                    |
| another account               | cannot read my Meldungen or pictures               |
| I change my text or our answer through the server | refused                        |
| I delete my account           | my Meldungen and their pictures are deleted        |

### K21 – Look
Source: UI rules.
Every new surface works in light and dark and with text size 2.0, in German and English. Icon buttons have a label, tap targets are at least 48 × 48.

### K22 – Licences of the painter
Source: User 2026-12-22 ("Ja, übernehmen").
Given: I open "Über die App" and there the licences.
Then: `feedback` (Apache-2.0) and `painter` (BSD-2-Clause) are listed with their full text.

### K23 (Look) – The × sits in the corner of a preview
The × of an attached picture sits in its top right corner on a round, filled spot that stands out from dark and light pictures. Source: phone test 2026-12-29, step 3; proposal, user may object.

### K24 (Look) – The large picture has an edge
On "Bild bearbeiten" a thin line shows where the picture ends. Source: phone test 2026-12-29, step 3; proposal, user may object.

### K25 (Look) – Nothing that is off looks tappable while sending
While it sends, the × of the sheet and the × of each picture are grey. Source: phone test 2026-12-29, step 4; proposal, user may object.

### K26 (Look) – A picture without text says what is missing
While a picture is attached and the text is empty or only spaces, "Schreib noch kurz dazu, worum es geht." stands at the text field, because "Senden" is off then. Without a picture, or with text, the line is gone. Source: phone test 2026-12-30; User 2026-12-30, "Ja, auf master", after seeing the rendered pictures.

### K27 (Look) – The state of a Meldung is easy to see
In "Verlauf", "Gesendet" and "Gelesen" are as large as "Behoben in …" and not grey; only "Behoben in …" has the accent color. Source: phone test 2026-12-30; User 2026-12-30, "Ja, auf master", after seeing the rendered pictures.

### K28 (Look) – "Schwärzen" shows a crossed-out eye
The icon of "Schwärzen" is a crossed-out eye, no light rectangle. Source: phone test 2026-12-30; User 2026-12-30, "Ja, auf master", after seeing the rendered pictures.

### K29 (Look) – "Fertig" is as wide as "Senden"
On "Bild bearbeiten", "Fertig" takes the whole width below the tools. Source: phone test 2026-12-30; User 2026-12-30, "Ja, auf master", after seeing the rendered pictures.

## Admin-Web-App

### W1 – Only the developer gets in
Source: Issue ("Admin-Claim in den Regeln"); mock Webapp.
| Who opens the address             | Sees                         |
| --------------------------------- | ---------------------------- |
| not signed in                     | only the sign-in             |
| signed in without the admin claim | "Kein Zugang", no Meldung    |
| signed in with the admin claim    | the Meldungen                |
The server rules refuse everyone else, whatever the page shows.

### W2 – The list
Source: mock Webapp.
Newest first, with state, text, time, number of pictures and version. The filter "Offen" shows new and read, "Behoben" the fixed ones, "Alle" all; "Offen" is chosen at first.

### W3 – A Meldung
Source: mock Webapp; User 2026-12-16 (account ID only).
Opening one shows its full text, its pictures (a click opens one in full size), time, version, platform, page, language and account ID.

### W4 – Opening marks it as read
Source: mock Webapp ("Vorschlag"); Proposal 2026-12-29.
| State when opened | State after |
| ----------------- | ----------- |
| new               | read        |
| read              | read        |
| fixed             | fixed       |
The state on the server counts, also when the page was offline.

### W5 – State and answer
Source: User 2026-12-16 (web app for state and answers, for 3b); mock Webapp.
"Behoben" asks for the version and is refused without one. "Antwort speichern" stores the answer, and the user finds it in "Verlauf" (K18). A failed save says so and keeps the typed text and the state.
| Action                                   | Stored                                 |
| ---------------------------------------- | -------------------------------------- |
| "Gelesen" on a fixed Meldung             | read, without a version, at once; no news, unless it has an answer |
| empty answer saved                       | no answer; no news, unless it is fixed |
| no connection                            | says that it goes out once online      |
| answer over 2000, version over 32        | nothing; it says so, and saving is off |
A typed answer stays while I scroll, turn the phone or change the window. A change from another tab shows up, but never over a draft. Rows and drafts: Proposal 2026-12-30.

### W6 – Small screen
Source: mock Webapp ("Läuft auch im Browser am Handy").
On a narrow window the list and the Meldung come one after the other, with a way back.
