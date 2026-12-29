import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/l10n/meal_type_l10n.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_planned_meal.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Für Mi · Frühstück": the planned meal [plan] stands for, its day as
/// [shoppingPlanDayText] writes it; "Für Mi" for a plan without a meal.
String shoppingPlannedForText(
  BuildContext context,
  ShoppingPlannedMeal plan, {
  required DateTime now,
}) {
  final l10n = AppLocalizations.of(context)!;
  final day = shoppingPlanDayText(context, plan.day, now: now);
  return switch (plan.mealType) {
    null => l10n.shoppingTrayNeededOn(day),
    final mealType => l10n.shoppingListPlannedFor(
      day,
      mealType.localizedName(l10n),
    ),
  };
}

/// The day of a planned meal. Today and the six days after show as their
/// weekday; one that has passed, or lies a week or more ahead, as its date,
/// so the text never names the wrong week. [now] is the time of the app clock.
String shoppingPlanDayText(
  BuildContext context,
  DateTime day, {
  required DateTime now,
}) {
  final localeName = Localizations.localeOf(context).toLanguageTag();
  final today = normalizeLocalDay(now);
  final planned = normalizeLocalDay(day);
  final inComingWeek =
      !planned.isBefore(today) &&
      planned.isBefore(DateTime(today.year, today.month, today.day + 7));
  return keepTogether(
    (inComingWeek ? DateFormat.E(localeName) : DateFormat.MMMd(localeName))
        .format(planned),
  );
}
