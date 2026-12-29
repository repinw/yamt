import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../support/fake_search_vorrat.dart';
import 'collect_scenario.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

/// The rows of the list, in the order of the foods.
final Finder _rows = find.byWidgetPredicate((widget) {
  final key = widget.key;
  return key is ValueKey<String> && key.value.startsWith('collected_row_');
}, description: 'a row of the list');

Finder _in(Finder row, Finder matching) =>
    find.descendant(of: row, matching: matching);

/// An own pack without a brand: the plus takes 500 g, 1.250 kcal with F 7,5,
/// KH 240 and E 45.
InventoryItem _bread() => vorratFood(
  'Test Brot',
  serving: 500,
  nutrition: label(kcal: 250, fat: 1.5, carbs: 48, protein: 9),
);

/// F, KH and E of [row] stand on one line below the amount, the kcal in the
/// bar under the picture (K89).
void _expectOneValueLine(
  WidgetTester tester,
  Finder row, {
  required String amount,
  required String kcal,
}) {
  final values = [
    for (final letters in ['F ', 'KH ', 'E ']) _in(row, _startsWith(letters)),
  ];
  final top = tester.getTopLeft(values.first).dy;
  for (final value in values) {
    expect(onOneLine(tester, value), isTrue, reason: 'no break in a value');
    expect(
      tester.getTopLeft(value).dy,
      closeTo(top, 0.5),
      reason: '$amount: F, KH and E on one line',
    );
  }
  final kcalText = _in(row, find.text(kcal));
  final amountText = _in(row, find.text(amount));
  final bar = tester.getRect(
    find.descendant(of: row, matching: find.byKey(AppKcalPicture.barKey)),
  );
  expect(bar.contains(tester.getCenter(kcalText)), isTrue);
  expect(
    tester.getRect(amountText).left,
    greaterThan(bar.right),
    reason: '"$amount" stands at the right',
  );
  expect(
    tester.getRect(amountText).bottom,
    lessThanOrEqualTo(top),
    reason: '$amount: the amount stands above that line',
  );
}

Finder _startsWith(String letters) => find.byWidgetPredicate(
  (widget) =>
      widget is RichText && widget.text.toPlainText().startsWith(letters),
  description: 'the value "$letters"',
);

void _expectColumnsLineUp(WidgetTester tester) {
  for (var i = 1; i < _rows.evaluate().length; i++) {
    for (final letters in ['F', 'KH', 'E']) {
      expect(
        columnX(tester, _rows.at(i), letters),
        closeTo(columnX(tester, _rows.at(0), letters), 0.5),
        reason: '"$letters" stands under "$letters"',
      );
    }
  }
}

void main() {
  setUpAll(loadAppFonts);

  for (final width in [360.0, 384.0]) {
    searchTest('K26 (P2): on ${width.round()} dp F, KH and E share the '
        'last line, also beside "10 Stück, 1250 g"', (tester) async {
      await openCollecting(
        tester,
        essen,
        theme: AppTheme.light(),
        width: width,
        hits: [
          hit(
            'Apfel',
            brand: 'Vergro',
            serving: 200,
            nutrition: label(kcal: 52, fat: 0.5, carbs: 11.2, protein: 0.5),
          ),
        ],
        vorrat: [
          _bread(),
          vorratFood(
            'Apfel',
            left: 10,
            unit: InventoryAmountUnit.piece,
            serving: 125,
            nutrition: label(kcal: 52, fat: 0.3, carbs: 11.4, protein: 0.3),
          ),
        ],
      );
      for (final (word, row) in [
        ('Apfel', 'Apfel'),
        ('Apfel', 'Vergro'),
        ('Test Brot', 'Test Brot'),
      ]) {
        await typeSearch(tester, word);
        await collect(tester, row);
      }
      expect(
        find.text('zusammen 1.419 kcal'),
        findsOneWidget,
        reason: 'the bar with the thousands dot (P3)',
      );
      await openList(tester, 3);

      expect(
        find.text('Ins Tagebuch 1.419 kcal'),
        findsOneWidget,
        reason: 'the button with the thousands dot (P3)',
      );
      _expectOneValueLine(
        tester,
        _rows.at(0),
        amount: '1 Stück, 125 g',
        kcal: '65 kcal',
      );
      _expectOneValueLine(
        tester,
        _rows.at(1),
        amount: '200 g',
        kcal: '104 kcal',
      );
      _expectOneValueLine(
        tester,
        _rows.at(2),
        amount: '500 g',
        kcal: '1.250 kcal',
      );
      _expectColumnsLineUp(tester);
      // The third row has no brand, the second has one.
      expect(
        tester.getSize(_rows.at(2)).height,
        lessThanOrEqualTo(tester.getSize(_rows.at(1)).height),
        reason: 'no extra height without a brand',
      );

      await tester.tap(find.text('1 Stück, 125 g'));
      await settle(tester);
      await typeInSheet(tester, '1250');
      await tester.tap(find.text('Übernehmen'));
      await settle(tester);
      _expectOneValueLine(
        tester,
        _rows.at(0),
        amount: '10 Stück, 1250 g',
        kcal: '650 kcal',
      );
      _expectColumnsLineUp(tester);
      expect(tester.takeException(), isNull, reason: 'no overflow');
    });
  }

  searchTest('K24 (P3): one food of 1.250 kcal reads with the dot in the bar', (
    tester,
  ) async {
    await openCollecting(tester, essen, vorrat: [_bread()]);
    await typeSearch(tester, 'Test Brot');
    await collect(tester, 'Test Brot');
    expect(find.text('1.250 kcal'), findsWidgets);
    expect(find.textContaining('1250 kcal'), findsNothing);
  });

  searchTest('K24 (P3): in English it reads "1,250 kcal"', (tester) async {
    await openCollecting(
      tester,
      essen,
      vorrat: [_bread()],
      locale: const Locale('en'),
    );
    await typeSearch(tester, 'Test Brot');
    await tester.tap(find.bySemanticsLabel('Add Test Brot'));
    await settle(tester);
    await tester.tap(find.bySemanticsLabel('Open list, 1 collected').first);
    await settle(tester);
    expect(find.text('1,250 kcal'), findsWidgets);
    expect(find.text('To diary 1,250 kcal'), findsOneWidget);
  });
}
