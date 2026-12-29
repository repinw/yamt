import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/meal_type_l10n.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_when_menu.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Where a logged entry is in the diary: the day in small letters above the
/// meal. Plain text; a button beside it moves the entry.
class DiaryEntryWhenText extends StatelessWidget {
  /// Creates the text.
  const new({
    required this.loggedAt,
    required this.today,
    required this.mealType,
    super.key,
  });

  /// Key of the day and the meal together.
  static const textKey = Key('diary_entry_when_text');

  /// When the food is logged.
  final DateTime loggedAt;

  /// The current day.
  final DateTime today;

  /// The meal of the entry.
  final MealType mealType;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return MergeSemantics(
      key: textKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eatWhenDayText(context, loggedAt: loggedAt, today: today),
            style: textTheme.labelSmall?.copyWith(color: colors.muted),
          ),
          Text(
            mealType.localizedName(AppLocalizations.of(context)!),
            style: textTheme.titleSmall?.copyWith(color: colors.ink),
          ),
        ],
      ),
    );
  }
}
