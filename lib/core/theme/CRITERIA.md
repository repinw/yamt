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
