import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_section_header.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row_end.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_amount_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The heading over a list of food rows, with their line at its right.
class ProductSearchSectionHeading extends StatelessWidget {
  /// Creates the heading [title].
  const new({required this.title, this.line, super.key});

  /// The heading text.
  final String title;

  /// What the values below are for; null for "je 100 g/ml".
  final ProductSearchGroupLine? line;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.xs,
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
            ProductSearchGroupLineText(line: line),
          ],
        ),
      ),
    );
  }
}

/// What the values of a group of rows are for: "für 200 g", or "je 100 g/ml"
/// (K62).
class ProductSearchGroupLineText extends StatelessWidget {
  /// Creates the text of [line].
  const new({required this.line, super.key});

  /// The line; null for "je 100 g/ml".
  final ProductSearchGroupLine? line;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final amount = line?.forAmount;
    return Text(
      amount == null
          ? l10n.productSearchPer100gMl
          : l10n.productSearchForAmount(
              productSearchAmountText(l10n, amount.value, amount.unit),
            ),
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: FoodLabelColors.of(context).muted),
    );
  }
}
