// Round 5, part B (second phone test 2026-12-24): B1 room above the list
// (K83), B2 sizes under a litre or a kilo (K18), B3 the stock in kg and l
// (K60), B4 the bar names pieces alone (K24), B5 the buttons of the question
// stack (K31).
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/widgets/app_confirm_dialog.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_collection_bar.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/plain_words_layout.dart';
import 'a2_support.dart';
import 'collect_scenario.dart';
import 'replace_sheet_support.dart';
import 'round3_harness.dart';
import 'search_hub_scenario.dart';

const _scanKey = Key('product_search_hub_search_barcode_action');
const _listKey = Key('product_search_hub_search_result_list');

Finder get _fades => find.byWidgetPredicate((widget) {
  if (widget is! DecoratedBox) return false;
  final decoration = widget.decoration;
  return decoration is BoxDecoration && decoration.gradient != null;
});

/// Expects 8 dp of room between the field with the scan button and the first
/// thing of the list, and a soft edge at the top of the list.
void _expectRoomAbove(WidgetTester tester) {
  final controls = math.max(
    tester.getRect(find.byKey(searchFieldKey)).bottom,
    tester.getRect(find.byKey(_scanKey)).bottom,
  );
  final first = tester.getRect(find.text('je 100 g/ml').first);
  expect(first.top - controls, greaterThanOrEqualTo(8), reason: 'room above');

  final list = tester.getRect(find.byKey(_listKey));
  final atTop = [
    for (var i = 0; i < _fades.evaluate().length; i++)
      if ((tester.getRect(_fades.at(i)).top - list.top).abs() < 0.5)
        _fades.at(i),
  ];
  expect(atTop, hasLength(1), reason: 'a soft edge at the top of the list');
  expect(tester.getRect(atTop.single).height, inInclusiveRange(1, 8));
  final gradient =
      (tester.widget<DecoratedBox>(atTop.single).decoration as BoxDecoration)
              .gradient!
          as LinearGradient;
  final page = Theme.of(tester.element(atTop.single)).scaffoldBackgroundColor;
  expect(gradient.begin, Alignment.topCenter);
  expect(gradient.colors.first, page, reason: 'page colour at the field');
  expect(gradient.colors.last.a, 0, reason: 'clear towards the rows');
}

/// What stands at the right end of the second line of the row whose name
/// holds [name] (K50).
String _end(WidgetTester tester, String name) {
  final row = find.ancestor(
    of: find.descendant(of: searchRows, matching: find.textContaining(name)),
    matching: searchRows,
  );
  return endOf(tester, row, [name]);
}

Finder _inBar(String text) => find.descendant(
  of: find.byType(ProductSearchCollectionBar),
  matching: find.textContaining(text),
);

