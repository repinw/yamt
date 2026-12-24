// K78 to K80 (phone test 2026-12-24, findings G1, G3, G8).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'search_hub_scenario.dart';

const _micKey = Key('product_search_hub_voice_search_button');
const _actionsKey = Key('product_search_hub_search_actions_section');
const _listening = 'Wir hören zu …';

/// The divider of a row that stands under "Bestimmte Marke".
Finder get _brandRule => find.byType(Divider).last;

/// The drawn circle of the button in the row of [name].
Rect _circleOf(WidgetTester tester, String name) {
  final material = find.descendant(
    of: find.descendant(of: rowOf(name), matching: find.byType(IconButton)),
    matching: find.byType(Material),
  );
  final shape = tester.widget<Material>(material).shape!;
  return shape
      .getOuterPath(tester.getRect(material), textDirection: TextDirection.ltr)
      .getBounds();
}

Future<void> _openHits(WidgetTester tester) async {
  await openSearch(
    tester,
    ways['Essen']!,
    width: 384,
    theme: AppTheme.light(),
    hits: [
      for (var i = 0; i < 8; i++)
        hit('Birne', brand: 'Marke $i', nutrition: fullLabel(50.0 + i)),
    ],
  );
  await typeSearch(tester, 'Birne');
}

void main() {
  setUpAll(loadAppFonts);

  searchTest('K78: the list fades into the page colour right above the two '
      'buttons, without room of its own', (tester) async {
    await _openHits(tester);
    final actions = tester.getRect(find.byKey(_actionsKey));
    final list = tester.getRect(
      find.byKey(const Key('product_search_hub_search_result_list')),
    );
    expect(list.bottom, closeTo(actions.top, 0.5), reason: 'no new gap');

    final fades = find.byWidgetPredicate((widget) {
      if (widget is! DecoratedBox) return false;
      final decoration = widget.decoration;
      return decoration is BoxDecoration && decoration.gradient != null;
    });
    // Two fades stand on the list: the top one (K83) and the one above the
    // buttons (K78). This test looks at the one above the buttons.
    final above = [
      for (var i = 0; i < fades.evaluate().length; i++)
        if ((tester.getRect(fades.at(i)).bottom - actions.top).abs() < 0.5)
          fades.at(i),
    ];
    expect(above, hasLength(1), reason: 'one fade ends at the buttons');
    final fade = above.single;
    final rect = tester.getRect(fade);
    expect(rect.bottom, closeTo(actions.top, 0.5));
    expect(rect.height, inInclusiveRange(1, 8), reason: 'the row padding');
    expect(rect.left, lessThanOrEqualTo(list.left));
    expect(rect.right, greaterThanOrEqualTo(list.right));

    final gradient =
        (tester.widget<DecoratedBox>(fade).decoration as BoxDecoration)
                .gradient!
            as LinearGradient;
    final page = Theme.of(tester.element(fade)).scaffoldBackgroundColor;
    expect(gradient.begin, Alignment.bottomCenter);
    expect(gradient.colors.first, page, reason: 'page colour at the buttons');
    expect(gradient.colors.last.a, 0, reason: 'clear towards the rows');
  });

  searchTest('K79: the circle of the plus and of the check mark ends where '
      'the divider and "je 100 g/ml" end; the tap area stays 48 by 48', (
    tester,
  ) async {
    await _openHits(tester);
    final rule = tester.getRect(_brandRule);
    final line = tester.getRect(find.text('je 100 g/ml').last);
    expect(line.right, closeTo(rule.right, 0.1));

    final circle = _circleOf(tester, 'Marke 0');
    expect(circle.right, closeTo(rule.right, 0.1));
    expect(circle.width, closeTo(44, 0.1));
    expect(circle.height, closeTo(44, 0.1));
    final area = tester.getRect(plusOf('Marke 0'));
    expect(area.width, greaterThanOrEqualTo(48));
    expect(area.height, greaterThanOrEqualTo(48));

    // The corner of the 48 by 48 area, left of and above the circle.
    await tester.tapAt(Offset(rule.right - 47, circle.center.dy - 23));
    await tester.pumpAndSettle();
    // Collecting empties the field.
    expect(find.text('Noch etwas?'), findsOneWidget, reason: 'it was taken');
  });

  for (final (way, hint) in [
    ('Essen', 'Essen suchen'),
    ('Rezept', 'Lebensmittel suchen'),
  ]) {
    searchTest('K80: $way, while the microphone listens the empty field says '
        '"$_listening"', (tester) async {
      await openSearch(
        tester,
        ways[way] ?? rezept('200 g Mehl'),
        theme: AppTheme.light(),
      );
      final before = find.text(_listening);
      expect(before.hitTestable(), findsNothing);

      await tester.tap(find.byKey(_micKey));
      await tester.pumpAndSettle();
      expect(find.text(_listening), findsOneWidget);
      expect(find.text(hint), findsNothing);

      await tester.tap(find.byKey(_micKey));
      await tester.pumpAndSettle();
      expect(find.text(_listening), findsNothing);
      expect(find.text(hint), findsOneWidget);
    });
  }
}
