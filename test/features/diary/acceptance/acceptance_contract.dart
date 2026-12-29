// The seams that the acceptance tests of #911 need and that the app does not
// have yet. The builder gives these exact keys to the widgets named here.
// Nothing in this file is an expectation; the expected texts and numbers are
// in the test files and come from lib/features/diary/CRITERIA.md.
//
// Colours: "red" in the criteria is `Theme.of(context).colorScheme.error`,
// the colour the budget card already uses for the part over the budget. A
// keyed part below is a `Container`, `DecoratedBox` or `ColoredBox` whose
// colour (or `BoxDecoration.color`) the tests read; a dashed or hatched part
// is recognised by its key only.
import 'package:flutter/widgets.dart';
import 'package:yamt/features/diary/domain/diary_day_type.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart'
    show DiaryBudgetMacroKind;

/// The three modes of K2, with the German label the criteria give.
enum WeekBalanceMode {
  /// "Aus".
  off('Aus'),

  /// "Anzeigen".
  show('Anzeigen'),

  /// "Mit Übertrag".
  carryover('Mit Übertrag');

  new(this.label);

  /// German option text from K2.
  final String label;
}

/// Keys of the week card (#911), its menu, and the mode choice in the
/// settings.
abstract final class WeekCardKeys {
  /// The week card, a tile of the dashboard that stands between the budget
  /// card and the steps card in the default layout (K14, D2). Holding it
  /// starts edit mode with the week tile selected and its tile menu open
  /// (K1, D4); [menu] opens from that menu's "Einstellungen" (K1, D27). It
  /// is absent while the week tile shows nothing: in mode "Aus", and in edit
  /// mode when it only shows its name (D27).
  static const card = ValueKey<String>('diary-week-card');

  /// The field of the run's day at [index] (0 = the run's first day).
  static ValueKey<String> day(int index) =>
      ValueKey<String>('diary-week-card-day-$index');

  /// The name under the field at [index] ("Mo", "Heute", …), K15.
  static ValueKey<String> dayName(int index) =>
      ValueKey<String>('diary-week-card-day-name-$index');

  /// The number (or "Pause", "leer") under the field at [index], only while
  /// "Details" is open (K19, K20). Absent when nothing is shown.
  static ValueKey<String> dayNumber(int index) =>
      ValueKey<String>('diary-week-card-day-number-$index');

  /// The frame around the shown day's field (K15, K28); exactly one field
  /// has it as a descendant.
  static const frame = ValueKey<String>('diary-week-card-frame');

  /// The eaten part of a finished day's field, up to that day's budget
  /// (K16). Inside [day].
  static const eatenPart = ValueKey<String>('diary-week-card-eaten');

  /// The part of a finished day's field above that day's budget (K16, K22,
  /// K23). Inside [day]; absent when the day is not over its budget.
  static const overPart = ValueKey<String>('diary-week-card-over');

  /// The fill of a day that was under its budget, shown in the colour of
  /// the weight goal (K22: never red; K23 "Zunehmen": red). Inside [day];
  /// it is the [eatenPart] of that day.
  static const ValueKey<String> underPart = eatenPart;

  /// The empty dashed outline of a coming day (K17). Inside [day].
  static const comingOutline = ValueKey<String>('diary-week-card-coming');

  /// The hatched field of a pause day (K18). Inside [day].
  static const pauseHatch = ValueKey<String>('diary-week-card-pause');

  /// The empty track of an empty day (K25). Inside [day].
  static const emptyTrack = ValueKey<String>('diary-week-card-empty');

  /// The dark piece at the front of a day with less budget (K21). Inside
  /// [day].
  static const debtPiece = ValueKey<String>('diary-week-card-debt');

  /// The dashed extra piece at the end of a day with more budget (K21).
  /// Inside [day].
  static const extraPiece = ValueKey<String>('diary-week-card-extra');

  /// The menu sheet, headed "Wochenzielbalance", that the tile menu's
  /// "Einstellungen" opens (K1, D27); the settings row opens it too (K4).
  static const menu = ValueKey<String>('diary-week-card-menu');

