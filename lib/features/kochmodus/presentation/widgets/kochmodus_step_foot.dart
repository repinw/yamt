import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_snack_bar_floor.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The foot of a cooking step under a rule: switches, hints and the
/// buttons, stacked, above the system bar.
class KochmodusStepFoot extends StatelessWidget {
  /// Creates the foot with [children] from top to bottom.
  const new({required this.children, super.key});

  /// The content, such as "Später" above the main button.
  final List<Widget> children;

  /// The style of the main button of a step and of a cooking sheet: full
  /// width in the accent color.
  static ButtonStyle mainButtonStyle(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    return FilledButton.styleFrom(
      backgroundColor: colors.accent,
      foregroundColor: colors.onAccent,
      minimumSize: const Size.fromHeight(AppGraphit.buttonHeight),
      // Words on two or three lines keep off the edges.
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.xs,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AppSnackBarFloor(
    child: DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: FoodLabelColors.of(context).rule),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: AppInsets.page,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xs,
            children: children,
          ),
        ),
      ),
    ),
  );
}

/// "Zurück" beside the main button of a place; without [onBack] the main
/// button stands alone. A [leading] microphone stands first; where large text
/// leaves no room for the three, it stands above the two.
class KochmodusBackRow extends StatelessWidget {
  /// Creates the row of [leading], "Zurück" and [main].
  const new({
    required this.main,
    required this.onBack,
    this.backKey,
    this.leading,
    super.key,
  });

  /// The main button.
  final Widget main;

  /// Goes back one place.
  final VoidCallback? onBack;

  /// The key of "Zurück".
  final Key? backKey;

  /// What stands before "Zurück".
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final back = onBack == null
        ? null
        : OutlinedButton(
            key: backKey,
            onPressed: onBack,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, AppGraphit.buttonHeight),
            ),
            child: Text(AppLocalizations.of(context)!.kochmodusGuideBack),
          );
    final leading = this.leading;
    final widthPerTextScale =
        MediaQuery.sizeOf(context).width /
        MediaQuery.textScalerOf(context).scale(1);
    final above = widthPerTextScale < AppGraphit.oneRowFootWidth;
    final row = Row(
      spacing: AppSpacing.xs,
      children: [
        if (!above) ?leading,
        ?back,
        Expanded(child: main),
      ],
    );
    if (leading == null || !above) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [leading, row],
    );
  }
}
