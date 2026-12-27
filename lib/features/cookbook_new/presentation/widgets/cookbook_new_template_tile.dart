import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_dashed_frame_painter.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The tile "Neue Vorlage" at the head of the row "Vorlagen": a plus and the
/// words in a dashed frame.
class CookbookNewTemplateTile extends StatelessWidget {
  /// Creates the tile with the [width].
  const new({required this.width, required this.onTap, super.key});

  /// The width of the tile.
  final double width;

  /// Starts combining a new Vorlage.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context)!.cookbookNewTemplateTitle;
    final colors = FoodLabelColors.of(context);

    return Semantics(
      container: true,
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        // A long press does nothing; without this it would count as a tap.
        child: GestureDetector(
          onLongPress: () {},
          child: AppInkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: CustomPaint(
              painter: AppDashedFramePainter(
                color: colors.muted,
                radius: AppRadius.lg,
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: AppSpacing.xs,
                  children: [
                    Icon(Icons.add_rounded, color: colors.ink),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(color: colors.ink),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
