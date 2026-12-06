import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_custom_colors.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/theme/food_label_colors.dart';

AppCustomColors _withPlan(ThemeData base, Color plan) {
  final copy = AppCustomColors.copyOf(base);
  return AppCustomColors(
    base: copy.base,
    colors: {...copy.colors, AppCustomColor.plan: plan},
  );
}

void main() {
  test('T10: the default plan colour is teal, #0E9F7B in light', () {
    final plan = AppTheme.light().extension<FoodLabelColors>()!.plan;

    expect(plan, const Color(0xFF0E9F7B));
    expect(FoodLabelColors.light.plan, const Color(0xFF0E9F7B));
  });

  test('T10: the default plan colour is teal, #53F2BC in dark', () {
    final plan = AppTheme.dark().extension<FoodLabelColors>()!.plan;

    expect(plan, const Color(0xFF53F2BC));
    expect(FoodLabelColors.dark.plan, const Color(0xFF53F2BC));
  });

  test('T10: own colors keep the plan colour they saved', () {
    // A user who set the old brown under "Eigene Farben" keeps it.
    final brown = _withPlan(AppTheme.dark(), const Color(0xFFD3A272));

    final plan = AppTheme.custom(brown).extension<FoodLabelColors>()!.plan;

    expect(plan, const Color(0xFFD3A272));
  });

  test('T10: own colors saved and read back keep their plan colour', () {
    final brown = _withPlan(AppTheme.light(), const Color(0xFF9C6B3C));

    final read = AppCustomColors.fromJson(brown.toJson());

    expect(
      AppTheme.custom(read).extension<FoodLabelColors>()!.plan,
      const Color(0xFF9C6B3C),
    );
  });
}
