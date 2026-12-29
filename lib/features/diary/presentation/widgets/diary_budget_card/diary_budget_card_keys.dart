import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/diary/domain/diary_day_type.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart';

/// Keys of the diary budget card, for tests.
abstract final class DiaryBudgetCardKeys {
  /// The card.
  static const card = ValueKey<String>('diary-budget-card');

  /// The details button on the card's lower edge.
  static const detailsChip = ValueKey<String>('diary-budget-details-chip');

  /// The "Nach Plan" button above the big number.
  static const afterPlanChip = ValueKey<String>('diary-budget-after-plan-chip');

  /// The visible circle of the details button.
  static const detailsCircle = ValueKey<String>('diary-budget-details-circle');

  /// The word "jetzt" over the kcal bar.
  static const nowWord = ValueKey<String>('diary-budget-now-word');

  /// The word "Ziel" over the kcal bar.
  static const goalWord = ValueKey<String>('diary-budget-goal-word');

  /// The arrow of the details button.
  static const detailsArrow = ValueKey<String>('diary-budget-details-arrow');

  /// The left column: big number, its words and the kcal bar.
  static const kcalColumn = ValueKey<String>('diary-budget-kcal-column');

  /// The track of the kcal bar.
  static const kcalBar = ValueKey<String>('diary-budget-kcal-bar');

  /// The eaten part of the kcal bar.
  static const kcalBarEaten = ValueKey<String>('diary-budget-kcal-bar-eaten');

  /// The part of the kcal bar over the budget.
  static const kcalBarOver = ValueKey<String>('diary-budget-kcal-bar-over');

  /// The keys of the bar of the macro [kind].
  static ({Key bar, Key eaten, Key over}) macroBar(DiaryBudgetMacroKind kind) =>
      (
        bar: ValueKey<String>('diary-budget-macro-bar-${kind.name}'),
        eaten: ValueKey<String>('diary-budget-macro-bar-eaten-${kind.name}'),
        over: ValueKey<String>('diary-budget-macro-bar-over-${kind.name}'),
      );

  /// The word on the pressed day type button of [type].
  static ValueKey<String> dayTypeWord(DiaryDayType type) =>
      ValueKey<String>('diary-budget-day-type-word-${type.name}');

  /// The "Übrig" or, when [eaten], the "Gegessen" segment.
  static ValueKey<String> viewSegment({required bool eaten}) =>
      ValueKey<String>('diary-budget-view-${eaten ? 'eaten' : 'left'}');

  /// The training or pause button of [type].
  static ValueKey<String> dayTypeButton(DiaryDayType type) =>
      ValueKey<String>('diary-budget-day-type-${type.name}');

  /// The big kcal number, or the pause word.
  static const kcalValue = ValueKey<String>('diary-budget-kcal-value');

  /// The words under the big number.
  static const kcalUnit = ValueKey<String>('diary-budget-kcal-unit');

  /// Eaten of target kcal in the details.
  static const kcalTotal = ValueKey<String>('diary-budget-kcal-total');

  /// The grams left of [kind].
  static ValueKey<String> macroValue(DiaryBudgetMacroKind kind) =>
      ValueKey<String>('diary-budget-macro-${kind.name}');

  /// The eaten and target grams of [kind], with details.
  static ValueKey<String> macroTotal(DiaryBudgetMacroKind kind) =>
      ValueKey<String>('diary-budget-macro-total-${kind.name}');

  /// The ledger.
  static const ledger = ValueKey<String>('diary-budget-ledger');

  /// The total row of the ledger.
  static const ledgerTotal = ValueKey<String>('diary-budget-ledger-total');

  /// The link that opens the budget sheet.
  static const allDaysLink = ValueKey<String>('diary-budget-all-days');

  /// The week strip.
  static const weekStrip = ValueKey<String>('diary-budget-week-strip');

  /// The day of the week strip at [index], from the run start.
  static ValueKey<String> weekDay(int index) =>
      ValueKey<String>('diary-budget-week-day-$index');

  /// The button that closes the day before.
  static const closePreviousDay = ValueKey<String>(
    'diary-budget-close-previous-day',
  );

  /// The button that shows the closed day before and opens it again.
  static const reopenPreviousDay = ValueKey<String>(
    'diary-budget-reopen-previous-day',
  );

  /// The note of a day that does not count yet.
  static const notCountingNote = ValueKey<String>(
    'diary-budget-not-counting-note',
  );

  /// The card's menu, which a long press on the card opens.
  static const menu = ValueKey<String>('diary-budget-menu');

  /// The menu's switch for the pace marker on the kcal line.
  static const paceSwitch = ValueKey<String>('diary-budget-menu-pace');

  /// The menu's switch for the notification at the start of each part of
  /// the day, when kcal are free.
  static const paceNoticeSwitch = ValueKey<String>(
    'diary-budget-menu-pace-notice',
  );

  /// The debug build's button that shows the free kcal notification soon.
  static const paceNoticeDebugButton = ValueKey<String>(
    'diary-budget-menu-pace-notice-debug',
  );
}
