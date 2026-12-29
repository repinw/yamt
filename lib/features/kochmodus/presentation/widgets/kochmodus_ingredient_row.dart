import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_texts.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_line_picture.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The rows in "Alle Zutaten".
abstract final class KochmodusIngredientRow {
  /// Key of the row of the line [lineId].
  static ValueKey<String> rowKey(String lineId) =>
      ValueKey<String>('kochmodus-assign-row-$lineId');

  /// Key of the arrow of the row of the line [lineId].
  static ValueKey<String> arrowKey(String lineId) =>
      ValueKey<String>('kochmodus-assign-row-arrow-$lineId');

  /// The row of [line] with its second line [note]. On "Vorbereiten" its
  /// state stands under the amount, as a warning while too little is there or
  /// the weight is missing, and a line that is answered from the Vorrat has a
  /// check on its picture; on "Alles bereit" ([ready]) it has neither. A tap
  /// calls [onTap]; where that [opens] the line's sheet, an arrow says so.
  static AppIngredient ingredient(
    AppLocalizations l10n,
    KochmodusLineView line, {
    required bool ready,
    required String? note,
    required bool opens,
    required VoidCallback onTap,
  }) {
    final (:amount, :name) = kochmodusRowTitle(l10n, line, weighed: false);
    final warns = line.shortBy != null || line.weighWhileCooking;
    final isReady =
        line.notCounted ||
        (line.settlement is LineAssigned && !warns && !line.needsOtherFood);
    final values = line.values;
    return AppIngredient(
      id: 'assign-${line.id}',
      key: rowKey(line.id),
      name: name,
      picture: KochmodusLinePicture(line: line, fillsFrame: true),
      amount: amount,
      kcal: values?.facts.kcal,
      fat: values?.facts.fat,
      carbs: values?.facts.carbs,
      protein: values?.facts.protein,
      isEstimated: values?.estimated ?? false,
      isLeftOut: line.leftOut,
      state: ready ? null : kochmodusRowWord(l10n, line),
      stateWarns: warns,
      badge: !ready && isReady ? const _Check() : null,
      notes: [?note],
      opens: opens,
      arrowKey: arrowKey(line.id),
      onTap: onTap,
    );
  }
}

// The check on the picture of an answered line.
class _Check extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.accent,
        shape: BoxShape.circle,
        border: Border.all(
          color: colors.paper,
          width: AppSizes.badgeBorderWidth,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxs),
        child: Icon(
          Icons.check_rounded,
          size: AppGraphit.pictureBadgeIcon,
          color: colors.onAccent,
        ),
      ),
    );
  }
}
