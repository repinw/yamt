// K33 (round 5, A4, N11), K18, K50, K66, K73: a hit whose size from the
// source says only one piece ("1pcs") and names no weight has no package
// size. The hits here are read by the real parser from the server's own text,
// so that the rule of the weight resolver is tested through the page:
//  - the Vorrat plus asks "Wie viel Lasagne Bolognese?" and never takes
//    "1 Packung";
//  - the row shows no size;
//  - the product form has an empty package size and names it as missing;
//  - the receipt line (Beleg) gets an empty package size, never "1 Stück".
// Kept: "6pcs" (a real count), "1pcs" with a weight of 400 g.
import 'package:flutter/widgets.dart' show EditableText, Key, Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';

import 'a2_support.dart';
import 'collect_scenario.dart';
import 'k33_server_hit_support.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

OffProductSearchResult _lasagne({
  String weight = '1pcs',
  Object? quantity,
  String? quantityUnit,
  Map<String, Object> values = serverFullValues,
}) => serverHit(
  name: 'Lasagne Bolognese',
  brand: 'Betty Bossi',
  weight: weight,
  quantity: quantity,
  quantityUnit: quantityUnit,
  values: values,
);

const _weightField = Key('receipt_review_manual_weight_field');
const _nameField = Key('receipt_review_manual_name_field');

