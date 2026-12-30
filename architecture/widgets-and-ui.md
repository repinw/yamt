# Files, Widgets, UI, and Localization

Read this when you build or change a page or a widget, a file grows, or you
touch colors, text styles, spacing, accessibility, or strings. Index:
[architecture.md](../architecture.md).

## Files and Widgets

- A Dart file in `lib/` MUST NOT exceed 300 lines. Split by responsibility
  before you reach the limit. *Enforced by:
  `test/architecture/file_size_test.dart`.*
- A file has one main public class: a page, widget, controller, repository, or
  service. Small types that belong to it may share the file: its state class,
  enums, result types, and the subclasses of a sealed class.
- Prefer methods under 40 lines.
- Extract a sub-tree into a `StatelessWidget` when it is a visual component,
  has its own state dependencies, or makes the parent hard to read. Prefer a
  widget class over a `_buildX()` method.
- Use `const` constructors and `const` widget instances. *Enforced by:
  `prefer_const_constructors`.*
- Build lists of unknown or long length with `ListView.builder` or slivers.
  Give stateful or reorderable list items a `ValueKey` with a stable ID.
- Sort, filter, and group data in a controller or provider, never in `build`.
- Use `MediaQuery.sizeOf(context)` and the other `*Of` methods, never
  `MediaQuery.of(context).size`.
- After an `await` in a widget or flow, check `context.mounted` before you use
  `context`. *Enforced by: `use_build_context_synchronously`.*
- Before you create a widget or helper, search `lib/core/widgets/`,
  `lib/core/utils/`, and the feature. jscpd (`.jscpd.json`) reports duplicated
  blocks of 8 or more lines.

## UI: Theme, Text, Accessibility

- Colors come from `Theme.of(context).colorScheme`. Semantic colors outside
  `ColorScheme` come from a `ThemeExtension` in `lib/core/theme/`.
  NEVER use `Colors.*` or `Color(0x...)` in a feature. `Colors.transparent` is
  allowed. *Enforced by: architecture test.*
- Text styles come from `Theme.of(context).textTheme`, adjusted with
  `copyWith`. NEVER create `TextStyle(...)`. *Enforced by: architecture test
  (in features).*
- Spacing, insets, radii, durations, opacities, font sizes, and sizes use the
  tokens in `lib/core/constants/` (for example `app_layout_constants.dart`).
  Add a token instead of a magic number.
- Every screen MUST work in light mode, dark mode, and with large text scaling.
  NEVER give a text container a fixed height.
- Tap targets are at least 48 by 48 logical pixels. An icon-only button MUST
  have a `tooltip` or a `Semantics` label.
- A page in a home tab clears the floating home bar through
  `MediaQuery.paddingOf(context).bottom` or `homeShellPageBottomPadding`. The
  home shell fills that padding with the bar's measured height and its fade
  strip. NEVER compute
  the bar height from `AppGraphit.navBarHeight`, `navBarBottomMargin`, `navBarGestureMargin`, or
  `navBarFade` outside the bar and the shell. *Enforced by:
  `test/architecture/home_bar_height_test.dart`.*

## Look

One look for the whole app. These rules keep the generic tells out of new
code; old code is counted in `test/architecture/look_baseline.dart` and only
goes down. They apply to `lib/core/widgets/` and to every feature folder except
`domain/`, `data/`, `application/`, and `provider/`; the emoji rule applies to
all of `lib/`, ARB files included. Each match counts, so a second hit on a
counted line fails too.

- NEVER call `toUpperCase()` in UI code. Labels use sentence case. An initial
  or a code (a hex color) comes from a helper in `lib/core/`.
- NEVER use `FontWeight.w900`. Weights come from the theme.
- Icons are `Icons.*_rounded` only, no `CupertinoIcons`. NEVER use
  `Icons.auto_awesome`: show what happens (a photo, a search, a recipe)
  instead of a sparkle.
- NEVER use emoji. Use an icon or words. The text symbols ©, ® and ™ are
  allowed.
- NEVER use `BoxShadow`, a gradient (`*Gradient(`, `Gradient.linear`),
  `ShaderMask`, or `MaskFilter.blur`. Depth comes from the surface color and
  a hairline.
  Fixed exceptions: `glowGradientExceptions` in
  `test/architecture/look_rules.dart` names the files that keep a gradient or
  glow on purpose (colour wheel and sliders, scanner beam, holo gold budget
  card, steps fire, the fade above a bar, the shadow of the menu's frame and
  the snack bar, recipe hero scrim, and the shadow under
  the floating diary tile menu in
  `lib/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_menu_shadow.dart`),
  each with its reason. Only `look-glow-gradient` skips them. Add a file there only with the user's yes.
- Wrap a bar or button that is fixed at the bottom of a page in
  `AppSnackBarFloor`, so a snack bar grows out of it; a bar that is a
  surface with round corners passes its colour as `surface`. A bottom sheet needs
  none. *Enforced by: `test/architecture/snack_bar_floor_test.dart` for every
  `bottomNavigationBar`.*
