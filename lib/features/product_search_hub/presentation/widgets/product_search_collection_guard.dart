import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_leave_guard.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Asks before the search closes while [count] foods are collected (K31).
class ProductSearchCollectionGuard extends StatelessWidget {
  /// Creates the guard around the search [child].
  const new({
    required this.count,
    required this.isDiary,
    required this.child,
    super.key,
  });

  /// Number of collected foods.
  final int count;

  /// Whether they would go into the diary, not into the Vorrat.
  final bool isDiary;

  /// The search.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppLeaveGuard(
      isDirty: count > 0,
      title: l10n.productSearchDiscardTitle,
      consequence: isDiary
          ? l10n.productSearchDiscardDiary(count)
          : l10n.productSearchDiscardStock(count),
      child: child,
    );
  }
}
