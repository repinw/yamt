# Einheitlicher Look – acceptance criteria

Criteria for issue #1021 "Einheitlicher Look in der ganzen App": the theme
values (plan phase 2), the shared building blocks (phase 3), and the move of
each area to them (phase 4).

Sources and their short names:

- **Decision 1–5**: the user's Phase 0 decisions of 2026-12-05, section
  "Entscheidungen Phase 0" of the plan. Mock canvas:
  https://claude.ai/artifact/Eqm76xYzHEBSxLmZDvwoo8 (pages 1–5).
- **Plan**: the plan of #1021 "Einheitlicher Look", phases 2–5.
- **Report**: a finding of the unslop report (master 1eb8e7092, 2026-12-05),
  named by file and line. A report proposal is not a source on its own.
- **Guard**: a look rule already enforced (`architecture/widgets-and-ui.md`,
  section "Look"; architecture test `look-*` with a shrink-only baseline).
- **User rule**: a standing UI rule of the user: (a) wherever kcal shows,
  protein, carbs and fat show too, in their fixed macro colours, colour on
  the numbers only, no pills or boxes; (b) app texts say "wir"; (c) a minimal,
  space-saving UI without redundant titles or labels.
- **Session**: a small value the #1021 session settled itself, listed under
  "Von der Session entschieden"; the user may overrule it.

## In scope and excluded

In scope: `lib/core/theme/`, `lib/core/constants/`, `lib/core/widgets/`, and
every feature in `lib/features/` except the excluded ones below (plan,
phase 5: "Sperrliste leer").

Excluded until their own branches land on master (orchestrator, updated
2026-12-06): `scanner` (Beleg-Prüfung, #544). `onboarding` waits for its own
redesign (S6). The diary budget and week card
(`lib/features/diary/presentation/widgets/diary_budget_card/`,
`diary_week_card/`) are in scope since #1006 landed (orchestrator,
2026-12-06); the holo look of the budget card stays (B2). Einkaufsliste,
Vorrat, Kochbuch and Kochmodus are in scope since their branches landed.

## Theme values

