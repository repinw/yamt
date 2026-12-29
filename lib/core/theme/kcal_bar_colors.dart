import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_accent.dart';

/// How far the comparison bar goes from the background to the text colour: far
/// enough to stand out from the calm surface, and still a quiet grey.
const _darkStep = 0.257;
const _lightStep = 0.098;

/// The least contrast of its text, and the step back towards the background
/// while the user's own colours give less.
const _textContrast = 4.5;
const _stepBack = 0.02;

/// The calm grey of the bar at a food picture whose kcal hold for a fixed
/// reference ("je 100 g"): between the background and the text colour of
/// [colors], so it fits the user's own colours too. Text on it has the text
/// colour.
Color kcalComparisonBarColor(ColorScheme colors) {
  Color at(double step) => Color.lerp(colors.surface, colors.onSurface, step)!;
  var step = colors.brightness == Brightness.dark ? _darkStep : _lightStep;
  while (step > 0 &&
      contrastRatio(at(step), colors.onSurface) < _textContrast) {
    step -= _stepBack;
  }
  return at(step < 0 ? 0 : step);
}
