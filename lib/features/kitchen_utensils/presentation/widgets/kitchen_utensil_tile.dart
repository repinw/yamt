import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/core/widgets/whole_words.dart';
import 'package:yamt/features/kitchen_utensils/application/'
    'kitchen_utensil_image_url_provider.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensil_pot_placeholder.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// A utensil as a tile: its photo as a square across the tile, under it its
/// whole name and its empty weight.
class KitchenUtensilTile extends ConsumerWidget {
  /// Creates the tile of [utensil].
  const new({
    required this.utensil,
    required this.onTap,
    this.selected,
    super.key,
  });

  /// The utensil.
  final KitchenUtensil utensil;

  /// Called on tap.
  final VoidCallback onTap;

  /// Whether the utensil is chosen, or null on a tile that cannot be chosen.
  final bool? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final path = utensil.imageStoragePath;
    final imageUrl = path == null
        ? null
        : ref.watch(kitchenUtensilImageUrlProvider(path)).asData?.value;
    final selected = this.selected;
    final chosen = selected ?? false;
    final foreground = chosen ? colors.surface : colors.onSurface;
    const placeholder = KitchenUtensilPotPlaceholder();

    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: chosen ? colors.onSurface : colors.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            side: chosen
                ? BorderSide(
                    color: colors.onSurface,
                    width: AppSizes.selectedBorder,
                  )
                : BorderSide(color: colors.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: AppInkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (imageUrl == null)
                        placeholder
                      else
                        AppCachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => placeholder,
                        ),
                      if (selected != null)
                        Positioned(
                          top: AppSpacing.xs,
                          right: AppSpacing.xs,
                          child: _ChoiceMark(chosen: selected),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.xxs,
                    children: [
                      // Names break only between words.
                      WholeWords(
                        child: Text(
                          utensil.name ?? l10n.kitchenUtensilUnnamedLabel,
                          style: textTheme.titleMedium?.copyWith(
                            color: foreground,
                          ),
                        ),
                      ),
                      // The number and its unit stay on one line; a weight
                      // too wide for the tile gets smaller.
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          l10n.kitchenUtensilWeightValue(utensil.weightGrams),
                          softWrap: false,
                          style: textTheme.bodyMedium?.copyWith(
                            color: chosen
                                ? colors.surface
                                : colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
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
        size: AppSizes.utensilChoiceMark,
        color: colors.onSurface,
      ),
    );
  }
}
