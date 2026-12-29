import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_label_title.dart';

/// A section title of the recipe page.
class RecipeSectionHeader extends StatelessWidget {
  /// Creates the header [title].
  const new({required this.title, this.end, super.key});

  /// Name of the section.
  final String title;

  /// A muted text at the right end, such as "für 4 Portionen".
  final String? end;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runAlignment: WrapAlignment.center,
        spacing: AppSpacing.xs,
        children: [
          // The same heading as "Nährwerte", the title of the nutrition table.
          Text(title, style: EatLabelTitle.styleOf(context)),
          if (end case final end?)
            Text(
              end,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: FoodLabelColors.of(context).muted),
            ),
        ],
      ),
    ),
  );
}
