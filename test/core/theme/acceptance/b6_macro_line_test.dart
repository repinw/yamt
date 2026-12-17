import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/core/widgets/app_macro_line.dart';

import '../../../helpers/look_text_checks.dart';
import 'acceptance_harness.dart';

/// Leaf spans of every rich text inside the macro line, in order.
List<TextSpan> _leaves(WidgetTester tester) {
  final leaves = <TextSpan>[];
  void walk(InlineSpan span) {
    if (span is! TextSpan) return;
    if (span.text != null) leaves.add(span);
    span.children?.forEach(walk);
  }

  for (final rich in tester.widgetList<RichText>(
    find.descendant(
      of: find.byType(AppMacroLine),
      matching: find.byType(RichText),
    ),
  )) {
    walk(rich.text);
  }
  return leaves;
}

String _plain(List<TextSpan> leaves) =>
    plainWords(leaves.map((s) => s.text).join());

Color? _colorOf(WidgetTester tester, String number) {
  final theme = AppTheme.light();
  final leaves = _leaves(tester);
  final leaf = leaves.firstWhere((s) => s.text!.trim() == number);
  return leaf.style?.color ?? theme.textTheme.bodyMedium?.color;
}

void main() {
  final metrics = AppTheme.light().extension<MetricAccentColors>()!;

  Future<void> pump(
    WidgetTester tester, {
    required double kcal,
    required double protein,
    required double carbs,
    required double fat,
  }) => pumpGerman(
    tester,
    AppMacroLine(kcal: kcal, protein: protein, carbs: carbs, fat: fat),
  );

  testWidgets('B6: 120 kcal, protein 3, carbs 12, fat 4', (tester) async {
    await pump(tester, kcal: 120, protein: 3, carbs: 12, fat: 4);
    expect(_plain(_leaves(tester)), '120 kcal · E 3 · K 12 · F 4');
  });

  testWidgets('B6: 95 kcal, protein 3.4, carbs 20, fat 0 shows "3,4" and '
      '"F 0"', (tester) async {
    await pump(tester, kcal: 95, protein: 3.4, carbs: 20, fat: 0);
    expect(_plain(_leaves(tester)), '95 kcal · E 3,4 · K 20 · F 0');
  });

  testWidgets('B6: the numbers of E, K and F take the fixed macro colours', (
    tester,
  ) async {
    await pump(tester, kcal: 120, protein: 3, carbs: 12, fat: 4);
    expect(_colorOf(tester, '3'), metrics.protein);
    expect(_colorOf(tester, '12'), metrics.carbs);
    expect(_colorOf(tester, '4'), metrics.fat);
  });

  testWidgets('B6: letters, unit and separator stay in the text colour', (
    tester,
  ) async {
    await pump(tester, kcal: 120, protein: 3, carbs: 12, fat: 4);
    final macro = {metrics.protein, metrics.carbs, metrics.fat};
    for (final leaf in _leaves(tester)) {
      final text = leaf.text!.trim();
      if (['3', '12', '4'].contains(text)) continue;
      expect(macro, isNot(contains(leaf.style?.color)), reason: leaf.text);
    }
  });

  testWidgets('B6: no pill, box, border or tinted background', (tester) async {
    await pump(tester, kcal: 120, protein: 3, carbs: 12, fat: 4);
    final inside = find.descendant(
      of: find.byType(AppMacroLine),
      matching: find.byWidgetPredicate((w) => true),
    );
    for (final element in inside.evaluate()) {
      final w = element.widget;
      if (w is DecoratedBox) {
        final d = w.decoration;
        expect(
          d is BoxDecoration && d.color == null && d.border == null,
          isTrue,
          reason: 'decorated box',
        );
      }
      if (w is Material) expect(w.color, anyOf(isNull, Colors.transparent));
      if (w is Text) expect(w.style?.backgroundColor, isNull);
    }
  });
}
