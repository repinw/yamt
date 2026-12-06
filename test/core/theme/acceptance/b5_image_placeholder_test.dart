import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';

import 'acceptance_harness.dart';

const _key = ValueKey<String>('placeholder');

Future<void> _pump(WidgetTester tester) => pumpGerman(
  tester,
  const SizedBox(
    width: 80,
    height: 80,
    child: AppImagePlaceholder(key: _key, name: 'Apfel'),
  ),
);

Iterable<Widget> _inside(WidgetTester tester) => find
    .descendant(
      of: find.byKey(_key),
      matching: find.byWidgetPredicate((_) => true),
    )
    .evaluate()
    .map((e) => e.widget);

void main() {
  testWidgets('B5: shows a muted initial "A" for "Apfel"', (tester) async {
    await _pump(tester);
    expect(
      find.descendant(of: find.byKey(_key), matching: find.text('A')),
      findsOneWidget,
    );
    final style = tester
        .widget<Text>(
          find.descendant(of: find.byKey(_key), matching: find.text('A')),
        )
        .style;
    final theme = AppTheme.light();
    final muted = {
      FoodLabelColors.light.muted,
      theme.colorScheme.onSurfaceVariant,
    };
    expect(muted, contains(style?.color));
  });

  testWidgets('B5: surface-variant colour, radius 12, hairline', (
    tester,
  ) async {
    await _pump(tester);
    final expected = AppTheme.light().colorScheme.surfaceContainerHighest;
    var colourOk = false;
    var radiusOk = false;
    var hairlineOk = false;
    for (final w in _inside(tester)) {
      if (w is DecoratedBox && w.decoration is BoxDecoration) {
        final d = w.decoration as BoxDecoration;
        if (d.color == expected) colourOk = true;
        final r = d.borderRadius;
        if (r is BorderRadius && r.topLeft.x == 12) radiusOk = true;
        final b = d.border;
        if (b is Border && b.top.width > 0 && b.top.width <= 1) {
          hairlineOk = true;
        }
      }
      if (w is Material) {
        if (w.color == expected) colourOk = true;
        final s = w.shape;
        if (s is RoundedRectangleBorder) {
          final r = s.borderRadius;
          if (r is BorderRadius && r.topLeft.x == 12) radiusOk = true;
          if (s.side.width > 0 && s.side.width <= 1) hairlineOk = true;
        }
      }
    }
    expect(colourOk, isTrue, reason: 'surface-variant colour');
    expect(radiusOk, isTrue, reason: 'radius 12');
    expect(hairlineOk, isTrue, reason: 'hairline');
  });

  testWidgets('B5: no slanted label and no gradient', (tester) async {
    await _pump(tester);
    for (final w in _inside(tester)) {
      expect(w, isNot(isA<Transform>()));
      expect(w, isNot(isA<RotatedBox>()));
      if (w is DecoratedBox && w.decoration is BoxDecoration) {
        expect((w.decoration as BoxDecoration).gradient, isNull);
      }
    }
  });
}
