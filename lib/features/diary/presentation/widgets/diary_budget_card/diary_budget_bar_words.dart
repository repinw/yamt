import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_budget_card_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/app_fonts.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The words "jetzt" and "Ziel" over the marks of the kcal bar under it. They
/// never touch: where the marks are too close, "jetzt" moves to the left, and
/// where the column is too narrow for both, both get smaller.
class DiaryBudgetBarWords extends StatelessWidget {
  /// Creates the words. [paceShare] is where the pace marker stands, as a
  /// share of the target; null for a bar without one.
  const new({required this.paceShare, super.key});

  /// Place of the pace marker as a share of the target.
  final double? paceShare;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final style = Theme.of(context).textTheme.bodySmall
        ?.copyWith(fontFamily: AppFonts.geist, color: colors.muted);
    final pace = paceShare;
    final goalWidth = _widthOf(context, l10n.diaryBudgetGoalWord, style);
    final nowWidth = pace == null
        ? 0.0
        : _widthOf(context, l10n.diaryBudgetNowWord, style);
    final nowRoom = pace == null ? 0.0 : nowWidth + AppSpacing.xs;

    // The bar under the words says the same with its numbers.
    return ExcludeSemantics(
      child: SizedBox(
        height: measureTextHeight(context, l10n.diaryBudgetGoalWord, style),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final scale = math.min<double>(1, width / (nowRoom + goalWidth));
            double at(double share, double word) =>
                share / AppBudgetCard.lineScale * width - word / 2;
            final goalLeft = at(1, goalWidth * scale).clamp(
              nowRoom * scale,
              math.max<double>(nowRoom * scale, width - goalWidth * scale),
            );
            Widget word(
              Key key,
              String text,
              double left,
              double wordWidth,
              TextStyle? style,
            ) => Positioned(
              left: left,
              top: 0,
              bottom: 0,
              width: wordWidth * scale,
              child: FittedBox(
                child: Text(
                  text,
                  key: key,
                  maxLines: 1,
                  softWrap: false,
                  style: style,
                ),
              ),
            );
            return Stack(
              children: [
                if (pace != null)
                  word(
                    DiaryBudgetCardKeys.nowWord,
                    l10n.diaryBudgetNowWord,
                    math.max(
                      0,
                      math.min(
                        at(pace, nowWidth * scale),
                        goalLeft - nowRoom * scale,
                      ),
                    ),
                    nowWidth,
                    style?.copyWith(color: colors.ink),
                  ),
                word(
                  DiaryBudgetCardKeys.goalWord,
                  l10n.diaryBudgetGoalWord,
                  goalLeft,
                  goalWidth,
                  style,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// The width of [word] with a hair of room against rounding.
  double _widthOf(BuildContext context, String word, TextStyle? style) =>
      measureTextWidth(context, word, style) + 1;
}
