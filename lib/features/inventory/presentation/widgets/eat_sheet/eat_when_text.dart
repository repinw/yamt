import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/meal_type_l10n.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_when_menu.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The day in small letters above the meal, at the top of a page with a head.
/// Plain text; the [EatWhenMenu] with a word beside it changes them.
class EatWhenText extends StatelessWidget {
  /// Creates the text of the day and meal that [button] changes.
  const new(this.button, {super.key});

  /// Key of the day and the meal together.
  static const textKey = Key('eat_page_when_text');

  /// The button that holds the day and meal.
  final EatWhenMenu button;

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
            eatWhenDayText(
              context,
              loggedAt: button.loggedAt,
              today: button.today,
            ),
            style: textTheme.labelSmall?.copyWith(color: colors.muted),
          ),
          Text(
            button.mealType.localizedName(AppLocalizations.of(context)!),
            style: textTheme.titleSmall?.copyWith(color: colors.ink),
          ),
        ],
      ),
    );
  }
}
