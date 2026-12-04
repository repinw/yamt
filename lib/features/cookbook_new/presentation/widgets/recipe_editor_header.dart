import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'portion_stepper.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_question.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The first two questions of the recipe editor: "Wie heißt dein Gericht?"
/// with the name field, which [namePhoto] may stand beside, and "Für wie
/// viele Portionen?" with the stepper.
class RecipeEditorHeader extends StatelessWidget {
  /// Creates the header.
  const new({
    required this.nameController,
    required this.onNameChanged,
    required this.portions,
    required this.onPortionsChanged,
    this.namePhoto,
    this.autofocus = false,
    super.key,
  });

  /// Key of the name field.
  static const nameKey = ValueKey<String>('recipe-editor-name');

  /// Key of the portion count.
  static const portionsKey = ValueKey<String>('recipe-editor-portions');

  /// Key of the button that adds a portion.
  static const morePortionsKey = ValueKey<String>('recipe-editor-more');

  /// Holds the typed name.
  final TextEditingController nameController;

  /// Called when the cook edits the name.
  final ValueChanged<String> onNameChanged;

  /// The portion count.
  final int portions;

  /// Called with the new portion count.
  final ValueChanged<int> onPortionsChanged;

  /// The photo button beside the name field; `null` for none.
  final Widget? namePhoto;

  /// Whether the name field takes the focus when it shows.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final namePhoto = this.namePhoto;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        RecipeQuestion(text: l10n.cookbookGuidedNameQuestion),
        Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(
              // A long name wraps to three lines, then scrolls.
              child: TextField(
                key: nameKey,
                controller: nameController,
                onChanged: onNameChanged,
                autofocus: autofocus,
                minLines: 1,
                maxLines: 3,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.done,
                textCapitalization: TextCapitalization.sentences,
                style: textTheme.bodyLarge?.copyWith(color: colors.ink),
                decoration: InputDecoration(
                  hintText: l10n.cookbookGuidedNameHint,
                  hintMaxLines: 3,
                ),
              ),
            ),
            ?namePhoto,
          ],
        ),
        Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(
              child: Text(
                l10n.cookbookGuidedPortionsQuestion,
                style: textTheme.titleMedium?.copyWith(
                  color: colors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            PortionStepper(
              count: portions,
              onChanged: onPortionsChanged,
              lessTooltip: l10n.cookFewer,
              moreTooltip: l10n.cookMore,
              countKey: portionsKey,
              moreKey: morePortionsKey,
            ),
          ],
        ),
      ],
    );
  }
}