  /// The option of [mode], in the card's menu and in the settings (K2, K4).
  /// Tapping it picks the mode; its `Semantics`/`selected` state or a
  /// checked radio marks the picked one (see [modeSelected]).
  static ValueKey<String> modeOption(WeekBalanceMode mode) =>
      ValueKey<String>('week-balance-mode-${mode.name}');

  /// The mark of the selected option, a descendant of exactly one
  /// [modeOption] (K2, K4).
  static const modeSelected = ValueKey<String>('week-balance-mode-selected');

  /// The settings row "Wochenzielbalance", next to "Schritte im Tagebuch",
  /// with the chosen mode as its subtitle (K4). Tapping it opens [menu].
  static const settingsTile = ValueKey<String>('settings-week-balance-tile');
}

/// Keys of the budget card that the acceptance tests of #1006 (B1 ff.) need
/// and that the card does not have yet. The builder gives these exact keys.
/// The keys that `DiaryBudgetCardKeys` has (`detailsChip`, `afterPlanChip`,
/// `kcalValue`, `kcalUnit`, `kcalTotal`, `macroTotal`, `ledger`,
/// `weekStrip`, `viewSegment`, `dayTypeButton`) stay as they are; the keyed
/// "Details" and "Nach Plan" are now the plain text buttons of the last row.
abstract final class BudgetCardKeys {
  /// The left column of the card: big number, its text and the kcal bar.
  static const kcalColumn = ValueKey<String>('diary-budget-kcal-column');

  /// The kcal bar: its track, as thick as the bar (B2, B5). Its lower edge
  /// is the bar's lower edge.
  static const kcalBar = ValueKey<String>('diary-budget-kcal-bar');

  /// The eaten part of [kcalBar]; its width grows with the eaten kcal (B9).
  static const kcalBarEaten = ValueKey<String>('diary-budget-kcal-bar-eaten');

  /// The part of [kcalBar] over the budget (B7). A box with a fill colour,
  /// inside [kcalBar]; absent, or zero wide, when nothing is over.
  static const kcalBarOver = ValueKey<String>('diary-budget-kcal-bar-over');

  /// The bar of [kind]: its track, as thick as the bar (B2, B5).
  static ValueKey<String> macroBar(DiaryBudgetMacroKind kind) =>
      ValueKey<String>('diary-budget-macro-bar-${kind.name}');

  /// The part of [macroBar] over the macro's target (B7). A box with a fill
  /// colour, inside the bar; absent, or zero wide, when nothing is over.
  static ValueKey<String> macroBarOver(DiaryBudgetMacroKind kind) =>
      ValueKey<String>('diary-budget-macro-bar-over-${kind.name}');

  /// The eaten part of the macro bar [kind]; its width grows with the eaten
  /// grams (B9).
  static ValueKey<String> macroBarEaten(DiaryBudgetMacroKind kind) =>
      ValueKey<String>('diary-budget-macro-bar-eaten-${kind.name}');

  /// The arrow of the details button (B1, B9, B10): always the same
  /// down-pointing icon, turned by half a turn while the details are open.
  /// The tests read
  /// the turn from its render transform, so swapping the icon would not do.
  static const detailsArrow = ValueKey<String>('diary-budget-details-arrow');

  /// The word on the day-type button of [type] ("Training", "Pause"), which
  /// springs open when the button is pressed (B9, B10). The keyed widget is
  /// the one whose own width opens (for example a clip with a width factor),
  /// not a fixed-size text inside an animated parent: the tests read the
  /// width of the keyed widget on the screen. Absent while the word is not
  /// shown.
  static ValueKey<String> dayTypeWord(DiaryDayType type) =>
      ValueKey<String>('diary-budget-day-type-word-${type.name}');
}

/// The actions of the tile menu in edit mode (D10), by the German word that
/// stands under their icon.
enum TileMenuAction {
  /// "Ansicht".
  view('Ansicht'),

  /// "Einstellungen".
  settings('Einstellungen'),

  /// "Stapel erstellen".
  createStack('Stapel erstellen'),

