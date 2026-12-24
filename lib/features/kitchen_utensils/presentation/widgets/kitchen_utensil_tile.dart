import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/constants/app_utensil_constants.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/kitchen_utensils/application/'
    'kitchen_utensil_image_url_provider.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensil_pot_placeholder.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// A utensil as a tile without a frame: its photo as a square across the
/// tile, under it its whole name and its empty weight.
class KitchenUtensilTile extends ConsumerWidget {
  /// Creates the tile of [utensil].
  const new({
    required this.utensil,
    required this.onTap,
    this.selected,
    this.nameScaler,
    super.key,
  });

  /// Key of the square with the photo or the pot.
  static const squareKey = ValueKey<String>('kitchen_utensil_tile_square');

  /// The utensil.
  final KitchenUtensil utensil;

  /// Called on tap.
  final VoidCallback onTap;

  /// Whether the utensil is chosen, or null on a tile that cannot be chosen.
  final bool? selected;

  /// The scale of the name from [nameScalerFor]; null keeps the phone's.
  final TextScaler? nameScaler;

  /// Whether every word of the names and every weight of [utensils] fits
  /// whole on one line of a tile [width] wide.
  static bool wordsFit(
    BuildContext context,
    List<KitchenUtensil> utensils,
    double width,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final weightStyle = _weightStyle(context);
    return _widestNameWord(context, utensils) <= width &&
        utensils.every(
          (utensil) =>
              measureTextWidth(
                context,
                l10n.kitchenUtensilWeightValue(utensil.weightGrams),
                weightStyle,
              ) <=
              width,
        );
  }

  /// The one scale for the names of [utensils] at which no word of them
  /// breaks on tiles [width] wide, or null when they all fit as they are.
  static TextScaler? nameScalerFor(
    BuildContext context,
    List<KitchenUtensil> utensils,
    double width,
  ) {
    final widest = _widestNameWord(context, utensils);
    if (widest <= width) return null;

    final size = _nameStyle(context).fontSize!;
    final current = MediaQuery.textScalerOf(context).scale(size) / size;
    // A point to spare for rounding in the layout of the text.
    return TextScaler.linear(current * (width - 1) / widest);
  }

  static double _widestNameWord(
    BuildContext context,
    List<KitchenUtensil> utensils,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final style = _nameStyle(context);
    return utensils
        .expand(
          (utensil) => (utensil.name ?? l10n.kitchenUtensilUnnamedLabel).split(
            RegExp(r'\s+'),
          ),
        )
        .fold(
          0,
          (widest, word) =>
              math.max(widest, measureTextWidth(context, word, style)),
        );
  }

  // No letter spacing, so that the width of a word follows its scale.
  static TextStyle _nameStyle(BuildContext context) => Theme.of(context)
      .textTheme
      .titleSmall!
      .copyWith(
        color: Theme.of(context).colorScheme.onSurface,
        letterSpacing: 0,
      );

  static TextStyle _weightStyle(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium!
          .copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final path = utensil.imageStoragePath;
    final imageUrl = path == null
        ? null
        : ref.watch(kitchenUtensilImageUrlProvider(path)).asData?.value;
    final radius = BorderRadius.circular(AppRadius.md);

    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          type: MaterialType.transparency,
          child: AppInkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  key: squareKey,
                  aspectRatio: 1,
                  child: _Square(
                    imageUrl: imageUrl,
                    selected: selected,
                    radius: radius,
                  ),
                ),
                const SizedBox(height: AppSpacing.tight),
                // Names break only between words.
                Text(
                  utensil.name ?? l10n.kitchenUtensilUnnamedLabel,
                  textScaler: nameScaler,
                  style: _nameStyle(context),
                ),
                const SizedBox(height: AppSpacing.xxs),
                // The number and its unit stay on one line; a weight too
                // wide for the tile gets smaller.
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      l10n.kitchenUtensilWeightValue(utensil.weightGrams),
                      softWrap: false,
                      style: _weightStyle(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The photo of a tile, or the pot, and on it the mark of a choice.
class _Square extends StatelessWidget {
  const new({
    required this.imageUrl,
    required this.selected,
    required this.radius,
  });

  final String? imageUrl;
  final bool? selected;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final imageUrl = this.imageUrl;
    final selected = this.selected;
    const placeholder = KitchenUtensilPotPlaceholder();

    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: radius,
          child: imageUrl == null
              ? placeholder
              : AppCachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.cover,
                  placeholderBuilder: (_) => placeholder,
                  errorBuilder: (_, _, _) => placeholder,
                ),
        ),
        if (selected ?? false)
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: colors.onSurface,
                width: AppSizes.selectedBorder,
              ),
            ),
          ),
        if (selected != null)
          Positioned(
            top: AppSpacing.xs,
            right: AppSpacing.xs,
            child: _ChoiceMark(chosen: selected),
          ),
      ],
    );
  }
}

/// The circle on the photo of a tile that can be chosen, on its own disc so
/// that it shows on any photo.
class _ChoiceMark extends StatelessWidget {
  const new({required this.chosen});

  final bool chosen;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(color: colors.surface, shape: BoxShape.circle),
      child: Icon(
        chosen
            ? Icons.check_circle_rounded
            : Icons.radio_button_unchecked_rounded,
        size: AppUtensil.choiceMark,
        color: colors.onSurface,
      ),
    );
  }
}
