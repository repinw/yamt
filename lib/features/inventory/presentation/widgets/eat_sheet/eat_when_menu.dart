import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/meal_type_l10n.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/features/calories/domain/diary_day_window.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Small top-right control for the day and meal of a food log.
///
/// Shows "Today · Snack" and opens a menu with the meal types and a date
/// picker from 2000 up to [today], or up to the last day that can be planned
/// when [allowsPlanDays] is set, for a page whose save plans a later day. A
/// new plan belongs to no meal, so for a later day such a page shows and
/// offers the day alone.
/// With [buttonLabel], a button with that word opens the same menu, for a page
/// that shows the day and meal itself.
class EatWhenMenu extends StatelessWidget {
  /// Creates the day and meal control.
  const new({
    required this.loggedAt,
    required this.today,
    required this.mealType,
    required this.onMealTypeChanged,
    required this.onDayPicked,
    this.allowsPlanDays = false,
    this.onlyPlanDays = false,
    this.buttonLabel,
    this.pickDayTitle,
    super.key,
  });

  /// Key of the button that opens the menu.
  static const buttonKey = Key('eat_page_when_button');

  /// Key of the menu entry for [type].
  static Key mealKey(MealType type) => Key('eat_page_when_meal_${type.name}');

  /// Key of the menu entry that opens the date picker.
  static const pickDayKey = Key('eat_page_when_pick_day');

  static final _firstSelectableDay = DateTime(2000);

  /// When the food is logged.
  final DateTime loggedAt;

  /// The current day.
  final DateTime today;

  /// Selected meal; null for a plan without one.
  final MealType? mealType;

  /// Called with another meal.
  final ValueChanged<MealType> onMealTypeChanged;

  /// Called with the picked day at date-only precision.
  final ValueChanged<DateTime> onDayPicked;

  /// Whether days after [today] can be picked, because the page saves them
  /// as plans.
  final bool allowsPlanDays;

  /// Whether only today and the days that can be planned can be picked,
  /// because the page moves a plan.
  final bool onlyPlanDays;

  /// The word on the button, or null to show the day and meal on it.
  final String? buttonLabel;

  /// Title of the calendar, or null for the one of the platform.
  final String? pickDayTitle;

  /// Whether the page saves a new plan, which belongs to no meal.
  bool get _plansNew =>
      allowsPlanDays && dateOnly(loggedAt).isAfter(dateOnly(today));

  /// The meal to show; null for a plan without one.
  MealType? get shownMeal => _plansNew ? null : mealType;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final theme = Theme.of(context);
    final word = buttonLabel;
    final day = eatWhenDayText(context, loggedAt: loggedAt, today: today);
    final label =
        word ??
        switch (shownMeal) {
          final mealType? => l10n.eatPageWhen(
            day,
            mealType.localizedName(l10n),
          ),
          _ => day,
        };

    return PopupMenuButton<Object>(
      key: buttonKey,
      // A word needs no tooltip that says it again.
      tooltip: word == null ? label : '',
      color: colors.card,
      // Below a word, so the day and meal beside it stay in sight.
      position: word == null ? PopupMenuPosition.over : PopupMenuPosition.under,
      onSelected: (choice) {
        switch (choice) {
          case final MealType type:
            onMealTypeChanged(type);
          case _:
            unawaited(_pickDay(context));
        }
      },
      itemBuilder: (context) => [
        if (!_plansNew) ...[
          for (final type in MealType.sectionOrder)
            CheckedPopupMenuItem<Object>(
              key: mealKey(type),
              value: type,
              checked: type == mealType,
              child: Text(type.localizedName(l10n)),
            ),
          const PopupMenuDivider(),
        ],
        PopupMenuItem<Object>(
          key: pickDayKey,
          value: _PickDay.choice,
          child: Text(l10n.eatPagePickDay),
        ),
      ],
      // A round pill on the tile surface, inside a 48 pixel tap target.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
        child: Center(
          widthFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: word == null
                  ? colors.tile
                  : theme.colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppFoodLabel.chip),
              child: Padding(
                padding: EdgeInsets.only(
                  left: AppSpacing.md,
                  right: word == null ? AppSpacing.xs : AppSpacing.md,
                  top: AppSpacing.tight,
                  bottom: AppSpacing.tight,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.xxs,
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        style: word == null
                            ? theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w500,
                                color: colors.ink,
                              )
                            : theme.textTheme.labelLarge?.copyWith(
                                color: theme.colorScheme.onSecondaryContainer,
                              ),
                      ),
                    ),
                    if (word == null)
                      Icon(Icons.expand_more_rounded, color: colors.ink),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDay(BuildContext context) async {
    if (onlyPlanDays) {
      final picked = await showEatPlanDayPicker(
        context,
        today: today,
        loggedAt: loggedAt,
        title: pickDayTitle,
      );
      if (picked != null) {
        onDayPicked(picked);
      }
      return;
    }
    final lastDay = allowsPlanDays ? _lastPlanDay(today) : dateOnly(today);
    final loggedDay = dateOnly(loggedAt);
    final picked = await showDatePicker(
      context: context,
      initialDate: loggedDay.isAfter(lastDay) ? lastDay : loggedDay,
      firstDate: _firstSelectableDay,
      lastDate: lastDay,
      helpText: pickDayTitle,
    );
    if (picked != null) {
      onDayPicked(dateOnly(picked));
    }
  }
}

/// "Today", or the date of [loggedAt] in one piece that never splits.
String eatWhenDayText(
  BuildContext context, {
  required DateTime loggedAt,
  required DateTime today,
}) => isSameCalendarDay(loggedAt, today)
    ? AppLocalizations.of(context)!.caloriesTodayAction
    : keepTogether(
        MaterialLocalizations.of(context).formatShortMonthDay(loggedAt),
      );

/// Asks for the day to plan on: today or one of the days after it that can
/// be planned. Returns the day at date-only precision, or null. The calendar
/// is titled [title], or "Planen für" without one.
Future<DateTime?> showEatPlanDayPicker(
  BuildContext context, {
  required DateTime today,
  required DateTime loggedAt,
  String? title,
}) async {
  final firstDay = dateOnly(today);
  final lastDay = _lastPlanDay(today);
  final loggedDay = dateOnly(loggedAt);
  final picked = await showDatePicker(
    context: context,
    initialDate: loggedDay.isBefore(firstDay)
        ? firstDay
        : loggedDay.isAfter(lastDay)
        ? lastDay
        : loggedDay,
    firstDate: firstDay,
    lastDate: lastDay,
    helpText: title ?? AppLocalizations.of(context)!.eatPagePlanDayTitle,
  );
  return picked == null ? null : dateOnly(picked);
}

DateTime _lastPlanDay(DateTime today) {
  final day = dateOnly(today);
  return DateTime(day.year, day.month, day.day + diaryPlanAheadDayCount);
}

/// Menu entry that opens the date picker.
enum _PickDay { choice }
