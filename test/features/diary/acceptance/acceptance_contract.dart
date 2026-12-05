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
  /// The week card between the budget card and the steps card (K14). Holding
  /// it opens [menu] (K1).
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

  /// The menu sheet that holding the card opens (K1).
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

  /// The last row of the card: "Nach Plan" at its left end, "Details" at its
  /// right end (B1, B12). It is the lowest thing in the card.
  static const lastRow = ValueKey<String>('diary-budget-last-row');

  /// The arrow of "Details ⌄" (B1, B9, B10): always the same down-pointing
  /// icon, turned by half a turn while the details are open. The tests read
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
