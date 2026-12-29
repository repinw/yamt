import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/meal_type_l10n.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Asks in which meal [plan], a plan without a meal, was eaten. Resolves with
/// the tapped meal, or null when the sheet closes. The sheet saves nothing.
Future<MealType?> showDiaryPlanMealSheet(
  BuildContext context, {
  required CalorieEntry plan,
}) => showAppSheet<MealType>(
  context,
  builder: (_) => DiaryPlanMealSheet(plan: plan),
);

/// The sheet "Zu welcher Mahlzeit?": one button per meal, none picked.
class DiaryPlanMealSheet extends StatelessWidget {
  /// Creates the sheet for [plan].
  const new({required this.plan, super.key});

  /// Key of the button of [type].
  static Key mealKey(MealType type) => Key('diary_plan_meal_${type.name}');

  /// The plan that is eaten.
  final CalorieEntry plan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppSheet(
      title: l10n.diaryPlanMealQuestion,
      subtitle: plan.name,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [
            for (final type in MealType.sectionOrder)
              FilledButton.tonal(
                key: mealKey(type),
                onPressed: () => Navigator.of(context).pop(type),
                child: Text(type.localizedName(l10n)),
              ),
          ],
        ),
      ),
    );
  }
}
