import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_discard_menu.dart';

/// The top bar of the cooking page: the back button, the name of the cooking
/// and the menu with "Verwerfen".
class KochmodusStepBar extends StatelessWidget {
  /// Creates the bar.
  const new({
    required this.title,
    required this.onBack,
    required this.onDiscard,
    super.key,
  });

  /// The name of the cooking; empty for free cooking without one.
  final String title;

  /// Goes back to the Kochbuch.
  final VoidCallback onBack;

  /// Discards the run; `null` hides the menu.
  final VoidCallback? onDiscard;

  @override
  Widget build(BuildContext context) {
    final materialL10n = MaterialLocalizations.of(context);
    final onDiscard = this.onDiscard;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xs,
        AppSpacing.xs,
        onDiscard == null ? AppSpacing.xl : AppSpacing.xs,
        0,
      ),
      child: Row(
        spacing: AppSpacing.xs,
        children: [
          IconButton(
            onPressed: onBack,
            tooltip: materialL10n.backButtonTooltip,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: FoodLabelColors.of(context).muted),
            ),
          ),
          if (onDiscard != null) KochmodusDiscardMenu(onDiscard: onDiscard),
        ],
      ),
    );
  }
}