  /// "Zum Stapel".
  addToStack('Zum Stapel'),

  /// "Ausblenden".
  hide('Ausblenden');

  new(this.label);

  /// The word under the icon.
  final String label;
}

/// Keys of the edit mode of the diary dashboard (#1061, D1 ff.) that the
/// acceptance tests need. `DiaryDashboardKeys` (done, reset, tile, resize,
/// ...) keeps the keys it has; the builder gives these exact keys to the
/// widgets named here. The slot of a tile carries `DiaryDashboardKeys.tile`
/// with the tile's id; the slot of a stack carries the key of its bottom
/// tile (D21).
abstract final class TileEditKeys {
  /// The menu card of the selected tile (D10): title and actions. One at
  /// most on the page. The tile's name is a `Text` inside it; each action is
  /// found by its word ([TileMenuAction.label]), as a `Text` inside it.
  static const menu = ValueKey<String>('diary-tile-menu');

  /// The small arrow of the menu that points at its tile (D11). Inside
  /// [menu].
  static const menuArrow = ValueKey<String>('diary-tile-menu-arrow');

  /// The "x" at the end of the menu's title row (D10, D12): a tappable
  /// widget inside [menu] (the key sits on the widget that takes the tap, or
  /// on a widget that contains it and whose centre takes the tap). Its label
  /// for screen readers is "Schließen". Not one of the actions of
  /// [TileMenuAction]. A tap on it closes the menu; the tile stays selected.
  static const menuClose = ValueKey<String>('diary-tile-menu-close');

  /// The dim layer (D11): a box that lies over the whole slot of a tile, and
  /// over the "+" tile ([plusTile]), while a tile menu is open; absent on
  /// every other tile, on the selected tile (so also inside its frame) and
  /// everywhere else, also when the menu is closed. Inside the slot it dims
  /// (`DiaryDashboardKeys.tile`) or inside [plusTile]. It covers the slot's
  /// rectangle (the tests read its rectangle), is slightly translucent, and
  /// lets taps through to the tile (a tap on a dimmed tile works as in D12).
  /// Since 2026-12-16 the dimming is clearly visible: the tests compare the
  /// drawn tile with and without the menu; its mean luminance must fall to
  /// 65 % or less (more than 35 % darker). Dark page colours work too, as
  /// long as the tile ends up that much darker than without the menu.
  /// Not inside [menu], [editBar], the page header or the selected slot.
  static const dim = ValueKey<String>('diary-tile-dim');

  /// The switch "Hintergrund" in the settings sheet of a tile (D27, D31):
  /// the key sits on the `Switch` widget itself (its `value` is what the
  /// tests read), and the word "Hintergrund" is a `Text` in the same row.
  /// One at most per sheet; every sheet that "Einstellungen" opens has it,
  /// below the tile's own settings. Tapping it switches at once and the
  /// sheet stays open.
  static const backgroundSwitch = ValueKey<String>(
    'diary-tile-background-switch',
  );

  /// The background of a tile (D31): the box that carries the tile's card
  /// colour and its border. Inside the slot of the tile (inside a stack's
  /// slot: of the front tile). Present exactly while the tile is drawn with
  /// its background; absent while its switch is off, and always absent on
  /// "Essensliste". The tile's content is not inside it as a requirement,
  /// but must stay where it is when this key goes (same size, same place).
  static const background = ValueKey<String>('diary-tile-background');

  /// The thin outline every tile has in edit mode (D10). Inside every tile
  /// slot, shown only in edit mode.
  static const outline = ValueKey<String>('diary-tile-outline');

  /// The frame of the selected tile, a little outside its edge (D10). One
  /// at most on the page; inside the slot of the selected tile or stack.
  static const frame = ValueKey<String>('diary-tile-frame');

  /// The thick corner [index] of [frame] (0 top left, 1 top right, 2 bottom
  /// left, 3 bottom right), only on a tile that offers more than one size
  /// (D10, D16). Inside [frame].
  static ValueKey<String> frameCorner(int index) =>
      ValueKey<String>('diary-tile-frame-corner-$index');