void main() {
  setUpAll(loadAppFonts);

  searchTest('K83: the search keeps room between the field and the list, and '
      'the list fades out under it', (tester) async {
    await openSearch(
      tester,
      ways['Essen']!,
      width: 384,
      theme: AppTheme.light(),
      vorrat: [vorratFood('Birne', left: 300)],
      hits: [
        for (var i = 0; i < 8; i++)
          hit('Birne', brand: 'Marke $i', nutrition: fullLabel(50.0 + i)),
      ],
    );
    await typeSearch(tester, 'Birne');
    _expectRoomAbove(tester);

    await tester.drag(find.byKey(_listKey), const Offset(0, -200));
    await tester.pump(const Duration(milliseconds: 300));
    final list = tester.getRect(find.byKey(_listKey));
    final controls = tester.getRect(find.byKey(_scanKey)).bottom;
    expect(list.top, greaterThanOrEqualTo(controls - 0.5));
    expect(tester.takeException(), isNull);
  });

  searchTest('K83: the sheet "Produkt ersetzen" keeps the same room', (
    tester,
  ) async {
    await openReplace(
      tester,
      others: [vorratFood('Birne', left: 300)],
      hits: [hit('Birne', brand: 'Marke', nutrition: fullLabel(50))],
    );
    await typeSearch(tester, 'Birne');
    _expectRoomAbove(tester);
  });

  searchTest('K83: "Zuletzt" keeps at least 8 dp under the field', (
    tester,
  ) async {
    await openSearch(
      tester,
      ways['Essen']!,
      width: 384,
      theme: AppTheme.light(),
      vorrat: [vorratFood('Birne', manual: true)],
    );
    final controls = tester.getRect(find.byKey(_scanKey)).bottom;
    final heading = tester.getRect(find.text('Zuletzt'));
    expect(heading.top - controls, greaterThanOrEqualTo(8));
  });

  searchTest(
    'K18 (B2): a size under a litre or a kilo reads in ml or g, at the '
    'right end of line 2',
    (tester) async {
      const shown = {
        'Alpha': ('0,33 l', '330 ml'),
        'Bravo': ('0.5 kg', '500 g'),
        'Charlie': ('6 x 0,33 l', '6 × 330 ml'),
        'Delta': ('1,5 l', '1,5 l'),
      };
      await openSearch(
        tester,
        ways['Vorrat']!,
        theme: AppTheme.light(),
        hits: [
          for (final MapEntry(:key, :value) in shown.entries)
            hit(key, size: value.$1, nutrition: fullLabel(50)),
        ],
      );
      await typeSearch(tester, 'saft');
      for (final MapEntry(:key, :value) in shown.entries) {
        expect(_end(tester, key), value.$2, reason: value.$1);
      }
    },
  );

  for (final (left, unit, text) in [
    (1500, InventoryAmountUnit.gram, '1,5 kg da'),
    (1250, InventoryAmountUnit.gram, '1,25 kg da'),
    (1234, InventoryAmountUnit.gram, '1234 g da'),
    (1500, InventoryAmountUnit.milliliter, '1,5 l da'),
  ]) {
    searchTest('K60 (B3): a stock of $left ${unit.name} reads "$text"', (
      tester,
    ) async {
      await openSearch(
        tester,
        ways['Essen']!,
        theme: AppTheme.light(),
        vorrat: [vorratFood('Reis', left: left, unit: unit)],
      );
      await typeSearch(tester, 'Reis');
      expect(find.text(text), findsOneWidget);
    });
  }

  searchTest('K24 (B4): the bar in Essen names a food in pieces by the pieces '
      'alone; the list keeps the grams', (tester) async {
    await openCollecting(
      tester,
      ways['Essen']!,
      theme: AppTheme.light(),
      width: 384,
      vorrat: [
        vorratFood(
          'Bunte Eier',
          left: 3,
          unit: InventoryAmountUnit.piece,
          serving: 50,
        ),
      ],
    );
    await typeSearch(tester, 'Eier');
    await collect(tester, 'Bunte Eier');
    expect(_inBar(keepTogether('1 Stück')), findsOneWidget);
    expect(_inBar('50 g'), findsNothing);
    expectTextWhole(tester, _inBar('Bunte Eier'));

    await openList(tester, 1);
    expect(textWithAnySpace('1 Stück, 50 g'), findsOneWidget);
  });

  for (final way in ['Essen', 'Vorrat']) {
    searchTest('K31 (B5): $way at text size 2.0 the two buttons of the '
        'question stand one above the other, no word broken', (tester) async {
      await openRound3(
        tester,
        way == 'Essen' ? essenSnack : ways['Vorrat']!,
        theme: AppTheme.light(),
        textScale: 2,
        vorrat: [vorratFood('Skyr', weight: '500 g', serving: 100)],
      );
      await typeAndCollect(tester, 'Skyr', 'Skyr');
      await tester.tap(find.bySemanticsLabel('Zurück').first);
      await settle(tester);

      final deed = tester.getRect(find.byKey(AppConfirmDialog.deedKey));
      final safe = tester.getRect(find.byKey(AppConfirmDialog.safeKey));
      expect(safe.top, greaterThanOrEqualTo(deed.bottom), reason: 'stacked');
      expect(safe.width, closeTo(deed.width, 0.5), reason: 'the same width');
      expectOneWholeLine(tester, find.text('Verwerfen'), 'the deed');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('K31 (B5): a label that wraps between its words keeps the '
      'buttons side by side at text size 1.0', (tester) async {
    tester.view.physicalSize = const Size(360 * 3, 900 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const AppConfirmDialog(
          title: 'Aus der Liste nehmen?',
          deed: 'Von der Liste nehmen',
          consequence: 'Wir nehmen Milch von der Liste.',
          safe: 'Behalten',
        ),
      ),
    );
    final deed = tester.getRect(find.byKey(AppConfirmDialog.deedKey));
    final safe = tester.getRect(find.byKey(AppConfirmDialog.safeKey));
    expect(safe.top, closeTo(deed.top, 0.5));
    expect(safe.left, greaterThan(deed.right));
  });
}
