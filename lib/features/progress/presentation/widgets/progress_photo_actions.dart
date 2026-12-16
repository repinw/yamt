import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The buttons below the photos. The add button joins "all photos" and
/// "compare" in one row while both labels fit on one line; otherwise it sits
/// alone below them, so no label breaks inside a word.
class ProgressPhotoActions extends StatelessWidget {
  /// Creates the buttons.
  const new({required this.onCompare, required this.add, super.key});

  /// Key of the button that opens all photos.
  static const allKey = ValueKey<String>('progress-photos-all');

  /// Key of the button that opens the comparison.
  static const compareKey = ValueKey<String>('progress-photos-compare');

  /// Opens the comparison, or null while it has no two photos to compare.
  final VoidCallback? onCompare;

  /// The add button, or null where no photo can be added.
  final Widget? add;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final buttons = [
      Expanded(
        child: OutlinedButton(
          key: allKey,
          onPressed: () =>
              unawaited(context.push(AppRoutes.homeProgressPhotos)),
          child: Text(l10n.progressPhotosAll),
        ),
      ),
      Expanded(
        child: FilledButton(
          key: compareKey,
          onPressed: onCompare,
          child: Text(l10n.progressPhotosCompare),
        ),
      ),
    ];
    final add = this.add;
    if (add == null) {
      return Row(spacing: AppSpacing.xs, children: buttons);
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final buttonWidth =
            (constraints.maxWidth - AppSizes.minTapTarget - 2 * AppSpacing.xs) /
            2;
        final fits =
            _labelFits(
              context,
              OutlinedButtonTheme.of(context).style,
              l10n.progressPhotosAll,
              buttonWidth,
            ) &&
            _labelFits(
              context,
              FilledButtonTheme.of(context).style,
              l10n.progressPhotosCompare,
              buttonWidth,
            );
        if (fits) {
          return Row(spacing: AppSpacing.xs, children: [...buttons, add]);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: AppSpacing.xs,
          children: [
            Row(spacing: AppSpacing.xs, children: buttons),
            add,
          ],
        );
      },
    );
  }
}

/// Whether [label] fits on one line in a button of [buttonWidth] with the
/// text style and padding of [style].
bool _labelFits(
  BuildContext context,
  ButtonStyle? style,
  String label,
  double buttonWidth,
) {
  final painter = TextPainter(
    text: TextSpan(
      text: label,
      style: DefaultTextStyle.of(context).style
          .merge(style?.textStyle?.resolve({})),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final labelWidth = painter.width;
  painter.dispose();
  final padding = style?.padding?.resolve({})?.horizontal ?? 0;
  return labelWidth <= buttonWidth - padding;
}
