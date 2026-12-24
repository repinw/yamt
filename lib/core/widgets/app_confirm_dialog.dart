import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/utils/text_measure.dart';

/// Asks a yes-no question in a dialog in the middle of the screen: [title] is
/// the question, [consequence] one sentence of what happens, [deed] the name of
/// the deed and [safe] the name of the safe choice.
///
/// Returns true when the deed button was tapped, and false on every other way
/// out: the safe button, the scrim and system back. Nothing happens then, so
/// the caller only runs its deed on true. With [destructive] the deed label
/// shows in the error colour, otherwise in the text colour.
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String deed,
  required String consequence,
  required String safe,
  bool destructive = true,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => AppConfirmDialog(
      title: title,
      deed: deed,
      consequence: consequence,
      safe: safe,
      destructive: destructive,
    ),
  );
  return confirmed ?? false;
}

/// The dialog of [showAppConfirmDialog]: the question, one sentence, and two
/// buttons of equal width, the deed on the left and the safe choice on the
/// right. With enlarged text the deed stands above it where a word would not
/// fit half the width. It has no X and no handle. The question and the
/// sentence scroll when they do not fit, for example at a large text scale;
/// the buttons stay visible.
class AppConfirmDialog extends StatelessWidget {
  /// Creates the dialog; it pops true for the deed and false for the safe
  /// choice.
  const new({
    required this.title,
    required this.deed,
    required this.consequence,
    required this.safe,
    this.destructive = true,
    super.key,
  });

  /// Key of the deed button.
  static const deedKey = Key('app_confirm_deed');

  /// Key of the safe button.
  static const safeKey = Key('app_confirm_safe');

  /// The question.
  final String title;

  /// The name of the deed.
  final String deed;

  /// One sentence of what happens when the deed is done.
  final String consequence;

  /// The name of the safe choice.
  final String safe;

  /// Whether the deed label shows in the error colour.
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Dialog(
      insetPadding: AppInsets.dialogInset,
      constraints: const BoxConstraints(
        maxWidth: AppSizes.narrowContentMaxWidth,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: title,
        child: Padding(
          padding: AppInsets.pageLarge,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(title, style: theme.textTheme.titleLarge),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        consequence,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxxl),
              _Buttons(deed: deed, safe: safe, destructive: destructive),
            ],
          ),
        ),
      ),
    );
  }
}

/// The deed and the safe choice, side by side and of equal height. With
/// enlarged text they stand one above the other where a word of a label would
/// break in half the width.
class _Buttons extends StatelessWidget {
  const new({
    required this.deed,
    required this.safe,
    required this.destructive,
  });

  final String deed;
  final String safe;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const padding = EdgeInsets.symmetric(horizontal: AppSpacing.md);
    final deedButton = FilledButton.tonal(
      key: AppConfirmDialog.deedKey,
      style: FilledButton.styleFrom(
        padding: padding,
        foregroundColor: destructive ? colors.error : colors.onSurface,
      ),
      onPressed: () => Navigator.of(context).pop(true),
      child: Text(deed, textAlign: TextAlign.center),
    );
    final safeButton = FilledButton(
      key: AppConfirmDialog.safeKey,
      style: FilledButton.styleFrom(padding: padding),
      onPressed: () => Navigator.of(context).pop(false),
      child: Text(safe, textAlign: TextAlign.center),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final textWidth =
            (constraints.maxWidth - AppSpacing.xs) / 2 - padding.horizontal;
        final isStacked =
            isLargeText(context) &&
            ![deed, safe].every(
              (label) => textFitsWholeWords(
                context,
                label,
                Theme.of(context).textTheme.labelLarge,
                maxWidth: textWidth,
                maxLines: label.split(' ').length,
              ),
            );
        if (isStacked) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xs,
            children: [deedButton, safeButton],
          );
        }
        return IntrinsicHeight(
          child: Row(
            spacing: AppSpacing.xs,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: deedButton),
              Expanded(child: safeButton),
            ],
          ),
        );
      },
    );
  }
}
