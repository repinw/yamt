// K13 (U14, S70): "Mit KI schätzen" and "Selbst eintragen" are always there:
// at the bottom of the page, with the keyboard open directly above it, while
// something is collected directly above the bar. Replaces S30 and the
// "hidden" rows of K13.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';

import 'collect_scenario.dart';
import 'round2_harness.dart';
import 'search_hub_scenario.dart';

/// The screen is 900 dp high; the keyboard of these tests is 300 dp high.
const _screen = 900.0;
const _keyboard = 300.0;
const _nothing = 'Keine passenden Produkte gefunden.';

List<OffProductSearchResult> _hits() => [
  hit('Apfel', brand: 'Vergro', serving: 90, nutrition: fullLabel(58)),
  hit('Apfel', brand: 'Edeka', serving: 90, nutrition: fullLabel(55)),
];

Future<void> _keyboardOpen(WidgetTester tester, {double height = _keyboard}) {
  tester.view.viewInsets = FakeViewPadding(bottom: height * 3);
  addTearDown(tester.view.resetViewInsets);
  return tester.pump(const Duration(milliseconds: 300));
}

void _expectActions(
  WidgetTester tester, {
  required bool keyboard,
  required bool collected,
}) {
  expect(find.byKey(actionsSectionKey), findsOneWidget, reason: 'section');
  expect(find.byKey(aiActionKey), findsOneWidget, reason: 'Mit KI schätzen');
  expect(find.byKey(ownActionKey), findsOneWidget, reason: 'Selbst eintragen');
  final section = tester.getRect(find.byKey(actionsSectionKey));
  final top = keyboard ? _screen - _keyboard : _screen;
  expect(section.top, greaterThanOrEqualTo(0));
  expect(
    section.bottom,
    lessThanOrEqualTo(top + 0.5),
    reason: 'fully above the keyboard',
  );
  for (final key in [aiActionKey, ownActionKey]) {
    final rect = tester.getRect(find.byKey(key));
    expect(rect.bottom, lessThanOrEqualTo(top + 0.5));
  }
  if (collected) {
    expect(barOf(1), findsWidgets, reason: 'the bar shows');
    final bar = tester.getRect(barOf(1).first);
    expect(
      section.bottom,
      lessThanOrEqualTo(bar.top + 0.5),
      reason: 'above the collection bar',
    );
  } else if (!keyboard) {
    expect(section.bottom, greaterThan(_screen * 0.7), reason: 'at the bottom');
  }
}

void main() {
  for (final way in ['Essen', 'Vorrat']) {
    for (final page in ['start', 'hits']) {
      for (final keyboard in [false, true]) {
        for (final collected in [false, true]) {
          searchTest('K13 (U14): $way, $page, keyboard '
              '${keyboard ? 'open' : 'closed'}, '
              '${collected ? 'something' : 'nothing'} collected: both '
              'actions are there, above the keyboard and the bar', (
            tester,
          ) async {
            await openCollecting(
              tester,
              ways[way]!,
              vorrat: [vorratFood('Skyr', manual: true)],
              hits: _hits(),
            );
            if (collected) {
              await typeSearch(tester, 'Skyr');
              await collectFood(tester, way, 'Skyr');
            }
            if (page == 'hits') await typeSearch(tester, 'Apfel');
            if (keyboard) await _keyboardOpen(tester);

            _expectActions(tester, keyboard: keyboard, collected: collected);
          });
        }
      }
    }
  }

  for (final keyboard in [false, true]) {
    searchTest('K13 (U14, S26): "Keine passenden Produkte gefunden." shows '
        'the two actions once, under the text, keyboard '
        '${keyboard ? 'open' : 'closed'}', (tester) async {
      await openCollecting(tester, essen);
      await typeSearch(tester, 'Xyzq');
      if (keyboard) await _keyboardOpen(tester);

      expect(find.text(_nothing), findsOneWidget);
      expect(find.byKey(aiActionKey), findsOneWidget, reason: 'once');
      expect(find.byKey(ownActionKey), findsOneWidget, reason: 'once');
      expect(find.byKey(actionsSectionKey), findsOneWidget, reason: 'once');
      expect(
        tester.getRect(find.byKey(aiActionKey)).top,
        greaterThan(tester.getRect(find.text(_nothing)).bottom - 0.5),
        reason: 'under the text',
      );
      final top = keyboard ? _screen - _keyboard : _screen;
      expect(
        tester.getRect(find.byKey(actionsSectionKey)).bottom,
        lessThanOrEqualTo(top + 0.5),
      );
    });
  }

  searchTest('K13 (U14): "nothing found" with something collected still '
      'shows the actions once, above the bar', (tester) async {
    await openCollecting(
      tester,
      essen,
      vorrat: [vorratFood('Skyr', manual: true)],
    );
    await typeSearch(tester, 'Skyr');
    await collect(tester, 'Skyr');
    await typeSearch(tester, 'Xyzq');

    expect(find.text(_nothing), findsOneWidget);
    expect(find.byKey(actionsSectionKey), findsOneWidget);
    expect(find.byKey(aiActionKey), findsOneWidget);
    expect(find.byKey(ownActionKey), findsOneWidget);
    expect(
      tester.getRect(find.byKey(actionsSectionKey)).bottom,
      lessThanOrEqualTo(tester.getRect(barOf(1).first).top + 0.5),
    );
  });

  for (final collected in [false, true]) {
    searchTest('K13 (S70): large text (2.0), keyboard open, 360 x 640 dp, '
        '${collected ? 'something' : 'nothing'} collected: no overflow, a '
        'food row still shows, the actions are reachable by scrolling', (
      tester,
    ) async {
      final hits = [
        for (var i = 0; i < 8; i++)
          hit(
            'Apfel',
            brand: 'Marke $i',
            serving: 90,
            nutrition: fullLabel(50.0 + i),
          ),
      ];
      await openCollecting(tester, essen, hits: hits, width: 360, textScale: 2);
      tester.view.physicalSize = const Size(360 * 3, 640 * 3);
      await tester.pump();
      if (collected) {
        await typeSearch(tester, 'Apfel');
        await collect(tester, 'Marke 0');
      }
      await typeSearch(tester, 'Apfel');
      await _keyboardOpen(tester, height: 260);

      expect(tester.takeException(), isNull, reason: 'no overflow');
      final visibleRows = [
        for (var i = 0; i < searchRows.evaluate().length; i++)
          tester.getRect(searchRows.at(i)),
      ].where((r) => r.top < 640 - 260 - 40 && r.bottom > 40);
      expect(visibleRows, isNotEmpty, reason: 'a food row can be seen');

      await tester.dragUntilVisible(
        find.byKey(ownActionKey),
        find.byKey(const Key('product_search_hub_search_result_list')),
        const Offset(0, -150),
      );
      await tester.pump();
      expect(find.byKey(aiActionKey), findsOneWidget);
      expect(find.byKey(ownActionKey), findsOneWidget);
      final rect = tester.getRect(find.byKey(ownActionKey));
      expect(rect.bottom, lessThanOrEqualTo(640 - 260 + 0.5));
      expect(tester.takeException(), isNull);
    });
  }
}