- Something that comes, goes, or moves to a new place takes
  `AppDurations.move` and `AppCurves.move` (user, 2026-12-29: animations are
  equally smooth across the app). The snack bar and the entry details page do;
  older places follow in #1021.
- No `Hero`: a picture stays in its place while a page opens or closes (user,
  2026-12-29). The page of a food or meal opens with `FadePageRoute`.
- NEVER add a `TextOverflow.ellipsis`. Names show in full and wrap; a number
  with its unit or a date stays whole (user, 2026-12-17, "A: ganz zeigen").
  The counts in the baseline only go down. A count goes up only with the
  user's yes, noted beside it, such as the Vorlage name on a Vorlage card in the
  Kochbuch row (3 lines, criterion B30, user 2026-12-19), and the names on the tiles and
  rows of the shopping list, which break at syllables over at most two
  lines and cut the rest with "…" (user 2026-12-20, "schneide lange namen
  ab", K104).
- `EdgeInsets` and `Radius` take tokens from `lib/core/constants/`, never a
  number literal other than 0. A factor next to `*` or `/` is allowed
  (`height / 2` for a pill).

Building blocks for the look (spec: `lib/core/theme/CRITERIA.md`):

- Cards are `AppCard` (radius 16, hairline, no shadow, padding 16). Section
  headings are `AppSectionHeader` (sentence case, no count). A missing
  picture is `AppImagePlaceholder` (calm surface, muted initial). The picture
  of an item (photo, else drawn icon, else initial) is `AppItemPicture`. It only
  draws and never asks the server. A page takes the icon name from its
  feature's one function (`shoppingItemIcon`, `inventoryItemIcon`, or
  `RecipeLinePicture` for recipe lines) and watches the feature's icon
  controller (`ShoppingItemIconsController`, `InventoryItemIconsController`,
  `recipeLineIconsProvider`); without that watch nothing is asked. kcal of a
  food, meal or day shows through `AppMacroLine` with F, K and E in the macro
  colours on the numbers; `AppMacroLine` takes `kcal` null and then shows only
  F, K and E. One exception: the diary's budget card and its preview in the
  colour settings list protein, carbs, fat (diary K74, settings V1). A
  food or meal with a picture shows its kcal in a bar under the picture
  (`AppKcalPicture`), and the line beside it only F, K and E: the kcal of the
  row's amount, or on grey the kcal per 100 g, 100 ml, portion or piece where
  foods are compared. The screen reader says what they hold for (`reference`);
  the bar shows it only by its colour. Missing kcal show no bar,
  never 0. Its `fillsFrame` constructor fills the full height of a card. In a
  `ListTile` the picture goes into `AppPictureTitle`, because `leading` limits
  its height.
- A list of ingredients is `AppIngredientRows`
  (`lib/core/widgets/ingredients/`) on every page. A page gives it
  `AppIngredient`s and builds no row of its own. The arrow is set only where a
  tap on the row opens something.
- A field sets no fill, border, radius or font size of its own. It takes its
  shape from the theme (`lib/core/theme/app_input_theme.dart`, spec F1 to F11
  in `lib/core/theme/CRITERIA.md`). A unit shows through
  `lib/core/widgets/app_unit_field.dart`, directly behind the number. A search
  field is `TextVoiceSearchBar`.
- Words take their weight from the theme; NEVER set a local `FontWeight` for
  them. Numbers use `graphitNumberOn(base)`, `graphitRegularNumberOn(base)` or
  `graphitStrongNumberStyle` (tabular figures). Headings use
  `graphitHeadingStyle`.
- Tinted surfaces use `AppOpacities.weakTint` or `strongTint`, never their own
  alpha. Spacing and radius sit on the 4 grid (`AppSpacing`, `AppRadius`).
- Pills only for toggles and filter chips; a counter is plain text.
  Exception (user, 2026-12-06, #1015): the count of a diary meal row that
  stands for several entries is a badge on its image (`lib/core/theme/CRITERIA.md`
  S11). The same row shows whole grams in its macro line, without "g" (S7
  exception).

*Enforced by: architecture test (`look-*` rules).*

## Localization

- NEVER write a user-facing string literal in a widget. This includes labels,
  errors, hints, tooltips, and semantics labels.
- Access strings with `AppLocalizations.of(context)!`.
- Add every key to `app_en.arb` and `app_de.arb` in the same change.
- Use ARB placeholders and plurals. NEVER concatenate messages.

## Enforced By

- Architecture test (`test/architecture/architecture_test.dart`): rule
  `theme-values` and the `look-*` rules of `test/architecture/look_rules.dart`.
- `test/architecture/file_size_test.dart`.
- `test/architecture/home_bar_height_test.dart`.
- Lints: `max_file_lines` (`tools/architecture_lints`),
  `prefer_const_constructors`, `use_build_context_synchronously`.
- By hand: jscpd (`.jscpd.json`), gate 6 of the
  [Pre-Push Review](pre-push-review.md). No test or CI job runs it.
