import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/widgets/app_item_icon_button.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_corner_name_style.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_corner_picture.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_image_tile.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_top_row_layout.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The top row of an eat page as [EatPageHeader] places it in the corner
/// layout: close, the day and meal control, and "Planen".
typedef EatPageTopRow = ({Widget close, Widget when, Widget? plan});

/// Head of the eat page: a tilted image tile, the brand, the name and a
/// short caption.
///
/// With a [topRow] it is the whole head of the page instead: the top row,
/// the picture flush in the top right corner, the large name beside it and
/// one small line with the brand and the caption under it.
class EatPageHeader extends StatelessWidget {
  /// Creates the header.
  const new({
    required this.title,
    this.brand,
    this.caption,
    this.imageUrl,
    this.imageBytes,
    this.collageImageUrls = const <String?>[],
    this.imageKey,
    this.fallbackKey,
    this.heroTag,
    this.fallbackLetter,
    this.icon,
    this.canChangeIcon = false,
    this.topRow,
    this.overline,
    super.key,
  });

  /// Small line above the name in the corner layout that is no brand, such as
  /// "AI estimate"; it does not join the line under the name.
  final String? overline;

  /// Whether a tap on a picture without a photo opens "Icon ändern" for
  /// [title].
  final bool canChangeIcon;

  /// Food name.
  final String title;

  /// Brand, shown small above the name.
  final String? brand;

  /// Line under the name, such as the stock.
  final String? caption;

  /// Image address.
  final String? imageUrl;

  /// Local image.
  final Uint8List? imageBytes;

  /// Product images of several foods, shown without an own image.
  final List<String?> collageImageUrls;

  /// Key of the image tile.
  final Key? imageKey;

  /// Key of the placeholder icon shown without an image.
  final Key? fallbackKey;

  /// Hero tag of the image tile, so an image from the page below flies
  /// into it. No hero without a tag.
  final Object? heroTag;

  /// Letter shown without an image instead of the fallback icon; the Vorrat
  /// rows show the same letter, so a hero flight does not switch it.
  final String? fallbackLetter;

  /// Name of the drawn icon, shown in place of the letter; the Vorrat rows
  /// show the same one.
  final String? icon;

  /// The top row of the page, which the corner layout places.
  final EatPageTopRow? topRow;

  @override
  Widget build(BuildContext context) {
    final brandText = switch (brand?.trim()) {
      final text? when text.isNotEmpty => text,
      _ => null,
    };
    return switch (topRow) {
      final row? => _corner(context, row, brandText),
      null => _beside(context, brandText),
    };
  }

  /// [child] with the hero flight and "Icon ändern".
  Widget _interactive(Widget child) {
    var picture = switch (heroTag) {
      final tag? => Hero(tag: tag, child: child),
      null => child,
    };
    if (canChangeIcon && imageBytes == null) {
      picture = AppItemIconButton(
        name: title,
        icon: icon,
        imageUrl: imageUrl,
        child: picture,
      );
    }
    return picture;
  }

  Widget _name(BuildContext context, TextStyle? style) => Text(
    keepNumbersWithUnits(title),
    style: style?.copyWith(color: FoodLabelColors.of(context).ink, height: 1),
  );

  Widget _small(BuildContext context, String text) => Text(
    text,
    style: Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: FoodLabelColors.of(context).muted),
  );

  Widget _corner(BuildContext context, EatPageTopRow row, String? brandText) {
    final l10n = AppLocalizations.of(context)!;
    final inset = MediaQuery.paddingOf(context).top;
    final line = switch ((brandText, caption)) {
      (final brand?, final caption?) => l10n.eatPageHeadLine(brand, caption),
      (final brand, final caption) => brand ?? caption,
    };
    final topRow = Padding(
      // "Planen" stands at the right end, over the picture, and moves under
      // the pill when both do not fit.
      padding: const EdgeInsets.only(left: AppSpacing.xs, right: AppSpacing.md),
      child: EatTopRowLayout(
        close: row.close,
        when: row.when,
        plan: row.plan,
        whenAtStart: true,
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.min(
          constraints.maxWidth * AppFoodLabel.cornerPictureShare,
          AppFoodLabel.cornerPicture,
        );
        final beside =
            constraints.maxWidth - AppSpacing.xxl - side - AppSpacing.xs;
        final (:style, :isBelow) = eatCornerNameStyle(
          context,
          keepNumbersWithUnits(title),
          beside: beside,
          full: constraints.maxWidth - 2 * AppSpacing.xxl,
        );
        final name = Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.xxl,
            right: isBelow ? AppSpacing.xxl : side + AppSpacing.xs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              if (overline case final text?) _small(context, text),
              _name(context, style),
              if (line != null) _small(context, line),
            ],
          ),
        );
        return Stack(
          children: [
            Positioned(
              top: 0,
              right: 0,
              width: side,
              height: side,
              child: _interactive(
                EatCornerPicture(
                  key: imageKey,
                  name: fallbackLetter ?? title,
                  size: side,
                  // Below the close button, the pill and "Planen".
                  clearance: inset + AppSpacing.xs + kMinInteractiveDimension,
                  imageUrl: imageUrl,
                  imageBytes: imageBytes,
                  collageImageUrls: collageImageUrls,
                  fallbackKey: fallbackKey,
                  icon: icon,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(minHeight: side),
                  child: Padding(
                    padding: EdgeInsets.only(top: inset + AppSpacing.xs),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.md,
                      children: [topRow, if (!isBelow) name],
                    ),
                  ),
                ),
                if (isBelow) name,
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _beside(BuildContext context, String? brandText) {
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Row(
      spacing: AppSpacing.xl,
      children: [
        _interactive(
          EatImageTile(
            key: imageKey,
            imageUrl: imageUrl,
            imageBytes: imageBytes,
            collageImageUrls: collageImageUrls,
            fallbackKey: fallbackKey,
            fallbackLetter: fallbackLetter,
            icon: icon,
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              if (brandText != null)
                Text(
                  brandText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(color: colors.muted),
                ),
              _name(context, textTheme.displaySmall),
              if (caption case final text?) _small(context, text),
            ],
          ),
        ),
      ],
    );
  }
}
