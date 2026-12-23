import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_section_header.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The heading over a list of food rows, with "je 100 g/ml" at its right: the
/// basis of the values below.
class ProductSearchSectionHeading extends StatelessWidget {
  /// Creates the heading [title].
  const new({required this.title, super.key});

  /// The heading text.
  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.md,
        bottom: AppSpacing.xxs,
      ),
      // Full width, so the basis stands at the right.
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.xs,
          children: [
            AppSectionHeader(title: title),
            Text(
              l10n.productSearchPer100gMl,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: FoodLabelColors.of(context).muted),
            ),
          ],
        ),
      ),
    );
  }
}
