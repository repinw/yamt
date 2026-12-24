import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_product_search_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';

/// The strip at the bottom of the search: what it says, and its button at the
/// right (K24, K72). Large text, or no room for both, puts the button below.
class ProductSearchBarFrame extends StatelessWidget {
  /// Creates the strip of [summary] and [button].
  const new({
    required this.summary,
    required this.button,
    required this.buttonLabel,
    required this.summaryWidth,
    this.isCompact = false,
    super.key,
  });

  /// What the strip says, at the left.
  final Widget summary;

  /// The action.
  final Widget button;

  /// The text of [button].
  final String buttonLabel;

  /// The least width [summary] needs beside the button.
  final double summaryWidth;

  /// One line: [summary] as narrow as it is, and the button in the rest.
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final isLargeText =
        MediaQuery.textScalerOf(context).scale(1) >
        AppProductSearch.largeTextScale;
    return Material(
      color: FoodLabelColors.of(context).tile,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Padding(
        // Low, so hits keep room above the keyboard (K58).
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.tight,
        ),
        child: isCompact
            ? Row(
                spacing: AppSpacing.xs,
                children: [
                  summary,
                  Expanded(child: button),
                ],
              )
            : LayoutBuilder(
                builder: (context, constraints) =>
                    isLargeText || !_fitsBeside(context, constraints.maxWidth)
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpacing.xs,
                        children: [summary, button],
                      )
                    : Row(
                        spacing: AppSpacing.xs,
                        children: [
                          Expanded(child: summary),
                          button,
                        ],
                      ),
              ),
      ),
    );
  }

  /// Whether the summary fits beside the button in [width].
  bool _fitsBeside(BuildContext context, double width) {
    final button = math.max(
      AppSizes.minTapTarget,
      measureTextWidth(
            context,
            buttonLabel,
            Theme.of(context).textTheme.labelLarge,
          ) +
          AppSpacing.md * 2,
    );
    return summaryWidth <= width - button - AppSpacing.xs;
  }
}
