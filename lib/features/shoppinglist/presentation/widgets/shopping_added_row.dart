import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_revert.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// An entry the add line added: its id tells labels with the same text apart.
typedef ShoppingAddedEntry = ({
  int id,
  String label,
  ShoppingListRevert revert,
});

/// The entries the add line added since it opened, newest first, each as
/// "+ Bananen" that takes it back when tapped.
class ShoppingAddedRow extends StatelessWidget {
  /// Creates the row.
  const new({required this.added, required this.onTakeBack, super.key});

  /// The entries to show.
  final List<ShoppingAddedEntry> added;

  /// Called with the entry the user taps.
  final ValueChanged<ShoppingAddedEntry> onTakeBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        0,
      ),
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          for (final entry in added)
            Tooltip(
              message: l10n.shoppingAddTakeBackAction(entry.label),
              child: AppInkWell(
                key: ShoppingListPageKeys.addSheetAdded(entry.id),
                onTap: () => onTakeBack(entry),
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: AppSizes.minTapTarget,
                    minHeight: AppSizes.minTapTarget,
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: AppSpacing.xxs,
                        ),
                        child: Text(
                          l10n.shoppingAddedLabel(entry.label),
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