  /// The "+" tile after the last tile in edit mode (D17). Not shown outside
  /// edit mode.
  static const plusTile = ValueKey<String>('diary-tile-plus');

  /// The big "Kachel hinzufügen" symbol in the middle of an empty dashboard
  /// outside edit mode (D18).
  static const emptyAdd = ValueKey<String>('diary-dashboard-empty-add');

  /// The row of dots at the bottom of a stack (D21). Inside the stack's slot.
  static const stackDots = ValueKey<String>('diary-stack-dots');

  /// The dot [index] of a stack (D21). Inside [stackDots].
  static ValueKey<String> stackDot(int index) =>
      ValueKey<String>('diary-stack-dot-$index');

  /// The mark of the dot of the front tile, a descendant of exactly one
  /// [stackDot] (D21).
  static const stackDotMarked = ValueKey<String>('diary-stack-dot-marked');

  /// The edit bar with "Zurücksetzen" and "Fertig" (D6).
  static const editBar = ValueKey<String>('diary-edit-bar');

  /// The sheet of D20 (title "Stapel erstellen" or "Zum Stapel") and the
  /// sheet of D17 ("Kachel hinzufügen"); the tiles are listed as `Text`
  /// with their names.
  static const stackSheet = ValueKey<String>('diary-stack-sheet');

  /// The sheet "Kachel hinzufügen" (D17).
  static const addSheet = ValueKey<String>('diary-add-sheet');

  /// The view and size choice that "Ansicht" opens (D10, D22), over a
  /// darkened page.
  static const viewSheet = ValueKey<String>('diary-tile-view-sheet');

  /// The mark of the picked view in [viewSheet], a descendant of exactly one
  /// `DiaryDashboardKeys.mode(<view id>)` (D22).
  static const viewSelected = ValueKey<String>('diary-tile-view-selected');
}

/// The views of the tile "Essensliste" (#1015 step 2, M2). [id] is the
/// display-mode id stored in the layout (`DiaryTilePlacement.mode`); [label]
/// is the German name in the view choice. The ids "bars" and "list" are the
/// ones `DiaryTileModes.bars` and `DiaryTileModes.list` already have. The old
/// single view of the tile was saved as "card" (`DiaryTileModes.card`).
enum FoodListView {
  /// "Balken", the view of a new install (M3).
  bars('bars', 'Balken'),

  /// "Liste", the list as it was before this step (R5 ff., L1 ff.).
  list('list', 'Liste'),

  /// "Mit Bildern", greyed out in this step.
  pictures('pictures', 'Mit Bildern'),

  /// "Tabelle", greyed out in this step.
  table('table', 'Tabelle');

  new(this.id, this.label);

  /// The mode id in the saved layout.
  final String id;

  /// The name in the view choice.
  final String label;
}

/// Keys of the view "Balken" of "Essensliste" (M6 ff.), by meal time. `meal`
/// is `MealType.name` ("breakfast", "lunch", "dinner", "snack"). The builder
/// gives these exact keys to the widgets named here.
abstract final class MealBarKeys {
  /// One whole meal block: heading, bar, image row and, while open, its
  /// entries. Present for every meal time, also an empty one (M54).
  static ValueKey<String> block(String meal) =>
      ValueKey<String>('diary-meal-block-$meal');

  /// The heading line: name, arrow, macro line. One tap area (M14).
  static ValueKey<String> heading(String meal) =>
      ValueKey<String>('diary-meal-heading-$meal');

  /// The small arrow pointing right after the name (M7). Inside [heading].
  static ValueKey<String> headingArrow(String meal) =>
      ValueKey<String>('diary-meal-heading-arrow-$meal');

  /// The macro line of the heading: letters E, K, F with whole numbers
  /// (M7, M8). Inside [heading].
  static ValueKey<String> macroLine(String meal) =>
      ValueKey<String>('diary-meal-macro-line-$meal');

  /// The track of the bar, as wide as the bar (M7, M10). Its right end is the
  /// right end the macro line has to meet (M7). One tap area (M14).
  static ValueKey<String> bar(String meal) =>
      ValueKey<String>('diary-meal-bar-$meal');

