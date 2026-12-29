import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/progress/domain/progress_trends.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_macro_rows.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile_number.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The number, its line, and the nutrients of a tile about what was eaten.
class ProgressIntakeContent extends StatelessWidget {
  /// Creates the content.
  const new({
    required this.kcal,
    required this.text,
    required this.macros,
    required this.format,
    this.textColor,
    super.key,
  });

  /// The kilocalories as text.
  final String kcal;

  /// The line below the number.
  final String text;

  /// Color of [text] instead of the muted one.
  final Color? textColor;

  /// The nutrients.
  final ProgressMacros macros;

  /// Writes grams, with or without a sign.
  final String Function(double grams) format;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProgressTileNumber(
          value: kcal,
          unit: AppLocalizations.of(context)!.caloriesUnitKcal,
        ),
        ProgressTileText(text, color: textColor),
        const SizedBox(height: AppSpacing.tight),
        ProgressMacroRows(macros: macros, format: format),
      ],
    );
  }
}
