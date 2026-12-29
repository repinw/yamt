import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_bottom_frame.dart';
import 'package:yamt/core/widgets/app_snack_bar_floor.dart';

/// The card of the app's snack bar: a round [picture], or [icon], in a ring,
/// [message] with [detail] below it, and an optional action, under a handle
/// that shows it can be swiped down.
class AppSnackBarCard extends StatelessWidget {
  /// Creates the card.
  const new({
    required this.message,
    required this.icon,
    required this.ring,
    this.detail,
    this.picture,
    this.actionLabel,
    this.onAction,
    this.wrapText,
    this.dock,
    super.key,
  });

  /// Key of the handle at the top edge.
  static const handleKey = Key('app_snack_bar_handle');

  /// Key of the action button.
  static const actionKey = Key('app_snack_bar_action');

  /// The text.
  final String message;

  /// A muted line below the text, such as the amount of a food.
  final String? detail;

  /// The icon without a [picture].
  final IconData icon;

  /// The color of the ring and of the icon in it.
  final Color ring;

  /// The picture of the food the message is about.
  final Widget? picture;

  /// Label of the action, if any.
  final String? actionLabel;

  /// Called when the user taps the action.
  final VoidCallback? onAction;

  /// Wraps the text, for example to give it its own tap in a preview.
  final Widget Function(Widget text)? wrapText;

  /// What the card grows out of. It is then solid, in the colour of that bar,
  /// and open at the bottom. Without one it floats and lets the page shine
  /// through.
  final AppSnackBarDock? dock;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final dock = this.dock;
    const corner = Radius.circular(AppSizes.snackBarRadius);
    final radius = dock == null
        ? const BorderRadius.all(corner)
        : const BorderRadius.vertical(top: corner);
    final content = Material(
      color: dock == null
          ? colors.tile.withValues(alpha: AppOpacities.snackBarSurface)
          : dock.surface ?? colors.tile,
      child: Padding(
        padding: EdgeInsets.only(bottom: dock?.inset ?? 0),
        child: _content(context, colors),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: appBottomShadow(context),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: dock == null
            ? BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: AppSizes.snackBarBlur,
                  sigmaY: AppSizes.snackBarBlur,
                ),
                child: content,
              )
            : content,
      ),
    );
  }

  Widget _content(BuildContext context, FoodLabelColors colors) {
    final textTheme = Theme.of(context).textTheme;
    final wrap = wrapText ?? (text) => text;
    final detail = this.detail;
    final actionLabel = this.actionLabel;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        wrap(
          Text(
            message,
            style: textTheme.titleSmall?.copyWith(color: colors.ink),
          ),
        ),
        if (detail != null)
          Text(
            detail,
            style: textTheme.bodySmall?.copyWith(color: colors.muted),
          ),
      ],
    );
    final action = actionLabel == null
        ? null
        : FilledButton(
            key: actionKey,
            style: FilledButton.styleFrom(
              backgroundColor: colors.accent,
              foregroundColor: colors.onAccent,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              shape: const StadiumBorder(),
            ),
            onPressed: onAction,
            child: Text(actionLabel),
          );
    // Beside large text the button would leave no room for the words.
    final isBelow =
        action != null &&
        MediaQuery.textScalerOf(context).scale(1) >
            AppSizes.snackBarBesideMaxTextScale;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xs,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.tight,
        children: [
          Center(
            child: DecoratedBox(
              key: handleKey,
              decoration: BoxDecoration(
                color: colors.ink.withValues(
                  alpha: AppOpacities.snackBarHandle,
                ),
                borderRadius: BorderRadius.circular(AppRadius.xs),
              ),
              child: const SizedBox(
                width: AppSizes.snackBarHandleWidth,
                height: AppSizes.snackBarHandleHeight,
              ),
            ),
          ),
          Row(
            spacing: AppSpacing.md,
            children: [
              _Lead(icon: icon, ring: ring, picture: picture),
              Expanded(child: text),
              if (!isBelow) ?action,
            ],
          ),
          if (isBelow)
            Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.tight,
                top: AppSpacing.tight,
              ),
              child: action,
            ),
        ],
      ),
    );
  }
}

/// The picture or the icon in its ring.
class _Lead extends StatelessWidget {
  const new({required this.icon, required this.ring, required this.picture});

  final IconData icon;
  final Color ring;
  final Widget? picture;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: ring, width: AppSizes.snackBarRing),
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xxs),
      child: SizedBox.square(
        dimension: AppSizes.snackBarPicture,
        child: picture == null
            ? Icon(icon, color: ring, size: AppSizes.snackBarIcon)
            : ClipOval(child: picture),
      ),
    ),
  );
}