  /// The eaten part of the bar, up to the target. Inside [bar]; absent or
  /// zero wide with nothing eaten. Its width is the eaten kcal on the bar's
  /// scale (M10, M11).
  static ValueKey<String> barEaten(String meal) =>
      ValueKey<String>('diary-meal-bar-eaten-$meal');

  /// The planned part of the bar, in the plan colour. Inside [bar]; absent
  /// when the bar shows no planned part (M10).
  static ValueKey<String> barPlanned(String meal) =>
      ValueKey<String>('diary-meal-bar-planned-$meal');

  /// The part of the bar above the target ("drüber"), in the orange warning
  /// colour. Inside [bar]; absent when the meal time is not over (M10).
  static ValueKey<String> barOver(String meal) =>
      ValueKey<String>('diary-meal-bar-over-$meal');

  /// The text "eaten / target" in the bar, for example "300 / 730" (M10,
  /// M11). Inside [bar]. One `Text`.
  static ValueKey<String> barNumber(String meal) =>
      ValueKey<String>('diary-meal-bar-number-$meal');

  /// The label "+N" inside the planned part (M10). Inside [barPlanned]; absent
  /// when it is left out. One `Text`.
  static ValueKey<String> barPlannedLabel(String meal) =>
      ValueKey<String>('diary-meal-bar-planned-label-$meal');

  /// The label "+N" inside the part above the target (M71). Absent when it is
  /// left out.
  static ValueKey<String> barOverLabel(String meal) =>
      ValueKey<String>('diary-meal-bar-over-label-$meal');

  /// The image row with the down arrow at its right end (M7, M12, M14). One
  /// tap area. Absent for a meal time without any row (M54) and while the
  /// meal time is open (M56).
  static ValueKey<String> imageRow(String meal) =>
      ValueKey<String>('diary-meal-image-row-$meal');

  /// The image box of the row of entry or plan [entryId] in an image row
  /// (M12, M13). A merged row or a several-food entry is one image, keyed
  /// with the id of its first entry, as `DiaryMealsSectionKeys.entryTile`.
  /// The box exists whether or not the food has a picture.
  static ValueKey<String> image(String entryId) =>
      ValueKey<String>('diary-meal-image-$entryId');

  /// The dashed frame in the plan colour around the image of the plan
  /// [entryId] (M13). Inside [image]; absent for an eaten entry.
  static ValueKey<String> imageFrame(String entryId) =>
      ValueKey<String>('diary-meal-image-frame-$entryId');

  /// The picture of the food of [entryId] inside its [image] (M48): a sized
  /// box that holds the picture (or its loading or error stand-in); present
  /// only for an entry with a picture. Inside [imageFrame] for a plan.
  static ValueKey<String> imagePicture(String entryId) =>
      ValueKey<String>('diary-meal-image-picture-$entryId');

  /// The first letter of the food name inside the image of a plan without a
  /// picture (M48), in the plan colour. One `Text` inside [imageFrame];
  /// absent when the plan has a picture.
  static ValueKey<String> imageLetter(String entryId) =>
      ValueKey<String>('diary-meal-image-letter-$entryId');

  /// The text of the meal name in the heading (M51). One `Text` inside
  /// [heading], not the macro line.
  static ValueKey<String> headingName(String meal) =>
      ValueKey<String>('diary-meal-heading-name-$meal');

  /// The text "+N" after the images (M12). Inside [imageRow]; absent without
  /// hidden rows. One `Text`.
  static ValueKey<String> imageMore(String meal) =>
      ValueKey<String>('diary-meal-image-more-$meal');

  /// The down arrow at the right end of the image row (M7, M14). It stands
  /// only while the meal time is closed: opened, the image row is gone and
  /// [upArrow] stands in the first line of the rows (M56). The tests read
  /// the direction from the render transform of the keyed widget (as for
  /// `BudgetCardKeys.detailsArrow`).
  static ValueKey<String> rowArrow(String meal) =>
      ValueKey<String>('diary-meal-row-arrow-$meal');

