// B15: on the recipe page the headings "Zubereitung" and "Nährwerte" (and
// "Portionen", where it still stands as a heading) have one style: the same
// size, weight, and colour, in light and dark mode.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'recipe_page_harness.dart';

(double?, FontWeight?, Color?) _style(Finder heading) {
  final text = (heading.evaluate().first.widget as RichText).text;
  final style = text.style;
  return (style?.fontSize, style?.fontWeight, style?.color);
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('B15: "Zubereitung" looks like "Nährwerte" in '
        '${brightness.name} mode', (tester) async {
      await openRecipePage(tester, brightness: brightness);

      final steps = txtCi('Zubereitung');
      final nutrition = txtCi('Nährwerte');
      expect(steps, findsOneWidget);
      expect(nutrition, findsOneWidget);
      expect(_style(steps), _style(nutrition));
    });

    testWidgets('B15: "Portionen", if it stands as a heading, looks alike in '
        '${brightness.name} mode', (tester) async {
      await openRecipePage(tester, brightness: brightness);

      final portions = txtCi('Portionen');
      if (portions.evaluate().isEmpty) return;
      expect(_style(portions), _style(txtCi('Zubereitung')));
    });
  }
}
