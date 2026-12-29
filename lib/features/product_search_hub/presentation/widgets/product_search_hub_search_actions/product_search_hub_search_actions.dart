import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_product_search_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/ki_icon.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Mit KI schätzen" and "Selbst eintragen" side by side (K13).
class ProductSearchHubSearchActions extends StatelessWidget {
  /// Creates the two actions.
  const new({
    required this.onAiPressed,
    required this.onCreateOwnPressed,
    this.highlightsOwn = false,
    super.key,
  });

  /// AI action callback.
  final VoidCallback onAiPressed;

  /// Own entry callback.
  final VoidCallback onCreateOwnPressed;

  /// Whether the own entry stands out, where nothing was found (K95).
  final bool highlightsOwn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Focus(
      canRequestFocus: false,
      descendantsAreFocusable: false,
      // Both buttons are as tall as the one with the longer label.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          // The gap is padding inside each half, so a very narrow page does
          // not overflow.
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: AppSpacing.tight),
                child: _ActionButton(
                  key: const Key('product_search_hub_search_ai_action'),
                  icon: const KiIcon(),
                  label: l10n.productSearchHubAiAction,
                  onPressed: onAiPressed,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: AppSpacing.tight),
                child: _ActionButton(
                  key: const Key('product_search_hub_search_create_own_action'),
                  icon: const Icon(Icons.edit_note_rounded),
                  label: l10n.recipeFoodOwnEntry,
                  isHighlighted: highlightsOwn,
                  onPressed: onCreateOwnPressed,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isHighlighted = false,
    super.key,
  });

  final Widget icon;
  final String label;
  final VoidCallback onPressed;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final isLargeText =
        MediaQuery.textScalerOf(context).scale(1) >
        AppProductSearch.largeTextScale;
    final sizedIcon = IconTheme.merge(
      data: const IconThemeData(size: AppSizes.iconSmall),
      child: icon,
    );
    final text = Text(label, textAlign: TextAlign.center);

    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: isHighlighted ? colors.accent : colors.tile,
        foregroundColor: isHighlighted ? colors.onAccent : colors.ink,
        minimumSize: const Size(0, AppSizes.minTapTarget),
        padding: const EdgeInsets.all(AppSpacing.xs),
      ),
      onPressed: onPressed,
      // Large text stacks icon over label, so a long word keeps its line.
      child: isLargeText
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [sizedIcon, text],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                sizedIcon,
                const SizedBox(width: AppSpacing.xs),
                Flexible(child: text),
              ],
            ),
    );
  }
}