  /// The one card that holds all meal times of the view "Balken" (M53): a
  /// box with the card colour, the corner radius and the side padding of the
  /// budget card. Every [block] stands inside it; the hint about open plans
  /// (M27) does not.
  static const card = ValueKey<String>('diary-meal-card');

  /// The thin line below the block of [meal], between it and the next shown
  /// meal time (M53). Absent below the last meal time; there is none above
  /// the first.
  static ValueKey<String> divider(String meal) =>
      ValueKey<String>('diary-meal-divider-$meal');

  /// The one line of a meal time with nothing eaten and nothing planned
  /// (M54): the whole tap area, at least 48 dp high, inside [block]. It
  /// holds [headingName], [headingArrow] and, at its right end,
  /// [barNumber] ("0 / 677", or "0" without a target). Absent for a meal
  /// time with any entry. For an empty meal time none of [bar], [imageRow]
  /// and [rowArrow] stands.
  static ValueKey<String> emptyLine(String meal) =>
      ValueKey<String>('diary-meal-empty-line-$meal');

  /// The first line "Gegessen" of an opened meal time (M56): the word and
  /// [upArrow] at its right end; a tap on it closes the meal time. Present
  /// only while open and with eaten entries.
  static ValueKey<String> openedEaten(String meal) =>
      ValueKey<String>('diary-meal-opened-eaten-$meal');

  /// The line "Geplant" of an opened meal time (M56): the word and, at its
  /// right end, the text button "Alle essen" (key `planAcceptAllButton`).
  /// With no eaten entries it is the first line and holds [upArrow] too; a
  /// tap on it outside "Alle essen" closes the meal time. Present only
  /// while open and with planned entries.
  static ValueKey<String> openedPlanned(String meal) =>
      ValueKey<String>('diary-meal-opened-planned-$meal');

  /// The up arrow at the right end of the first line of an opened meal time
  /// (M14, M56): inside [openedEaten], or inside [openedPlanned] when
  /// nothing was eaten. Absent while the meal time is closed.
  static ValueKey<String> upArrow(String meal) =>
      ValueKey<String>('diary-meal-up-arrow-$meal');
}

/// Keys of the meal page (M20 ff.).
abstract final class MealPageKeys {
  /// The page; the root of everything on it.
  static const page = ValueKey<String>('diary-meal-page');

  /// The title "Mittagessen" (a widget around the text; the text is its
  /// descendant).
  static const title = ValueKey<String>('diary-meal-page-title');

  /// One of the three macro tiles (M20, M23): protein, carbs, fat. The
  /// number is a `Text` inside, the letter E / K / F too.
  static ValueKey<String> macroTile(DiaryBudgetMacroKind kind) =>
      ValueKey<String>('diary-meal-page-macro-${kind.name}');

  /// The heading "Gegessen" over the eaten entries (M20); absent without
  /// eaten entries.
  static const eatenHeading = ValueKey<String>('diary-meal-page-eaten');

  /// The heading "Geplant" over the planned entries (M20); absent without
  /// planned entries.
  static const plannedHeading = ValueKey<String>('diary-meal-page-planned');

  /// The side "Gegessen" of the switch (M22). Tapping it picks it.
  static const switchEaten = ValueKey<String>('diary-meal-page-switch-eaten');

  /// The side "Mit Geplantem" of the switch (M22). Tapping it picks it.
  static const switchWithPlanned = ValueKey<String>(
    'diary-meal-page-switch-planned',
  );

  /// The mark of the picked side, a descendant of exactly one of the two
  /// sides (M22).
  static const switchSelected = ValueKey<String>(
    'diary-meal-page-switch-selected',
  );

  /// The loading state of the page (M30), shown while the day's entries
  /// load; none of the macro tiles, headings or the table stands then.
  static const loading = ValueKey<String>('diary-meal-page-loading');

  /// The fixed button "Hinzufügen" at the bottom (M24).
  static const addButton = ValueKey<String>('diary-meal-page-add');

