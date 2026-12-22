# Settings – acceptance criteria

Criteria for the page "Quellen" in Einstellungen, which names where our
product data comes from and under which licences. The rest of Settings has
no criteria in this file yet.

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

Numbering: the criteria here use the prefix **Q**. The tests in
`test/features/settings/acceptance/m5_m6_settings_texts_test.dart` cite M5
and M6 of `lib/core/theme/CRITERIA.md`; other tests under
`test/features/settings/` cite K4, K35 and K50 of other features' files.
None of them live in this file.

Not covered: the German food table and the two portion tables (they join
the page later with the main part of #967 as further blocks); a list of
open source packages; the page "Datenschutz"; what the row "Über die App"
does; any notice next to a single product or photo.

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

## Ohne Netz und Fehler

### Q7 – The page reads in full without a connection
Source: proposal 2026-12-22, user may object.
Given: the phone has no connection.
When: I open "Quellen".
Then: every text of Q3, Q4 and Q5 shows at once, with no loading sign and
no error. A tap on a row still hands its address of Q6 to the browser; what
the browser then shows without a connection is the browser's own matter.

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
proposal 2026-12-22, user may object (other English texts).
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
| Q8              | „Der Link konnte nicht geöffnet werden.“                                                                | "The link could not be opened."                                                                          |
| Q11             | „Öffnet im Browser“                                                                                     | "Opens in the browser"                                                                                   |

The licence names of Q5 and the addresses of Q6 are the same in both
languages.

## Aussehen und Bedienung

### Q10 (Look) – Large text, light and dark
Source: UI rules; text sizes; user 2026-12-17.
Given: the page "Quellen" in light and in dark mode, at text size 1.0, 1.3
and 2.0.
Then: every text of Q3, Q4 and Q5 shows in full: it wraps at word
boundaries, has no „…“, and the page scrolls when it is longer than the
screen. Nothing overflows.
Not covered: a single word longer than the line may still break inside the
word (as in `lib/features/inventory/CRITERIA.md` K58).

### Q11 (Look) – Rows are easy to hit, no icon without a label
Source: UI rules; brief; review 2026-12-22, proposal, user may object
(the hint that the link leaves the app).
Then: each row of Q5 is at least 48 × 48 logical pixels to tap. No control
on the page is an icon without a label. For each of the four rows a screen
reader hears, in addition to the row's own text, „Öffnet im Browser“
(English "Opens in the browser", see Q9).
Phone only: how TalkBack really reads the page.
