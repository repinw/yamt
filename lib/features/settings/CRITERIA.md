# Settings – acceptance criteria

Criteria for the page "Quellen" in Einstellungen, which names where our
product data comes from and under which licences, and for the row "Icons
für Artikel ohne Bild" (Q17 ff.). What the app does while that row is off
lives in `lib/core/widgets/CRITERIA.md`, G19 to G23. The row "Datenschutz"
is Q22 to Q24. Further blocks below
cover the colour preview (V), the sheet "Nährwert-Ziele" (N) and the
order of the page Einstellungen (E); the rest of Settings has no criteria in
this file yet.

Sources and their short names:

- **Order**: the orchestrator's order of 2026-12-22 for #967, as quoted in
  the session notes `generic-foods-967/quellenseite.md`: build the sources
  page first as its own small PR, "Open Food Facts mit Datenbank- und
  Bildlizenz, Wortlaut an der Quelle geprüft". Origin: step 5 of the #967
  plan ("eine Seite mit den Quellen").
- **OFF terms**: https://world.openfoodfacts.org/terms-of-use, sections
  "Licences" and "Authorship and attribution", as quoted in the notes
  (read there on 2026-12-22; the
  French version is binding, the English one is for information). Database
  under ODbL 1.0, single contents under DbCL 1.0, product photos under
  CC BY-SA 3.0; name the licence and Open Food Facts as author, with a link
  to openfoodfacts.org, a country page, or the product page.
- **ODbL 4.3**: the sample notice of the Open Database License 1.0, section
  4.3, as quoted in the notes: "Contains information from DATABASE NAME, which is made available
  here under the Open Database License (ODbL)."
- **Proposal 2026-12-22**: the session's proposals in the same notes, or a
  small choice of the criteria agent; the user may object to each.
- **User rule (b)**: app texts say "wir" and do not name the app.
- **User rule (c)**: minimal, space-saving UI without redundant titles.
- **User 2026-12-17**: "A: ganz zeigen" (names show in full and wrap; see
  `architecture/widgets-and-ui.md`, section "Look").
- **UI rules**: `architecture/widgets-and-ui.md` (light, dark and large
  text; tap targets 48 × 48; icon-only buttons have a label; every text in
  English and German).
- **Text sizes**: `lib/features/home/CRITERIA.md` K17 (user 2026-12-16,
  „auch bei Systemschrift 1,3 und 2,0“).
- **Brief**: the orchestrator's brief for this file, 2026-12-22 (German and
  English; large text and screen reader only as far as the UI rules ask).
- **Brief 2026-12-23**: the orchestrator's brief for the second block (main
  part of #967): the exact credits the three table licences ask for, as
  given there (not read at the source by the criteria agent):
  - BLS: „Max Rubner-Institut (2025): Bundeslebensmittelschlüssel (BLS),
    Version 4.0 — Deutsche Nährstoffdatenbank. Karlsruhe. DOI:
    10.25826/Data20251217-134202-0“, CC BY 4.0; the nutrition values of all
    plain foods. Our change: for the foods named in the official erratum
    (August 2026) we calculate the energy with the erratum's formula.
  - Norway: „Matvaretabellen, Mattilsynet, www.matvaretabellen.no“,
    CC BY 4.0; portion sizes (one egg, one slice).
  - Netherlands: „Voedingseenheden en matenbestand, Portie-online versie
    2026/2.1, Rijksinstituut voor Volksgezondheid en Milieu“, CC BY 4.0;
    portion sizes.
- **Proposal 2026-12-23**: the orchestrator's wording proposal in the same
  brief, or the criteria agent's change of it; the user may object to each.
- **User 2026-12-28**: "Ja, Schalter bauen" (#967), the answer to the
  question whether everyone may turn off for themselves that the name of an
  item without a picture goes to our server and on to an AI service; then
  new items show their initial and "Icon ändern" still works by hand.
- **Proposal 2026-12-28**: the coordinator's choices for that row (default,
  account, place, texts, save failure), or the criteria agent's change of
  them; the user may object to each.

Numbering: the criteria here use the prefix **Q**. The tests in
`test/features/settings/acceptance/m5_m6_settings_texts_test.dart` cite M5
and M6 of `lib/core/theme/CRITERIA.md`; other tests under
`test/features/settings/` cite K4, K35 and K50 of other features' files.
None of them live in this file.

Not covered: a list of open source packages; the page "Datenschutz"; what the row "Über die App"
does; any notice next to a single product or photo. For the row "Icons für
Artikel ohne Bild": the product search and the lookup of plain foods, which
that row does not touch (see Q17).

## Der Weg zur Seite

### Q1 – A row "Quellen" directly above "Über die App"
Source: Order; proposal 2026-12-22, user may object; phone test 2026-12-22,
proposal of the session, user may object (second line).
Given: I open Einstellungen.
When: I scroll to the section "App".
Then: the section has a row "Quellen" directly above the row "Über die App".
Its second line reads „Woher unsere Produktdaten kommen“.

### Q2 – A tap on "Quellen" opens the page, back returns to Einstellungen
Source: Order; proposal 2026-12-22, user may object.
Given: I am in Einstellungen.
When: I tap "Quellen".
Then: a page with the title "Quellen" opens.
When: I tap the back arrow in its title bar, or use the phone's back.
Then: I am back in Einstellungen.

## Open Food Facts

### Q3 – What we use Open Food Facts for
Source: Order; OFF terms; proposal 2026-12-22, user may object (wording);
user rule (b).
Given: the page "Quellen" is open in German.
Then: it shows the sentence „Viele Produktdaten und Produktfotos kommen von
Open Food Facts, einer freien Datenbank, an der alle mitschreiben können.“
Must not: the app's name in any text of the page.
Note: the block has no heading of its own above this sentence, because the
sentence and the first link row already name Open Food Facts (user rule c;
proposal 2026-12-22, user may object).

### Q4 – The required notice
Source: ODbL 4.3; OFF terms; proposal 2026-12-22, user may object
(German wording).
Given: the page "Quellen" is open in German.
Then: below the sentence of Q3 it shows „Enthält Informationen aus Open
Food Facts, verfügbar unter der Open Database License (ODbL).“
Note: the notice is plain text; the links are the rows of Q5 (proposal
2026-12-22, user may object).

### Q5 – Four rows with Open Food Facts and the three licences
Source: Order; OFF terms; proposal 2026-12-22, user may object (row words);
phone test 2026-12-22, proposal of the session, user may object („Lizenz
der …“).
Given: the page "Quellen" is open in German.
Then: below the notice it shows four rows in this order. Each row shows the
licence's full name with its version; the licence names stay in English in
both languages, because they are proper names.

