import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Ergibt:" and what comes out of the choice on "Worin kochst du?".
class KochmodusPotResult extends StatelessWidget {
  /// Creates the line for "Ohne Topf" ([counted]) or the utensils [chosen].
  const new({required this.counted, required this.chosen, super.key});

  /// Whether "Ohne Topf" is chosen.
  final bool counted;

  /// The chosen utensils.
  final List<KitchenUtensil> chosen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final style = Theme.of(context).textTheme.bodySmall;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: AppGraphit.chipIcon,
          color: colors.muted,
        ),
        Text(
          l10n.kochmodusPotsResultLabel,
          style: style?.copyWith(color: colors.muted),
        ),
        Expanded(
          child: Text(_result(l10n), style: style?.copyWith(color: colors.ink)),
        ),
      ],
    );
  }

  String _result(AppLocalizations l10n) {
    if (counted) return l10n.kochmodusPotsResultCounted;
    return switch (chosen) {
      [final pot] => l10n.kochmodusPotsResultTogether(_name(l10n, pot)),
      _ => l10n.kochmodusPotsResultSeparate(chosen.length),
    };
  }

  String _name(AppLocalizations l10n, KitchenUtensil utensil) =>
      switch (utensil.name?.trim()) {
        final name? when name.isNotEmpty => name,
        _ => l10n.kitchenUtensilUnnamedLabel,
      };
}
