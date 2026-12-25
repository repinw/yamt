import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_portions_row.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_version_button.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The version button at the left and the [portions] stepper at the right in
/// one row. A name too long for that puts the stepper below, still at the
/// right. While "Wie letztes Mal" shows, the button has a line of its own, and
/// below it stand "Als Fassung merken" at the left and the stepper at the
/// right.
class RecipeVersionRow extends StatelessWidget {
  /// Creates the row for the Fassung [name].
  const new({
    required this.name,
    required this.onPressed,
    required this.portions,
    this.onKeep,
    super.key,
  });

  /// Key of "Als Fassung merken".
  static const keepKey = ValueKey<String>('recipe-keep-version');

  /// The shown Fassung.
  final String name;

  /// Opens the menu; `null` while a cooking runs.
  final VoidCallback? onPressed;

  /// The stepper of the portions.
  final RecipePortionsRow portions;

  /// Keeps "Wie letztes Mal" as a Fassung; `null` hides the button.
  final VoidCallback? onKeep;

  @override
  Widget build(BuildContext context) {
    final button = RecipeVersionButton(name: name, onPressed: onPressed);
    final onKeep = this.onKeep;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            RecipeVersionButton.widthIn(
              context,
              name,
              opensMenu: onPressed != null,
            ) +
            AppSpacing.md +
            portions.widthIn(context);
        if (onKeep == null && width <= constraints.maxWidth) {
          return Row(
            spacing: AppSpacing.md,
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: button,
                ),
              ),
              portions,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [
            Align(alignment: AlignmentDirectional.centerStart, child: button),
            if (onKeep == null)
              Align(alignment: AlignmentDirectional.centerEnd, child: portions)
            else
              _keepLine(context, onKeep, constraints.maxWidth),
          ],
        );
      },
    );
  }

  // "Als Fassung merken" and the stepper on one line; only a text so large
  // that a word of it has no room there puts the stepper below.
  Widget _keepLine(BuildContext context, VoidCallback onKeep, double width) {
    final label = AppLocalizations.of(context)!.recipeVersionKeepAsVersion;
    final keep = Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        key: keepKey,
        onPressed: onKeep,
        // Its text starts where the version button does.
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        ),
        child: Text(label),
      ),
    );
    final fits = textFitsWholeWords(
      context,
      label,
      Theme.of(context).textTheme.labelLarge,
      maxWidth: width - AppSpacing.xs - portions.widthIn(context),
      maxLines: label.split(' ').length,
    );
    if (fits) {
      return Row(
        spacing: AppSpacing.xs,
        children: [
          Expanded(child: keep),
          portions,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        keep,
        Align(alignment: AlignmentDirectional.centerEnd, child: portions),
      ],
    );
  }
}
