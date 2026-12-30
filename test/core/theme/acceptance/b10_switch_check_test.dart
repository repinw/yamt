import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_custom_colors.dart';
import 'package:yamt/core/theme/app_theme.dart';

// Source: B10 in lib/core/theme/CRITERIA.md (#1021, board 7, variant A): a
// switch that is on shows a check in its knob, a switch that is off none.

void main() {
  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
    ('own colours', AppTheme.custom(AppCustomColors.copyOf(AppTheme.light()))),
  ]) {
    group('B10: $name', () {
      Icon? knob(Set<WidgetState> states) =>
          theme.switchTheme.thumbIcon?.resolve(states);

      test('B10: on shows a check that stands out from the knob', () {
        final icon = knob({WidgetState.selected});
        expect(icon?.icon, Icons.check_rounded);
        expect(
          icon?.color,
          isNot(theme.switchTheme.thumbColor?.resolve({WidgetState.selected})),
        );
      });

      test('B10: off shows an empty knob', () => expect(knob({}), isNull));
    });
  }
}