String _packageSize(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(_weightField),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

/// Taps the row of the Lasagne on its name.
Future<void> _tapRow(WidgetTester tester) async {
  final row = rowWith('Betty Bossi', or: 'Lasagne');
  expect(row, findsOneWidget, reason: 'the row of the Lasagne');
  await tester.tap(
    find.descendant(of: row, matching: find.textContaining('Lasagne')).first,
  );
  await settle(tester);
}

void main() {
  searchTest('K33 (A4): Vorrat, "Lasagne Bolognese", size "1pcs", no weight: '
      'the plus asks "Wie viel Lasagne Bolognese?", never "1 Packung"', (
    tester,
  ) async {
    await openCollecting(tester, ways['Vorrat']!, hits: [_lasagne()]);
    await typeSearch(tester, 'Lasagne');
    await tester.tap(find.bySemanticsLabel(RegExp('dazunehmen')));
    await settle(tester);

    expect(find.text('Wie viel Lasagne Bolognese?'), findsOneWidget);
    expect(find.textContaining('Packung'), findsNothing);
    expect(barOf(1), findsNothing, reason: 'nothing collected before I answer');
  });

  searchTest('K33 (A4): Vorrat, the same Lasagne with an empty '
      'product_quantity: the plus asks too', (tester) async {
    await openCollecting(
      tester,
      ways['Vorrat']!,
      hits: [_lasagne(quantity: '', quantityUnit: '')],
    );
    await typeSearch(tester, 'Lasagne');
    await tester.tap(find.bySemanticsLabel(RegExp('dazunehmen')));
    await settle(tester);

    expect(find.text('Wie viel Lasagne Bolognese?'), findsOneWidget);
  });

  searchTest('K33 (A4): Vorrat, the Lasagne: the row shows no size and '
      'nothing at the right end', (tester) async {
    await openCollecting(tester, ways['Vorrat']!, hits: [_lasagne()]);
    await typeSearch(tester, 'Lasagne');
    final row = rowWith('Betty Bossi', or: 'Lasagne');

    expectTitle(tester, row, ['Betty Bossi', 'Lasagne']);
    expect(endOf(tester, row, ['Betty Bossi', 'Lasagne']), '');
  });

  searchTest('K33 (A4): Vorrat, "1pcs" with 400 g from the source: the row '
      'says "400 g" at the right end of line 2, the plus takes '
      '"1 Packung, 400 g"', (tester) async {
    await openCollecting(
      tester,
      ways['Vorrat']!,
      hits: [_lasagne(quantity: 400, quantityUnit: 'g')],
    );
    await typeSearch(tester, 'Lasagne');
    final row = rowWith('Betty Bossi', or: 'Lasagne');
    expectTitle(tester, row, ['Betty Bossi', 'Lasagne']);
    expect(endOf(tester, row, ['Betty Bossi', 'Lasagne']), '400 g');
    await tester.tap(find.bySemanticsLabel(RegExp('dazunehmen')));
    await settle(tester);

    expect(textWithAnySpace('1 Packung, 400 g'), findsOneWidget);
    expect(find.text('Wie viel Lasagne Bolognese?'), findsNothing);
  });

  searchTest('K33 (A4): Vorrat, a hit with "6pcs": a real count, the plus '
      'takes "1 Packung, 6 Stück" without a question', (tester) async {
    await openCollecting(
      tester,
      ways['Vorrat']!,
      hits: [_lasagne(weight: '6pcs')],
    );
    await typeSearch(tester, 'Lasagne');
    await tester.tap(find.bySemanticsLabel(RegExp('dazunehmen')));
    await settle(tester);

    expect(textWithAnySpace('1 Packung, 6 Stück'), findsOneWidget);
    expect(find.text('Wie viel Lasagne Bolognese?'), findsNothing);
  });

  searchTest('K33 (A4, K19): Essen, the Lasagne without values: the row has '
      'a pencil, the form opens with an empty package size, named as '
      'missing, never "1 Stück"', (tester) async {
    await openCollecting(
      tester,
      essen,
      hits: [
        _lasagne(values: const {'energy-kcal_100g': 120}),
      ],
    );
    await typeSearch(tester, 'Lasagne');
    await _tapRow(tester);

    expect(find.byKey(_nameField), findsOneWidget, reason: 'the form opens');
    expect(_packageSize(tester), isEmpty, reason: 'the package size field');
    expect(find.textContaining('Stück'), findsNothing);
    expect(
      find.byWidgetPredicate((widget) {
        if (widget is! Text) return false;
        final text = widget.data ?? widget.textSpan?.toPlainText() ?? '';
        return text.startsWith('Noch offen') && text.contains('Packungsgröße');
      }),
      findsOneWidget,
      reason: 'the form names the package size as missing',
    );
  });

  searchTest('K33 (A4, K19): Essen, the Lasagne without values, "1pcs" with '
      '400 g: the form shows 400', (tester) async {
    await openCollecting(
      tester,
      essen,
      hits: [
        _lasagne(
          quantity: 400,
          quantityUnit: 'g',
          values: const {'energy-kcal_100g': 120},
        ),
      ],
    );
    await typeSearch(tester, 'Lasagne');
    await _tapRow(tester);

    expect(find.byKey(_nameField), findsOneWidget, reason: 'the form opens');
    expect(_packageSize(tester), contains('400'));
  });

  searchTest('K33 (A4, receipt scan): Beleg, the line "LASAGNE", 1 x, no '
      'weight: the picked Lasagne gives an empty package size, never '
      '"1 Stück"', (tester) async {
    await openCollecting(
      tester,
      beleg('LASAGNE'),
      hits: [
        _lasagne(values: const {'energy-kcal_100g': 120}),
      ],
    );
    await typeSearch(tester, 'Lasagne');
    await _tapRow(tester);

    expect(find.byKey(_nameField), findsOneWidget, reason: 'the form opens');
    expect(_packageSize(tester), isEmpty);
    expect(find.textContaining('Stück'), findsNothing);
  });

  searchTest('K33 (A4): Vorrat, the Lasagne ("1pcs", no weight, with values) '
      'opened by a tap on its row: the page "In den Vorrat" has no line '
      '"Packung: 1 Stück" or "Packung: 1pcs" and names the package size as '
      'missing', (tester) async {
    await openCollecting(tester, ways['Vorrat']!, hits: [_lasagne()]);
    await typeSearch(tester, 'Lasagne');
    await _tapRow(tester);

    expect(find.textContaining('Vorrat'), findsWidgets, reason: 'the page');
    expect(find.textContaining('Packung: 1'), findsNothing);
    expect(find.textContaining('1pcs'), findsNothing);
    expect(find.textContaining('1 Stück'), findsNothing);
    expect(
      find.byWidgetPredicate((widget) {
        if (widget is! Text) return false;
        final text = widget.data ?? widget.textSpan?.toPlainText() ?? '';
        return (text.startsWith('Noch offen') || text.startsWith('Fehlt')) &&
            text.contains('Packungsgröße');
      }),
      findsOneWidget,
      reason: 'the page names the package size as missing',
    );
  });
}
