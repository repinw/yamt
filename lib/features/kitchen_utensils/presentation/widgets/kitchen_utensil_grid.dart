import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensil_tile.dart';

/// The utensils as tiles in three columns, or in two when a word of a name or
/// a weight would not fit whole in three.
class KitchenUtensilGrid extends StatelessWidget {
  /// Creates the grid.
  const new({required this.utensils, required this.onTap, super.key});

  /// The utensils, in the order they show.
  final List<KitchenUtensil> utensils;

  /// Called with the utensil of a tapped tile.
  final ValueChanged<KitchenUtensil> onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth - 2 * AppSpacing.xl;
        final fitsThree = KitchenUtensilTile.wordsFit(
          context,
          utensils,
          (width - 2 * AppSpacing.xs) / 3,
        );
        final columns = fitsThree ? 3 : 2;
        final gap = fitsThree ? AppSpacing.xs : AppSpacing.md;
        // In two columns a word may still be too wide; then all names shrink.
        final nameScaler = fitsThree
            ? null
            : KitchenUtensilTile.nameScalerFor(
                context,
                utensils,
                (width - gap) / 2,
              );

        return ListView.separated(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.xxl + MediaQuery.paddingOf(context).bottom,
          ),
          itemCount: (utensils.length + columns - 1) ~/ columns,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xl),
          itemBuilder: (_, row) {
            final shown = utensils.skip(row * columns).take(columns).toList();
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: gap,
              children: [
                for (final utensil in shown)
                  Expanded(
                    child: KitchenUtensilTile(
                      key: ValueKey(utensil.id),
                      utensil: utensil,
                      nameScaler: nameScaler,
                      onTap: () => onTap(utensil),
                    ),
                  ),
                for (var i = shown.length; i < columns; i++) const Spacer(),
              ],
            );
          },
        );
      },
    );
  }
}
