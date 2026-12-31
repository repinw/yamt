# Diary – Acceptance Criteria

## Kalorien-Übertrag optional + Wochenleiste (#911, with #318 and #922)

Sources used below:

- **Notes** = the user's decisions in the playground notes
  `kalorien-uebertrag-decisions.md`, dated 2026-11-17 unless named
  otherwise below (the KF 3 entries of 2026-11-18); each criterion
  quotes the entry it comes from. "FREIGABE" is the entry "FREIGABE DES MOCKS
  (Version 50)". "KF" are the later entries "Kriterien-Fragen" (KF 1 =
  "Frage 1 (Standard)", KF 2 = "Frage 2 (leerer Tag), Platz, Fasten-Frage",
  KF 3 = "Frage 3 (Knopf ‚abschließen‘)", KF list n = item n of "Liste der
  kleinen Punkte"). "KF 3 KORREKTUR" is the entry "KORREKTUR 2026-11-18"
  under KF 3, dated 2026-11-18; it replaces the first reading of KF 3.
  "KF 3 O4" is the entry "2026-11-18, Frage O4" under KF 3 (user's answer
  "Überall"). "KF 3 Session" is the entry "2026-11-18, von der Session
  entschieden, dem User gesagt, kein Einwand" under KF 3: decided by the
  session and told to the user, who did not object; these are not the
  user's own words.
- **features.md** = `features.md` on master, the Diary part about
  "<Wd> abschließen": how the button behaves today. The user decided to keep
  the button (KF 3 KORREKTUR), so this behaviour is a source where no newer
  decision differs.
- **Mock** = the approved artboard "Vorschlag · Wochenleiste"
  (`Vorschlag.dc.html`, artifact version 50). Its dark strip
  "Mock-Steuerung" is not part of the app. The rejected artboards
  (`Main.dc.html`, `Balken.dc.html`) are no source. Where a KF entry differs
  from the mock (intro overlay), the KF entry wins.
- **Issue** = GitHub issue text (#911, #922, #318, #875).

Words used below:

- **Run**: the fixed block of 7 days that starts on the goal's start day.
  A new goal starts a new run on its start day; the old run ends the day
  before, even if it had fewer than 7 days (notes, entry "2026-11-18,
  Review-Frage zu K28", user: "neues ziel setzt einen neuen 7 tage run
  voraus.").
- **Goal**: the day's own kcal goal (normal day, training day).
- **Budget**: what the budget card counts against on that day: the goal, plus
  the carryover when the mode is "Ausgleichen".
- **Mode**: the one choice "Aus", "Nur anzeigen" or "Ausgleichen".
- **Empty day**: a finished day without entries that is no pause day.

Example values (from the mock) unless a criterion says otherwise: goal 2.200
kcal on every day, weight goal "Abnehmen".

**Group: mode and menu**

### K1 – The week tile's "Einstellungen" opens its menu
Source: notes ("Einstellungen über Halten (#930)", "zeig im mock"); FREIGABE; mock; KF list 11 (menu name); D4, D10, D27.
Changed 2026-12-16 (#1061): holding the week card no longer opens this menu; holding starts edit mode (D4), and the menu opens from the tile menu's "Einstellungen" (D27).
Given: the week card is shown (mode "Nur anzeigen" or "Ausgleichen").
When: I hold the card (long press).
Then: edit mode starts with the week tile selected and its tile menu open (D4, D10); no mode menu opens.
When: I tap "Einstellungen" in the tile menu.
Then: a menu sheet opens with the heading "Wochenbudget" and the choice of the mode.

### K2 – The menu offers exactly three modes
Source: FREIGABE ("Auswahl ‚Aus · Anzeigen · Mit Übertrag‘"); mock (option texts); user 2026-12-30, board 2, variant A ("2a", #1021).
Changed 2026-12-30: plain words. The heading "Wochenzielbalance" is now "Wochenbudget", "Anzeigen" is "Nur anzeigen", "Mit Übertrag" is "Ausgleichen", and the ledger row "Übertrag aus der Woche" is "Ausgleich aus der Woche". Older sources in this file keep the old words.
The same words in the budget details and the profile's note (K36), and English "Weekly budget", "Show only", "Even out", "Evened out over the week": proposal 2026-12-30, user may object.
Given: the menu of the week card is open.
Then: it lists three options, one of them selected:
| Option        | Line below it                                       |
| ------------- | --------------------------------------------------- |
| Aus           | Jeder Tag steht für sich.                           |
| Nur anzeigen  | Zeigt die Woche. Dein Tagesbudget bleibt gleich.    |
| Ausgleichen   | Gleicht die Woche aus, höchstens <limit> kcal pro Tag. (see K35) |
And: the line "Später ändern: in den Einstellungen." is not shown, neither opened from the tile menu (D27) nor from the settings (K4; notes, entry "2026-11-19 Handytest: Einstellungs-Zeile funktioniert", user: "ja, lass weg").
Changed 2026-12-16 (#1061): before, the line stood when the menu was opened by holding the week card; that way is gone (K1, D27).
And: there is no separate switch for "Ausgleichen" and none for "Nur anzeigen"; a
carryover without the week card cannot be chosen.

### K35 – The "Ausgleichen" line names the user's own limit
Source: notes, entry "Kriterien-Fragen · Punkt 13" (13a, 2026-11-17); FREIGABE (20 % / 350 kcal); mock (line text).
The limit is 20 % of the goal, at most 350 kcal.
| Goal  | Line under "Ausgleichen"                            |
| ----- | ---------------------------------------------------- |
| 2.200 | Gleicht die Woche aus, höchstens 350 kcal pro Tag.   |
| 1.750 | Gleicht die Woche aus, höchstens 350 kcal pro Tag.   |
| 1.600 | Gleicht die Woche aus, höchstens 320 kcal pro Tag.   |
| 1.500 | Gleicht die Woche aus, höchstens 300 kcal pro Tag.   |
| 1.200 | Gleicht die Woche aus, höchstens 240 kcal pro Tag.   |
| 1.500 on normal days, 1.750 on training days | Gleicht die Woche aus, höchstens 300 kcal pro Tag. |
With training days, the line uses the normal day's goal (notes, entry
"Kriterien-Fragen · letzte Punkte", point 3, 2026-11-17).
The same line stands in the settings (K4).

### K36 – The profile's training note names the carryover as a condition
Source: notes, entry "Kriterien-Fragen · Punkt 13" (13b, 2026-11-17: "Bei eingeschaltetem Übertrag").
Given: any mode.
When: I open the training part of the profile.
Then: the note about the run is always shown, and its part about passing on what past days got differently starts with "Bei eingeschaltetem Ausgleich".
And: the note no longer says without condition that the carryover passes it on.
The exact wording is left to the l10n step.

### K3 – "Aus" removes the week card
Source: FREIGABE; mock.
Given: the menu of the week card is open.
When: I pick "Aus".
Then: the menu closes and the week card is gone from the diary.
And: the budget card counts against the plain goal (K6).
Changed 2026-12-16 (#1061): "gone" holds outside edit mode; in edit mode the week tile keeps its place and shows only its name (D27).

### K4 – The mode can also be changed in the settings, through one row
Source: mock (text "Später ändern: in den Einstellungen."); KF list 11; notes, entry "2026-11-19 Handytest, Einstellungen" (user: "ja, mach eine zeile draus").
Changed 2026-11-19: before, the three options stood expanded in the settings.
Given: the mode is "Aus", so the diary shows no week card.
When: I open the app settings.
Then: next to "Schritte im Tagebuch" stands one row "Wochenbudget" with the chosen mode as its subtitle: "Aus".
And: the three options are not shown expanded in the settings.
When: I tap the row.
Then: the same menu opens as from the week tile's "Einstellungen" (K1, K2, K35, D27): heading "Wochenbudget", the three options with their lines, "Aus" selected.
Changed 2026-12-16 (#1061): before, "as when I hold the week card"; holding now starts edit mode (D4). The week card comes back below only when its tile is not hidden; a hidden tile is open (D-Q2).
And: the menu has no line "Später ändern: in den Einstellungen." (notes, entry "2026-11-19 Handytest: Einstellungs-Zeile funktioniert", user: "ja, lass weg").
When: I pick "Ausgleichen" there.
Then: the menu closes and the row's subtitle reads "Ausgleichen".
And: the week card is back in the diary, and the menu of the card shows the same mode.

### K5 – The mode is stored per account
Source: issue #911 ("Gespeichert wird pro Konto").
Given: I picked "Ausgleichen".
When: I sign in with the same account on another phone, or after a reinstall.
Then: the mode is "Ausgleichen" there as well.

### K31 – Everyone starts with "Nur anzeigen"
Source: KF 1 ("übertrag aus ist für jetzige nutzer und alle neuen"); KF 2 ("ENTSCHIEDEN: Standard ist ‚Anzeigen‘ […] für alle").
Given: a new account, or an account from before this feature that never picked a mode.
When: I open the diary.
Then: the mode is "Nur anzeigen": the week card is shown and the budget card counts against the plain goal (K6).

### K32 – No intro on the card; "Was ist neu" tells the change
Source: KF list 10.
Given: I see the week card for the first time.
Then: nothing lies over the card; there is no intro and no "OK" button on it.
And: the "Was ist neu" of this version has an entry about this change (the carryover is now off by default). Its text is not fixed yet (l10n step); a test checks only that the entry exists.

### K30 – A mode switch recomputes the whole running run
Source: KF list 1; issue #911 ("An- und Ausschalten rechnet den ganzen Run neu").
Given: mode "Ausgleichen"; this run: Monday 2.200, Tuesday 1.900, Wednesday 3.000 eaten (Wednesday's budget was 2.260, Thursday's is 2.075); "Details" open.
When: I switch to "Nur anzeigen".
Then: Thursday's budget card shows the plain goal 2.200, and under Wednesday stands "+800" instead of "+740".
When: I switch back to "Ausgleichen".
Then: Thursday's budget is 2.075 again and under Wednesday stands "+740" again.

**Group: fixed daily budget ("Aus" and "Nur anzeigen")**

### K6 – The daily budget does not move by itself
Source: notes ("fakt ist, die nutzer mögen es nicht dass man an ihren kcal rumspielt", "wir zeichnen keine zone mehr ein […] wenn jemand den übertrag einschaltet, dann wird es einfach verrechnet"); FREIGABE ("Übertrag optional"); issue #911 (Aus: "Jeder Tag hat nur sein eigenes Ziel").
Given: mode "Aus" or "Nur anzeigen"; in this run Tuesday I ate 1.900 and Wednesday 3.000.
When: I open the diary on Thursday before eating.
Then: the budget card shows "2.200" "kcal übrig".
And: it is the same on every other day of the run, whatever I ate before.

### K7 – Without the carryover, the budget card names no week
Source: notes ("das soll nicht stehen, wenn man nicht verrechnet": no sign, no row in the details); issue #911.
Given: mode "Aus" or "Nur anzeigen", and earlier days of the run were over or under the goal.
When: I open "Details" on the budget card.
Then: the ledger has no row "Ausgleich aus der Woche", and nothing on the card mentions the week.

### K8 – Without the carryover, the macro targets follow the plain goal
Source: issue #911 ("Die Makroziele folgen dann auch nur dem Tagesziel"); KF list 5.
Given: mode "Aus" or "Nur anzeigen", and Wednesday of this run was 800 kcal over.
When: I look at the macro targets on Thursday.
Then: they are the same as on a day without anything over or under before it.

### K9 – Without the carryover, no "<Wochentag> abschließen"
Source: KF 3 ("nichts zum abschließen ohne übertrag"); KF 3 KORREKTUR (2026-11-18: the button stays in "Mit Übertrag", "in ‚Aus‘ und ‚Anzeigen‘ gibt es ihn nicht"); issue #922.
Changed 2026-11-18: before, the button was struck in every mode; that misread KF 3.
Given: mode "Aus" or "Nur anzeigen".
When: I open tomorrow in the diary.
Then: the budget card shows no button "<Wochentag> abschließen" and no "<Wochentag> abgeschlossen".
And: in mode "Ausgleichen" the button is there (K38).

### K34 – Sheet "Alle Tage" shows the carryover only with the carryover
Source: KF list 9.
Given: mode "Aus" or "Nur anzeigen".
When: I open "Alle Tage" from the budget card's details.
Then: the sheet has no section "Ausgleich aus den Vortagen".
And: in mode "Ausgleichen" the section is there.

**Group: with the carryover ("Ausgleichen")**

### K10 – With the carryover, the daily budget includes it
Source: notes ("Übertrag ist ein Schalter, an = verrechnet wie die App heute"); FREIGABE; mock; KF list 12.
Given: mode "Ausgleichen"; this run: Monday 2.200, Tuesday 1.900, Wednesday 3.000 eaten.
When: I open the diary on Thursday before eating.
Changed 2026-12-05: the chip "<goal> − <carryover> aus der Woche" under the big number is gone; the ledger row carries the carryover alone (user 2026-12-05, phone test #1006: "der Chip soll weg, wenn man Details öffnet, steht ja unten schon −350 aus der Woche").
Then: the budget card shows "2.075" "kcal übrig" (budget per K11).
When: I open "Details".
Then: the ledger has the row "Ausgleich aus der Woche" with "−125".
And: no chip "… aus der Woche" stands under the big number or anywhere else on the card, with details open or closed.
And: on a day with a positive carryover the row adds it, e.g. Sunday after six days of 1.900: the row "+350" (mock).
And: on a day with carryover 0 there is no such row.

### K11 – The carryover of a day
Source: notes ("Stand am 2026-11-17", point 2; "ja, in beide richtungen"; "Ja, nie unter 1.200"; Ist-Zustand: balance of the run's finished days divided by the run's remaining days, today included; user report "budget von 2700 […] jeden tag an die 300 eingespart"); FREIGABE ("in beide Richtungen gedeckelt (20 % / 350 kcal, nie unter 1.200)"); KF 2 (empty day does not count); KF list 4 (20 % of the day's goal, training day included); mock scenarios.
Balance = sum of (goal − eaten) over the finished days of the same run. A
pause day and an empty day add 0. Carryover per day = balance ÷ remaining
days of the run (today included), limited to 20 % of that day's goal (on a
training day: of its higher goal) and at most 350 kcal, in both directions,
and never so far that the budget falls below 1.200. Whatever is left at the
end of the run is dropped.
| Goal today          | Finished days of the run (eaten)                 | Today is run day | Carryover | Budget today |
| ------------------- | ------------------------------------------------ | ---------------- | --------- | ------------ |
| 2.200               | none                                             | 1                | 0         | 2.200        |
| 2.200               | 2.200 · 1.900 · 3.000                            | 4                | −125      | 2.075        |
| 2.200               | 2.200 · 2.200 · 2.200                            | 4                | 0         | 2.200        |
| 2.200               | 2.200 · 6.750 (whole cake)                       | 3                | −350      | 1.850        |
| 2.200               | six days of 1.900                                | 7                | +350      | 2.550        |
| 2.700               | six days of 2.400                                | 7                | +350      | 3.050        |
| 2.200               | 2.300 · 2.300 · 2.300 (balance −300)             | 4                | −75       | 2.125        |
| 2.200               | 2.200 · empty day · 3.000                        | 4                | −200      | 2.000        |
| 2.200               | six empty days                                   | 7                | 0         | 2.200        |
| 1.500               | 4.500 (balance −3.000)                           | 2                | −300      | 1.200        |
| 1.500               | 3.000 on a day that was a pause day (balance 0)  | 2                | 0         | 1.500        |
| 1.500               | six days of 1.300 (balance +1.200)               | 7                | +300      | 1.800        |
| 1.750 (training day)| balance −2.400                                   | 5                | −350      | 1.400        |
| 1.300               | balance −1.300                                   | 7                | −100      | 1.200        |
| 1.200               | balance −2.000                                   | 5                | 0         | 1.200        |
| 1.200               | balance +600                                     | 6                | +240      | 1.440        |
| 2.200               | previous run ended with balance −2.000           | 1 of a new run   | 0         | 2.200        |
| 2.000 (new goal from today, Thursday) | old run Mo 2.200 · Tu 1.900 · We 3.000 (balance −500), cut short by the new goal | 1 of a new run | 0 | 2.000 |
The last row: a new goal ends the old run the day before (notes, entry
"2026-11-18, Review-Frage zu K28"); the old run's balance never reaches a day
of the new run.
Rows without "training day" are normal days; weight goal "Abnehmen".

### K26 – Preview of the carryover on coming days
Source: KF list 3; notes ("der übertrag wirkt sich auf alle folgetage aus, nicht nur auf den nächsten"); mock (preview).
The preview assumes that today and every day until the shown day hit their
budget. What today is already over its budget counts at once; what today is
under its budget counts only after the day is over. Each coming day then gets
its carryover by K11.
This table is for a today that is not closed. Once today is closed (K39),
today counts as a finished day for every coming day, in the week card and on
the budget cards alike, so what today is under its budget counts at once too
(KF 3 O4).
Mode "Ausgleichen", goal 2.200.
The run starts on a Monday.
| Finished days of the run       | Today (run day) | Budget today | Eaten today | Preview carryover of each coming day |
| ------------------------------ | --------------- | ------------ | ----------- | ------------------------------------ |
| Mo 2.200 · Tu 1.900 · We 3.000 | Thursday (4)    | 2.075        | 900         | Fr −125 · Sa −125 · Su −125          |
| Mo 2.200 · Tu 1.900 · We 3.000 | Thursday (4)    | 2.075        | 2.075       | Fr −125 · Sa −125 · Su −125          |
| Mo 2.200 · Tu 1.900 · We 3.000 | Thursday (4)    | 2.075        | 3.075       | Fr −350 · Sa −350 · Su −350          |
| Mo 2.200                       | Tuesday (2)     | 2.200        | 6.750       | We, Th, Fr, Sa, Su −350 each         |
| Mo 2.200                       | Tuesday (2)     | 2.200        | 1.000       | We, Th, Fr, Sa, Su 0 each            |
| Mo–Fr 1.900 each               | Saturday (6)    | 2.550        | 1.900       | Su +350                              |
| none                           | Monday (1)      | 2.200        | 2.800       | Tu −100 · We −100 · Th −100 · Fr −100 · Sa −100 · Su −100 |

### K27 – With the carryover, every coming day's budget card shows the preview
Source: KF 3 ("mit Übertrag zeigt die Budget-Karte von morgen dieselbe Vorschau wie die Leiste"); notes, entry "Kriterien-Fragen · letzte Punkte", point 1 (every coming day, not only tomorrow).
Given: mode "Ausgleichen"; first row of K26 (Thursday, 900 eaten so far); today is not closed (K39).
When: I open Friday, then Saturday, then Sunday in the diary.
Then: each budget card shows "2.075" "kcal übrig", the same budget as that day's field in the week card.
When: I eat 2.175 more on Thursday (3.075 in total) and open Friday, Saturday and Sunday again.
Then: each of their budget cards shows "1.850".
And: once today is closed, every coming day's budget card still matches its field in the week card (K39, KF 3 O4).
And: in mode "Aus" or "Nur anzeigen", every coming day's budget card shows the plain goal "2.200".

### K12 – With the carryover, the macro targets follow the budget
Source: issue #911 (macros count the carryover today, see #875; only "Aus" takes it out); notes Ist-Zustand ("Die Makroziele folgen dem Ziel plus Übertrag (#875)"); mock (macro targets follow the budget); KF list 5.
Given: mode "Ausgleichen" and a budget of 2.075 today (K10).
Then: the macro targets of today are those of a 2.075 kcal day, not of a 2.200 kcal day.

### K150 – New macro goals show on the open day at once
Source: bug found in the review 2026-12-25; user decision 2026-12-25 ("mach tagesbudget erstmal", proposal "Das Tagesbudget aus einer Hand").
Given: the diary shows today; the budget card shows "1.200" "kcal übrig" with 1.000 eaten, and an Eiweiß target.
When: I open the settings, raise "Eiweiß pro kg Körpergewicht" in "Nährwert-Ziele", tap "Speichern", and go back to the diary, without logging anything.
Then: the macro bars of the budget card show the new targets at once: the same targets the card shows after the app is closed and opened again.
And: the Eiweiß target is higher than before.
And: the big number still shows "1.200" "kcal übrig", and the eaten kcal and grams stay the same.
Not: the old macro targets until something else reloads the day; a restart needed to see the new ones.

### K33 – Everything that uses the day's budget uses the big number's budget
Source: KF list 5.
Given: mode "Ausgleichen" and a budget of 2.075 today (K10); I ate 2.000.
Then: the budget card shows "75" "kcal übrig", and the home screen widget shows the same 75 kcal left.
And: the card wears the gold foil (2.000 is within 5 % of 2.075).
And: the pace marker, the meal targets and the message about freed kcal are worked out from 2.075.
Given: the same day in mode "Nur anzeigen" (budget 2.200), 2.000 eaten.
Then: card and widget show 200 kcal left, and the card has no gold foil (2.000 is more than 5 % under 2.200).
Added 2026-12-25 (source: README of the diary, "eaten and target kcal from the same daily metrics as the balance card"; proposal 2026-12-25, user may object):
Given: today is a practice day, before the new goal starts to count (K49); I ate 500.
Then: the home screen widget shows the same kcal target and the same kcal left as the budget card of today.
Phone only: the home screen widget and the timed message.

### K151 – At app start the budget card goes straight from the saved numbers to the final ones
Source: user, phone test 2026-12-25 ("die 50 ist kurz auf 71 und dann wieder runter. das macht die app oft beim start aber ich weiß nicht wieso"); issue #826, point 3 ("the goal and the budget can change visibly a second time"); proposal 2026-12-25, user may object (the rows marked "proposal" below).
Example: today's kcal target is 1.800 with the daily TDEE; the stored goals of the run's start would give 1.850; I ate 1.500 today. The phone has a saved copy of today from the last app run, made with the same data.
Given: I close the app and open it again; the diary shows today.
Then: the card's states during the start are, in this order:
| Step                                           | Big number            | kcal target | Macro targets         |
| ---------------------------------------------- | --------------------- | ----------- | --------------------- |
| saved copy of today shows                      | "300" "kcal übrig"    | 1.800       | those of a 1.800 day  |
| live day has loaded, daily TDEE still loading  | "300" "kcal übrig"    | 1.800       | those of a 1.800 day  |
| daily TDEE has loaded                          | "300" "kcal übrig"    | 1.800       | those of a 1.800 day  |
Must not: when the first load attempt of the daily TDEE succeeds, "350" "kcal übrig", the target 1.850, or the macro targets of a 1.850 day at any moment of the start.
And: when the data changed since the saved copy (e.g. 200 kcal logged on another phone), the card goes from the saved numbers straight to the final ones ("100" "kcal übrig"), with no budget from the stored goals in between.
And (proposal 2026-12-25): without a saved copy of the open day (e.g. the first open of a new day), the card shows the budget from the stored goals while the daily TDEE loads, as E2 says, and then the final budget.
And (proposal 2026-12-25): when I log 200 kcal during the first load attempt of the daily TDEE, the entry is not lost: at the latest once that attempt has loaded, the card shows "100" "kcal übrig", and never "150".
And (proposal 2026-12-25): the saved numbers hold only during the first load attempt of the daily TDEE. As soon as that attempt fails, the card and the meal list show the live day with the budget from the stored goals while the app tries again ("350" "kcal übrig" in the example), and a food logged then shows at once (200 kcal: "150" "kcal übrig"). When the last attempt fails too, the card shows "Balance konnte nicht geladen werden" with "Erneut versuchen", as E3, and "Erneut versuchen" works as E4.
Phone only: that nothing flickers on a real cold start (timing of the server and the cache).

### K13 – The mode never changes the learned TDEE
Source: issue #911 ("Das TDEE-Lernen ist nicht betroffen").
Given: a learned TDEE from past weeks.
When: I switch between "Aus", "Nur anzeigen" and "Ausgleichen".
Then: the learned TDEE stays the same.

### K38 – With the carryover, tomorrow offers to close today
Source: KF 3 KORREKTUR (2026-11-18: "ich dachte wir behalten wochentag abschließen für leute die mit übertrag arbeiten?"); issue #922 ("Was er heute macht"); features.md; KF 3 Session (2026-11-18, O5: full weekday name).
Given: mode "Ausgleichen"; today is Thursday, the 4th day of the run; today is not closed.
When: I open tomorrow (Friday) in the diary.
Then: the budget card shows the button "Donnerstag abschließen": today's weekday written out in full, not tomorrow's, and not short ("Do abschließen" is wrong).
And: today and the days of the run other than tomorrow show no such button.
And: in mode "Aus" or "Nur anzeigen" there is none (K9).

### K39 – Closing today makes it count as a finished day for every coming day
Source: KF 3 KORREKTUR; KF 3 O4 (2026-11-18, user: "Überall": week card and the budget cards of all coming days); issue #922 ("Morgen zählt dann wie ein schon begonnener Tag: Die Karte zeigt ‚kcal übrig‘ mit dem Ziel plus dem Übertrag von heute"); features.md; K11.
After a tap on "Donnerstag abschließen", today counts as a finished day
everywhere the carryover is worked out: the budget cards of tomorrow and of
every later day of the run, and those days' fields in the week card. Their
carryover is worked out by K11 with today's eaten kcal in the balance, also
when today is under its budget. Before the tap, they show the preview (K26,
K27).
Mode "Ausgleichen", goal 2.200; run starts on a Monday; finished days Mo
2.200 · Tu 1.900 · We 3.000 (balance −500); today is Thursday (budget 2.075).
Friday, Saturday and Sunday get the same budget in every row (3 days
remain), so one column stands for all three.
| Eaten today (Thursday) | Fr, Sa, Su before closing | Fr, Sa, Su after closing |
| ---------------------- | ------------------------- | ------------------------ |
| 1.400                  | 2.075 (−125)              | 2.300 (+100)             |
| 1.475                  | 2.075 (−125)              | 2.275 (+75)              |
| 650                    | 2.075 (−125)              | 2.550 (+350)             |
| 500                    | 2.075 (−125)              | 2.550 (+350, limit)      |
| 2.075                  | 2.075 (−125)              | 2.075 (−125)             |
| 3.075                  | 1.850 (−350)              | 1.850 (−350)             |
Each of these budget cards shows the budget as "<n>" "kcal übrig" before anything is eaten on that day.
In the week card (K21), first row: before closing, the fields of Friday,
Saturday and Sunday each have a dark piece of 125 kcal at the front; after
closing, each has a dashed extra piece of 100 kcal at the end and no dark
piece. Thursday's own carryover stays −125 (it comes from Monday to
Wednesday only).
And: tomorrow then counts like a started day: plans on it show in the plan colour after the eaten share, as on today (features.md).

### K40 – The closed carryover stays live
Source: issue #922 ("Der Übertrag bleibt live: Isst man heute noch etwas oder ändert frühere Tage, ändert er sich"); features.md.
Given: the first row of K39 after closing (Thursday 1.400 eaten, Friday 2.300).
When: I log 75 kcal more on Thursday.
Then: Friday's budget card shows "2.275" (second row of K39).
When: I change Wednesday from 3.000 to 2.700.
Then: Friday's budget card shows "2.375" (balance +525, ÷ 3 = +175), and so do Saturday's and Sunday's (KF 3 O4).

### K41 – "Donnerstag abgeschlossen" reopens today, with undo
Source: issue #922 ("‚✓ Do abgeschlossen‘ öffnet den Tag wieder, und es gibt Rückgängig"); features.md ("a snack bar offers undo"); KF 3 O4 ("wieder öffnen nimmt es zurück"); KF 3 Session (O5: full weekday name).
Given: mode "Ausgleichen"; first row of K39.
When: I tap "Donnerstag abschließen" on Friday.
Then: the button turns into "Donnerstag abgeschlossen" with a check mark, Friday shows "2.300", and a snack bar offers undo.
When: I tap undo in the snack bar.
Then: today is open again: the button reads "Donnerstag abschließen"; Friday, Saturday and Sunday show "2.075" again, and their fields in the week card have the 125 kcal dark piece again.
When: I close again and then tap "Donnerstag abgeschlossen".
Then: today is open again in the same way.

### K42 – The close holds until midnight, on this phone only
Source: issue #922 ("Der Abschluss wird nur auf dem Gerät gespeichert und gilt nur bis Mitternacht"); features.md.
Given: I closed Thursday on Thursday.
When: I close and open the app again on Thursday.
Then: Thursday is still closed (K41 label on Friday, Friday with today's carryover).
When: midnight passes and Friday is today.
Then: Friday's budget comes from K11 with Thursday as a finished day, and Saturday shows "Freitag abschließen", not closed.
Phone only: that a second phone with the same account does not see the close.

### K43 – No button when tomorrow starts a new run
Source: issue #922 ("Beginnt morgen ein neuer Run, gibt es keinen Übertrag und keinen Knopf"); features.md.
Given: mode "Ausgleichen"; today is the 7th day of the run.
When: I open tomorrow in the diary.
Then: the budget card shows no "<Wochentag> abschließen" and tomorrow's budget is its plain goal (K11, first day of a new run).

### K44 – No button when tomorrow is a pause day
Source: KF 3 Session (2026-11-18, O6: "kein Knopf, wenn morgen ein Pausentag ist").
Given: mode "Ausgleichen"; today is Thursday, the 4th day of the run; Friday is a pause day.
When: I open Friday in the diary.
Then: the budget card shows no "Donnerstag abschließen" and no "Donnerstag abgeschlossen".

### K45 – A mode switch keeps the close until midnight
Source: KF 3 Session (2026-11-18, O7: "ein Wechsel zu ‚Anzeigen‘ und zurück lässt den Tag bis Mitternacht abgeschlossen"); K9; K39.
Given: mode "Ausgleichen"; first row of K39; I closed Thursday (Friday 2.300).
When: I switch to "Nur anzeigen" and open Friday.
Then: Friday shows the plain goal "2.200" and no button (K9).
When: I switch back to "Ausgleichen" on the same Thursday and open Friday.
Then: the button reads "Donnerstag abgeschlossen", and Friday, Saturday and Sunday show "2.300".

### K46 – A closed today still looks like today in the week card
Source: notes, entry "2026-11-18, Frage O8" under KF 3 (user: "ja passt so"); K19; K23.
Given: mode "Ausgleichen"; first row of K39; I closed Thursday; weight goal "Zunehmen"; "Details" open.
When: I look at the week card on Thursday.
Then: Thursday's field still looks like today: no number stands under it, and it is not red for being under its budget.
When: midnight passes and Friday is today.
Then: Thursday's field is a normal finished day: under it stands "−675" (1.400 against 2.075, K20), and it is red (K23).

**Group: week card (modes "Nur anzeigen" and "Ausgleichen")**

### K14 – The week card is a strip of seven day fields
Source: FREIGABE ("schlanke Leiste aus sieben Tagesfeldern ohne Titel und ohne Wochensumme"); notes ("dann sieht man direkt in welchem 7 tage run tag man sich befindet"); KF 2 ("zwischen schritte und tagesbudget"); mock.
Given: mode "Nur anzeigen" or "Ausgleichen".
When: I open today in the diary.
Then: between the budget card and the steps card stands a card with seven fields, one for each day of the current run, in their order.
Changed 2026-12-16 (#1061): this place holds for the default layout (D2); the week card is a tile the user can move, hide or stack (D1).
And: a run cut short by a new goal has only its own days, so fewer fields (K47).
And: the card has no title and no total for the week.

### K37 – No strip without a run
Source: notes, entry "Kriterien-Fragen · letzte Punkte", point 2 (2026-11-17: "Ohne laufende Woche (kein Ziel gesetzt, Run beendet) gibt es keine Leiste").
Given: mode "Nur anzeigen" or "Ausgleichen".
When: the diary shows a day while no goal is set, or a day after the goal's run has ended.
Then: there is no week card; the steps card follows the budget card directly.
Changed 2026-12-16 (#1061): "follows directly" holds for the default layout (D2) outside edit mode; in edit mode the week tile keeps its place and shows only its name (D27).

### K15 – Day names under the fields
Source: mock; notes (Vorschlag Version 34, point 3).
Given: the week card is shown; today is the 4th day of a run that started on a Monday.
Then: the fields are named "Mo", "Di", "Mi", "Heute", "Fr", "Sa", "So".
And: "Heute" is bold and its field has a frame.
And: a run that starts on another weekday names its fields from that weekday on.

### K28 – On another day, the strip shows that day's run
Source: KF list 6; notes, entry "2026-11-18, Review-Frage zu K28" (user: "neues ziel setzt einen neuen 7 tage run voraus.").
Given: today is Thursday, the 4th day of a run that started on a Monday.
When: I page the diary to Tuesday.
Then: the strip shows the same run, Tuesday's field has the frame, and the field names are "Mo", "Di", "Mi", "Heute", "Fr", "Sa", "So" ("Heute" stays at the real today).
When: I page to a day of the previous run.
Then: the strip shows the seven days of that previous run with the frame on the shown day, and no field is named "Heute".
Changed 2026-11-18: a run cut short by a new goal (K47).

### K47 – A new goal mid-run cuts the old run short in the strip
Source: notes, entry "2026-11-18, Review-Frage zu K28" (user: "neues ziel setzt einen neuen 7 tage run voraus."; a new goal starts a new 7-day run, the old run ends the day before); K11; K26; K28.
Given: mode "Ausgleichen"; a run started on Monday with goal 2.200; Mo 2.200, Tu 1.900, We 3.000 eaten; on Thursday I set a new goal of 2.000 that counts from Thursday.
When: I open today (Thursday).
Then: the strip shows the new run from Thursday to next Wednesday: the fields are named "Heute", "Fr", "Sa", "So", "Mo", "Di", "Mi", and none of them holds a day of the old run.
And: the budget card shows "2.000" "kcal übrig", and with "Details" open its ledger has no row "Ausgleich aus der Woche" (K11, last row; K10).
And: Friday to next Wednesday carry no piece from the old run's balance of −500; with nothing eaten yet today, their fields have no dark piece and their budget cards show "2.000".
When: I page the diary to Tuesday.
Then: the strip shows the old run with the frame on Tuesday; no field is named "Heute", and no field shows Thursday or a later day with a piece from the old run's balance.
And: the strip of the old run shows only that run's days: three fields "Mo", "Di", "Mi", and no field for Thursday or later (notes, entry "2026-11-18, Frage O9", user: "Nur seine Tage"). A run cut short by a new goal is the one case with fewer than seven fields (K14, K49).
How the three fields fill the card (width, position) is decided by no source; it is left to the phone test.
Phone only: the layout of a strip with fewer than seven fields.
And: in mode "Nur anzeigen" the same holds for the fields and the day names; there are no pieces in any mode but "Ausgleichen" (K21).

### K48 – Cutting a run short does not change its past budgets
Source: notes, entry "2026-11-18, O10, von der Session entschieden, dem User gesagt" (decided by the session and told to the user, not the user's own words); notes, entry "2026-11-18, von der Session entschieden … Folgerungen …" (same kind of source; training days); K11; K20.
Given: the setup of K47; on Wednesday, before the new goal existed, Wednesday's budget was 2.260 (balance +300 ÷ 5 remaining days = +60).
When: I set the new goal from Thursday and page the diary to Wednesday, "Details" open.
Then: Wednesday's budget card still counts against 2.260, not against a budget worked out with the shorter run (+300 ÷ 1 day, which would give 2.500).
And: under Wednesday's field stands "+740" (3.000 against 2.260, K20).
And: Tuesday keeps its budget of 2.200 (balance 0 on that day).
The day's goal stays too when the new goal has other training days (notes,
entry "2026-11-18, von der Session entschieden (dem User gesagt, keine
Aussage des Users), Folgerungen …": "Die Ziele der Tage eines gekürzten Runs
ändern sich nicht durch die Trainingstage des neuen Ziels"):
Given: mode "Nur anzeigen"; the old goal from Monday averages 2.200 with 350 kcal per training session and the training days Monday and Wednesday, so Monday and Wednesday have the goal 2.450 and Tuesday 2.100; on Thursday I set a new goal from Thursday with the same average and session and the training days Thursday, Friday and Saturday.
When: I page the diary to Monday, Tuesday and Wednesday.
Then: their budget cards show the goals 2.450, 2.100 and 2.450, as before the new goal; the training days of the new goal do not count in the old run (they would give 2.300, 1.950 and 2.300).

### K49 – A goal that counts from a later day: practice days belong to no run
Source: notes, entry "2026-11-18, von der Session entschieden (dem User gesagt, keine Aussage des Users), Folgerungen aus ‚neues ziel setzt einen neuen 7 tage run voraus‘, ‚Nur seine Tage‘ und K37" ("Der alte Run endet am Tag, bevor das neue Ziel gesetzt gilt, auch wenn das neue Ziel erst später zu zählen beginnt; Übungstage dazwischen gehören zu keinem Run und stehen in keiner Leiste"); K11; K37; K47.
Given: mode "Ausgleichen"; a run started on Monday with goal 2.200; Mo 2.200, Tu 1.900, We 3.000 eaten; on Thursday I set a new goal of 2.000 that takes effect on Thursday and counts from Saturday ("Zielstart" Saturday).
Then: the old run ends on Wednesday, the day before the new goal takes effect.
When: I page the diary to Tuesday.
Then: the strip shows only "Mo", "Di", "Mi" (K47), with no field for Thursday or later.
When: I open Thursday (today), then Friday.
Then: neither shows a week card (K37): the steps card follows the budget card directly (in the default layout outside edit mode; changed 2026-12-16, #1061, see K37).
And: each budget card counts against the plain new goal "2.000", with no carryover and no ledger row "Ausgleich aus der Woche"; the old run's balance of −500 does not reach them.
When: I open Saturday.
Then: the strip shows the new run from Saturday to the next Friday, named "Sa", "So", "Mo", "Di", "Mi", "Do", "Fr"; Thursday and Friday appear in no strip.
And: Saturday's carryover is 0 and its budget card shows "2.000" (K11, first day of a new run).
And: in mode "Nur anzeigen" the strips and the missing week card are the same.

### K50 – A close does not count while tomorrow is a pause day
Source: notes, entry "2026-11-18, von der Session entschieden (dem User gesagt, keine Aussage des Users), Folgerungen …" ("Ein Abschluss zählt nicht, solange morgen ein Pausentag ist"); K39; K44.
Given: mode "Ausgleichen"; first row of K39; I closed Thursday (Friday, Saturday and Sunday 2.300).
When: on Thursday I make Friday a pause day.
Then: Friday shows no "Donnerstag abgeschlossen" and no "Donnerstag abschließen" (K44).
And: Saturday and Sunday show, in their budget cards and their fields in the week card, the same as if Thursday had never been closed.
When: on the same Thursday I make Friday a normal day again.
Then: the close counts again: Friday shows "Donnerstag abgeschlossen", and Friday, Saturday and Sunday show "2.300".

### K51 – "Tagesarten im Abschnitt" shows only the days of its run
Note: label changed to „Tagesarten im Abschnitt“ (was „Tagesarten im Run“), User 2026-12-17 (#1061).
Source: notes, entry "2026-11-18, von der Session entschieden (dem User gesagt, keine Aussage des Users), Folgerungen …" ("Die Tagesarten-Leiste in den Details zeigt nur die Tage des Runs"); K47; K48. Applies only while the strip "Tagesarten im Abschnitt" exists (O3).
Given: the setup of the training example in K48 (old run cut short to Monday–Wednesday, training days Monday and Wednesday; the new goal trains Thursday, Friday and Saturday).
When: I page the diary to Tuesday and open "Details" on the budget card.
Then: the strip "Tagesarten im Abschnitt" shows only Monday, Tuesday and Wednesday; no day from Thursday on is in it, so none can be switched there.
And: its count of training days counts only those days: 2, not 5.

### K29 – A tap on a day of the strip opens that day
Source: User 2026-12-29 ("bei 5 lassen wir es so aber machen es anklickbar"), #1061.
Changed 2026-12-29: before, a plain tap on the strip did nothing (KF list 8; mock).
Given: the week card is shown, today is Thursday.
| I tap                                   | Then                                                       |
| --------------------------------------- | ---------------------------------------------------------- |
| "Mo"                                    | the diary shows Monday, and Monday has the frame           |
| "Sa", a coming day                      | the diary shows Saturday, as with the arrows               |
| the day that is shown                   | nothing changes                                            |
| a day the arrows and the calendar do not reach | nothing changes                                     |
And: the tap area of a day reaches from the top to the bottom of the card, and between two days the nearer one counts; no spot between them is dead.
And: the strip looks as before, also while I press it. No menu opens; holding the strip works as before (D4).
And: a screen reader reads each day that opens as a button.

### K16 – A finished day's field is that day's kcal bar
Source: notes (Vorschlag Version 34, points 1–2, approved as "gefällt mir" and in FREIGABE); mock; KF list 2 (against that day's budget).
Given: the week card is shown.
Then: each field of a finished day fills from the left like the line of the budget card, against that day's budget.
And: a day over its budget shows the whole day, and only the part above the budget is in the warning colour of K22 (orange for "Abnehmen" and "Halten", e.g. 6.750 eaten at 2.200: about two thirds orange; none for "Zunehmen", K23).
And: a day under its budget keeps an empty tip at the end.
And: the days do not run into each other; each field shows only its own day.
And: all seven fields have the same width; a training day is measured against its higher budget but its field is not wider (mock; notes, entry "Kriterien-Fragen · letzte Punkte").
Phone only: proportions and how it reads.

### K17 – Coming days are an empty dashed outline
Source: notes (Vorschlag Version 34, point 2); mock.
Given: the week card is shown, mode "Nur anzeigen".
Then: the fields of the days after today are empty with a dashed outline.

### K18 – A pause day has its own field and does not count
Source: notes ("bei pause tag soll der balken anders gezeichnet werden"; "Klärung: […] Pausentage […] zählen nicht"); mock.
Given: Tuesday of this run was a pause day on which I ate 3.000.
Then: Tuesday's field is drawn hatched, not as a kcal bar, and it has no orange and no red part.
And: with "Details" open it is labelled "Pause" instead of a number.
And: in mode "Ausgleichen" Tuesday adds nothing to the balance (K11).

### K25 – An empty day is "leer" and does not count
Source: KF 2 ("der tag soll leer sein"; "ENTSCHIEDEN: Ein Tag ohne Einträge ist ‚leer‘ und zählt im Übertrag nicht"); mock (label "leer").
Given: Tuesday of this run is over and has no entries, and it is no pause day.
Then: Tuesday's field is an empty track, with no fill and no orange and no red part.
And: with "Details" open it is labelled "leer" instead of a number.
And: in mode "Ausgleichen" Tuesday adds nothing to the balance (K11).

### K19 – Numbers under the days only with "Details"
Source: FREIGABE ("Zahlen unter den Tagen nur bei offenen Details"); notes ("das war schon gut": numbers under the days, + = more eaten); mock.
Given: the week card is shown.
When: I tap the arrow of the budget card (B1).
Then: numbers appear under the finished days of the week card (K20); nothing appears under today and the coming days.
When: I tap the arrow again.
Then: the numbers under the days are gone.

### K20 – The number under a finished day
Source: notes ("das war schon gut": "+300 = 300 mehr gegessen als das Ziel, −300 = weniger"); mock (shown from 50 kcal off; sign "−"); KF list 2 (with carryover: against that day's budget); KF 2 ("leer").
The number is eaten minus that day's budget. "Details" open.
| Mode          | That day's budget | Eaten that day        | Shown under the day |
| ------------- | ----------------- | --------------------- | ------------------- |
| Nur anzeigen  | 2.200             | 3.000                 | +800                |
| Nur anzeigen  | 2.200             | 6.750                 | +4.550              |
| Nur anzeigen  | 2.200             | 1.900                 | −300                |
| Nur anzeigen  | 2.200             | 2.250                 | +50                 |
| Nur anzeigen  | 2.200             | 2.150                 | −50                 |
| Nur anzeigen  | 2.200             | 2.230                 | nothing             |
| Nur anzeigen  | 2.200             | 2.200                 | nothing             |
| Nur anzeigen  | —                 | pause day, any amount | Pause               |
| Nur anzeigen  | —                 | no entries            | leer                |
| Ausgleichen  | 2.260             | 3.000                 | +740                |
| Ausgleichen  | 1.850             | 1.850                 | nothing             |
| Ausgleichen  | 1.850             | 2.200                 | +350                |
The number is never capped (notes: "Anzeige ungedeckelt, Verrechnung gedeckelt").

### K21 – With the carryover, each field shows its share
Source: FREIGABE ("Schuld als dunkles Stück vorne in allen Folgetagen, Zusatz gestrichelt hinten"); notes ("der übertrag wirkt sich auf alle folgetage aus, nicht nur auf den nächsten"; "ja, mal es in den mock" for the piece that runs into the next day); KF list 3; mock.
Given: mode "Ausgleichen".
Then: a day with less budget (negative carryover) has a dark piece at the front of its field as long as the carryover; what was eaten that day follows behind it, and the warning colour of K22 (orange) starts at that day's budget.
And: a day with more budget (positive carryover) has a dashed extra piece at the end of its field as long as the carryover.
And: today and every coming day of the run show their piece at once, not only tomorrow; coming days use the preview of K26, or K39 once today is closed (KF 3 O4).
And: in mode "Nur anzeigen" no field has such a piece.
Phone only: whether the dark piece reads as "from the days before" and whether a small piece (e.g. 25 kcal) is still visible.

**Group: colours follow the weight goal**

### K22 – Weight goals "Abnehmen" and "Halten": over is orange
Source: notes ("Sollen die Farben dem Ziel folgen, und zwar in beiden Karten?" → "Ja, gleich mit"); KF list 7 ("Halten" like "Abnehmen"); mock (goal "Abnehmen"); issue #1006 (user decision 2026-11-19, "Orange statt Pink") for the budget card's colour; user 2026-12-05, B-Q3 (the week card turns orange too).
Changed 2026-12-05: on the budget card the warning colour is orange, no longer red (B7). Changed again 2026-12-05 (B-Q3): the week card's "over" is orange too, no longer red.
Given: weight goal "Abnehmen" or "Halten", "Details" open.
Then: on the budget card "kcal drüber" and the part of the line over the budget are orange (B7).
And: in the week card "+800" under a day is orange, and the part of a finished day's field above its budget is orange (K16), the same orange as on the budget card (B7).
And: "−300" is grey, and the field of a day under its budget has no orange and no red.
And: nothing in the week card is red or pink.

### K23 – Weight goal "Zunehmen": short is red, over is not
Source: notes ("Ja, gleich mit"); mock (goal "Zunehmen"); user 2026-12-05, B-Q3 (only "over" turns orange; nothing said about "short", so the short warning keeps red).
Given: weight goal "Zunehmen", "Details" open.
Then: on the budget card "kcal drüber" and the part of the line over the budget are neither orange nor red (B7).
And: in the week card "+800" under a day is neither orange nor red, and the field's part above the budget is neither orange nor red.
And: "−300" under a day is red and that day's field is red, as before #1006 (the short warning stays red, not orange).
And: the words and directions stay the same as for "Abnehmen" ("kcal übrig", "kcal drüber", "+" = more eaten).
And: today never turns red for being under, because the day is not over yet.

**Open points (no criterion depends on them)**

- "Was ist neu" text: l10n step (K32 checks only that the entry exists).

- O1: decided 2026-11-17 (entry "Kriterien-Fragen · Punkt 13"), now K35 and K36.
- O2 (KF 2): asking the next day whether an empty or very low day was a
  fasting day. Separate issue idea, not part of #911.
- O3: whether the strip "Tagesarten im Abschnitt" in the budget card's details stays
  next to the new week card. Answered by issue #1006 (user decision
  2026-11-19): the opened card still shows "Tagesarten im Abschnitt" (B3).

## Ruhiger Tagebuch-Kopf (#1002)

Not covered here: the "Budgetkarte" and "Bewegung" parts of issue #1002; the
budget card waited for #930 (user decision 2026-11-19). They moved to issue
#1006 and stand in the section "Ruhigere Budgetkarte und Bewegung (#1006)"
(B1 ff.).

Criteria for the diary page header and the meal header (issue #1002). The
Menü button, the bottom bar and the Einkauf count are in
`lib/features/home/CRITERIA.md`.

Mocks: `Idee-Mitte.dc.html` (Idee B, page header only), `Farben.dc.html`
(Stufe 1, meal header only). Where a mock and issue #1002 disagree, the issue
wins.

### Seitenkopf

#### R1 – The date reads calmly, without capitals
Source: issue #1002; mock Idee-Mitte.dc.html; user decision 2026-11-19 ("Do, 19. Nov." wie im Mock); user decision 2026-11-20 (the small line always has text, so the header does not jump between days).
Today is Thursday, 19 November.
| Day shown            | Small line   | Date line    |
| -------------------- | ------------ | ------------ |
| Wednesday 11 Nov     | vor 8 Tagen  | Mi, 11. Nov. |
| Tuesday 17 Nov       | vor 2 Tagen  | Di, 17. Nov. |
| Wednesday 18 Nov     | Gestern      | Mi, 18. Nov. |
| Thursday 19 Nov      | Heute        | Do, 19. Nov. |
| Friday 20 Nov        | Morgen       | Fr, 20. Nov. |
| Saturday 21 Nov      | Übermorgen   | Sa, 21. Nov. |
| Sunday 22 Nov        | in 3 Tagen   | So, 22. Nov. |
The small line is never empty. Not: "Vorgestern", "HEUTE", "DONNERSTAG", "Do., 19. Nov." or a date without the weekday.

#### R2 – The arrows go to the previous and the next day
Source: issue #1002 ("Die Pfeile ... bleiben wie heute"); mock Idee-Mitte.dc.html.
Given: the diary shows Thursday, 19 November (today).
When: I tap the left arrow.
Then: the header reads "Gestern" and "Mi, 18. Nov.".
When: from today I tap the right arrow.
Then: the header reads "Morgen" and "Fr, 20. Nov.".

#### R3 – "Menü" stays under the menu icon in the diary
Source: issue #1002; user decision 2026-11-19 ("weil sonst nicht klar ist, was das soll").
Given: I open the diary.
When: I look at the top left.
Then: the menu icon shows with "Menü" under it, as in every tab (home K6). Mock Idee-Mitte.dc.html shows the icon alone; that does not apply.

#### R4 – On another day the Heute button replaces Einkauf
Source: user decision 2026-11-20; issue #1002; user decision 2026-11-19 (empty list).
"Empty" means no item that is not ticked off (home K8).
| Day shown        | Shopping list has open items      | Shopping list is empty        |
| ---------------- | --------------------------------- | ----------------------------- |
| today            | Einkauf top right, no Heute button | neither Einkauf nor Heute button |
| yesterday        | Heute button top right, no Einkauf | Heute button top right        |
| tomorrow         | Heute button top right, no Einkauf | Heute button top right        |
| 8 days ago       | Heute button top right, no Einkauf | Heute button top right        |

### Mahlzeiten

Changed 2026-12-19: R5–R9 describe the view "Liste" of the tile "Essensliste". Since #1015 step 2 a new install shows the view "Balken" (M3), so a test of R5–R9 sets the view "Liste" first. Source: #1015 step 2, M2, M3.

#### R5 – The meal header keeps today's layout
Source: issue #1002; mock Farben.dc.html (Stufe 1); user decision 2026-11-19 ("das hier").
Given: a meal time has entries, e.g. "Mittagessen" with 786 kcal eaten and a target of 730 kcal.
When: I look at its header.
Then: the name stands on the left, then "786 / 730 kcal", and the copy button stands rightmost.
Changed 2026-12-30: the number before "/" is what was eaten, the same as in the bar of "Balken" (M10); planned kcal that count stand behind it as "+N" in the plan colour. Before, "Liste" added them to the eaten number. Source: phone test 2026-12-30 (one meal read 250 / 781 in "Liste" and 240 in "Balken"), session decision.
Given: a meal time with 240 kcal eaten, 10 kcal planned and a target of 781 kcal.
| "Nach Plan"                         | Header with a target  | Header without a target |
| ----------------------------------- | --------------------- | ----------------------- |
| on                                  | "240 +10 / 781 kcal"  | "240 +10 kcal"          |
| off                                 | "240 / 781 kcal"      | none: one row counts    |
| not shown (a coming planned day)    | "240 +10 / 781 kcal"  | "240 +10 kcal"          |
And: with nothing eaten and 700 kcal in two plans that count, it reads "0 +700 / 781 kcal", without a target "+700 kcal".
And: planned kcal never turn the header orange; only the eaten number does (R6), e.g. "500 +300 / 730 kcal" has nothing orange (session decision 2026-12-31).

#### R6 – Only the eaten number turns orange when the meal is over
Source: issue #1002 ("Orange statt Pink", "Liegt die Mahlzeit drüber"); mock Farben.dc.html (Stufe 1); user decision 2026-11-19.
Orange means the orange warning colour; its exact tone is left to the phone check. The rule holds on every day type, a Pause day included.
| Eaten / target | Eaten number                 | "/ target kcal" |
| -------------- | ---------------------------- | --------------- |
| 786 / 730      | orange                       | not orange      |
| 1.068 / 630    | orange                       | not orange      |
| 730 / 730      | not orange                   | not orange      |
| 500 / 730      | not orange                   | not orange      |
| 0 / 730        | not orange                   | not orange      |
| 786, no target shown | not orange             | —               |
Nothing in the meal header is pink.
Phone only: the exact orange tone.

#### R7 – Entries keep their macros and amount
Source: issue #1002; user decision 2026-11-19.
Given: an entry with protein, carbs and fat and an amount, e.g. "400 g" or "1/3 Portionen".
(Changed 2026-12-24, inventory K146, session proposal, user may object: the
portion amount now reads "1 von 3 Portionen".)
When: it stands under its meal.
Then: it still shows its macro line and the amount on the right, as today.

#### R8 – Macro numbers under an entry are always in the macro colours
Source: user decision 2026-11-20 ("farbig. 'makros immer bunt' hat keine auswirkung darauf"); mock Farben.dc.html; issue #1002.
Changed 2026-12-29: the setting "Nährwerte immer bunt" is gone (B17); the line keeps its colours.
Given: an entry under a meal has protein, carbs and fat.
When: I look at the macro line under the entry.
Then: the protein number is in the protein colour (red), the carbs number in the carbs colour (blue) and the fat number in the fat colour (yellow). Only the numbers are coloured: no pills, no backgrounds.

#### R9 – Empty meal times stay hidden
Source: issue #1002; user decision 2026-11-19.
Given: a day with entries only at "Mittagessen" and "Abendessen".
When: I look at the diary for that day.
Then: no header shows for the meal times without entries, e.g. no "Frühstück".
Changed 2026-12-19: this holds for the view "Liste" of "Essensliste" only; the view "Balken" shows every meal time, also an empty one (M6). Source: User 2026-12-16 ("es sollen alle standardmäßig anzeigt werden, auch wenn da noch nichts ist"); #1015 step 2.
Changed 2026-12-22: R9 stays for "Liste" (M-Q2 answered: "ja, lass die liste so", User 2026-12-22).

### Schritte

#### R10 – The step card keeps its blinking
Source: issue #1002; user decision 2026-11-19.
Given: I open the diary.
When: the step card and the other widgets show.
Then: they blink as they do today.
Phone only: blinking is judged by eye.

#### R11 – The step card names the goal in words
Source: issue #1061, comment "Entschiedene Lösungen zu den Tagebuch-Funden" of 2026-12-29, mock page 2, D; the bars: User 2026-12-29 ("natürlich versteht man die balken wtf").
Given: 2.142 steps and a steps goal of 5.100.
Then: the card reads "2.142 von 5.100 Schritten" (before: "2.142 / 5.100"), and the small bars of the week stay beside it.
And: at large text the words may take a second line, as in the mock; no number breaks and nothing is cut off.

## Gewicht-Kachel: Wiegen-Dialog (#864)

Bug criteria for the dialog that the diary's weight tile opens to enter a
weight.

#### W1 – The prefilled weight is written in the app's language
Source: phone test finding for issue #864, given by the orchestrator for the
user, user decision 2026-11-21; issue #864 phone test list ("erneut öffnen →
90,0 vorbelegt", "78,5 → gespeichert").
The field is prefilled with the weight the dialog offers, with one decimal
place, in the number format of the app's language.
| App language | Prefilled weight | Field shows | Saved unchanged as |
| ------------ | ---------------- | ----------- | ------------------ |
| German       | 74.9 kg          | 74,9        | 74.9 kg            |
| German       | 90 kg            | 90,0        | 90 kg              |
| English      | 74.9 kg          | 74.9        | 74.9 kg            |

Typing either separator keeps working:
| App language | I type | Saved as |
| ------------ | ------ | -------- |
| German       | 78,5   | 78.5 kg  |
| German       | 78.5   | 78.5 kg  |

Not: "74.9" with a dot in German.

## Tagebuch-Kacheln: Start-Anordnung (release 3.11.1)

Bug criteria for which tiles the diary dashboard shows before the user ever
changed its layout.

#### T1 – The default layout hides the extra tiles
Source: user decision "die widgets sollen ausgeblendet bleiben" (before
2026-11-22); user decision 2026-11-22 "Jetzt schon" (for release 3.11.1);
orchestrator decision 2026-11-22 "keine Migration, wer sein Layout schon
geändert hat, behält seine Wahl".
Changed 2026-12-16 (#1061): the week card, the steps card and the food list
became tiles (D1). They are shown in the default layout and are added to a
layout saved before #1061 (D2); "Other tiles" below means the extra tiles
only. Tiles are added through the "+" tile in edit mode (D17), not through
"Kacheln anordnen". The weight and meals tiles stay as below.

| Layout                                         | Budget card | Weight tile | "Mahlzeiten-Aufteilung" | Other tiles |
| ---------------------------------------------- | ----------- | ----------- | ----------------------- | ----------- |
| Never changed by the user (no saved layout)    | shown       | hidden      | hidden                  | hidden      |
| Saved by the user, with weight and meals tiles | as saved    | shown       | shown                   | as saved    |
| Saved by the user, without them                | as saved    | hidden      | hidden                  | as saved    |

Given: I never changed the diary's tile layout.
When: I enter edit mode and add the weight tile or the "Mahlzeiten" tile
through the "+" tile (D17).
Then: the added tile shows on the dashboard, as any other hidden tile can.

Not: the update hides or shows again a tile the user had shown or hidden in a
saved layout (no migration). Adding the three new tiles of D2 is not such a
change.

## Meldung bei freien kcal (#971, redesign for release 3.11.1)

Criteria for the notification that tells the user how many kcal are free
again (switch "Meldung bei freien kcal" in the "Tagesbudget" menu, channel
"Freie kcal"). They replace the trigger of issue #937 (the notice came once
the pace marker freed a meal's whole share); that trigger is gone and is not
kept next to these.

Source of every criterion below: **Decisions** = the user's decisions in
`pace-notice-971-decisions.md` (side-session notes, from the user on
2026-11-24, in the chat). Each criterion names the point. Point 7 is partly
the session's own setting ("Abend bis 20" and the shift of the pace marker);
the user did not object. "Unverändert" and "Bewusst so" are the two closing
paragraphs of that file. **Nachtrag 10** is point 10 of its section "Nachtrag
24.11.", a decision of the user of 2026-11-24. **Nachtrag session** are the
entries under "Selbst entschieden" in that section: decided by the session on
2026-11-24 as small things, not the user's own words.

Words used below:

- **Part of the day**: Frühstück, Mittagessen, Abendessen, each from its
  start to its end in the meal times. The snack is a part of the day for the
  pace marker, but never for this notice.
- **Due by the end of a part**: the day's budget (K33) times the shares of
  all meals up to and including that part.
- **Eaten**: everything eaten today, all meals together.

Example values unless a criterion says otherwise: budget 2.000 kcal, no pause
day, shares Frühstück 25 %, Mittagessen 35 %, Abendessen 30 %, Snack 10 %,
standard meal times (P8).

#### P1 – One notice at the start of each part of the day, never for the snack
Source: Decisions 1, 6, 7; Unverändert ("höchstens eine Meldung je Tageszeit").
| Part of the day | Notice comes at               | Standard time |
| --------------- | ----------------------------- | ------------- |
| Frühstück       | the day start ("Tagesbeginn") | 6:00          |
| Mittagessen     | the end of Frühstück          | 11:00         |
| Abendessen      | the end of Mittagessen        | 16:00         |
| Snack           | no notice                     | —             |
With own meal times the notices follow them, e.g. Frühstück by 10:00 moves
the Mittagessen notice to 10:00.
At most one notice per part of the day per day.
Not: a notice at the end of Abendessen (20:00), when the snack part starts, or
at any other time of the day.

#### P2 – The value is what is due by the end of the part minus what is eaten
Source: Decisions 2, 3, 6; Nachtrag session (rounding).
Due by the end: Frühstück 500, Mittagessen 1.200, Abendessen 1.800. The
snack's 200 are never counted.
| Notice      | Eaten today | Value | Notice comes                               |
| ----------- | ----------- | ----- | ------------------------------------------ |
| Frühstück   | 0           | 500   | yes, "500 kcal"                            |
| Mittagessen | 400         | 800   | yes, "800 kcal"                            |
| Mittagessen | 0           | 1.200 | yes, "1.200 kcal" (open kcal from earlier add up) |
| Mittagessen | 700         | 500   | yes, "500 kcal" (eating too much lowers it) |
| Mittagessen | 1.199       | 1     | yes, "1 kcal"                              |
| Abendessen  | 1.000       | 800   | yes, "800 kcal"                            |
| Abendessen  | 1.800       | 0     | no                                         |
| Abendessen  | 2.100       | −300  | no                                         |
With mode "Ausgleichen" the value is worked out from the budget with the
carryover (K33), e.g. budget 2.100 and nothing eaten: Frühstück "525 kcal".
A value with a fraction is rounded half up:
| Budget | Notice      | Eaten today | Exact value | Shown      |
| ------ | ----------- | ----------- | ----------- | ---------- |
| 2.150  | Frühstück   | 0           | 537,5       | "538 kcal" |
| 2.150  | Frühstück   | 0,4         | 537,1       | "537 kcal" |
| 2.150  | Frühstück   | 537,2       | 0,3         | no notice  |
The rounded value decides: a value that rounds to 0 or less brings no notice
(Nachtrag session, "Ergibt gerundet 0 kcal (z. B. 0,3), kommt keine Meldung").

#### P3 – The title names neither a meal nor a breakdown
Source: Decisions 4, 6.
Given: the Mittagessen notice comes with a value of 800.
Then: its title reads "Hey, du hast wieder 800 kcal frei".
Not: "Fürs Mittagessen", "Für den Snack", any other meal name, "davon … für
Snacks", or a list of meals.
Source for English: Nachtrag session.
In English the title reads "Hey, you have 800 kcal free again".

#### P4 – The macro tip stays, but not while nothing is eaten today
Source: Decision 5.
| Eaten today               | Macro with the most left | Text under the title             |
| ------------------------- | ------------------------ | -------------------------------- |
| 0 kcal                    | (all equal)              | none                             |
| 400 kcal, little protein  | Eiweiß                   | "Versuch, mehr Eiweiß zu essen." |
| 1.000 kcal, little fat    | Fett                     | "Versuch, mehr Fett zu essen."   |
Not: "Eiweiß" in the Frühstück notice of a morning with nothing eaten.

#### P5 – Tomorrow's day-start notice is planned today
Source: Decision 9; Unverändert ("geplant wird nur heute (dazu die Morgen-Meldung von morgen)").
Given: the switch is on, and today the app plans the notices (I open it or
change the diary), e.g. at 21:30.
Then: tomorrow's Frühstück notice is planned for tomorrow's day start (6:00),
even if I do not open the app tomorrow before then.
And: its value is tomorrow's budget times the Frühstück share, with
tomorrow's real budget (training day, pause day, carryover of #911).
And: it has no macro tip.
| Tomorrow                     | Tomorrow's budget | Notice at 6:00 tomorrow             |
| ---------------------------- | ----------------- | ----------------------------------- |
| normal day                   | 2.000             | "Hey, du hast wieder 500 kcal frei" |
| training day                 | 2.400             | "Hey, du hast wieder 600 kcal frei" |
| "Ausgleichen"               | 2.100             | "Hey, du hast wieder 525 kcal frei" |
| pause day                    | —                 | none                                |
Planning tomorrow's notice never cancels or changes today's pending notices,
and planning today's never cancels or changes tomorrow's.
A later planning today plans tomorrow's notice again with the newest budget,
e.g. after closing today (K39) changes tomorrow's carryover.
When tomorrow comes, only one Frühstück notice comes that day (P1), also when
I open the app before 6:00.
Phone only: the notice coming at 6:00 on the next day without opening the app.

#### P6 – A notice due before the app opens that day does not come late
Source: Bewusst so.
Given: it is 12:30, and I open the app for the first time today.
Then: no Mittagessen notice comes, not now and not later today.
And: the Abendessen notice is planned for 16:00 as usual.

#### P7 – A diary change re-plans the pending notice
Source: Bewusst so; Unverändert ("eine gezeigte Meldung wird nie zurückgezogen").
Given: it is 13:00; the Abendessen notice is pending for 16:00 with a value of
800 (1.000 eaten).
| I change the diary to | Pending notice at 16:00               |
| --------------------- | ------------------------------------- |
| 1.300 eaten           | "Hey, du hast wieder 500 kcal frei"   |
| 800 eaten (delete)    | "Hey, du hast wieder 1.000 kcal frei" |
| 1.800 eaten           | cancelled, nothing comes at 16:00     |
| 2.000 eaten           | cancelled, nothing comes at 16:00     |
| 2.000 eaten, then at 14:00 an entry of 1.000 deleted | planned again: "Hey, du hast wieder 800 kcal frei" |
Source for the last row: Nachtrag session (a cancelled notice is planned again
when kcal are free again before its time).
Given: it is 11:30 and the Mittagessen notice came at 11:00.
When: I add or delete an entry.
Then: the notice already shown stays in the notification list; it is not
withdrawn or changed, and no second Mittagessen notice comes.

#### P8 – New standard meal times, also for the pace marker
Source: Decision 7.
The standard meal times are: Tagesbeginn 6:00, Frühstück bis 11:00,
Mittagessen bis 16:00, Abendessen bis 20:00, Snack bis 21:00.
The pace marker uses them too (its values: P14).
Not: Frühstück bis 9:00, Mittagessen bis 13:00, Abendessen bis 19:00.

#### P9 – Own meal times are kept; "Zurücksetzen" brings the new standard
Source: Decision 7. Changed 2026-12-17 (Rückfrage vor Datenverlust, D4):
"Zurücksetzen" asks first; the times below follow the deed button
"Zurücksetzen" in that question (until 2026-12-19 a row; Decision Dialog).
| Meal times before the update   | After the update        |
| ------------------------------ | ----------------------- |
| never changed by me            | 6 / 11 / 16 / 20 / 21   |
| own: 7 / 10 / 14 / 19 / 22     | 7 / 10 / 14 / 19 / 22   |
Given: I have own meal times.
When: I tap "Zurücksetzen" in the meal times editor, then the row
"Zurücksetzen" in the question (D4).
Then: the times are 6 / 11 / 16 / 20 / 21.

#### P10 – Pause days stay quiet
Source: Unverändert ("Pausentage still"); Decision 9.
Given: today is a pause day.
Then: no notice comes today, whatever is eaten.
Given: tomorrow is a pause day.
Then: no Frühstück notice is planned for tomorrow (P5).

#### P11 – Turning the switch or the pace marker off cancels every pending notice
Source: Unverändert (the switch and "eine gezeigte Meldung wird nie zurückgezogen"); Decision 9; Nachtrag session ("nur, solange der Soll-Strich an ist", the switch stays where it is).
Given: it is 12:00; the Abendessen notice is pending for 16:00 and tomorrow's
Frühstück notice for 6:00.
When: I turn "Meldung bei freien kcal" off.
Then: neither comes. A notice already shown stays.
Given: the same pending notices.
When: I turn "Soll-Strich" off and leave "Meldung bei freien kcal" on.
Then: neither comes, and no notice is planned while the pace marker is off.
When: I turn "Soll-Strich" on again at 13:00.
Then: the Abendessen notice is planned for 16:00 again, and tomorrow's
Frühstück notice for 6:00.

#### P12 – The switch hint describes the new trigger
Source: Decisions 1, 4; closing paragraph ("diaryBudgetMenuPaceNoticeHint (DE+EN) braucht einen neuen Text"); Nachtrag session (wording).
Given: I open the "Tagesbudget" menu.
Then: the hint under "Meldung bei freien kcal" reads "Zu Beginn jeder
Tageszeit, wenn du kcal frei hast"; in English "At the start of each part of
the day, when you have kcal free".
Not: "Einmal pro Tageszeit, wenn der Soll-Strich ihre kcal wieder frei gibt",
and in English not "Once per part of the day, when the pace marker frees its
kcal again".

#### P13 – The debug button shows the new title
Source: closing paragraph ("der Debug-Knopf den neuen Titel"); Unverändert ("Debug-Knopf").
Given: the debug build, the switch on.
When: I tap "Test-Meldung in 5 s (Debug)".
Then: about 5 seconds later a notice comes whose title reads "Hey, du hast
wieder <number> kcal frei", with no meal name.
Phone only: the debug build and the real notification.

#### P14 – The pace marker jumps at the start of each part of the day
Source: Nachtrag 10 (user decision 2026-11-24: "man hat halt budget frei um zu frühstücken, das ergibt doch sinn").
Before the day start the marker stands at 0. At the start of each part of the
day it jumps at once to what is due by the end of that part (P2), and stays
there until the next part starts. It never rises evenly in between.
With the example values (budget 2.000, standard meal times):
| Time  | Marker at       |
| ----- | --------------- |
| 0:00  | 0               |
| 5:59  | 0               |
| 6:00  | 500 (25 %)      |
| 8:30  | 500             |
| 10:59 | 500             |
| 11:00 | 1.200 (60 %)    |
| 13:30 | 1.200           |
| 16:00 | 1.800 (90 %)    |
| 19:59 | 1.800           |
| 20:00 | 2.000 (100 %)   |
| 23:59 | 2.000           |
The jump at 20:00 is the snack part; it brings no notice (P1).
With own meal times the jumps follow them, e.g. day start 7:00: 0 at 6:30,
500 at 7:00.
So the marker and the notice show the same: at 11:00 with 400 eaten, the
marker stands 800 ahead of the kcal eaten, and the notice says "800 kcal".
Not: 250 at 8:30 (the old even rise).

## Ruhigere Budgetkarte und Bewegung (#1006)

The rest of #1002: the budget card, the week card colours and the motion.
The small dashboard tiles (kcal, macros, day type) are reworked separately,
not in #1006 (user, 2026-12-05).
These criteria are numbered **B1 ff.**, because K (#911) and R (#1002) are
taken. The open questions B-Q1 … B-Q5 were answered by the user on
2026-12-05 (see the sources below). The phone test of 2026-12-05 changed
B2, B3, B4, B12 and K10; none is open.

Sources used below:

- **Issue** = issue #1006; every point in it is a user decision of
  2026-11-19.
- **Notes** = `tagebuch-ruhe-spielplatz.md` (session ui-spielplatz), entries
  of 2026-11-19 and 2026-11-20.
- **User 2026-12-05** = the user in the #1006 session on 2026-12-05: "was ist
  mit den knöpfen? ich wollte ja, dass sie weg sind und fett und kcal aligned
  sind" and "und dieses details unten".
- **Mock** = artboard `Idee-Mitte.dc.html` (Runde 5, Idee B, setting
  "luecke: mitte") on the design canvas KjEfMaYAMKRmxASEB1jBMW. Where the mock
  and the issue differ, the issue wins. Not a source: the mock's grey macro
  bars with white target marks, the size of "Pausentag", the page header,
  the bottom bar and the meal list.
- **Mock Plan-Unten** = artboard `Plan-Unten.dc.html` (variant A, „Nach Plan“
  unten links, „Details ⌄“ rechts) on the same canvas KjEfMaYAMKRmxASEB1jBMW,
  chosen by the user on 2026-12-05 as the answer to B-Q1 and B-Q2. It wins
  over the mock Idee-Mitte for the card's top and bottom rows. Not a source
  here: the same parts as for Idee-Mitte above.
- **Mock Karte-Flach** = canvas Y3wVFTh4rzZujJk3pmaacj, page "C flacher",
  columns "C flacher" and "C flacher, Tag ohne Plan" (2026-12-28), chosen by
  the user on 2026-12-29. It wins over Plan-Unten for the place of
  "Nach Plan" and "Details". Not a source: its lack of training and pause
  days in the strip.
- **User 2026-12-05, B-Q3** = the user's answer: the week card (#911) turns
  orange for "drüber" too.
- **User 2026-12-05, B-Q4** = the user's answer on the big kcal number: "soll
  den Platz füllen und die Größe entsprechend anpassen".
- **User 2026-12-05, scope** = the user on 2026-12-05: "vermerk es als Issue
  oder gib es an Orchestrator weiter, ich muss die kleinen Widgets sowieso
  anpassen". The small dashboard tiles (kcal, macros, day type) are reworked
  separately, outside #1006. This also answers B-Q5 (the kcal tile's number
  size): not part of #1006.
- **Orchestrator 2026-12-05** = not a user decision: the orchestrator set the
  upper limit of 56 for the big number, because #1006 asks for a calmer card.
  Replaced by the user's 64 (user 2026-12-05, phone test). The orchestrator
  also chose, on 2026-12-05, the open-details layout of B2 (centered beside
  the whole macro column, no invisible line); not a user decision.
- **User 2026-12-05, phone test** = the user after testing the branch build
  on the phone on 2026-12-05: the number "wirkt in der Luft schwebend"; the
  number a bit bigger, number, words and kcal bar one block, centered beside
  the macro column ("Zahl und Balken bleiben zusammen, sie rutschen einfach
  paar pixel höher"); asked about a test build with the block centered and
  the number capped at 64: "ich denke schon". "Nach Plan" looked bigger than
  "Details" because of its icon. On the carryover chip: "der Chip soll weg,
  wenn man Details öffnet, steht ja unten schon −350 aus der Woche".
  Confirmed unchanged: only the macro furthest from its target is coloured,
  none when all are reached ("ja"); the last row's texts have the same size.

Words used below:

- **Budget card**: the wide "Budget" tile of the diary dashboard (#930).
- **Fett bar**: the bar of the macro "Fett", the lowest of the three macro
  bars.
- **Orange**: the orange warning colour, the same as the meal sum over its
  target (R6).

Example values (from the mock) unless a criterion says otherwise: budget
2.098 kcal, weight goal "Abnehmen"; "unter" = 1.198 eaten (900 kcal übrig),
"drüber" = 2.211 eaten (+113 kcal drüber).

### Aufbau

#### B1 – A round arrow on the card's lower edge opens the details
Source: user 2026-12-28 ("kannst du "details" wegmachen und stattdessen die kante markieren, dass man drauf drücken kann? und nach plan weiter hoch"; "C und das widget etwas kleiner von der höhe"); user 2026-12-29 ("passt so, bau die flachere karte"); mock Karte-Flach.
Changed 2026-12-29: before, the card ended with a text row, "Nach Plan" left and "Details ⌄" right (#1006, user 2026-12-05). The word "Details" and the row are gone.
Given: the budget card shows, details closed.
Then: a round button with an arrow pointing down sits in the middle of the card's lower edge and reaches a little past it, without covering the tile below. No text "Details" stands on the card; a screen reader still reads the button as "Details".
When: I tap the arrow.
Then: the card opens (B3), the arrow sits on the new lower edge, below what opened, and points up.
When: I tap it again.
Then: the card closes and the arrow points down again.
And: it takes no tap away from what opened: every day of "Tagesarten im Abschnitt" and the button "<Wochentag> abschließen" stay free of it.

#### B11 – The round view buttons are gone; the top row stays
Source: user 2026-12-05 ("was ist mit den knöpfen? ich wollte ja, dass sie weg sind"; B-Q1 + B-Q2: variant A); issue (Übrig/Gegessen and Training/Pause stay in the top row); mock Plan-Unten.
Given: the budget card shows a normal day of a run, with open plans.
Then: the top row shows the switch "Übrig" / "Gegessen" on the left and the day-type buttons "Training" and "Pause" on the right, as in the mock.
And: no round icon button "Details" and no round icon button "Nach Plan" stands in the top row.
And: "Nach Plan" exists only as the text button above the big number (B12), and the details open only with the arrow on the card's lower edge (B1).
Changed 2026-12-29: the arrow of B1 is round, on the lower edge; the round buttons that the user removed stood in the top row. Source: user 2026-12-28 (variant "C").

#### B12 – "Nach Plan" stands above the big number
Source: user 2026-12-05, B-Q1 + B-Q2 (variant A: "Nach Plan" with calendar icon and text at the left of the last row, active colour, aria-pressed); user 2026-12-05 on the follow-up questions ("ja, so lassen": "Nach Plan" behaves as in the app today, only its place changes); mock Plan-Unten (the look only); the place: user 2026-12-28 ("und nach plan weiter hoch") and mock Karte-Flach.
Changed 2026-12-29: it moved from the last row, which is gone (B1), to the left above the big number, below the top row.
Changed 2026-12-05: the mock's rule that hides "Nach Plan" on a day over its budget and on a pause day does not apply; the button behaves as today.
Example: budget 2.098, 630 kcal open plans (not yet eaten).
When "Nach Plan" shows above the big number:
| Day                                                   | "Nach Plan"                 |
| ----------------------------------------------------- | --------------------------- |
| today, open plans                                     | shows                       |
| today, over its budget (2.211 eaten), open plans      | shows                       |
| today, pause day, open plans                          | shows                       |
| tomorrow after a closed today (K39), open plans       | shows                       |
| today, no open plans                                  | does not show               |
| a past day with plans                                 | does not show               |
| a coming day that is still planned                    | does not show               |
| practice day, open plans                              | does not show               |
| day of a scheduled restart, open plans                | does not show               |
Both views show it, details open or closed. On a day without it, nothing keeps its place free.
Each time the diary opens, "Nach Plan" is on: it shows in its active colour and reports itself as pressed (aria-pressed true). Tapping it turns it off (muted colour, aria-pressed false); tapping again turns it on. Turning it off is not kept after the diary closes.
What the big number shows:
| Day                     | View     | "Nach Plan" on                       | "Nach Plan" off                  |
| ----------------------- | -------- | ------------------------------------ | -------------------------------- |
| 1.198 eaten             | Übrig    | 270, "kcal übrig nach Plan"          | 900, "kcal übrig"                |
| 1.198 eaten             | Gegessen | 1.828, "kcal mit Plan von 2.098"     | 1.198, "kcal gegessen von 2.098" |
| 2.211 eaten (drüber)    | Übrig    | "+743", "kcal drüber"                | "+113", "kcal drüber"            |
| 1.600 eaten             | Übrig    | "+132", "kcal drüber"                | 498, "kcal übrig"                |
| pause day, 1.198 eaten  | —        | "Pausentag"                          | "Pausentag"                      |
With "Nach Plan" on, the kcal bar also shows the planned part, as today.
Phone only: the tone of the active colour.

#### B2 – The kcal block stands centered beside the macro column
Source: issue ("Zahl, Text und kcal-Balken stehen links zusammen"; "Das bleibt auch bei offenen Details so"); notes 2026-11-19 (Idee B: "das widget springt auch nicht mehr nach unten"); user 2026-12-05, phone test ("Zahl und Balken bleiben zusammen, sie rutschen einfach paar pixel höher"; centered block: "ich denke schon"); mock (the parts of the block only).
Changed 2026-12-05: the kcal bar is no longer level with the Fett bar; the whole block is centered vertically beside the macro column (user 2026-12-05, phone test).
The big number, its words and the kcal bar stand together as one block in the left column, in this order from top to bottom, with no free space opening between them. The block's vertical middle lies at the middle between the top of the label "Eiweiß" and the lower edge of the Fett bar.
| View     | Details | Day                                   | Block centered beside Eiweiß … Fett bar | Under the kcal bar                      |
| -------- | ------- | ------------------------------------- | --------------------------------------- | --------------------------------------- |
| Übrig    | closed  | unter (900 kcal übrig)                | yes                                     | nothing                                 |
| Übrig    | closed  | drüber (+113 kcal drüber)             | yes                                     | nothing                                 |
| Gegessen | closed  | unter                                 | yes                                     | nothing                                 |
| Übrig    | closed  | 2.211 or +12.500 (number shrunk, B4)  | yes                                     | nothing                                 |
| —        | closed  | pause day                             | yes                                     | nothing                                 |
| Übrig    | open    | unter                                 | beside the whole column (see below)     | "1.198 / 2.098 kcal"                    |
| Übrig    | open    | drüber                                | beside the whole column (see below)     | "2.211 / 2.098 kcal"                    |
| Übrig    | open    | mode "Ausgleichen", carryover not 0  | beside the whole column (see below)     | "<eaten> / <budget> kcal"               |
| Gegessen | open    | unter                                 | beside the whole column (see below)     | nothing, no invisible line              |
| —        | open    | pause day                             | beside the whole column (see below)     | nothing, no invisible line              |
With "Nach Plan" (B12), that button is the top of the block: the button, the number, its words and the bar are centered together (mock Karte-Flach).
Not: the number standing apart from its words or from the kcal bar; the macro column pushed down by the kcal column.
With details open (orchestrator 2026-12-05, not a user decision; the user saw it in the test build and did not object): the block, its line under the kcal bar included, is centered vertically beside the whole macro column, the lines under the macro bars included.
Without a line under the kcal bar, no invisible line keeps its place (orchestrator 2026-12-05, not a user decision: it only served the old level rule).
Phone only: whether the block still looks like it floats.

#### B3 – Opened, the card shows the same as today
Source: issue ("Aufgeklappt zeigt die Karte dasselbe wie heute: gegessen/Ziel bei kcal und Makros; die Rechnung mit „Alle Tage“; die Tagesarten im Run").
Given: the budget card shows a day of a run, view "Übrig".
When: details are closed.
Then: no "eaten / target" line shows under any bar, and neither the ledger, "Alle Tage" nor "Tagesarten im Abschnitt" shows.
When: I open the details.
Then: "<eaten> / <target> kcal" stands under the kcal bar (B2), "<eaten> / <target> g" under each macro bar, the ledger with "Alle Tage" shows, and the strip "Tagesarten im Abschnitt" shows (K51).
And: unlike today, no chip "… aus der Woche" stands in the kcal column; the carryover shows only as the ledger row "Ausgleich aus der Woche" (K10; user 2026-12-05, phone test; changed 2026-12-05).

#### B4 – The big kcal number fills its column, at most 64
Source: issue ("Die große kcal-Zahl wird kleiner … Die übrigen Schriftgrößen bleiben wie heute"); user 2026-12-05, B-Q4 ("soll den Platz füllen und die Größe entsprechend anpassen"); user 2026-12-05, phone test (the number a bit bigger; cap 64: "ich denke schon").
Changed 2026-12-05: longer numbers shrink to fit the kcal column instead of keeping 56.
Changed 2026-12-05 (phone test): the upper limit rises from 56 to 64.
The big number stands on one line and fills the width of the kcal column: it is as large as fits, but never larger than 64. It never runs into the macro column, never wraps, and is never cut off.
| Big number shown              | Font size                                      |
| ----------------------------- | ---------------------------------------------- |
| 900 (kcal übrig)              | 64                                             |
| +113 (kcal drüber)            | 64                                             |
| 0                             | 64                                             |
| 270 (kcal übrig nach Plan)    | 64                                             |
| 2.211 (view Gegessen)         | 64 if it fits the column, else smaller to fit  |
| 1.250 or +1.250               | 64 if it fits the column, else smaller to fit  |
| +12.500                       | 64 if it fits the column; smaller only where it does not fit at 64, e.g. on a 360 wide screen |
A wider column (a wider screen) never makes the number larger than 64.
All other texts of the card keep today's size, "Pausentag" included (the mock's smaller "Pausentag" does not apply).
Phone only: whether the size reads calm on a small and on a large phone.

#### B13 – The card is flatter
Source: user 2026-12-28 ("das widget etwas kleiner von der höhe"); user 2026-12-29 ("passt so, bau die flachere karte"); mock Karte-Flach.
Then: with details closed, the card is lower than before by about a tenth, on a day with and without open plans. Only free room is gone: under the top row, between the macros, and under the bars. Every font size and bar stays as it was (B4, B5).
And: a day without open plans is not higher than a day with them.
Phone only: whether the card still reads calm.

#### B14 – The opened list looks as in the mock
Source: user 2026-12-29 ("auch die auflisten bei details wie im mock bitte"); mock Karte-Flach, artboard "Details offen".
Then: the ledger (B3) and "Tagesarten im Abschnitt" stand directly on the card, without a grey box around either, and "Alle Tage" stands right-aligned under the numbers.
And: each day of "Tagesarten im Abschnitt" is one circle with its short name inside ("Mo"), not a name above a circle; the shown day has the accent ring.
And (proposal 2026-12-29, user may object; the mock shows no such day): a training day's circle is filled dark, or, on a coming day, has a dark outline (the shown day has it inside the accent ring); a pause day shows the pause sign in place of its name. A tap switches a day as before. At large text the circles grow with the names as far as the seven fit side by side.
Phone only: whether a training day is understood at first glance.

#### B15 – The top row stays one line at large text
Source: user 2026-12-29 ("guck mal dass training bei größerer schrift nicht in zweite zeile rutscht. lieber namen mit ... küren oder denk dir was aus").
Then: the switch "Übrig | Gegessen" and the day-type buttons stand in one row at every text size, with the buttons at the right end, and no button covers another.
What gives way when the row gets too narrow, in this order (proposal 2026-12-29, user may object):
| Step | What gives way                                                                            |
| ---- | ----------------------------------------------------------------------------------------- |
| 1    | the word on the pressed button ("Training", "Pause"); its dark round button with the icon stays |
| 2    | the names in the switch get smaller and stay whole, without "…" (rule of 2026-12-17: names are never cut off) |
At normal text size, the word "Training" shows on a 411 wide phone; on a 360 wide phone there is no room for it beside the switch, so step 1 applies there.

#### B5 – The bars keep their thickness
Source: issue ("Die Balken behalten die Dicke von heute: kcal 10, Makros 7").
Then: the kcal bar is 10 thick and each macro bar 7, as today.

### Farben

#### B6 – The macro bars stay coloured
Source: issue ("Die Makro-Balken bleiben wie heute: farbige Balken, Ziel-Striche in Lime … Der Mock zeigt sie grau mit weißem Strich, das gilt nicht"); notes 2026-11-19.
Then: each macro bar fills in its macro colour and its target mark is lime, as today.
Changed 2026-12-29: this holds for all three bars at once (B16).
Not: grey macro bars, white target marks.
Phone only: the tones.

#### B7 – Orange is the warning colour for "drüber" on the budget card
Source: issue ("Orange statt Pink ist der Warnton für „drüber“, bei der Zahl und beim Überlauf der Balken"; "Der Ton ist in allen Designs fest orange, auch in „Individuell“"); notes 2026-11-20; K22, K23 (which weight goals warn); mock (Gegessen view, pause day).
| Weight goal | Day                              | View     | Big number              | Part of the kcal bar over the budget |
| ----------- | -------------------------------- | -------- | ----------------------- | ------------------------------------ |
| Abnehmen    | drüber                           | Übrig    | "+113", orange          | orange                               |
| Halten      | drüber                           | Übrig    | "+113", orange          | orange                               |
| Zunehmen    | drüber                           | Übrig    | "+113", not orange      | not orange                           |
| Abnehmen    | drüber                           | Gegessen | "2.211", not orange     | orange                               |
| Abnehmen    | unter                            | Übrig    | "900", not orange       | no such part                         |
| Abnehmen    | 2.098 eaten (exactly the budget) | Übrig    | "0", not orange         | no such part                         |
| Abnehmen    | pause day, 2.211 eaten           | —        | "Pausentag", not orange | no orange                            |
The macros follow the same weight goals (B21, 2026-12-29).
Macro bars (weight goal "Abnehmen"): Eiweiß 120 g eaten of 100 g → the part of the Eiweiß bar over its target is orange; 80 g of 100 g → no orange.
The orange stays the same in every design, "Eigenes" included, also when that design's signal colour is another.
Nothing on the budget card is pink.
Phone only: the exact tone.

#### B8 – The kcal and macros tiles warn in orange too
Retired 2026-12-05: the small dashboard tiles are reworked separately, outside #1006 (user 2026-12-05, scope).

#### B16 – Every macro bar in its colour, one coloured number
Source: User 2026-12-29 ("Alle Makros bekommen ihre farbe aber wir markieren die zahl bunt, die am niedrigsten ist"); issue #1061, comment "Entschiedene Lösungen zu den Tagebuch-Funden" of 2026-12-29, mock page 1, D.
Replaces: only the macro furthest under its target had colour, in its name, its number and its bar.
Given: today, view "Übrig", Eiweiß 38 of 153 g, Kohlenh. 104 of 260 g, Fett 36 of 72 g.
| Macro    | Name | Number            | Bar                 |
| -------- | ---- | ----------------- | ------------------- |
| Eiweiß   | grey | "115 g", protein colour | protein colour |
| Kohlenh. | grey | "156 g", text colour    | carbs colour   |
| Fett     | grey | "36 g", text colour     | fat colour     |
And: which number is coloured follows the rule as before: the macro with the lowest share of its target; none when all are reached or all shares are equal, and none on a past day.
| Day                                    | Bars                                   | Coloured number |
| -------------------------------------- | -------------------------------------- | --------------- |
| past day (proposal 2026-12-29, user may object) | in the three macro colours    | none            |
| pause day, as before                   | grey                                   | none            |
| a coming day that is still planned, as before | plan colour                     | as the rule says |
And (proposal 2026-12-29, user may object): the dashboard tile "Nährwerte" follows the same rule in all its views: bars and rings in the macro colours, names grey, the one number coloured. An overage keeps its look there (the small tiles are reworked apart, see B8).

#### B17 – The switch "Nährwerte immer bunt" is gone
Source: User 2026-12-29 ("entferne den schalter "immer bunt" er wird durch die farbe beim niedrigsten nicht mehr benötigt.").
Then: neither the menu "Tagesbudget" nor the page of the own colours shows the switch, and a phone that had it on shows the same card as every other phone (B16).
And (proposal 2026-12-29, user may object): the old value stays unread on the phone; nothing deletes it.

#### B18 – "jetzt" and "Ziel" stand over the kcal bar while the details are open
Source: User 2026-12-29 ("das soll gezeigt werden wenn man details öffnet"); mock page 2, D.
| Details | Day                                  | Over the kcal bar                                   |
| ------- | ------------------------------------ | --------------------------------------------------- |
| closed  | any                                  | no words                                            |
| open    | today, "Soll-Strich" on              | "jetzt" over the arrow, "Ziel" over the goal mark   |
| open    | "Soll-Strich" off, or another day    | only "Ziel" (there is no arrow)                     |
| open    | pause day                            | no words (there is no goal mark)                    |
And (proposal 2026-12-29, user may object): the two words never touch and never leave the column. Where the marks are too close, "jetzt" moves to the left of "Ziel"; where both are too wide for the column, both get smaller.

#### B19 – The pressed training or pause button names itself
Source: User 2026-12-29: after the phone test "mach trainings tag anzeige auch rückgängig"; to a picture without the word "nein der name fehlt"; to both versions side by side "A, mit Namen".
Replaces: the button with the name of the day type and its menu (tried on the phone 2026-12-29, never released).
Then: at the right of the top row stand two round buttons with only their sign, a dumbbell for "Training" and a pause sign for "Pause".
| Day          | "Training"                                | "Pause"                                |
| ------------ | ----------------------------------------- | -------------------------------------- |
| normal day   | round, only the sign                      | round, only the sign                   |
| training day | filled dark, the sign and the word "Training" | round, only the sign               |
| pause day    | round, only the sign                      | filled dark, the sign and the word "Pause" |
And: where the row has no room for the word, only the dark button with its sign shows (B15).
When: I tap a button. Then: the day has that type. When: I tap the pressed button. Then: the day is a normal day again.
And: a screen reader reads "Trainingstag" and "Pausentag", and which one is pressed.

#### B20 – No question mark on the card
Source: User 2026-12-29, at the phone test ("entferne das ?. es ist kacke", "und das menü dazu auch").
Then: with the details open or closed, the card has no "?" and no sheet that explains the signs. The words of B18 stay.

#### B21 – A plus is orange, also at the macros
Source: User 2026-12-29 ("dann gefällt mir + am meisten, alles ande ist zu viel"; "Ja, orange"); K22, K23; mock page 3, D.
Replaces: a macro over its target had its number in the text colour.
| Weight goal          | Fett, 96 of 72 g, view "Übrig" | The part of the Fett bar over the target | "+113" kcal and its part of the bar |
| -------------------- | ------------------------------ | ---------------------------------------- | ----------------------------------- |
| Abnehmen, Halten     | "+24 g", orange                | orange                                   | orange (B7)                         |
| Zunehmen             | "+24 g", text colour           | text colour                              | not orange (B7)                     |
And: in the view "Gegessen" "96 g" has no plus and is not orange, as the kcal number (B7).
And: no new word stands beside the plus.
And: on a practice day before a new goal counts, the weight goal of the new goal decides, as its kcal do (K49; session decision 2026-12-29, user may object).

### Bewegung

#### B9 – Soft spring motion on the budget card
Source: issue ("Sanfte Federanimationen mit wenig Überschwingen: Die Details klappen weich auf, die Zusatzzeilen federn herein. Die Balken gleiten auf neue Werte. Das Wort am Tagestyp-Knopf springt auf. Knöpfe geben beim Drücken leicht nach."; "Die Punkte unten gehen deshalb auf die Kacheln über"); notes 2026-11-19.
Changed 2026-12-05: the small dashboard tiles are no longer part of it (user 2026-12-05, scope).
- When I open the details, the card grows softly to its new height and the extra lines spring in; closing shrinks it the same way.
- When I add or remove an entry, every kcal and macro bar on the budget card glides to its new value.
- When I tap "Training" or "Pause" on the budget card, the word on the pressed button springs open.
- A button on the card gives slightly while I press it.
- The arrow of the details button (B1) turns while the card opens or closes.
After the motion settles, the screen shows the same as without motion (B1–B7, B11–B21).
Phone only: how the motion feels, the small overshoot, and that it reads as calm.

#### B10 – "Bewegung reduzieren" turns the motion off
Source: issue ("Bei „Bewegung reduzieren“ entfallen alle Animationen").
Given: the phone's setting to reduce motion is on.
When: I open or close the details, add an entry, or tap "Training".
Then: the new state shows at once in the next frame: the card at its full new height with all extra lines, the bars at their new values, the word on the button, the arrow turned.
And: no button shrinks while pressed.
This covers the motions of B9. The blinking of R10 is not part of it.

## Einheitlicher Look (#1021)

Sources used below:

- **User 2026-12-10 (phone test, variant F)** = the user's pick of variant F
  from the KI icon mock: a speech bubble with a small camera at the lower
  right as a badge, one combined icon; the cutlery icon rejected as
  "nichtssagend".
- **Session decision 2026-12-10** = "Session decision 2026-12-10 (user rule:
  small things decided by the session)": one KI icon everywhere, so the user
  recognizes it.

#### L1 – The "Mit KI schätzen" quick action shows the KI icon
Source: User 2026-12-10 (phone test, variant F); Session decision 2026-12-10.
Note: label changed to „Mit KI schätzen“ (was „KI“), User 2026-12-17 (#1061).
Given: I am in the Tagebuch tab.
When: I tap "Essen".
Then: the quick action "Mit KI schätzen" shows the KI icon: the speech bubble with the
small camera badge at its lower right, the same icon as "KI" in the product
search (product_search_hub K1) and "KI-Vorschlag" in the Hinzufügen menu
(home K15).
Must not: a note-with-pen icon (today's look); a cutlery icon; a sparkle
icon.
Phone only: whether the badge reads as a camera at its size.

## Ladefehler sichtbar (Kalorien-Altlasten)

Bug criteria: a failed load shows a load error instead of a plausible but
wrong result.

Sources used below:

- **errors.md** = `architecture/errors.md`: "Repositories and services
  throw. NEVER return false, null, or an empty value to hide a failure." and
  "A view shows an ARB message that names the failed action".
- **Backlog A** = memory `calorie-log-repository-swallows-errors-backlog.md`:
  reading one entry returns "nothing" on a load error, so the details page
  says the entry was not found.
- **Backlog B** = memory `budget-offsets-swallow-load-error-backlog.md`: a
  failed daily TDEE load silently shows the budget from the stored goals.
- **Session decision 2026-12-10** = decided by the fix session, which the
  orchestrator allowed to decide the error display from existing app
  patterns (not the user's own words, user may object): "Entschieden: Fehler
  zeigen die bestehenden Ladefehler-Texte der Seite oder Karte, weil die App
  dieses Muster schon hat und kein neuer Text nötig ist." and "Entschieden:
  Ein fehlgeschlagener TDEE-Ladevorgang macht das Budget zum Fehler, statt
  still die gespeicherten Ziele zu zeigen, weil ein plausibles, aber
  falsches Budget schlimmer ist als eine Fehlermeldung (Backlog B,
  errors.md). Solange die Tages-TDEE noch lädt, gelten weiter die
  gespeicherten Ziele (heutiges Verhalten, Kommentar in
  calorie_budget_settings_provider.dart)."
- **Session decision 2026-12-10, after review** = decided by the fix session
  after a review found two gaps (not the user's own words, user may object):
  "Entschieden: Fällt das Laden der Tages-TDEE erst aus, nachdem die Karte
  schon ein Budget aus den gespeicherten Zielen zeigt (die App versucht das
  Laden zuerst mehrmals), dann ersetzt der Ladefehler dieses Budget, weil E2
  kein Budget aus gespeicherten Zielen anstelle des Fehlers erlaubt." and
  "Entschieden: 'Erneut versuchen' lädt auch die Daten der Tages-TDEE neu,
  weil der Knopf sonst nie aus dem Fehler führt."

#### E1 – The entry details page tells a load error apart from a missing entry
Source: errors.md; Backlog A; Session decision 2026-12-10 (existing texts).
Given: I open the details page of a diary entry that is not on the phone yet,
so the page has to read it.
When: reading the entry fails.
Then: the page shows "Kalorien-Einträge konnten nicht geladen werden."
Must not: "Eintrag wurde nicht gefunden." for a failed read.
And: when the read works but the entry really does not exist, the page still
shows "Eintrag wurde nicht gefunden."

#### E2 – A failed daily TDEE load shows the budget card's load error
Source: errors.md; Backlog B; Session decision 2026-12-10 (both entries).
Given: the budget card has no day from the phone's saved copy of an earlier
app run to show.
When: the data for the daily TDEE fails to load: the diary entries since the
run's start, or the weights.
Then: the budget card shows its load error "Balance konnte nicht geladen
werden" with the button "Erneut versuchen".
Must not: a budget computed from the stored goals in place of the error.
And: while the daily TDEE is still loading, the card shows the budget from
the stored goals, as today.
With a saved copy of the day from an earlier app run (the cache read at app
start), the card keeps the saved numbers only during the first load attempt
of the daily TDEE (K151, added 2026-12-25, proposal, user may object). When
that attempt fails, the card shows the budget from the stored goals while the
app tries again, and E3 holds from there: the end is the same load error.

#### E3 – A late TDEE failure replaces the interim budget with the error
Source: errors.md; Backlog B; Session decision 2026-12-10, after review
(first entry).
Given: the budget card already shows a budget from the stored goals, because
the daily TDEE was still loading, or because its first load attempt failed
and the app tries again (K151).
When: that load then fails.
Then: the card shows "Balance konnte nicht geladen werden" with the button
"Erneut versuchen".
Must not: the budget from the stored goals still on the card.

#### E4 – "Erneut versuchen" also reloads the daily TDEE
Source: Session decision 2026-12-10, after review (second entry).
Given: the budget card shows "Balance konnte nicht geladen werden" because
the daily TDEE failed to load.
When: the data can be loaded again and I tap "Erneut versuchen".
Then: the card shows the budget again.

## Einträge: Makrozeile in Spalten und Anzahl am Bild (#1015, Schritt 1)

Step 1 of issue #1015 is only the diary's list of entries as it is on master,
in its new form: the macro line under each entry in fixed columns with whole
numbers, and a food eaten several times in one meal shown with the count on
its image and without the arrow. The other parts of #1015 (calm meal rows with
images, kcal bars, distribution bars, a "Geplant" section, the choice of
views, choosing meal sections, moving entries by drag) are later steps and
have no criteria here (scope 2026-12-06 below).
These criteria are numbered **L1 ff.**, because K, R, W, T, P and B are taken.
R5–R9 still hold.
Changed 2026-12-19: L1–L18 describe the view "Liste" of the tile "Essensliste", and the opened rows of the view "Balken" (M16). Since #1015 step 2 a new install shows "Balken" (M3), so a test of a closed list sets the view "Liste" first. Source: #1015 step 2, M2, M3, M16.

Sources used below:

- **Issue** = issue #1015, point 1 "Makrozeile der Einträge überarbeiten".
- **Ganze Zahlen 2026-12-06** = the issue comment of 2026-12-06 14:01: variant
  "Ganze Zahlen"; fixed columns under each other, rounded to whole grams,
  without "g" and without dots; the letter stays grey, the number carries the
  macro colour.
- **Abzeichen 2026-12-06** = the issue comment of 2026-12-06 14:27 ("nach dem
  Prototyp auf dem Handy"). It replaces the comments of 14:06 and 14:07
  (stack, "112 g · 2 Einträge"): the count badge on the image, no arrow right
  of kcal, kcal in its column, the amount line shows only the sum, a tap opens
  the entries. "2×" stays reserved for counted portions of one entry
  (comment of 14:06; the later comments do not change this point).
- **EKF 2026-12-06** = the issue comment of 2026-12-06 14:41: the letters
  stay; in German they are E K F; a fine table line between the columns.
- **Scope 2026-12-06** = the issue comments of 2026-12-06 15:14, 15:15 and
  15:16: the list as today is the standard view and the first step, with
  column separators, whole numbers without "g", the count of the same food as
  a badge on the image, no arrow on the right.
- **Mock O1** = artboard "O1 · Liste wie heute" (`O1-Original.dc.html`) on the
  canvas Ku9Cq1QmNdU7KB7v23D4pA. Not a source here: its letter tiles in place
  of food images, its colours and sizes, its rounding of halfway values, and
  its planned rows (the user decisions below settle both).
- **User decisions** on the criteria questions, issue #1015, logged with the
  user's words in the session notes "tagebuch-1015-decisions.md":
  - **Rundung 2026-12-06**: commercial rounding to whole grams ("0,4 -> 0;
    4,5 -> 5").
  - **Geplant 2026-12-06**: planned rows get the new macro line too.
  - **Kombiniert 2026-12-06** ("okay"): an entry made of several foods
    behaves like a merged row: no arrow right of kcal, the badge stays; every
    row that opens under a merged row or a several-food entry gets the new
    macro line.
  - **Pfeil 2026-12-06** ("mach noch den pfeil hinter dem namen für
    aufklappbare"): besides the badge, a row that opens (merged row,
    several-food entry) has a small arrow directly after its name; no arrow
    right of kcal.
  - **Englisch 2026-12-09** ("Ja, bleiben"): in English the letters stay
    "P C F"; only German changes to "E K F".
  - **Überall E 2026-12-09** ("Ja, überall"): in German "E" replaces "P"
    everywhere the short letter shows (cookbook recipe cards and ingredient
    lines, Kochmodus, goal card under "Fortschritt", receipt suggestions).
  - **Detail 2026-12-09** ("Ja, dort genau"): whole numbers only in the
    list; the detail view of an entry keeps the decimal.
  - **Ohne Mengentext 2026-12-12** (issue #1015, "der text „3 Lebensmittel“
    soll weg"; answers L-Q2): a several-food entry shows its count only as
    the badge on the image; the text „3 Lebensmittel“ (English "3 foods") is
    no longer in its row.
- **Build 2026-12-10** = not a user decision: the building session set three
  limits of the columns on 2026-12-10 (four-digit numbers, text scale, a line
  that does not fit; see the limits under L3 and L9). They are shown to the
  user in the phone test and may change after it.
- **Build 2026-12-12** = not a user decision: after Ohne Mengentext
  2026-12-12 the building session set what stands in place of the removed
  text and what a screen reader hears (see L10). Shown to the user in the
  phone test; may change after it.
- **Handytest 2026-12-12** = the phone test of 2026-12-12 on commit
  302d71b0c. The user chose two findings to fix before the push (user answer
  2026-12-12: „Pfeil und kcal-Spalte“): the open arrow floated at the right
  end of the name area instead of after the name (L11), and the kcal of a
  planned row stood vertically centred next to the check button instead of
  at the height of the eaten rows (L16).
- **Build 2026-12-12 (Handytest)** = not a user decision: where the user's
  words do not fix the exact place, the building session set it on
  2026-12-12: the arrow stands inline after the last word of the name (L11),
  and the kcal of a planned row stands left of the check button (L16). Shown
  to the user in the next phone test; may change after it.
- **Handytest 2026-12-13** = the second phone test, of 2026-12-13 on commit
  2bf286840. User finding: „der türkise rand ist viel zu schmal
  angeschmiegt“. On the screenshot the dashed frame of a planned row almost
  touched the image and the check button at the top and bottom (about 1 dp
  of air), while it had about 8 dp of air on the left (L17).
- **Build 2026-12-13 (Handytest)** = not a user decision: the building
  session set on 2026-12-13 how much air the frame gets (the same small
  spacing step it already has on the left, about 8 dp), that the content of
  a planned row stays aligned with the eaten rows, and that the frame does
  not cover the neighbouring rows or the meal heading (L17). Shown to the
  user in the next phone test; may change after it.

Words used below:

- **Macro line**: the line under an entry's name with fat, carbs and protein.
- **Merged row**: one row for the same food logged several times in one
  meal; a tap opens its single entries.
- **Eaten row**: a row of an entry that is eaten, not planned.
- **Several-food entry**: one entry made of several foods (for example a
  meal logged as one entry); a tap opens its foods.
- **Sub row**: a row that shows under a merged row or a several-food entry
  after a tap (a single entry or one food).

#### L1 – The macro line shows letter and whole number, without "g" and without dots
Source: Ganze Zahlen 2026-12-06; EKF 2026-12-06; Rundung 2026-12-06; mock O1; issue.
Order changed 2026-12-24 (L1 to L15, M7, M8, M65): User 2026-12-23, see K74.
App language German. Values in grams as stored on the entry. Each value is
rounded commercially to a whole number: from ,5 up, under ,5 down.
| Protein | Carbs | Fat  | Macro line shows       |
| ------- | ----- | ---- | ---------------------- |
| 33,6    | 42,6  | 31,7 | F 32 / K 43 / E 34     |
| 13,3    | 0,6   | 1,2  | F 1 / K 1 / E 13       |
| 36      | 15    | 0,9  | F 1 / K 15 / E 36      |
| 16,8    | 48,2  | 3,2  | F 3 / K 48 / E 17      |
| 9,8     | 100,4 | 0    | F 0 / K 100 / E 10     |
| 4,5     | 0,4   | 0,5  | F 1 / K 0 / E 5        |
| 2,49    | 12,5  | 99,5 | F 100 / K 13 / E 2     |
The "/" in the right column only separates the cells in this table; the
cells are separated as in L4.
Not in the line: "g", "·", a decimal comma, "P".

#### L2 – The letter is grey, only the number is coloured
Source: Ganze Zahlen 2026-12-06; EKF 2026-12-06; issue; mock O1.
Given: an entry with 34 g protein, 43 g carbs and 32 g fat.
When: I look at its macro line.
Then: the letters F, K and E are in the muted grey text colour; 32 is in the
fat colour, 43 in the carbs colour, 34 in the protein colour (as in R8).
Not: a coloured letter, a pill or a background.

#### L3 – F, K and E stand in fixed columns under each other
Source: issue ("gleich breit und ausgerichtet"); Ganze Zahlen 2026-12-06; mock O1.
Given: a meal with the eaten entries "Putenbrust" (protein / carbs / fat
13,3 / 0,6 / 1,2 g, shown F 1 / K 1 / E 13), "Reis, gekocht" (9,8 / 100,4 / 0 g,
shown F 0 / K 100 / E 10) and "Lachs-Fenchel-Kartoffel-Eintopf" (33,6 / 42,6 /
31,7 g, shown F 32 / K 43 / E 34), and a second meal with "Eiweiss Sandwich"
(16,8 / 48,2 / 3,2 g, shown F 3 / K 48 / E 17).
When: I look at the macro lines.
Then: the F of every row stands at the same horizontal position, the K of
every row at the same position, and the E of every row at the same position,
whatever the width of the numbers before them (1 or 100).
And: within its column each number is right-aligned, so the last digits of
1, 43 and 100 stand under each other.
Limits (build 2026-12-10, not a user decision; shown to the user in the
phone test):
- A number of four digits (1000 g or more) widens its own column. In that
  row the following columns stand further right than in the other rows. The
  number is never cut off.
- The macro line's text does not grow above system text scale 1.0; at a
  smaller scale it shrinks with the system. So the columns keep their place.
  The rest of the row (name, amount, kcal) follows the system text size.
- The columns line up only while the macro line fits the width of the row's
  name column. If it does not fit (large system text, or a planned row with
  its check button and a long amount text on a narrow phone, L9), that row's
  macro line takes the full width of the row under the kcal, and its columns
  stand elsewhere than in the other rows. The line never overflows.
- At any system text size above 1.0 (e.g. 200 %), the macro line of any row
  is never smaller than at 100 %.
Changed 2026-12-22: before, a macro line that did not fit shrank on its own;
at 200 % it became smaller than at 100 % (phone finding 37, 2026-12-22). Now
it keeps at least its 100 % size and may take the full width under the kcal.
Source: Session decision 2026-12-22, not yet confirmed by the user.

#### L4 – Fine vertical lines separate the columns
Source: EKF 2026-12-06 ("feine Tabellenlinie zwischen den Spalten"); scope 2026-12-06; mock O1.
Given: any entry with a macro line.
When: I look at it.
Then: one thin vertical line stands between the F column and the K column,
and one between the K column and the E column; none before F and none after
E.
Phone only: how thin and how light the line looks.

#### L5 – A food eaten several times in one meal shows the count on its image
Source: Abzeichen 2026-12-06; scope 2026-12-06; mock O1 (row "Eiweiss Sandwich").
Given: "Eiweiss Sandwich" logged twice at "Mittagessen", 56 g and 149 kcal
each.
When: I look at "Mittagessen".
Then: one row "Eiweiss Sandwich" shows, with a badge "2" on its image, the
amount line "112 g" and "298 kcal".
Given: the same food logged three times in one meal.
Then: the badge reads "3".
Not: the text "2 Einträge" in the amount line, "2×" in front of the amount,
a stack of cards behind the image.
Changed 2026-12-28 (K152, Stellen 2026-12-26): "298 kcal" stands in the
amount bar under the image, no longer at the right; the badge stays on the
image.

#### L6 – No arrow right of kcal; kcal of merged and single eaten rows stand in one column
Source: Abzeichen 2026-12-06; scope 2026-12-06; mock O1.
Given: "Mittagessen" with the merged row "Eiweiss Sandwich" (2 entries) and
the single eaten entries "Putenbrust" and "Reis, gekocht".
When: I look at the rows.
Then: no arrow or chevron shows to the right of kcal in the merged row.
And: the kcal of the merged row and of both single rows end at the same
horizontal position.
Several-food entries: see L10. Planned rows: see L9. The arrow after the
name: see L11.
Changed 2026-12-28 (K152, Stellen 2026-12-26): the kcal stand in the amount
bar under the image; "end at the same horizontal position" now holds for
the amounts at the right. No arrow at the right still holds.

#### L7 – A tap on a merged row still opens its single entries
Source: Abzeichen 2026-12-06 ("ein Tipp klappt die Einträge auf"); scope 2026-12-06.
Given: the merged row "Eiweiss Sandwich" with 2 entries, closed.
When: I tap the row.
Then: the two single entries show under it, each with its own amount (56 g)
and kcal (149 kcal).
When: I tap the row again.
Then: the single entries are hidden again and the merged row stays.

#### L8 – A single entry with counted portions keeps "2×"
Source: comment of 2026-12-06 14:06 ("„2×“ bleibt den gezählten Portionen eines einzelnen Eintrags vorbehalten (2× 60 g)"); Abzeichen 2026-12-06.
Given: one entry "Apfel" of 2 portions of 60 g.
When: I look at its row.
Then: the amount line reads "2× 60 g" and its image has no count badge.

#### L9 – Planned rows get the same macro line
Source: Geplant 2026-12-06.
Given: a planned entry "Skyr" at "Abendessen" with protein / carbs / fat
16,5 / 5,6 / 0,2 g.
When: I look at its row.
Then: its macro line reads F 0 / K 6 / E 17 as in L1, in the same columns
as the eaten rows of that meal (L3), with the lines of L4 and the colours
of L2.
Limit (build 2026-12-10, not a user decision; shown to the user in the
phone test): the limits under L3 hold here too. A planned row has less room
for its name column because of its check button; when its macro line does
not fit (for example a long amount text on a narrow phone), that row's line
shrinks on its own and its columns do not line up with the eaten rows. It
never overflows.
Where the kcal of a planned row stand: see L16.

#### L10 – A several-food entry shows like a merged row, its count only on the badge
Source: Kombiniert 2026-12-06; Pfeil 2026-12-06; Ohne Mengentext 2026-12-12; build 2026-12-12 (empty amount line, screen reader).
Given: "Mittagessen" with one several-food entry made of three foods and the
single eaten entry "Putenbrust".
When: I look at the rows.
Then: the several-food entry keeps its count badge on the image, shows no
arrow or chevron to the right of kcal, and its kcal end at the same
horizontal position as the kcal of "Putenbrust".
And: its row shows the count only on the badge. The text „3 Lebensmittel“
(English "3 foods") is not in the row, in no language.
And (build 2026-12-12, not a user decision; shown to the user in the phone
test): the amount line shows nothing in place of that text; no other text
takes its place.
And (build 2026-12-12, not a user decision): a screen reader hears the count
of foods once, as the label of the badge, not a second time from the amount
line.
When: I tap the several-food entry.
Then: its foods show under it; a second tap hides them again.
Which number the badge of a several-food entry shows is open (L-Q1); the
build shows the number of foods.
Phone only: how the row looks without the amount text (height, empty space
under the name).
Changed 2026-12-12: the amount text „N Lebensmittel“ is gone (L-Q2 answered).
Changed 2026-12-28 (K152, Stellen 2026-12-26): its kcal stand in the amount
bar under the image, as those of "Putenbrust"; "end at the same horizontal
position" no longer applies to kcal.
A planned several-food entry: see L18.

#### L11 – A row that opens has a small arrow directly after its name
Source: Pfeil 2026-12-06; Handytest 2026-12-12; build 2026-12-12 (Handytest) for the inline place.
Given: "Mittagessen" with the merged row "Eiweiss Sandwich" (2 entries), a
several-food entry, the single eaten entry "Putenbrust" and a planned single
entry.
When: I look at the rows.
Then: the merged row and the several-food entry each show a small arrow
directly after the name, in addition to the count badge (L5, L10).
And: "Putenbrust" and the planned single entry show no arrow.
And (build 2026-12-12 (Handytest), not a user decision): the arrow stands
right after the last word of the name, in the same line as that word, with
a small gap. It does not stand at the right end of the name area, and not
between the name and the kcal column.
- Name in one line ("Eiweiss Sandwich"): the arrow follows "Sandwich" in
  that line.
- Name in two lines ("Schnelles Ägyptisches" / "Koshari"): the arrow
  follows "Koshari" in the second line; the first line has no arrow.
- Long name (changed 2026-12-17 because of K59, which shows names in full
  with no "…"): the name is shown in full over as many lines as it needs,
  and the arrow stands right after its last word.
And (proposal 2026-12-12, user may object; as built before the phone
test): the arrow points down while the row is closed and up while it is
open (L7, L10).
Not: an arrow to the right of kcal (L6).
Phone only: the size and shape of the arrow, and how big the gap after the
last word looks.
Changed 2026-12-12: the arrow stands inline after the last word of the name
(Handytest 2026-12-12).
Changed 2026-12-28 (K152): the kcal stand in the bar under the image; "the
kcal column" above now means the amount at the right.

#### L12 – Sub rows show the new macro line
Source: Kombiniert 2026-12-06.
Given: the merged row "Eiweiss Sandwich" (2 entries of 56 g, each with
protein / carbs / fat 8,4 / 24,1 / 1,6 g) and a several-food entry, both
opened by a tap.
When: I look at the sub rows.
Then: each single entry of "Eiweiss Sandwich" shows the macro line
F 2 / K 24 / E 8, and each food of the several-food entry shows its macro
line, both as in L1 to L4 (letters grey, whole numbers, fixed columns, lines
between the columns).

#### L13 – In English the letters stay F, C, P
Source: Englisch 2026-12-09.
App language English. Values as in L1.
| Protein | Carbs | Fat  | Macro line shows   |
| ------- | ----- | ---- | ------------------ |
| 33,6    | 42,6  | 31,7 | F 32 / C 43 / P 34 |
| 4,5     | 0,4   | 0,5  | F 1 / C 0 / P 5    |
Rounding, columns, lines and colours as in L1 to L4.
Not: "E" or "K" in English.

#### L14 – In German "E" replaces "P" wherever the short protein letter shows
Source: Überall E 2026-12-09; EKF 2026-12-06; Englisch 2026-12-09.
| Place                                         | German | English |
| --------------------------------------------- | ------ | ------- |
| Diary entry rows (L1)                         | E      | P       |
| Cookbook: recipe cards                        | E      | P       |
| Cookbook: ingredient lines of a recipe        | E      | P       |
| Kochmodus                                     | E      | P       |
| Goal card under "Fortschritt"                 | E      | P       |
| Receipt suggestions                           | E      | P       |
Only the letter changes in these places; their numbers stay as they are
today (whole numbers without "g" are only for the diary list, L15).
Not: "P" as the short protein letter anywhere in the German app.

#### L15 – The detail view of an entry keeps the decimal
Source: Detail 2026-12-09; Ganze Zahlen 2026-12-06.
Given: the eaten entry "Lachs-Fenchel-Kartoffel-Eintopf" with protein /
carbs / fat 33,6 / 42,6 / 31,7 g; its row shows F 32 / K 43 / E 34 (L1).
When: I open the entry.
Then: the detail view shows the values with their decimal: 33,6, 42,6 and
31,7.

#### L16 – kcal of a planned row stand at the same height as in an eaten row
Source: Handytest 2026-12-12; build 2026-12-12 (Handytest) for the place left of the check button.
Given: "Abendessen" with the eaten entry "Putenbrust" and the planned entry
"Skyr" (dashed frame, check button on the right), both with an amount text.
When: I look at the rows.
Then: the kcal of "Skyr" stand at the top of the row, in line with the first
line of its name, as the kcal of "Putenbrust" stand in line with the first
line of "Putenbrust".
And: the amount text of "Skyr" stands under its kcal, as in the eaten row.
And (build 2026-12-12 (Handytest), not a user decision): the kcal of "Skyr"
stand to the left of the check button.
And: the check button keeps its place and size.
Not: the kcal of a planned row centred vertically in the row.
Phone only: how the planned row looks with the kcal at the top.
Changed 2026-12-28 (K153, Stellen 2026-12-26): the kcal of a planned row
stand in the amount bar under its image, as in an eaten row (K152); at the
right, left of the check button, only the amount stays, at the top of the
row as before.
Changed 2026-12-29 (GP7, mock D3): the word "Geplant" makes the row higher
than its image, and the image stands centred in it.

#### L17 – The frame of a planned row has air around its content on all sides
Source: Handytest 2026-12-13; build 2026-12-13 (Handytest) for the amount of air, the alignment and the neighbours.
Given: "Abendessen" with the eaten entry "Putenbrust" and, under it, the
planned entry "Skyr" (dashed frame in the plan colour, image on the left,
check button on the right).
When: I look at the row "Skyr".
Then: the dashed frame has visible air between itself and the content on all
four sides; it does not touch the image or the check button.
And: the distance from the frame to the image is the same at the top, at the
bottom and on the left.
Changed 2026-12-29 (GP7, mock D3): at the top and at the bottom it is the
same, and larger than on the left where the word "Geplant" makes the row
higher.
And (build 2026-12-13 (Handytest), not a user decision): the check button is
at least that distance away from the frame on the right. At the top and at
the bottom its tap box may stand up to 2 dp closer to the frame than the
image, because the tap box (48 dp) is taller than the image (44 dp), both
stand centred in the row, and the button keeps its size (L16). It never
touches the frame.
And (build 2026-12-13 (Handytest), not a user decision): that distance is the
horizontal air the frame already has on the left, one small spacing step
(about 8 dp), not about 1 dp.
And (build 2026-12-13 (Handytest), not a user decision): the content of
"Skyr" stays horizontally aligned with "Putenbrust": the image of "Skyr"
stands under the image of "Putenbrust", and its macro columns stand under
those of "Putenbrust" (L9, L3).
And (build 2026-12-13 (Handytest), not a user decision): the frame does not
overlap the row "Putenbrust" above it, a row below it, or the meal heading
"Abendessen" when "Skyr" is the first row of the meal.
Phone only: whether the air around the content looks right.

#### L18 – A planned several-food entry shows its count on the badge too
Source: Geplant 2026-12-06 and Kombiniert 2026-12-06 together with Ohne Mengentext 2026-12-12; PR review 2026-12-13 (PR 1078: a planned several-food entry showed neither badge nor count text).
Given: "Abendessen" with a planned entry made of three foods (dashed frame,
check button on the right) and the eaten several-food entry of L10, also
made of three foods.
When: I look at the planned row.
Then: its image carries a count badge, as the eaten several-food entry does
(L10). The badge shows the same number as the badge of an eaten
several-food entry with the same foods; the build shows the number of foods,
here „3“ (which number is open, L-Q1).
And: the text „3 Lebensmittel“ (English "3 foods") is not in the row, in no
language (as L10).
Not: a planned several-food row with neither badge nor count.
Whether a planned several-food row shows the arrow after its name (L11) and
opens its foods on a tap (L10) is not decided by any source here.

Open questions for the user (#1015, step 1):

- **L-Q1** (L10): Ein Eintrag aus mehreren Lebensmitteln zeigt am Bild eine
  Zahl. Welche: die Anzahl der Lebensmittel (z. B. „3“, so wie heute) oder
  etwas anderes? The build shows the number of foods, as before.

Answered questions:

- **L-Q2** (L10), answered 2026-12-12 ("der text „3 Lebensmittel“ soll
  weg"; source Ohne Mengentext 2026-12-12): the text „3 Lebensmittel“ goes;
  the count shows only on the badge.

## Tagebuch-Kacheln: Bewegmodus, Menü und Stapel (#1061)

Criteria for the edit mode of the diary dashboard: one way into it for every
tile, one menu for every tile, stacks, and one size standard. Bug issue
#1061 (a long press on a tile opened only that tile's own settings) widened
to this feature. Numbered **D1 ff.** (D = dashboard). The settings menu
"Personalisierung" is a separate issue and not part of this.

Tile names follow K55 (#1061, User 2026-12-17): the macros tile is „Nährwerte“, the consumption tile is „Verbrauch“.

This section changes K1, K2, K3, K4, K14, K37, K49 and T1; each carries a
"Changed 2026-12-16" line that points here.

Sources used below:

- **User 2026-12-15/16** = the user's sentences in the tile session on
  2026-12-15 and 2026-12-16, quoted where a criterion uses them. The goal
  sentence: one uniform menu for every tile in the diary; a long press on
  any tile starts move mode and unlocks the options; every display in the
  diary becomes a tile.
- **Accepted 2026-12-16** = the session's proposals the user accepted with
  "bau mal alles ein" / "ja, bau alles ein" and then checked on the phone.
- **Prototype, seen** = the prototype on branch
  `claude/diary-tile-longpress-422ba9` (up to 679ca0f5c), seen by the user
  on the phone 2026-12-16, as the session notes record it. Used only where
  no sentence decides.
- **Prototype only** = behaviour of that prototype that no note records as
  seen by the user; the user may object.
- **Session decision 2026-12-16** = decided by the session for the user, not
  yet confirmed by the user.
- **Proposal 2026-12-16** = a small gap decided by the criteria step (user
  rule 2026-12-10); the user may object.
- **User 2026-12-16, phone test** = the user's sentences during the phone
  test of build c18bc1598 on 2026-12-16, quoted where used.
- **Phone test 2026-12-16, session finding** = what the session saw on the
  phone in that test; the user asked for the findings to be built in
  ("bau die funde ein").
- **User 2026-12-17, phone test** = the user's sentences during the second
  phone test, of build 1350a50c7 on 2026-12-17, quoted where used.
- **Phone test 2026-12-17, session finding** = what the session saw on the
  phone in that test; the user asked for the findings to be built in
  ("Ja, bauen").
- The mock "Tagebuch-Kacheln: Bewegmodus" predates the frame, menu and
  stack decisions; it is not a source here.

Words used below:

- **Edit mode**: the state in which the tiles show outlines and can be
  moved, resized, hidden and stacked. The user calls it "Bewegmodus".
- **Selected tile**: the one tile in edit mode that carries the frame.
- **Menu**: the card of the selected tile with its title and actions.
- **Stack**: several tiles in one place; the user swipes between them.
- **Front tile**: the tile of a stack that is shown.
- **Bottom tile**: the tile that stood in that place before the stack was
  made; the others lie on it.
- **Tile with nothing to show**: the week tile in mode "Aus" or without a
  run (K3, K37); the steps tile with steps off or on a coming day.

**Group: every display is a tile**

#### D1 – Week, steps and the food list are tiles
Source: User 2026-12-15/16 (goal: every display in the diary becomes a tile); Prototype, seen.
Given: I open the diary.
Then: the week card ("Wochenbudget"), the steps card ("Schritte") and the food list ("Essensliste": the meal times with their entries, and the hint about open plans) are tiles of the dashboard like the budget card ("Tagesbudget").
And: each can be held, moved, hidden and stacked like any other tile (D4 ff.), within D20 and D25.

#### D2 – The default layout
Source: User 2026-12-15/16 (goal); Prototype, seen (never changed layout); Prototype only (layouts saved before this feature); T1 (budget card first, the extra tiles hidden).
Changes T1.
| Layout                                                      | Shown, in this order                                                       | Hidden                                                                           |
| ----------------------------------------------------------- | -------------------------------------------------------------------------- | -------------------------------------------------------------------------------- |
| never changed by the user                                   | Tagesbudget, Wochenbudget, Schritte, Essensliste                      | Kalorien, Nährwerte, Gewicht, Verbrauch, Tagesart, Mahlzeiten, Offene Pläne         |
| saved before this feature: Tagesbudget, Gewicht, Mahlzeiten | Tagesbudget, Wochenbudget, Schritte, Gewicht, Mahlzeiten, Essensliste | as saved                                                                         |
| saved before this feature: Tagesbudget; Gewicht hidden      | Tagesbudget, Wochenbudget, Schritte, Essensliste                      | Gewicht, and the rest as saved                                                   |
In a layout saved before this feature, week and steps go right after the budget card and the food list goes last.
Outside edit mode a tile with nothing to show takes no room: in mode "Aus" the steps tile follows the budget card directly (K3).
Not: a saved layout loses a tile it showed, or shows a tile it hid.

#### D3 – The date header stands above the tiles
Source: Prototype only.
Given: I open the diary.
Then: the page header (R1 ff.) stands above the first tile; no tile stands above it.
Before this feature it stood between the steps card and the meal times.

**Group: entering and leaving edit mode**

#### D4 – A long press on any tile starts edit mode and selects that tile
Source: issue #1061; User 2026-12-15/16 (goal: a long press on any tile starts move mode and unlocks the options).
Changes K1.
| I hold (long press)              | Edit mode | Selected, with its menu open      |
| -------------------------------- | --------- | --------------------------------- |
| Tagesbudget                      | starts    | Tagesbudget                       |
| Wochenbudget                | starts    | Wochenbudget                 |
| Schritte                         | starts    | Schritte                          |
| Essensliste                      | starts    | Essensliste                       |
| Gewicht (shown, 2×1)             | starts    | Gewicht                           |
| a stack with "Schritte" in front | starts    | the stack; the menu of "Schritte" |
Not: a long press opens a tile's own settings sheet (the bug of #1061), the budget card's menu, or the sheet "Wochenbudget" with its modes.
When I keep the finger down after the hold and move it, the tile moves along (D14).
Changed 2026-12-29 (GP10): in "Essensliste" holding a row of a food lifts that row; holding a heading, a bar or the image row starts edit mode as before.

#### D5 – Outside edit mode a tile's own taps work as before; no tap opens a settings sheet
Source: User 2026-12-15/16 (goal: one uniform menu); Prototype only (the tap on the steps card).
Given: edit mode is off.
| I tap                            | Then                                     |
| -------------------------------- | ---------------------------------------- |
| the arrow of the budget card     | the card opens (B1)                      |
| "Training" on the budget card    | the day type changes, as before          |
| the steps card                   | nothing opens                            |
| a day of the week strip          | the diary shows that day (K29; changed 2026-12-29) |
Before this feature a tap on the steps card opened its settings; that tap is gone. The steps settings open from the menu (D27).

#### D6 – The edit bar replaces the bottom bar
Source: User 2026-12-15/16 ("Zurücksetzen" and "Fertig" at the bottom in place of the bottom navigation while editing).
Given: edit mode is on.
Then: at the bottom of the screen stands a bar with "Zurücksetzen" on the left and "Fertig" on the right, where the bottom navigation stood; the bottom navigation is not shown.
When: I tap "Fertig".
Then: edit mode ends; outlines, frame and menu are gone, and the bottom navigation is back.
And: every change made in edit mode is still there after "Fertig" and after a restart of the app.
Not: a "+" in the bar (the "+" is a tile, D17).

#### D7 – "Zurücksetzen" goes back to the default layout
Source: Prototype only (as on master before this feature).
Given: edit mode, a changed layout with a stack and a hidden tile.
When: I tap "Zurücksetzen".
Then: the dashboard shows the layout of a never changed dashboard (D2, first row) at once; the stack is gone and its tiles are back where the default puts them (shown or hidden).
And: edit mode stays on.
Changed 2026-12-19: "Zurücksetzen" also sets "Essensliste" back to the view a new install shows, "Balken" (M26). Source: Proposal 2026-12-19, user may object.
Whether a question comes first is open (D-Q3).

#### D8 – In edit mode a sideways swipe does not turn the day
Source: User 2026-12-15/16 ("die resize ecke ist schwer zu treffen. es wird der blättern aktion ausgeführt wenn man nicht trifft"); Prototype, seen ("Tag blättert dabei nicht"); Proposal 2026-12-16 (the header arrows).
Given: edit mode is on, the diary shows Thursday.
When: I swipe sideways across a tile, beside a tile, or beside a resize corner (D16).
Then: the diary still shows Thursday.
And: a swipe on a stack changes its front tile (D21), not the day.
When: I tap an arrow of the page header (R2).
Then: the day changes and edit mode stays on.
Given: edit mode is off.
When: I swipe sideways anywhere but on a stack.
Then: the day turns as before.

#### D9 – A hint line says what tap and hold do
Source: Prototype only.
Given: I enter edit mode and have not tapped a tile since the app started.
Then: above the tiles stands "Kachel antippen für Optionen · halten zum Verschieben".
When: I tap a tile that is not the selected one.
Then: the line is gone and does not come back until the app starts again.

**Group: selection, frame and menu**

#### D10 – The selected tile has a frame and a menu
Source: User 2026-12-15/16 (on a held tile there is a frame, and a menu with "Stapel erstellen" and a remove action, like a phone's home screen: a frame with four thick corners, a menu card with a title and actions as an icon over a word; "„ausblenden" soll nicht ausgegraut sein"); Accepted 2026-12-16 (the two words of the stack action); Prototype, seen (which actions show when).
Given: edit mode is on.
Then: every tile has a thin outline; the selected tile also has a frame a little outside its edge, with four thick corners when the tile offers more than one size, without them otherwise.
And: the menu shows the tile's name as its title and, in one row, its actions as an icon with a word below, in this order, each only when it applies:
| Action             | Shows when                                                                                              |
| ------------------ | ------------------------------------------------------------------------------------------------------- |
| "Ansicht"          | the tile offers more than one view, or it offers more than one size and is not lying on a stack (D22)  |
| "Einstellungen"    | every tile but "Essensliste" (D27, D31)                                                                 |
| "Stapel erstellen" | the tile carries no stack and another tile offers its size (D20)                                        |
| "Zum Stapel"       | the tile carries a stack and another tile offers its size (D20)                                         |
| "Ausblenden"       | always                                                                                                  |
Examples:
| Selected tile                             | Title             | Actions                                     |
| ----------------------------------------- | ----------------- | ------------------------------------------- |
| Tagesbudget                               | Tagesbudget       | Einstellungen, Ausblenden                   |
| Wochenbudget, no stack               | Wochenbudget | Einstellungen, Stapel erstellen, Ausblenden |
| stack Schritte + Woche, Schritte in front | Schritte          | Einstellungen, Zum Stapel, Ausblenden       |
| Essensliste                               | Essensliste       | Ansicht, Ausblenden                         |
| Gewicht 2×1                               | Gewicht           | Ansicht, Einstellungen, Stapel erstellen, Ausblenden |
| Kalorien 2×1 lying on a stack, in front   | Kalorien          | Ansicht, Einstellungen, Ausblenden          |
Changed 2026-12-16: before, only Tagesbudget, Wochenzielbalance and Schritte showed "Einstellungen"; now every tile with a background does, for the switch "Hintergrund" (D31). Source: Session decision 2026-12-16, not yet confirmed by the user.
Changed 2026-12-19: "Essensliste" now offers more than one view ("Balken" and "Liste"), so its menu shows "Ansicht, Ausblenden"; before, only "Ausblenden". "Einstellungen" and the stack actions stay away from it. Source: User 2026-12-16 at artboard "Wahl b" ("so eine ansicht ist gut"); #1015 step 2, M1, M2.
"Ausblenden" looks like the other actions: same colour, not greyed out, not dimmed.
And: the title row of the menu has an "x" at its end, which closes the menu (D12). Source: User 2026-12-16, phone test ("mach ein x dieser anzeige dass man es wieder schließen kann"; "oben sollte ein x stehen um das menü zu schließen"); Proposal 2026-12-16, user may object (its label for screen readers is "Schließen", as elsewhere in the app). The "x" is not an action of the row and does not count among them.
And: the arrow between menu and tile is clearly visible, not only a hint at the menu's edge. Source: User 2026-12-16, phone test (the user did not see the arrow on build c18bc1598: "achso da ist ein pfeil, hab ih nicht gesehen").
The labels of the actions: D33.
| Action                           | Opens                                                                                     |
| -------------------------------- | ----------------------------------------------------------------------------------------- |
| "Ansicht"                        | the tile alone at its size on a darkened page, its views and sizes below it, and "Fertig" |
| "Einstellungen"                  | a sheet headed by the tile's name with the tile's own settings (D27)                      |
| "Stapel erstellen", "Zum Stapel" | the list of D20                                                                           |
| "Ausblenden"                     | nothing; the tile goes (D19)                                                              |
Not: buttons on the tiles themselves; actions on any tile but the selected one.
Phone only: whether frame and corners read like a phone's home screen; whether the arrow is now seen at first glance.

#### D11 – The menu stands on the side of its tile that faces the middle of the page, drawn over the other tiles, which are dimmed
Source: User 2026-12-15/16 ("das menü wird über die resize ecke gemalt"); User 2026-12-16, after seeing the build on the phone ("die optionen soll über die anderen kacheln gemalt werden. die anderen kacheln etwas abdunkeln damit die ausgewähle kachel und das menü in der vordergrund rutschen wie im bukhe", a focus effect like bokeh); User 2026-12-16, reference shown on his phone, two screens (a phone's home screen: the menu card is translucent and what lies under it shows through blurred; the arrow points at the held tile); User 2026-12-16 ("genau schön in den fokus rutschen und menü über allen kacheln dort wo platz ist zur mitte hin malen"); Session decision 2026-12-16, not yet confirmed by the user (what decides the side: the tile's centre against the middle of the visible page between page header and edit bar; a centre exactly on the middle counts as upper half; dimming only while the menu is open; the "+" tile dimmed; edit bar and page header not dimmed; a menu near the edge of the page stays fully visible).
Changed 2026-12-16: before, the menu stood below its tile and the tiles under it moved down by the menu's room while it was open, so the menu covered no tile (source was "Accepted 2026-12-16"). The user replaced that after the phone test: the menu is drawn over the other tiles, toward the middle of the page, the other tiles are dimmed, and no tile moves.
Given: edit mode. The visible page is the part between the page header (D3) and the edit bar (D6).
| Centre of the selected tile on the visible page | The menu stands … | Drawn over          | Its arrow points |
| ----------------------------------------------- | ----------------- | ------------------- | ---------------- |
| in the upper half                               | below the tile    | the tiles below it  | up at the tile   |
| exactly on the middle                           | below the tile    | the tiles below it  | up at the tile   |
| in the lower half                               | above the tile    | the tiles above it  | down at the tile |
Examples, layout Tagesbudget, Wochenbudget, Schritte, Gewicht:
| Situation                                                        | The menu stands …       |
| ---------------------------------------------------------------- | ----------------------- |
| page at the top, "Tagesbudget" selected (its centre in the upper half) | below "Tagesbudget"     |
| page scrolled so "Gewicht" stands just above the edit bar, "Gewicht" selected | above "Gewicht"         |
| the same "Gewicht" scrolled to just below the page header        | below "Gewicht"         |
The arrow always points at the selected tile.
And: in each case no tile moves; the tiles under the menu stay in their places.
And: the menu covers no part of its own tile and none of its four resize corners, and it never covers the page header or the edit bar.
And: the menu card is translucent; the part of the tiles under it shows through blurred, so the menu reads as floating in front.
And: every other tile is clearly dimmed, so the selected tile and its menu come to the front; the selected tile, its frame and the menu are not dimmed.
Changed 2026-12-16: before, "slightly dimmed"; build c18bc1598 laid 35 % of the page colour over the other tiles, which was barely visible on the phone. Now the dimming is darker than that and clearly visible; how much darker is the builder's choice. Source: User 2026-12-16, phone test ("mach die kacheln etwas dunkler im hintergrund").
And: the menu card casts a shadow on what lies under it, so it reads as floating in front of the tiles. Source: User 2026-12-16, phone test ("mach ruhig 3d schatten rein").
The project look rule forbids shadows (architecture/widgets-and-ui.md, Look; the list `glowGradientExceptions` in test/architecture/look_rules.dart). The user asks for this shadow on purpose, so the file that draws the menu's shadow gets an entry in that exceptions list, with this criterion and the user's sentence as its reason. Only the menu card gets a shadow; no other part of the dashboard does.
And: the stack dots (D21) of another tile belong to that tile: where the menu lies over them, the menu is drawn over them too, as over the rest of the tile. Source: D11 (the menu is drawn over the other tiles); Phone test 2026-12-16, session finding (on build c18bc1598 a neighbouring tile's dots showed at the menu's edge).
And: the "+" tile (D17) is dimmed like the other tiles; the edit bar (D6) and the page header (D3) are not dimmed.
When: the menu closes (D12).
Then: no tile moves, and no tile is dimmed any more, also while the tile stays selected.
| State                                     | Other tiles and "+" tile | Selected tile, frame, menu | Edit bar, page header | A tile moves |
| ----------------------------------------- | ------------------------ | -------------------------- | --------------------- | ------------ |
| a tile selected, menu open                | clearly dimmed           | not dimmed                 | not dimmed            | no           |
| a tile selected, menu closed              | not dimmed               | not dimmed (no menu)       | not dimmed            | no           |
| the menu opens or closes                  | —                        | —                          | —                     | no           |
And: every other tile is dimmed to the same degree, whatever it is: a tile with its card, a tile without background (D31), a stack, and "Essensliste" over its whole visible height. Everything a dimmed tile shows is dimmed, its texts, numbers and images included; no text stays as bright as without the menu.
Changed 2026-12-17: before, the criterion said only "clearly dimmed"; on build 1350a50c7 "Essensliste" was barely dimmed, its texts stayed bright, while "Schritte" was clearly dimmed. Source: Phone test 2026-12-17, session finding.
| Other tile while the menu is open           | Dimmed                                    |
| ------------------------------------------- | ----------------------------------------- |
| Schritte, with background                   | yes, the reference degree                 |
| Wochenbudget, background off (D31)     | yes, the same degree as "Schritte"        |
| Essensliste, entries with images            | yes, the same degree, over its whole visible height, names, kcal numbers and images included |
| a stack, its front tile and dots            | yes, the same degree                      |
Changed 2026-12-19: the row "Essensliste" holds in each of its views; in the view "Balken" its headings, bars, bar numbers and images are dimmed the same way. Source: #1015 step 2, M25.
And: a tap on a dimmed tile works as in D12: the menu moves to that tile, which is then not dimmed, and the tile it left is dimmed.
Changed 2026-12-17: on the second phone test 45 % was too weak (the entries list without a card stayed well readable). Now every other tile keeps at most about 40 % of its brightness while the menu is open (a dimming of about 60 %). Source: User 2026-12-17, phone test ("stell stärker und zeig mir"). Whether 60 % is enough stays phone only until the user has seen it.
And: for a half-width tile at the left or right edge the menu stays inside the dashboard's width.
And: when a tile is so tall that the menu does not fit on the visible page on its middle side, the menu stays fully visible; how (scrolling the page, or placing it otherwise) is the builder's choice, as long as it covers no part of its own tile and none of its resize corners.
Not: a tile moving down or up when the menu opens or closes; the menu drawn under another tile; the menu over the page header or the edit bar.
Phone only: whether the dimming is now clearly visible and reads as a focus on the selected tile and its menu; the translucent, blurred look of the menu card and its shadow; whether a neighbouring tile's dots still peek out at the menu's edge (a test checks on which side the menu stands, that it overlaps the tiles there, that no tile moves, that the dimming is stronger than 35 %, that every other tile, "Essensliste" included, gets the same dimming over its whole box, and that the menu's file is in the exceptions list).

#### D12 – A tap beside the menu closes it; a tap on another tile moves it there
Source: User 2026-12-15/16 ("wenn man neben das menü drückt soll das menü verschwinden aber die kachel weiter ausgewählt bleiben"; "wenn man eine andere kachel anklickt dann springt das menü auf diese kachel über"); Accepted 2026-12-16 (the menu closes once the tile is dragged); Prototype only (a tap on the selected tile, a short hold).
Given: edit mode, "Schritte" selected with its menu open.
| I do                                             | Menu                 | Selected tile |
| ------------------------------------------------ | -------------------- | ------------- |
| tap on empty space beside the menu and the tiles | closes               | Schritte      |
| tap on "Gewicht"                                 | opens on "Gewicht"   | Gewicht       |
| tap on "Schritte" again                          | closes               | Schritte      |
| then tap on "Schritte" once more                 | opens on "Schritte"  | Schritte      |
| hold "Schritte" and move it                      | closes once it moves | Schritte      |
| hold "Gewicht" briefly without moving            | opens on "Gewicht"   | Gewicht       |
| tap on the "x" in the menu's title row (D10)     | closes               | Schritte      |
The row with the "x": source User 2026-12-16, phone test ("oben sollte ein x stehen um das menü zu schließen"); the tile stays selected as with a tap beside the menu. After the "x", a tap on "Schritte" opens its menu again, as in the table.

#### D32 – The menu never stands over a view, sheet or dialog opened from it
Source: Phone test 2026-12-16, session finding (on build c18bc1598 the menu's action row stood undimmed over the scrim of the opened dialog); D10 (what the actions open).
Given: edit mode, "Gewicht" selected with its menu open.
| I tap in the menu  | While it is open, the menu of "Gewicht" … |
| ------------------ | ----------------------------------------- |
| "Ansicht"          | is not seen; the view covers it           |
| "Einstellungen"    | is not seen above the sheet or its scrim  |
| "Stapel erstellen" | is not seen above the sheet or its scrim  |
Then: the view or sheet and its darkening lie over the whole dashboard, menu included; no part of the menu (title, "x", arrow, actions) stands above them.
When: I close the view or sheet.
Then: "Gewicht" is still selected; whether its menu is open again is not decided here.
Not: the menu or its action row drawn above a sheet, a dialog, or the darkened page of "Ansicht".

#### D33 – The labels of the menu's actions never touch
Source: Phone test 2026-12-16, session finding (on build c18bc1598 the four labels nearly touched); D10 (the actions).
Given: edit mode, "Gewicht" 2×1 selected, so the menu shows four actions: "Ansicht", "Einstellungen", "Stapel erstellen", "Ausblenden"; the same with "Zum Stapel" in place of "Stapel erstellen".
| Grid width | Text size        | Labels                                  |
| ---------- | ---------------- | --------------------------------------- |
| 288 dp     | normal           | no two neighbouring labels touch        |
| 288 dp     | largest the app allows | no two neighbouring labels touch or overlap |
| 412 dp     | normal           | no two neighbouring labels touch        |
Whether a label wraps, shrinks or ends in "…" is the builder's choice.
Not: a label running into its neighbour or under its neighbour's icon.
Phone only: whether the row still reads well with large text.

#### D34 – A tile's outline never covers its content
Source: Phone test 2026-12-16, session finding (on build c18bc1598, in edit mode the outline of "Essensliste" cut into the kcal numbers and units at its right edge); D10 (the thin outline in edit mode).
Given: edit mode is on.
| Tile                             | Its outline and, when selected, its frame … |
| -------------------------------- | ------------------------------------------- |
| Essensliste, view "Liste", with entries | lie outside its kcal numbers and units |
| Essensliste, view "Balken", with entries | lie on the box of its card (M53), outside its macro lines, bar numbers, images and arrows |
| any other tile, any view and size | lie outside its text, numbers and symbols  |
| a tile without background (D31)  | lie outside its content                     |
Not: the outline or frame drawn over a letter, a number, a unit or a symbol of the tile, or cutting it.
Exception (proposal 2026-12-29, user may object): the round arrow of the budget card sits on the card's edge (B1), so the outline crosses the lower part of its circle; the arrow sign itself stays clear.
Changed 2026-12-19: the row "Essensliste" is split by view; the row for "Balken" is new. Source: #1015 step 2, M25.
Phone only: fine edges on the phone.

#### D13 – In edit mode a tap inside a tile only selects it
Source: Prototype only.
Given: edit mode is on.
When: I tap the arrow (B1) or "Training" on the budget card, or a control inside any other tile.
Then: that tile is selected (D12); the card does not open and the day type does not change.

**Group: moving and resizing**

#### D14 – Moving a tile
Source: User 2026-12-15/16 (goal: move mode); Prototype, seen.
Given: edit mode, layout Tagesbudget, Wochenbudget, Schritte, Gewicht.
When: I hold "Gewicht" briefly and drag it up over "Wochenbudget".
Then: "Gewicht" follows the finger, the other tiles make room, and when I let go it stands between "Tagesbudget" and "Wochenbudget".
And: the new order stays after "Fertig" and after a restart.
When: while dragging, the finger rests near the top or bottom edge of the page.
Then: the page scrolls along.

#### D15 – Two small tiles can stand one under the other
Source: User 2026-12-15/16 ("zwei kleine kacheln sollen auch untereinander möglich sein, derzeit kann ich kleine nur nebeneinander plazieren"); Session decision 2026-12-16 (the column where a small tile was dropped is stored with the layout); Prototype, seen ("kleine Kachel per Ziehen unter eine andere (bleibt nach Neustart)").
Given: edit mode, "Gewicht" 2×1 in the left half and "Kalorien" 2×1 in the right half of one row.
When: I drag "Kalorien" below "Gewicht" and let go in the left half.
Then: "Kalorien" stands in the left half directly under "Gewicht"; the right half beside them stays empty.
And: after "Fertig" and after a restart of the app, "Kalorien" still stands under "Gewicht".
| I let go of a 2×1 tile with the finger … | It stands in the … |
| ---------------------------------------- | ------------------ |
| in the left half                         | left half          |
| in the right half                        | right half         |

#### D16 – Resizing by any of the four corners
Source: User 2026-12-15/16 ("die resize ecke ist schwer zu treffen"); Prototype, seen ("Rahmen mit vier Größen-Ecken").
Given: edit mode, "Gewicht" 2×1 selected (it offers 1×1, 2×1, 2×2 and 4×1).
When: I drag any of the four thick corners outward or inward.
Then: the opposite corner stays put and the tile snaps to the offered size nearest to the span; it never takes a size it does not offer.
And: a finger that lands a little beside a corner, outside the frame, still grabs it.
And: a tile that offers one size (Tagesbudget, Wochenbudget, Schritte, Essensliste) has no thick corners and does not resize.
Not decided: resizing the bottom tile of a stack to a size a tile on the stack does not offer.
Phone only: whether the corners are easy to hit.

**Group: adding and hiding**

#### D17 – The "+" tile stands at the end in edit mode
Source: User 2026-12-15/16 ("im bearbeiten modus soll das + unten als kachel angezeigt werden und wenn man drauf drückt wird dort die ausgewählte kachel plaziert"; "eine kachel „+" mit rahmen soll immer im bearbeiten modus stehen"); Accepted 2026-12-16 (after adding a tile the "+" tile scrolls back into view); Prototype, seen (the sheet and its two headings).
Given: edit mode is on.
Then: after the last tile stands an empty tile with a frame and a "+" in its middle, also when no tile is hidden.
When: I tap it.
Then: a sheet "Kachel hinzufügen" lists the hidden tiles, under "Hauptkacheln" (Tagesbudget, Essensliste) and "Zusatzkacheln" (all others); a heading without tiles is not shown.
When: I pick "Gewicht".
Then: the sheet closes, "Gewicht" stands at the end of the dashboard where the "+" tile was, at its default size, and the "+" tile stands after it, in view.
Outside edit mode the "+" tile is not shown.

#### D18 – Without any tile, a big "Kachel hinzufügen" stands in the middle
Source: User 2026-12-15/16 ("wenn alle kacheln entfernt wordern dann soll dieses kachel+ symbol was oben rechts ist in der mitte groß gezeichnet werden. mit „kachel hinzufügen" oder sowas"); Proposal 2026-12-16 (the words "Kachel hinzufügen", the same as the sheet's heading).
Given: I hid every tile and tapped "Fertig".
Then: in the middle of the dashboard stands a big tile symbol with "Kachel hinzufügen" under it.
When: I tap it.
Then: edit mode starts and the sheet of D17 opens.
In edit mode the big symbol is not shown; the "+" tile of D17 stands there instead.
The big symbol also stands when the layout holds tiles but outside edit mode none is drawn, because each is a tile with nothing to show (for example only the week tile with mode "Aus", or only the steps tile on a coming day); a tap on it works as above. Source: PR review 2026-12-19, bug (the user was stuck: nothing to hold).

#### D19 – "Ausblenden" hides the tile at once
Source: User 2026-12-15/16 ("„ausblenden" soll nicht ausgegraut sein"); Prototype, seen ("Kachel ist sofort weg, ohne Rückfrage und ohne „Rückgängig"").
Given: edit mode, "Gewicht" selected.
When: I tap "Ausblenden".
Then: "Gewicht" is gone at once, without a question; the tiles after it move up; it is listed in "Kachel hinzufügen" (D17).
And: hiding "Wochenbudget" does not change the mode (K2), and hiding "Schritte" does not change the setting "Schritte im Tagebuch". What happens when that mode or setting is switched on again while the tile is hidden is open (D-Q2).
Stacks: D23.

**Group: stacks**

#### D20 – Making a stack
Source: User 2026-12-15/16 ("stapel haben eine swipe möglichkeit. ich will auch stapel haben"; making a stack like on a phone's home screen); Accepted 2026-12-16 (the list is headed "Stapel erstellen" for a single tile and "Zum Stapel" for a stack, and also offers tiles the dashboard shows); Prototype, seen ("Stapel Schritte + Woche anlegen").
Given: edit mode, "Schritte" (4×1) selected, no stack yet; "Wochenbudget" (4×1) shown; "Kalorien" (offers 4×1) hidden; "Tagesart" (offers no 4×1) hidden.
When: I tap "Stapel erstellen".
Then: a sheet headed "Stapel erstellen" lists the tiles that offer 4×1, shown and hidden ones: "Wochenbudget", "Kalorien", and the other hidden tiles that offer 4×1.
And: it does not list "Tagesbudget", "Essensliste", "Tagesart", or a shown tile that carries a stack itself.
When: I pick "Wochenbudget".
Then: "Wochenbudget" leaves its own place and lies on "Schritte" as the last tile of the stack; "Schritte" stays in front.
When: I open the stack's menu again.
Then: its action reads "Zum Stapel", and the sheet it opens is headed "Zum Stapel"; a picked tile goes last on the stack.
And: "Tagesbudget" and "Essensliste" never offer a stack action (they set their own height); neither does a tile whose size no other tile offers.

#### D21 – A stack swipes, with dots below
Source: User 2026-12-15/16 ("stapel haben eine swipe möglichkeit", "mit einem indikator unten"); Prototype, seen ("wischen im und außerhalb des Bearbeiten-Modus, Tag blättert dabei nicht").
Given: a stack "Schritte" + "Wochenbudget", "Schritte" in front.
Then: at the bottom of the tile stand two dots; the first is marked.
When: I swipe the stack sideways, in edit mode or outside it.
Then: "Wochenbudget" is in front and the second dot is marked; the diary still shows the same day.
And: the dots stand clear of the front tile's last line of content.
Phone only: whether the dots stand clear on every tile and size.

#### D22 – Each tile of a stack keeps its own view; a tile lying on a stack offers no sizes
Source: Accepted 2026-12-16 ("each stacked tile keeps its own view (display mode)"; "sizes are not offered for a tile inside a stack").
Given: a 2×1 stack "Gewicht" (view "Zahl", bottom tile) + "Kalorien" (view "Ring"), "Kalorien" in front and selected.
When: I tap "Ansicht".
Then: it offers the views of "Kalorien" and no sizes.
When: I pick "Balken".
Then: "Kalorien" shows "Balken"; "Gewicht" still shows "Zahl" when I swipe back.
And: both keep their views after "Fertig" and after a restart.
When: "Gewicht" (the bottom tile) is in front and selected.
Then: "Ansicht" offers its views and its sizes.

#### D23 – "Ausblenden" on a stack takes only the tile in front
Source: Accepted 2026-12-16 ("Ausblenden takes only the tile in front off a stack, and when it is the bottom tile the next one takes its place and stays selected").
| Stack (bottom first)      | In front | After "Ausblenden"                                       | Selected afterwards |
| ------------------------- | -------- | -------------------------------------------------------- | ------------------- |
| Schritte, Woche, Kalorien | Woche    | stack Schritte, Kalorien; Woche hidden                   | the stack           |
| Schritte, Woche, Kalorien | Schritte | stack Woche, Kalorien in the same place; Schritte hidden | Woche               |
| Schritte, Woche           | Woche    | Schritte alone, no dots; Woche hidden                    | Schritte            |
| Schritte, Woche           | Schritte | Woche alone in the same place, no dots; Schritte hidden  | Woche               |
Each hidden tile is listed in "Kachel hinzufügen" afterwards.
Not: the whole stack goes.

#### D24 – A stack keeps its front tile when edit mode ends
Source: Accepted 2026-12-16 ("a stack keeps its front tile when edit mode ends").
Given: edit mode, a stack with "Wochenbudget" in front.
When: I tap "Fertig".
Then: the stack still shows "Wochenbudget".

**Group: sizes**

#### D25 – One size standard: week and steps are 4×1
Source: User 2026-12-15/16 ("schritte und wochenbilanz haben die gleiche größe. wieso kann man sie nicht stapeln?"; "es braucht einen standard an den sich alle kacheln halten was größe angeht"; "mach es 4x1 aber senk die 1 höhe"); Session decision 2026-12-16 (the size 3×1 added during the prototype is removed again); Prototype, seen (the cards scaled into their place).
| Tile              | Sizes it offers |
| ----------------- | --------------- |
| Wochenbudget | 4×1 only        |
| Schritte          | 4×1 only        |
So "Wochenbudget" and "Schritte" can lie on one stack (D20), also with every other tile that offers 4×1.
No tile offers 3×1.
Changed 2026-12-16: the lower row holds only for a row that a 4×1 tile fills (was open as D-Q1). Source: Proposal 2026-12-16 (orchestrator decision, reversible; user may object). Reason: with the lower row on all tiles, the macros tile "Zahlen" 2×1 lost its letters E, K and F on narrow phones (grid 288–328 dp wide).
| A grid row holding …                         | Row height                            |
| -------------------------------------------- | ------------------------------------- |
| a 4×1 tile (also a 4×1 stack)                | 0.8 of a cell's width                 |
| 1×1 or 2×1 tiles                             | one cell's width (square), as before  |
| part of a 2×2 or 4×2 tile                    | one cell's width (square), as before  |
Example: on a 288 dp wide grid, "Nährwerte" 2×1 in view "Zahlen" shows F, K and E with their grams, as before this feature.
When the week card or the steps card needs more height than its 4×1 place, it is scaled down to fit inside it, never cut off.
Phone only: whether the week strip and the steps card read well at this height.

#### D26 – A one-row full-width number tile shows its caption beside the number
Source: Accepted 2026-12-16 ("a one-row full-width number tile too low for a caption line shows the caption beside the number (Kalorien 4x1 „kcal übrig"), a half-width one drops it").
Example: 900 kcal left, view "Zahl".
| Tile                 | Shows                                       |
| -------------------- | ------------------------------------------- |
| Kalorien 4×1, "Zahl" | "900" with "kcal übrig" beside it, one line |
| Kalorien 2×1, "Zahl" | "900" without a caption                     |
Not: a caption cut off with "…" beside the number on a half-width tile.
Phone only: large text sizes.

#### D29 – Macros "Balken" at 4×1 draws its bars without overlap in the lower row
Source: Proposal 2026-12-16 (orchestrator decision, reversible; user may object); D25 (the lower 4×1 row).
Given: "Nährwerte" at 4×1 in view "Balken", on a grid 288 dp wide or wider.
Then: it shows the three bars with their names and grams, as before this feature, only lower.
Not: a bar, a name or a gram number overlaps another or is cut off.
Phone only: large text sizes.

#### D30 – Macros "Zahlen" and Mahlzeiten "Liste" at 4×1 keep their content in the lower row
Source: Proposal 2026-12-16 (orchestrator decision, reversible; user may object); D25 (the lower 4×1 row).
Given: a grid 288 dp wide or wider.
| Tile at 4×1                | Shows, as before this feature, only lower           |
| -------------------------- | --------------------------------------------------- |
| "Nährwerte", view "Zahlen" | the letters F, K and E, each with its grams         |
| "Mahlzeiten", view "Liste" | each meal's name with its kcal number, readable     |
Not: a letter, a name or a number is dropped or cut off.
No earlier criterion in this file fixes what these tiles show; "as before this feature" means the content master showed at 4×1.
Changed 2026-12-16: the user accepts this proposal, so it is no longer open. On narrow phones (grids 288–328 dp wide) both tiles keep their names and numbers in the lower row; the numbers may be small there. Source: User 2026-12-16, phone test ("nehme ich so hin").
How the three values of "Zahlen" share the width: D35.
Phone only: large text sizes; how small the numbers get on a 288 dp grid.

#### D35 – Macros "Zahlen" at 4×1 spreads its three values over the tile's width
Source: Phone test 2026-12-16, session finding (on build c18bc1598 the three values stood packed at the left and the right third of the tile was empty); D30.
Given: "Nährwerte" at 4×1 in view "Zahlen".
Then: F, K and E with their grams stand spread over the whole width of the tile, from its left part to its right part, in this order (order changed 2026-12-24, K75).
| Grid width | Values                                             |
| ---------- | -------------------------------------------------- |
| 288 dp     | F, K, E spread over the width, none cut off (D30)  |
| 412 dp     | F, K, E spread over the width                      |
Not: the three values packed at one side with an empty third of the tile beside them.
Whether they spread as equal columns or with equal gaps is the builder's choice.

**Group: the tiles' own settings**

#### D27 – "Einstellungen" opens the tile's old settings
Source: User 2026-12-15/16 (goal: one uniform menu); Prototype only (the headings, the missing line, the tile shown by its name).
Changes K1, K2, K3, K4.
| Tile              | "Einstellungen" opens a sheet headed | With                                                                                    |
| ----------------- | ------------------------------------ | --------------------------------------------------------------------------------------- |
| Tagesbudget       | Tagesbudget                          | the budget card's settings, as before                                                   |
| Wochenbudget | Wochenbudget                    | the three modes of K2 with their lines, without "Später ändern: in den Einstellungen."  |
| Schritte          | Schritte                             | the steps settings, as before                                                           |
| any other tile but "Essensliste", e.g. Gewicht | the tile's name, e.g. Gewicht | only the switch "Hintergrund" (D31)                                       |
Every sheet in this table also holds the switch "Hintergrund" (D31), below the tile's own settings.
Changed 2026-12-16: before, only the first three rows existed. Source: Session decision 2026-12-16, not yet confirmed by the user (every tile offers it); Proposal 2026-12-16, user may object (the switch below the own settings).
Picking a mode there works as in K3 and K4: the sheet closes and the mode is set.
Given: the week tile is shown, mode "Nur anzeigen".
When: I pick "Aus" in its settings.
Then: outside edit mode the week tile takes no room (K3); in edit mode it keeps its place and shows only its symbol and the name "Wochenbudget", muted, so its menu stays in reach.
The same holds for the steps tile with "Schritte im Tagebuch" off.

#### D31 – A tile's background can be switched off
Source: User 2026-12-16 ("wir brauchen eine option um den hintergrudn abzuschalten vom widget. zum beispiel möchte ich dass wochenasicht keinen rahmen/hintergrund hat und sich der ui anschmiegt, dann setze ich es in den einstellungen"); Session decision 2026-12-16, not yet confirmed by the user (every tile offers it; the label "Hintergrund", on by default; stored per tile with the layout, also for a tile lying on a stack; outline and frame stay in edit mode; "Zurücksetzen" switches every background on; content size and place do not change, replaced 2026-12-16, see below); Proposal 2026-12-16, user may object (the switch acts at once and the sheet stays open; a tile with nothing to show follows the switch in edit mode); the build (the food list has no background of its own, so it offers no switch).
Background = the tile's card colour and its border.
Given: edit mode, "Wochenbudget" selected, mode "Nur anzeigen", with a run.
When: I tap "Einstellungen".
Then: its sheet (D27) holds a switch "Hintergrund", switched on.
When: I switch "Hintergrund" off.
Then: at once the week tile shows only the strip of day fields (K14) standing directly on the page, without card colour and border; the sheet stays open.
And: the strip runs from the tile's left edge to its right edge, in line with the page's other content; the inner side padding that only made room for the card's edge is gone.
Changed 2026-12-16: before, the content kept the same size and place as with background (Session decision 2026-12-16). The user replaced that: with the background off, the tile's content uses the tile's whole width. Source: User 2026-12-16 ("achja, wenn hintergrund deaktivert ist soll die kachel die ganze breite ausnutzen"); Session decision 2026-12-16, not yet confirmed by the user (the height of the tile and of its row do not change; only the side padding goes, the padding at top and bottom stays; the edit-mode outline and frame, see "Edit mode" below).
| Background | Content of the week tile                        | Height of tile and row | Top and bottom padding |
| ---------- | ----------------------------------------------- | ---------------------- | ---------------------- |
| on         | inside the card, with the same side padding as the budget card (D36) | as with background     | as with background     |
| off        | from the tile's left edge to its right edge     | unchanged              | unchanged              |
The same holds for every tile with the switch: with the background off, its content uses the tile's whole width.
And: after "Fertig" and after a restart of the app the week tile is still without background.
| Tile                               | "Hintergrund" in its settings | Default |
| ---------------------------------- | ----------------------------- | ------- |
| Wochenbudget                  | yes                           | on      |
| Schritte                           | yes                           | on      |
| Gewicht, Kalorien, Nährwerte, …    | yes                           | on      |
| Tagesbudget                        | yes; the gold card keeps its gold without background | on |
| Essensliste                        | no (in "Liste" it has no background; in "Balken" its card always shows, M53) | –       |
Every tile keeps its own switch; in a layout saved before this feature every tile has its background.
Stacks: given a stack "Schritte" + "Wochenbudget", "Wochenbudget" in front and selected.
When: I switch its "Hintergrund" off.
Then: only "Wochenbudget" is without background; when I swipe to "Schritte" it has its background; both stay so after "Fertig" and after a restart.
The switch stays per tile also inside a stack, although a stack of one tile with and one without background looks uneven. Source: Session decision 2026-12-16, not yet confirmed by the user (phone test 2026-12-16).
Gold card: when "Tagesbudget" reaches its goal and turns into the gold card (holo gold budget card), it keeps its gold also with "Hintergrund" off; the switch takes away only the plain card colour and border. Source: Proposal 2026-12-16, orchestrator decision, user may object (D-Q5 closed).
Edit mode: a tile without background still has the thin outline of D10, and when selected the frame, so I can find, tap and hold it. The outline never covers or cuts content (D34):
| Tile                                                        | Edit-mode outline                       |
| ----------------------------------------------------------- | --------------------------------------- |
| content runs to its edge (background off, or "Essensliste" in "Liste") | drawn a little outside the tile's box   |
| "Essensliste" in "Balken" (its card, M53)                   | on the tile's box, as for a tile with a card |
| any other tile                                              | on the tile's box                       |
The selection frame always stays outside the outline.
Changed 2026-12-16: before, outline and frame kept the tile's box also when the content ran to its edges, which went against D34. Source: Session decision 2026-12-16 to settle D31 against D34, not yet confirmed by the user.
Changed 2026-12-22: "Essensliste" in "Balken" now stands in a card (M53), so its outline lies on the tile's box; only "Essensliste" in "Liste" runs to its edge. It still has no switch "Hintergrund". Source: User 2026-12-22, mock E ("e gefällt mir."); Session decision 2026-12-22, not yet confirmed by the user.
A tile with nothing to show (D27) in edit mode shows its symbol and name without background when its switch is off.
When: I tap "Zurücksetzen" (D7).
Then: every tile has its background again.
Whether a hidden tile keeps its switch when it is shown again is open (D-Q4).
Not: the switch changes the tile's size, its height, its view, or what its content shows; it changes only the background and the side padding.
Phone only: whether a tile without background "sich der UI anschmiegt"; whether a mixed stack looks too uneven.
Changed 2026-12-17: the row "on" of the week tile's table said "with the card's side padding"; that padding now equals the budget card's (D36). Source: User 2026-12-17, phone test.

#### D36 – With background, the week tile has the budget card's side padding
Source: User 2026-12-17, phone test ("die ränder der wochenbalance sind größer als die von tageswidget kann es sein? also das padding"; on build 1350a50c7 the week tile's strip started about 29 dp from its card's edge, the budget card's content about 20 dp); D31 (the side padding with background on).
Changes D31 (row "on" of the week tile's table).
Given: "Tagesbudget" and "Wochenbudget" both shown at full width, both with "Hintergrund" on, mode "Nur anzeigen" with a run.
Then: the gap between the card's left edge and the first day field of the week strip is the same as the gap between the budget card's left edge and its content; the same holds on the right side.
And: so the contents of both cards line up, left and right, one under the other.
| Week tile                                             | Its side padding on screen          |
| ----------------------------------------------------- | ----------------------------------- |
| alone, background on                                  | the same as the budget card's       |
| in front of a stack, background on                    | the same as the budget card's       |
| scaled down to fit its 4×1 place (D25)                | the same as the budget card's, as measured on screen |
| background off                                        | none (D31)                          |
Not: the week tile's content starting further in than the budget card's.
Top and bottom padding are not changed by this criterion.

**Group: back key**

#### D28 – The back key ends edit mode
Source: Proposal 2026-12-16 (it does what "Fertig" does, as a phone's home screen leaves its edit mode), user may object.
Given: edit mode is on.
When: I press the phone's back key or make the back gesture.
Then: edit mode ends as with "Fertig" (D6); the app stays open on the diary.

Open questions for the user (#1061):

- **D-Q1** (D25): Closed 2026-12-16: only rows that a 4×1 tile fills are
  lower; all other rows keep the square height (D25). Source: Proposal
  2026-12-16 (orchestrator decision, reversible; user may object).
- **D-Q2** (D19, K3, K4): Du blendest die Wochenkachel aus und stellst
  danach in den Einstellungen „Anzeigen" ein. Kommt die Kachel von selbst
  zurück, oder bleibt sie weg, bis du sie über „+" holst? The same for
  "Schritte im Tagebuch". The prototype: it stays hidden.
- **D-Q3** (D7): „Zurücksetzen" setzt deine Anordnung samt Stapeln sofort
  zurück. Soll vorher eine Rückfrage kommen? The prototype: no question.
- **D-Q4** (D31): Du schaltest bei „Gewicht" den Hintergrund aus, blendest
  die Kachel aus und holst sie später über „+" zurück. Kommt sie ohne
  Hintergrund zurück? Pick of the criteria step: ja, ohne Hintergrund.
- **D-Q5** (D31): Closed 2026-12-16: the gold card keeps its gold with
  "Hintergrund" off (D31). Source: Proposal 2026-12-16, orchestrator
  decision, user may object.
- The open 4×1 question (D30, macros "Zahlen" and Mahlzeiten "Liste" on
  288–328 dp grids): Closed 2026-12-16: names and numbers stay, the numbers
  may be small. Source: User 2026-12-16, phone test ("nehme ich so hin").

D37 (Look): the tile edit bar is opaque like the home bar: the whole box of the bar (beside the card and below it down to the screen edge) is filled with the page's paper colour so no tile shows beside or below it, and above the bar the page fades softly over 40 dp (home K20 applies to the edit bar too; the home bar itself has its frame, home K24, since 2026-12-28). Source: proposal 2026-12-17 by the orchestrator, user may object; follows the user's choice of 2026-12-17 for the home bar ("deckend lassen wie jetzt").

D38 (Look): in edit mode the content of an edge-to-edge tile (a tile whose content runs to its edge: "Essensliste", or a tile with "Hintergrund" off, D31) keeps a clear gap to the inner edge of its outline on the left and on the right: at least 8 dp, so no letter, number, unit or image touches or looks cut by it; the outline stays fully on screen (the page margin is about 16 dp); the same holds for the thicker selection outline of a selected tile and for a stack of such tiles; a tile with a card keeps its outline as it is. This sharpens the row "drawn a little outside the tile's box" of D31 and D34. Source: User 2026-12-19, phone finding ("hä, die zahlen ragen doch drüber?", then "es ist kosmetisch, also direkt beheben"); the 8 dp are a proposal 2026-12-19, user may object.
Changed 2026-12-22: "Essensliste" is an edge-to-edge tile only in the view "Liste"; in "Balken" it has a card (M53) and keeps its outline like a tile with a card (M25). This replaces the line of 2026-12-19 that said D38 holds in every view of "Essensliste". Source: User 2026-12-22, mock E; Session decision 2026-12-22, not yet confirmed by the user.

D39 (Look): The first tile stands as close under the page header as the tiles stand to each other: from the lower edge of the header bar to the first tile it is the same gap as between two tiles below each other. This holds on every day, for every tile in the first place ("Essensliste" in "Balken" also keeps its own air there, M19), with "Hintergrund" on or off (D31), with the details open or closed, and at large text. With a notice card above the tiles (weight, 7-Tage-Rückblick) that card keeps a small gap to the header bar and has the gap between two tiles below it. In edit mode there is more room above the first tile, so that the hint line (D9) shows whole at normal text size; the room comes when the finger lets go of the tile it held, so no tile moves under a resting finger (D4), and stays until "Fertig", so no tile moves when a menu opens or the hint goes (D11). Source: User 2026-12-28, "wieso ist so viel raum zwischen kalender ind tageswidget in tagebuch?"; the room in edit mode: proposal 2026-12-28, user may object.
K52 (Look): The button on the weight card that asks for today's weight reads "Jetzt eintragen" (not "JETZT TRACKEN"). Source: proposal 2026-12-17 (pattern "Gewicht eintragen"), user may object.
K53 (Look): The budget card names the carbs "Kohlenh." (the short form stays; the same label shows in the settings colour strip and preview). Source: proposal 2026-12-17; changed by User 2026-12-19, "ja lass die abkürzung".
K54 (Look): In the food pick menu under "Essen" the entry that estimates a meal with the AI reads "Mit KI schätzen"; its description stays "Beschreib eine Mahlzeit, die KI schätzt sie". Source: User 2026-12-17, "passt so".
K55 (Look): The dashboard tile of the macros is called "Nährwerte" (not "Makros"), and the tile of the calculated consumption is called "Verbrauch" (not "Verbrauch (TDEE)"). Source: User 2026-12-17, "passt so" (Nährwerte); "es ist ja der berechnete Verbrauch" (Verbrauch, short because the tile is small).
K56 (Look): The weekly check-in and the goal texts use plain German: "Run" is "Abschnitt" ("Abschnitt 8 · …", "7-Tage-Abschnitt"), "TDEE" is "Berechneter Verbrauch", "Check-in" is "7-Tage-Rückblick" (on buttons "Rückblick", for example "Rückblick wiederholen"), "Makros" is "Nährwerte" ("Kohlenh." on the budget card stays short, see K53). Source: User 2026-12-17, "Abschnitt", "passt so"; "7-Tage-Rückblick"; "es ist ja der berechnete Verbrauch".
K57 (Look): On the budget card the carbs label shows exactly "Kohlenh.", neither cut off with "…" nor clipped, and stands cleanly beside "Eiweiß" and "Fett" with their gram values, also with three-digit grams such as "165 g", at phone widths 360 and 411 dp and text sizes 1.0 and 1.3. Source: User 2026-12-19, "ja lass die abkürzung" (phone test: the long word showed "Kohlenhyd…").
K58 (Look): The title of the 7-day review step reads "Abschnitt geschafft" (not "Woche geschafft") in German; English stays as it is. Source: User 2026-12-19, "Abschnitt wäre da besser".

## Lange Namen ganz zeigen (#1061, #1062, look fixes)

K59 (Look): In the diary's list of entries (eaten, planned, merged and the
foods of a combined entry), a long food name shows in full over as many lines
as it needs, wrapping between words, with no "…". The kcal and the amount on
the right stay whole, each on one line. When space is short, the name gives
way, not the kcal. This holds at text size 100 %, 130 % and 200 % on a
phone 360 wide. Source: User 2026-12-17, "A: ganz zeigen".
Only an amount that is wider than the whole row is the exception to "on one line":
it wraps between its words, with number and unit always together, and it is
never cut. Changed 2026-12-22, source: Session decision 2026-12-22, not yet
confirmed by the user (review round 9).
Changed 2026-12-28 (K152, K153): the kcal stand in the bar under the image
(core widgets L5 keeps them whole); at the right only the amount stays
whole.

K60 (Look): In "Aus Vorrat essen", the title of a food and its subtitle (the
brand, or "x von y Portionen") show in full over as many lines as they need,
with no "…". This holds at text size 100 %, 130 % and 200 % on a phone 360
wide. Source: User 2026-12-17, "A: ganz zeigen".

K61 (Look): The meal heading in the diary ("Frühstück" and the others) shows
in full over as many lines as it needs, with no "…"; the kcal on the right of
the heading stay whole on one line. This holds at text size 100 %, 130 % and
200 % on a phone 360 wide. Source: User 2026-12-17, "A: ganz zeigen".

Fett über 56 g bei großer Schrift bleibt so; Zahl und Einheit stehen
zusammen. Source: proposal 2026-12-17, user may object.

## Rückfrage vor Datenverlust (gemeinsame Regel)

Criteria for "Rückfrage vor Datenverlust" (Issue: #1091), added
2026-12-17: the app asks with the confirm dialog of #1040
(`lib/core/widgets/CRITERIA.md` C6–C11; until 2026-12-19 the choice
sheet C1–C5) before a deed that takes away saved data, and before an editor with
typed, unsaved input closes. This section
holds the shared rule (RA1–RA6) and the session decisions (E21–E33) for
every feature; it stands in the diary file because the diary has the most
sites. Each site has its own criterion in its feature's CRITERIA.md (table
below); the diary's own sites are in the next section, „Rückfrage vor
Datenverlust (Issue: #1091)“. The #1040 scope ("no other sheet moves to
the blocks", Decision Scope in `lib/core/widgets/CRITERIA.md`) is about
#1040; this issue moves the sites below to the confirm dialog.

Sources and their short names:

- **Funde** (phone tests and the orchestrator tally, 6 mentions): Tagebuch
  „Aus Plan entfernen“ deletes at once; Kochbuch recipe delete at once (the
  trash next to the pencil); prepared meal „Auflösen“ at once (2×);
  Kochmodus „Verwerfen“ without asking (#980 phone test 2026-12-17).
  Related tally, 2 mentions: X/Zurück drops typed input without asking
  (Produkteditor, Schnelleintrag). Issue comments: #1061 („Aus Plan
  entfernen … löscht sofort“; „Schnelleintrag mit Name und 100 kcal: X
  schließt ohne Rückfrage, die Eingabe ist verloren“), #1062 („Auflösen löst
  die Mahlzeit sofort auf, ohne Rückfrage“; „Zurück und X schließen den
  Editor ohne Rückfrage, obwohl Name, Fotos und Nährwerte ausgefüllt sind“;
  „Produkt erstellen: Zurück schließt das ausgefüllte Formular ohne
  Nachfrage“), #323 („Rezeptseite … Mülleimer … löscht das Rezept sofort
  ohne Rückfrage“; „Kochen verwerfen geht ohne Rückfrage“).
- **Decision A** (user, 2026-12-17, „a“): before any deed that takes away
  saved data, ask with the choice sheet of #1040 (C1–C5): the question as
  title, one red row named after the deed with one sentence of what
  happens, no „Abbrechen“, X/scrim/back = nothing happens. The existing
  „Rückgängig“ snackbar stays where it exists today; the snackbar itself
  (look, place, 4 s) does not change.
  Changed 2026-12-28 (User, #1021): its look and place follow core/widgets SB1 to SB8; its time and undo stay as they were.
  Changed 2026-12-19 by Decision
  Dialog: the look of the question.
- **Decision Eingabe** (user, 2026-12-17, „Ja, mit dazu“): X/Zurück in an
  editor with typed, unsaved input also asks first, with the same choice
  sheet. Changed 2026-12-19 by Decision Dialog: the same confirm dialog.
- **Decision Dialog** (user, 2026-12-19, phone test): „mach eine normale
  abfrage daraus“, „wills ich A haben bei dialog“ (board „Bestätigen A2“ of
  the #1040 canvas): the question is the confirm dialog of
  `lib/core/widgets/CRITERIA.md` C6–C11, a dialog in the middle with the
  question as title, one sentence, the deed button on the left (grey with
  red text, named after the deed) and the safe button on the right (filled).
  „x ist gleiches wie behalten, dann brauchen wir X nicht mehr“: no X; scrim
  and back act like the safe button. „passt so“ on the safe labels:
  „Behalten“ for questions that delete, remove, unbundle, reset or discard
  something saved; „Weiter bearbeiten“ for the leave guard on unsaved input
  („… verwerfen?“). Titles, deed labels and sentences stay as they are.
- **Session 2026-12-17** (the user may object; E21–E24 below): sites that
  already ask stay as they are; small draft-only removals inside an open
  editor do not ask; nothing in `lib/features/scanner/` changes.
- **Proposal 2026-12-17**: a small gap settled while writing, listed under
  "Von der Session entschieden" below (E25 and on); the user may object.
  The question titles and sentences of the sites are proposals too; the
  deed button names are the button labels of today.

| Site                                                  | Feature file       | Criterion | Safe button (Decision Dialog) |
| ----------------------------------------------------- | ------------------ | --------- | ----------------------------- |
| Kochbuch: "Entfernen" (long press, recipe page)       | cookbook_new       | D1        | "Behalten"                    |
| Tagebuch: "Aus Plan entfernen" (no question since 2026-12-29, user) | diary | D1 | none, "Rückgängig" |
| Tagebuch: "Eintrag entfernen"                         | diary              | D2        | "Behalten"                    |
| Tagebuch: tiles "Zurücksetzen"                        | diary              | D3        | "Behalten"                    |
| Tagebuch: meal shares and times "Zurücksetzen"        | diary              | D4        | "Behalten"                    |
| Tagebuch: Schnelleintrag, leaving with input          | diary              | D5        | "Weiter bearbeiten"           |
| Tagebuch: entry details, leaving a changed amount     | diary              | D6        | "Weiter bearbeiten"           |
| Kochmodus: "Verwerfen"                                | kochmodus          | D1        | "Behalten"                    |
| Utensilien: "Utensil löschen"                         | kitchen_utensils   | D1        | "Behalten"                    |
| Utensilien: utensil sheet, leaving with input         | kitchen_utensils   | D2        | "Weiter bearbeiten"           |
| Vorrat: meal "Auflösen"                               | inventory          | K60       | "Behalten"                    |
| Vorrat: meal editor, leaving with input               | inventory          | K61       | "Weiter bearbeiten"           |
| Vorrat: "Aussortieren", everything (added 2026-12-21, #1041) | inventory   | K72, K73  | "Behalten"                    |
| Vorrat: meal "Wegwerfen", all portions (added 2026-12-21, #1041) | inventory | K76     | "Behalten"                    |
| Einkauf: "Von der Liste nehmen"                       | shoppinglist       | K96       | "Behalten"                    |
| Produkteditor, leaving with input                     | product_search_hub | K7        | "Weiter bearbeiten"           |
| KI-Produktsuche, leaving with input                   | product_search_hub | K8        | "Weiter bearbeiten"           |
| Fortschritt: weighing "Löschen"                       | progress           | D1        | "Behalten"                    |
| Fortschritt: "Gewicht bearbeiten", leaving with changes | progress         | D2        | "Weiter bearbeiten"           |

Not covered here: the Vorrat add page ("Zum Vorrat hinzufügen") has no
typed input, only a package count (E29); the Belegzeile „Löschen“ and
everything else in `lib/features/scanner/` (E24); the guest „Abmelden“
without a question (E23).

#### RA1 – A deed that takes away saved data asks first
Source: Decision A; Funde. Changed 2026-12-19: Decision Dialog (the look).
Given: a deed of a site above, e.g. "Entfernen" on the recipe
"Linsensuppe".
When: I tap it.
Then: the confirm dialog opens (C6): its title is the question, below it
one sentence of what then happens; the deed button on the left carries the
label of the button I tapped, grey with red text (C7, C8); the safe button
on the right reads "Behalten" (C10).
And: nothing is deleted or changed while the dialog is open.
Must not: the deed runs at once; a sheet from below; an X; a button "OK",
"Ja", "Nein" or "Abbrechen"; a third button.

#### RA2 – The deed button runs the deed, every other way out changes nothing
Source: Decision A; proposal 2026-12-17 for the page below (E25). Changed
2026-12-19: Decision Dialog (C9: no X; scrim and back act like the safe
button).
| What I do on the question  | Expected                                                                                                   |
| -------------------------- | ---------------------------------------------------------------------------------------------------------- |
| tap the deed button        | the dialog closes and the deed runs, with the messages it shows today                                      |
| tap the safe button        | the dialog closes; nothing is deleted or changed; the page or sheet where I tapped the deed is open as it was, its input kept |
| tap the scrim              | the same as the safe button                                                                                |
| system back                | the same as the safe button                                                                                |
Must not: a way out other than the deed button deletes or changes
anything, or closes the page or sheet below.

#### RA3 – "Rückgängig" stays as it is
Source: Decision A.
| The deed today                     | After the deed button is tapped                                                     |
| ---------------------------------- | ----------------------------------------------------------------------------------- |
| shows a snackbar with "Rückgängig" | the same snackbar: same text, place, and time (4 s); "Rückgängig" restores as today |
| shows no "Rückgängig"              | still none                                                                          |
Changed 2026-12-28 (User, #1021): look and place of every snackbar follow
core/widgets SB1 to SB8; time and undo stay.
Must not: the question replaces the snackbar; the snackbar changes its time.

#### RA4 – Leaving an editor with unsaved input asks first
Source: Decision Eingabe; Funde (#1061, #1062); caller brief 2026-12-17
("only when something differs from the state the editor opened with");
proposal 2026-12-17 for the rows marked (E26, E27). Changed 2026-12-19:
Decision Dialog (the question's look, its safe button and its ways out).
Given: an editor of a site above, opened with the name field empty (a new
item) or with the name "Müsli" (a saved item). "Opened with" is what the
editor shows right after it opened, filled-in values included.
| What I changed before leaving                                              | Leaving                     |
| -------------------------------------------------------------------------- | --------------------------- |
| nothing                                                                    | closes at once, no question |
| typed "Kuchen" into the empty name                                         | asks                        |
| typed "Kuchen", then deleted it again                                      | closes at once, no question |
| typed only spaces into the empty name (E26)                                | closes at once, no question |
| added only a photo                                                         | asks                        |
| changed "Müsli" to "Müsli Nuss" in a saved item                            | asks                        |
| changed only a choice the editor holds, e.g. the meal of a new entry (E27) | asks                        |
Every way out of the editor counts: the X or close button, system back,
and for a sheet also a tap on the scrim and dragging it down.
Then (when it asks): the confirm dialog opens (C6) with one sentence of
what is lost, the deed button "Verwerfen" (grey with red text, C8) and the
safe button "Weiter bearbeiten" (C10); the title and the sentence of each
editor stand in its feature criterion.
| What I do on the question          | Expected                                                     |
| ---------------------------------- | ------------------------------------------------------------ |
| tap "Verwerfen"                    | the question and the editor close; nothing is saved          |
| tap "Weiter bearbeiten"            | the question closes; the editor stays open with all my input |
| tap the scrim, or system back      | the same as "Weiter bearbeiten" (C9)                         |
And: saving closes the editor without a question, as today.
Must not: typed input is lost without the question; an untouched editor
asks; saving asks; an X on the question.
Phone only: the Android back gesture from the screen edge (tests send
system back).

#### RA5 – Small removals inside an open editor do not ask
Source: Session 2026-12-17 (E22).
Given: an open editor or a running Kochmodus.
When: I remove a chip with its X, a row of a draft, a photo of a draft,
toggle the favourite, or remove a line or chip inside the running Kochmodus.
Then: it acts at once, as today, without a question.
And: leaving the editor afterwards asks by RA4 when the draft differs.

#### RA6 – Places that ask today stay as they are
Source: Session 2026-12-17 (E21). Changed 2026-12-19: Decision Dialog
(the household questions "Mitglied entfernen?" and "<Name> zum Admin
machen?" move to the confirm dialog, `lib/core/widgets/CRITERIA.md` U2).
Changed 2026-12-20: user („später als issue“): the sites below stay in
#1091 as they are; moving them to the confirm dialog is a later issue.
Orchestrator decision 2026-12-20 (user may object): "Haushalt verlassen?"
stays as it is, because it is a choice, not a yes-no question.
These keep their question as it is today and get no second one: deleting
the account; "Haushalt verlassen?"; "Beleg verwerfen"; deleting a progress
photo; discarding a cooked meal; "Aussortieren" in the Vorrat; deleting a
diary entry that took stock (its stock question, D2 in the next section);
leaving the recipe editors (new and guided) with changes.
Must not: one of them shows the confirm dialog in addition to its
question, or loses its question.
Changed 2026-12-24 (user 2026-12-24, „diese anzeige soll einen x bekommen
und abbrechen soll raus“): the stock question of a diary entry stays on
this list and keeps its own dialog, but gets an X at the top right and loses
"Abbrechen" (D2 in the next section). It does not move to the confirm
dialog.
Changed 2026-12-21 (#1041; user 2026-12-21, „menge weiter wählen, ohne
grund. optional ganz“): "Aussortieren" on a Vorrat item and "Wegwerfen" on
a prepared meal in the Vorrat (card "Mahlzeit" of its page) leave this
list. Their reason sheet is gone; the amount or portions dialog opens at
once. Taking out everything asks with the confirm dialog (inventory K72,
K73, K76; RA1, RA2). A part goes without a question, as an exception to
RA1 (inventory K71, K75); for a meal no "Rückgängig" shows, as before; the
item snackbars are inventory K71–K73, not RA3.
Changed 2026-12-22 (session decision 2026-12-22, review of #1041): the
words "discarding a cooked meal" in the list above do not say which of two
places they mean, and the history of this list does not either. Read them
as the Kochbuch place: discarding a meal in the pot from its "Gekocht"
step, with the question "Mahlzeit verwerfen?" (its ingredients go back
into the Vorrat). That place stays on this list and keeps its question as
today; #1041 does not change it. Only the Vorrat "Wegwerfen" above left
the list.
Must not: "Mahlzeit verwerfen?" on the "Gekocht" step goes without its
question, shows the portions dialog, or shows the confirm dialog of
inventory K76.

### Von der Session entschieden (Rückfrage vor Datenverlust)

- E21 (RA6) Sites that ask today keep their question as it is (account
  delete, household, "Beleg verwerfen", progress photo, cooked meal
  discard, Vorrat "Aussortieren", diary entry with stock question, recipe
  editors): session 2026-12-17; moving them to the choice sheet belongs in
  other issues (Decision Scope of #1040 in `lib/core/widgets/CRITERIA.md`).
  Changed 2026-12-19: the two household confirmations (remove a member,
  make admin) move to the confirm dialog with everything else (Decision
  Dialog, core U2). Changed 2026-12-20: the other sites stay as they are
  in #1091 (user, „später als issue“); "Haushalt verlassen?" stays too
  (orchestrator decision 2026-12-20, a choice, not a yes-no question).
  Changed 2026-12-21 (#1041): Vorrat "Aussortieren" and the Vorrat meal's
  "Wegwerfen" no longer keep their question; see RA6 and inventory
  K70–K80. Changed 2026-12-22 (session decision, review of #1041): "cooked
  meal discard" means "Mahlzeit verwerfen?" on the Kochbuch "Gekocht"
  step; it keeps its question as today. Changed 2026-12-24 (user): the
  diary entry's stock question gets an X and loses "Abbrechen"; it stays
  its own dialog (RA6, D2).
- E22 (RA5) Small draft-only removals inside an open editor (chip X, a row
  of a draft, a photo of a draft, favourite toggle, Kochmodus in-run line
  or chip remove) do not ask: session 2026-12-17.
- E23 Guest „Abmelden“ without a question is a separate finding, not part
  of this issue: session 2026-12-17.
- E24 Nothing in `lib/features/scanner/` changes; the Belegzeile „Löschen“
  stays out: session 2026-12-17; other branches own the scanner. The
  product editor (product_search_hub K7) asks wherever it opens, also from
  a receipt line.
- E25 (RA2) Leaving the question keeps the page or sheet where the deed was
  tapped open as it was (recipe page, entry details, meal
  page, "Gewicht bearbeiten", the shopping details sheet), its input kept:
  "nothing happens" means the user is back where they were. Since
  2026-12-19 this holds for the safe button, the scrim and back (C9).
- E26 (RA4) Only spaces typed into an empty field count as unchanged: a
  saved name is trimmed, so nothing would be lost.
- E27 (RA4) Any difference from the opened state asks, also a changed day or
  meal of a new entry: the caller's rule "something differs"; one rule for
  all editors.
- E28 (diary D3, D4) "Zurücksetzen" asks only when an own setting is saved;
  at the standard it acts without a question: nothing would be lost.
- E29 The Vorrat add page ("Zum Vorrat hinzufügen") holds only the package
  count (stepper), no typed input, so leaving it does not ask.
- E30 Question titles name the item ("Linsensuppe entfernen?"); the deed
  button (until 2026-12-19 the row) keeps today's button label; the sentence speaks as „wir“: Decision A and
  the app voice; the l10n agent may polish.
- E31 Editors ask "<Ding> verwerfen?" for a new item and "Änderungen
  verwerfen?" for a saved one, with "… bleibt, wie er/sie/es war.":
  "Produkt verwerfen?" on a saved product could read like deleting it.
- E32 (kochmodus D1) The "Verwerfen" sentence says that what was put into
  the Vorrat only for this cooking is deleted too: "Rückgängig" does not
  bring it back (caller brief 2026-12-17), so the sentence must say it
  first.
- E33 (diary D1) "Aus Plan entfernen" on the error snackbar of a failed
  eat (its meal is gone) does the same as on the details page: since
  2026-12-29 (user) neither asks.

## Rückfrage vor Datenverlust (Issue: #1091)

Sources:

- **Decision A** (user, 2026-12-17, „a“): before any deed that takes away
  saved data, the app asks with the choice sheet of #1040
  (`lib/core/widgets/CRITERIA.md` C1–C5): the question as title, one red
  row named after the deed with one sentence of what happens, no
  „Abbrechen“; X, scrim and back: nothing happens. The „Rückgängig“
  snackbar stays where it is today; the snackbar itself (look, place, 4 s)
  does not change.
  Changed 2026-12-28 (User, #1021): its look and place follow core/widgets SB1 to SB8; its time and undo stay as they were.
- **Decision Eingabe** (user, 2026-12-17, „Ja, mit dazu“): X/Zurück in an
  editor with typed, unsaved input also asks first, with the same sheet.
- **Decision Dialog** (user, 2026-12-19; see the shared rule above): since
  2026-12-19 the question is the confirm dialog (`lib/core/widgets/CRITERIA.md`
  C6–C11): deed button left, grey with red text; safe button right,
  „Behalten“ for a deed on saved data, „Weiter bearbeiten“ for leaving an
  editor; no X; scrim and back act like the safe button.
- **Funde**: #1061 („Aus Plan entfernen … löscht sofort“; „Schnelleintrag
  mit Name und 100 kcal: X schließt ohne Rückfrage, die Eingabe ist
  verloren“); phone tests and orchestrator tally (Tagebuch „Aus Plan
  entfernen“ deletes at once; X/Zurück drops typed input in the
  Schnelleintrag).
- **Session 2026-12-17** and **proposal 2026-12-17**: the shared rule RA1–RA6
  and the session decisions E21–E33 in the section „Rückfrage vor
  Datenverlust (gemeinsame Regel)“ above; the user may object. Titles and sentences are proposals (E30, E31).

#### D1 – "Aus Plan entfernen" removes at once, with undo
Source: User 2026-12-29 ("plan entfernen soll nicht nochmal fragen. dafür
gibt es ja die rückgängi funktion"). It replaces, for plans only, the
question of Decision A (2026-12-17), as an exception to RA1 and RA2. The message with name and picture: user
2026-12-29, AM9; its wording: session decision 2026-12-29, user may object.
Given: "Haferflocken" is planned for tomorrow's Frühstück.
| Way in                                                                                   |
| ---------------------------------------------------------------------------------------- |
| I open the plan's details and tap the bin "Aus Plan entfernen" (GP21)                     |
| eating the plan failed because its meal is gone, and I tap "Aus Plan entfernen" on that error snackbar |

Then: no question comes. The plan is gone, the details page closes, and
"Haferflocken aus dem Plan entfernt" shows with the picture, icon or initial
of the food and "Rückgängig".
When: I tap "Rückgängig".
Then: the plan is back as it was: day, meal, amount, all nutrients, the
linked Vorrat item and its stock amount, recipe and cooking. This works
without a connection too; the change reaches the server later.
And: when I remove two plans right after each other, "Rückgängig" brings
the last one back, and no other plan changes.
And: a long name shows in full, also at large text, and "Rückgängig" stays
in reach.
An eaten entry keeps its question (D2 and the rules for its stock).
Must not: a question; a check mark in place of the food's picture.
Retired: the question "Haferflocken aus dem Plan entfernen?" with "Behalten"
(Decision A and Decision Dialog, until 2026-12-29).

#### D2 – "Eintrag entfernen" never deletes without a question
Source: Decision A; session 2026-12-17 (E21: the stock question stays as
it is); proposal 2026-12-17 for title and sentence (E30), and for the page
below (E25). Changed 2026-12-19: Decision Dialog (confirm dialog, safe
button "Behalten"; the stock question stays as it is, RA6). Changed
2026-12-24: food made only to be eaten took nothing from the Vorrat
(section "Essen-Seite aus dem Tagebuch", AM6; bug of the phone test #1062
2026-12-24); the stock question gets an X and loses "Abbrechen" (user
2026-12-24, „diese anzeige soll einen x bekommen und abbrechen soll raus“).
Rule: tapping the trash "Eintrag entfernen" on an entry's details page
first shows a question. An entry that took stock from the Vorrat shows
the stock question (whether the stock goes back into the Vorrat, or,
when its Vorrat item is gone, whether to remove it without it);
every other entry shows the confirm dialog "<name> entfernen?" with the
sentence "Wir löschen den Eintrag aus dem Tagebuch.", the deed button
"Eintrag entfernen" and the safe button "Behalten".
Food made only to be eaten (it went into the Vorrat only to be eaten up in
the same step, without a rest kept; inventory search K54, shoppinglist K77)
took nothing from the Vorrat: its entry shows the confirm dialog, also when
the entry was saved before 2026-12-24 (AM6).
One row per way an entry comes into the diary:
| How the entry came into the diary                                                         | Tapping "Eintrag entfernen" shows                                       |
| ----------------------------------------------------------------------------------------- | ----------------------------------------------------------------------- |
| Schnelleintrag "Kuchen", 300 kcal                                                         | the confirm dialog "Kuchen entfernen?"                                  |
| a product from the search ("Banane"), eaten straight into the diary, no rest kept         | the confirm dialog, with its name; never the stock question             |
| a product from the search, collected with the plus and saved with "Ins Tagebuch"          | the confirm dialog, with its name                                       |
| a product after a barcode scan, not in the Vorrat, eaten straight into the diary, no rest kept | the confirm dialog, with its name                                  |
| a KI estimate (by text or photo), eaten straight into the diary, no rest kept             | the confirm dialog, with its name                                       |
| a KI scan that goes into the Vorrat and is eaten up in the same step                      | the confirm dialog, with its name (changed 2026-12-24: it is made only to be eaten) |
| a product from the search eaten with the rest question answered "Ja" (the rest lies in the Vorrat) | the stock question                                             |
| eaten from the Vorrat ("Milch", 200 ml)                                                   | today's stock question, no confirm dialog                               |
| eaten from the Vorrat, and the Vorrat item is gone since                                  | today's question about removing it without its Vorrat item, no confirm dialog |
| portions of a prepared meal of the Vorrat, also one cooked in the Kochmodus               | today's stock question, no confirm dialog                               |
| a combined meal or several-food entry that took from the Vorrat                           | today's stock question, no confirm dialog                               |
| a combined meal of "Skyr Natur" from the Vorrat and "Banane" from the search, eaten at once | the stock question; "In den Vorrat zurücklegen" gives back only the Skyr (AM6) |
| a combined meal of foods all from the search, eaten at once                              | the confirm dialog, with its name                                       |
| a several-food entry that took nothing from the Vorrat                                    | the confirm dialog, with its name                                       |
| a plan eaten as planned that took stock from the Vorrat                                   | today's stock question, no confirm dialog                               |
| a plan eaten as planned that took nothing from the Vorrat                                 | the confirm dialog, with its name                                       |
| made with "Nochmal eintragen", a Vorrat pack picked for it                                          | the stock question                                                      |
| made with "Nochmal eintragen", eaten without stock                                                  | the confirm dialog, with its name                                       |
The stock question (changed 2026-12-24, user „diese anzeige soll einen x
bekommen und abbrechen soll raus“): title "Eintrag entfernen", the sentence
"Möchtest du das Nahrungsmittel wieder in den Vorrat zurücklegen?" (for
portions of a prepared meal: "Möchtest du die Mahlzeit wieder in den Vorrat
zurücklegen?"), an X at the top right, and the two buttons "Nur aus
Tagebuch löschen" and "In den Vorrat zurücklegen". It is the same for a
food, for portions of a prepared meal and for a combined entry.
| What I do on the stock question     | Expected                                                              |
| ----------------------------------- | --------------------------------------------------------------------- |
| tap "In den Vorrat zurücklegen"     | the entry is gone, the stock is back in the Vorrat, as today          |
| tap "Nur aus Tagebuch löschen"      | the entry is gone, the Vorrat stays as it is, as today                |
| tap the X, the scrim, or back       | nothing happens; the entry and its details page stay as they were     |
The question about removing an entry without its Vorrat item ("Nahrungsmittel
nicht mehr im Vorrat") stays as it is, with its "Abbrechen"; the user's
sentence names only the stock question.
Then, on the confirm dialog:
| What I do on the confirm dialog    | Expected                                                                       |
| ---------------------------------- | ------------------------------------------------------------------------------ |
| tap "Eintrag entfernen"            | the entry is gone, the page closes; "Eintrag entfernt" with "Rückgängig", as today |
| tap "Behalten", the scrim, or back | the entry stays; its details page stays open as it was                         |
Must not: an entry is deleted without any question; the stock question and
the confirm dialog both show for one tap; an X on the confirm dialog; a
button "OK", "Ja" or "Abbrechen" on the confirm dialog; a button
"Abbrechen" on the stock question; the stock question for food made only to
be eaten.
And: when the Vorrat item vanishes while the stock question runs, the
follow-up question of today stays as it is.

#### D3 – Tiles "Zurücksetzen" asks first
Source: Decision A; proposal 2026-12-17 for title and sentence (E30), and
for the standard layout (E28). Changed 2026-12-19: Decision Dialog
(confirm dialog, safe button "Behalten").
Given: I edit the diary tiles and my own layout is saved, e.g. the steps
tile is added.
When: I tap "Zurücksetzen".
Then: the confirm dialog "Kachel-Anordnung zurücksetzen?" opens with the
sentence "Wir löschen deine Anordnung und zeigen die Kacheln wie am
Anfang.", the deed button "Zurücksetzen" and the safe button "Behalten".
| What I do on the question          | Expected                                                    |
| ---------------------------------- | ----------------------------------------------------------- |
| tap "Zurücksetzen"                 | the tiles stand as at the start (T1), as "Zurücksetzen" does today |
| tap "Behalten", the scrim, or back | my layout stays; edit mode stays open                        |
And: when no own layout is saved, "Zurücksetzen" acts without a question
(E28).
Must not: my layout is gone before the deed button is tapped; an X; a
button "OK", "Ja" or "Abbrechen".

#### D4 – Meal shares and times "Zurücksetzen" asks first
Source: Decision A; proposal 2026-12-17 for title and sentence (E30), and
for the standard values (E28). Changed 2026-12-19: Decision Dialog
(confirm dialog, safe button "Behalten").
Given: in the editor of the meal shares and times (budget card menu) my own
shares or times are saved, e.g. Frühstück by 7:00.
When: I tap "Zurücksetzen".
Then: the confirm dialog "Mahlzeiten zurücksetzen?" opens with the sentence
"Wir setzen Anteile und Uhrzeiten aller Mahlzeiten auf den Standard
zurück.", the deed button "Zurücksetzen" and the safe button "Behalten".
| What I do on the question          | Expected                                                        |
| ---------------------------------- | --------------------------------------------------------------- |
| tap "Zurücksetzen"                 | shares and times are the standard (times as in P9)              |
| tap "Behalten", the scrim, or back | my shares and times stay; the editor stays open                 |
And: when shares and times already are the standard, "Zurücksetzen" acts
without a question (E28).
Must not: my shares or times are gone before the deed button is tapped; an
X; a button "OK", "Ja" or "Abbrechen".

#### D5 – Leaving the Schnelleintrag with input asks first
Source: Decision Eingabe; Funde (#1061); RA4; proposal 2026-12-17 for
title and sentence (E31), and for day and meal (E27). Changed 2026-12-19:
Decision Dialog (confirm dialog, safe button "Weiter bearbeiten").
Given: I open the Schnelleintrag for today's Mittagessen.
| What I did before X or system back              | Leaving                      |
| ----------------------------------------------- | ---------------------------- |
| nothing                                         | the page closes, no question |
| name "Kuchen" and 100 kcal                      | asks                         |
| only 100 kcal                                   | asks                         |
| typed "Kuchen", then deleted it again           | the page closes, no question |
| only changed the meal to Abendessen             | asks                         |
Then (when it asks): the confirm dialog "Schnelleintrag verwerfen?" with
the sentence "Wir speichern den Eintrag nicht.", the deed button
"Verwerfen" and the safe button "Weiter bearbeiten".
| What I do on the question                   | Expected                                             |
| ------------------------------------------- | ---------------------------------------------------- |
| tap "Verwerfen"                             | the page closes, nothing is saved                    |
| tap "Weiter bearbeiten", the scrim, or back | the page stays open with "Kuchen" and 100 kcal       |
And: saving or planning closes the page without a question, as today.
Must not: "Kuchen" and 100 kcal are lost without the question; an X on the
question; a button "OK", "Ja" or "Abbrechen".
Phone only: the Android back gesture from the screen edge (tests send
system back).
And: the KI hint "Lieber mit KI schätzen" also leaves the page; it never
asks, see D7.

#### D7 – The KI hint takes the typed name along
Source: user 2026-12-17, „Zur KI mitnehmen“; proposal 2026-12-17 for the
name going into "Beschreibung" (the search already hands its text to the
KI page this way), user may object.
Given: I open the Schnelleintrag for today's Mittagessen; a macro is still
empty, so the hint "Lieber mit KI schätzen" shows.
When: I tap "Lieber mit KI schätzen".
| What I typed before                         | The KI page "Was isst du?" opens with             |
| ------------------------------------------- | ------------------------------------------------- |
| name "Kuchen" and 100 kcal                  | "Kuchen" in "Beschreibung"                        |
| name "Kuchen" only                          | "Kuchen" in "Beschreibung"                        |
| name "  Kuchen  " (spaces around it)        | "Kuchen" in "Beschreibung"                        |
| only 100 kcal                               | "Beschreibung" empty                              |
| nothing                                     | "Beschreibung" empty                              |
| only changed the meal to Abendessen         | "Beschreibung" empty; the food goes to Abendessen |
Then: the food from the KI page goes to the day and meal I had picked on
the Schnelleintrag, as today.
Must not: the question "Schnelleintrag verwerfen?" (D5) shows on this way;
"Kuchen" is lost on the way to the KI page.
And (source: user 2026-12-17, „Nein, wegfallen“): typed kcal and macros
do not go along; only the name does. With "Kuchen", 100 kcal and 20 g
Fett, "Beschreibung" holds "Kuchen" only, with no "100" and no "kcal".

#### D6 – Leaving the entry details with a changed amount asks first
Source: Decision Eingabe; RA4; proposal 2026-12-17 for title and
sentence (E31). Changed 2026-12-19: Decision Dialog (confirm dialog, safe
button "Weiter bearbeiten").
Given: the entry "Haferflocken", 50 g; I open its details.
| What I did before X or system back                               | Leaving                      |
| ---------------------------------------------------------------- | ---------------------------- |
| nothing                                                          | the page closes, no question |
| changed the amount to 80 g, not saved                            | asks                         |
| changed it to 80 g, then back to 50 g                            | the page closes, no question |
| cleared the amount field                                         | asks                         |
| moved it to Abendessen (saved at once, as today), amount unchanged | the page closes, no question |
Then (when it asks): the confirm dialog "Änderungen verwerfen?" with the
sentence "Der Eintrag bleibt, wie er war.", the deed button "Verwerfen"
and the safe button "Weiter bearbeiten".
| What I do on the question                   | Expected                                          |
| ------------------------------------------- | ------------------------------------------------- |
| tap "Verwerfen"                             | the page closes; the entry keeps 50 g             |
| tap "Weiter bearbeiten", the scrim, or back | the page stays open with 80 g in the field        |
And: saving the amount closes the page without a question, as today.
Must not: 80 g is lost without the question; an X on the question; a
button "OK", "Ja" or "Abbrechen".
Changed 2026-12-23 (section "Essen-Seite aus dem Tagebuch", AM1): the
amount is now typed into the number, or picked in the portion list; the
ruler is gone. The rows above hold unchanged, also when the keyboard is
open as I tap X.

Open questions for the user (Rückfrage vor Datenverlust):

None open. (The question of 2026-12-19 about the RA6 sites was answered
2026-12-20: „später als issue“, see RA6.)

## Essensliste: Ansichten und Tageszeit-Seite (#1015, Schritt 2)

Step 2 of issue #1015: the tile "Essensliste" gets selectable views. This
step builds two of them, "Balken" (new) and "Liste" (the list as it is today,
R5–R9 and L1–L18), plus a page per meal time ("Tageszeit-Seite") that opens
from "Balken". Numbered **M1 ff.** (M = Mahlzeiten-Ansichten), because B, D,
E, K, L, P, R, T and W are taken.

This section changes D7, D10, D11, D34, D38 and R9, and scopes R5–R9 and
L1–L18 to the view "Liste"; each carries a "Changed 2026-12-19" line that
points here.

Not in this step (no criteria here): a section "Geplant" outside the meal
times; moving entries into another meal time (#1083); a tappable week strip;
category images in place of letters; the personalisation menu (#1082); the
views "Mit Bildern" and "Tabelle" beyond being shown greyed out (M2).
Also not in this step: macro lines (E | K | F) that grow with the system text
size (phone finding F24, 2026-12-22); L3 stays, so the macro line does not
grow above text size 1.0 (Session decision 2026-12-22, not yet confirmed by
the user).

Sources used below:

- **End state 2026-12-19** = the session notes
  "tagebuch-1015-ansichten-endstand.md", the cleaned-up end state of the
  user's decisions for this step; the user accepted the phone prototype on
  2026-12-19 ("ja fang an zu bauen"). Its log
  "tagebuch-1015-ansichten-decisions.md" holds the verbatim history; where
  they differ, the end state wins.
- **User 2026-12-16** / **User 2026-12-19** = the user's own words, quoted
  where a criterion uses them (canvas comments and chat, as the log records
  them).
- **Prototype, seen** = the phone prototype of this step, seen and accepted
  by the user on the phone (end state, mark [B]). Used only where the user's
  words do not fix the detail.
- **Session decision 2026-12-19, not yet confirmed by the user** = the
  feature session's own reading or decision (end state, mark [S]).
- **Orchestrator 2026-12-16** = a rule set by the orchestrator (end state,
  mark [O]).
- **Proposal 2026-12-19, user may object** = a small gap settled by the
  criteria step (user rule 2026-12-10).
- **Mocks** = canvas RaPuzXBHTUYmi7vRCRfzPB, artboards "Wahl b" (the view
  choice with small previews), "Planen a" (the view "Balken" with plans),
  "Tageszeit a" and "Tageszeit b" (the meal page). Where a mock and the end
  state differ, the end state wins (the mocks are older than several
  decisions, e.g. they still show a "+" per meal time).

Words used below:

- **Meal time**: Frühstück, Mittagessen, Abendessen, Snack (or the user's
  own meal times).
- **Meal block**: one meal time in the view "Balken": heading, bar and
  image row.
- **Heading**: the top line of a meal block: name, arrow, macro line.
- **Bar**: the thick kcal bar of a meal block.
- **Image row**: the row of food images under the bar, with the down arrow
  at its right end.
- **Open / closed**: a meal block whose entries show under its image row
  (open) or not (closed).
- **Meal page**: the page of one meal time ("Tageszeit-Seite", M20 ff.).
- **Bottom bar**: the bar at the bottom of the home pages with the tabs and
  "Essen".

**Group: choosing the view**

#### M1 – "Essensliste" offers "Ansicht" in its menu
Source: User 2026-12-16 at artboard "Wahl b" ("so eine ansicht ist gut"); End state 2026-12-19, 1.1.
Changes D10.
Given: edit mode, "Essensliste" selected.
Then: its menu shows the actions "Ansicht" and "Ausblenden", in this order.
Not: "Einstellungen", "Stapel erstellen" or "Zum Stapel" (unchanged, D20, D27).
When: I tap "Ansicht".
Then: as for every tile (D10), the tile stands alone on a darkened page with its views below it and "Fertig"; it offers no sizes (it has one size, D16).
And: each view is offered with a small preview of the food list in that view and the view's name.

#### M2 – Two views can be chosen; two more stand greyed out
Source: User 2026-12-16 ("wir konzentrieren und aber erstmal auf 2 in diesem issue. die restlichen bleiben ausgegraut"); which two are active: Session decision 2026-12-19, not yet confirmed by the user, Prototype, seen.
Given: the view choice of "Essensliste" is open (M1).
| View          | Shown           | Can be chosen               |
| ------------- | --------------- | --------------------------- |
| "Balken"      | yes             | yes                         |
| "Liste"       | yes             | yes                         |
| "Mit Bildern" | yes, greyed out | no: a tap changes nothing   |
| "Tabelle"     | yes, greyed out | no: a tap changes nothing   |
When: I tap "Liste", then "Fertig".
Then: the food list shows the view "Liste" (R5–R9, L1–L18); after "Fertig" of edit mode and after a restart of the app it still does.
And (Proposal 2026-12-19, user may object): the chosen view is kept with the layout, like the views of other tiles (D22).
The order of the four views is not fixed by any source.

#### M3 – Which view a user sees first
Source: User 2026-12-16 ("2a ist unsere standardansicht wenn der nutzer die app installiert"); User 2026-12-19 ("balken für alle, liste optional"; answers M-Q1).
| User                                                   | View of "Essensliste" |
| ------------------------------------------------------ | --------------------- |
| installs the app new (a never changed dashboard, D2)   | "Balken"              |
| had the app before this step (layout saved or not)     | "Balken"; "Liste" stays selectable through "Ansicht" (M2) |
| chose a view himself (M2)                              | the chosen view       |
Not: choosing a view changes the layout, a stack, a background switch or another tile's view. The one exception is the switch "Soll-Strich" (M36, M38).
Changed 2026-12-19: "Balken" comes with the switch "Soll-Strich" on, for new and for existing users (M36, M37). Source: User 2026-12-19 ("mach den soll strich pflicht"; "Ja, einschalten").

#### M4 – The preview in "Ansicht" stands on an opaque background
Source: User 2026-12-16, phone finding on the prototype (the preview lay see-through over the darkened page, "alles erscheint doppelt").
Given: the view choice of "Essensliste" is open, the day has entries.
Then: the tile shown on the darkened page stands on an opaque background; nothing of the darkened page or of the tiles behind it shows through its content.
Not: texts or images of the dashboard behind it visible through the tile.
And: with "Balken" chosen, the large tile shows one card (M53), not a card inside a card, with equal room above and below it.
And: in edit mode the selection frame of "Essensliste" in "Balken" follows the card (M25), without extra air above or below it.
Changed 2026-12-22, source: phone finding 38 (a card inside a card, about 36 against 60 dp of empty room; the frame enclosed that room in edit mode); Session decision 2026-12-22, not yet confirmed by the user.
Phone only: whether nothing looks doubled.

#### M5 – A long food list does not run over the buttons in "Ansicht"
Source: Session decision 2026-12-19, not yet confirmed by the user (session finding on the prototype).
Given: a day with 4 meal times and 20 entries; the view choice of "Essensliste" is open.
Then: the tile shown on the darkened page ends above the views and "Fertig"; it covers neither, and every view and "Fertig" can be tapped.
How the shown tile is cut or scaled is the builder's choice.

**Group: the view "Balken" in the diary**

#### M6 – Every meal time shows, also an empty one
Source: User 2026-12-16 ("es sollen alle standardmäßig anzeigt werden, auch wenn da noch nichts ist").
Changes R9 for the view "Balken".
Given: view "Balken"; a day with entries only at "Mittagessen" and "Abendessen"; standard meal times.
Then: the food list shows the meal blocks "Frühstück", "Mittagessen", "Abendessen" and "Snack", in the order of the day.
Given: a day without any entry.
Then: all four meal blocks still show.
The view "Liste" keeps leaving out empty meal times (R9). Source: User 2026-12-22 ("ja, lass die liste so"; answers M-Q2).
How an empty meal time looks in "Balken": M54.
Changed 2026-12-22: before, an empty meal time showed its heading and an empty bar (M-Q3, 2026-12-19); now it is one line (M54). M-Q2 answered. Source: User 2026-12-22, mock E ("e gefällt mir."); User 2026-12-22 ("ja, lass die liste so").

#### M7 – A meal block: heading with arrow and macros, bar, image row
Source: User 2026-12-16 ("mach noch pfeile neben die namen der tageszeit damit man weiß dass man sie aufmachen kann"; "die makros bis ende vom balken nur"); Prototype, seen; mock "Planen a".
Given: view "Balken", "Mittagessen" with entries.
Then: its meal block shows, from top to bottom:
| Part      | Shows                                                                                                    |
| --------- | -------------------------------------------------------------------------------------------------------- |
| heading   | the name "Mittagessen", directly after it a small muted arrow pointing right; on the right the macro line |
| bar       | a thick kcal bar (M10, M11)                                                                              |
| image row | the food images (M12), and at its right end an arrow pointing down (M14)                                 |
And: the right end of the macro line stands at the same horizontal position as the right end of the bar, whatever the length of the name.
Not: a "+" in or beside the meal block (M9).
And (Proposal 2026-12-19, user may object): the macro line has the look of the entries' macro line: grey letters F, K, E (F, C, P in English), whole numbers in the macro colours (L1, L2, L13).
And: K61 holds in "Balken" too: the meal name shows in full, over as many lines as it needs, with no "…" (Source: K61, User 2026-12-17).
All meal blocks stand together in one card (M53). A meal time with nothing eaten and nothing planned is one line (M54). Opened, the rows replace the image row (M56).
Changed 2026-12-22: the card, the one-line empty meal time and the opened layout. Source: User 2026-12-22, mock E ("e gefällt mir.").
Phone only: size and shade of the arrows.

#### M8 – The macro line of a meal follows "Nach Plan"
Source: User 2026-12-16 ("nach plan soll auch die makro ändern").
Given: view "Balken", "Mittagessen" with eaten entries of protein / carbs / fat 30 / 40 / 10 g in total and planned entries of 20 / 10 / 5 g.
| "Nach Plan" (B12) | Macro line of "Mittagessen" |
| ----------------- | --------------------------- |
| on                | F 15 / K 50 / E 50          |
| off               | F 10 / K 40 / E 30          |
The "/" only separates the cells in this table.

#### M9 – No "+" per meal time; "Essen" adds by the time of day as before
Source: User 2026-12-16 ("besser einfach nur den fab dafür bekommen die tageszeiten keinen +"; "ja besser wie es im mock ist. der nutzer soll einfach selbst anpassen wenn es ihm nicht passt").
Given: view "Balken".
Then: no meal block has a "+" or an add button.
When: I tap "Essen" in the bottom bar and add a food.
Then: it lands in the meal time the app picks by the time of day, as before this step; I can change the meal time myself while adding.

#### M10 – The bar shows eaten, and planned only with "Nach Plan"
Source: User 2026-12-16 ("planen soll in der planenfarbe gekennzeinet sein"; "außer man hat "nach plan" nicht eingeschaltet"); the reading of the two: Session decision 2026-12-19, not yet confirmed by the user; Prototype, seen.
Holds for a meal time with a kcal target. "Balken" always has "Soll-Strich" on (M36), so a meal time has no target only on a pause day or with a share of 0; then M40 holds.
Changed 2026-12-19: M-Q5 answered (M36–M40).
Given: view "Balken", "Mittagessen" with a target of 730 kcal, 300 kcal eaten and 200 kcal planned.
| "Nach Plan" | Bar of "Mittagessen"                                                                   |
| ----------- | -------------------------------------------------------------------------------------- |
| on          | a part for the 300 eaten kcal, then a part for the 200 planned kcal in the plan colour |
| off         | only the part for the 300 eaten kcal; no part in the plan colour                       |
Given: "Mittagessen" with 900 kcal eaten and a target of 730 kcal.
Then: the bar shows the kcal above the target as their own part ("drüber"), set apart from the eaten part up to the target.
And (Prototype, seen; the log of 2026-12-16 records the border between the eaten part and the orange "drüber" part on the phone): the "drüber" part is in the orange warning colour, as the eaten number in R6.
And (Prototype, seen; the log of 2026-12-16 records "3.837 / 821" and "1.208 / 274" in the bar): the bar carries a number of the form eaten / target without "kcal", e.g. "300 / 730".
And (Prototype, seen 2026-12-16, accepted 2026-12-19): the number always reads eaten / target, also with "Nach Plan" on; planned kcal are never added to it. The macro line still adds them (M8).
And (Prototype, seen 2026-12-16, accepted 2026-12-19): the planned part carries its own label "+N", N = all planned kcal of the meal time (also those above the target).
And (User 2026-12-22, finding 31, "Ja, ins Grüne"): "+N" stands wholly in the planned part up to the target, in one colour, beside whatever else stands there (the number, M11). If it does not fit there, it is left out; it never moves into the orange part and never stands over a border.
Changed 2026-12-22: before, "+N" was also left out when the eaten number needed the end of the bar. Source: User 2026-12-22 ("Ja, ins Grüne").
And (Prototype, seen 2026-12-16, accepted 2026-12-19): the full bar stands for the larger of eaten + planned and the target.
And (User 2026-12-22, M-Q6, "ja, mach den teil orange"): when plans count (with "Nach Plan" on, or on a coming planned day), everything above the target is orange, also when it is only planned. The eaten kcal are green up to the target, the planned kcal are in the plan colour up to the target, and the rest of the bar up to eaten + planned is orange.
And (Proposal 2026-12-22, user may object): the orange kcal form one orange part, whether they are eaten or planned; there is no gap inside it. The gaps of M50 stand only between parts of different colours.
| Target | Eaten | Planned | Plans count | Green (eaten) | Plan colour | Orange | Full bar stands for | "+N" |
| ------ | ----- | ------- | ----------- | ------------- | ----------- | ------ | ------------------- | ---- |
| 780    | 400   | 700     | yes         | 0–400         | 400–780     | 780–1.100 | 1.100            | "+700" in the plan-colour part if it fits there, else left out |
| 730    | 900   | 200     | yes         | 0–730         | none        | 730–1.100 | 1.100            | left out (no plan-colour part) |
| 730    | 500   | 230     | yes         | 0–500         | 500–730     | none   | 730                 | "+230" in the plan-colour part if it fits |
| 730    | 300   | 700     | no ("Nach Plan" off) | 0–300 | none       | none   | 730                 | none |
| 730    | 900   | 200     | no ("Nach Plan" off) | 0–730 | none       | 730–900 | 900                | none |
| none (pause day, share 0 %) | 400 | 700 | yes | as M40   |             |        |                     |      |
Changed 2026-12-22: M-Q6 answered; before, a planned part above the target kept the plan colour. Source: User 2026-12-22 ("ja, mach den teil orange", asked at 400 eaten + 700 planned, target 780).
And (Prototype, seen 2026-12-16, accepted 2026-12-19): on a day where "Nach Plan" is not shown because the plans are the day itself (B12, a coming planned day), the bar counts the plans as with "Nach Plan" on: planned part visible, with "+N".
| Target | Eaten | Planned | "Nach Plan"            | Number in the bar | Planned part              | Full bar stands for |
| ------ | ----- | ------- | ---------------------- | ----------------- | ------------------------- | ------------------- |
| 730    | 300   | 200     | on                     | "300 / 730"       | shows, "+200" inside      | 730                 |
| 730    | 300   | 200     | off                    | "300 / 730"       | none                      | 730                 |
| 730    | 600   | 400     | on                     | "600 / 730"       | shows up to 730 (130 kcal), the 270 kcal above in orange; "+400" in the plan-colour part if it fits there | 1.000 |
| 730    | 300   | 10      | on                     | "300 / 730"       | shows, no "+10" (too narrow) | 730              |
| 730    | 0     | 500     | not shown (coming planned day) | "0 / 730" | shows, "+500" inside      | 730                 |
Changed 2026-12-19: M-Q4 closed by the prototype the user accepted.

#### M11 – The number in the bar never stands over a border between two colours
Source: User 2026-12-22, finding 31 ("Ja, ins Grüne", asked whether "400 / 780" should stand in the green part when it fits there), for a bar with a planned part; the same rule for a bar without a planned part: Session decision 2026-12-22, not yet confirmed by the user (one rule, so the number does not jump when something gets planned); no border through the number: Prototype, seen, and User 2026-12-19 ("lass wie es ist").
Holds for a meal time with a kcal target; without a target the number stands as in M40.
Changed 2026-12-19: M-Q5 answered (M40).
Changed 2026-12-22: the 45 % rule is gone. The number stands in the eaten (green) part whenever it fits there. This replaces "lass wie es ist" of 2026-12-19 for the cases where the eaten part is under 45 % of the bar but the number fits in it. Source: User 2026-12-22 ("Ja, ins Grüne"); for bars without plans Session decision 2026-12-22, not yet confirmed by the user.
Given: view "Balken"; a meal time with its bar and its number.
Then: the number stands wholly inside one part of the bar or wholly on its empty part; no border between two colours of the bar ever runs through it.
And: it stands wholly in the eaten (green) part, up to the target, whenever it fits there with its usual side padding, whatever share of the bar that part fills.
And: where it stands is found in this order; the first step that works wins:
| Step | The number stands …                                                                 |
| ---- | ----------------------------------------------------------------------------------- |
| a    | wholly in the eaten (green) part, at the full text size                             |
| b    | wholly in the eaten part, shrunk just as far as needed, but never smaller than its size at text size 100 % |
| c    | right of the eaten part, wholly inside the next part with room for it at the full text size: the empty part, the planned part or the orange part, in this order from left to right as they stand in the bar |
| d    | wholly in the widest part of the bar, shrunk until it fits                          |
Not: the number right-aligned over a border; at no text size does a border run through it.
And: "+N" is not part of this order; it stands only in the planned part up to the target and is left out when it does not fit there (M10).
Changed 2026-12-22: steps b and d are new, and "if no part has room, right-aligned in the bar" is gone, because it let a border run through the number. Source: phone finding 39 (at 200 % "400 / 669" stood right-aligned over the border between plan colour and orange; "562 / 223" jumped from the green part into the orange part); Session decision 2026-12-22, not yet confirmed by the user, following "Ja, ins Grüne" (User 2026-12-22).
| Meal time                                                    | The number stands …                          |
| ------------------------------------------------------------ | -------------------------------------------- |
| the number fits in the eaten part                            | wholly in the eaten part (a)                 |
| it fits there only a little smaller, not below its 100 % size | wholly in the eaten part, shrunk (b)        |
| it does not fit there; the next part with room is the empty part | right of the eaten part, on the empty part (c) |
| it does not fit there; the next part with room is the planned part | wholly in the planned part (c)         |
| it does not fit there; the next part with room is the orange part | wholly in the orange part (c)           |
| 0 kcal eaten                                                 | on the empty bar or, with plans, in the first part that has room (c) |
| it fits in no part at full size                              | wholly in the widest part, shrunk (d)        |
Example, text size 200 %: "562 / 223" (eaten above the target) fits in the green part at its 100 % size, so it stays in the green part, shrunk (b); it does not jump into the orange part.
Example, text size 200 %: "400 / 669" with plans fits in no part at the full text size → it stands in the green part shrunk (b) if it fits there at its 100 % size, else in the widest part, shrunk until it fits (d); never over the border between plan colour and orange.
Examples, target 730 kcal, no plans, bar 316 dp wide: 292 eaten (40 %) → "292 / 730" wholly in the eaten part (before: right of it); 365 eaten → in the eaten part; 730 eaten → in the eaten part; 15 eaten → the eaten part is too narrow, so "15 / 730" stands right of it on the empty part.
Example, with plans: target 780, 400 eaten, 700 planned, "Nach Plan" on, bar 316 dp wide → "400 / 780" stands in the green part, and "+700" in the planned part up to the target (M10).
Example, with plans and a narrow eaten part: target 730, 15 eaten, 300 planned, "Nach Plan" on → "15 / 730" does not fit in the eaten part, so it stands wholly in the planned part; "+300" stands there too only if both fit side by side, else "+300" is left out (M10).
Example, over: target 821 kcal, 3.837 eaten, bar 330 dp wide → "3.837 / 821" does not fit in the eaten part up to the target, so it stands wholly in the orange "drüber" part.

#### M71 – The orange part of the bar says by how much
Source: User 2026-12-29 ("Ja, orange", to the proposal "+332" in the bar of the meal); mock page 3, D. The details below: proposal 2026-12-29, user may object.
Given: view "Balken", "Mittagessen" with a target of 663 kcal and 995 kcal eaten.
Then: at the right end of the orange part stands "+332", the kcal above the target; "995 / 663" stays where M11 puts it.
| Target | Eaten | Planned, counted | Orange part shows | Plan-colour part shows |
| ------ | ----- | ---------------- | ----------------- | ---------------------- |
| 663    | 995   | none             | "+332"            | –                      |
| 780    | 400   | 700              | "+320"            | "+700" (M10)           |
| 730    | 900   | 200              | "+370"            | –                      |
| 730    | 740   | none             | nothing: no room  | –                      |
| 730    | 730   | none             | no such part      | –                      |
And: it stands wholly in the orange part. Where it does not fit there, also beside the number of M11, it is left out; it is never cut and never moves.
And: the thin bar of the meal page (M41) has no text, as before.
And: with the weight goal "Zunehmen" being over is not orange (K23): the part above the target in the bar, "995" in the view "Liste" (R6) and "995" on the meal page (M41) are in the text colour. The plus stays.

#### M12 – The image row: as many images as fit, "+N" for the rest
Source: User 2026-12-16 ("lass die bilder ruhig bis ganz nach rechts wandern").
Given: view "Balken", "Snack" with 12 entries, each with an image.
Then: the image row shows as many images as fit between its left end and the down arrow, and after them "+N", where N is the number of rows (see below) whose image does not show.
Given: "Snack" with 3 entries.
Then: all 3 images show and no "+N".
Not: a fixed limit on the number of images; an image cut off at the arrow or by "+N".
And (Proposal 2026-12-19, user may object): the image row holds one image per row of the view "Liste": a merged row (L5) or a several-food entry (L10) is one image, and N counts such rows.
How the images stand and in which order: M55.

#### M13 – Planned entries show in the image row with a dashed frame
Source: User 2026-12-16 ("die symbole von geplanten items sollen auch in der liste auftauchen"); the dashed frame: Session decision 2026-12-19, not yet confirmed by the user; Prototype, seen.
Given: view "Balken", "Abendessen" with the eaten entry "Putenbrust" and the planned entry "Skyr".
Then: the image row shows the image of "Putenbrust" and the image of "Skyr"; "Skyr" has a dashed frame in the plan colour, "Putenbrust" none.
And: this holds with "Nach Plan" on and with it off.
It holds for every planned entry, whichever way it was planned:
| Planned through                                  | Its image in the image row         |
| ------------------------------------------------ | ---------------------------------- |
| a recipe planned from the cookbook               | shows, dashed frame in plan colour |
| the diary's plan flow (one day or several days)  | shows, dashed frame in plan colour |
| the quick entry, saved as a plan                 | shows, dashed frame in plan colour |
| a Vorrat item planned from its eat page          | shows, dashed frame in plan colour |
| a reminder plan of a prepared meal               | shows, dashed frame in plan colour |
| an entry's detail view, planned from there       | shows, dashed frame in plan colour |
| a prepared Vorrat meal logged for a day after today (it is saved as a plan) | shows, dashed frame in plan colour |
| "Rückgängig" after ticking off a plan (the plan comes back) | shows again, dashed frame in plan colour |
When: I tick off "Skyr" (its check button, L16), so it counts as eaten.
Then: its image stays in the image row, now without the dashed frame.
The same flows count alike in the macro line (M8), the bar (M10) and the meal page (M20): a planned entry counts as planned there, whichever way it was planned, and an eaten entry as eaten, whichever way it was logged.

#### M14 – Two tap areas: heading and bar open the meal page; the image row opens the entries in place
Source: User 2026-12-16 ("drücken auf die symbole öffnet die liste ohne neues menü. drücken auf die tageszeit leiste öffnet die neue ansicht"; "mach einen indikator ganz rechts von den icons"; "ich mag das mit den pfeilen so wie es ist").
Given: view "Balken", edit mode off, "Mittagessen" closed with 3 entries.
| I tap                                      | Then                                                                     |
| ------------------------------------------ | ------------------------------------------------------------------------ |
| the heading (name, arrow, macro line)      | the meal page of "Mittagessen" opens (M20)                               |
| the bar                                    | the meal page of "Mittagessen" opens                                     |
| the image row (an image, "+N", the arrow)  | the 3 entries show in place of the image row (M56); no page or sheet opens |
| the line "Gegessen" (or "Geplant") with the up arrow (M56) | the entries are hidden and the image row is back           |
And: the arrow at the right end of the image row points down; once open, the up arrow stands at the right end of the first line of the opened rows (M56); the arrow after the name keeps pointing right.
Changed 2026-12-22: before, the entries showed under the image row and a second tap on the image row closed them. Source: User 2026-12-22, mock E ("e gefällt mir.").
And (Proposal 2026-12-19, user may object; in the prototype "Mittagessen" and "Snack" were open at once, log of 2026-12-16): opening one meal time does not close another; several can be open at once.
In edit mode a tap on any of these parts only selects the tile (D13).

#### M15 – Open, the image row is pale and the arrow stays fully visible
Retired 2026-12-22: opened, the rows replace the image row, so there is no pale image row any more (M56). Source: User 2026-12-22, mock E ("e gefällt mir.").

#### M16 – The opened entries behave like the rows of the view "Liste"
Source: Session decision 2026-12-19, not yet confirmed by the user (End state 2026-12-19, 2.15).
Given: view "Balken", "Abendessen" open, with an eaten entry, a merged row, a several-food entry and a planned entry.
Then: the opened rows look and behave like the rows of "Abendessen" in the view "Liste": macro line (L1–L4, L9), badge and arrow (L5, L10, L11), a tap opens a merged row (L7), planned rows with their check button (L16); a tap and a swipe on a row do what they do in "Liste". Removing an entry from there asks first as in D2, and a plan goes at once as in D1 (since 2026-12-29), of the section "Rückfrage vor Datenverlust (Issue: #1091)"; the same holds for the rows on the meal page (M20).
And: planned rows opened in "Balken" have no dashed frame (M57); the view "Liste" keeps it (L17).
And: the actions of the meal time (copying it; eating all its planned entries) stand where M56 puts them, with words.
Changed 2026-12-22: before, planned rows kept their dashed frame and the place of the actions was the builder's choice. Source: User 2026-12-22, mock E ("e gefällt mir."); F5.

#### M17 – Opening scrolls the whole meal time into view
Source: User 2026-12-16 ("kannst du es so machen, dass wenn man die icons drückt, dass die tageszeit perfekt in den bildschirm passt? also auch nach oben scrollen? aber ganz entspannte animation"; "das scrollen gefällt mir").
The visible part of the page is the part between what stands fixed at the top and the bottom bar.
Given: view "Balken"; I tap the image row of a meal time so it opens.
| The open meal time (heading to last entry) …           | The diary …                                                     |
| ------------------------------------------------------ | --------------------------------------------------------------- |
| already fits wholly in the visible part                | does not scroll                                                 |
| fits in the visible part, but part of it is outside it | scrolls until the whole meal time is in the visible part        |
| is taller than the visible part                        | scrolls until its heading stands at the top of the visible part |
And: the same holds for the last meal time ("Snack"), also when the diary already stands at its end before the tap; its entries do not stay behind the bottom bar.
And: the heading never ends up hidden behind what stands fixed at the top.
And (Prototype, seen): the scroll is soft and takes about half a second; it does not jump.
"Last entry" in this criterion, M18 and M49 means the last line of the opened meal time, which can be "Mahlzeit kopieren" (M56). Source: Session decision 2026-12-22, not yet confirmed by the user.
Phone only: whether the scroll feels calm ("ganz entspannte animation").

#### M18 – One entry row of free room above the bottom bar
Source: User 2026-12-16 ("der letzte eintrag braucht aber etwas mehr platz vom menü unten. lass da einen eintrag als luft nach unten"); the base of the room: Orchestrator 2026-12-16 (the room every home page keeps above the measured bottom bar).
Given: view "Balken", "Essensliste" is the last tile, the diary scrolled to its end.
| Last meal time | Free room between it and the bottom bar                                          |
| -------------- | -------------------------------------------------------------------------------- |
| open           | below its last entry: the room every home page keeps above the bottom bar, plus the height of one entry row |
| closed         | below its last line (its image row, or the one line of an empty meal time, M54): the same (Proposal 2026-12-19, user may object) |
Not: a fixed bar height of its own; the room follows the measured bottom bar as on every home page.

#### M19 – More air above the food list than between other tiles
Source: User 2026-12-16 ("ich brauche etwas platz oben von den kacheln damit man direkt sehen kann "aha hier geht die essensliste los""); amount (24 dp more in the prototype) and place: Session decision 2026-12-19, not yet confirmed by the user.
Given: view "Balken"; layout "Tagesbudget", "Schritte", "Essensliste".
Then: the gap between "Schritte" and the card of "Essensliste" (M53) is larger than the gap between "Tagesbudget" and "Schritte".
In the view "Liste" the gap stays as it is today (User 2026-12-22, "ja, lass die liste so"; M-Q2 answered).
Changed 2026-12-22: "first meal block" became "the card" (M53); the "Liste" line no longer waits for M-Q2.
Phone only: whether the start of the food list is seen at a glance ("clearly more air").

**Group: the meal page**

#### M20 – The meal page shows macros, "Gegessen", "Geplant" and the nutrition table
Source: User 2026-12-16 ("ich denke da an ein neues fenster mit den ganzen gegessenen, geplanten sachen mit möglichkeit weitees hinzuzufügen und gesamtübersicht der nährstoffe als nährwerettabwelle"; "die ansicht soll rein und auch die von a"; "das soll auch mit rein"); mocks "Tageszeit a", "Tageszeit b".
Given: view "Balken", "Mittagessen" with the eaten entries "Putenbrust" and "Reis, gekocht" and the planned entry "Skyr".
When: I tap the heading of "Mittagessen" (M14).
Then: a page opens that shows, from top to bottom:
| Part                       | Shows                                                          |
| -------------------------- | -------------------------------------------------------------- |
| title                      | "Mittagessen"; on any day but today the day under it (M61)    |
| kcal line and thin bar     | eaten kcal, target, "+N geplant" and the bar (M41)             |
| three macro tiles          | Fett, Kohlenh. and Eiweiß of this meal time (M23, M42, K75)    |
| "Gegessen"                 | "Putenbrust", "Reis, gekocht"                                  |
| "Geplant"                  | "Skyr"                                                         |
| switch and nutrition table | "Gegessen \| Mit Geplantem" and the nutrition table (M21, M22); when they show: M63 |
| at the bottom, fixed       | the button "Hinzufügen" (M24)                                  |
And (Proposal 2026-12-19, user may object): the entries on the page look and behave like the rows of the view "Liste" (as M16).
And (Proposal 2026-12-19, user may object): a meal time without planned entries shows no heading "Geplant"; one without eaten entries no heading "Gegessen". A meal time with neither shows "Noch nichts eingetragen" in their place (M46).
Changed 2026-12-20: the kcal line and thin bar above the macro tiles, the macro words in place of E K F, and the empty text (M41, M42, M46). Source: Prototype, seen on the phone 2026-12-16, accepted 2026-12-19; lost in the build, found by comparison 2026-12-20.
And (Proposal 2026-12-19, user may object): the back arrow and the phone's back key close the page; the diary stands as before, on the same day.

#### M21 – The nutrition table is the app-wide one
Source: User 2026-12-16 ("es gibt bereits eine nährwerttabelle die für die ganze app gillt").
Given: the meal page of "Mittagessen" is open.
Then: its nutrition table is the same table, in the same look and with the same rows, that the eat page of a Vorrat item shows; there is no second kind of nutrition table.
One exception on this page: the head of the table carries no second text "Mit Geplantem" or "Gegessen", because the switch above it says it (M63).
Changed 2026-12-22: the exception. Source: F13; Session decision 2026-12-22, not yet confirmed by the user.

#### M22 – The switch starts as "Nach Plan" stands in the diary
Source: User 2026-12-16 ("in der tageszeit info soll das vorausgewählt sein, was im tagebuch ausgewählt ist was plan angeht. hat der nutzer "mit plan" getoggelt dann geht die neue tagsansicht auf mit "mit geplantem" in nährwerttabelle").
Holds for a meal time with eaten and planned entries; without planned entries there is no switch and the table counts what was eaten, and with only planned entries the switch starts on "Mit Geplantem" (M63). Changed 2026-12-22, source F25; Session decision 2026-12-22, not yet confirmed by the user.
| "Nach Plan" in the diary (B12) | The switch on the meal page starts on | The table counts          |
| ------------------------------ | ------------------------------------- | ------------------------- |
| on                             | "Mit Geplantem"                       | eaten and planned entries |
| off                            | "Gegessen"                            | eaten entries only        |
| not shown (B12, e.g. a past day with plans) | "Mit Geplantem" (Proposal 2026-12-19, user may object: "Nach Plan" is on each time the diary opens, B12) | eaten and planned entries |
When: I tap the other side of the switch.
Then: the table changes to it at once.
And (Proposal 2026-12-19, user may object): the switch on the page does not change "Nach Plan" in the diary.

#### M23 – The three macro tiles follow the switch
Source: Session decision 2026-12-19, not yet confirmed by the user.
Given: the meal page of "Mittagessen", eaten 30 / 40 / 10 g protein / carbs / fat, planned 20 / 10 / 5 g.
| Switch          | Macro tiles Fett / Kohlenh. / Eiweiß |
| --------------- | ------------------------------------ |
| "Mit Geplantem" | 15 g / 50 g / 50 g                   |
| "Gegessen"      | 10 g / 40 g / 30 g                   |
How each tile looks: M42. The kcal line above them shows eaten kcal only, whatever the switch (M41).
Changed 2026-12-20: the tiles carry the words, not the letters E K F (M42).

#### M24 – No bottom bar on the meal page; "Hinzufügen" adds to this meal time and day
Source: User 2026-12-16 ("die neue ansicht öffnet ohne das menü unten und bekommt hinzufügen als festen button ganz unten. der button fügt dann zu der tageszeit hinzu"; "behalte das menü was seitlich aufgeht … das menü zeiht weiterhin die hauptansicht nach links").
Given: the diary shows Thursday; at 19:00 I open the meal page of "Frühstück".
Then: the bottom bar (tabs and "Essen") is not shown; at the bottom stands a fixed button "Hinzufügen", also while the page is scrolled.
When: I tap "Hinzufügen".
Then: the usual side menu for adding food opens and pushes the meal page to the left, as it pushes the diary today.
Not: a jump back to the diary before the menu opens; a sheet or another menu in its place.
When: I add "Skyr" there.
Then: "Skyr" is logged at "Frühstück" on Thursday, not at the meal time of 19:00, and not on today when today is another day.
And (Proposal 2026-12-19, user may object): afterwards the meal page of "Frühstück" shows again, with "Skyr" in it.

**Group: the tile in edit mode**

#### M25 – In edit mode the view "Balken" is dimmed like every tile and outlined like a tile with a card
Source: D11, D34, D38 (they hold for every view of a tile).
Changes D11, D34, D38.
Given: edit mode, view "Balken".
Then: while another tile's menu is open, "Essensliste" is dimmed to the same degree as the other tiles over its whole visible height, headings, bars, numbers and images included (D11).
And: its outline and frame lie on the box of its card (M53), like those of a tile with a card; they cover none of its macro lines, bar numbers, images and arrows (D34).
Changed 2026-12-22: before, the outline lay outside the content with the gap of D38, because the content ran to the tile's edge; in "Balken" the content now stands in a card. Source: User 2026-12-22, mock E; Session decision 2026-12-22, not yet confirmed by the user.

#### M26 – "Zurücksetzen" brings back the view a new install shows
Source: Proposal 2026-12-19, user may object (D7 goes back to the default layout; a new install shows "Balken", M3).
Changes D7.
Given: edit mode, "Essensliste" in the view "Liste".
When: I tap "Zurücksetzen".
Then: "Essensliste" shows the view a new install shows: "Balken".
The question before "Zurücksetzen": D3 of the section "Rückfrage vor Datenverlust (Issue: #1091)"; this criterion describes what happens after the deed button.
And (Session decision 2026-12-19, not yet confirmed by the user): "Soll-Strich" is on afterwards too, also when it was off (M36).

#### M27 – The hint about open plans stays in the food list
Source: Proposal 2026-12-19, user may object (D1: the hint about open plans belongs to "Essensliste"; no source moves or removes it).
Given: there are open plans of earlier days.
Then: the hint about open plans shows in "Essensliste" in the view "Balken" at the same place as in the view "Liste".
And: in "Balken" it stands above the card of the meal times (M53), not inside it. Changed 2026-12-22; Session decision 2026-12-22, not yet confirmed by the user.

**Group: after the review (2026-12-19)**

Source of M28–M35 unless a line says otherwise: Review 2026-12-19, session decision, user may object.

#### M28 – Back closes the side add menu first, then the meal page
Given: the meal page of "Frühstück" on Thursday is open, and I tapped "Hinzufügen", so the side add menu is open (M24).
| I do                                   | Then                                                       |
| -------------------------------------- | ---------------------------------------------------------- |
| tap the back arrow or use system back  | the side menu closes; the meal page of "Frühstück" stays   |
| tap "Hinzufügen" again and add "Skyr"  | "Skyr" is logged at "Frühstück" on Thursday (M24)          |
| use back once more                     | the meal page closes; the diary shows Thursday             |
Not: the first back closes the meal page together with the menu.

#### M29 – An unknown meal time in the page's address shows the diary
Given: the meal page is opened with a meal time name that does not exist (e.g. a link with a wrong or old name).
Then: the diary shows instead; no error page, no crash.
Not decided by any source: whether a short hint says why; until decided, no hint.

#### M30 – The meal page shows loading, then the food list's load error, never a false empty meal
Source: Review 2026-12-19, session decision, user may object; errors.md as cited under "Ladefehler sichtbar" (a failed load shows a load error, never a plausible empty value; the page shows the existing load error text of the page or card, as E2).
| The day's entries …   | The meal page shows                                                                              |
| --------------------- | ------------------------------------------------------------------------------------------------ |
| are still loading     | a loading state                                                                                  |
| failed to load        | the same load error the food list shows for a failed day, "Mahlzeiten konnten nicht geladen werden", with "Erneut versuchen" |
| loaded                | M20                                                                                              |
When: I tap "Erneut versuchen" and the load works.
Then: the page shows the meal time as in M20.
Not: "Gegessen" empty, macro tiles at 0 or a nutrition table of zeros while loading or after a failure.
No criterion in this file fixes the food list's own load error yet; the text above is the one the food list shows today.

#### M31 – The nutrition table sums incomplete values as the app's meal table does
Sharpens M21. Source: Review 2026-12-19, session decision, user may object; features.md (the nutrition label of a meal made of several foods: "–" when a food lacks energy or a macro; another value that a food lacks adds up the foods that list it and shows as a minimum, "mind. 2 g").
Given: the meal page of "Mittagessen" with "Putenbrust" (sugar 0,5 g, all values known) and a quick entry (kcal and macros only, no sugar, no salt).
| Row              | Shows                                 |
| ---------------- | ------------------------------------- |
| Brennwert        | the exact sum                          |
| Eiweiß, Kohlenhydrate, Fett | the exact sums              |
| davon Zucker     | a minimum: "mind. " before the sum of the foods that list it (here 0,5 g, formatted as that table formats it), never as an exact value |
| Salz             | "mind. …" in the same way              |
Given: an entry that lacks energy or a macro.
Then: that row shows "–", as the meal table does.
And: with the switch on "Mit Geplantem" (M22) the planned entries count by the same rule.
And (changed 2026-12-25, second phone test, finding 13; orchestrator 2026-12-25; inventory K152, diary AM8): an entry whose own value is a minimum ("mind. 0,2 g" Ballaststoffe on the entry of a cooked meal) counts as a minimum in the sum, as an entry that lacks the value does.
| Entries of the meal time                                                   | Ballaststoffe in the table |
| -------------------------------------------------------------------------- | -------------------------- |
| "Banane Apfel + Banane", Ballaststoffe "mind. 0,2 g", and "Haferflocken" 3 g | "mind. 3,2 g"            |
| "Haferflocken" 3 g and "Apfel" 2,4 g, both exact                           | "5,4 g"                    |
| "Banane Apfel + Banane", "mind. 0,2 g", alone                              | "mind. 0,2 g"              |
Not: a sum shown as exact when one entry lacks the value or holds only a minimum of it.

#### M32 – Large text: the bar's number and "+N" stay readable
Given: view "Balken"; system text size at the largest the app allows; a meal time "1.208 / 274" over its target, and a meal time "300 / 730" with a planned part "+200" ("Nach Plan" on).
Then: the number in the bar and "+N" show in full, not cut off and not running out of the bar; the bar grows in height or the text shrinks to fit (builder's choice).
And: M11 still holds: the number crosses no border, at any text size, and its place and size follow the order a–d of M11 (green at full size, green shrunk not below its 100 % size, next part with room at full size, widest part shrunk); "+N" stands only in the planned part up to the target and is left out rather than cut or moved (M10).
Changed 2026-12-22: the order a–d and no border at any text size. Source: phone finding 39; Session decision 2026-12-22, not yet confirmed by the user.
Changed 2026-12-22: the example "1.208 / 274" with "+200" no longer fits M10 (eaten above the target leaves no plan-colour part, so "+200" is left out); a second meal time with a visible "+200" was added, and the 45 % rule is gone (M11). Source: User 2026-12-22 ("Ja, ins Grüne"; "ja, mach den teil orange").
And: at 200 % the name of a meal time in the card of "Balken" never breaks inside a word. When the name and its macro line do not fit side by side, the macro line goes to its own line under the name. Changed 2026-12-22, source: phone finding 34 (at 200 % "Mittagessen" broke after "Mittagesse"; the macros took the room); Session decision 2026-12-22, not yet confirmed by the user.
And (Review 2026-12-20, session decision, user may object): on the meal page at the same text size, the kcal line of M41 (big number, "/ target kcal", "+N geplant") and the switch of M43 show without overflow or cut text. The line may wrap, or "+N geplant" may move to its own line. The switch labels follow M62 (both fully visible, nothing cut, no "…"). The switch stays at least 48 dp high.
Changed 2026-12-22: before, a switch label could shorten with "…". Source: F23; Session decision 2026-12-22, not yet confirmed by the user.
Phone only: whether it still reads well.

#### M33 – Screen reader: macro tiles and the view choice
Given: a screen reader is on.
| Element                                      | It reads                                                  |
| -------------------------------------------- | --------------------------------------------------------- |
| each macro tile on the meal page (M20)       | its name and its value, e.g. "Eiweiß, 50 g"               |
| "Balken" and "Liste" in the view choice (M2) | a button with its name, and "ausgewählt" for the chosen one |
| "Mit Bildern" and "Tabelle"                  | a button with its name, not available (disabled)          |
| each side of the switch on the meal page (M43) | only its own word, "Gegessen" or "Mit Geplantem", and whether it is selected; never both words (Review 2026-12-20, session decision, user may object) |
| the name of a meal time in "Balken", with entries (heading, bar, image row) or empty (one line, M54) | the name once, e.g. "Mittagessen" once, not twice; its macros and its numbers ("300 / 730", "+N") stay audible as before |
Changed 2026-12-22: the row for the meal time name in "Balken". Source: PR review 2026-12-22, follows from M33 and M56.
The exact spoken words come from the platform; the tests check name, value, button role, selected and enabled states.

#### M34 – The image row is at least 48 dp high
Given: view "Balken", a meal time with entries.
Then: the tap area of its image row (M14) is at least 48 dp high, the app's minimum tap target; the tap areas of heading and bar do not overlap it.

#### M35 – A message on the meal page does not cover "Hinzufügen"
Given: the meal page is open.
When: I add a food there, or tick off a planned entry, and the app shows a snack bar or message.
Then: "Hinzufügen" stays fully visible and can be tapped while the message shows.
Phone only: if no test can place the message; then the phone test checks it.

**Group: "Balken" and the switch "Soll-Strich" (M-Q5)**

The switch "Soll-Strich" stands in the menu "Tagesbudget" (the budget tile's "Einstellungen", D27); it is the only place to switch it. While it is on, each meal time has its kcal target (its share of the day's goal) and today's kcal line shows the marker (features.md, #928).
Sources: **User 2026-12-19** ("mach den soll strich pflicht. und wenn er aus geht, dann wird eine andere ansicht genommen für die mahlzeiten"; on "Bestehende Nutzer mit ausgeschaltetem Soll-Strich: einschalten und Balken zeigen?": "Ja, einschalten"). Where the quotes do not say a detail: Session decision 2026-12-19, not yet confirmed by the user.

#### M36 – "Balken" only with "Soll-Strich" on; a new install has it on
Source: User 2026-12-19 ("mach den soll strich pflicht"); the new default: Session decision 2026-12-19, not yet confirmed by the user.
| State                         | "Soll-Strich" | View of "Essensliste" |
| ----------------------------- | ------------- | --------------------- |
| new install                   | on            | "Balken" (M3)         |
| "Soll-Strich" on              | on            | "Balken" or "Liste", as chosen |
| "Soll-Strich" off             | off           | "Liste" only          |
Not: "Balken" shown while "Soll-Strich" is off.
And: this holds for the way back in as well. With "Soll-Strich" off, a hidden "Essensliste" that I add again through "Kachel hinzufügen", or lay on the stack of another tile, shows "Liste", at once and after a restart of the app.
| Order of steps                                              | "Essensliste" when it comes back                |
| ----------------------------------------------------------- | ----------------------------------------------- |
| hide "Essensliste", then "Soll-Strich" off, then add it again | "Liste", at once and after a restart          |
| "Soll-Strich" off, then hide "Essensliste", then add it again | "Liste", at once and after a restart          |
| "Soll-Strich" off, hidden "Essensliste" laid on the stack of another tile | "Liste", at once and after a restart |
| "Soll-Strich" on, hide "Essensliste", then add it again      | its default view "Balken" (as before)           |
Changed 2026-12-22: the way back in is named. Source: PR review 2026-12-22, follows from the "Not" line above.
Changes features.md ("off by default"), to be updated by docs.

#### M37 – The update turns "Soll-Strich" on once for existing users
Source: User 2026-12-19 ("Ja, einschalten"); "once, whatever it was": Session decision 2026-12-19, not yet confirmed by the user.
| Before the update            | After the update                          |
| ---------------------------- | ----------------------------------------- |
| "Soll-Strich" off            | "Soll-Strich" on, "Essensliste" in "Balken" |
| "Soll-Strich" on             | "Soll-Strich" on, "Essensliste" in "Balken" |
When: I turn "Soll-Strich" off after the update and restart the app.
Then: it stays off; the update does not turn it on a second time.
The switch is saved on the device (features.md), so this holds per phone.

#### M38 – Turning "Soll-Strich" off switches the food list to "Liste"
Source: User 2026-12-19 ("wenn er aus geht, dann wird eine andere ansicht genommen für die mahlzeiten"); that the other view is "Liste": Session decision 2026-12-19, not yet confirmed by the user.
Given: "Essensliste" in "Balken", "Soll-Strich" on.
When: I turn "Soll-Strich" off in the menu "Tagesbudget".
Then: "Essensliste" shows the view "Liste" at once, and still after a restart.
When: I turn "Soll-Strich" on again.
Then (Session decision 2026-12-19, not yet confirmed by the user): "Essensliste" stays in "Liste"; I choose "Balken" in "Ansicht" when I want it.

#### M39 – Choosing "Balken" turns "Soll-Strich" on
Source: Session decision 2026-12-19, not yet confirmed by the user (follows from M36).
Given: "Soll-Strich" off, "Essensliste" in "Liste".
When: I choose "Balken" in "Ansicht" (M2).
Then: "Essensliste" shows "Balken", and the switch "Soll-Strich" in the menu "Tagesbudget" is on, with its effects (meal targets, the marker on today's kcal line).
"Balken" stays selectable in "Ansicht" while "Soll-Strich" is off; it is not greyed out.

#### M40 – A meal time without a target shows only the eaten number
Source: Session decision 2026-12-19, not yet confirmed by the user (proposed to the user 2026-12-19, no objection).
Given: view "Balken", "Soll-Strich" on.
| Meal time                              | Number in the bar | Filled part | Planned "+N" |
| -------------------------------------- | ----------------- | ----------- | ------------ |
| on a pause day, 400 eaten, 200 planned | "400", no "/ …"   | none        | none         |
| share 0 % ("Aus"), 150 eaten           | "150", no "/ …"   | none        | none         |
| share 0 %, nothing eaten               | "0", no "/ …"     | none        | none         |
And: the number stands on the empty bar as in M11's row "0 kcal".
Not: a target invented from the day's goal; "/ 0".

**Group: the accepted prototype look (2026-12-20)**

Source of M41–M52 unless a line says otherwise: Prototype, seen on the phone 2026-12-16, accepted 2026-12-19 ("ja fang an zu bauen"); lost in the build, found by comparison 2026-12-20. The accepted prototype look is the end result.

#### M41 – The meal page has a kcal line and a thin bar above the macro tiles
Given: the meal page of "Mittagessen", target 730 kcal, 300 kcal eaten, 200 kcal planned and open.
Then: above the macro tiles stands one line: on the left "300" as a big number, then "/ 730 kcal" in muted text; on the right "+200 geplant" in the plan colour.
And: under that line stands a thin bar (about 10 dp high, no numbers in it) with the same parts as the bar of "Mittagessen" in the diary (M10): eaten, "drüber", planned.
And: the big number shows eaten kcal only, also with the switch on "Mit Geplantem" (as the bar's number, M10).
| Meal time                                  | Left side                          | Right side       |
| ------------------------------------------ | ---------------------------------- | ---------------- |
| 300 eaten, target 730, 200 planned (open)  | "300" "/ 730 kcal"                 | "+200 geplant"   |
| 300 eaten, target 730, nothing planned     | "300" "/ 730 kcal"                 | nothing          |
| 900 eaten, target 730                      | "900" in the "drüber" colour, "/ 730 kcal" | as above |
| no target (pause day, share 0 %, M40), 400 eaten | "400" "kcal"                  | as above         |
With no target the thin bar has no filled part, as in M40.
The big number, "/ … kcal" and "+N geplant" stand on one baseline (M58).
Phone only, in part: size and weight of the big number, how thin the bar looks.

#### M42 – A macro tile: value on top, the macro's word below
Given: the meal page with 12 g protein, 40,4 g carbs and an unknown fat value.
| Tile    | Top line, centred, bold, macro colour | Below, centred (German / English) |
| ------- | ------------------------------------- | --------------------------------- |
| fat     | "–" (M31)                             | "Fett" / "Fat"                    |
| carbs   | "40 g"                                | "Kohlenh." / "Carbs"              |
| protein | "12 g"                                | "Eiweiß" / "Protein"              |
The tiles stand in this order from left to right (order changed 2026-12-24, K75).
Not: the single letters F, K, E (F, C, P) on the tiles.
The English words are the ones the budget card uses for its macro labels.
Rounding of the value: whole grams, as L1 (proposal 2026-12-20, user may object).
Phone only, in part: size and weight.

#### M43 – The switch is one segmented control, right-aligned
Given: the meal page.
Then: "Gegessen | Mit Geplantem" is one segmented control with two segments, standing right-aligned above the nutrition table; the chosen segment is marked.
Not: two separate chips.
When it shows: M63. Its labels: M62.

#### M44 – "Alle essen" is a text button in the "Geplant" heading
Given: the meal page with two planned entries that can be eaten.
Then: the heading "Geplant" carries a text button with the words "Alle essen".
Given: one planned entry.
Then: no "Alle essen" (one plan is ticked off on its own row).
Not: an icon without words.
And: "Alle essen" ends at the right edge of the content, as everything else on the page (M59). The same rule holds for "Alle essen" in the opened meal time in "Balken" (M56).
Changed 2026-12-30 (GP18): in the opened meal time "Alle essen" stands in the bottom row, right of "Mahlzeit kopieren"; the line "Geplant" shows only when nothing was eaten, with the arrow alone.

#### M45 – The fixed button reads "Hinzufügen" with a plus before it
Given: the meal page.
Then: the fixed button at the bottom (M24) shows a plus icon followed by the word "Hinzufügen".

#### M46 – An empty meal time says "Noch nichts eingetragen"
Given: the meal page of "Frühstück" with no eaten and no planned entry.
Then: in place of "Gegessen" and "Geplant" stands the muted text "Noch nichts eingetragen".
The kcal line (M41) and the tiles still show, with 0; the switch and the nutrition table do not (M63).
Changed 2026-12-22: before, the table showed too, full of zeros. Source: F15; Session decision 2026-12-22, not yet confirmed by the user.

#### M47 – "Gegessen" and "Geplant" are bold, with air below "Gegessen"
Given: the meal page with eaten and planned entries.
Then: the headings "Gegessen" and "Geplant" are bold, as bold as the meal names in the diary's "Balken" (M51).
And: between "Gegessen" and its first row stand 8 dp.
"Bold" here, in M51 and in M52 means what the user sees: bolder than the neighbouring text. The weight comes from the app's heading style, not a weight set once for this spot (Review 2026-12-20, session decision, user may object).
Phone only, in part: whether the weights look alike.

#### M48 – Planned images: smaller in the dashed frame, slightly pale; no picture → first letter
Given: view "Balken", "Abendessen" with a planned "Skyr" with a picture and a planned "Quark" without one.
Then: the picture of "Skyr" stands smaller inside its dashed frame in the plan colour (about 24 dp inside a 32 dp frame) and slightly pale.
And: "Quark" shows its first letter "Q" in the plan colour inside the dashed frame.
Not: a grey placeholder for a planned entry without a picture.
And (Review 2026-12-20, session decision, user may object): the letter is the capital first letter, as everywhere else in the app ("skyr" → "S").
And (Review 2026-12-20, session decision, user may object): a planned entry whose picture cannot be shown on this phone (stored on another device, or it failed to load) also shows the plan-colour letter, never a grey placeholder.
Sharpens M13. Phone only, in part: how pale.
Changed 2026-12-29 (GP7): no longer pale; the picture is in full colour.
A drawn icon stands in place of the letter where an entry has one (I1).

#### M49 – After unfolding: one row of air at the bottom, a little air at the top
Sharpens M17.
| The open meal time …          | After the scroll                                                                            |
| ----------------------------- | ------------------------------------------------------------------------------------------- |
| fits once scrolled            | below its last row stands the room of M18 (the shared room above the bottom bar plus one entry row), also when it is not the last meal time; not flush on the bar |
| is taller than the visible part | its heading stands about 12 dp below the top of the visible part, not flush on it         |
An open meal time that already fits with that room does not scroll (M17).

#### M50 – The bar's parts: a rounded eaten end, a minimum width, thin gaps
Given: view "Balken".
| Meal time                     | Bar                                                                        |
| ----------------------------- | -------------------------------------------------------------------------- |
| 300 of 730 eaten              | the eaten part ends round on its right                                     |
| 5 of 730 eaten                | the eaten part is still seen as a small pill (a minimum width), not a hairline |
| 300 eaten, 200 planned, "Nach Plan" on | eaten and planned parts stand apart by a thin gap through which the background behind the bar (the card, M53) shows |
| 900 of 730 eaten              | eaten and "drüber" parts stand apart by a thin gap                         |
| 400 eaten, 700 planned, target 780, "Nach Plan" on | green up to 400, plan colour up to 780, orange up to 1.100 (M10); a thin gap between green and plan colour and between plan colour and orange |
| 900 eaten, 200 planned, target 730, "Nach Plan" on | green up to 730, then one orange part up to 1.100 for the eaten and planned kcal above the target (M10); a thin gap only between green and orange |
Changed 2026-12-22: the two rows with planned kcal above the target. Source: User 2026-12-22 ("ja, mach den teil orange"); one orange part without an inner gap: Proposal 2026-12-22, user may object.
M11 still holds: the number never stands over a gap or border.
And (Review 2026-12-20, session decision, user may object): the minimum width of a tiny eaten part does not push the other parts. The planned and "drüber" parts still end where their kcal end, and no part runs past the end of the bar. Example: target 730, 5 eaten, 725 planned, "Nach Plan" on → the planned part ends at the bar's end.
Phone only, in part: the size of the round end and the gap.

#### M51 – The meal name in the heading is bold
Given: view "Balken".
Then: the meal name ("Mittagessen") is set heavier than the macro line beside it; the weight comes from the app's heading style (see M47).

#### M52 – The chosen view's name is bold in the view choice
Given: the view choice of "Essensliste" (M1, M2), "Balken" chosen.
Then: the name "Balken" under its preview is bolder than the other view names; "Liste", "Mit Bildern" and "Tabelle" are not. The weight comes from the app's heading style (see M47).

**Group: second round, a calmer "Balken" (2026-12-22)**

Sources used below:
- **User 2026-12-22** = the user in the phone test, step 18: „aber wenn du dir den bildschirm anschaust wirkt es zusammengewürfelt. es wirkt unruhig und das gehirn muss verstehen was zu was gehört“; „zeig mir mocks“; on mock B „kombiniere b und c“; on mock E „e gefällt mir.“
- **Mock E** = canvas RaPuzXBHTUYmi7vRCRfzPB, artboards "E · B und C zusammen" (closed) and "E · aufgeklappt" (opened), chosen by the user 2026-12-22.
- **F1–F26** = the findings of the phone test 2026-12-21/22 in the session notes "tagebuch-1015-ansichten-handytest-funde.md".
- **Session decision 2026-12-22, not yet confirmed by the user** = what the session decided where the user's words and mock E do not say it.

#### M53 – All meal times stand in one card
Source: User 2026-12-22; mock E; card colour, radius and padding: Session decision 2026-12-22, not yet confirmed by the user.
Given: view "Balken", a day with "Frühstück" empty and "Mittagessen", "Abendessen" with entries.
Then: all meal times stand together in one card, with the card colour, corner radius and side padding of the budget card ("Tagesbudget").
And: a thin line separates each meal time from the next; no line above the first and none below the last.
And: the hint about open plans (M27) stands above the card, not inside it (Session decision 2026-12-22, not yet confirmed by the user).
And: heading, macro line, thick bar with its number, arrows and tap areas stay as in M7, M8, M10, M11, M14, M50 and M51.
Not: meal blocks standing loose on the page; a card per meal time.
Phone only, in part: whether the list now reads calm ("was zu was gehört").

#### M54 – An empty meal time is one line
Source: User 2026-12-22; mock E; 48 dp and the line without a target: Session decision 2026-12-22, not yet confirmed by the user.
Changes M6 (the empty meal time) and M-Q3.
Given: view "Balken"; "Frühstück" with no eaten and no planned entry, target 677 kcal.
Then: "Frühstück" is one line: the name, the arrow pointing right, and on the right "0 / 677".
Not: a bar, an image row or a down arrow.
And: at normal text size the line is exactly 48 dp high between its two dividers; it grows only with larger text.
And: the name, the arrow and "0 / 677" stand vertically centred in that line.
And: as the first or last line of the card, it keeps the card's own padding outside the 48 dp.
Changed 2026-12-22: before, the line was "at least 48 dp" with no rule for where the name stands in it. Source: phone finding 27 (about 33 against 19 dp from the divider to the middle of the name, an empty line looked airy); Session decision 2026-12-22 after finding 27, not yet confirmed by the user.
When: I tap anywhere on the line.
Then: the meal page of "Frühstück" opens (M20).
| Meal time                                  | Shows                                        |
| ------------------------------------------ | -------------------------------------------- |
| nothing eaten, nothing planned, target 677 | one line, "0 / 677" on the right             |
| nothing eaten, nothing planned, no target (pause day, share 0 %) | one line, "0" on the right, no "/ …" (as M40) |
| nothing eaten, 2 planned                   | not empty: heading, bar and image row (M7)   |
| 1 eaten                                    | not empty: heading, bar and image row (M7)   |

#### M55 – Images stand side by side, in the order of the rows
Source: F1, F4, F22; mock E; Session decision 2026-12-22, not yet confirmed by the user.
Given: view "Balken", "Mittagessen" with the rows "Pfanni Kartoffeln" (no picture), "Frische Eier", "Sonnenblumenöl", in this order when opened.
Then: the image row shows "P", then the picture of "Frische Eier", then the picture of "Sonnenblumenöl", from left to right, each whole; no image covers another, also a letter in place of a picture.
And: the order is the order of the rows when the meal time is opened (M56).
"+N" when they do not all fit: M12.
Not: images overlapping; the reverse order.
A drawn icon stands in place of the letter where an entry has one (I1).

#### M56 – Opened, the rows replace the image row
Source: User 2026-12-22; mock E ("E · aufgeklappt"); F5; the conditions and the line with only plans: Session decision 2026-12-22, not yet confirmed by the user.
Changes M14, M15 (retired) and M16.
Given: view "Balken", "Mittagessen" with 3 eaten and 3 planned entries, closed.
When: I tap its image row.
Then: the image row is gone, and in its place stand, from top to bottom:
| Line                     | Shows                                                                 |
| ------------------------ | --------------------------------------------------------------------- |
| "Gegessen"               | the word, and at its right end the up arrow                           |
| eaten rows               | the 3 eaten rows (M16)                                                 |
| "Geplant"                | the word, and at its right end the text button "Alle essen"           |
| planned rows             | the 3 planned rows (M16, M57)                                          |
| "Mahlzeit kopieren"      | the copy icon followed by the words "Mahlzeit kopieren"                |
When: I tap the line "Gegessen".
Then: the rows are hidden and the image row is back.
Given: "Abendessen" with only planned entries, opened.
Then: the first line is "Geplant" with "Alle essen" and the up arrow at its right end; a tap on that line (outside "Alle essen") closes it.
Given: "Frühstück" with only eaten entries, opened.
Then: "Gegessen" with the up arrow, the eaten rows, "Mahlzeit kopieren"; no line "Geplant" and no "Alle essen".
And: "Alle essen" and "Mahlzeit kopieren" each show under the same conditions as in the view "Liste" today; "Alle essen" acts only on the button, not on the whole line.
And: "Mahlzeit kopieren" does the same as the copy icon in the view "Liste": it copies the meal time's eaten and planned entries (Session decision 2026-12-22, not yet confirmed by the user).
Not: a row of two icons without words (F5).
Phone only, in part: whether the opened meal time reads calm.
Changed 2026-12-29 (GP7): the line "Geplant" shows only where it carries "Alle essen" or the arrow.
Changed 2026-12-30 (GP18): in the opened meal time "Alle essen" stands in the bottom row, right of "Mahlzeit kopieren"; the line "Geplant" shows only when nothing was eaten, with the arrow alone.

#### M57 – Opened in "Balken", planned rows have no dashed frame
Source: Mock E; Session decision 2026-12-22, not yet confirmed by the user.
Given: view "Balken", "Mittagessen" opened, with the planned entry "Speisequark Magerstufe".
Then: its row has no dashed frame; it stays pale, with its check button, under "Geplant" (M56).
And: the room from "Geplant" to its first row equals the room from "Gegessen" to its first row, and the room between two planned rows equals the room between two eaten rows. No room is kept for a dashed frame.
And: only where the 48 dp tap area of a check button needs it, the planned rows stand further apart, and then only so far that the 48 dp tap areas of two neighbouring check buttons do not overlap and none reaches into the line "Geplant". That is the smallest allowed gap; any room beyond it is a fail.
Changed 2026-12-22, source: phone finding 33 (about 34 against 20 dp under the words, 24 against 4 dp between the rows' images); Session decision 2026-12-22, not yet confirmed by the user.
And: the dashed frame of planned images in the image row stays (M13, M48).
And: in the view "Liste" and on the meal page the planned rows keep their look (L16, L17).
Retired 2026-12-29 (GP7): the opened rows have the dashed frame of "Liste" again and are no longer pale; the gaps of L17 hold.

#### M58 – The meal page's kcal line stands on one baseline
Source: F7; Session decision 2026-12-22, not yet confirmed by the user.
Given: the meal page of "Mittagessen", 549 eaten, target 788, 473 planned.
Then: "549", "/ 788 kcal" and "+473 geplant" stand on one text baseline.
Not: the big number standing higher than the small texts.

#### M59 – "Alle essen" ends at the content's right edge
Source: F9; Session decision 2026-12-22, not yet confirmed by the user.
Given: the meal page with two planned entries; and view "Balken" with a meal time opened that has two planned entries.
Then: the right end of the text "Alle essen" lines up with the right end of the other content (the kcal of the rows, the switch).
Not: "Alle essen" ending about 11 dp short of the edge.
Changed 2026-12-30 (GP18): in the opened meal time "Alle essen" stands beside "Mahlzeit kopieren"; the rule holds while both fit in one row.

#### M60 – The meal page fades out softly above "Hinzufügen"
Source: F10; Session decision 2026-12-22, not yet confirmed by the user.
Given: the meal page, scrolled so that content stands behind the fixed button.
Then: the content fades out softly above "Hinzufügen", over the same height as the diary fades above the bottom bar (home K20, K21).
Not: a hard edge that cuts the content.
Phone only, in part: how soft the fade looks.

#### M61 – On another day the meal page names the day
Source: F11; Session decision 2026-12-22, not yet confirmed by the user.
| Day of the meal page | Under the title "Mittagessen" |
| -------------------- | ----------------------------- |
| today                | nothing                       |
| Sunday 20 December, seen on 22 December | "So, 20. Dez." (the date format of the diary header, R1) |
| tomorrow             | the date in the same format   |

#### M62 – The switch labels: centred, and whole at large text
Source: F12, F23; Session decision 2026-12-22, not yet confirmed by the user.
Sharpens M32 and M43.
Given: the meal page with planned entries.
Then: in each half its whole content stands centred: in the chosen half the check mark plus the label, in the other half the label alone. This holds whichever half is chosen.
And: in the chosen half the check mark stands to the left of the label, on the same line; both labels stand on the same line height, at normal text size on phones 360 dp and 384 dp wide.
And: for that the switch may take the full width of the content (this overrides "right-aligned" in M43 where needed).
Not: empty room kept in a half for a check mark that is not there; the check mark above the label.
Given: text size 200 % on a phone 360 dp wide.
Then: both labels are fully visible: no letter cut at the top, the bottom or the round ends, no "…"; a label may wrap, and the switch grows in height if it does.
And: the check mark does not touch the switch's outline, and no letter comes closer than 4 dp to the outline.
And: the 4 dp are measured from every drawn letter and from the check mark to the outline as it is really drawn, the round ends included, at widths 360, 384 and 411 dp and at text sizes 130 %, 160 % and 200 %.
And: if the words do not fit that way, the label may shrink, but never below its size at text size 100 %.
Changed 2026-12-22: how the 4 dp are measured, and the shrinking with its lower limit. Source: phone finding 40 (at 200 % the last letter of "Mit Geplantem" touched the round end); Session decision 2026-12-22, not yet confirmed by the user.
Changed 2026-12-22: the check mark beside the label, the full width, the 4 dp at 200 %. Source: phone findings 30 and 35 (2026-12-22: the check mark stood above "Mit Geplantem" and pushed it about 8 dp lower than "Gegessen"; at 200 % the check mark touched the top edge); Session decision 2026-12-22, not yet confirmed by the user.

#### M63 – The switch and the table show only when they say something
Source: F13, F15, F25; Session decision 2026-12-22, not yet confirmed by the user.
| Meal time                          | Switch | Nutrition table              |
| ---------------------------------- | ------ | ---------------------------- |
| eaten and planned entries          | shows (M22) | shows, counts as the switch says |
| only eaten entries                 | none   | shows, counts what was eaten |
| only planned entries               | shows, starts on "Mit Geplantem" whatever "Nach Plan" says | shows, counts as the switch says |
| nothing eaten, nothing planned     | none   | none (M46)                   |
And: the head of the table carries no second text "Mit Geplantem" or "Gegessen" on this page (M21).

#### M64 – The copy icon on the meal page shows only with something to copy
Source: F16; Session decision 2026-12-22, not yet confirmed by the user.
| Meal time                      | Copy icon on the meal page |
| ------------------------------ | -------------------------- |
| at least one eaten or planned entry | shows                 |
| nothing eaten, nothing planned | none                       |

#### M65 – In a planned row, kcal and amount keep 8 dp to the check button
Source: F6; Session decision 2026-12-22, not yet confirmed by the user.
Given: a planned row with its check button, in "Liste", opened in "Balken" or on the meal page.
Then: between the right end of its kcal and of its amount and the check button as it is drawn stand at least 8 dp. The 8 dp are measured to the drawn button, not to its larger, invisible tap area (48 dp).
And: the F, K and E columns of the planned row stand at the same horizontal positions as those of an eaten row of the same meal time, also in "Liste" and on a phone 360 dp wide (L3).
And: the same holds in the rows opened in "Balken", which are narrower than in "Liste" because of the card's padding (M53): F, K and E of eaten and planned rows stand at the same x, whether the kcal of the planned row has 1, 2, 3 or 4 digits (e.g. "5 kcal", "60 kcal", "600 kcal", "1.200 kcal"). Changed 2026-12-22, source: phone finding 32 (in "Balken", a planned row with "600 kcal" had K and F 2–3 dp further left); Session decision 2026-12-22, not yet confirmed by the user.
Changed 2026-12-22: the gap is measured to the drawn button, and the columns stay in line. Source: Session decision 2026-12-22, not yet confirmed by the user (measured on the build: with the gap counted to the tap area, the planned row's macro line shrank and its columns moved by 1 dp).
Sharpens L16.
Changed 2026-12-28 (K153): the kcal left the right side for the amount bar;
the 8 dp hold for the amount. "1, 2, 3 or 4 digits" now means the kcal in
the bar; the columns stay in line as the pieces have one width (K152).

#### M66 – In the view choice, the large tile in "Liste" shows the dashed frames whole
Source: F19; Session decision 2026-12-22, not yet confirmed by the user.
Given: the view choice of "Essensliste" is open (M1), "Liste" is chosen, and the day has planned entries.
Then: in the tile "Essensliste" shown large above the views (M1, M4, M5), each planned row's dashed frame shows whole, left and right included, as in the diary.
And: the small preview drawings under it, one per view (M2), stay as they are; they need no dashed frame.
Not: in the large tile, a planned row's frame cut at the left and right, so that only its top and bottom lines show.

#### M67 – The "Soll-Strich" switch says what happens to the food list
Source: F21; asked for by the orchestrator 2026-12-22; Session decision 2026-12-22, not yet confirmed by the user.
Given: the menu "Tagesbudget" (M36).
Then: under the switch "Soll-Strich" stands, in German, „Aus: Die Essensliste zeigt die Liste statt der Balken.“; in English "Off: the food list shows the list instead of the bars."
And: the text stands there with the switch on and with it off.

#### M68 – The first letter in place of a photo shows whole, at every text size
Source: session finding 2026-12-22 in a rendered picture at 200 % (the "S" cut off at the bottom of its tile); proposal, user may object.
Given: view "Balken", a meal time with an eaten and a planned entry, both without a photo.
| Text size      | Then, eaten tile and planned tile                                                                  |
| -------------- | -------------------------------------------------------------------------------------------------- |
| 100 %          | the letter looks as it did before (M48, M55)                                                        |
| 130 % to 200 % | the letter shows whole and centred inside its tile; where it does not fit, it gets smaller        |
And: the planned letter stays clear of its dashed frame.
Not: a letter cut off at the edge of its tile or running over the dashed frame.
Sharpens M48 and M55.

Open questions for the user (#1015, step 2):

None open.

Answered questions:

- **M-Q6** (M10, F2), answered 2026-12-22 by the user ("ja, mach den teil
  orange", asked at 400 eaten + 700 planned, target 780): with plans
  counted, everything above the target is orange, also when only planned;
  see M10.
- **Finding 31** (M11), answered 2026-12-22 by the user ("Ja, ins Grüne"):
  the number stands in the green part whenever it fits there; the 45 %
  rule is gone; see M11.

- **M-Q2** (M6, M19, R9), answered 2026-12-22 by the user ("ja, lass die
  liste so"): "Liste" keeps leaving out empty meal times (R9).

- **M-Q5** (M10, M11), answered 2026-12-19 by the user ("mach den soll
  strich pflicht …"; "Ja, einschalten"): "Balken" needs "Soll-Strich" on;
  see M36–M40.
- **M-Q1** (M3), answered 2026-12-19 by the user ("balken für alle, liste
  optional"): existing users also get "Balken" after the update; "Liste"
  stays selectable through "Ansicht".
- **M-Q3** (M6), closed 2026-12-19 by the accepted prototype: an empty meal
  time shows only heading and empty bar, no image row, no down arrow.
  Replaced 2026-12-22 by M54 (one line, no bar; User 2026-12-22, mock E).
- **M-Q4** (M10, M11), closed 2026-12-19 by the accepted prototype: the
  number stays eaten / target; the planned part has its own "+N"; only the
  eaten part counts for the 45 % rule. The 45 % rule is gone since
  2026-12-22 (finding 31, M11).

## Gezeichnete Icons an Einträgen (#967)

Numbered **I1 ff.**, because K, R, W, T, P, B, L, D, E and RA are taken.
Sources: the #967 comment of 2026-12-22 (user decisions of 2026-12-21 and
2026-12-22, "So funktioniert es"); mock C "Tagebuch"
(https://claude.ai/artifact/RBFesxRWDqogPRMY3HZCbj, column C only);
proposals 2026-12-22, user may object. The shared rules are G1–G15 in
`lib/core/widgets/CRITERIA.md`; tests use a fake server.

Mock C "Tagebuch" also shows icons on "Haferflocken mit Skyr", "Cappuccino"
and "Hähnchen mit Reis", which look like meals or entries typed by hand.
The user allowed only names from the shopping list, the Vorrat and recipe
lines to go to the server, so these entries are not asked until question Q1
of #967 is answered (core widgets G3).

#### I1 – An entry takes the icon of what it came from
Source: decision 2026-12-21 (icon set C); mock C "Tagebuch"; core widgets
G1, G15; proposal 2026-12-22 for planning and copying.
Given: the Vorrat item "Banane" has no picture and the icon `banane`.
| How the entry came to be                                              | The entry shows | Sent to the server |
| --------------------------------------------------------------------- | --------------- | ------------------ |
| I eat "Banane" from the Vorrat                                        | `banane`        | nothing            |
| I pick a product "Bananen" without picture in the search and eat it straight into the diary (it lies in the Vorrat as used up); the fake server answers `banane` | "B", then `banane` | "Bananen", as a Vorrat item (core widgets G15) |
| I plan "Banane" for tomorrow, then eat the plan                       | `banane`, also on the plan row | nothing |
| I copy the entry "Banane" to another day                              | `banane`        | nothing            |
| "Banane" is one food of a combined meal entry                         | `banane` on its row when the entry opens | nothing |
| "Banane" is offered in the Vorrat picker of the diary                 | `banane`        | nothing            |
And: an entry whose food has a picture keeps the picture, as today.
And (core widgets G1; added 2026-12-22 with the views of #1015): this holds
in every view of the "Essensliste", wherever an entry shows its picture or
its first letter: the rows of "Liste", the image row of "Balken" (M12, M13,
M55), the rows opened in place (M56) and the page of a meal time. A planned
entry keeps the dashed frame and plan look of M48, with `banane` inside in
place of the letter.
Phone only: how the drawing looks in the entry row, light and dark.

#### I2 – An entry typed by hand is not asked
Source: decision 2026-12-22 (only names from the shopping list, the Vorrat
and recipe lines); core widgets G3; question Q1 of #967.
Given: the fake server would answer for every name.
| Entry                                                               | The household holds                         | The entry shows | Sent |
| ------------------------------------------------------------------- | ------------------------------------------- | --------------- | ---- |
| "Cappuccino" typed by hand                                          | nothing named "Cappuccino"                  | "C"             | nothing |
| "Banane" typed by hand                                              | the Vorrat item "Banane" with `banane`      | `banane`        | nothing |
| "Hähnchen mit Reis" estimated by the AI ("Mit KI schätzen")          | nothing named so                            | "H"             | nothing |
| a recipe "Hähnchen mit Reis" eaten                                  | nothing named so                            | the recipe picture of cookbook_new BI1 as it was when the entry was saved: own photo, else AI picture, else the four heaviest ingredients, else "H" | nothing |
Changed 2026-12-23: the last row read "the recipe's photo, else H"; it now
follows cookbook_new BI1 and BI3 (User 2026-12-23, answers 2 and 2b; an
entry keeps the picture it was saved with, proposal 2026-12-23, user may
object).

M69 (Look): in the view "Balken", the grey surface behind the drawn icon of a planned entry is a rounded square that follows the dashed frame (M48, I1), like the icon surfaces everywhere else, never a circle; size, paleness, the first letter of M48 and a planned entry with a photo stay as they are. Source: session, phone test 2026-12-23, user may object (the circle inside the dashed square looks untidy).

## Rezept-Pläne nach dem Kochen und Foto beim Eintragen (#1043, #987, #989)

Written 2026-12-23 for the package "Kochbuch, Planen, Utensilien". The
sources are named in `lib/features/cookbook_new/CRITERIA.md`, section
"Kochbuch, Planen, Utensilien"; the main ones here:

- **User 2026-12-23 (5)** = "Ja, von selbst": after cooking, the plan gets
  the real values without asking, and ticking it off then takes a portion
  from the Vorrat.
- **mock 4** = board "Planen und nach dem Kochen": the planned row before
  cooking ("≈ 324 kcal", "1 Portion", "Geschätzt, noch nicht gekocht") and
  after cooking ("351 kcal", "Gekocht, im Vorrat" in the plan colour).
- **Proposal 2026-12-23** = the session's rules that hang on question 5
  (earliest days first; another household member's cooking; eaten stays;
  a discarded meal falls back; a deleted recipe deletes no plan), and the
  coordinator's 2026-12-23 rule that plans take the real values whichever
  version was cooked; user may object.
- **User 2026-12-23 macro order** = relayed by the orchestrator: „Fett,
  Kohlenhydrate und Eiweiß sollen appweit in der reihenfolge stehen.“ Every
  macro line here reads kcal, then "F", "K", "E", against mock 4 (E, K, F).
  The app's shared macro line is changed to this order by a separate task
  for the whole app; RP1, RP2 and RP12 depend on it. Older diary criteria
  outside this section that still list protein, carbs, fat in that order
  are not changed here. (The whole-app task changed them 2026-12-24, K74 and K75.)

"Recipe plan" means a plan of a Kochbuch recipe (cookbook_new P1–P4). A plan
"linked" to a cooked meal takes its values from that meal and is ticked off
from it. Plans are private: each person's phone links only that person's
plans.

#### RP1 – Before cooking, a recipe plan shows its estimate
Source: mock 4 ("Tagebuch: geplant"); User 2026-11-18 (#987); User
2026-12-23 macro order.
Given: I planned "Shakshuka" (never cooked, ≈ 324 kcal, F 21, K 16, E 19)
for Thursday, Abendessen (cookbook_new P2).
When: I open Thursday in the diary.
Then: the planned row (dashed frame, check button, L16) shows the recipe
picture, "Shakshuka", "≈ 324 kcal", "1 Portion", the macro line F 21, K 16,
E 19, and under it "Geschätzt, noch nicht gekocht".
And: a recipe plan made from last-cooking values (cookbook_new P2, row 2)
that is not linked (RP11) shows its kcal without "≈" and no line under it
(proposal 2026-12-23, user may object: no new text for it); a linked one
shows "Gekocht, im Vorrat" (RP11).
And: once its own version was cooked, a plan from today on that got no
portion shows the last cooking's values without "≈" and without the line;
only a plan of a never-cooked version, or on a past day, keeps the estimate
(RP3; proposal 2026-12-24, user may object).
And: a recipe plan row never shows "Fehlt im Vorrat"; the shopping list
still offers the missing ingredients (proposal 2026-12-24, user may object).
Changed 2026-12-28 (RP13, Session 2026-12-28, user may object): "without
'≈'" for last-cooking values holds only when that cooking had no line
"nicht gewogen" without a weight; else they show "≈".

#### RP2 – After cooking, the plans of the recipe take the real values by themselves
Source: User 2026-12-23 (5); mock 4 ("Tagebuch: nach dem Kochen");
coordinator 2026-12-23 (whichever version was cooked), proposal, user may
object.
The rows below are about my plans that are not linked yet; a plan already
linked to a meal stays with it (RP10).
After a cooking, any version counts, because people eat what was cooked.
When planning, a version I pick on purpose is not tied to a meal of another
version, because I mean to cook that one (RP11).
Given: plans "Shakshuka" for Thursday and Saturday, never cooked, ≈ 324
kcal; today is Wednesday.
When: "Shakshuka" is cooked: 4 portions, 351 kcal, F 22, K 17, E 22 per
portion, and "Fertig" is tapped.
Then: without any question both plans show "351 kcal" without "≈", the macro
line F 22, K 17, E 22 (User 2026-12-23 macro order), and "Gekocht, im
Vorrat" in the plan colour.
| Cooking that ends with "Fertig"                                  | My plans of "Shakshuka"                       |
| ---------------------------------------------------------------- | --------------------------------------------- |
| the original, on my phone                                        | linked to the new meal, real values            |
| version "Scharf", while my plans were made for the original      | linked to the new meal, real values of "Scharf" |
| "Wie letztes Mal"                                                | linked to the new meal, real values            |
| cooked by my partner on their phone                              | linked as soon as my phone sees the new meal (RP9) |
| "Frei kochen" of a dish also called "Shakshuka", no recipe       | unchanged                                      |
| another recipe with the same name "Shakshuka"                    | unchanged                                      |
How the meal reaches the Vorrat decides how many plans can be linked:
| After "Fertig"                                                        | My plans of "Shakshuka" (Thursday, Friday, Saturday, Sunday) |
| --------------------------------------------------------------------- | ------------------------------------------------------------ |
| all 4 portions go into the Vorrat                                     | all four linked                                              |
| "Jetzt essen" ate 1 portion at once, 3 go into the Vorrat             | Thursday, Friday, Saturday linked; Sunday not linked, shows the last cooking's values (RP3) |
| "Jetzt essen" ate all 4 portions at once, none goes into the Vorrat   | none linked; all show the last cooking's values, no "≈", no line (RP3) |
And: "Jetzt essen" ticks off no plan, as today; a plan for today stays a
plan after "Jetzt essen" (proposal 2026-12-23, user may object).
And: recipe plans saved before this package, also reminders without kcal,
are linked like any other recipe plan when the recipe is cooked; until then
they stay as they are (proposal 2026-12-23, user may object).
Changed 2026-12-28 (RP13, Session 2026-12-28, user may object): every "no
'≈'" in this criterion and in RP3, RP6 and RP11 holds only when the cooking
had no line "nicht gewogen" without a weight; else the values show "≈".
Plans that are not recipe plans stay as they are: a plan of the cooked meal
made on its eat page (inventory K35) is already the meal's; plans of Vorrat
items, of foods from the search, quick entries and reminders do not change.

#### RP3 – More plans than portions: the earliest come first
Source: proposal 2026-12-23, user may object ("Mehr Pläne als Portionen →
früheste Tage zuerst, der Rest bleibt wie geplant"); order within a day by
meal: proposal 2026-12-23, user may object.
Given: today is Wednesday; my plans of "Shakshuka": Thursday Abendessen,
Friday Mittagessen, Friday Abendessen, Saturday Abendessen, Sunday
Mittagessen; never cooked, ≈ 324 kcal.
When: it is cooked with 3 portions.
Then: Thursday Abendessen, Friday Mittagessen and Friday Abendessen are
linked and show the real values with "Gekocht, im Vorrat".
And: Saturday and Sunday are not linked; they show the values of the last
cooking without "≈" and without the line "Geschätzt, noch nicht gekocht",
because the recipe is no longer never cooked (User 2026-11-18, #987: the
estimate shows only while the recipe was never cooked; applied by the
coordinator 2026-12-24).
| Unticked plan, not linked after the cooking                     | Plan shows                                            |
| --------------------------------------------------------------- | ----------------------------------------------------- |
| for today or later, its version was cooked                      | the last cooking of its version, no "≈", no line      |
| for today or later, its version was never cooked (e.g. "Scharf" planned, only the original cooked) | its estimate, "≈", "Geschätzt, noch nicht gekocht" |
| on a past day (RP4)                                             | as it was                                             |
Changed 2026-12-24: the plans without a portion stayed "≈ 324 kcal" with
"Geschätzt, noch nicht gekocht".
Within one day the order is Frühstück, Mittagessen, Abendessen, Snack.
Changed 2026-12-29: then the plans without a meal (GP14).

#### RP4 – Plans on past days are not linked
Source: proposal 2026-12-23, user may object.
Given: an unticked plan "Shakshuka" on Monday (past) and one on Thursday;
today is Wednesday.
When: "Shakshuka" is cooked.
Then: only the Thursday plan is linked; the Monday plan stays as it was.
And: a plan for today is linked, whatever meal time it has.

#### RP5 – Ticking off a linked plan takes one portion from the Vorrat
Source: User 2026-12-23 (5); CONTEXT.md (Eintrag mit Vorrat-Abzug,
Rückbuchung); RA rows above ("a plan eaten as planned that took stock from
the Vorrat").
Given: the Thursday plan of RP2 is linked; the meal "Shakshuka" has 4
portions in the Vorrat.
When: on Thursday I tick it off (check button).
Then: the diary entry "Shakshuka", 1 Portion, 351 kcal counts as eaten, and
the meal has 3 portions left.
When: I tap "Rückgängig".
Then: the plan is back, linked, and the meal has 4 portions again.
When: I later delete the eaten entry.
Then: the portion goes back to the meal (today's stock question, as for any
entry that took from the Vorrat).
RP5 holds for a cooking that gave one meal kept in portions: one tap, no
question. A cooking with several meals, or a meal kept in pieces: RP12.

#### RP6 – Ticking off a plan that is not linked takes nothing, as today
Source: existing behaviour ("Abhaken bucht ohne Vorrat"); RP3; RP11.
| Plan, not linked                                                   | Ticking off                                  |
| ------------------------------------------------------------------ | -------------------------------------------- |
| the Saturday plan of RP3 (today or later, its version cooked, not linked) | counts as eaten with the last cooking's values, e.g. "351 kcal", no "≈"; takes nothing |
| a plan whose version was never cooked                              | counts as eaten with its estimate, e.g. "≈ 324 kcal"; takes nothing |
| a plan on a past day (RP4)                                         | counts as eaten with the values it shows ("as it was", RP3); takes nothing |
| a plan of RP11 without a free portion (466 kcal, last cooking)     | counts as eaten with "466 kcal"; takes nothing |
| a plan of RP11 whose selected version differs from the meal's      | counts as eaten with that version's values; takes nothing |
Only a linked plan takes a portion (RP5).

#### RP7 – Eaten stays, a discarded meal falls back, a deleted recipe deletes no plan
Source: proposal 2026-12-23, user may object ("Schon Gegessenes bleibt, wie
es ist. Wird das Gekochte verworfen, fällt der Plan auf die Werte davor
zurück; ein gelöschtes Rezept löscht keinen Plan").
| What happens after the plans were linked (RP2)              | Plans                                                                  |
| ------------------------------------------------------------ | ---------------------------------------------------------------------- |
| a plan was ticked off (eaten)                                | that entry stays as it is, with its values and its portion             |
| the meal is discarded from the Vorrat                        | the unticked plans are no longer linked and show what the recipe shows now for the plan's version (see below) |
| the recipe is removed from the Kochbuch                      | every plan stays, linked ones stay linked to the meal                  |
| the recipe is removed, then the meal is discarded            | the unticked plans are no longer linked and keep the values they have  |
| the recipe is removed and "Rückgängig" tapped                | nothing changes at the plans                                           |
A plan that loses its meal while the recipe exists shows the values the
recipe shows at that moment for the plan's version:
| Plan's version at that moment             | Plan shows                                                       |
| ----------------------------------------- | ---------------------------------------------------------------- |
| cooked (the discarded cooking counts, LK8) | its last cooking, e.g. "351 kcal", no "≈", no line "Geschätzt, noch nicht gekocht" |
| never cooked                              | its estimate, e.g. "≈ 324 kcal", with "Geschätzt, noch nicht gekocht" |
Source for the values after losing the meal: coordinator 2026-12-23,
proposal, user may object.

#### RP8 – Fewer portions than linked plans: the latest fall back
Source: proposal 2026-12-23, user may object (follows RP3: plans are not a
reservation, inventory K37).
For a cooking with several meals or a meal in pieces, "portions left"
means the count of RP12 (at least 1 while anything is left).
Given: the meal "Shakshuka" has 3 portions; my plans Thursday, Friday and
Saturday are linked.
When: 2 portions are eaten from the Vorrat another way (eat page, or my
partner), so 1 portion is left.
Then: Thursday stays linked; Friday and Saturday are no longer linked and
show what the recipe shows now for their version, as in RP7 (last cooking
without "≈" and without a line, or the estimate with both).
When: I tick off a linked plan and the meal has no portion left at that
moment (e.g. my partner just ate the last one).
Then: nothing is taken and no stock goes below 0; the plan counts as eaten
with its values, without taking from the Vorrat.

#### RP9 – Another household member cooked: my phone links my plans
Source: proposal 2026-12-23, user may object ("Kocht jemand anderes im
Haushalt, stellt mein Handy meinen Plan um, sobald es das Gericht sieht").
Given: I have plans "Shakshuka" for Thursday and Friday; my partner cooks
"Shakshuka" with 4 portions on their phone and taps "Fertig".
When: my phone has the new meal (now, or the next time the app opens with
network).
Then: my two plans are linked, as in RP2 and RP3.
And: my partner's own plans are linked on my partner's phone; the two
phones do not reserve portions for each other, so RP8 holds when both
eat.

#### RP10 – Cooking again links the plans that are not linked yet
Source: proposal 2026-12-23, user may object (follows RP2 and RP3).
Given: the meal of the first cooking of "Shakshuka" has 1 portion left and
my Thursday plan is linked to it; my Saturday plan is not linked.
When: "Shakshuka" is cooked again with 4 portions.
Then: the Thursday plan stays linked to the first meal; the Saturday plan is
linked to the new meal and shows the new values.
And: a plan linked at planning time (RP11) counts as linked here and stays
with its meal.

#### RP11 – A new plan of a recipe whose meal is still in the Vorrat is linked at once
Source: cookbook_new P2 (the plan takes the last cooking's values);
coordinator 2026-12-23, proposal, user may object (linked at once to a free
portion; no free portion or another version: not linked).
Why another version is not linked: when I pick another version while
planning, I mean to cook that one; after a cooking, by contrast, any version
counts, because people eat what was cooked (RP2).
Given: "Linsensuppe" (original) was cooked on Monday (466 kcal); its meal has
2 portions left in the Vorrat. A portion is free when no other linked plan
of mine uses it.
When: today I plan it through "Planen" (cookbook_new P1) for the days below.
| Situation at planning time                                          | New plan                                                                       |
| ------------------------------------------------------------------- | ------------------------------------------------------------------------------ |
| no linked plan of mine uses the meal; I plan Thursday               | linked to the meal; "466 kcal", no "≈", "Gekocht, im Vorrat"                    |
| I plan Thursday, Friday and Saturday at once                        | Thursday and Friday linked (earliest first, RP3); Saturday not linked: "466 kcal", no "≈", no line |
| my Wednesday and Thursday plans already use both portions; I plan Friday | not linked: "466 kcal", no "≈", no line                                    |
| version "Scharf" selected; the meal comes from the original         | not linked; the plan keeps the values of "Scharf" (its last cooking, or its estimate with "≈") |
| the meal's portions are all eaten                                   | not linked: "466 kcal", no "≈", no line                                         |
And: planning itself still takes no stock and no portions (inventory K37);
only ticking off a linked plan takes a portion (RP5).
And: my partner's plans do not count when I look for a free portion (RP9).
And: a plan that is not linked here is linked by the next cooking (RP10).

#### RF1 – Logging a cooked meal offers a photo for the recipe
Source: #989 ("Foto beim Essen": logging the meal offers the photo again
while the recipe has no picture; a photo added there becomes the recipe
picture); agreement with Paket 2 2026-12-23 (logging always offers it while
the recipe has no own photo, also without "Später" before); cookbook_new
KI8 (an AI picture is no photo); proposal 2026-12-23, user may object (the
same card as cookbook_new FF1 with its first sentence only; which ways
offer it).
Given: "Linsensuppe" has no own photo; its last cooking's meal is in the
Vorrat.
When: I open the eat page of that meal.
Then: a card reads "Möchtest du für das Rezept ein Foto hinzufügen?" with
"Ja" and "Später"; "Ja" and its errors work as cookbook_new FF3, "Später"
hides it for this time.
And: logging the meal works the same with or without answering the card.
| Way I log                                                         | Card shows                         |
| ----------------------------------------------------------------- | ---------------------------------- |
| eat page of the meal of the recipe's last cooking, no own photo   | yes                                |
| same, the recipe has only an AI picture                           | yes                                |
| same, the recipe has an own photo                                 | no                                 |
| eat page of a meal of an older cooking of the recipe              | no (it no longer finds its recipe) |
| ticking off a linked plan (RP5)                                   | no (one tap, no page)              |
| "Jetzt essen" on "Guten Appetit"                                  | no (the photo question of FF1 is on that page) |
| a meal from "Frei kochen" without "Ins Kochbuch"                  | no (no recipe)                     |
| a combined meal or several-food entry that holds the meal         | no                                 |
Phone only: where the card sits on the eat page, light and dark.

#### RP12 – Several meals or a meal in pieces: ticking off asks how much I took
Source: User 2026-12-23, answer 10 ("Ja, nachfragen"): when a cooking gave
several meals, or a meal kept in pieces, ticking off a linked plan asks how
much I took; one meal kept in portions stays one tap (RP5). Details:
coordinator 2026-12-23, proposal, user may object (the sheet, what is
prefilled, how plans are counted, the title "Wie viel hast du genommen?" and
the button "Eintragen").

How such a cooking counts for plans. A cooking counts as many portions as
it was cooked for (cookbook_new LK2). RP2, RP3 and RP11 link at most that
many of my plans, earliest first. What is left counts as that number times
the share of its kcal still in the Vorrat, rounded down, but at least 1
while anything of the cooking is left, and 0 only when nothing is left
(proposal 2026-12-23, user may object); RP8 and the free portions of RP11
use this count.
| Cooking                                                      | Left in the Vorrat              | Counts as left |
| ------------------------------------------------------------ | ------------------------------- | -------------- |
| cooked for 4: Nudeln 4 portions, Soße 4 portions, 2.800 kcal | all                             | 4              |
| same                                                         | 1.400 kcal of the 2.800         | 2              |
| same                                                         | only Soße, 1.000 kcal           | 1              |
| cooked for 4: Frikadellen, 12 pieces, 2.400 kcal             | 12 pieces                       | 4              |
| same                                                         | 5 pieces (1.000 kcal)           | 1              |
| same                                                         | 1 piece (200 kcal)              | 1 (at least 1) |
| same                                                         | nothing                         | 0              |

What a linked plan shows before ticking off: "1 Portion", the values per
portion of the cooking (cookbook_new LK2), and "Gekocht, im Vorrat".
| Cooking                                          | Linked plan shows        |
| ------------------------------------------------ | ------------------------ |
| Nudeln and Soße, cooked for 4, 2.800 kcal        | "700 kcal", "1 Portion"  |
| Frikadellen, 12 pieces, cooked for 4, 2.400 kcal | "600 kcal", "1 Portion"  |

Given: a linked plan of such a cooking.
When: I tick it off.
Then: a sheet from below opens with the title "Wie viel hast du
genommen?". It lists every meal of that cooking that still has something
left, each with its own amount in its own unit (portions or pieces), and
shows the kcal with fat, carbs and protein ("F", "K", "E", in this order,
User 2026-12-23 macro order) of what is chosen, in the fixed macro colours.
| Cooking                                       | Sheet lists, prefilled                           | "Eintragen" works        |
| --------------------------------------------- | ------------------------------------------------ | ------------------------ |
| Frikadellen, 12 pieces cooked for 4, 12 left  | Frikadellen, 3 Stück (the share of one portion)  | yes                      |
| same, 2 pieces left                           | Frikadellen, 2 Stück (no more than is left)      | yes                      |
| Nudeln 4 and Soße 4 portions, cooked for 4    | Nudeln 0 Portionen, Soße 0 Portionen             | once something is chosen |
| Nudeln eaten up, Soße 3 portions left         | only Soße, 0 Portionen                           | once something is chosen |
| Chili in two pots of 4, cooked for 8          | both Chili pots, 0 Portionen each                | once something is chosen |
Several meals are not prefilled: one portion from each would count double
when one dish was split over two pots.
And: I can change each amount; an amount above what is left of that meal
cannot be chosen.
When: I choose Nudeln 1 Portion and Soße 1 Portion and tap "Eintragen".
Then: the plan becomes an eaten diary entry with exactly the values of what
I chose; exactly 1 portion Nudeln and 1 portion Soße are taken from the
Vorrat.
When: I tap "Rückgängig".
Then: the plan is back, linked, and the Vorrat holds what it held before.
When: I close the sheet (X, scrim, back, or dragging it down).
Then: the plan stays unticked and linked; nothing is taken.
And: deleting the eaten entry later gives back what it took (Rückbuchung,
today's stock question).
And: when nothing of the cooking is left at that moment, RP8 holds: no
sheet, the plan counts as eaten with its values, nothing is taken.
And (proposal 2026-12-24, user may object): "Alle wie geplant gegessen"
first ticks off at once every plan that needs no question, then opens this
sheet for each remaining plan, one after another.
And (proposal 2026-12-24, user may object): after "Anders teilen" of the
meal, a linked, unticked plan stays linked at one portion of the new
sharing (e.g. 4 portions shared into 5: "1 Portion", 560 kcal instead of
700).
Phone only: the sheet in light and dark and at text size 2.0.

#### RP13 – A plan with the values of a cooking with a "nicht gewogen" line shows "≈"
Source: Session 2026-12-28, user may object (estimated values carry "≈",
as cookbook_new R3 and ZS4); cookbook_new ZS4 (when a cooking's values are
estimated: a line "Nicht wiegen" whose weight was never given); kochmodus
P43. It changes every "no ≈" of RP1, RP2, RP3, RP6 and RP11 for a cooking
of that kind; the lines "Gekocht, im Vorrat" and "no line" stay.
Given: plans "Shakshuka" for Thursday and Saturday, never cooked, ≈ 324
kcal; today is Wednesday. "Shakshuka" is cooked with 351 kcal, F 22, K 17,
E 22 per portion and "Fertig" is tapped.
| The cooking                                                    | Thursday plan (linked, RP2)              | Saturday plan, not linked (RP3: 1 portion cooked into the Vorrat) | Saturday plan ticked off (RP6) |
| -------------------------------------------------------------- | ---------------------------------------- | ----------------------------------------------------------------- | ------------------------------ |
| "1 TL Salz" "Nicht wiegen", its estimate came                  | "≈ 351 kcal", "Gekocht, im Vorrat"       | "≈ 351 kcal", no line                                             | eaten with "≈ 351 kcal"        |
| "1 TL Salz" "Nicht wiegen", then weighed 2 g in a step (P43)   | "351 kcal", "Gekocht, im Vorrat"         | "351 kcal", no line                                               | eaten with "351 kcal"          |
| every line weighed, taken or weggelassen                       | "351 kcal", "Gekocht, im Vorrat"         | "351 kcal", no line                                               | eaten with "351 kcal"          |
| the next cooking of the same version has no "Nicht wiegen" line | its values without "≈" (RP10)            | the new last cooking, no "≈"                                      | as that row                    |
And: the page opened from such a plan shows "≈" as M70 says.
And: a plan of a never-cooked version keeps "Geschätzt, noch nicht gekocht"
as before.
Must not: "Geschätzt, noch nicht gekocht" under a plan of a cooked version;
the values of such a cooking without "≈" in a plan.

## Reihenfolge der Nährwerte (#1043)

K74 (Look): The budget card at the top of the diary lists the macros from the top as "Eiweiß", "Kohlenh.", "Fett", in the view "Übrig" and in the view "Gegessen". Everywhere else in the diary the order is fat, carbs, protein: the macro line of a food row and of a meal reads "F", "K", "E" (L1), and a screen reader reads that line as "Fett …, Kohlenhydrate …, Eiweiß …". Source: User 2026-12-23, "Fett, Kohlenhydrate und Eiweiß sollen appweit in der reihenfolge stehen."; for the budget card User 2026-12-27, "bei tagebuch sollen die makros mir eiweiß, kh und fett sein reihenfolge. aber nur oben im tageswidget. sonst über all in der app die reihenfolge fett, kh, eiweiß behalten."

K75 (Look): The diary's "Nährwerte" tile (in "Balken", "Ringe" and "Zahlen"), the three macro tiles of the meal page (M42) and the small preview of the view "Tabelle" (M2: its three coloured dots) name the macros in the order fat, carbs, protein, read from left to right and then from top to bottom. Source: User 2026-12-23, "Fett, Kohlenhydrate und Eiweiß sollen appweit in der reihenfolge stehen."

## Essen-Seite aus dem Tagebuch (2026-12-23)

The diary entry page and the plan page get the new amount of the eat page:
no ruler, a number with a portion list, docked above the keyboard. The
shared rules, the words "dock" and "portion list", and all sources are in
`lib/features/inventory/CRITERIA.md`, section "Essen-Seite: Menge sofort
offen, ohne Regler" (K102–K119, K149). This section holds only what differs on
the two diary pages. Since 2026-12-24 the head of both pages (picture left,
name, macros, table always open) is in the same file, section "Kopf,
Tabelle und Zutatenliste nach dem Handytest" (K125–K138). (Changed
2026-12-25, user, second phone test, finding 7: the head is no longer fixed
in place; it scrolls with the page, only the top row stays, inventory K128,
K150, K151. Retired: "fixed in place".)

Sources: **User 2026-12-23** ("oder doch besser nein, also bei nur ansehen
wie aus dem tagebuch nicht": from the diary the keyboard stays closed until
I tap the number; "mülleimer auch mit tastatur": the bin of a diary entry
stays left of the main button, also with the keyboard open); **Summary
2026-12-23** (confirmed "sonst passt es"); **board G3** (diary entry
"Haferflocken", keyboard closed, the main button "Speichern" after a
change). Lines marked "proposal" are proposals of 2026-12-23; the user may
object.

#### AM1 – From the diary the keyboard stays closed until I tap the number
Source: User 2026-12-23; board G3; inventory K103.
Given: the diary entry "Haferflocken", 60 g, today, Frühstück.
When: I tap it in the diary.
Then: the page shows the number "60" with the field "Gramm" in the dock at
the bottom; no keyboard is open and the number is not selected; the main
button reads "Nochmal eintragen". (Changed 2026-12-29, user, #1061 solution 4F, AM9: was "Nochmal".)
When: I tap the number.
Then: the keyboard opens and the whole number is selected.
When: I type 80.
Then: the main button reads "Speichern" without kcal, the head strip and the
table show the kcal of 80 g, and "Planen" goes away as K59 (inventory) says.
(Changed 2026-12-24, user "ja, kcal auf dem knopf weg", inventory K139: was
"Speichern" with the kcal of 80 g.)
And: X with the changed amount asks first (D6).
The entry counts as unchanged ("Nochmal eintragen") while its total stays the same
and no other named portion is picked (session decision 2026-12-24, user may
object):

| On the entry "Brot", 2× "Brotscheibe" of 40 g (80 g), I … | Main button         | Stock             |
| ---------------------------------------------------------- | ------------------- | ----------------- |
| change nothing                                             | "Nochmal eintragen" | –                 |
| pick "Gramm", the number reads 80                          | "Nochmal eintragen" | –                 |
| pick another named portion "Kanten 80 g", 1                | "Speichern"         | moves nothing     |
| type 3                                                     | "Speichern"         | as for any change |

| Page from the diary       | On opening                           |
| ------------------------- | ------------------------------------ |
| a diary entry             | keyboard closed, number not selected |
| a plan (plan page)        | keyboard closed, number not selected |

#### AM2 – What the number and the portion list show on a diary entry
Source: User 2026-12-23 (no ruler, from the diary too); board G3 (number
and the field "Gramm"); the rows marked "proposal": proposal 2026-12-23,
user may object.
One row per way an entry comes into the diary (as in D2). The list of a
diary entry holds, from the top: the unit of the entry; the portion the
entry counted; the portions I named myself for this food (inventory K108);
for an entry from the Vorrat also the portion of that item; and "+ Neue
Portion" last (board G3). It does not hold the portions of the product data,
which the entry does not keep. No "Zuletzt" and no "Alles" (proposal). An
entry from the Vorrat gets only the portion of its item, no package rows
("¼ Packung", "½ Packung", "Packung") (session decision 2026-12-24, user
may object). An
entry in pieces without a known weight shows only "Stück". (Changed
2026-12-24, session decision, user may object: the list contents, "+ Neue
Portion" for Milch and the KI estimate, and "Eier" with "Stück" only.)

| How the entry came into the diary                                  | Number | Closed field          | List                                        | Source   |
| ------------------------------------------------------------------ | ------ | --------------------- | ------------------------------------------- | -------- |
| a product from the search, "Haferflocken" 60 g, product "Portion" 40 g | 60 | "Gramm"               | Gramm · + Neue Portion; no "Portion 40 g"   | G3; list: session decision 2026-12-24 |
| eaten from the Vorrat, "Skyr Natur" 150 g, "Portion" 150 g         | 150    | "Gramm"               | Gramm · Portion 150 g · + Neue Portion      | G3       |
| counted as 2× "Brotscheibe" of 40 g (80 g)                         | 2      | "Brotscheibe (40 g)"  | Gramm · Brotscheibe 40 g · + Neue Portion   | G3; field: proposal |
| eaten from the Vorrat, "Milch" 200 ml                              | 200    | "Milliliter"          | Milliliter · + Neue Portion  | session decision 2026-12-24 |
| 2 pieces of "Eier", no weight per piece known                      | 2      | "Stück"               | Stück; no "+ Neue Portion"   | session decision 2026-12-24 |
| a KI estimate, eaten straight into the diary, 350 g                | 350    | "Gramm"               | Gramm · + Neue Portion       | session decision 2026-12-24 |
| a plan eaten as planned                                            | as the row of its food | as that row   | as that row                  | proposal |
| Schnelleintrag "Kuchen", 300 kcal                                  | none   | none                  | none; no keyboard            | proposal |
| portions of a cooked meal of the Vorrat                            | none   | none                  | none; no keyboard            | proposal |
| a combined meal or several-food entry                              | none   | none                  | none; its foods show as today | proposal |

Changed 2026-12-24 (user: "zuaten auch aufgeklappt lassen"): on the diary
entry page and the plan page the foods of a cooked meal's portions or of a
combined meal stand in an open ingredient list A, without X, without add
row, amounts not tappable (inventory K134, K135); the list never folds.
Everything else on both pages stands open too (inventory K132): the table
and the card "Plan". Retired: "its foods show as today".

The amount shows in the counted portion only when it is a count of it in
whole tenths; else it shows in "Gramm" (session decision 2026-12-24, user
may object):

| Entry                                   | Number | Closed field          |
| --------------------------------------- | ------ | --------------------- |
| 80 g counted as "Brotscheibe" of 40 g   | 2      | "Brotscheibe (40 g)"  |
| 60 g counted as "Brotscheibe" of 40 g   | 1,5    | "Brotscheibe (40 g)"  |
| 100 g counted as "Scheibe" of 33,3 g    | 100    | "Gramm"               |

When: on the "Brotscheibe" entry I pick "Gramm".
Then: the number reads 80 (inventory K106).
When: on the "Skyr Natur" entry from the Vorrat I save 200 g.
Then: the entry and its stock change together, as for every Eintrag mit
Vorrat-Abzug.
And: typing more than the entry and the Vorrat hold together shows the line
of inventory K109 and locks the main button.
And (2026-12-24): an entry of food made only to be eaten is never limited
this way: "Banane" 130 g from the search takes 500 g without a line (AM6).

#### AM3 – The bin of a diary entry stands left of the main button, also with the keyboard open
Source: User 2026-12-23 ("mülleimer auch mit tastatur"); board G3; D2.
Given: the entry "Haferflocken", 60 g; I tapped the number, the keyboard is
open.
Then: the bin "Eintrag entfernen" stands left of the main button in the
dock.
When: I tap it.
Then: the keyboard closes and the question of D2 shows (the stock question
with its X since 2026-12-24, D2).
And: the same holds with the keyboard closed.

#### AM4 – The plan page: number and portion list
Source: User 2026-12-23 (from the diary: keyboard closed); inventory K149
(no −/+ row), K111; proposal 2026-12-23, user may object, for the meal row
and the card.
Given: a plan of "Haferflocken", 60 g, for tomorrow.
Then: the dock shows "60", "Gramm" and the main button "Wie geplant
gegessen"; after I type 80 it reads "Plan speichern", as today.
Given: a plan of 2 portions "Chili sin Carne" (380 g each).
Then: the dock shows "2" with "Portion (380 g)"; the row "Portionen − 2 +"
is gone.
And: the card "Plan" with "Auch planen für…" stays under the table and may
lie behind the keyboard.
Changed 2026-12-31 (User, GP21): the dock has a bin, and "Aus Plan entfernen"
no longer stands in the card. Before: "no bin".
And: a plan of cooked-meal portions takes whole portions only, as today:
with 1,5 typed the main button cannot be tapped; more than the meal has left
shows the line of inventory K109, e.g. "Nur noch 3 Portionen da", and locks
the main button (session decision 2026-12-24, user may object).
Must not: "Anders teilen" in the list of a planned meal.

#### AM5 – The top of the diary pages follows the eat page
Source: User 2026-12-23 ("Heute - snack wandert nach oben links neben x");
User 2026-12-24 ("wir nehmen kopf 1.", replaces "Foto 1, Ecke"; "lass die
nährwerttabelle aufgeklappt"); boards S-tagebuch, P1-*; inventory K115,
K125–K133, K58, K59; User 2026-12-24 ("auch oben, da fehlt kcal"; picture
`kopf-mit-kcal.png`).
Changed 2026-12-24: the photo no longer sits in the top right corner.
Retired line: "the photo sits flush in the top right corner".
Given: the entry "Haferflocken" by "Kölln", 60 g, with a product photo;
per 100 g 372 kcal, 7 g Fett, 58,7 g Kohlenhydrate, 13,5 g Eiweiß.
Then: the top row reads, from the left: the close button, "Heute" above
"Frühstück" as plain text, and on the right "Verschieben" and "Planen" (AM9);
"Planen" shows where the entry has it today
(inventory K38: the single plan button, no arrow); below it on the left the
photo, 112 wide and 88 high, with the kcal strip "223 kcal" under it
(inventory K125, K127), and right of it the name with every word (inventory
K58) and the small line "Kölln" (inventory K130: as today, no stock).
And: under them "Fett 4,2 g", "Kohlenhydrate 35,2 g", "Eiweiß 8,1 g"
(inventory K127); after I tap the number and type 80 the strip reads
"298 kcal" and the macros 5,6 g, 47 g and 10,8 g, together with the table
(changed 2026-12-24: no longer with the main button, which shows no kcal,
inventory K139).
(Changed 2026-12-24, user "auch oben, da fehlt kcal": the kcal strip under
the photo is new; at large text it is the row "Brennwert … kcal" above
"Fett", inventory K131.)
And: the table is always open (inventory K132); the head scrolls with the
page and only the top row stays (inventory K128); when I tap the number and
the keyboard opens, the page shows the kcal and the macros above the dock
(inventory K150, K151).
(Changed 2026-12-25, user, second phone test, finding 7. Retired: "the head
stays in place while the table scrolls below it".)

| Entry                                              | Picture (inventory K115, K133)          | Macros (inventory K127)   |
| -------------------------------------------------- | --------------------------------------- | ------------------------- |
| "Haferflocken" with a photo                        | the photo                               | of the number             |
| "Banane" from the search, no photo                 | the drawn banana on a tile              | of the number             |
| Schnelleintrag "Kuchen", 300 kcal, no macros typed | "K" on a tile, strip "300 kcal"         | "0 g" three times, as its table shows today |
| portions of a cooked meal of four foods, no photo of its own | the four foods, 2 × 2         | the entry's total         |
| a combined meal of "Skyr Natur" and "Banane"       | the two foods side by side              | the entry's total         |
| a plan of a recipe from the cookbook, no foods     | the recipe's current picture (cookbook_new BI1, BI3): its own photo, else its AI picture, else its four heaviest ingredients, else its letter; a photo given to the recipe after planning shows here too | as its table |
| portions of the cooked meal of a recipe's last cooking, saved with a picture (e.g. the recipe's AI picture), the recipe got an own photo later | the picture it was saved with, not the later photo | the entry's total |
| portions of the cooked meal of a recipe's last cooking, saved without any picture | the recipe's current picture (cookbook_new BI1, BI3) | the entry's total |
Changed 2026-12-26 (merge of #1043 with #1062): the row of a recipe plan
read "the plan's photo, icon or letter", and the row of the last cooking's
meal is new. Both show the recipe picture, the same as everywhere else
(#989 "Überall gleich"; cookbook_new BI3; inventory K133). The row "four
foods, 2 × 2" holds for every other cooked meal.
Changed 2026-12-27 (proposal 2026-12-27, user may object): an eaten entry
keeps the picture it was saved with and uses the recipe picture only
without one; a plan shows the recipe's current picture. Before, the row
read "no photo of its own, saved after the recipe picture came".

The same holds on the plan page; its top row is that of AM10.
Phone only: the placement with real product photos, as inventory K115.
(Changed 2026-12-29, user, "das einzige was komisch anfühlt ist Heute Snack,
dass man darüber den eintrag verschiebt statt über einen deutlichen knopf";
AM9. Retired: the pill "Heute · Frühstück" beside the close button of an
eaten entry, user 2026-12-23.)

#### AM6 – Food that never lay in the Vorrat gives nothing to the Vorrat and takes nothing from it
Source: bug of the phone test #1062 2026-12-24 ("Banane" 130 g eaten from
the search, changed to 100 g in the diary; then "Banane, 30 g, fast leer"
lay in the Vorrat, though there never was one); orchestrator 2026-12-24 (a
smaller amount puts nothing into the Vorrat; "Eintrag entfernen" offers no
putting back; food that really came from the Vorrat behaves as before,
stored entries included); D2 (such an entry shows the confirm dialog);
shoppinglist K77 (user 2026-12-02: only what was really put into the Vorrat
counts; what is eaten straight into the diary without keeping a rest never
does); search K54 ("made only to be eaten"). The rows marked "proposal":
proposal 2026-12-24, user may object.
Words: food **made only to be eaten** went into the Vorrat only to be eaten
up in the same step, without a rest kept (search K54); it never lay in the
Vorrat.
Given: the entry has 130 g; the Vorrat holds no "Banane" before.

| How the food came into the diary                                                   | I change it to 100 g                      | I change it to 200 g                                       | "Eintrag entfernen" |
| ---------------------------------------------------------------------------------- | ----------------------------------------- | ---------------------------------------------------------- | ------------------- |
| brand "Banane" from the search, row tap, no rest kept                              | saved; nothing goes into the Vorrat       | saved; nothing taken, no "Nur noch … da" (inventory K109)  | the confirm dialog (D2) |
| generic food "Apfel" from the search, no rest kept                                 | the same                                  | the same                                                   | the same |
| a product after a barcode scan, not in the Vorrat, no rest kept                    | the same                                  | the same                                                   | the same |
| a KI estimate by text or photo, or "Selbst eintragen" in the search, no rest kept  | the same                                  | the same                                                   | the same |
| collected with the plus and saved with "Ins Tagebuch"                              | the same                                  | the same                                                   | the same |
| a KI scan that goes into the Vorrat and is eaten up in the same step               | the same                                  | the same                                                   | the same |
| from the search with the rest question answered "Ja"; 200 g rest in the Vorrat     | 30 g go back to that rest, as today       | 70 g are taken from that rest, as today                    | the stock question (D2) |
| eaten from a Vorrat pack (Vorrat page, own pack in the search, a pack picked for "Nochmal eintragen" or for a found food) | the difference goes back, as today | taken as far as the pack reaches, as today | the stock question |
| "Nochmal eintragen" eaten without stock; a plan eaten as planned that took nothing           | saved; the Vorrat does not change, as today | saved; the Vorrat does not change, as today              | the confirm dialog |

A combined meal eaten at once shows no number (AM2); only its removal
counts: "Skyr Natur" from the Vorrat with "Banane" from the search shows the
stock question, and "In den Vorrat zurücklegen" gives back only the Skyr;
nothing of "Banane" lands in the Vorrat. A combined meal of foods all from
the search shows the confirm dialog (D2).
After a change to an entry of food made only to be eaten the message reads
"Eintrag aktualisiert", as for an entry without stock (proposal).

| After this, I tap "Rückgängig"         | Entry       | Vorrat           |
| -------------------------------------- | ----------- | ---------------- |
| "Banane" 130 g changed to 100 g        | 130 g again | no "Banane"      |
| "Banane" 130 g changed to 200 g        | 130 g again | no "Banane"      |
| "Banane" removed with the confirm dialog | back, 130 g | no "Banane"    |

The rule goes by the food's Vorrat item, so entries saved before
2026-12-24 follow it too; old items got their mark from the migration of
shoppinglist K77.
When the item of such food is gone from the Vorrat since, the app cannot
tell it apart: removing and changing behave as D2 says for an entry whose
Vorrat item is gone (orchestrator 2026-12-24).
Must not: a Vorrat row of a food made only to be eaten after making its
entry smaller; "Menge geändert. Dein Vorrat hat nicht gereicht und ist
jetzt leer." after making it larger; "In den Vorrat zurücklegen" for it.
Known limits (not rules):
- A row that this bug already put into the Vorrat (e.g. "Banane, 30 g")
  stays there as it is. Such a row keeps its mark; as long as nothing better
  tells them apart, a marked row gives nothing back, whatever stock it
  shows: food eaten from it follows the rows above for food made only to be
  eaten (session proposal 2026-12-24, orchestrator or user may object).
- Rows from before the mark were marked by the rule of shoppinglist K77
  (added by hand, no receipt, nothing left, eaten up within one minute of
  adding). Food really put into the Vorrat by hand and eaten up in that
  minute is marked too; its entry now gives nothing back either (known and
  accepted there).

#### AM7 – A tap on the diary pages outside the fields closes the keyboard
Source: User 2026-12-24 („wenn man item öffnet soll man mit reinklicken auf
die seite die tatstaur schließen können“); orchestrator 2026-12-24 (also
the diary entry and the plan page); inventory K124.
Given: the entry "Haferflocken", 60 g; I tapped the number and typed 80; the
keyboard is open.
When: I tap the nutrition table.
Then: the keyboard closes; the number stays 80; the main button still reads
"Speichern"; nothing is saved and the page stays open.
And: the plan page does the same. The rest of inventory K124 (buttons, rows
and other fields do their own thing) holds on both pages.

#### AM8 – The entry of a meal shows all its values, also later copies
Source: second phone test of #1062, finding 13 (user 2026-12-25: "wieso
werden nicht alle nährwerte angezeigt"); user rule 2026-12-25, verbatim:
"in der gesamten app sollen immer alle nährwerte mitwandern von scan/suche
bis zum essen is tagebuch"; orchestrator 2026-12-25; inventory K152 (which
ways save which values). Rows marked "proposal": session proposal
2026-12-25, user may object.
Given: the entry of the cooked meal "Banane Apfel + Banane", 1 of 2
portions, saved by inventory K152 with Brennwert 54 kcal, Fett 0,3 g, davon
gesättigte Fettsäuren 0,1 g, Kohlenhydrate 10,8 g, davon Zucker 9,5 g,
Ballaststoffe "mind. 0,2 g", Eiweiß 0,8 g, Salz 0 g.
When: I open it from the diary.
Then: its table "Nährwerte" shows every one of these rows; Ballaststoffe
reads "mind. 0,2 g" for the entry's amount, and where the table has a
second value column, "mind." stands before the value there too, as on the
eat page (shot l2-55: "mind. 0,3 g" per 100 g; inventory K97); the head
shows kcal and macros as inventory K127 says.
And: the plan page of a meal plan shows its values the same way.

| What I do with the entry                                        | The new or changed entry                                  | Source   |
| --------------------------------------------------------------- | --------------------------------------------------------- | -------- |
| "Nochmal eintragen"                                             | the same values, Ballaststoffe "mind. 0,2 g"              | orchestrator 2026-12-25 |
| "Mahlzeit kopieren" to another day                              | the same values and "mind."                               | orchestrator 2026-12-25 |
| move it to another day or meal                                  | keeps its values and "mind."                              | orchestrator 2026-12-25 |
| "Planen" from the entry page, or "Auch planen für…" from its plan | the plans carry the same values and "mind."             | orchestrator 2026-12-25 |
| remove it, then "Rückgängig"                                    | back with the same values and "mind."                     | proposal |
| a combined meal eaten straight into the diary (Kombinieren, "Mahlzeit ins Tagebuch") | its table shows all values its Kombinieren table showed, with "mind." | orchestrator 2026-12-25 |
| an entry of a meal saved before 2026-12-25                      | as it is: only the values it has, no "mind." added        | orchestrator 2026-12-25 |
| a meal from the AI chef without ingredients                     | Brennwert, Fett, Kohlenhydrate, Eiweiß only, as today     | orchestrator 2026-12-25 |

And: in the meal time's table the minimum counts as a minimum (M31).
Not covered: a sum of these values for the whole day; no diary page shows
one today (only the meal time's table, M31, sums them). When one comes, the
rule of M31 applies to it.
Must not: a row that the eat page showed missing on the entry, a copy or a
plan of it; "mind." dropped from a value by copying, moving or planning.

#### AM9 – An eaten entry says where it is, and "Verschieben" moves it
Source: User 2026-12-29 (#1061, solution 4, mock page 4, version F: "das
einzige was komisch anfühlt ist Heute Snack, dass man darüber den eintrag
verschiebt statt über einen deutlichen knopf. aber irgendwo muss auch
setehn wo sich die mahlzeit befindet"; "F siehtr gut aus"; "ne planen soll
immer grün bleiben mir egal"; "Was passt denn nicht? außer knopf
ausschreiben").
Given: the entry "Banane", 120 g, eaten today as Snack; today is 12.12.2026.
Then: the top row reads, from the left: the close button; "Heute" in small
grey letters above "Snack"; at the right end, directly beside each other,
the grey button "Verschieben" and the green button "Planen", both equally
high. The main button below reads "Nochmal eintragen".
When: I tap "Heute" or "Snack".
Then: nothing happens.
When: I tap "Verschieben".
Then: the choice opens that the pill opened before: the meals with a check
at "Snack", and "Anderer Tag…". A pick saves at once and offers
"Rückgängig", and the text beside the close button and the message follow
(message: phone test finding 2026-12-29, "Eintrag aktualisiert" did not say
where the entry went; wording session decision, user may object):

| I pick                      | Text beside the close button | Message                          |
| --------------------------- | ---------------------------- | -------------------------------- |
| "Frühstück"                 | "Heute" above "Frühstück"    | "Banane zum Frühstück verschoben" |
| "Anderer Tag…", 10 December | "10. Dez." above "Snack"     | "Banane auf den 10. Dez. verschoben" |
| from there back to today    | "Heute" above "Snack"        | "Banane auf heute verschoben"    |

And: the message shows the picture, icon or initial of the food in its ring,
not a check mark, as core/widgets SB3 says for one food; so do the messages
of this page after a changed amount and after "Planen", with the name of the
food below the words, and so does the message of a planned quick entry (user 2026-12-29:
"warum wird in der snackbar ein haken angzeigt statt des produktnamens").
And: the open choice lies below the button, so the day, the meal and the
button stay in sight. The calendar of "Anderer Tag…" is titled "Verschieben
auf", the one of "Planen" "Planen für" (phone test findings 2026-12-29:
the choice covered them, both calendars said only "Datum auswählen").

When: I change the amount.
Then: the main button reads "Speichern" and "Planen" goes away, as before;
"Verschieben" stays where it was and still works (session decision
2026-12-29, user may object: the pill worked then too, and a button that
jumps is hit by mistake).
And: an entry without "Planen" (portions of a cooked meal) has
"Verschieben" alone at the right end (session decision 2026-12-29, user may
object).

| Phone 360 wide, text size         | Where the two buttons stand                    |
| --------------------------------- | ---------------------------------------------- |
| 1.0, "Heute" above "Mittagessen"  | in the row of the close button                 |
| 1.0, "10. Dez." above "Frühstück" | in the row of the close button                 |
| 1.6 and 2.0, "Heute" / "Frühstück" | together in a second row, at the right end    |

And: every word stays whole at each size, a date never splits, and the
close button stays level with the text beside it.
And: at 1.6 and 2.0 both buttons grow with their word, with at least 4 of
colour above and below it, and stay equally high (phone test finding
2026-12-29: the word nearly touched the edge).
And: a screen reader reads the day and the meal as one text, and
"Verschieben" as a button.
Must not: "…" or a cut word in the top row; one button in the first row and
the other in the second; an arrow or a pill around the day and the meal.
Phone only: whether the two buttons are easy to tell apart and to hit.

#### AM10 – The page of a plan has the same top row
Source: User 2026-12-29, asked whether the plan page keeps its pill: "alle
ähnliche seiten umbauen. also diese details ansichten"; AM9. The eat pages:
inventory K174.
Given: the plan "Haferflocken", 60 g, for tomorrow, 13.12., at Frühstück.
Then: the top row reads, from the left: the close button; "13. Dez." in
small grey letters above "Frühstück" as plain text; "Verschieben" alone at
the right end. A tap on the day or the meal does nothing.
When: I tap "Verschieben" and pick "Abendessen".
Then: the plan moves at once, without "Plan speichern" (user 2026-12-29:
"sofort verschieben weil wir ja rückgänig knopf haben"; until then nothing
was saved before "Plan speichern"). The page stays open (session decision
2026-12-29, as on an eaten entry; user may object), and "Rückgängig" puts
the plan back, on the page too:

| I pick                      | Text beside the close button  | Message                       | Main button                             |
| --------------------------- | ----------------------------- | ----------------------------- | --------------------------------------- |
| "Abendessen"                | "13. Dez." above "Abendessen" | "Haferflocken zum Abendessen verschoben" | "Wie geplant gegessen", locked          |
| "Anderer Tag…", 15 December | "15. Dez." above "Frühstück"  | "Haferflocken auf den 15. Dez. verschoben" | locked, above it "Geht erst am 15. Dez." |
| "Anderer Tag…", 12 December | "Heute" above "Frühstück"     | "Haferflocken auf heute verschoben" | "Wie geplant gegessen", can be tapped   |

And: what I do on the page after a move counts for the moved plan: moved to
Abendessen and to today, "Wie geplant gegessen" logs it at Abendessen today.
And: a typed amount stays typed and unsaved while the plan moves; the main
button still reads "Plan speichern", and saving keeps the new place.
And: the message shows the picture, icon or initial of the food in its ring
(AM9); so do the message after removing the plan (D1), and "Plan geändert"
and "An 1 weiteren Tag geplant" with the name of the food below the words.
A copied meal of several foods keeps the check mark.
And: when the move cannot be saved, "Plan konnte nicht geändert werden"
shows and the page shows the old day and meal again.
And: the calendar of "Anderer Tag…" is titled "Verschieben auf", and the
open choice lies below the button (AM9).
And: at text size 2.0 every word shows whole; "Verschieben" stands in a
second row at the right end when it does not fit beside the text.
Must not: the pill "13. Dez. · Frühstück"; "Planen" on this page.
Out of scope: "Schnelleintrag" and the list of collected foods show no
details of a food and keep their pill (session decision 2026-12-29, user
may object).

## Look finding of the phone test (2026-12-27)

M70 (Look): while the values of a recipe plan are estimated (RP1), the page opened from it shows its kcal with "≈" as the diary row does ("≈ 255 kcal"): in the kcal strip on the picture (at large text the row "Brennwert") and in the row "Brennwert" of the table; the kJ and every other value stand as before. The page of an eaten entry whose diary row has "≈" shows it the same way. A plan or entry with real values shows no "≈". Source: phone test 2026-12-27 (the strip said "255 kcal", the diary row "≈ 255 kcal"); compare diary RP1, cookbook_new LK4; session decision 2026-12-27, user may object.

## kcal am Bild (#1021, 2026-12-28)

The diary's rows show their kcal in a bar under the picture. The bar is the
shared piece of `lib/core/widgets/CRITERIA.md` L1 to L15 (here written
"core widgets L8" etc., because this file has its own L1 to L18). Sources:

- **Stellen 2026-12-26** = the user's answers to the 40 places of
  `side-session-notes/local_1944b9ec-9af2-4ff2-83a8-86f1f94a1ba3/kcal-am-bild.md`
  ("Ja, alle so", "rest passt"): place 1 (eaten), 2 (planned), 3 (merged
  and several-food entries) with the amount bar, "Die kcal ziehen von rechts
  unter das Bild, rechts bleibt nur die Menge"; place 5 ("Aus Vorrat essen")
  with the comparison bar, "je 100 g/ml, Gerichte pro Portion"; place 4
  (the small image row under the meal bar) without a bar.
- **Indikator 2026-12-26** = core widgets, section "Two roles of the bar".
- **Proposal 2026-12-28** = this criteria run; the user may object.

### K152 – An eaten row shows its kcal in the amount bar under its picture
Source: Stellen 2026-12-26, places 1 and 3; core widgets L1, L8; picture
`kcal-am-bild/v_Indikator.png`, column "Tagebuch"; proposal 2026-12-28 for
the measures, the badge and the width.
Given: "Mittagessen" holds "Basmatireis" 65 g, 228 kcal, and
"Hähnchenbrust" 240 g, 252 kcal.
Then: each row shows at the left the piece: the picture, directly below it
the amount bar with the kcal of the eaten amount ("228 kcal"); right of it
the name and the macro line (L1 to L4 of this file); at the right end only
the amount ("65 g"). The kcal no longer stand at the right.
| Row                                                           | Bar          | Right end    |
| ------------------------------------------------------------- | ------------ | ------------ |
| "Basmatireis", 65 g, 228 kcal                                 | "228 kcal"   | "65 g"       |
| merged "Eiweiss Sandwich", 2 × 56 g, 298 kcal (L5)            | "298 kcal"; the badge "2" on the picture | "112 g" |
| "Apfel", 2 portions of 60 g, 62 kcal (L8)                     | "62 kcal"    | "2× 60 g"    |
| several-food entry of three foods, 540 kcal (L10)             | "540 kcal"; the badge "3" on the picture | nothing (L10) |
| sub row of the merged row, 56 g, 149 kcal (L7)                | "149 kcal"   | "56 g"       |
| sub row of a several-food entry, "Kidneybohnen" 80 g, 84 kcal | "84 kcal"    | "80 g"       |
| an entry with 1160 kcal                                       | "1.160 kcal" | its amount   |
| an entry whose kcal are unknown                               | no bar (core widgets L13) | its amount |
And: the piece has the measures of the search row (core widgets L3:
picture 36, bar 18, corners 10), and all pieces of the day's food list,
eaten and planned rows of every meal time, have one width (core widgets L6),
so F, K and E stay in their columns (L3) (proposal 2026-12-28).
And: the count badge (L5, L10, L18) stands on the picture, never on the bar
(proposal 2026-12-28).
And: the same holds in "Liste", in the rows opened in "Balken" (M16) and on
the meal page.
Must not: the kcal at the right as well; a bar with "0 kcal" for an unknown
value; the badge over the bar.
Phone only: how the rows look with the bar, light and dark.

### K153 – A planned row shows its kcal in the amount bar, estimated with "≈"
Source: Stellen 2026-12-26, place 2 ("Das „≈“ steht dann in der Leiste.
Fehlen Nährwerte, gibt es keine Leiste."); RP1; core widgets L13, L15;
proposal 2026-12-28 for the place of "kcal offen".
Given: "Abendessen" holds planned rows (dashed frame, check button, L17).
| Planned row                                              | Bar            | Right end, left of the check button | Under the name |
| -------------------------------------------------------- | -------------- | ----------------------------------- | -------------- |
| "Shakshuka", recipe never cooked, ≈ 324 kcal (RP1)       | "≈ 324 kcal"   | "1 Portion"                         | the macro line, "Geschätzt, noch nicht gekocht" |
| "Shakshuka", cooked, 351 kcal (RP2)                      | "351 kcal"     | "1 Portion"                         | the macro line, "Gekocht, im Vorrat" |
| "Skyr", 150 g, 99 kcal                                   | "99 kcal"      | "150 g"                             | the macro line |
| a recipe plan without values ("kcal offen")              | no bar         | "1 Portion"                         | "kcal offen" before the known macros, as cookbook_new B40 (proposal 2026-12-28) |
And: the amount keeps at least 8 dp to the drawn check button (M65); the
dashed frame holds the piece too, with the air of L17.
Must not: "≈" outside the bar; a bar for a plan without kcal.

### K154 – "Aus Vorrat essen" shows the comparison bar
Source: Stellen 2026-12-26, place 5 ("Beim Aussuchen gibt es noch keine
Menge. Die Leiste hilft beim Vergleichen."); core widgets L8, L12;
product_search_hub K12 for per 100 g or per 100 ml; proposal 2026-12-28 for
a meal "Im Topf".
Given: the Vorrat holds "Basmatireis" (350 kcal per 100 g), "Milch 1,5 %"
(47 kcal per 100 ml), the cooked meal "Chili sin Carne" (388 kcal per
portion), and "Energydrink" without a kcal value.
When: I open "Aus Vorrat essen".
Then: each row shows at the left the comparison piece; name and subtitle
(brand, or "x von y Portionen") stay as today (K60).
| Row                                       | Bar                            |
| ----------------------------------------- | ------------------------------ |
| "Basmatireis"                             | "350 kcal" over "je 100 g"     |
| "Milch 1,5 %"                             | "47 kcal" over "je 100 ml"     |
| "Chili sin Carne", 3 von 4 Portionen      | "388 kcal" over "pro Portion"  |
| "Energydrink", no kcal                    | no bar (core widgets L13)      |
| a cooked meal still "Im Topf"             | no bar: its portion is not set yet (proposal 2026-12-28, as the running cards of cookbook_new have no bar) |
| a cooked meal with an open row ("Zeile füllen") | no bar: its nutrition is not known, and what is known is not the whole (2026-12-29, user may object) |
| a food that counts per 100 ml by product_search_hub K12 (no pack size, the Vorrat holds it in ml) | "… kcal" over "je 100 ml" |
And: all pieces of the list have one width (core widgets L12).
And: a cooked meal kept in pieces shows the kcal of one piece over "pro
Stück", as the app already says it ("{kcal} kcal pro Stück") (Session
2026-12-28, user may object). A meal in pieces counts its pieces as its
portions, so its value per portion is the value of one piece: the whole
meal divided by its pieces, rounded once.
| Meal in the Vorrat                                                     | Bar                          |
| ---------------------------------------------------------------------- | ---------------------------- |
| "Frikadellen", cooked "Ohne Topf" as 12 Stück, whole meal 1.552 kcal (4 portions of 388 kcal), 12 von 12 Stück | "129 kcal" over "pro Stück" |
| the same, 5 von 12 Stück left                                          | "129 kcal" over "pro Stück"  |
| "Muffins", 6 Stück, whole meal 1.800 kcal                              | "300 kcal" over "pro Stück"  |
Must not: "pro Portion" or the kcal of 4 portions' share (388) on a meal in
pieces.
Must not: an amount bar here; "kcal/100 g" as a text in the row.

### K155 – The small image row under the meal bar has no kcal bar
Source: Stellen 2026-12-26, place 4 ("Die Bilder sind zu klein, und die
Summe steht direkt darüber").
Then: the images under a meal's bar in "Balken" (M12, M13, M48), eaten and
planned, show no kcal bar and no kcal.
Must not: a kcal bar or a kcal text on these images.

## Kalender mit einer Aussage (#491, 2026-12-29)

The calendar that opens from the date at the top of the diary. Sources:

- **Mock J** = "J · Eine Aussage", page "Neu" of the canvas
  `4e962c3d-a32f-428b-aad4-7607b3df8ff3`, chosen by the user on 2026-12-29
  ("okay jetzt noch plan umrandung und dann haben wir es", "detaisl kann weg
  denke ich, mehr brauchen wir nicht", "dann kannst du bauen").
- **User 2026-12-26 / 2026-12-29** = the user's words, quoted at the
  criterion.
- **Proposal 2026-12-29** = set by the session; the user may object.

Example used below, unless a criterion names another one: today is Monday,
14 December 2026. The goal of 2.000 kcal counts since Friday, 27 November,
so the sections start on 27 November, 4 and 11 December. Mode "Nur anzeigen"
(no carryover).

### KA1 – "Im Ziel" is the gold card: one limit for both
Source: User 2026-12-26, "man bekommt ja ein holo widget im tagebuch bei
einer bestimmten grenze. mach die grenze gleich. im code gibt es dann eine
stelle die die grenze bestimmt"; K33.
Then: a past day is "im Ziel" in the calendar exactly when its budget card
wears the gold foil: eaten within 5 % of the card's budget, over or under.
| Budget of the past day | Eaten | Card and calendar |
| ---------------------- | ----- | ----------------- |
| 2.000                  | 1.900 | gold              |
| 2.000                  | 2.100 | gold              |
| 2.000                  | 1.899 | not gold          |
| 2.000                  | 2.101 | not gold          |
And: the budget is the card's, with the carryover. Goal 2.200, the section
starts on Monday, Monday to Wednesday brought a plus, so Thursday's budget
is 2.300 in mode "Ausgleichen" and 2.200 in "Nur anzeigen"; I ate 2.310 on
Thursday, and it is Friday. Then Thursday is gold in "Ausgleichen" and in
"Nur anzeigen" (2.310 is exactly 5 % over 2.200); with 2.350 eaten it is gold
only in "Ausgleichen".
And: a training day counts against its own higher goal.
And: a plan of a past day that was never eaten does not count, as on the card.

### KA2 – The big line counts the days im Ziel of the shown month
Source: Mock J; User 2026-12-29 for pause days ("pause ist ein tag der nicht
gold ist also gehört es nicht zu 6 von 10 goldenen tage"); for empty days K25
and User 2026-12-29 ("leere tage werden abgefragt": the answer decides, #503,
#1039; until then an empty day does not count); proposal 2026-12-29 for today.
Given: in December 1, 2, 4, 6, 7 and 11 are im Ziel; 3, 5, 8 and 9 are
logged and not im Ziel; 10 has no entries; 12 and 13 are pause days with
entries.
Then: the calendar opens with "6 von 10 Tagen" and below it a small gold disc
with "im Ziel".
And: today does not count and is not gold, because it is not over; pause
days, days without entries and days on which no goal counts yet (K49) do not
count either.
| Shown month                              | Big line                 |
| ---------------------------------------- | ------------------------ |
| one day counts, im Ziel                  | "1 von 1 Tag"            |
| no day counts (first day, a month ahead) | "Noch kein Tag gezählt"  |
And: when I swipe or tap to another month, the line shows that month.
And: when I log food on a past day, the calendar opened after it counts it.

### KA3 – A day im Ziel is filled with the gold of the budget card
Source: User 2026-12-29, "okay statt grün nimm die holo farbe aus dem
tagebuch widget"; Mock J.
Then: a day im Ziel has a disc in the gold of the budget card's foil with a
dark number, in light and in dark; any other past day shows only its number.
And: the foil stands still, it does not follow the phone (proposal
2026-12-29).
Must not: a sign for too much or too little.
Phone only: how the gold looks, light and dark.

### KA4 – A dumbbell shows when I trained
Source: User 2026-12-29, "okay und jetzt noch anzeigen wann man training
gemacht hat"; proposal 2026-12-29: trained = the day is a "Trainingstag".
Given: 2, 4, 7, 9 and 11 December and today are training days, and so are
16 and 18 December.
Then: a small dumbbell stands under the number of 2, 4, 7, 9, 11 and today,
not under 16 and 18; beside "im Ziel" stands a dumbbell with
"6 Trainingstage" (one: "1 Trainingstag"; none: "0 Trainingstage").

And: the dumbbell under a number is as large as the one beside
"6 Trainingstage" (User 2026-12-29 after the phone test, "Ja, größer", to the
question whether dumbbell and pause sign should be larger). It never touches
the number or the ring of today; the numbers stand a little higher for it.

### KA5 – A pause sign marks the pause days the same way
Source: User 2026-12-29, "pausentage werden so markiert".
Given: 12 and 13 December are pause days, and so is 17 December.
Then: a pause sign stands under the number of 12 and 13, not under 17.
A day that is both, a pause and a training day, is a pause day.
And: it is as large as the pause sign in the line below the month (User
2026-12-29, as in KA4).

### KA6 – All day numbers stand at the same height
Source: User 2026-12-29, "die zahlen sollen horizontal auf gleicher höhe
sein".
Then: the numbers of one week stand at the same height, with a dumbbell, a
pause sign, a disc, a ring or nothing.

### KA7 – The running section stands out
Source: User 2026-12-29, "und noch den abschnitt abheben"; Mock J.
Then: one light surface lies behind 11, 12 and 13 December and one behind 14
to 17 December, and below the month stands "Abschnitt bis Do, 17. Dez.".
And: in a month without a day of the running section, and while no goal
counts yet (I set a new goal today that starts on 16 December, K49), neither
the surface nor the line shows; nothing else moves (proposal 2026-12-29).

### KA8 – A dashed ring marks days with a plan
Source: User 2026-12-29, "okay jetzt noch plan umrandung"; Mock J; red:
proposal 2026-12-29, as the red dot before it.
Given: open plans on 10, 15 and 16 December.
Then: 15 and 16 have a dashed ring in the plan colour, 10 has a red one.
And: these rings replace the dots under the days in this calendar. The
two-week calendar for planning keeps its dots.
And: a line below explains them: "geplant", "Plan offen" and the pause sign
with "Pause". It stays in every month, so nothing jumps (proposal
2026-12-29).

### KA9 – Today has a firm ring, and I get out at the top
Source: Mock J.
Then: today has a solid ring, also when it holds a plan. "Heute" and a cross
stand at the top right beside the month,
with large text at the right below it: "Heute" opens today, the cross
closes the calendar and the day stays as it is.
And: a tap on a day opens it; days before the plan started and more than 14
days ahead are greyed and cannot be tapped.
And: the calendar opens on the month of the open day. That day has no mark of
its own (proposal 2026-12-29).

### KA10 – While it loads and when it fails, the days stay usable
Source: proposal 2026-12-29.
Then: until the month has loaded, its big line stays empty and the days can
already be tapped. When it cannot load, "Wir konnten die Tage nicht laden."
stands in place of the big line, with "Erneut versuchen"; the days can still
be tapped.
And: a month that loaded before and then fails shows no gold and no signs
beside that message.
Must not: "0 von 0 Tagen"; a big line of the month before; a screen reader
that already reads the empty line.

### KA11 – The screen reader says what the signs show
Source: proposal 2026-12-29.
Then: a day reads its date and what stands on it, for example "Freitag, 11.
Dezember, im Ziel, Trainingstag", "Donnerstag, 10. Dezember, Plan offen",
"Dienstag, 15. Dezember, geplant", "Montag, 14. Dezember, Heute,
Trainingstag"; the two arrows and the cross have names.

### KA12 – It fits a narrow phone and large text
Source: architecture/widgets-and-ui.md; proposal 2026-12-29.
Given: a phone 360 wide and text at 200 %, in light and in dark mode.
Then: nothing is cut off; what does not fit in height scrolls.
And: the day numbers in the grid grow only to 115 %, because a day is one
seventh of the width; number and sign do not touch.

## Verständliche Wörter (#1021, 2026-12-30)

### K156 – A planned cooked meal is marked „Vorgekocht“
Source: board 2, variant A, user 2026-12-30 ("2a", #1021); English: proposal 2026-12-30, user may object.
Given: a plan of a portion of a cooked meal, and a plan of a bread.
Then: the cooked meal carries the tag „Vorgekocht“ in the plan colour, the bread carries none.
Must not: „Meal Prep“, German or English. English: "Pre-cooked".

## Abschnitt „Geplant“, Ziehen und die Einführung (#1061, Lösung 6)

Sources:

- **Issue** = issue #1061, comment "Entschiedene Lösungen zu den
  Tagebuch-Funden", point 6, with the user's words of 2026-12-29.
- **Mock D1 … Mock D6** = the pictures of page 6 of the canvas named there.
  They are not the criteria D1 to D6 of this file.
- **Proposal 2026-12-29** = decided by the session; the user may object.

Words: a plan **without a meal** is a planned entry that belongs to no meal
time yet. A plan **with a meal** belongs to one, as every plan did before.
The **section "Geplant"** is the part of "Essensliste" that shows the plans
without a meal.

### GP1 – Plans without a meal stand in the section "Geplant" before "Frühstück"
Source: Issue ("dass alles geplante im tagebuch in einem eigenen reiter vor frühstück steht"); Mock D1; proposal 2026-12-29 for "Liste".
Given: today holds the plans "Lasagne" (480 kcal, F 20, K 48, E 27) and "Gurkensalat" (141 kcal, F 9, K 12, E 3), both without a meal.
Then: "Essensliste" starts with the section "Geplant", above "Frühstück":
| View     | Heading                                                             | Under it                                  |
| -------- | ------------------------------------------------------------------- | ----------------------------------------- |
| "Balken" | a calendar sign, "Geplant", at the right F 29, K 60, E 30           | a full bar in the plan colour with "621 kcal", then both rows |
| "Liste"  | a calendar sign, "Geplant", at the right "621 kcal"                 | both rows                                 |
And: the rows stand open at once, in full colour, without a dashed frame, each with its check button. A tap on a row opens the page of the plan, as before.
And: the section stands in a card of its own, in both views; the card of the meal times in "Balken" starts below it, 8 dp apart like two tiles, and "Frühstück" is its first block (User 2026-12-30, phone test: "geplant soll sich visuell von den tageszeiten abtrennen").
And: the numbers of the section do not depend on "Nach Plan" (proposal 2026-12-29).
And: a plan without values ("kcal offen") stands in the section and counts nothing in its numbers (proposal 2026-12-29).
Not: "Alle essen", "Mahlzeit kopieren", a target, or an arrow in this section (Mock D1).

### GP2 – Nothing open, no section
Source: Issue; Mock D5.
| The day holds                                  | Section "Geplant" |
| ---------------------------------------------- | ----------------- |
| no plan                                        | not there         |
| only plans with a meal                         | not there         |
| one plan without a meal, nothing else          | there, in "Liste" too |
| its last plan without a meal was moved, eaten or removed | gone    |

### GP3 – A new plan has no meal; I pick only the day
Source: Issue ("geplantes landet also erstmal in einem unzugeordneten geplant-tagesabschnitt"); Issue, proposals from the mock ("beim Planen wählt man nur den Tag").
Every way to plan puts the new plan into the section "Geplant" of its day:
| I plan with                                                         | Was the meal asked before | Now                              |
| ------------------------------------------------------------------- | ------------------------- | -------------------------------- |
| "Planen" on the eat page of a Vorrat item, a search result or a cooked meal | taken from the top | the day at the top; no meal      |
| the arrow beside it, "Für welche Tage?"                             | taken from the top        | the picked days; no meal         |
| a later day at the top of the eat page or of the quick entry        | taken from the top        | that day; no meal                |
| "Planen" in the quick entry                                         | taken from the top        | the day at the top; no meal      |
| "Planen" for a recipe or a Vorlage (recipe page, Kochbuch)          | chips in the sheet        | the picked days; no chips        |
| several foods collected in the search                               | taken from the top        | the day; no meal                 |
| "Planen" on the page of an eaten entry                              | the entry's meal          | the day; no meal                 |
| "Auch planen für" on the page of a plan                             | chips in the sheet        | the picked days; no chips        |
| "Mahlzeit kopieren"                                                 | the meals of the entries  | the picked days; no meal         |
And: once the top of a page names a later day, it shows only the day, and its menu offers no meals (proposal 2026-12-29).
And: changing the day, the amount or the portions of a plan keeps its meal, or keeps it without one (proposal 2026-12-29).
And: "Rückgängig" after removing or eating a plan brings it back as it was, with or without its meal.
Changes: inventory K35 (the plan's meal), K161 (no chips any more), cookbook_new P1 (the choice of the meal).
And: the message after planning names the food and the day everywhere, as inventory K45 does: also after the quick entry and after "Planen" on an eaten entry, e.g. "Banane für morgen geplant" (phone test 2026-12-30, session decision). The same for a Vorlage planned for one day in the Kochbuch, e.g. "Frühstücks-Bowl für morgen geplant" (2026-12-31; before, it said only "Für morgen geplant").
And: the values of a quick entry stand under "Geplant" instead of "Gegessen" on the page of its plan, and on the quick entry page once its top names a later day (phone test 2026-12-30, session decision).

### GP4 – Plans that already have a meal keep it
Source: task 2026-12-29 ("Pläne, die schon eine Mahlzeit haben, behalten sie").
Given: a plan for Friday "Abendessen", made with version 3.12.0.
Then: after the update it stands at "Abendessen" on Friday, not in "Geplant".

### GP5 – Hold a row and drag it to a meal
Source: Issue ("per drag an drop schiebt man es dann zu einer mahlzeit"); Mock D2, D5.
Given: outside edit mode, view "Balken" or "Liste".
When: I hold the row of a food and move the finger.
Then: a copy of the row follows the finger, and an empty dashed place stays where the row was.
When: the finger is over a meal time.
Then: that meal time, its heading, bar and rows, has one frame, and the copy under the finger says above the row what letting go does:
| I drag                              | Over "Abendessen"                       |
| ----------------------------------- | --------------------------------------- |
| a plan, with or without a meal      | "Loslassen: Für Abendessen planen"      |
| an eaten entry                      | "Loslassen: Zum Abendessen verschieben" |
| for "Snack", an eaten entry         | "Loslassen: Zum Snack verschieben"      |
| anything, over its own meal time    | no frame, no words                      |
And: the words stay whole on the screen at text size 2.0 too. The copy moves only up and down, so it never leaves the screen at the side.
Changed 2026-12-30: before, the words stood at the lower end of the meal time, where the copy or the bottom bar covered them, and the copy followed the finger sideways. Source: phone test 2026-12-30, session decision.
When: I let go beside every meal time, or over its own.
Then: nothing changes.
And: near the upper or lower edge of the screen the page scrolls while I hold the row (proposal 2026-12-29).
Phone only: how holding, dragging and the scrolling feel.

### GP6 – Dropped on a meal, a plan belongs to it and stays planned
Source: Issue ("wenn man geplantes runter schiebt dann soll es nicht direkt gegessen werden sondern man teilt es zunächst nur der mehrlezit zu"); Mock D3.
Given: "Lasagne" (480 kcal) without a meal; "Abendessen" with the eaten "Apfel" (105 kcal) and a target of 730 kcal; "Nach Plan" on.
When: I drop "Lasagne" on "Abendessen".
Then: it is gone from "Geplant" and stands at "Abendessen", still planned: it counts as planned in the bar ("105 / 730", the planned part 480 kcal; M10), in the macro line (M8) and in the image row (M13). Nothing leaves the Vorrat.
And: a message says "Lasagne zum Abendessen verschoben", with the picture of the food as in AM10, with "Rückgängig"; that brings it back to where it was (proposal 2026-12-29; the words are those of AM10 since 2026-12-30).
And: a plan with a meal moves to another meal the same way.
Not: a way to drag a plan back into "Geplant" (proposal 2026-12-29).

### GP7 – A planned row in a meal: dashed frame, full colour, the word "Geplant"
Source: Issue; Mock D3.
Changes M48 (pale), M56 and M57 (no frame in "Balken"), and the pale row of "Liste".
Given: "Abendessen" holds the plan "Lasagne".
Then: its row has a dashed frame in the plan colour, stands in full colour and shows "Geplant" in the plan colour under the macro line, and its check button. This holds in "Liste", opened in "Balken" and on the meal page.
And: another line such as "Gekocht, im Vorrat" (RP2) or "Reicht nicht" stands under "Geplant" (proposal 2026-12-29).
And: its small picture in the image row keeps the dashed frame (M13) and is in full colour too (proposal 2026-12-29).
And: opened in "Balken" with eaten and planned rows, the one line on top says "Gegessen und geplant" instead of "Gegessen" (M56), because it stands over both (phone test 2026-12-30, session decision).
And: opened in "Balken", the line "Geplant" over the planned rows (M56) shows only where nothing was eaten, with the arrow that closes the meal (proposal 2026-12-29, because each row says the word now; without "Alle essen" since GP18).

### GP8 – The check in the section "Geplant" asks for the meal
Source: Issue, proposals from the mock; Mock D1; never guess the meal: task 2026-12-29.
Given: 19:00, "Gurkensalat" in the section "Geplant" of today.
When: I tap its check button, or "Wie geplant gegessen" on its page.
Then: a sheet asks "Zu welcher Mahlzeit?" with "Frühstück", "Mittagessen", "Abendessen" and "Snack"; none is picked.
| I then                              | Then                                                                 |
| ----------------------------------- | -------------------------------------------------------------------- |
| tap "Abendessen"                    | it is eaten at "Abendessen", as a tick there does today (RP5, RP6, K for the Vorrat) |
| close the sheet                     | nothing changes; the plan stays in "Geplant" and can be ticked again |
| tap "Rückgängig" after eating       | the entry is gone and the plan is back in "Geplant", without a meal  |
And: the message after eating names the picked meal: "Gurkensalat zum Abendessen eingetragen" (phone test 2026-12-30, session decision). A plan that had a meal keeps "Gurkensalat eingetragen". When its food is gone from the Vorrat, or a recipe plan takes nothing from it, the message says that instead of the meal, as before: "Eingetragen – nicht mehr im Vorrat" (session decision 2026-12-31).
And: when eating fails, the plan stays in "Geplant", without a meal.
And: a plan of a cooking with several meals (RP12) asks first for the meal, then how much was taken (proposal 2026-12-29).
And: a plan with a meal is eaten with one tap, without this question.
And: before the plan's day has come there is no check button, as before.

### GP9 – Eaten entries change the meal by dragging too
Source: Issue ("generell sollen artikel per drag and drop die tageszeit wechseln können"); Mock D5.
Given: "Apfel" (105 kcal) eaten at "Abendessen".
When: I drop it on "Mittagessen".
Then: it stands eaten at "Mittagessen" of the same day, with the same time and amount, and both meals count anew. Nothing changes in the Vorrat.
And: a message says "Apfel zum Mittagessen verschoben", with the picture of the food as in AM9, with "Rückgängig" (proposal 2026-12-29).
And: a merged row ("2", L5) moves with all its entries, and one "Rückgängig" brings all back; a sub row of an opened merged row moves alone (proposal 2026-12-29).
When: saving fails. Then: the entry stays where it was and a message says so.

### GP10 – Holding a row drags it; holding anything else edits the tiles as before
Source: Issue, proposals from the mock ("Halten auf einer Zeile zieht, statt die Kacheln zu bearbeiten"); task 2026-12-29 ("auf Überschriften bleibt es wie heute").
Changes D4 for the tile "Essensliste".
| I hold, outside edit mode                                    | Then                          |
| ------------------------------------------------------------ | ----------------------------- |
| a row: in "Geplant", eaten, or planned in a meal             | the row is lifted (GP5)       |
| a heading, a bar, an empty meal time, the image row, "Alle essen", "Mahlzeit kopieren" | edit mode starts (D4) |
| any other tile                                               | edit mode starts (D4)         |
| a row on the meal page (M20)                                 | nothing: there is no other meal to drop it on |
In edit mode, holding a row lifts the tile (D13, D14), not the row.

### GP11 – While I drag in "Liste", every meal time shows
Source: proposal 2026-12-29 ("Liste" hides empty meal times, R5, so there would be no place to drop).
Given: view "Liste", only "Abendessen" has entries.
When: I lift a row.
Then: "Frühstück", "Mittagessen" and "Snack" show too, each as its heading, and take the row. After letting go the empty ones are gone again.

### GP12 – Without dragging: the page of the entry
Source: task 2026-12-29 ("Wer nicht ziehen kann, braucht einen Weg ohne Ziehen").
| Entry                 | Way                                                                                       |
| --------------------- | ----------------------------------------------------------------------------------------- |
| a plan without a meal | tap the row; the top shows only the day, "Heute"; the menu of "Verschieben" offers the four meals, none ticked; pick one, and it moves at once (AM10) |
| a plan with a meal    | the same, its meal ticked, as before                                                      |
| an eaten entry        | tap the row, "Verschieben" (AM9)                                                          |
Then: the entry stands at the picked meal, as after a drag (GP6, GP9).
And: a screen reader offers the meals as actions on the row itself, e.g. "Für Abendessen planen" (proposal 2026-12-29).

### GP13 – Plans without a meal count for the day, in no meal
Source: Issue ("im Balken der Teil in der Planfarbe wie heute"); B12; proposal 2026-12-29 for the tile "Mahlzeiten".
Given: today, eaten 105 kcal at "Abendessen", the plans "Lasagne" 480 kcal without a meal and "Skyr" 99 kcal at "Frühstück".
| Place                                              | "Nach Plan" on          | "Nach Plan" off |
| -------------------------------------------------- | ----------------------- | --------------- |
| the day's planned kcal in "Tagesbudget"            | 579                     | –               |
| "Frühstück": planned part                          | 99                      | none            |
| "Abendessen": planned part                         | none                    | none            |
| the tile "Mahlzeiten"                              | Frühstück 99, Abendessen 105 | Abendessen 105 |
On a coming planned day both plans count in the day's kcal and macros, as before.
And: open plans of past days (the hint, M27), the calendar dots, "verplant" in the Vorrat and the linked portions of recipes (RP2) count a plan the same, with or without a meal.
And: "Mahlzeit kopieren" of a meal leaves plans without a meal out: they are in no meal (session decision 2026-12-29).

### GP14 – One day's order for the portions of a cooking
Source: RP3; proposal 2026-12-29.
Changes RP3 ("Within one day the order is …").
Within one day: Frühstück, Mittagessen, Abendessen, Snack, then the plans without a meal, the one planned first before the others.
| Plans of "Shakshuka" on Friday, 2 portions cooked                      | Linked                      |
| ---------------------------------------------------------------------- | --------------------------- |
| without a meal (made 10:00), Abendessen, Mittagessen                    | Mittagessen, Abendessen     |
| without a meal (made 10:00), without a meal (made 9:00), Snack          | Snack, the one made at 9:00 |
And: giving a linked plan a meal keeps its portion.

### GP15 – The first time, a sheet explains the diary
Source: Issue ("wir brauchen ein leines tutorial wenn man tagebuch das erste mal öffnet"; "fürs erste reicht das tutorial für seite 6"); Mock D6.
When: I open the diary for the first time and its day has loaded.
Then: a sheet "So geht dein Tagebuch" shows three rows, each with a sign, and the button "Verstanden":
| Row                         | Text                                                                 |
| --------------------------- | -------------------------------------------------------------------- |
| "Geplantes steht oben"      | "Was du planst, landet zuerst im Abschnitt „Geplant“."               |
| "Halten und ziehen"         | "So kommt es zu einer Mahlzeit. Das geht auch mit Gegessenem."       |
| "Gegessen? Haken antippen"  | "Erst dann zählt es als gegessen."                                   |
| I                                                         | The next time I open the diary |
| --------------------------------------------------------- | ------------------------------ |
| tap "Verstanden"                                          | no sheet                       |
| close it by a tap beside it, back, or dragging it down    | no sheet                       |
And: who used the app before the update sees it once too, because planning and holding work differently now; it is remembered on the phone (proposal 2026-12-29).
And: it never stands over another sheet, question or page; it then comes the next time the diary is free (proposal 2026-12-29).
Not: animations (an idea in #329).

### GP16 – The shopping list names the day of a plan without a meal
Source: shoppinglist K14; proposal 2026-12-29.
| The food is missing for                    | Note on the shopping list |
| ------------------------------------------ | ------------------------- |
| a plan on Wednesday, "Frühstück"           | "Für Mi · Frühstück"      |
| a plan on Wednesday, without a meal        | "Für Mi"                  |
And: on one day the foods for plans without a meal stand before those for "Frühstück".

### GP17 – Older versions of the app read it without a crash
Source: task 2026-12-29 ("ältere App-Versionen dürfen an einem Plan ohne Mahlzeit nicht abstürzen"); read in version 3.11.1; 3.12.0 reads both the same way.
| A phone with 3.12.0 reads                          | It shows                                         |
| -------------------------------------------------- | ------------------------------------------------ |
| a plan without a meal                              | the plan at the meal that fits the time it was planned at, as if it was made there |
| a food on the household's list for such a plan     | the food, without the note                       |
And: when a member with 3.12.0 or older changes the household's list, the note "Für Mi" of such plans goes for everyone; the foods stay (accepted, proposal 2026-12-29).
And: when that phone saves such a plan again (a changed amount, a cooked recipe), the plan keeps that meal from then on. Accepted: nothing is lost, and only a person with two phones on two versions can see it; no minimum version is needed (proposal 2026-12-29).
And: the Firestore rules stay as they are: they see only the day of a plan, the rest is encrypted.

### GP18 – "Alle essen" stands beside "Mahlzeit kopieren"
Source: User 2026-12-29, looking at the phone, passed on by another session: "'Alle essen' ist seh nach am klapp indikator. 'alle essen' soll rechts neben mahlzeit kopieren."
Changes M44, M56 and M59 for the opened meal time in "Balken".
| "Abendessen" opened, with       | Line "Geplant"                        | Bottom row, from left to right      |
| ------------------------------- | ------------------------------------- | ----------------------------------- |
| three planned entries           | only the up arrow at its right end    | "Mahlzeit kopieren", "Alle essen"   |
| one eaten, three planned        | none; the arrow stands at "Gegessen"  | "Mahlzeit kopieren", "Alle essen"   |
| one planned entry               | only the up arrow                     | "Mahlzeit kopieren"                 |
And: "Alle essen" ends at the right edge of the content (M59).
And: when both do not fit in one row, as at text size 2.0, "Alle essen" stands below "Mahlzeit kopieren", at the same left edge (session decision 2026-12-30).
Not: "Alle essen" beside the arrow.
Unchanged: the meal page (M44, no arrow there) (user 2026-12-30: "Nein, so lassen").

### GP19 – The quick entry opens ready to type the calories
Source: phone test 2026-12-31 (the calorie field had the green frame of a missing value, but no keyboard was open); session decision 2026-12-31, user may object.
Given: "Essen", then "Schnell".
Then: the keyboard is open and the cursor stands in "Kalorien"; the name stays empty and optional.
And: "Ins Tagebuch" or "Einplanen" and the field stay in view above the keyboard (inventory K44).

### GP20 – The review hint ends with one full stop
Source: phone test 2026-12-31 ("24. Dez. - 30. Dez..").
| Last day of the week | German            | English            |
| -------------------- | ----------------- | ------------------ |
| 30 December          | "… - 30. Dez."    | "… - Dec 30."      |
| 7 May                | "… - 7. Mai."     | "… - May 7."       |

### GP21 – The bin on the plan page stands beside "Wie geplant gegessen"
Source: User 2026-12-31 ("plan braucht mülleimer symbol neben "wie geplant essen"."), passed on by another session. The side and the look: as on an eaten entry (AM3), session decision 2026-12-31, user may object.
Changes AM4 (no bin) and the row "plan in the diary" of inventory K113.
Given: a plan of "Haferflocken", its page open.
Then: the bin stands left of the main button, in its row; a screen reader calls it "Aus Plan entfernen".
| The page                                             | The bin                |
| ---------------------------------------------------- | ---------------------- |
| plan for today, "Wie geplant gegessen"               | shows, can be tapped   |
| plan for a later day, the main button locked         | shows, can be tapped   |
| I typed another amount, "Plan speichern"             | shows, can be tapped   |
| the keyboard is open                                 | shows above the keyboard |
| text size 2.0                                        | shows in full, beside the main button |
When: I tap it.
Then: no question comes; the plan is gone, the page closes, and "Haferflocken aus dem Plan entfernt" shows with "Rückgängig" (D1).
Not: "Aus Plan entfernen" a second time in the card "Plan"; it holds only "Auch planen für…" (session decision 2026-12-31, user may object).
