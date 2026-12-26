import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_amount_text.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_line_picture.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_sheet_action.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What the cook does with an answered line, in the sheet of its row.
enum KochmodusRowAction {
  /// "Menge ändern".
  amount(Icons.edit_rounded),

  /// "Austauschen": takes something else.
  swap(Icons.swap_horiz_rounded),

  /// "Auswahl zurücknehmen": the line is open again.
  unpick(Icons.undo_rounded),

  /// "Kaufen".
  shop(Icons.shopping_cart_rounded),

  /// "Nicht wiegen".
  notWeigh(Icons.scale_rounded),

  /// "Weglassen".
  ignore(Icons.close_rounded);

  new(this.icon);

  /// The icon in front of the action.
  final IconData icon;
}

/// The sheet of one answered line: its picture, its text and second line, and
/// the actions that fit its state. It pops with the action, or `null` when it
/// is closed.
class KochmodusRowSheet extends StatelessWidget {
  /// Creates the sheet of [line] with the second line [note] of its row.
  const new({required this.line, required this.note, super.key});

  /// The line.
  final KochmodusLineView line;

  /// The second line of its row, `null` for none.
  final String? note;

  /// Shows the sheet and returns the action.
  static Future<KochmodusRowAction?> show(
    BuildContext context, {
    required KochmodusLineView line,
    required String? note,
  }) => showModalBottomSheet<KochmodusRowAction>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: FoodLabelColors.of(context).card,
    builder: (_) => KochmodusRowSheet(line: line, note: note),
  );

  bool _offers(KochmodusRowAction action) {
    final settlement = line.settlement;
    final leftOut = settlement is LineIgnored && !line.notCounted;
    return switch (action) {
      KochmodusRowAction.amount => !leftOut,
      KochmodusRowAction.swap || KochmodusRowAction.unpick => true,
      // A line that came in while cooking has no shopping pause.
      KochmodusRowAction.shop => settlement is! LineShopping && !line.isNew,
      KochmodusRowAction.notWeigh => !line.notCounted,
      KochmodusRowAction.ignore => !leftOut,
    };
  }

  (String, String?) _texts(AppLocalizations l10n, KochmodusRowAction action) {
    final recipe = line.parsed;
    return switch (action) {
      KochmodusRowAction.amount => (
        l10n.kochmodusCardChangeAmount,
        line.replaced && recipe != null
            ? l10n.kochmodusCardBackToRecipe(kochmodusNeedText(l10n, recipe))
            : null,
      ),
      KochmodusRowAction.swap => (
        l10n.recipeLineSwapAction,
        l10n.kochmodusCardOtherFood,
      ),
      KochmodusRowAction.unpick => (
        l10n.kochmodusCardUnpick,
        l10n.kochmodusCardUnpicked,
      ),
      KochmodusRowAction.shop => (
        l10n.kochmodusAssignShop,
        l10n.kochmodusAssignPendingShopping,
      ),
      KochmodusRowAction.notWeigh => (
        l10n.kochmodusWeighNotWeighAction,
        l10n.kochmodusCardNotWeighedNote,
      ),
      KochmodusRowAction.ignore => (
        l10n.kochmodusAssignIgnore,
        l10n.kochmodusCardIgnoredNote,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  children: [
                    Text(
                      line.text,
                      style: textTheme.titleLarge?.copyWith(color: colors.ink),
                    ),
                    if (note case final note?)
                      Text(
                        note,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.muted,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (final action in KochmodusRowAction.values)
            if (_offers(action))
              if (_texts(l10n, action) case (final title, final below))
                KochmodusSheetAction(
                  key: ValueKey<String>('kochmodus-row-${action.name}'),
                  icon: action.icon,
                  title: title,
                  note: below,
                  onTap: () => Navigator.of(context).pop(action),
                ),
        ],
      ),
    );
  }
}
