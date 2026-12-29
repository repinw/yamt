import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/core/widgets/app_syllable_text.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_entry_ink_well.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_recipe_value_line.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Most lines of a Vorlage name; a longer one ends with "…" (B30).
const int _vorlageNameLines = 3;

/// A wide framed card in a row of the Kochbuch: the picture at the left with
/// the kcal of one portion in a comparison bar, at its right the name and
/// under it the macros. A tap opens it, a long press offers "Planen" and
/// "Entfernen".
///
/// It has an intrinsic height, so that the cards of a row can all be as high
/// as the highest.
class CookbookCard extends StatelessWidget {
  /// Creates the card of the recipe or Vorlage [id] with the [width].
  const new({
    required this.id,
    required this.name,
    required this.isVorlage,
    required this.picture,
    required this.values,
    required this.kcalText,
    required this.width,
    required this.pictureWidth,
    required this.onOpen,
    required this.onRemove,
    required this.onPlan,
    super.key,
  });

  /// Key of the card of the recipe or Vorlage [id].
  static ValueKey<String> cardKey(String id) =>
      ValueKey<String>('cookbook-card-$id');

  /// Key of the picture on the card of [id].
  static ValueKey<String> pictureKey(String id) =>
      ValueKey<String>('cookbook-card-picture-$id');

  /// The id of the recipe or Vorlage.
  final String id;

  /// Its name.
  final String name;

  /// Whether it is a Vorlage, whose name is cut after three lines.
  final bool isVorlage;

  /// Its picture, without corners and hairline of its own; with the kcal bar
  /// under it, it fills the left edge over the full height of the card.
  final Widget picture;

  /// What one portion holds; `null` when nothing is known.
  final NutritionFacts? values;

  /// The text of the kcal bar; `null` without a bar.
  final String? kcalText;

  /// The width of the card.
  final double width;

  /// Width of the picture with its kcal bar, one for the whole row.
  final double pictureWidth;

  /// Opens the recipe or Vorlage.
  final VoidCallback onOpen;

  /// Removes it.
  final VoidCallback onRemove;

  /// Plans it; `null` while it cannot be planned.
  final VoidCallback? onPlan;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final nameStyle = Theme.of(context).textTheme.titleSmall
        ?.copyWith(color: colors.ink);
    final textWidth = width - pictureWidth - 2 * AppSpacing.xs;

    return CookbookEntryInkWell(
      onOpen: onOpen,
      onRemove: onRemove,
      onPlan: onPlan,
      surface: (
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: colors.rule),
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
      child: SizedBox(
        width: width,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              key: pictureKey(id),
              width: pictureWidth,
              // The picture takes the height of the card and gives it none:
              // a positioned child stays out of the card's intrinsic height.
              child: Stack(
                children: [
                  Positioned.fill(
                    child: AppKcalPicture.fillsFrame(
                      picture: picture,
                      kcal: kcalText,
                      reference: AppLocalizations.of(context)!.commonPerPortion,
                      width: pictureWidth,
                      barHeight: AppGraphit.cookbookCardBarHeight,
                      readsKcal: false,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  spacing: AppSpacing.tight,
                  children: [
                    if (isVorlage)
                      Text(
                        name,
                        maxLines: _vorlageNameLines,
                        overflow: TextOverflow.ellipsis,
                        style: nameStyle,
                      )
                    else
                      AppSyllableText(name, style: nameStyle, width: textWidth),
                    CookbookRecipeValueLine(values: values, kcalText: kcalText),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
