import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/barcode_icon.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import 'collect_scenario.dart';
import 'search_hub_scenario.dart';

void _expectNoQuestion() {
  expect(find.byType(AlertDialog), findsNothing, reason: 'no dialog');
  expect(find.byType(BottomSheet), findsNothing, reason: 'no sheet');
}

void main() {
  searchTest('K22: the plus collects, the search stays open, a check mark '
      'takes it out again', (tester) async {
    await openCollecting(
      tester,
      essen,
      vorrat: [vorratFood('Banane', left: 0, initial: 120, manual: true)],
      hits: [
        hit('Apfel', brand: 'Vergro', nutrition: fullLabel(52)),
        hit('Birne', brand: 'Edeka', nutrition: fullLabel(57)),
      ],
    );
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');

    expect(find.text('Noch etwas?'), findsOneWidget, reason: 'field emptied');
    expect(find.text('Zuletzt'), findsOneWidget);
    expect(barOf(1), findsWidgets);
    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.focusNode.hasFocus, isTrue, reason: 'keyboard stays open');

    await typeSearch(tester, 'Birne');
    await collect(tester, 'Edeka');
    await collect(tester, 'Banane');
    expect(barOf(3), findsWidgets);
    await typeSearch(tester, 'Apfel');
    expect(find.bySemanticsLabel('Vergro ist dabei'), findsOneWidget);
    // K17: the row of the "Birne" hit under "Apfel" reads "Birne Edeka".
    expect(find.bySemanticsLabel('Birne Edeka ist dabei'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Vergro ist dabei'));
    await settle(tester);
    expect(barOf(2), findsWidgets);
    expect(plusOf('Vergro'), findsOneWidget);
  });

  final portions = <String, (String, double?, String?, String)>{
    'a serving of 25 g': ('Quark', 25, null, '25 g'),
    'a serving of 4 g': ('Quark', 4, null, '100 g'),
    'a serving of 5 g': ('Quark', 5, null, '5 g'),
    'no serving, per 100 g': ('Quark', null, null, '100 g'),
    'a drink without a serving, per 100 ml': ('Saft', null, '1 l', '100 ml'),
  };
  for (final entry in portions.entries) {
    searchTest('K23: a product with ${entry.key}: the plus takes '
        '${entry.value.$4} and asks nothing', (tester) async {
      final (word, serving, size, taken) = entry.value;
      await openCollecting(
        tester,
        essen,
        hits: [
          hit(
            word,
            brand: 'Milbona',
            serving: serving,
            size: size,
            nutrition: fullLabel(70),
          ),
        ],
      );
      await typeSearch(tester, word);
      await collect(tester, 'Milbona');
      // Changed by round 3 (S89): the bar names the row, here the brand.
      expect(find.text(barText('Milbona', taken)), findsOneWidget);
      _expectNoQuestion();
    });
  }

  final packs = <String, (int, double?, String)>{
    'serving 150 g, 500 g left': (500, 150, '150 g'),
    'serving 150 g, 100 g left': (100, 150, '100 g'),
    'no serving, 60 g left': (60, null, '60 g'),
  };
  for (final entry in packs.entries) {
    searchTest('K23: an own pack "Skyr", ${entry.key}: the plus takes '
        '${entry.value.$3}', (tester) async {
      final (left, serving, taken) = entry.value;
      await openCollecting(
        tester,
        essen,
        vorrat: [
          vorratFood('Skyr', left: left, initial: 500, serving: serving),
        ],
      );
      await typeSearch(tester, 'Skyr');
      await collect(tester, 'Skyr');
      expect(find.text(barText('Skyr', taken)), findsOneWidget);
      _expectNoQuestion();
    });
  }

  searchTest('K23: a hit without kcal has no plus', (tester) async {
    await openCollecting(tester, essen, hits: [hit('Quark', brand: 'Lidl')]);
    await typeSearch(tester, 'Quark');
    expect(rowOf('Lidl'), findsOneWidget);
    expect(plusOf('Lidl'), findsNothing);
  });

  searchTest('K24: the bar counts, names the last food and sums up', (
    tester,
  ) async {
    await openCollecting(tester, essen, hits: appleAndRice());
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    expect(find.text(barText('Vergro', '90 g')), findsOneWidget);
    expect(find.text('52 kcal'), findsOneWidget);
    expect(find.text('Ins Tagebuch'), findsOneWidget);
    expect(find.text('1'), findsWidgets, reason: 'the count in a circle');

    await typeSearch(tester, 'Reis');
    await collect(tester, 'Uncle');
    expect(find.text(barText('Uncle', '160 g')), findsOneWidget);
    expect(find.text('zusammen 239 kcal'), findsOneWidget);
    expect(find.text(barText('Vergro', '90 g')), findsNothing);
    expect(find.text('2'), findsWidgets);
    final count = tester.getCenter(find.text('2').first);
    final name = tester.getCenter(find.text(barText('Uncle', '160 g')));
    final button = tester.getCenter(find.text('Ins Tagebuch'));
    expect(count.dx, lessThan(name.dx));
    expect(name.dx, lessThan(button.dx));
  });

  searchTest('K24: the bar stays above the keyboard', (tester) async {
    await openCollecting(tester, essen, hits: appleAndRice());
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 3);
    addTearDown(tester.view.resetViewInsets);
    await tester.pump(const Duration(milliseconds: 300));
    final bar = tester.getRect(find.text('Ins Tagebuch'));
    expect(bar.bottom, lessThanOrEqualTo(900 - 300));
  });

  searchTest('K24: in the Vorrat the bar names the pack and the button '
      '"In den Vorrat"', (tester) async {
    await openCollecting(
      tester,
      const ProductSearchHubRouteArgs.inventory(),
      vorrat: [
        vorratFood('Skyr', left: 200, initial: 500, weight: '500 g'),
        vorratFood('Magerquark', left: 250, weight: '250 g'),
      ],
    );
    await typeSearch(tester, 'Skyr');
    await collect(tester, 'Skyr');
    expect(find.text('Skyr'), findsWidgets);
    expect(textWithAnySpace('1 Packung, 500 g'), findsOneWidget);
    expect(find.text('In den Vorrat'), findsOneWidget);
    await typeSearch(tester, 'Magerquark');
    await collect(tester, 'Magerquark');
    expect(textWithAnySpace('1 Packung, 250 g'), findsOneWidget);
    expect(barOf(2), findsWidgets);
  });

  for (final way in ['Essen', 'Vorrat']) {
    searchTest('K9/K11/K13: with something collected the hint is "Noch '
        'etwas?", the scan button is icon only, the two actions stay ($way)', (
      tester,
    ) async {
      await openCollecting(
        tester,
        ways[way]!,
        vorrat: [vorratFood('Skyr', weight: '500 g')],
        hits: [hit('Apfel', brand: 'Vergro', nutrition: fullLabel(52))],
      );
      await typeSearch(tester, 'Skyr');
      await collect(tester, 'Skyr');
      expect(find.text('Noch etwas?'), findsOneWidget);
      expect(find.text('Scannen'), findsNothing);
      expect(find.byType(BarcodeIcon), findsOneWidget);
      expect(find.bySemanticsLabel('Scannen'), findsWidgets);
      // Changed by #940 round 2 (U14): the two actions stay while
      // something is collected, above the bar.
      expect(find.text('Mit KI schätzen'), findsOneWidget);
      expect(find.text('Selbst eintragen'), findsOneWidget);
    });
  }
}
