import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/features/kochmodus/domain/line_note.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_texts.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_line_picture.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_sheet_action.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_tile_texts.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What the cook picked in the menu of a line.
enum KochmodusLineChoice {
  /// "Menge ändern": opens "Wiegen".
  changeAmount,

  /// "Austauschen": takes something else.
  swap,

  /// "Nicht wiegen".
  notWeighed,

  /// "Doch wiegen" of a line that is "nicht gewogen".
  weighAgain,

  /// "Weglassen".
  leaveOut,

  /// "Doch dazugeben" of a line that is left out.
  addBack,
}

/// The menu of a line: its picture, what its tile says without the bracket and
/// the recipe's amount where that differs, then "Menge ändern", "Austauschen",
/// "Nicht wiegen", or "Doch wiegen" where that holds already, and "Weglassen",
/// or "Doch dazugeben" for a line that is left out.
class KochmodusLineMenuSheet extends StatelessWidget {
  /// Creates the menu of [line].
  const new({required this.line, required this.changeAmount, super.key});

  /// Key of "Menge ändern".
  static const changeAmountKey = ValueKey<String>('kochmodus-line-amount');

  /// Key of "Austauschen".
  static const swapKey = ValueKey<String>('kochmodus-line-swap');

  /// Key of "Nicht wiegen".
  static const notWeighedKey = ValueKey<String>('kochmodus-line-not-weigh');

  /// Key of "Doch wiegen".
  static const weighAgainKey = ValueKey<String>('kochmodus-line-weigh-again');

  /// Key of "Weglassen" or "Doch dazugeben".
  static const leaveOutKey = ValueKey<String>('kochmodus-line-leave-out');

  /// Key of the close button.
  static const closeKey = ValueKey<String>('kochmodus-line-close');

  /// The line.
  final KochmodusLineView line;

  /// Whether it offers "Menge ändern".
  final bool changeAmount;

  /// Shows the menu of [line] and returns what the cook picked, or `null`.
  static Future<KochmodusLineChoice?> show(
    BuildContext context,
    KochmodusLineView line, {
    required bool changeAmount,
  }) => showModalBottomSheet<KochmodusLineChoice>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (_) =>
        KochmodusLineMenuSheet(line: line, changeAmount: changeAmount),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final texts = kochmodusTileTexts(l10n, line);
    final name = splitLineNote(texts.name).name;
    final amount = texts.amount;
    final inRecipe = _inRecipe(l10n, line.parsed, amount);
    Widget entry(
      Key key,
      IconData icon,
      String title,
      String note,
      KochmodusLineChoice choice,
    ) => KochmodusSheetAction(
      key: key,
      icon: icon,
      title: title,
      note: note,
      onTap: () => Navigator.of(context).pop(choice),
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            Row(
              spacing: AppSpacing.md,
              children: [
                KochmodusLinePicture(
                  line: line,
                  size: AppGraphit.sheetHeadPicture,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.xxs,
                    children: [
                      Text(
                        amount == null ? name : l10n.cookAmountOf(amount, name),
                        style: textTheme.titleLarge?.copyWith(
                          color: colors.ink,
                        ),
                      ),
                      if (inRecipe != null)
                        Text(
                          l10n.kochmodusLineInRecipe(inRecipe),
                          style: textTheme.bodyMedium?.copyWith(
                            color: colors.muted,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  key: closeKey,
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (changeAmount)
                  entry(
                    changeAmountKey,
                    Icons.edit_rounded,
                    l10n.kochmodusCardChangeAmount,
                    l10n.kochmodusLineChangeAmountNote,
                    KochmodusLineChoice.changeAmount,
                  ),
                entry(
                  swapKey,
                  Icons.swap_horiz_rounded,
                  l10n.recipeLineSwapAction,
                  l10n.kochmodusCardOtherFood,
                  KochmodusLineChoice.swap,
                ),
                if (line.notCounted)
                  entry(
                    weighAgainKey,
                    Icons.scale_rounded,
                    l10n.kochmodusLineWeighAgain,
                    l10n.kochmodusLineWeighAgainNote,
                    KochmodusLineChoice.weighAgain,
                  )
                else
                  entry(
                    notWeighedKey,
                    Icons.scale_rounded,
                    l10n.kochmodusWeighNotWeighAction,
                    l10n.kochmodusLineNotWeighNote,
                    KochmodusLineChoice.notWeighed,
                  ),
                if (line.leftOut)
                  entry(
                    leaveOutKey,
                    Icons.add_rounded,
                    l10n.kochmodusWeighAddBackAction,
                    l10n.kochmodusLineAddBackNote,
                    KochmodusLineChoice.addBack,
                  )
                else
                  entry(
                    leaveOutKey,
                    Icons.close_rounded,
                    l10n.kochmodusAssignIgnore,
                    l10n.kochmodusLineLeaveOutNote,
                    KochmodusLineChoice.leaveOut,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// What "Im Rezept" names, or `null` where the title names no amount or says
// the recipe's already. A count without a measure the app knows tells nothing
// alone, so it comes with the recipe's food ("1 Stange/n Lauch").
String? _inRecipe(
  AppLocalizations l10n,
  TemplateIngredientRequirement? recipe,
  String? titleAmount,
) {
  if (recipe == null || titleAmount == null) return null;
  final parts = kochmodusNeedParts(l10n, recipe);
  final amount = keepNumbersWithUnits(parts.amount);
  if (amount == titleAmount) return null;
  final bareCount =
      recipe.unit == TemplateIngredientUnit.piece &&
      recipe.countMeasureLabel == null &&
      parts.name == recipe.name;
  return bareCount
      ? keepNumbersWithUnits(
          l10n.cookAmountOf(amount, splitLineNote(recipe.name).name),
        )
      : amount;
}