| Row | Shows                                                                   |
| --- | ----------------------------------------------------------------------- |
| 1   | „Open Food Facts“                                                       |
| 2   | „Lizenz der Datenbank“ and „Open Database License (ODbL) 1.0“           |
| 3   | „Lizenz der Inhalte“ and „Database Contents License (DbCL) 1.0“         |
| 4   | „Lizenz der Fotos“ and „Creative Commons Attribution-ShareAlike 3.0 (CC BY-SA 3.0)“ |

Must not: a licence shown only by its short name (such as „ODbL 1.0“)
without its full name.

### Q6 – Each row opens its address in the browser
Source: OFF terms (addresses); proposal 2026-12-22, user may object
(opened outside the app, as the store link of the app update does).
When: I tap a row of Q5.
Then: the phone opens exactly this address in its browser, outside the app.
The addresses are the same in German and English.

| Row                  | Address                                              |
| -------------------- | ---------------------------------------------------- |
| Open Food Facts      | https://openfoodfacts.org                            |
| Lizenz der Datenbank | https://opendatacommons.org/licenses/odbl/1.0/       |
| Lizenz der Inhalte   | https://opendatacommons.org/licenses/dbcl/1.0/       |
| Lizenz der Fotos     | https://creativecommons.org/licenses/by-sa/3.0/deed.en |

Phone only: that the browser really opens and shows the page.

## Lebensmittel ohne Marke

The second block of the page, below the four rows of Q5. Like the first
block it has no heading of its own (user rule c).

### Q12 – Where the values of plain foods come from
Source: Brief 2026-12-23; proposal 2026-12-23, user may object (wording:
„aus einer norwegischen und einer niederländischen Tabelle“ instead of
„aus zwei Tabellen aus Norwegen und den Niederlanden“, to avoid the double
„aus“); user rule (b).
Given: the page "Quellen" is open in German.
Then: below the last row of Q5 it shows the sentence „Die Nährwerte von
Lebensmitteln ohne Marke kommen aus dem Bundeslebensmittelschlüssel, die
Portionsgrößen aus einer norwegischen und einer niederländischen Tabelle.“

### Q13 – The notice of our change
Source: Brief 2026-12-23 (CC BY 4.0 asks to say what we changed);
proposal 2026-12-23, user may object (wording: names who corrected and
when, instead of „nach der amtlichen Korrektur“, so the user knows whose
correction it is).
Given: the page "Quellen" is open in German.
Then: below the sentence of Q12 it shows „Bei einigen Lebensmitteln haben
wir die Kalorien nach der Korrektur des Max Rubner-Instituts vom August
2026 neu berechnet.“
Note: plain text without a link, like Q4.

### Q14 – Four rows with the three tables and their licence
Source: Brief 2026-12-23; proposal 2026-12-23, user may object (row
titles; second line of row 2 is the exact credit instead of „Mattilsynet,
Norwegen“, so that every credit shows word for word).
Given: the page "Quellen" is open in German.
Then: below the notice of Q13 it shows four rows in this order, in the look
of the rows of Q5. The second line of rows 1 to 3 is the exact credit of
the brief, word for word and in full.

| Row | Title                                    | Second line                                                                                                              |
| --- | ---------------------------------------- | ------------------------------------------------------------------------------------------------------------------------ |
| 1   | „Deutsche Nährwerttabelle“               | „Max Rubner-Institut (2025): Bundeslebensmittelschlüssel (BLS), Version 4.0 — Deutsche Nährstoffdatenbank. Karlsruhe. DOI: 10.25826/Data20251217-134202-0“ |
| 2   | „Norwegische Portionsgrößen“             | „Matvaretabellen, Mattilsynet, www.matvaretabellen.no“                                                                   |
| 3   | „Niederländische Portionsgrößen“         | „Voedingseenheden en matenbestand, Portie-online versie 2026/2.1, Rijksinstituut voor Volksgezondheid en Milieu“         |
| 4   | „Lizenz der drei Tabellen“               | „Creative Commons Attribution 4.0 International (CC BY 4.0)“                                                             |

Must not: a credit shortened, cut with „…“ or translated; the licence shown
only as „CC BY 4.0“ without its full name.

### Q15 – Each table row opens its address in the browser
Source: Brief 2026-12-23 (addresses); proposal 2026-12-22, user may object
(opened outside the app, as Q6).
When: I tap a row of Q14.
Then: the phone opens exactly this address in its browser, outside the
app. The addresses are the same in German and English.

| Row                                   | Address                                              |
| ------------------------------------- | ---------------------------------------------------- |
| Deutsche Nährwerttabelle              | https://www.blsdb.de                                 |
| Norwegische Portionsgrößen            | https://www.matvaretabellen.no                       |
| Niederländische Portionsgrößen        | https://portie-online.rivm.nl                        |
| Lizenz der drei Tabellen              | https://creativecommons.org/licenses/by/4.0/deed.en  |

Phone only: that the browser really opens and shows the page.

## Ohne Netz und Fehler

### Q7 – The page reads in full without a connection
Source: proposal 2026-12-22, user may object; Brief 2026-12-23 (credits
readable without a connection).
Given: the phone has no connection.
When: I open "Quellen".
Then: every text of Q3, Q4, Q5, Q12, Q13 and Q14, the credits included,
shows at once and in full, with no loading sign and no error. A tap on a
row still hands its address of Q6 or Q15 to the browser; what the browser
then shows without a connection is the browser's own matter.

### Q8 – A link that cannot be opened
Source: proposal 2026-12-22, user may object (wording follows „Der Store
konnte nicht geöffnet werden.“).
Given: the phone cannot open the address of a row (for example no app on
the phone opens web links).
When: I tap that row.
Then: an error message shows „Der Link konnte nicht geöffnet werden.“ and
I stay on the page "Quellen".
Must not: the page closes, or nothing happens without a message.

## Sprachen

### Q9 – The page in English
Source: Brief; UI rules (every text in both languages); ODbL 4.3 (notice);
proposal 2026-12-22, user may object (other English texts); Brief
2026-12-23 (credits and table names stay); proposal 2026-12-23, user may
object (English of Q12, Q13 and Q14 row 4).
Given: the phone's language is English.
Then: the texts read:

| Where           | German                                                                                                  | English                                                                                                  |
| --------------- | ------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------- |
| row, page title | „Quellen“                                                                                               | "Sources"                                                                                                |
| Q1 second line  | „Woher unsere Produktdaten kommen“                                                                      | "Where our product data comes from"                                                                      |
| Q3              | „Viele Produktdaten und Produktfotos kommen von Open Food Facts, einer freien Datenbank, an der alle mitschreiben können.“ | "Many product details and product photos come from Open Food Facts, a free database that anyone can contribute to." |
| Q4              | „Enthält Informationen aus Open Food Facts, verfügbar unter der Open Database License (ODbL).“          | "Contains information from Open Food Facts, which is made available here under the Open Database License (ODbL)." |
| Q5 row 1        | „Open Food Facts“                                                                                       | "Open Food Facts"                                                                                        |
| Q5 row 2        | „Lizenz der Datenbank“                                                                                  | "Database license"                                                                                       |
| Q5 row 3        | „Lizenz der Inhalte“                                                                                    | "Contents license"                                                                                       |
| Q5 row 4        | „Lizenz der Fotos“                                                                                      | "Photo license"                                                                                          |
| Q12             | „Die Nährwerte von Lebensmitteln ohne Marke kommen aus dem Bundeslebensmittelschlüssel, die Portionsgrößen aus einer norwegischen und einer niederländischen Tabelle.“ | "The nutrition values of foods without a brand come from the Bundeslebensmittelschlüssel, the portion sizes from a Norwegian and a Dutch table." |
| Q13             | „Bei einigen Lebensmitteln haben wir die Kalorien nach der Korrektur des Max Rubner-Instituts vom August 2026 neu berechnet.“ | "For some foods we recalculated the calories following the correction by the Max Rubner-Institut of August 2026." |
| Q14 row 1 title | „Deutsche Nährwerttabelle“                                                                              | "German nutrition table"                                                                                 |
| Q14 row 2 title | „Norwegische Portionsgrößen“                                                                            | "Norwegian portion sizes"                                                                                |
| Q14 row 3 title | „Niederländische Portionsgrößen“                                                                        | "Dutch portion sizes"                                                                                    |
| Q14 row 4 title | „Lizenz der drei Tabellen“                                                                              | "License of the three tables"                                                                            |
| Q8              | „Der Link konnte nicht geöffnet werden.“                                                                | "The link could not be opened."                                                                          |
| Q11             | „Öffnet im Browser“                                                                                     | "Opens in the browser"                                                                                   |

The licence names of Q5 and Q14, every credit of Q14 and the addresses of
Q6 and Q15 are the same in both languages.

## Aussehen und Bedienung

### Q10 (Look) – Large text, light and dark
Source: UI rules; text sizes; user 2026-12-17; Brief 2026-12-23 (wrap
instead of cutting).
Given: the page "Quellen" in light and in dark mode, at text size 1.0, 1.3
and 2.0.
Then: every text of Q3, Q4, Q5, Q12, Q13 and Q14, the long credits
included, shows in full: it wraps at word boundaries, has no „…“, and the page scrolls when it is longer than the
screen. Nothing overflows.
Not covered: a single word longer than the line may still break inside the
word (as in `lib/features/inventory/CRITERIA.md` K58).

### Q11 (Look) – Rows are easy to hit, no icon without a label
Source: UI rules; brief; review 2026-12-22, proposal, user may object
(the hint that the link leaves the app).
Then: each row of Q5 and Q14 is at least 48 × 48 logical pixels to tap. No
control on the page is an icon without a label. For each of the eight rows
a screen reader hears, in addition to the row's own text, „Öffnet im Browser“
(English "Opens in the browser", see Q9).
Phone only: how TalkBack really reads the page.

### Q16 (Look) – The table rows say in plain words what each table is
Source: phone test 2026-12-23; proposal 2026-12-23, user may object.
Given: the page "Quellen" is open.
Then: the titles of rows 1 to 3 of Q14 say in plain words, in the phone's
language, what each table is (words as in Q9 and Q14). The credit line below
each title keeps the table's proper name and version word for word.
Must not: a title of these rows that is only the table's proper name.

## Icons für Artikel ohne Bild (#967)

What the app does while this row is off: `lib/core/widgets/CRITERIA.md`
G19 to G23. "The server" and "icon request" as defined there.

### Q17 – A switch "Icons für Artikel ohne Bild" at the end of "Darstellung", on by default
Source: user 2026-12-28; proposal 2026-12-28, user may object (place,
texts, default); user 2026-12-17 (texts wrap); inventory K50 (the look and
behavior of the switch row of the rest question).
Changed 2026-12-29 (source: E1; the new place is a proposal 2026-12-29, user
may object): the group "Personalisierung" is gone, so the row moves to the
end of "Darstellung".
Given: I open Einstellungen, German.
Then: the row "Icons für Artikel ohne Bild" is the last row of the group
"Darstellung", with the second
line „Dafür geht der Name des Artikels an unseren Server und an einen
KI-Dienst“ and a switch on the right.
| Start                                                         | The switch shows | I tap                     | Then                                                       |
| ------------------------------------------------------------- | ---------------- | ------------------------- | ---------------------------------------------------------- |
| a new account, never touched                                  | on               | –                         | icon requests go out as in G3 and G4                       |
| I update from a version without the row                       | on               | –                         | icon requests go out as before; no question, no hint, no message |
| on                                                            | on               | the switch                | the switch shows off at once; no name goes out (G19, G20)  |
| on                                                            | on               | the row's text            | the same as a tap on the switch                            |
| off                                                           | off              | the switch                | on at once; the open names are asked (G21)                 |
And: a change works at once, without a save button and without a message.
And: the row is always there, also with an empty Vorrat and list.
Must not: the app's name or the name of any provider in the row; a
question about the switch at the start or after an update.
Not covered: the product search and the lookup of plain foods; they work
the same with the row off.

### Q18 – The choice follows my account, not the phone and not the household
Source: user 2026-12-28 ("jeder für sich"); proposal 2026-12-28, user may
object (like "Nach Resten fragen", inventory K49).
| Situation                                                                  | The row shows on that phone |
| -------------------------------------------------------------------------- | ---------------------------- |
| I turned it off; the app is closed and opened again                        | off                          |
| I turned it off; I sign in on my second phone                              | off, once that phone has read my choice; no name goes out before that (G22) |
| I turned it off; Anna of my household opens her Einstellungen               | her own choice; on if she never touched it |
| I turned it off; I sign out and account B signs in on the same phone       | B's choice; on if B never touched it |
Phone only: the second phone and the second account.

