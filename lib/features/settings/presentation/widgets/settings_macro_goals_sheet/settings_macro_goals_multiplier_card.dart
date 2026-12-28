import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/widgets/app_card.dart';

/// Card containing a slider to configure an individual macro multiplier (g/kg).
class SettingsMacroGoalsMultiplierCard extends StatelessWidget {
  /// Creates a multiplier slider card.
  const new({
    required this.sliderKey,
    required this.label,
    required this.accentColor,
    required this.value,
    required this.gramsText,
    required this.gramsPerKgText,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
    this.note,
    super.key,
  });

  /// Finder key for tests.
  final Key sliderKey;

  /// Display name of the macronutrient.
  final String label;

  /// Macro accent color.
  final Color accentColor;

  /// Position of the thumb in g/kg.
  final double value;

  /// Resulting grams of the macro, such as "64 g".
  final String gramsText;

  /// Resulting grams per kg, such as "0,8 g/kg".
  final String gramsPerKgText;

  /// Minimum slider value.
  final double min;

  /// Maximum slider value.
  final double max;

  /// Discrete steps on the slider track.
  final int divisions;

  /// Callback when slider changes value.
  final ValueChanged<double> onChanged;

  /// Why the result differs from what was set or recommended, if it does.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The amount moves below the label when large text does not fit
          // beside it.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xs,
            children: [
              Text(label, style: theme.textTheme.titleSmall),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$gramsText ',
                      style: context.graphitNumberStyle.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    TextSpan(
                      text: '($gramsPerKgText)',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: accentColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: accentColor,
              thumbColor: accentColor,
              overlayColor: accentColor.withValues(
                alpha: AppOpacities.strongTint,
              ),
            ),
            child: Slider(
              key: sliderKey,
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
          if (note case final note?)
            Text(
              note,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