  /// The plus icon (`Icons.add_rounded`, as the look rules allow) before the
  /// word "Hinzufügen" (M45). Inside [addButton].
  static const addIcon = ValueKey<String>('diary-meal-page-add-icon');

  /// The kcal line above the macro tiles (M41): number, target and
  /// "+N geplant" in one row. Above the tiles, under the title.
  static const kcalLine = ValueKey<String>('diary-meal-page-kcal-line');

  /// The big number of the kcal line (M41): eaten kcal only, as a bare
  /// number ("300"). One `Text`, inside [kcalLine], left of [kcalTarget].
  static const kcalNumber = ValueKey<String>('diary-meal-page-kcal-number');

  /// The muted text after the big number (M41): "/ 730 kcal", or "kcal"
  /// without a target. One `Text`, inside [kcalLine].
  static const kcalTarget = ValueKey<String>('diary-meal-page-kcal-target');

  /// The text "+200 geplant" at the right end of [kcalLine] (M41). One
  /// `Text`; absent without open plans.
  static const kcalPlanned = ValueKey<String>('diary-meal-page-kcal-planned');

  /// The track of the thin bar under [kcalLine], as wide as the line (M41).
  static const kcalBar = ValueKey<String>('diary-meal-page-kcal-bar');

  /// The eaten part of [kcalBar]; absent, or zero wide, with no filled part.
  static const kcalBarEaten = ValueKey<String>('diary-meal-page-kcal-eaten');

  /// The planned part of [kcalBar]; absent when the bar shows none.
  static const kcalBarPlanned = ValueKey<String>(
    'diary-meal-page-kcal-planned-part',
  );

  /// The "drüber" part of [kcalBar]; absent when the meal time is not over.
  static const kcalBarOver = ValueKey<String>('diary-meal-page-kcal-over');

  /// The value on top of a macro tile (M42): "12 g" or "–". One `Text`
  /// inside the tile `macroTile(kind)`.
  static ValueKey<String> macroValue(DiaryBudgetMacroKind kind) =>
      ValueKey<String>('diary-meal-page-macro-value-${kind.name}');

  /// The word below the value of a macro tile (M42): "Eiweiß", "Kohlenh.",
  /// "Fett". One `Text` inside the tile `macroTile(kind)`.
  static ValueKey<String> macroWord(DiaryBudgetMacroKind kind) =>
      ValueKey<String>('diary-meal-page-macro-word-${kind.name}');

  /// The one segmented control with the sides [switchEaten] and
  /// [switchWithPlanned] (M43): both sides are its descendants.
  static const switchControl = ValueKey<String>('diary-meal-page-switch');

  /// The text button "Alle essen" in the heading "Geplant" (M44). Inside
  /// [plannedHeading]'s row; absent with fewer than two plans that can be
  /// eaten.
  static const eatAll = ValueKey<String>('diary-meal-page-eat-all');

  /// The muted text "Noch nichts eingetragen" in place of the two headings
  /// (M46). One `Text`; absent when there is any entry or plan.
  static const emptyText = ValueKey<String>('diary-meal-page-empty');
}

/// Keys of the view choice of "Essensliste" (M1, M4, M5), the sheet with the
/// key `TileEditKeys.viewSheet`. Each view is a `DiaryDashboardKeys.mode(id)`
/// as for every tile (D22), with the ids of [FoodListView]; the greyed-out
/// views have their key too.
abstract final class FoodListViewKeys {
  /// The small preview of the food list in the view [id], inside the choice
  /// `DiaryDashboardKeys.mode(id)` (M1).
  static ValueKey<String> preview(String id) =>
      ValueKey<String>('diary-tile-view-preview-$id');

  /// The tile "Essensliste" as shown above the views in the sheet (M4, M5).
  static const shownTile = ValueKey<String>('diary-tile-view-shown-tile');

  /// The opaque background of [shownTile] (M4): a box with a fill colour
  /// (`Container`, `DecoratedBox` or `ColoredBox`) whose colour is fully
  /// opaque and whose rectangle covers the whole of [shownTile].
  static const shownBackground = ValueKey<String>(
    'diary-tile-view-shown-background',
  );
}
