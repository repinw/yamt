// K51: in the Vorrat way, two hits "Haferflocken" of one brand with the same
// values and the sizes 380 g and 500 g are two rows. Each plus counts and
// ticks alone, for a searched code and for typed words; the check mark of one
// does not take the other out.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';

import '../support/fake_search_vorrat.dart';
import 'a2_support.dart';
import 'collect_scenario.dart';
import 'k51_code_support.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

OffProductSearchResult _pack(String size, {String? code}) => foodHit(
  'Haferflocken',
  brand: 'Kölln',
  size: size,
  code: code,
  nutrition: label(kcal: 372, fat: 7, carbs: 58, protein: 13),
);

final _plus = RegExp(r'dazunehmen$');
final _tick = RegExp(r'ist dabei$');

Finder _plusIn(int row) => find.descendant(
  of: searchRows.at(row),
  matching: find.bySemanticsLabel(_plus),
);
Finder _tickIn(int row) => find.descendant(
  of: searchRows.at(row),
  matching: find.bySemanticsLabel(_tick),
);

Future<void> _open(WidgetTester tester, {required bool scanned}) async {
  await openForCode(
    tester,
    ways['Vorrat']!,
    hits: scanned
        ? [_pack('380 g', code: scannedCode), _pack('500 g', code: scannedCode)]
        : const [],
    wordHits: scanned ? const [] : [_pack('380 g'), _pack('500 g')],
  );
}

Future<void> _search(WidgetTester tester, {required bool scanned}) async {
  if (scanned) {
    await scanCode(tester);
  } else {
    await typeSearch(tester, 'Haferflocken');
  }
}

Future<void> _tap(
  WidgetTester tester,
  Finder finder, {
  required bool scanned,
}) async {
  expect(finder, findsOneWidget);
  await tester.tap(finder);
  await settle(tester);
  await _search(tester, scanned: scanned); // the field is emptied (K22)
}

void main() {
  for (final scanned in [true, false]) {
    final how = scanned ? 'a searched code' : 'typed words';
    searchTest('K51: Vorrat, $how: two rows "380 g" and "500 g", the plus of '
        'the first counts and ticks it alone', (tester) async {
      await _open(tester, scanned: scanned);
      await _search(tester, scanned: scanned);
      expect(searchRows, findsNWidgets(2), reason: 'two sizes, two rows');
      for (final (row, size) in [(0, '380 g'), (1, '500 g')]) {
        expectTitle(tester, searchRows.at(row), ['Kölln', 'Haferflocken']);
        expect(
          endOf(tester, searchRows.at(row), ['Kölln', 'Haferflocken']),
          size,
          reason:
              'the size is at the right end of line 2, not behind the '
              'name (K50)',
        );
      }

      await _tap(tester, _plusIn(0), scanned: scanned);

      expect(barOf(1), findsWidgets, reason: 'count 1');
      expect(_tickIn(0), findsOneWidget, reason: 'the first is ticked');
      expect(_tickIn(1), findsNothing, reason: 'the second is not');
    });

    searchTest('K51: Vorrat, $how: then the plus of the second: count 2, '
        'both ticked', (tester) async {
      await _open(tester, scanned: scanned);
      await _search(tester, scanned: scanned);
      await _tap(tester, _plusIn(0), scanned: scanned);
      await _tap(tester, _plusIn(1), scanned: scanned);

      expect(barOf(2), findsWidgets, reason: 'count 2');
      expect(_tickIn(0), findsOneWidget);
      expect(_tickIn(1), findsOneWidget);
    });

    searchTest('K51: Vorrat, $how: the check mark of one does not take the '
        'other out', (tester) async {
      await _open(tester, scanned: scanned);
      await _search(tester, scanned: scanned);
      await _tap(tester, _plusIn(0), scanned: scanned);
      await _tap(tester, _plusIn(1), scanned: scanned);

      await _tap(tester, _tickIn(0), scanned: scanned);

      expect(barOf(1), findsWidgets, reason: 'count 1');
      expect(_tickIn(0), findsNothing, reason: 'the first is out');
      expect(_tickIn(1), findsOneWidget, reason: 'the second stays');
    });
  }
}
