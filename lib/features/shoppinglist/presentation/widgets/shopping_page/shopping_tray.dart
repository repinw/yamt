import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_tray_sizing.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Height of the tray when only the handle and the input show.
double shoppingTrayCompactHeight(BuildContext context) =>
    AppShopping.trayHandleHeight +
    math.max(
      AppShopping.trayFieldHeight,
      AppSpacing.md * 2 +
          MediaQuery.textScalerOf(context)
              .scale(AppShopping.trayFieldLineHeight),
    ) +
    AppSpacing.md +
    MediaQuery.paddingOf(context).bottom;

/// The frame of the tray at the foot of "Zuhause": the handle, the [input],
/// under it the [heading] and the [content], which are not there while the
/// tray is compact.
class ShoppingTray extends StatelessWidget {
  /// Creates the frame.
  const new({
    required this.size,
    required this.input,
    required this.heading,
    required this.content,
    required this.leastContentHeight,
    required this.onPull,
    required this.onPullEnd,
    required this.onToggleSize,
    super.key,
  });

  /// How far the tray is pulled up.
  final ShoppingTraySize size;

  /// The input and the button beside it.
  final Widget input;

  /// The words, or the line about what is typed.
  final Widget heading;

  /// The tiles.
  final Widget content;

  /// Height the content keeps when the tray is lower: its foot is cut off.
  final double leastContentHeight;

  /// Called with how far the finger moved down, less than zero for up.
  final ValueChanged<double> onPull;

  /// Called with the speed at the end of a pull, less than zero for up.
  final ValueChanged<double> onPullEnd;

  /// Called on a tap on the handle.
  final VoidCallback onToggleSize;

  @override
  Widget build(BuildContext context) => Material(
    key: ShoppingListPageKeys.tray,
    color: Theme.of(context).colorScheme.surfaceContainerLow,
    borderRadius: const BorderRadius.vertical(
      top: Radius.circular(AppRadius.xl),
    ),
    clipBehavior: Clip.antiAlias,
    child: LayoutBuilder(
      builder: (context, box) {
        final height = math.max(box.maxHeight, leastContentHeight);
        final reveal =
            ((box.maxHeight - shoppingTrayCompactHeight(context)) /
                    AppShopping.trayRevealHeight)
                .clamp(0, 1)
                .toDouble();
        return OverflowBox(
          alignment: Alignment.topCenter,
          minHeight: height,
          maxHeight: height,
          child: _content(context, reveal),
        );
      },
    ),
  );

  Widget _content(BuildContext context, double reveal) {
    // Rounding leaves a trace of room at the compact height.
    final isShown = reveal > 0.01;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragUpdate: (drag) => onPull(drag.delta.dy),
          onVerticalDragEnd: (drag) => onPullEnd(drag.primaryVelocity ?? 0),
          onVerticalDragCancel: () => onPullEnd(0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _handle(context),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                child: input,
              ),
              if (isShown)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xxl,
                  ),
                  child: Opacity(opacity: reveal, child: heading),
                ),
            ],
          ),
        ),
        if (isShown)
          Expanded(
            child: Opacity(opacity: reveal, child: content),
          ),
      ],
    );
  }

  Widget _handle(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label: switch (size) {
        ShoppingTraySize.compact => l10n.shoppingTrayExpand,
        ShoppingTraySize.normal => l10n.shoppingTrayEnlarge,
        ShoppingTraySize.large => l10n.shoppingTrayShrink,
      },
      child: GestureDetector(
        key: ShoppingListPageKeys.trayHandle,
        behavior: HitTestBehavior.opaque,
        onTap: onToggleSize,
        child: SizedBox(
          height: AppShopping.trayHandleHeight,
          child: Center(
            child: Container(
              width: AppShopping.trayHandleBarWidth,
              height: AppShopping.trayHandleBarHeight,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onSurfaceVariant
                    .withValues(alpha: AppShopping.trayHandleOpacity),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
