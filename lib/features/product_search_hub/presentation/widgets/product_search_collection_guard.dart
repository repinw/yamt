import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_leave_guard.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Asks before the search closes while [count] foods are collected (K31).
/// While they are saved, back does nothing and asks nothing (S63).
class ProductSearchCollectionGuard extends StatelessWidget {
  /// Creates the guard around the search [child].
  const new({
    required this.count,
    required this.isDiary,
    required this.isSaving,
    required this.child,
    super.key,
  });

  /// Number of collected foods.
  final int count;

  /// Whether they would go into the diary, not into the Vorrat.
  final bool isDiary;

  /// Whether they are being saved.
  final bool isSaving;

  /// The search.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // The tree stays the same, so the search keeps its state.
    return PopScope(
      canPop: !isSaving,
      child: AppLeaveGuard(
        isDirty: count > 0 && !isSaving,
        title: l10n.productSearchDiscardTitle,
        consequence: isDiary
            ? l10n.productSearchDiscardDiary(count)
            : l10n.productSearchDiscardStock(count),
        keepLabel: l10n.productSearchDiscardKeepAction,
        child: child,
      ),
    );
  }
}
