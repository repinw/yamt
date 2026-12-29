import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The buttons "Vergleichen" and "Foto hinzufügen" below the photos. They
/// share a row while both labels fit on one line; otherwise the second one
/// goes below, so no label breaks inside a word.
class ProgressPhotoActions extends StatelessWidget {
  /// Creates the buttons.
  const new({required this.onCompare, required this.onAdd, super.key});

  /// Key of the button that opens the comparison.
  static const compareKey = ValueKey<String>('progress-photos-compare');

  /// Key of the button that adds a photo.
  static const addKey = ValueKey<String>('progress-photos-add');

  /// Opens the comparison, or null while it has no two photos to compare.
  final VoidCallback? onCompare;

  /// Adds a photo, or null where none can be added.
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final compare = FilledButton(
      key: compareKey,
      onPressed: onCompare,
      child: Text(l10n.progressPhotosCompare, textAlign: TextAlign.center),
    );
    final onAdd = this.onAdd;
    if (onAdd == null) return compare;
    final add = OutlinedButton(
      key: addKey,
      onPressed: onAdd,
      child: Text(l10n.progressPhotosAdd, textAlign: TextAlign.center),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - AppSpacing.xs) / 2;
        bool fits(ButtonStyle? style, String label) =>
            measureTextWidth(context, label, style?.textStyle?.resolve({})) <=
            width - (style?.padding?.resolve({})?.horizontal ?? 0);
        final isOneRow =
            fits(
              FilledButtonTheme.of(context).style,
              l10n.progressPhotosCompare,
            ) &&
            fits(OutlinedButtonTheme.of(context).style, l10n.progressPhotosAdd);
        return Flex(
          direction: isOneRow ? Axis.horizontal : Axis.vertical,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: isOneRow
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [
            for (final button in [compare, add])
              if (isOneRow) Expanded(child: button) else button,
          ],
        );
      },
    );
  }
}
