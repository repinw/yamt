import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_head.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_head_picture.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The picture of an eat page head, and right of it the name with the small
/// line under it.
class EatHeadTitle extends StatelessWidget {
  /// Creates the row of [head].
  const new({
    required this.head,
    required this.kcal,
    this.pictureKey,
    super.key,
  });

  /// The head.
  final EatHead head;

  /// The kcal of the strip under the picture, or null where none shows.
  final String? kcal;

  /// Key of the picture piece, by which the page finds its strip.
  final Key? pictureKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final small = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(fontSize: AppFoodLabel.headSmallText, color: colors.muted);
    final brand = head.brand?.trim();
    final caption = head.caption;
    final line = switch ((
      brand == null || brand.isEmpty ? null : brand,
      caption == null ? null : keepNumbersWithUnits(caption),
    )) {
      (final brand?, final caption?) => l10n.eatPageHeadLine(brand, caption),
      (final brand, final caption) => brand ?? caption,
    };
    final name = keepNumbersWithUnits(head.name);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xxl,
        AppFoodLabel.headPictureTop,
        AppSpacing.xxl,
        0,
      ),
      child: Row(
        spacing: AppFoodLabel.headGap,
        children: [
          KeyedSubtree(
            key: pictureKey,
            child: EatHeadPicture(head: head, kcal: kcal),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.tight,
                children: [
                  if (head.overline case final text?) Text(text, style: small),
                  Text(
                    name,
                    key: const Key('eat_head_name'),
                    style: _nameStyle(context, name, constraints.maxWidth),
                  ),
                  if (line != null)
                    Text(line, key: const Key('eat_head_line'), style: small),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The large name, smaller when it takes many lines, and smaller still
  /// until its longest word fits: a word is never split.
  TextStyle _nameStyle(BuildContext context, String name, double width) {
    final style = Theme.of(context).textTheme.headlineSmall!.copyWith(
      fontSize: AppFoodLabel.headName,
      height: AppFoodLabel.headNameLineHeight,
      color: FoodLabelColors.of(context).ink,
    );
    if (textFitsWholeWords(
      context,
      name,
      style,
      maxWidth: width,
      maxLines: AppFoodLabel.headNameLines,
    )) {
      return style;
    }
    final smaller = style.copyWith(fontSize: AppFoodLabel.headNameLong);
    final widest = measureWidestWord(context, name, smaller);
    if (widest <= width) return smaller;
    // A little less than the exact share, since text does not scale exactly
    // with its size.
    final size = (AppFoodLabel.headNameLong * width / widest).floorToDouble();
    return smaller.copyWith(fontSize: math.max(1, size));
  }
}