### T1 – Geist is the only text font
Source: decision 3 ("nur geist. ich mag geist+").
Rule: every text style of the theme, light and dark, uses the font family
Geist. Plus Jakarta Sans and JetBrains Mono are gone: no text style in `lib/`
names them, and the app no longer bundles them. Numbers that must line up
(nutrition table) use Geist with tabular figures (T4).
Source for Mono: user, 2026-12-05, mock page "6 Mono", variant C ("geist ist
ziemlich sexy. mach es überall").

### T2 – Text weights follow choice B
Source: decision 1 ("nimm mal B aber lass alle zhalen wie sie sind").
| Text role                   | Weight |
| --------------------------- | ------ |
| Titel                       | 600    |
| Namen in Listen             | 600    |
| Zweite Zeile, Labels, Chips | 500    |
Numbers follow T3. (List names 600: session, S1.)

### T3 – Numbers keep the weight they have today, through a number style
Source: decision 1 ("lass alle zhalen wie sie sind"); plan, phase 2.
Rule: kcal, Makros, Mengen and the big budget number take their style from a
number style of the theme in `lib/core/theme/`, not from a local
`fontWeight`. Each shows in the weight it has on master 1eb8e7092, w900
included (the guard does not scan `lib/core/theme/`). Before tests are
written, the weights are read from master into a table here.

### T4 – Every number style uses tabular figures
Source: plan, phase 2; report (tabular figures only in 5 files).
Rule: each number style of the theme carries `FontFeature.tabularFigures()`.
Example: "111 kcal" and "888 kcal" in the same style have the same width.

### T5 – One heading style, sentence case, no letter spacing
Source: decision 2 ("schatzschreibung"); plan, phase 2; guard
`look-uppercase`.
Rule: `graphit_text_styles.dart` holds one heading style; its letter spacing
is 0. A heading shows its text as the ARB gives it: "oder" stays as written,
never "ODER".
Must not: the uppercase kicker style with tracking 1.8 stays in use.

### T6 – Spacing and radius sit on the 4 grid
Source: plan, phase 2; report (`app_layout_constants.dart`: AppSpacing.sm =
10, lg = 14, AppRadius.md = 14; `settings_tiles.dart:155` radius 11).
Rule: AppSpacing holds 2, 4, 8, 12, 16, 20, 24, 32 (2 only as hair gap);
AppRadius holds 4, 8, 12, 16, 24 and pill. 10, 11 and 14 are gone. (Session,
S2.)

### T7 – Tints come from two tint tokens
Source: plan, phase 2; report (~12 alpha tints 0.06–0.55).
Rule: the theme offers a weak tint (8 %) and a strong tint (16 %). A tinted
surface in scope uses one of them, never its own alpha value. (Session, S3.)

### T8 – Icon sizes 20 and 24 come from AppSizes
Source: plan, phase 2.
Rule: `AppSizes` holds an icon size 20 and an icon size 24.

### T9 – Icons are rounded only
Source: guard `look-icon-style` and `look-sparkle-icon`; report (315×
rounded, 176× outlined, 100× filled; `Icons.auto_awesome` in ~8 places).
Rule: an icon in scope is an `Icons.*_rounded`. No outlined, no filled, no
Cupertino icon, no `Icons.auto_awesome`.
An "off" state shows through colour (muted) or a different rounded icon,
never an outlined one (session, S8).
Changed 2026-12-22 (#967, decision 2026-12-21 "Icon-Satz C"): the drawn
food icons of an item without a picture (core widgets G1–G15) are
pictures, like a product photo, not UI icons; this rule does not apply to
them.

### T10 – The default plan colour is teal
Source: user, 2026-12-05/06 (via orchestrator and in #1021: the colour of
"Nach Plan" on the budget card becomes the default; "ja genau" to taking the
plan colour the user set under "Eigene Farben"). The user's own value, read
from the phone: dark `#53F2BC`.
| Theme | `FoodLabelColors.plan` before | After     |
| ----- | ----------------------------- | --------- |
| dark  | `#D3A272` (brown)             | `#53F2BC` |
| light | `#9C6B3C` (brown)             | `#0E9F7B` |
The light value is the same hue darkened so it reads on the light paper
(session, S12).
Rule: only the default changes. A user with own colours ("Eigene Farben",
design `custom`) keeps the plan colour saved there, because the custom
colours are stored as a full set.

## Shared building blocks

### B1 – AppCard: round, hairline, no shadow
Source: decision 4 ("auf jeden fall B!!!": round, radius 16, hairline, no
shadow, everywhere); plan, phase 3.
Rule: `AppCard` has corner radius 16, a one-line hairline border, elevation 0,
no shadow, and inner padding 16 on every screen (padding: session, S4).
Must not: a card in scope draws its own shape, a 2 px border, or a shadow
(report: `cookbook_recipe_card.dart:89-95` shadow plus hairline).
Exception: the diary week card has no hairline, like the steps card beside it
(user, 2026-12-06: "das schrittewidget hat keinnen rahmen. lass den rahmen
weg").

### B2 – The holo budget card stays as it is
Source: decision 4 ("Die Budget-Karte (Holo) bleibt wie sie ist").
Rule: the diary budget card keeps its holo gold look; it does not become an
`AppCard`.
Its gradient is a fixed exception in the guard (user, 2026-12-05, Q3).

### B2a – The steps fire stays as it is
Source: user, 2026-12-05 ("bleibt so, ist eine belohnung").
Rule: at twice the step goal the steps card keeps its glowing rim, flame and
fire in the goal line. Its glow is a fixed exception in the guard, like the
holo card. The smooth growth of the budget card on opening stays too
(session, S9).

### B3 – AppSectionHeader: sentence case, no number
Source: decision 2 ("entferne alle zhalen aus der überschrift"); plan,
phase 3.
Rule: `AppSectionHeader` shows its text in the heading style of T5. It takes
no count and shows no number.
| Heading today                     | After                     |
| --------------------------------- | ------------------------- |
| "4 Rezepte"                       | gone (see B4)             |
| "1 im Haushalt"                   | no number in the heading  |
| "AUS DER ALTEN VERSION · 1 OFFEN" | no heading (session, S5)  |

### B4 – The kicker line over Kochbuch goes
Source: decision 2 ("im kochbuch juckt es auch niemanden wie viele rezepote
man hat").
Given: I open the Kochbuch with 4 recipes.
Then: the title "Kochbuch" stands without a line above it; "4 Rezepte" shows
nowhere above the title.
(Vorrat: same rule, "19 Lebensmittel" goes, once inventory moves.)

### B5 – AppImagePlaceholder: calm surface with a muted initial
Source: decision 5 ("c": calm surface, surfaceVariant, radius 12, hairline,
muted initial, the same everywhere).
Given: a food or recipe without a picture, named "Apfel".
Then: in its place stands a surface in the surface-variant colour with
radius 12 and a hairline, showing a muted "A".
And: the diary and the Kochbuch show the same placeholder (Vorrat once it
moves).
Must not: the slanted label or the lime gradient shows.
Changed 2026-12-22 (#967, "So funktioniert es" in the comment of
2026-12-22): the placeholder with the initial is now the last step. An item
without a picture shows its drawn icon on this same surface when it has one
(core widgets G1, G2); the muted initial shows only when it has none, and
while no answer has come. Example: "Apfel" with no picture and no icon
shows "A"; with the icon `apfel` it shows the drawing.

### B6 – AppMacroLine: kcal, F, K, E, colour on the numbers only
Source: plan, phase 3; user rule (a). Order changed 2026-12-24: User
2026-12-23, "Fett, Kohlenhydrate und Eiweiß sollen appweit in der
reihenfolge stehen."
| Input                                    | Expected                       |
| ---------------------------------------- | ------------------------------ |
| 120 kcal, protein 3, carbs 12, fat 4     | 120 kcal · F 4 · K 12 · E 3    |
| 95 kcal, protein 3.4, carbs 20, fat 0    | 95 kcal · F 0 · K 20 · E 3,4   |
Rule: the numbers of F, K and E show in the fixed colours of fat, carbs
and protein; letters, unit and separator stay in the text colour. A 0 shows as
"0"; a decimal shows with one place in the locale (format: session, S7).
Must not: a pill, box, border or tinted background around a value.

### B7 – Wherever kcal shows, the macros show too
Source: user rule (a); report (settings macro sheet: preview in tinted boxes
with a border).
Rule: in scope, every place that shows kcal for a food, a meal or a day uses
`AppMacroLine` or shows F, K and E beside it the same way.
Example: the preview in the macro goals sheet shows the three numbers in
their colours, without tinted boxes or borders.

### B8 (Look) – AppMacroLine never splits a group
Source: user decision 2026-12-17, "A: ganz zeigen" (phone test #323, finding:
"· K" at the end of a line).
Rule: the macro line wraps only between its " · " groups. Each of "120 kcal",
"≈ 120 kcal", "F 4", "K 12" and "E 3" stays whole on one line.
Must not happen: "120 / kcal", "K / 12", or "· K" at the end of a line.
Changed 2026-12-19 (phone test 2026-12-19: on recipe cards a line ended with
a lone "·", "≈ 560 kcal · E 33,5 ·" / "K 83 · F 8,7", and at text size 2.0 a
line started with "· E 27,9 ·"): no line starts or ends with the separator
"·". Where the line wraps between two groups, the separator at that break
does not show.
| Line fits in      | Shows                                     |
| ----------------- | ----------------------------------------- |
| one line          | "≈ 560 kcal · F 8,7 · K 83 · E 33,5"       |
| two lines         | "≈ 560 kcal · F 8,7" / "K 83 · E 33,5"     |
| four lines (2.0)  | "≈ 560 kcal" / "F 8,7" / "K 83" / "E 27,9" |
Must not happen: "F 8,7 ·" at the end of a line, "· F 8,7" at the start
of a line, or a line holding only "·".

## Moving the areas

### M1 – The guard baseline is empty for every in-scope file
Source: plan, phase 4 ("Sperrliste für den Bereich auf 0") and phase 5;
guard.
Rule: `test/architecture/look_baseline.dart` holds no entry for a file in
scope. The emoji baseline holds no entry for the ARB lines these files use.
Exception: the functional gradients (colour wheel, colour sliders, scanner
beam) and the holo budget card keep their gradient. The guard lists them as
a fixed exception, not as baseline entries (user, 2026-12-05: "ja das sind
ausnahmen").
Exception (changed 2026-12-19): the baseline of the rule
`look-name-ellipsis` may hold in-scope files. That rule came after the plan
(orchestrator 2026-12-17 on #1062, user decision 2026-12-17 "A: ganz
zeigen") and counts the cut-off texts that already exist; its counts only
go down, and a count goes up only with the user's yes noted beside it
(guard, `architecture/widgets-and-ui.md`, section "Look"; user 2026-12-19
"Max. 3 Zeilen" for the Vorlage name on a Vorlage card in the Kochbuch's
row "Vorlagen", cookbook_new B30; changed 2026-12-25: before, it stood for
the row "Ohne Rezept", which is gone).
Every other `look-*` rule stays empty for in-scope files.

### M2 – No emoji, sparkle, glow or gradient in scope
Source: plan, phase 4; guard `look-emoji`, `look-glow-gradient`.
| Report finding                                                              | After                        |
| --------------------------------------------------------------------------- | ---------------------------- |
| `diary_weight_missing_prompt_card.dart:40` glow (blur 18)                   | no glow                      |
| `diary_day_type_labels.dart:7-8` 🏋️ 🛋️                                     | icon or words                |
| `calorie_goal_training_days_card.dart:177,182` 🏋️ 🛋️, German in code       | icon or words, text from ARB |
| `meal_template_recipe_template_sheet.dart:435-449` gradient, border, shadow | flat                         |
| same file `:643-654` glow, `:182-186` ShaderMask, `:402` 🍳, `:662` sparkle | gone                         |
| `new_recipe_sheet.dart:82` sparkle                                          | gone                         |
| `app_de.arb:863` "✨"                                                       | no emoji                     |
| `auth_form_components.dart:374-385` gradient, coloured shadow               | flat                         |
| `welcome_page_editorial_aside.dart:47-54` gradient surface                  | flat                         |
| `settings_macro_goals_carbs_notice.dart:31` sparkle                         | gone                         |

### M3 – No uppercase kicker in sheets, settings and login
Source: decision 2; guard `look-uppercase`; report (26 uppercase kickers in
diary sheets; `settings_tiles.dart:36-41` section title 11 px w900, tracking
0.8; login "ODER").
Rule: these headings show in sentence case through T5 or `AppSectionHeader`,
with letter spacing 0 and no w900.

### M4 – No w900 in scope outside the theme
Source: decision 1; guard `look-font-weight-900`; report
(`diary_calendar_month_grid.dart:208`; `settings_macro_goals_preview_card.dart:70,180-197`).
Rule: words take their weight from the theme (T2), numbers from the number
style (T3). No `FontWeight.w900` in a widget in scope.

### M5 – No number in a settings heading
Source: decision 2 ("1 im Haushalt" is among the numbers that fall away).
Given: I open Einstellungen in a household of one.
Then: no heading shows "1 im Haushalt" or any other count.

### M6 – Texts follow the report
Source: plan ("Texte wie im Bericht"); user rule (b), (c).
Rule: no exclamation mark in titles or status texts ("Ziel erreicht",
"Glückwunsch" title gone, "Guten Appetit" as a status sentence); "..." becomes
"…"; no emoji in ARB; "Eiweiß" everywhere instead of "Protein" in German
labels; the settings subtitle "Verwalte deine Einstellungen" is gone (user
rule c).

## Input and search fields (2026-12-27)

Criteria for the input fields part of #1021, branch
`feat/1021-input-fields-trial` ("Probelauf": user 2026-12-23, "Ja,
Probelauf"; the criteria stay mandatory).

Sources and their short names:

- **User 23.12.**: "eingabefelder sollen appweit nicht mehr mit nur einem
  strich dargestekllt werden. da muss sich wer drum kümmern" (2026-12-23);
  the user's pick on the canvas "Eingabefelder"
  (https://claude.ai/artifact/V2vdDTCcrTuaB3EZ8ivg5y): "1, gefüllt"
  (2026-12-23) = filled, corners 12, a fine line all round, green with focus,
  red with an error; on the "Was fehlt?" field of the Ablage: "nein bleibt
  nicht rund" (2026-12-23, after an earlier "Ja, bleibt rund", which it
  replaces).
- **User 24.12.**: "die felder sind viel zu hell auf hell ohne rahmen sieht
  man sie kaum" (2026-12-24, phone test, light design).
- **User 26.12. a**: "es fehlt noch dass alle textfelder die als balken
  gezeichnet werden anders aber überall gleich aufgebaut werden"
  (2026-12-26).
- **User 26.12. b**: "alle suchfelder sollen gleiches look and feeld haben
  und ebenfalls aus einem modul kommen" (2026-12-26, phone test; comment of
  2026-12-26 in #1021; pictures `suchfeld/02d-text.png` (KI page, today) and
  `suchfeld/05a-suche.png` (Vorrat, today)).
- **Draft**: the German draft F1–F7 of 2026-12-26 (`probelauf-1021.md`).
  Its own choices are marked "proposal 2026-12-26, user may object".
- **Orchestrator 27.12.**: four points the orchestrator settled on
  2026-12-27, each marked "session proposal 2026-12-27, user may object".
- **Inventory**: the list of all fields, `eingabefelder-1021/bestand-2026-12-26.md`
  with its recount of 2026-12-27 (67 fields, 4 places of the search field).

Scope: every input field of the app, as the inventory lists them,
including the receipt dialogs ("Beleg") and the login. The receipt is
excluded from this file's other criteria (section "In scope and
excluded"); for fields it is in, because the user said "appweit" (proposal
2026-12-27, user may object). Onboarding has no input field today.

Colours named below are the app's food label colours (light / dark) and the
app's error colour (light `#BA1A1A`, dark `#FFB4AB`). "Page" is the page
background ("paper", light `#EBEBE8`, dark `#121313`); "sheet" is a sheet
from the bottom or a dialog ("card", light `#FAFAF8`, dark `#1B1C1C`). The
contrast values are computed with the WCAG formula from these colours
(2026-12-27).

### F1 (Look) – Every input field has the same shape
Source: User 23.12. ("1, gefüllt"; "nein bleibt nicht rund"); User 26.12. a;
draft (drop-down fields too: proposal 2026-12-26, user may object); the
line widths and the dark focus colour as inventory K119 (proposal
2026-12-27, user may object); the open drop-down: session proposal
2026-12-28, user may object (Flutter gives an open drop-down no state of its
own). Seen and approved by the user as pictures of the example fields:
User 2026-12-28 ("Ja passt").
Applies to: every input field on a page, in a sheet and in a dialog, in light
and dark, drop-down fields included, except F10.
| State        | Field                                                                                              |
| ------------ | -------------------------------------------------------------------------------------------------- |
| no focus     | filled (F2); corners 12; a 1 dp line all round in "rule" (`#C4C4BF` / `#393A3A`)                    |
| focus        | filled; corners 12; a 2 dp line all round in green: "accentText" `#4F6A00` light, "accent" `#C7F23A` dark |
| error        | filled; corners 12; the line in the app's error colour, 1 dp without focus, 2 dp with focus          |
| required, still empty | filled; corners 12; a 2 dp line all round in "accent" (`#B6E21F` light, `#C7F23A` dark), as before; a state of its own besides focus and error (e.g. kcal in "Schnelleintrag", "Packungsgröße" of an own product; User 2026-12-29: "grün lassen", also in dark, where focus has the same green) |
| drop-down    | as "no focus", also while open; the green line of "focus" while it has the focus, also after a pick, until another field gets it (checked in Flutter 2026-12-28; changed 2026-12-28; before: open, as "focus") |
Cases, one per group of the inventory: "Notiz" in the details sheet of the
Einkaufsliste; "Was fehlt?" in the Ablage; the text field of "Liste
importieren"; "Name" and "Gewicht, leer" of the Utensilien; "Topf auf der
Waage"; "Fertig gekocht"; the seven fields of the calorie entry, one below
the other; the name field at the top of a recipe, of an own product and of
a meal; the weight dialog; "Größe" in the profile; the login fields; the
receipt dialogs (price, store name, barcode); the drop-down field of the
calorie entry; the amount of each meal in "Wie viel hast du genommen?"
(diary RP12; added 2026-12-28, proposal, user may object).
And: "Was fehlt?" has corners 12 like every other field and is as high as
the button beside it at text size 1.0, its text level with the middle
(phone test 2026-12-29); the button stays as it is (proposal 2026-12-23, user may
object).
And: in the form of an own product the unit button is as high as
"Packungsgröße" beside it and is a grey button like "Scannen"; "Barcode" has
the line of "required, still empty" until it holds a number or "Hat keinen"
is chosen (phone test 2026-12-29).
Must not: a field drawn only as a line under its text; a field fully round
(pill) or with square corners; a field without a line all round; a focus
line in another colour than the green above; the error line in "fast leer"
orange; the "accent" line of a required empty field on a field that is not
required or not empty.
Phone only: how the field looks beside the round button of the Ablage, in
the headers of recipe, own product and meal, and in "Fertig gekocht".

### F2 (Look) – The fill stands out from the page and the sheet
Source: User 24.12.; inventory K119 (the fill of the eat page); colours and
limits: draft (proposal 2026-12-26, user may object); values recomputed
2026-12-27. Seen and approved by the user as pictures of the example
fields: User 2026-12-28 ("Ja passt").
Rule: the fill is "track" `#D6D6D1` in light and "tile" `#2A2B2B` in dark.
| Mode  | Field lies on          | Limit for the fill | Computed |
| ----- | ---------------------- | ------------------ | -------- |
| light | sheet `#FAFAF8`        | at least 1.3 : 1   | 1.40 : 1 |
| light | page `#EBEBE8`         | at least 1.2 : 1   | 1.22 : 1 |
| dark  | sheet `#1B1C1C`        | at least 1.15 : 1  | 1.20 : 1 |
| dark  | page `#121313`         | at least 1.15 : 1  | 1.31 : 1 |
For comparison, white (today in the Einkaufsliste, the Utensilien, the
profile and the login): 1.05 : 1 on the sheet, 1.19 : 1 on the page.
The limits hold for the designs "Hell" and "Dunkel" and for fields on a page
or a sheet. A field on a tile or a grey button surface is not covered (in
dark the fill is the tile colour itself, 1.0 : 1, and only the line shows
the field; in light the grey button surface `#DCDCD7` is 1.06 : 1 from the
fill). With "Eigene Farben" the fill is the "track" (light base) or "tile"
(dark base) colour of the user's set; no limit is checked there (proposal
2026-12-27, user may object).
Must not: a white or near-white fill in light; on a page or a sheet, a fill
in the colour of that page or sheet.
Phone only: whether the fill reads clearly on the phone in light mode.

### F3 (Look) – Label, text, hint and error are readable
Source: draft F3 (label inside, error below, label and text at least
4.5 : 1 on the fill: proposal 2026-12-26, user may object), corrected
2026-12-27 (see below); the label colours, the hint and unit colour and the
captions above a field: proposal 2026-12-27, user may object. Seen and
approved by the user as pictures of the example fields: User 2026-12-28
("Ja passt"), also the pot error under its field (inventory K142).
Rule: a field that carries its own label shows it small at the top inside
the field, also while the field is empty; it never sits on the line. A
caption or title that stands above a field today ("Menge" and "Name" of
"Neue Portion", "Topf auf der Waage") stays above it. The error message
stands under the field, in the error colour.
Correction of the draft: on the light fill `#D6D6D1` "muted" reaches only
4.19 : 1, "accentText" 4.24 : 1 and the error colour 4.43 : 1, so none of
them can colour the label there; "ink" reaches 12.63 : 1. On the dark fill
`#2A2B2B` "muted" reaches 5.02 : 1, "ink" 11.99 : 1.
| Text on the fill | Light            | Dark             | Limit           |
| ---------------- | ---------------- | ---------------- | --------------- |
| typed text       | "ink", 12.63 : 1 | "ink", 11.99 : 1 | at least 4.5 : 1 |
| label            | "ink", 12.63 : 1 | "muted", 5.02 : 1 | at least 4.5 : 1 |
| hint, unit       | "muted", 4.19 : 1 | "muted", 5.02 : 1 | none            |
The label keeps its colour with focus and with an error; only the line
turns green or red (F1).
Icons inside a field (the eye of the password field, a clear x, a
microphone) stay "muted" in every state, also with focus and with an error.
Only exception: while it listens, the microphone is green ("accentText"
`#4F6A00` light, "accent" `#C7F23A` dark), so I see that it records, as
before (session proposal 2026-12-28, user may object)
(2026-12-28, session proposal, user may object; the eye of the password
field had turned red). The error message lies on the page or the sheet
and passes there: light 5.41 : 1 on the page, 6.18 : 1 on the sheet; dark
10.96 : 1 and 10.06 : 1.
| Field, state                                         | Shows                                                       |
| ---------------------------------------------------- | ----------------------------------------------------------- |
| "Notiz, z. B. 500 g", empty, no focus                | the label small at the top inside, in "ink" (light); nothing on the text line |
| "Notiz, z. B. 500 g", typed "die magere", focus      | the label at the top, same colour; "die magere" under it; green line |
| "Gewicht, leer" (Utensilien) with an error           | red line; the label in its rest colour; the message under the field |
| "Topf auf der Waage", heavier than the empty pot     | the title stays above the field; red line; "Nicht schwerer als der leere Topf" under the field |
Must not: a label on the line of the border; a label in "muted",
"accentText" or the error colour on the light fill; a label that changes
colour with focus or error; typed text or a label under 4.5 : 1 on the fill;
an icon inside a field in the error colour; an icon in green, except the
microphone while it listens; a listening microphone in "muted".
Phone only: no.

### F4 (Look) – Large text and long texts
Source: draft F4; inventory K148 for the dock (proposal 2026-12-26, user
may object).
At text size 2.0 on a 360 × 640 screen, in light and dark: a field grows in
height with its text; nothing is cut and nothing overflows. A multi-line
field grows line by line; its label stays at the top inside.
Exception: the number in the dock of the eat page keeps its height and makes
its digits smaller as inventory K148 says.
| Case at text size 2.0, 360 × 640                    | Then                                                      |
| --------------------------------------------------- | --------------------------------------------------------- |
| the calorie entry with its seven fields             | each field whole, labels whole; the page scrolls          |
| "Neue Portion" with "Menge" 250 and "Name"          | both fields whole, "250 g" whole                          |
| the KI description with three lines of text         | the field three lines high, every line whole              |
| the inline field of a wish in the KI-Koch, also at 1.0 | its hint "z. B. Lachs, schnell" whole                  |
Must not: a letter cut at the top or bottom of a field; a label cut or
overlapping the text.
Phone only: how a large-text field feels to type in.

### F5 – Only the look changes
Source: draft F5 (proposal 2026-12-26, user may object).
Rule: what a field accepts, its checks, its keyboard type, the order of the
fields and their texts stay as they are. The dock of the eat page stays 52
high. The only changes in behaviour are the x of the Vorrat search (F7) and
the microphone and x of "Unbedingt rein" (F9).
| Field                         | Before and after                                    |
| ----------------------------- | --------------------------------------------------- |
| "Topf auf der Waage"          | checked when I am done typing; heavier than the empty pot shows "Nicht schwerer als der leere Topf" (inventory K142, K143) |
| "Notiz" (Einkaufsliste)       | "  500 g  " is saved as "500 g"; a pick replaces the note (shoppinglist K106) |
| the search                    | what is found and in which order stays (product_search_hub K14) |
Must not: a new or lost check, a changed keyboard, a changed text or hint,
a changed order of fields.
Phone only: no.

### F6 – The shape comes from one place
Source: User 26.12. a ("überall gleich aufgebaut"); User 26.12. b ("aus
einem modul"); draft F6 and F7 (architecture test: proposal 2026-12-26, user
may object).
Rule: a field that sets no shape of its own gets F1–F3 from the app theme.
The three own field shapes of today (eat page, Einkaufsliste, Utensilien)
are gone into it. Every search field is the shared search field
(`TextVoiceSearchBar`); its two look switches (`useCompactSurface`,
`useBareSurface`) are gone. An architecture test fails on a new
`UnderlineInputBorder` in a page or widget outside `lib/core/theme/`.
| Field                                                 | Shape                                       |
| ----------------------------------------------------- | ------------------------------------------- |
| "Notiz", "Name" of the Utensilien, the dock number    | the same corners, fill, lines (F1–F3)       |
| a field whose page sets no look                       | F1–F3                                       |
| search in the Vorrat, in the search, in "Unbedingt rein" | the same search field (F7)               |
Exceptions: the two fields of F10, and the dock number of the eat page,
which keeps its height of 52 and makes its digits smaller as inventory K148
says.
Must not: outside these exceptions, a page giving a field or a search field
its own fill, line, corner radius or font size. The line of a required,
still empty field (F1) is no exception: it is a state of the shared shape,
not a page's own line (2026-12-28, session proposal, user may object).
Phone only: no.

### F7 (Look) – Every search field looks the same
Source: User 26.12. b; comment of 2026-12-26 in #1021 ("Der Text steht höher
als Lupe und Mikrofon"); pictures `suchfeld/`; x in place of the
microphone: Orchestrator 27.12. (session proposal 2026-12-27, user may
object); the back arrow of the search stays: proposal 2026-12-26, user may
object; the text about 8 dp after the magnifier or back arrow: User
2026-12-28 ("Ja passt" to a tighter search); the microphone alone while
listening: session proposal 2026-12-28, user may object. Seen and approved
by the user as pictures of the example fields: User 2026-12-28 ("Ja passt").
Rule: shape and fill as F1 and F2. Inside, from left to right: the
magnifier (or, where the field leaves a page, the back arrow in its place),
the text, then the microphone while the field is empty, or the x
that empties it while it holds text. The text (typed text and hint) starts
about 8 dp after the magnifier or the back arrow (changed 2026-12-28).
While listening, the microphone stands alone at the right, also when the
field already holds text, so I can tap it to stop; the x comes back once
listening ends. Magnifier, text, microphone and x stand
centred on one line. Typed text stays on one line and scrolls while I type;
the hint may wrap, and the field then grows (product_search_hub K43). All
search fields have the same height at the same text size.
| Place                                                  | Today                                                      | After                                              |
| ------------------------------------------------------ | ---------------------------------------------------------- | -------------------------------------------------- |
| search (Essen, Vorrat "Hinzufügen", Kombinieren, Beleg, a recipe line, "Produkt ersetzen") | surface drawn by the page; the back arrow inside it at the left | F7; the back arrow stays at the left inside the field, in place of the magnifier (no second icon); the scan button stays right of it |
| "Welches nimmst du?" in the cooking mode (kochmodus P13) | a magnifier in place of the back arrow | F7 with the magnifier; the scan button stays beside it |
| the recipe view in the search                          | the shared field in its own wrapper                        | F7                                                 |
| Vorrat list                                            | dark surface without a line, nearly round, text high, up to 3 lines, x and microphone side by side | F7; sort and view buttons stay beside it |
| "Unbedingt rein" of the KI-Koch                        | own field, only a line, no microphone, no x                 | F7 with microphone and x (F9)                      |
| Vorrat list, typed "Test Mahlzeit"                     | wraps; the first line is cut                               | "Test Mahlzeit" on one line                        |
| Vorrat list, text size 2.0, typed "Test Mahlzeit"      | letters cut at the bottom                                  | every letter whole                                 |
| any search field, typed "Haferflocken" at 2.0, 360 wide | –                                                         | one line, scrolls, the word never breaks           |
And: the hints, tap targets and room of the search stay: "Essen suchen",
"Vorrat auffüllen" and "Womit ersetzen?" on one line at text size 1.0 on
384 dp (product_search_hub K49, K68); the microphone takes a tap in 48 by 48
(K65); 8 dp between field and list (K83); three whole hits with the
keyboard open while collecting (K58); "Wir hören zu …" while listening
(K80).
And: the sort and view buttons beside the Vorrat search are as high as the
field at every text size, and keep their width (phone test 2026-12-29).
Must not: x and microphone side by side; a search field with only a line
under it; a nearly round search field; text standing higher than the
magnifier; a page's own fill, line or font size for its search field; a
magnifier in the KI description (F8).
Phone only: how the field looks beside the scan button and beside the sort
and view buttons.

### F8 (Look) – The KI description is an input field, not a search field
Source: comment of 2026-12-26 in #1021 ("Hier beschreibt man ein Essen, man
sucht nicht; die Lupe passt deshalb nicht"); Orchestrator 27.12. (F1,
multi-line, microphone stays: session proposal 2026-12-27, user may
object); the x stays as today: proposal 2026-12-27, user may object (F5).
Given: the KI page "Mit KI schätzen".
Then: the description is a field as F1, without a magnifier, with the
microphone at its right; while it holds text, the x that empties it stands
beside the microphone, as today.
| I do                                        | Then                                                   |
| ------------------------------------------- | ------------------------------------------------------ |
| nothing typed                               | filled field, no magnifier, microphone                 |
| type "Test Linsen-Dal, 500 g"               | the text in the field; x and microphone at its right   |
| type a description longer than one line     | the field grows; every line whole (F4)                 |
| tap the x                                   | the field is empty; the microphone stays               |
Must not: a magnifier; a field drawn only as a line; the microphone gone
while text stands in the field.
Phone only: the real voice input.

### F9 – "Unbedingt rein" gets a microphone and an x
Source: Orchestrator 27.12. (session proposal 2026-12-27, user may object:
new behaviour, so the field is the same as every other search field);
User 26.12. b.
Given: the KI-Koch sheet "Unbedingt rein", the Vorrat holds "Reis",
"Linsen" and "Tofu", and "Linsen" is ticked.
| I do                                       | Then                                                                  |
| ------------------------------------------ | --------------------------------------------------------------------- |
| nothing typed                              | magnifier, hint "Im Vorrat suchen", microphone; no x                  |
| type "Re"                                  | the list shows "Reis" only, as today; the x stands where the microphone stood |
| tap the x                                  | the field is empty; all three show again; "Linsen" is still ticked; the microphone is back |
| tap the microphone and say "Tofu"          | the field shows "Tofu"; the list shows "Tofu" only, as if typed       |
And: listening, a denied microphone and the end of listening behave as in
the search field of the search (F5).
And: "Übernehmen (1)" still counts the ticked "Linsen" after the x.
And (session proposal 2026-12-28, user may object): when the microphone is
not allowed or fails, the existing message stands under the field inside
the sheet, visible. The same holds for the pick sheet "Welches nimmst du?"
of the cooking mode (kochmodus P13). The message goes as soon as I tap the
microphone again.
Must not: the x takes away a tick; x and microphone side by side; the
microphone message hidden behind the sheet.
Phone only: the real voice recognition.

### F10 – Two fields without a box of their own
Source: draft, "Ausnahmen" (proposal 2026-12-26, user may object);
shoppinglist K140.
| Field                                                 | Look                                                  |
| ----------------------------------------------------- | ----------------------------------------------------- |
| text typed directly into a recipe line                | no fill, no line, no box; it is part of the row       |
| the number between − and + in "Regelmäßig kaufen"     | no fill, no line, no box; it is part of the − / + row |
Must not: either of them drawn with a line under the text (shoppinglist
K140); a search field treated as an exception.
Phone only: no.

### F11 (Look) – The unit stands directly behind the number
Source: finding 2026-12-26 in the draft ("g" in the amount field stood far
right of the number); Orchestrator 27.12. ("g" directly behind the number,
everywhere: session proposal 2026-12-27, user may object); same height in
an empty and a filled field: inventory K143; long number, empty field, the
other units, one space: proposal 2026-12-27, user may object. Seen and
approved by the user as pictures of the example fields: User 2026-12-28
("Ja passt").
Applies to: every field that shows a unit ("g", "ml", "kg", "cm", "€"; and
"Stück" or "Portionen" in "Wie viel hast du genommen?", diary RP12, where
the unit stood beside the field: added 2026-12-28, proposal, user may
object).
Rule: the unit follows the number after one space, on the same baseline and
at the same height, also without focus. Number and unit move as one group
with the field's text alignment: left-aligned, the group starts at the left;
centred, the group stands centred.
| Field, input                                         | Shows                                                                 |
| ---------------------------------------------------- | --------------------------------------------------------------------- |
| "Topf auf der Waage", 1250                           | "1250 g", the "g" one space after the "0"                              |
| "Menge" of "Neue Portion", 250                       | "250 g" under the caption "Menge"                                       |
| "Menge", a food kept in ml, 250                      | "250 ml"                                                               |
| "Gewicht, leer" (Utensilien), 820                    | "820 g"                                                                |
| "Größe" (profile), 180                               | "180 cm"                                                               |
| the price of a receipt line, 2,49                    | "2,49 €"                                                               |
| "Wie viel hast du genommen?", Frikadellen, 3         | "3 Stück" inside the field, the group centred                          |
| "Wie viel hast du genommen?", Soße, 0                | "0 Portionen" inside the field, the group centred                      |
| "Topf auf der Waage", empty, no hint                 | "g" starting exactly where the first digit will start, with no space before it, at the height of a filled field; typing "1" pushes it right: "1 g" (changed 2026-12-28, session proposal, user may object) |
| "Nicht essbaren Anteil abziehen", empty, hint "–"    | "– g": the unit directly behind the hint                               |
| weight per piece in the Vorrat, empty, hint "Gewicht, falls du es weißt" | only the hint, no unit (the hint is a whole phrase; changed 2026-12-28, session proposal, user may object; before: the hint, then "g pro Stück") |
| weight per piece in the Vorrat, 45                   | "45 g pro Stück", the unit directly behind the number                  |
| a number too long for the field, "123456789,5"       | the "g" stays whole at the right edge; the number scrolls left of it; no digit lies under the "g" |
| "1250" at text size 2.0, 360 × 640                   | "1250 g" on one line, the field grows in height, nothing cut           |
Must not: the unit at the right end of the field far from a short number;
the unit higher or lower than the number; the unit hidden while the field
is empty or has no focus, except behind a hint that is a whole phrase (the
weight per piece: only the hint while empty); a unit behind such a phrase,
as "Gewicht, falls du es weißt g pro Stück"; a space before the unit in an
empty field without a hint; the unit on a line of its own; the unit
jumping up or down when the first digit is typed or the last one deleted;
"250g" without the space.
And (2026-12-28, session proposal, user may object): a short hint such as
"–" keeps the unit behind it ("– g"); a hint that is a whole phrase shows
alone, and the unit comes behind the number as soon as one is typed.
Phone only: no.

## Von der Session entschieden

Small values the session settled so work can go on. The user may overrule
each.

- S1 List names 600: mock B shows names at 500–600; the main line takes the
  upper value so it stands apart from the 500 second line.
- S2 Grid 2/4/8/12/16/20/24/32: the plan's grid; 2 stays because it exists
  today as hair gap.
- S3 Two tints, 8 % and 16 %: the report's range clusters there; fewer tokens.
- S4 AppCard padding 16: today's `AppInsets.card` is 16.
- S5 No heading over the old recipes: user rule (c); a count is ruled out by
  decision 2.
- S6 Onboarding left out: it gets a redesign "von vorne"; moving old code
  that will be replaced is wasted work. Its baseline entries stay until then.
- S8 "Off" icons stay rounded: the guard already allows only `_rounded`;
  colour carries the state.
- S9 The budget card keeps its smooth growth on opening: it does not jump,
  so nothing to fix.
- S10 Empty diary tiles keep their muted dash: the tiles were reworked in
  #930 and can be hidden since #1011; a dash is already calm.
- S11 Pills only for toggles and filter chips (budget view switch, day type,
  chips); a counter on an entry or group shows as plain text, not in a pill
  (user rule c; report `diary_meal_entry_tile.dart:184-195`,
  `receipt_group_tile.dart:113-123`).
  Exception, changed 2026-12-09: a diary meal row that stands for several
  entries (the same food eaten more than once in one meal, or a several-food
  entry) shows its count as a badge on its image and no count text such as
  "2 Einträge" (user, 2026-12-06, #1015: "lass und doch g2 nehmen für
  gleiche artikel"; `lib/features/diary/CRITERIA.md` L5, L10). The plain-text
  rule still holds for every other counter, e.g. the receipt group.
- S12 Light plan colour `#0E9F7B`: the user gave only the dark value; the
  light one keeps its hue with enough contrast on the light paper.
- S7 Macro line format: "F 0" stays so the line keeps its shape; decimals
  as the numbers show today.
  Exception, changed 2026-12-09: the macro line of a diary entry row shows
  whole grams without "g" (user, 2026-12-06, #1015: "ohne koma zahlen";
  `lib/features/diary/CRITERIA.md` L1).

## Offene Fragen

None.

## Reihenfolge der Nährwerte (#1043)

### B9 – MacroGrams: fat, carbs, protein
Source: User 2026-12-23, "Fett, Kohlenhydrate und Eiweiß sollen appweit in der
reihenfolge stehen."
`MacroGrams` (recipe page head, Kochmodus ready card, receipt suggestion)
names fat first, then carbs, then protein, in its three columns, in its one
line and for a screen reader.
| Input (German)              | One line            | Screen reader reads                                 |
| --------------------------- | ------------------- | --------------------------------------------------- |
| protein 14, carbs 51, fat 13 | F 13 · KH 51 · E 14 | "Fett 13 Gramm, Kohlenhydrate 51 Gramm, Eiweiß 14 Gramm" |

## Schalter (#1021)

### B10 – A switch that is on shows a check in its knob
Source: board 7, variant A, user 2026-12-30 ("7a", #1021).
| Switch | Knob          |
| ------ | ------------- |
| on     | a check mark  |
| off    | empty         |
This holds for every switch of the app, in light, dark and own colours. The
colours stay as they are (ink, not the accent).
