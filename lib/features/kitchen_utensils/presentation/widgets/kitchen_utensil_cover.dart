import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/utils/initial_of.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensil_pot_icon.dart';

/// Square cover for kitchen utensils.
class KitchenUtensilCover extends StatelessWidget {
  /// Creates cover.
  const new({
    required this.label,
    required this.size,
    super.key,
    this.imageUrl,
  });

  /// Fallback label.
  final String label;

  /// Network image URL.
  final String? imageUrl;

  /// Square size.
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppRadius.xl);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: radius,
      ),
      child: SizedBox.square(
        dimension: size,
        child: ClipRRect(
          borderRadius: radius,
          child: imageUrl != null
              ? AppCachedNetworkImage(
                  imageUrl: imageUrl!,
                  fit: BoxFit.cover,
                  placeholderBuilder: (_) =>
                      _KitchenUtensilCoverFallback(label: label),
                  errorBuilder: (_, _, _) {
                    return _KitchenUtensilCoverFallback(label: label);
                  },
                )
              : _KitchenUtensilCoverFallback(label: label),
        ),
      ),
    );
  }
}

class _KitchenUtensilCoverFallback extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final trimmed = label.trim();
    final colors = Theme.of(context).colorScheme;
    if (trimmed.isEmpty) {
      return Center(
        child: IconTheme.merge(
          data: IconThemeData(color: colors.secondary),
          child: const KitchenUtensilPotIcon(),
        ),
      );
    }

    return Center(
      child: Text(
        initialOf(trimmed),
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(color: colors.secondary),
      ),
    );
  }
}
