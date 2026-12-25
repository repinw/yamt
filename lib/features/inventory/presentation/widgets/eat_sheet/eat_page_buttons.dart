import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_confirm_button.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The buttons at the bottom of the eat page: a hint line, the icon buttons,
/// an optional second button and the main button. Their fields are those of
/// the eat page frame, which passes them on.
class EatPageButtons extends StatelessWidget {
  /// Creates the buttons.
  const new({
    required this.kcal,
    required this.confirmButtonKey,
    required this.onConfirm,
    required this.confirmLabel,
    required this.isPlan,
    required this.secondaryLabel,
    required this.secondaryButtonKey,
    required this.onSecondary,
    required this.confirmHint,
    required this.onStore,
    required this.onDiary,
    required this.onDelete,
    required this.deleteTooltip,
    required this.isDocked,
    super.key,
  });

  /// Key of the "In den Vorrat" button outside the dock.
  static const storeKey = Key('eat_page_store_button');

  /// Key of the "Ins Tagebuch" button.
  static const diaryKey = Key('eat_page_diary_button');

  /// Key of the delete button outside the dock.
  static const deleteKey = Key('eat_page_delete_button');

  /// Calories on the main button.
  final double? kcal;

  /// Key of the main button.
  final Key confirmButtonKey;

  /// Called by the main button; disabled when null.
  final VoidCallback? onConfirm;

  /// Text of the main button in place of the usual one.
  final String? confirmLabel;

  /// Whether the main button saves a plan.
  final bool isPlan;

  /// Text of the second button.
  final String? secondaryLabel;

  /// Key of the second button.
  final Key? secondaryButtonKey;

  /// Called by the second button.
  final VoidCallback? onSecondary;

  /// Grey line above the buttons.
  final String? confirmHint;

  /// Called by the "In den Vorrat" button.
  final VoidCallback? onStore;

  /// Called by the "Ins Tagebuch" button.
  final VoidCallback? onDiary;

  /// Called by the delete button.
  final VoidCallback? onDelete;

  /// Tooltip of the delete button.
  final String? deleteTooltip;

  /// Whether the buttons stand in the dock, which has its own keys.
  final bool isDocked;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final l10n = AppLocalizations.of(context)!;
    final secondary = secondaryLabel;
    final kcalValue = kcal;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        if (confirmHint case final hint?)
          Text(
            hint,
            key: const Key('eat_page_confirm_hint'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colors.muted),
          ),
        LayoutBuilder(
          builder: (context, constraints) => Row(
            spacing: AppSpacing.xs,
            children: [
              if (onDelete case final delete?)
                IconButton.filledTonal(
                  key: isDocked ? const Key('eat_dock_bin') : deleteKey,
                  tooltip: deleteTooltip ?? l10n.caloriesRemoveEntryAction,
                  // What the bin opens comes without this keyboard.
                  onPressed: () {
                    FocusManager.instance.primaryFocus?.unfocus();
                    delete();
                  },
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              if (onDiary case final diary?)
                IconButton.filledTonal(
                  key: diaryKey,
                  tooltip: l10n.inventoryItemEatSheetConfirmAction,
                  onPressed: diary,
                  icon: const Icon(Icons.restaurant_rounded),
                ),
              if (onStore case final store?)
                IconButton.filledTonal(
                  key: isDocked ? const Key('eat_dock_to_vorrat') : storeKey,
                  tooltip: l10n.eatPageStoreIconTooltip,
                  onPressed: store,
                  icon: const Icon(Icons.inventory_2_rounded),
                ),
              // At large text the second button takes at most half the bar
              // and shrinks its label, so the row never runs past the screen
              // edge.
              if (secondary != null)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth / 2,
                  ),
                  child: FilledButton.tonal(
                    key: secondaryButtonKey,
                    onPressed: onSecondary,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(secondary, maxLines: 1),
                    ),
                  ),
                ),
              Expanded(
                child: EatPageConfirmButton(
                  buttonKey: confirmButtonKey,
                  label:
                      confirmLabel ??
                      (isPlan
                          ? l10n.eatPagePlanAction
                          : l10n.inventoryItemEatSheetConfirmAction),
                  trailing: kcalValue == null
                      ? null
                      : l10n.eatPageKcal(kcalValue.round()),
                  onPressed: onConfirm,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