### Q19 – A choice that cannot be saved
Source: proposal 2026-12-28, user may object (as the row "Rest-Frage nach
dem Essen" behaves today).
| Situation when I tap the switch                         | Then                                                                                       |
| ------------------------------------------------------- | ------------------------------------------------------------------------------------------ |
| the phone is offline                                    | the switch shows the new position at once and it counts on this phone (G20); my other phones get it once this phone is online again; no message |
| the account refuses the save later                      | the row shows again what my account holds, without a message, and the app acts on that     |
Must not: an error message, a dialog or a wait in the row.

### Q20 – The row in English
Source: proposal 2026-12-28, user may object.
Given: the phone's language is English.
| Where       | German                                                                     | English                                                    |
| ----------- | -------------------------------------------------------------------------- | ---------------------------------------------------------- |
| title       | „Icons für Artikel ohne Bild“                                              | "Icons for items without a picture"                        |
| second line | „Dafür geht der Name des Artikels an unseren Server und an einen KI-Dienst“ | "The item's name goes to our server and an AI service for this" |

### Q21 (Look) – The row shows in full at large text
Source: user 2026-12-17 ("ganz zeigen"); UI rules; text sizes.
Given: Einstellungen in light and in dark mode, at text size 1.0, 1.3 and
2.0, German and English.
Then: title and second line of Q17 show in full: they wrap at word
boundaries, with no „…“; the switch stays whole beside them; nothing
overflows. The row is at least 48 × 48 logical pixels to tap, and a screen
reader reads the title, the second line and whether the switch is on or
off.
Phone only: how TalkBack really reads the row.

## Datenschutz

### Q22 – The row "Datenschutz" opens our privacy text in the browser
Source: user 2026-12-29 ("ja nimm das so", to the question whether the row
"Datenschutz" shall open the text on yamt.de); proposal 2026-12-29, user may
object (second line, address per language, opened outside the app as Q6).
Changed 2026-12-29 (source: E1): the row is the first one of the group.
Given: I open Einstellungen.
Then: the group "App" shows the row "Datenschutz" on top.
When: I tap it.
Then: the phone opens exactly this address in its browser, outside the app.
| Language of the app | Title           | Second line                              | Address                             |
| ------------------- | --------------- | ---------------------------------------- | ----------------------------------- |
| German              | „Datenschutz“   | „Welche Daten wir speichern und wofür“   | https://yamt.de/datenschutz-app/    |
| English             | "Privacy"       | "Which data we store and what for"       | https://yamt.de/datenschutz-app/en/ |
Must not: the message „Noch nicht implementiert“, which the row showed
before.
Phone only: that the browser really opens and shows the text.

### Q23 – The privacy text cannot be opened
Source: proposal 2026-12-29, user may object (as Q8).
Given: the phone cannot open the address (for example no app on the phone
opens web links).
When: I tap the row "Datenschutz".
Then: an error message shows „Der Link konnte nicht geöffnet werden.“ /
"The link could not be opened." and I stay in Einstellungen.

### Q24 (Look) – The row says that it leaves the app
Source: proposal 2026-12-29, user may object (as Q11); user 2026-12-17
("ganz zeigen").
Given: Einstellungen in light and in dark mode, at text size 1.0 and 2.0,
German and English.
Then: the row ends with the browser symbol of the page "Quellen" instead of
the arrow; a screen reader reads it as „Öffnet im Browser“ / "Opens in the
browser". Title and second line show in full, with no „…“; nothing
overflows; the row is at least 48 × 48 logical pixels to tap.

## Farbvorschau (#1043)

### V1 (Look) – The budget card of the preview lists protein, carbs, fat
Source: the preview shows the diary's budget card (diary K74); User
2026-12-27, "bei tagebuch sollen die makros mir eiweiß, kh und fett sein reihenfolge. aber nur oben im tageswidget. sonst über all in der app die reihenfolge fett, kh, eiweiß behalten."
That the preview takes the card's order: proposal 2026-12-27, user may
object.
Given: the page of the own colours, German.
Then: the preview's budget card lists from the top "Eiweiß", "Kohlenh.",
"Fett".

## Nährwert-Ziele (#1064)

The sheet "Nährwert-Ziele" that opens from the row of the same name in
Einstellungen: the switch "Sportlich aktiv", one slider each for fat and
protein in g/kg, the card "Vorschau Tagesziel" with kcal, grams and
percents, and the buttons "Speichern" and "Auf Empfehlung zurücksetzen".

Numbering: the criteria of this block use the prefix **N** (free in every
`CRITERIA.md` of the app on 2026-12-28; Z is taken in
`lib/features/cookbook_new/CRITERIA.md`).

Sources and their short names:

- **Handytest 2026-12-25**: issue #1064, comment "Funde aus dem Handytest
  „Tagesbudget aus einer Hand“ (25.12.2026)", page „Nährwert-Verteilung“.
- **Order 2026-12-28**: the orchestrator's order of 2026-12-28 to fix these
  findings before release 3.12.0, with its required behavior.
- **Proposal 2026-12-28**: a detail the order marks as the session's
  decision, or a small choice of the criteria agent; the user may object to
  each.
- **Fund #1043**: issue #1064, comment "Fund bei #1043 (nicht gebaut):
  Profil, Farben, Nährwert-Ziele und Wochen-Check-in zeigen noch Eiweiß,
  Kohlenhydrate, Fett statt der festen Reihenfolge Fett, Kohlenhydrate,
  Eiweiß."
- **User 2026-12-27**: „sonst über all in der app die reihenfolge fett, kh,
  eiweiß behalten“ (quoted in full under V1).
- **User rule (b)** and **(c)**: as at the top of this file ("wir", minimal
  UI).

Words used here:

- **Automatic**: a value the user has not set in this sheet. The switch
  then follows the training days of the profile; protein and fat follow our
  recommendation.
- **Training days of the profile**: the weekly training schedule chosen in
  the Einführung or the Kalorienrechner. The training days of a single
  7-day run, as the profile page changes them, are not meant (proposal
  2026-12-28, user may object).
- **Set**: a value the user chose in this sheet and saved: the switch
  tapped, a slider moved.
- **Base goal of today**: the diary's kcal goal for today without the
  carryover and without the training-day or normal-day adjustment. In the
  diary's "Tagesbudget-Details" it is the row „Basisziel (Wochenschnitt)“
  when that row shows, otherwise the row „Basis-Tagesziel“ (proposal
  2026-12-28, user may object: the naming by rows).
- **Counting weight**: the weight the sheet counts protein and fat with (the
  adjusted weight of the note under the sliders when that note shows).
  Examples below use a profile of 80 kg at 180 cm, where no adjusted weight
  shows, so the counting weight is 80 kg.

Not covered: the word „g/kg“ as such („Multiplikator“ is gone, see E9), the
„Mehr“/„Weniger“ notice and the note cut at „Fettgewe…“ (other findings of
the same comment); what a tap on the switch does to slider values set in
the same opening; what the preview shows before the daily value has
loaded.

### N1 – An untouched "Sportlich aktiv" stays automatic after Speichern
Source: Handytest 2026-12-25 („Speichern legt Sportlich aktiv fest, auch
wenn man es nicht berührt“); Order 2026-12-28; proposal 2026-12-28, user
may object (a switch tapped twice back to its first state counts as set).

| Before opening the sheet                     | In the sheet                              | Then, later in the Kalorienrechner                                      |
| -------------------------------------------- | ----------------------------------------- | ----------------------------------------------------------------------- |
| automatic, training days Mo, Mi (on)         | switch not touched, protein slider moved; "Speichern" | training days all removed: switch shows off                 |
| automatic, no training days (off)            | switch not touched, nothing else changed; "Speichern" | training days Mo, Mi, Fr added: switch shows on, protein follows the recommendation for sport |
| set to on, no training days                  | switch not touched; "Speichern"           | training days added, then all removed again: switch stays on            |
| set to off, training days Mo, Mi             | switch not touched; "Speichern"           | training day Fr added (Mo, Mi, Fr): switch stays off                    |
| automatic, training days Mo, Mi (on)         | switch tapped to off; "Speichern"         | training day Fr added (Mo, Mi, Fr): switch stays off                    |
| automatic, training days Mo, Mi (on)         | switch tapped to off, then on again; "Speichern" | training days all removed: switch stays on                       |
| automatic, training days Mo, Mi (on)         | switch tapped to off; sheet closed without "Speichern" | nothing changed: switch shows on when I open the sheet again; after all training days are removed it shows off |

"Follows" means: when I open the sheet again, the switch shows the state
the training days give, and the preview and the diary count with it.
Must not: "Speichern" turns an automatic switch into a set one; a set
choice (on or off) is ever reset to automatic without my doing, also one
that was stored by the old fault (we cannot tell whether it was wanted).

### N2 – The automatic switch follows every way training days change
Source: Order 2026-12-28 ("follows the training days of the profile");
proposal 2026-12-28, user may object (a single day marked in the diary is
no profile training day).
Given: "Sportlich aktiv" is automatic and the profile has no training days.

| Where the training days change                                 | Switch when I open the sheet next |
| -------------------------------------------------------------- | --------------------------------- |
| Einführung (first start): I pick Di and Do                     | on                                |
| Kalorienrechner: I pick Mo and save                            | on                                |
| Profile: I add Sa to the training days of this run             | off (unchanged, one run only)     |
| Profile, with Mo, Mi in the weekly schedule: I remove this run's training days | on (unchanged, the schedule counts) |
| Diary: I mark today alone as „Trainingstag“                    | off (unchanged)                   |
| No profile at all (no Kalorienrechner run yet)                 | off                               |

Given: "Sportlich aktiv" is automatic and the profile has the training days
Mo and Mi (switch on).

| Flow that saves a new goal and carries the training days over                | Switch when I open the sheet next |
| ----------------------------------------------------------------------------- | --------------------------------- |
| Wochen-Check-in: I accept the new goal                                        | on (unchanged)                    |
| „Berechneter Verbrauch: Ziel neu berechnen“: I save the new goal              | on (unchanged)                    |
| Kalorienrechner: I save again without changing the training days              | on (unchanged)                    |

### N3 – Untouched protein and fat stay automatic; the reset button makes all automatic
Source: Order 2026-12-28; proposal 2026-12-28, user may object (a slider
moved and put back onto the recommended value counts as set; the button
"Auf Empfehlung zurücksetzen" makes both and the switch automatic again,
so that nothing unwanted stays set, also not what the old fault stored).

| Before opening        | In the sheet                                                     | After "Speichern"                                                                  |
| --------------------- | ---------------------------------------------------------------- | ---------------------------------------------------------------------------------- |
| both automatic        | nothing touched; the preview shows fat lowered (N10)             | both automatic: when the base goal later rises so far that no adjustment is needed, I open the sheet and fat stands at the recommendation; when the automatic switch later turns on (N1), protein moves to the recommendation for sport |
| both automatic        | only the switch tapped                                           | protein and fat automatic, the switch set                                          |
| fat automatic         | protein moved to 2,4 g/kg                                        | protein set to 2,4 g/kg, fat automatic                                             |
| protein set 2,2 g/kg  | nothing touched                                                  | protein stays set to 2,2 g/kg                                                      |
| fat set 1,0 g/kg      | nothing touched; the preview shows fat adjusted (N10)            | fat stays set to 1,0 g/kg, not the adjusted value                                  |
| both automatic        | fat moved away and back onto the value the thumb showed          | fat set to that value                                                              |
| protein and fat set   | "Auf Empfehlung zurücksetzen", then "Speichern"                  | protein and fat automatic                                                          |
| switch set to on, no training days    | "Auf Empfehlung zurücksetzen", then "Speichern" | the switch shows off right after the tap on the button; it is automatic: when training days are added later, it shows on |
| switch set to off, training days Mo, Mi | "Auf Empfehlung zurücksetzen", then "Speichern" | the switch shows on right after the tap on the button; it is automatic: when all training days are removed later, it shows off |
| switch set to on, no training days    | "Auf Empfehlung zurücksetzen", closed without "Speichern" | the switch stays set to on |

Must not: "Speichern" stores the value that the app itself lowered or
raised as if I had set it.

### N4 – The preview counts with the base goal of today
Source: Handytest 2026-12-25 (preview 2.094 kcal and 157 g, diary 2.480
kcal base and 186 g); Order 2026-12-28; proposal 2026-12-28, user may
object (goal that starts later; no goal; pause day).
Given: German; the base goal of today as the diary's "Tagesbudget-Details"
show it.
Then: „Vorschau Tagesziel“ shows this kcal value:

| Today                                                                                                   | Diary rows today                                                                   | Preview kcal |
| ------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- | ------------ |
| stored goal 2.094; the daily calculated Verbrauch has moved the diary's goal since                      | „Basis-Tagesziel“ 2.480                                                            | 2.480 kcal   |
| a check-in today accepted a new goal                                                                    | „Basis-Tagesziel“ 2.300                                                            | 2.300 kcal   |
| I saved a new goal in the Kalorienrechner today                                                         | „Basis-Tagesziel“ 1.950                                                            | 1.950 kcal   |
| training day; three training days a week                                                                | „Basisziel (Wochenschnitt)“ 2.480, „Trainingstag-Anpassung“ +200, „Basis-Tagesziel“ 2.680 | 2.480 kcal   |
| normal day in the same week                                                                             | „Basisziel (Wochenschnitt)“ 2.480, „Normaler-Tag-Anpassung“ −150, „Basis-Tagesziel“ 2.330 | 2.480 kcal   |
| mode „Ausgleichen“, carryover −125                                                                     | „Basis-Tagesziel“ 2.480, „Ausgleich aus Vortagen“ −125                              | 2.480 kcal   |
| pause day                                                                                               | (the goal that counts today has the base goal 2.480)                               | 2.480 kcal   |
| a new goal of 2.100 takes effect today and counts from a „Zielstart“ in 3 days (practice days, diary K49) | the budget card counts against 2.100                                             | 2.100 kcal   |
| no goal gives the diary a goal today; a goal with the base goal 2.100 takes effect later                | —                                                                                  | 2.100 kcal   |
| no goal at all                                                                                          | „counts against 2.500“                                                             | 2.500 kcal   |

Must not: the preview counts with the stored goal while the diary counts
with another; with the carryover; with the training-day or normal-day
adjustment.

### N5 – The preview follows when the daily value finishes loading
Source: Order 2026-12-28.
Given: I open the sheet before the daily calculated Verbrauch of today has
loaded.
When: it finishes loading while the sheet is open, and it gives the base
goal 2.480.
Then: the preview shows 2.480 kcal, and its grams and percents follow
(N6), without closing and opening the sheet.

### N6 – The preview's grams are the diary's rule for the base goal
Source: Handytest 2026-12-25; Order 2026-12-28.
Given: the base goal of today (N4) and the switch and sliders as the sheet
shows them, also before "Speichern".
Then: fat, carbs and protein in the preview are the targets the diary's own
rule gives for that kcal value and these settings, with the same rounding
to whole grams.
When: I save and look at the diary on a day without adjustment and without
carryover (mode „Aus“ or „Nur anzeigen“, no training days).
Then: the diary's macro targets of today are the preview's grams.
Note: on a training day, a normal day of a training week or with a
carryover, the diary's targets follow the day's goal (diary K8, K12) and so
differ from the preview by design; the preview shows the base.

### N7 – The warning shows only when the rule cannot make it fit
Source: Handytest 2026-12-25; Order 2026-12-28 (same rule as the diary;
the warning only when protein plus fat still exceed the goal after it).
Given: counting weight 80 kg; protein and fat set so high that protein plus
fat, as set, hold more kcal than the base goal (for example base goal
1.500, protein 2,5 g/kg = 200 g = 800 kcal, fat 1,0 g/kg = 80 g = 720 kcal).
Then: fat, carbs and protein in the preview are what the diary shows for
this goal and these settings (N6).
And: the warning „Eiweiß und Fett übersteigen das Tages-Kalorienziel“
shows exactly when protein and fat in the preview, after the rule, still
hold more kcal than the base goal; otherwise it does not show.
And: with base goal 2.000, protein 2,5 g/kg and fat 0,8 g/kg (800 + 576
kcal) no warning shows.
Must not: the preview keeps the set fat and shows 0 g carbs where the diary
lowers fat.

### N8 – The g/kg beside the grams matches the grams shown
Source: Handytest 2026-12-25 (fat 61 g beside 0,8); Order 2026-12-28 (a);
proposal 2026-12-28, user may object (grams ÷ counting weight, one
decimal).
Then: beside fat and beside protein, the g/kg text is the grams shown
divided by the counting weight, rounded to one decimal.

| Counting weight | Grams shown | g/kg text   |
| --------------- | ----------- | ----------- |
| 80 kg           | 64 g fat    | „0,8 g/kg“  |
| 80 kg           | 56 g fat    | „0,7 g/kg“  |
| 80 kg           | 111 g fat   | „1,4 g/kg“  |
| 80 kg           | 168 g protein | „2,1 g/kg“ |

### N9 – The fat thumb: moves along while automatic, stays when set
Source: Handytest 2026-12-25 („Eiweiß hochschieben senkt Fett von 70 auf
61 g, der Fett-Regler bleibt aber bei 0,8 stehen“); Order 2026-12-28 (b),
(c); proposal 2026-12-28, user may object (a result beyond the slider's
range puts the thumb at the slider's end).
Given: counting weight 80 kg; protein set 2,5 g/kg (200 g); the base goals
and results of N10.

| Fat                                | Base goal                    | Thumb         | Text beside the grams                            |
| ---------------------------------- | ---------------------------- | ------------- | ------------------------------------------------ |
| automatic, recommendation 0,8 g/kg | 1.700 (fat lowered to 56 g)  | moves to 0,7  | „56 g“, „0,7 g/kg“                               |
| automatic, recommendation 0,8 g/kg | 3.000 (fat raised to 111 g)  | moves to 1,4  | „111 g“, „1,4 g/kg“                              |
| automatic                          | the result lies beyond the slider's largest value | at the slider's end | the real grams and g/kg     |
| set 0,8 g/kg                       | 1.700 (fat lowered to 56 g)  | stays at 0,8  | „56 g“, „0,7 g/kg“, and the line of N10 explains |
| set 0,8 g/kg                       | 3.000 (fat raised to 111 g)  | stays at 0,8  | „111 g“, „1,4 g/kg“, and the line of N10 explains |

When: I drag the fat thumb and the result is adjusted while I drag.
Then: the thumb stays under my finger.

Must not: the thumb of a set fat value snaps to the adjusted value; the
thumb of an automatic fat value stays at the recommendation while the
grams change.

### N10 – One line says when and why we adjusted fat
Source: Order 2026-12-28 (d) (fat lowered so that enough carbs are left,
100 g floor; fat raised because carbs take at most 40 %); user rule (b);
user rule (c); proposal 2026-12-28, user may object (wording).
Given: German; counting weight 80 kg; protein set 2,5 g/kg (200 g) and
fat set 0,8 g/kg (64 g).

| Base goal | Fat / carbs / protein in the preview                                  | Line at the fat card                                              |
| --------- | --------------------------------------------------------------------- | ----------------------------------------------------------------- |
| 1.700     | 56 g / 100 g / 200 g (fat lowered just so far that 100 g carbs are left) | „Wir senken Fett, damit genug Kohlenhydrate bleiben.“          |
| 3.000     | 111 g / 300 g / 200 g (carbs at 40 % of 3.000 kcal, the rest to fat)  | „Wir erhöhen Fett, weil Kohlenhydrate höchstens 40 % ausmachen.“  |
| 2.000     | 64 g / 156 g / 200 g (not adjusted)                                   | no line                                                           |

The same holds for automatic fat: the line shows whenever the fat shown
differs from the recommendation because we adjusted it. The "lower" line
also shows when even the lowered fat leaves fewer than 100 g carbs (N7).
English: "We lower fat so that enough carbs remain." and "We raise fat
because carbs make up at most 40%."
Must not: the app's name in the line; more than one line; the line when fat
is not adjusted.

### N11 – The three percents add up to 100
Source: Handytest 2026-12-25 („Die Prozente ergeben 99“); Order 2026-12-28
(e); proposal 2026-12-28, user may object (the share is that of the kcal of
the three gram values shown, fat 9 kcal per gram, carbs and protein 4; a
leftover point goes to the largest remainder, on a tie in the order fat,
carbs, protein).
Then: for every base goal above 0, fat, carbs and protein percent add up to
exactly 100, and each differs from its exact share by less than 1 point.

| Fat   | Carbs | Protein | Exact shares (fat / carbs / protein) | Percents shown   |
| ----- | ----- | ------- | ------------------------------------ | ---------------- |
| 70 g  | 209 g | 157 g   | 30,09 / 39,92 / 29,99                | 30 / 40 / 30     |
| 63 g  | 214 g | 160 g   | 27,48 / 41,49 / 31,02                | 27 / 42 / 31     |
| 55 g  | 180 g | 140 g   | 27,89 / 40,56 / 31,55                | 28 / 41 / 31     |
| 40 g  | 90 g  | 90 g    | 33,33 / 33,33 / 33,33                | 34 / 33 / 33     |
| 80 g  | 0 g   | 150 g   | 54,55 / 0 / 45,45                    | 55 / 0 / 45      |

Must not: a sum of 99 or 101 (rows 2 and 3 give that when each share is
rounded alone).

### N12 – Speichern closes the sheet and says „Gespeichert.“
Source: Handytest 2026-12-25 („Nach Speichern kommt keine Bestätigung“);
Order 2026-12-28; proposal 2026-12-28, user may object (wording as the
export's „Gespeichert.“).
When: I tap "Speichern" and saving works.
Then: the sheet closes, and the short message „Gespeichert.“ (English
"Saved.") shows above the settings page, visible and not covered by
anything.

### N13 – A failed save keeps the sheet open with an error in it
Source: Order 2026-12-28; proposal 2026-12-28, user may object (wording
after „Kalorienziel konnte nicht gespeichert werden.“).
Given: saving fails: an error occurs, or the phone reports that the value
was not stored.
When: I tap "Speichern".
Then: the sheet stays open with the switch and sliders as I left them, and
inside the sheet the error „Nährwert-Ziele konnten nicht gespeichert
werden.“ (English "Could not save macro goals.") shows. A second tap
on "Speichern" tries again.
Must not: the sheet closes; „Gespeichert.“ shows; the error shows only in a
message behind the sheet.

Given (closed meanwhile): I closed the sheet while saving still runs, and
saving then fails.
Then: the error „Nährwert-Ziele konnten nicht gespeichert werden.“
(English "Could not save macro goals.") shows as a short message above
the settings page, visible and not covered by anything. Source: proposal
2026-12-28, user may object.

### N14 (Look) – Fat first, then carbs, then protein
Source: Fund #1043; User 2026-12-27; Handytest 2026-12-28 (the line below
the title).
Given: the sheet is open.
Then: the fat slider stands above the protein slider, and „Vorschau
Tagesziel“ and the line below the title name fat, carbs, protein in this
order.

### N15 (Look) – Numbers in the phone's language, with a space before the unit
Source: Handytest 2026-12-25 („2.1“ mit Punkt, „2094“ ohne Tausenderpunkt,
„157g“ ohne Leerzeichen); Order 2026-12-28; proposal 2026-12-28, user may
object (English percent without a space, as the sheet's own line
"up to {percent}%").
Then: every number of the sheet reads like this:

| Value          | German        | English       |
| -------------- | ------------- | ------------- |
| kcal           | „2.480 kcal“  | "2,480 kcal"  |
| grams          | „157 g“       | "157 g"       |
| g/kg           | „2,1 g/kg“    | "2.1 g/kg"    |
| percent        | „49 %“        | "49%"         |

### N16 (Look) – Large text: nothing in the sheet overflows or is cut
Source: UI rules (large text); review 2026-12-28, proposal, user may object.
Given: the sheet is open on a 360 wide screen, in German and in English, at
text size 1.0, 1.3 and 2.0.
Then: nothing in the sheet overflows or is cut, in the headers of the fat
card, the protein card and the preview card; labels wrap instead.

## Ordnung der Seite Einstellungen (#1064)

Sources of this block:

- **Mock 5A**: variant A "Gleiche Seite, aufgeräumt" of board 5 on
  https://claude.ai/artifact/4jZKvgbYAVyxfrteCaGf93, chosen by the user on
  2026-12-29: „bau auf jeden fall 5a schon mal“. The five corrections above
  the variants of that board belong to it.
- **Proposal 2026-12-29**: a small choice of the session where the mock shows
  nothing; the user may object to each.

- **Boards 2, 6 and 7** of the same page, chosen by the user on 2026-12-30:
  „1a 2a 3a 4a 6b 7a 8a“ (#1021, #1064): the plain words, „Eigenes“ and the
  check mark in the switch (core theme B10). Before, these rows kept the
  older words.

### E1 – The groups and their rows
Source: mock 5A; proposal 2026-12-29 (place of the icon row, which the mock
lacks); board 2, variant A (words, 2026-12-30).
Given: I open Einstellungen, German, with Health Connect available and the
reminder on.
Then: the page shows these groups in this order, each with these rows:
| Group (heading)          | Rows from the top |
| ------------------------ | ----------------- |
| (no heading)             | my account, Haushalt |
| Gesundheit und Ziele     | Health Connect, Schritte im Tagebuch, Wochenbudget, Ziel gilt ab, Ziel neu berechnen, Nährwert-Ziele |
| Darstellung              | Sprache, Design, Akzentfarbe, Mehr auf dem Startbildschirm, Icons für Artikel ohne Bild |
| Fragen und Erinnerungen  | Nach Resten fragen, An fehlende Zutaten erinnern with its Uhrzeit |
| App                      | Datenschutz, Daten exportieren, Schütteln für Feedback, Quellen, Über die App |
Must not: a heading „Haushalt“ or „Personalisierung“.
English (proposal 2026-12-29): "Questions and reminders".

### E2 – The account shows the mail address once
Source: mock 5A, correction 1; the guest row is as before.
| My account                             | First line        | Second line        |
| -------------------------------------- | ----------------- | ------------------ |
| name „Alex Muster“, alex@example.com   | „Alex Muster“     | „alex@example.com“ |
| no name, alex@example.com              | „alex@example.com“ | none              |
| guest                                  | „Gastkonto“       | „Gastmodus“        |

### E3 – Health Connect says that it is connected
Source: mock 5A, correction 3; proposal 2026-12-29 (Apple Health, English).
Given: Health Connect is connected.
Then: the row shows a heart, „Verbunden“ with a check mark, and the second
line „Wir lesen und speichern dort dein Gewicht.“ Apple Health shows the same.
When: I tap the row.
Then: the question whether to disconnect opens, as before.
The steps (user 2026-12-29, phone test: "Ja, auch Schritte"; wording and the
bond to the switch: proposal 2026-12-29), Health Connect and Apple Health:
| „Schritte im Tagebuch“ | Second line of the row | The question ends with |
| ---------------------- | ---------------------- | ---------------------- |
| on  | „Wir lesen dort Gewicht und Schritte und speichern dein Gewicht.“ | „Dabei schaltet sich auch „Schritte im Tagebuch“ aus.“ |
| off | „Wir lesen und speichern dort dein Gewicht.“ | the text of E4, nothing more |

When „Verbunden“ shows:

| State                                     | „Verbunden“ |
| ----------------------------------------- | ----------- |
| connected                                 | yes         |
| not connected                             | no          |
| older entries not allowed yet             | no          |
| Health Connect must be installed first    | no          |
| not available on this phone               | no          |
Must not: a crossed-out link, or a sentence that reads like an order to
remove the access, on the connected row.
English: "Connected", "We read and save your weight there."; with steps "We
read your weight and steps there and save your weight." and "This also turns
off “Steps in the diary”."

### E4 – The Health texts say "wir", not the app's name
Source: mock 5A, correction 4; user rule (b); proposal 2026-12-29 (wording).
| Where                          | German |
| ------------------------------ | ------ |
| not connected, Health Connect  | „Erlaube uns, dein Gewicht in Health Connect zu lesen und zu speichern.“ |
| not connected, Apple Health    | „Erlaube uns, dein Gewicht in Apple Health zu lesen und zu speichern.“ |
| question, Health Connect       | „Wir lesen und speichern dein Gewicht dort nicht mehr, bis du Health Connect erneut verbindest.“ |
| question, Apple Health         | „Wir nutzen deine Daten aus Apple Health nicht mehr, bis du es erneut verbindest. Die Berechtigungen auf deinem iPhone bleiben unverändert.“ |
| disconnected, Health Connect   | „Health-Zugriff getrennt. Starte die App neu, bevor du Health Connect erneut verbindest.“ |
| disconnected, Apple Health     | „Apple Health getrennt. Du kannst es jederzeit in den Einstellungen wieder verbinden.“ |
Must not: the app's name in any of the Health texts of Einstellungen, German
or English.

### E5 – The time belongs to the reminder
Source: mock 5A, correction 5; proposal 2026-12-29 (blocked).
Given: Einstellungen, German; the time is 17:00.
| Reminder „An fehlende Zutaten erinnern“        | „Uhrzeit“ with „17:00“ directly below it |
| ---------------------------------------------- | ---------------------------------------- |
| on                                             | shows, inside the same row block without a line between |
| off                                            | is not there                             |
| on, but notifications are blocked              | shows; the row says „Benachrichtigungen sind aus. Tippen zum Erlauben.“ |
When: I tap the time and pick 18:30.
Then: it shows „18:30“.
When: I turn the reminder off and on again.
Then: the time shows again with the time I picked. Both times the block
closes and opens smoothly, without a jump (UI rule for things that come and
go, review 2026-12-29).
The box with the time ends on the right exactly below the switches (phone
test 2026-12-29: it stuck out a little).

### E6 – Shorter second lines
Source: mock 5A; proposal 2026-12-29 (English).
| Row                  | German                                    | English |
| -------------------- | ----------------------------------------- | ------- |
| Haushalt             | „Mitglieder einladen und gemeinsam nutzen“ | "Invite members and share" |
| Schritte im Tagebuch | „Unter dem Tagesbudget“                   | "Below the daily budget" |
| Ziel neu berechnen   | „Aus ein paar Angaben von dir“            | "From a few details about you" |
| Über die App         | none; the version stays on the right      | none |
| Mehr auf dem Startbildschirm | „Auch Mahlzeiten und Nährwerte zeigen“ | "Show meals and macros too" |
| Nach Resten fragen   | „Ob der Rest einer Packung in den Vorrat kommt“ | "Whether the rest of a package goes into stock" |
The last two: board 2, variant A (2026-12-30).

### E7 (Look) – Large text, light and dark
Source: mock 5A (200 %); user 2026-12-17 ("ganz zeigen"); UI rules.
Given: Einstellungen in light and dark mode at text size 1.0, 1.3 and 2.0, on
a 360 wide phone.
Then: nothing overflows. At 2.0 „Verbunden“ stands below „Health Connect“
instead of beside it. The time is at least 48 × 48 logical pixels to tap.
Also (review of the PR 2026-12-30): on a small phone (375 × 667) at text size
2.0 I can scroll the question „Health-Zugriff trennen?“ to its last sentence,
with steps on, Health Connect and Apple Health.

### E8 (Look) – The fourth design is called „Eigenes“ and no word shrinks
Source: board 6, variant B (2026-12-30); board 4, variant A (words never
shrink, 2026-12-30).
Given: the row „Design“, German, on a 360 wide phone.
| Text size | The segments |
| --------- | ------------ |
| 1.0       | one row: System, Hell, Dunkel, Eigenes |
| 2.0       | two rows: System, Hell; below Dunkel, Eigenes |
Then: all four words have the same size, each on one line.
When: I tap the design that is already chosen.
Then: it stays chosen.
The colour editor is titled „Eigenes“ too. English keeps "Custom".

### E9 – „Nährwert-Ziele“ names what the sliders set
Source: board 2, variant A (2026-12-30); fat like protein: proposal
2026-12-30, user may object.
Then: the sliders read „Fett pro kg Körpergewicht“ and „Eiweiß pro kg
Körpergewicht“, not „Fett-Multiplikator“ and „Eiweiß-Multiplikator“.
Beside them stands first the value per kg, then the grams of the day in
brackets: „1,0 g/kg (79 g)“, not „79 g (1,0 g/kg)“ (Handytest 2026-12-30: it
read like 79 g per kg; proposal 2026-12-30, user may object).
The sheet is titled like its row, „Nährwert-Ziele“ (English "Macro Goals"),
not „Nährwert-Verteilung“ (Handytest 2026-12-30; proposal 2026-12-30, user
may object).

### E10 – The date of the goal is a statement, not an order
Source: board 2, variant A (2026-12-30); dialog and error: proposal
2026-12-30, user may object.
Then: the row and the dialog it opens are titled „Ziel gilt ab“, not
„Zielstart verschieben“. When the date cannot be saved, the error reads „Das
Datum konnte nicht geändert werden.“
