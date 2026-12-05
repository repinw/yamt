import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';

/// The bar under the title of a guided page: [segmentCount] equal segments,
/// of which the first [filled] are lit. It only shows; the title already
/// says "1 von 3", so a screen reader skips it.
class RecipeGuidedProgress extends StatelessWidget {
  /// Creates the bar.
  const new({required this.filled, super.key});

  /// Key of the bar.
  static const barKey = ValueKey<String>('recipe-guided-progress');

  /// How many segments the bar has.
  static const segmentCount = 3;

  /// How many segments from the left are lit.
  final int filled;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    const radius = BorderRadius.all(Radius.circular(AppRadius.pill));
    return ExcludeSemantics(
      child: Padding(
        key: barKey,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.xs,
          AppSpacing.xl,
          0,
        ),
        child: SizedBox(
          height: AppGraphit.progressSegmentHeight,
          child: Row(
            spacing: AppGraphit.progressSegmentGap,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var n = 1; n <= segmentCount; n++)
                Expanded(
                  child: DecoratedBox(
                    key: ValueKey('recipe-guided-progress-$n'),
                    decoration: BoxDecoration(
                      color: colors.track,
                      borderRadius: radius,
                    ),
                    child: n <= filled
                        ? DecoratedBox(
                            key: ValueKey('recipe-guided-progress-$n-filled'),
                            decoration: BoxDecoration(
                              color: colors.accent,
                              borderRadius: radius,
                            ),
                          )
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
