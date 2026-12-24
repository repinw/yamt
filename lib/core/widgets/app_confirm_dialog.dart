import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/utils/text_measure.dart';

/// Asks a yes-no question in a dialog in the middle of the screen: [title] is
/// the question, [consequence] an optional sentence of what happens, [deed] the
/// name of the deed and [safe] the name of the safe choice.
///
/// Returns true when the deed button was tapped, and false on every other way
/// out: the safe button, the scrim and system back. Nothing happens then, so
/// the caller only runs its deed on true. With [destructive] the deed label
/// shows in the error colour, otherwise in the text colour. A [header] stands
/// above the question. With [isDeedMain] the two buttons swap their look and
/// their side, see [AppConfirmDialog].
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String deed,
  required String safe,
  String? consequence,
  bool destructive = true,
  Widget? header,
  bool isDeedMain = false,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => AppConfirmDialog(
      title: title,
      deed: deed,
      consequence: consequence,
      safe: safe,
      destructive: destructive,
      header: header,
      isDeedMain: isDeedMain,
    ),
  );
  return confirmed ?? false;
}

/// The dialog of [showAppConfirmDialog]: the question, one sentence, and two
/// buttons of equal width, the deed on the left and the safe choice on the
/// right. The safe choice is filled, the deed grey. With [isDeedMain] the deed
/// is filled and stands on the right, only for the question of "Produkt
/// ersetzen" (C10, its exception). With enlarged text the deed stands above
/// the other button where a word would not fit half the width. It has no X and
/// no handle. The header, the question and the sentence scroll when they do not
/// fit, for example at a large text scale; the buttons stay visible.
class AppConfirmDialog extends StatelessWidget {
  /// Creates the dialog; it pops true for the deed and false for the safe
  /// choice.
  const new({
    required this.title,
    required this.deed,
    required this.safe,
    this.consequence,
    this.destructive = true,
    this.header,
    this.isDeedMain = false,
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

  /// One sentence of what happens when the deed is done, or null when the
  /// question says it all.
  final String? consequence;

  /// The name of the safe choice.
  final String safe;

  /// Whether the deed label shows in the error colour.
  final bool destructive;

  /// What stands above the question, if anything.
  final Widget? header;

  /// Whether the deed is the main button: filled, without the error colour,
  /// and on the right.
  final bool isDeedMain;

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
                      if (header case final header?) ...[
                        header,
                        const SizedBox(height: AppSpacing.md),
                      ],
                      Text(title, style: theme.textTheme.titleLarge),
                      if (consequence case final consequence?) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          consequence,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxxl),
              _Buttons(
                deed: deed,
                safe: safe,
                destructive: destructive,
                isDeedMain: isDeedMain,
              ),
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
    required this.isDeedMain,
  });

  final String deed;
  final String safe;
  final bool destructive;
  final bool isDeedMain;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const padding = EdgeInsets.symmetric(horizontal: AppSpacing.md);
    final greyText = destructive && !isDeedMain
        ? colors.error
        : colors.onSurface;
    final deedButton = (isDeedMain ? FilledButton.new : FilledButton.tonal)(
      key: AppConfirmDialog.deedKey,
      style: FilledButton.styleFrom(
        padding: padding,
        foregroundColor: isDeedMain ? null : greyText,
      ),
      onPressed: () => Navigator.of(context).pop(true),
      child: Text(deed, textAlign: TextAlign.center),
    );
    final safeButton = (isDeedMain ? FilledButton.tonal : FilledButton.new)(
      key: AppConfirmDialog.safeKey,
      style: FilledButton.styleFrom(
        padding: padding,
        foregroundColor: isDeedMain ? greyText : null,
      ),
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
        // The main button is the right one.
        final sideBySide = isDeedMain
            ? [safeButton, deedButton]
            : [deedButton, safeButton];
        return IntrinsicHeight(
          child: Row(
            spacing: AppSpacing.xs,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final button in sideBySide) Expanded(child: button),
            ],
          ),
        );
      },
    );
  }
}
