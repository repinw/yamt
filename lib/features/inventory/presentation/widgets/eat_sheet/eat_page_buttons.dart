import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_confirm_button.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The buttons at the bottom of the eat page: a hint line, the icon buttons,
/// an optional second button and the main button. At large text, where the
/// second and the main label do not fit one line in full size, the main button
/// takes a line of its own. Their fields are those of the eat page frame, which
/// passes them on.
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

  /// Key of the delete button in the dock.
  static const dockDeleteKey = Key('eat_dock_bin');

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

  /// Width of [label] on one line as a filled button sets it.
  static double _labelWidth(BuildContext context, String label) {
    final style =
        FilledButtonTheme.of(context).style?.textStyle?.resolve(const {}) ??
        Theme.of(context).textTheme.labelLarge;
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: MediaQuery.boldTextOf(context)
            ? style?.copyWith(fontWeight: FontWeight.bold)
            : style,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  /// Whether [second] and [main] stand in full size on one line of [width]
  /// beside [iconCount] icon buttons, the second button in its half of it.
  static bool _fitsOneLine(
    BuildContext context, {
    required double width,
    required int iconCount,
    required String second,
    required String main,
  }) {
    final padding =
        FilledButtonTheme.of(context).style?.padding
            ?.resolve(const {})
            ?.resolve(Directionality.of(context))
            .horizontal ??
        2 * AppSpacing.xxxl;
    final secondWidth = _labelWidth(context, second) + padding;
    final mainWidth = _labelWidth(context, main) + 2 * AppSpacing.xs;
    const icon = AppSizes.minTapTarget + AppSpacing.xs;
    return secondWidth <= width / 2 &&
        iconCount * icon + secondWidth + AppSpacing.xs + mainWidth <= width;
  }

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final l10n = AppLocalizations.of(context)!;
    final secondary = secondaryLabel;
    // Beside three buttons the calories give their room to the label (K52).
    final showsKcal =
        secondary == null || (onDiary ?? onStore ?? onDelete) == null;
    final kcalValue = showsKcal ? kcal : null;
    final mainLabel =
        confirmLabel ??
        (isPlan
            ? l10n.eatPagePlanAction
            : l10n.inventoryItemEatSheetConfirmAction);
    final icons = [
      if (onDelete case final delete?)
        IconButton.filledTonal(
          key: isDocked ? dockDeleteKey : deleteKey,
          tooltip: deleteTooltip ?? l10n.caloriesRemoveEntryAction,
          // The question takes the keyboard while it is open and gives it
          // back when cancelled (K144).
          onPressed: delete,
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
    ];
    final main = EatPageConfirmButton(
      buttonKey: confirmButtonKey,
      label: mainLabel,
      trailing: kcalValue == null ? null : l10n.eatPageKcal(kcalValue.round()),
      onPressed: onConfirm,
    );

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
          builder: (context, constraints) {
            if (secondary == null) {
              return Row(
                spacing: AppSpacing.xs,
                children: [
                  ...icons,
                  Expanded(child: main),
                ],
              );
            }
            final second = FilledButton.tonal(
              key: secondaryButtonKey,
              onPressed: onSecondary,
              // A label too long for its room shrinks instead of being cut.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(secondary, maxLines: 1),
              ),
            );
            if (!isLargeText(context) ||
                _fitsOneLine(
                  context,
                  width: constraints.maxWidth,
                  iconCount: icons.length,
                  second: secondary,
                  main: mainLabel,
                )) {
              return Row(
                spacing: AppSpacing.xs,
                children: [
                  ...icons,
                  // At most half the bar, so the row never runs past the
                  // screen edge.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth / 2,
                    ),
                    child: second,
                  ),
                  Expanded(child: main),
                ],
              );
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.xs,
              children: [
                Row(
                  spacing: AppSpacing.xs,
                  children: [
                    ...icons,
                    Expanded(child: second),
                  ],
                ),
                main,
              ],
            );
          },
        ),
      ],
    );
  }
}
