// K85 to K87 (Look, #940, user 2026-12-24, "nehmen k2"): the hit row with the
// kcal bar below the picture. K85 says how it is built and where each thing
// stands, K86 how long names and small widths hold, K87 how it holds at large
// text (above 1.3 the name stands on top of the picture, proposal 2026-12-24),
// and K40 (D) how the screen reader reads it. Measured with the app
// fonts; every expectation is something the user sees: the places of the
// texts, not how they are built.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/plain_words_layout.dart';
import '../support/fake_search_vorrat.dart';
import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'k62_a1_support.dart';
import 'k85_support.dart';
import 'r3_rows_helpers.dart';
import 'replace_sheet_support.dart';
import 'search_hub_scenario.dart';

const _code = '4012345678901';
final InventoryItem _quark = _recent(
  'Speisequark Magerstufe',
  values: (68, 0.2, 4.1, 12),
  left: 1500,
  weight: '500 g',
);
const List<String> _themes = ['light', 'dark'];

/// A hit's label: "212 kcal", F 3,5, KH 40,1, E 6,5.
final GlobalFoodNutrition _hitLabel = label(
  kcal: 212,
  fat: 3.5,
  carbs: 40.1,
  protein: 6.5,
);

InventoryItem _recent(
  String name, {
  required (double, double, double, double) values,
  int left = 500,
  int? initial,
  String? weight,
  InventoryAmountUnit unit = InventoryAmountUnit.gram,
}) => vorratFood(
  name,
  manual: true,
  left: left,
  initial: initial,
  weight: weight,
  unit: unit,
  nutrition: label(
    kcal: values.$1,
    fat: values.$2,
    carbs: values.$3,
    protein: values.$4,
  ),
);

/// "Zuletzt" of [way] with [items]; the row of the first item.
Future<Finder> _openRecent(
  WidgetTester tester,
  List<InventoryItem> items, {
  String way = 'Vorrat',
  double width = 384,
  double scale = 1,
  ThemeData? theme,
}) async {
  await openSearch(
    tester,
    ways[way]!,
    vorrat: items,
    width: width,
    textScale: scale,
    theme: theme ?? AppTheme.light(),
  );
  return rowWith(items.first.name);
}

/// A place a food row stands in (the table of K85: "the same row in each
/// place").
typedef _Place = ({
  String label,
  Future<Finder> Function(WidgetTester, bool dark) open,
  String fragment,
  String kcal,
  (String, String, String) values,
  bool plus,
  bool stock,
});

ThemeData _theme(bool dark) => dark ? AppTheme.dark() : AppTheme.light();

Future<Finder> _typedHit(
  WidgetTester tester,
  bool dark,
  String way, {
  String? size,
}) async {
  await openSearch(
    tester,
    way == 'Beleg' ? beleg('HAFERFL ZART') : ways[way]!,
    width: 384,
    theme: _theme(dark),
    hits: [hit('Brot', brand: 'Vergro', size: size, nutrition: _hitLabel)],
  );
  await typeSearch(tester, 'Brot');
  return rowWith('Vergro');
}

final _places = <_Place>[
  for (final way in ['Essen', 'Vorrat'])
    (
      label: '$way, "Zuletzt"',
      open: (tester, dark) => _openRecent(
        tester,
        [_recent('Apfel', values: (58, 0.5, 11.7, 0.4), weight: '500 g')],
        way: way,
        theme: _theme(dark),
      ),
      fragment: 'Apfel',
      kcal: '58 kcal',
      values: ('0,5', '11,7', '0,4'),
      plus: true,
      stock: true,
    ),
  (
    label: 'Essen, brand hit',
    open: (tester, dark) => _typedHit(tester, dark, 'Essen'),
    fragment: 'Vergro',
    kcal: '212 kcal',
    values: ('3,5', '40,1', '6,5'),
    plus: true,
    stock: false,
  ),
  (
    label: 'Vorrat, brand hit',
    open: (tester, dark) => _typedHit(tester, dark, 'Vorrat', size: '500 g'),
    fragment: 'Vergro',
    kcal: '212 kcal',
    values: ('3,5', '40,1', '6,5'),
    plus: true,
    stock: false,
  ),
  for (final way in ['Beleg', 'Kombinieren'])
    (
      label: way,
      open: (tester, dark) => _typedHit(tester, dark, way, size: '500 g'),
      fragment: 'Vergro',
      kcal: '212 kcal',
      values: ('3,5', '40,1', '6,5'),
      plus: false,
      stock: false,
    ),
  (
    label: 'the hit of a scanned barcode (Essen)',
    open: (tester, dark) async {
      await openCollecting(
        tester,
        essen,
        width: 384,
        theme: _theme(dark),
        hits: [
          foodHit(
            'Cola Zero',
            brand: 'Coca',
            code: _code,
            serving: 330,
            nutrition: _hitLabel,
          ),
        ],
        scanBarcode: ({required context}) async => _code,
      );
      await tester.tap(find.bySemanticsLabel('Scannen').first);
      await settle(tester);
      return rowWith('Cola Zero', or: 'Coca');
    },
    fragment: 'Cola',
    kcal: '212 kcal',
    values: ('3,5', '40,1', '6,5'),
    plus: true,
    stock: false,
  ),
  (
    label: 'the sheet "Produkt ersetzen"',
    open: (tester, dark) async {
      await openReplace(tester, hits: [skyrMilprima()], width: 384, dark: dark);
      await typeSearch(tester, 'Skyr');
      return rowWith('Milprima');
    },
    fragment: 'Milprima',
    kcal: '58 kcal',
    values: ('0,5', '4', '10'),
    plus: false,
    stock: false,
  ),
];

/// K85 points 1 to 4: where picture and bar, name, stock text, F, KH, E,
/// amount and plus stand in [row].
void _expectBuild(WidgetTester tester, Finder row, _Place place) {
  final bar = barRect(tester, row);
  expectBarText(tester, row, place.kcal);
  final name = tester.getRect(
    find
        .descendant(of: row, matching: find.textContaining(place.fragment))
        .first,
  );
  expect(
    name.left,
    greaterThanOrEqualTo(bar.right + 4),
    reason: 'the name stands right of the picture with its bar (1, 2)',
  );
  expect(name.center.dy, lessThan(bar.top), reason: 'the name is line 1');
  final m = macros(tester, row, place.values);
  for (final rect in [m.f, m.kh, m.e]) {
    expect(rect.center.dy, closeTo(bar.center.dy, 3), reason: 'level (3)');
    expect(rect.left, greaterThanOrEqualTo(bar.right + 4), reason: 'right (3)');
  }
  expect(name.bottom, lessThanOrEqualTo(m.f.top + 1), reason: 'above line 2');
  expect(m.f.right, lessThanOrEqualTo(m.kh.left), reason: 'F before KH');
  expect(m.kh.right, lessThanOrEqualTo(m.e.left), reason: 'KH before E');

  final amount = amountIn(tester, row);
  expect(amount, isNotNull, reason: 'the amount at the right end of line 2');
  expect(amount!.rect.left, greaterThanOrEqualTo(m.e.right + 4));
  final buttons = find.descendant(of: row, matching: find.byType(IconButton));
  if (place.plus) {
    expect(buttons, findsOneWidget, reason: 'the plus stands beside the row');
    final plus = tester.getRect(buttons);
    expect(plus.left, greaterThanOrEqualTo(amount.rect.right - 0.5));
    expect(
      plus.center.dy,
      inInclusiveRange(tester.getRect(row).top, tester.getRect(row).bottom),
    );
  } else {
    expect(buttons, findsNothing, reason: 'no plus here (K28)');
    expect(
      tester.getRect(row).right - amount.rect.right,
      lessThan(24),
      reason: 'without a plus the text ends flush right',
    );
  }
  final stock = find.descendant(of: row, matching: find.textContaining(' da'));
  if (place.stock) {
    final rect = tester.getRect(stock.first);
    expect(rect.top, closeTo(name.top, 4), reason: 'the stock text: line 1');
    expect(rect.center.dy, lessThan(bar.top), reason: 'not in line 2');
    expect(rect.right, closeTo(amount.rect.right, 1.5), reason: 'right end');
    expect(name.right, lessThanOrEqualTo(rect.left), reason: 'name wraps');
  } else {
    expect(stock, findsNothing);
  }
  // Must not: kcal anywhere but in the bar, a size behind the name.
  for (final part in placed(tester, row)) {
    if (part.text.contains('kcal')) {
      expect(bar.contains(part.rect.center), isTrue, reason: part.text);
    }
    expect(part.text, isNot(contains('·')), reason: 'no size behind the name');
  }
  expect(
    tester.getRect(row).height,
    inInclusiveRange(62, 68),
    reason: 'about 65 dp high (K85)',
  );
  expectRowWhole(tester, row, 384);
}

void main() {
  setUpAll(loadAppFonts);

  for (final place in _places) {
    for (final mode in _themes) {
      searchTest('K85: ${place.label}, $mode: picture and bar left, name and '
          'F, KH, E and the amount right, the plus at the end', (tester) async {
        final row = await place.open(tester, mode == 'dark');
        _expectBuild(tester, row, place);
      });
    }
  }

  searchTest('K85/K45: collecting a food keeps the row as it is, the plus '
      'becomes the check mark in the same place', (tester) async {
    await openCollecting(
      tester,
      essen,
      width: 384,
      theme: AppTheme.light(),
      hits: [hit('Brot', brand: 'Vergro', nutrition: _hitLabel)],
    );
    await typeSearch(tester, 'Brot');
    final row = rowWith('Vergro');
    final plus = find.descendant(of: row, matching: find.byType(IconButton));
    final before = (tester.getRect(plus), barRect(tester, row));
    final amount = amountIn(tester, row)!.rect;
    await collect(tester, 'Vergro');
    await typeSearch(tester, 'Brot');

    expect(find.bySemanticsLabel('Vergro ist dabei'), findsOneWidget);
    expect(tester.getRect(plus), before.$1);
    expect(barRect(tester, row), before.$2);
    expect(amountIn(tester, row)!.rect, amount);
  });

  group('one width for all bars of the page (K85)', () {
    Future<List<double>> widthsOf(
      WidgetTester tester,
      List<double> kcals,
    ) async {
      await _openRecent(tester, [
        for (final (i, kcal) in kcals.indexed)
          _recent('Essen$i', values: (kcal, 1, 2, 3)),
      ], way: 'Essen');
      return barWidths(tester);
    }

    for (final (kcals, low, high) in [
      ([58.0, 154.0, 900.0], 50.0, 58.0),
      ([3480.0, 6230.0, 58.0], 60.0, 68.0),
    ]) {
      searchTest('K85: "Zuletzt" with $kcals kcal: every bar as wide as the '
          'longest text needs, about ${(low + high) ~/ 2} dp', (tester) async {
        final widths = await widthsOf(tester, kcals);
        expect(widths, hasLength(kcals.length));
        expect(widths.toSet(), hasLength(1), reason: 'one width: $widths');
        expect(widths.first, inInclusiveRange(low, high));
      });
    }

    searchTest('K85: "58 kcal" and "68 kcal" get the width for "888 kcal"', (
      tester,
    ) async {
      final small = await widthsOf(tester, [58, 68]);
      final wide = await widthsOf(tester, [58, 888]);
      expect(small.toSet(), hasLength(1), reason: 'one width: $small');
      expect(small.first, closeTo(wide.first, 0.5), reason: 'never narrower');
    });

    searchTest('K85: card and brand rows have the same width, a row without '
        'kcal has none and its name starts where the others start', (
      tester,
    ) async {
      await openSearch(
        tester,
        ways['Essen']!,
        width: 384,
        theme: AppTheme.light(),
        vorrat: [
          vorratFood(
            'Apfel',
            left: 3,
            unit: InventoryAmountUnit.piece,
            nutrition: label(kcal: 58, fat: 0.5, carbs: 11.7, protein: 0.4),
          ),
        ],
        hits: [
          hit(
            'Apfel',
            brand: 'Vergro',
            nutrition: label(kcal: 3480, fat: 10, carbs: 720, protein: 100),
          ),
          hit('Apfel', brand: 'Lidl'),
        ],
      );
      await typeSearch(tester, 'Apfel');

      final widths = barWidths(tester);
      expect(widths, hasLength(2), reason: 'the card row and Vergro');
      expect(widths.toSet(), hasLength(1), reason: 'one width: $widths');
      expect(widths.first, inInclusiveRange(60, 68), reason: '"3.480 kcal"');
      final lidl = rowWith('Lidl');
      expect(kcalBar(lidl), findsNothing, reason: 'no kcal, no bar (L2)');
      expect(
        nameStart(tester, lidl, 'Lidl'),
        closeTo(nameStart(tester, rowWith('Vergro'), 'Vergro'), 0.5),
        reason: 'the name starts at the same distance as with a bar',
      );
      expect(nameStart(tester, lidl, 'Lidl'), greaterThan(widths.first));
    });

    searchTest('K85: a row with kcal but no fat value keeps the bar and the '
        'width of the others', (tester) async {
      final row = await _openRecent(tester, [
        vorratFood(
          'Energydrink',
          manual: true,
          nutrition: label(kcal: 42, carbs: 11, protein: 0),
        ),
        _recent('Apfel', values: (58, 0.5, 11.7, 0.4)),
      ], way: 'Essen');

      expectBarText(tester, row, '42 kcal');
      expect(barWidths(tester).toSet(), hasLength(1));
    });

    searchTest('K85: after a new search from "3.480 kcal" to "58 kcal" the '
        'width is the one for "888 kcal" again', (tester) async {
      await openSearch(
        tester,
        ways['Essen']!,
        width: 384,
        theme: AppTheme.light(),
        vorrat: [
          vorratFood(
            'Mehl',
            nutrition: label(kcal: 3480, fat: 10, carbs: 720, protein: 100),
          ),
          vorratFood(
            'Apfel',
            nutrition: label(kcal: 58, fat: 0.5, carbs: 11.7, protein: 0.4),
          ),
        ],
      );
      await typeSearch(tester, 'Mehl');
      final wide = barWidths(tester);
      await typeSearch(tester, 'Apfel');
      final narrow = barWidths(tester);

      expect(wide.first, inInclusiveRange(60, 68));
      expect(narrow, hasLength(1));
      expect(narrow.first, inInclusiveRange(50, 58), reason: '"888 kcal"');
    });
  });

  group('K86: long names wrap, small widths hold', () {
    // Each case: the width, the item, what the row shows (the table of K86).
    final cases =
        <
          ({
            String label,
            double width,
            InventoryItem item,
            String kcal,
            (String, String, String) values,
            String stock,
            Pattern amount,
          })
        >[
          (
            label: '"Mehl Type 405", "3.480 kcal"',
            width: 360,
            item: _recent(
              'Mehl Type 405',
              values: (3480, 10.2, 723.5, 102.8),
              left: 1000,
              weight: '1 kg',
            ),
            kcal: '3.480 kcal',
            values: ('10,2', '723,5', '102,8'),
            stock: '1 kg da',
            amount: '1 kg',
          ),
          (
            label: '"Bunte Eier", 10 Stück, "9 Stück da"',
            width: 360,
            item: _recent(
              'Bunte Eier',
              values: (154, 11, 0.8, 13),
              left: 9,
              initial: 10,
              unit: InventoryAmountUnit.piece,
            ),
            kcal: '154 kcal',
            values: ('11', '0,8', '13'),
            stock: '9 Stück da',
            amount: RegExp('Stück'),
          ),
          (
            label: '"Speisequark Magerstufe", "1,5 kg da"',
            width: 360,
            item: _quark,
            kcal: '68 kcal',
            values: ('0,2', '4,1', '12'),
            stock: '1,5 kg da',
            amount: '500 g',
          ),
          (
            label: '"Apfel-Aprikosenmark REWE Bio", "360 g da"',
            width: 360,
            item: _recent(
              'Apfel-Aprikosenmark REWE Bio',
              values: (78, 0.2, 17.9, 0.4),
              left: 360,
              weight: '360 g',
            ),
            kcal: '78 kcal',
            values: ('0,2', '17,9', '0,4'),
            stock: '360 g da',
            amount: '360 g',
          ),
          (
            label: '"Erdnussmus", "6.230 kcal" on 384 dp',
            width: 384,
            item: _recent(
              'Erdnussmus',
              values: (6230, 514.3, 119.2, 264.1),
              left: 1500,
              weight: '1 kg',
            ),
            kcal: '6.230 kcal',
            values: ('514,3', '119,2', '264,1'),
            stock: '1,5 kg da',
            amount: '1 kg',
          ),
          (
            label: 'the same "Erdnussmus" on 360 dp',
            width: 360,
            item: _recent(
              'Erdnussmus',
              values: (6230, 514.3, 119.2, 264.1),
              left: 1500,
              weight: '1 kg',
            ),
            kcal: '6.230 kcal',
            values: ('514,3', '119,2', '264,1'),
            stock: '1,5 kg da',
            amount: '1 kg',
          ),
        ];

    for (final c in cases) {
      searchTest('K86: ${c.width.round()} dp, ${c.label}: nothing cut, bar '
          'and line 2 level beside a name of one line, the stock text beside '
          'the name', (tester) async {
        final row = await _openRecent(tester, [c.item], width: c.width);
        final bar = barRect(tester, row);
        expectBarText(tester, row, c.kcal);
        final name = find.descendant(
          of: row,
          matching: find.textContaining(c.item.name),
        );
        final nameRect = tester.getRect(name.first);
        final m = macros(tester, row, c.values);
        if (linesOf(tester, name) == 1) {
          expect(m.f.center.dy, closeTo(bar.center.dy, 3), reason: 'level');
        } else {
          // Changed 2026-12-29: beside a long name the piece stands in the
          // middle of the row, not at its bottom.
          final piece = _pieceRect(tester, row);
          expect(
            piece.center.dy,
            closeTo((nameRect.top + m.f.bottom) / 2, 2),
            reason: 'in the middle',
          );
        }
        expect(nameRect.bottom, lessThanOrEqualTo(m.f.top + 1));
        expect(m.f.top, closeTo(m.e.top, 1), reason: 'F, KH, E in one line');
        expect(m.kh.top, closeTo(m.e.top, 1));

        final amount = amountIn(tester, row);
        if (amount != null) {
          expect(amount.text.replaceAll('\u00A0', ' '), matches(c.amount));
        }
        // The amount is in line 2, or, where line 2 is full, alone below it.
        final stock = tester.getRect(
          find.descendant(of: row, matching: find.text(c.stock)),
        );
        expect(stock.top, lessThan(m.f.top), reason: 'stock: line 1');
        expect(nameRect.right, lessThanOrEqualTo(stock.left + 0.5));
        expect(onOneLine(tester, find.text(c.stock)), isTrue);
        expectRowWhole(tester, row, c.width);
      });
    }

    searchTest('K86: 360 dp, "Speisequark Magerstufe" stands on two lines '
        'beside "1,5 kg da", both whole', (tester) async {
      final row = await _openRecent(tester, [cases[2].item], width: 360);
      final name = find.descendant(
        of: row,
        matching: find.textContaining('Speisequark'),
      );

      expect(linesOf(tester, name), 2);
      expectTextWhole(tester, name);
      expectTextWhole(tester, find.text('1,5 kg da'));
    });

    searchTest('K86: 360 dp, the wide "Erdnussmus": where line 2 does not '
        'fit, the amount goes below, F, KH, E stay in one line', (
      tester,
    ) async {
      final row = await _openRecent(tester, [cases.last.item], width: 360);
      final m = macros(tester, row, cases.last.values);
      final amount = tokenRect(tester, row, '1 kg');

      expect(m.f.top, closeTo(m.e.top, 1), reason: 'F, KH, E in one line');
      if ((amount.center.dy - m.f.center.dy).abs() > 3) {
        expect(amount.top, greaterThanOrEqualTo(m.f.bottom - 1));
        expect(amount.right, greaterThan(m.e.right), reason: 'at the right');
      }
      expectRowWhole(tester, row, 360);
    });
  });

  group('K87: large text, 360 dp', () {
    Future<Finder> open(WidgetTester tester, List<InventoryItem> items) =>
        _openRecent(tester, items, width: 360, scale: 2, way: 'Essen');

    searchTest('K87: "Apfel", 58 kcal, "90 g": the kcal whole in the bar, F, '
        'KH, E in order, "90 g" whole, nothing overflows', (tester) async {
      final row = await open(tester, [
        _recent('Apfel', values: (58, 0.5, 11.7, 0.4)),
      ]);
      final bar = barRect(tester, row);
      expectBarText(tester, row, '58 kcal');
      final m = macros(tester, row, ('0,5', '11,7', '0,4'));

      expect(bar.left, lessThan(m.f.left), reason: 'kcal left of F, KH, E');
      expect(m.f.center.dy, lessThanOrEqualTo(bar.center.dy + 1));
      // In reading order: F, then KH, then E (they may wrap).
      for (final (a, b) in [(m.f, m.kh), (m.kh, m.e)]) {
        expect(
          a.top < b.top - 1 || (a.top <= b.top + 1 && a.right <= b.left),
          isTrue,
          reason: 'F before KH before E',
        );
      }
      final amount = amountIn(tester, row) ?? _belowLine2(tester, row, m);
      expect(amount.rect.right, greaterThan(m.f.right), reason: 'at the right');
      expectRowWhole(tester, row, 360);
    });

    searchTest('K87: "3.480 kcal" whole on one line in a wider bar, every bar '
        'of the page as wide', (tester) async {
      final row = await open(tester, [
        _recent(
          'Mehl Type 405',
          values: (3480, 1, 2, 3),
          left: 1000,
          weight: '1 kg',
        ),
        _recent('Apfel', values: (58, 0.5, 11.7, 0.4)),
      ]);
      expectBarText(tester, row, '3.480 kcal');
      final widths = barWidths(tester);

      expect(widths, hasLength(2));
      expect(widths.toSet(), hasLength(1), reason: 'one width: $widths');
      expect(widths.first, greaterThan(64), reason: 'grown with the text');
      expectRowWhole(tester, row, 360);
    });

    for (final (what, nutrition, kcal) in [
      (
        '"Energydrink", 42 kcal, no fat value',
        label(kcal: 42, carbs: 11, protein: 0),
        '42 kcal',
      ),
      ('"Energydrink", no kcal value', label(carbs: 11, protein: 0), null),
    ]) {
      searchTest('K87: $what: "Nährwerte fehlen" whole, the pencil beside '
          'it', (tester) async {
        final row = await open(tester, [
          vorratFood('Energydrink', manual: true, nutrition: nutrition),
        ]);

        if (kcal == null) {
          expect(kcalBar(row), findsNothing, reason: 'no bar without kcal');
        } else {
          expectBarText(tester, row, kcal);
        }
        final note = find.descendant(
          of: row,
          matching: find.text('Nährwerte fehlen'),
        );
        expectTextWhole(tester, note);
        final pencil = pencilIn(row);
        expect(pencil, findsOneWidget);
        expect(
          tester.getRect(pencil).left,
          greaterThanOrEqualTo(tester.getRect(note).right - 0.5),
          reason: 'beside the note, not over it',
        );
        expect(tester.getRect(pencil).right, lessThanOrEqualTo(360));
        expectRowWhole(tester, row, 360);
      });
    }
  });

  group('K87: above text size 1.3 the name stands on top', () {
    final items = [
      _quark,
      vorratFood(
        'Apfel',
        manual: true,
        left: 0,
        neverStocked: true,
        nutrition: label(kcal: 58, fat: 0.5, carbs: 11.7, protein: 0.4),
      ),
      vorratFood('Brühe', manual: true, nutrition: label()),
    ];

    searchTest('K87: 360 dp, text size 1.3: the name stays beside the '
        'picture', (tester) async {
      final row = await _openRecent(tester, [_quark], width: 360, scale: 1.3);
      final piece = _pieceRect(tester, row);
      final name = tester.getRect(
        find.descendant(of: row, matching: find.text(_quark.name)),
      );

      expect(name.left, greaterThanOrEqualTo(piece.right + 4));
      expect(name.top, lessThan(piece.bottom));
      expectRowWhole(tester, row, 360);
    });

    for (final scale in [1.4, 2.0]) {
      searchTest('K87: 360 dp, text size $scale: in every row the name over '
          'the picture, F, KH, E and the amount beside it', (tester) async {
        await _openRecent(tester, items, width: 360, scale: scale);

        for (final item in items) {
          final row = rowWith(item.name);
          final name = find.descendant(of: row, matching: find.text(item.name));
          _expectNameOnTop(tester, row, name);
          expectRowWhole(tester, row, 360);
        }

        final quark = rowWith(_quark.name);
        final name = find.descendant(
          of: quark,
          matching: find.text(_quark.name),
        );
        expect(
          _linesOfWord(tester, name, 'Speisequark'),
          1,
          reason: 'no break inside a word',
        );
        final piece = _pieceRect(tester, quark);
        final nameRect = tester.getRect(name);
        final stock = tester.getRect(
          find.descendant(of: quark, matching: find.text('1,5 kg da')),
        );
        expect(stock.bottom, lessThanOrEqualTo(piece.top + 0.5));
        expect(
          stock.left >= nameRect.right - 0.5 ||
              stock.top >= nameRect.bottom - 0.5,
          isTrue,
          reason: 'the stock text beside the name or below it',
        );
        final m = macros(tester, quark, ('0,2', '4,1', '12'));
        final amount = tokenRect(tester, quark, '500 g');
        // Values in one line stay level with the kcal bar (K85 point 3).
        if ((m.f.top - m.e.top).abs() < 1) {
          expect(
            m.f.center.dy,
            closeTo(barRect(tester, quark).center.dy, 3),
            reason: 'level with the bar',
          );
        }
        for (final rect in [m.f, m.kh, m.e, amount]) {
          expect(rect.left, greaterThanOrEqualTo(piece.right + 4));
          expect(rect.top, greaterThanOrEqualTo(piece.top - 1));
        }
        expect(
          stock.right,
          closeTo(amount.right, 1.5),
          reason: 'the whole width: up to the right end',
        );
      });
    }

    searchTest('K87: the sheet "Produkt ersetzen" at text size 2.0 builds its '
        'rows the same way', (tester) async {
      await openReplace(
        tester,
        hits: [skyrMilprima()],
        width: 360,
        textScale: 2,
      );
      await typeSearch(tester, 'Skyr');
      final row = rowWith('Milprima');

      _expectNameOnTop(
        tester,
        row,
        find.descendant(of: row, matching: find.textContaining('Milprima')),
      );
      expectRowWhole(tester, row, 360);
    });
  });

  group('K40 (D): the screen reader reads a row once, in order', () {
    searchTest('K40: Vorrat, "Speisequark Magerstufe"', (tester) async {
      await _openRecent(tester, [_quark]);

      expect(
        find.bySemanticsLabel(
          'Speisequark Magerstufe, 68 kcal je 100 g, Fett 0,2, '
          'Kohlenhydrate 4,1, Eiweiß 12, 500 g, 1,5 kg da',
        ),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(RegExp('68 kcal')), findsOneWidget);
      for (final letters in ['F', 'KH', 'E']) {
        expect(find.bySemanticsLabel(letters), findsNothing);
      }
    });

    searchTest('K40: Essen, generic "Apfel"', (tester) async {
      await openSearch(
        tester,
        ways['Essen']!,
        width: 384,
        theme: AppTheme.light(),
        off: await serverWith(eaten: [fixtureApfel]),
      );
      await typeSearch(tester, 'Apfel');

      expect(
        find.bySemanticsLabel(
          'Apfel, 58 kcal je 100 g, Fett 0,5, Kohlenhydrate 11,7, '
          'Eiweiß 0,4, 90 g',
        ),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(RegExp('58 kcal')), findsOneWidget);
    });

    for (final (nutrition, text) in [
      (
        label(kcal: 42, carbs: 11, protein: 0),
        'Energydrink, 42 kcal je 100 g, '
            'Nährwerte fehlen',
      ),
      (label(carbs: 11, protein: 0), 'Energydrink, Nährwerte fehlen'),
    ]) {
      searchTest('K40: "$text"', (tester) async {
        await _openRecent(tester, [
          vorratFood('Energydrink', manual: true, nutrition: nutrition),
        ], way: 'Essen');

        expect(find.bySemanticsLabel(text), findsOneWidget);
      });
    }
  });
}

/// The place of the picture with its kcal bar in [row].
Rect _pieceRect(WidgetTester tester, Finder row) => tester.getRect(
  find.descendant(of: row, matching: find.byType(AppKcalPicture)),
);

/// The text [name] starts at the left edge of the picture and ends above it.
void _expectNameOnTop(WidgetTester tester, Finder row, Finder name) {
  final piece = _pieceRect(tester, row);
  final rect = tester.getRect(name);
  expect(rect.left, closeTo(piece.left, 0.5), reason: 'the whole width');
  expect(rect.bottom, lessThanOrEqualTo(piece.top + 0.5), reason: 'above');
}

/// How many lines [word] takes in the text [finder] finds.
int _linesOfWord(WidgetTester tester, Finder finder, String word) {
  final paragraph = tester.renderObject<RenderParagraph>(finder);
  final start = paragraph.text.toPlainText().indexOf(word);
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: start, extentOffset: start + word.length),
  );
  return {for (final box in boxes) box.top.round()}.length;
}

/// The amount of [row] when it stands alone in a line below F, KH and E.
Placed _belowLine2(
  WidgetTester tester,
  Finder row,
  ({Rect f, Rect kh, Rect e}) m,
) => placed(tester, row).firstWhere(
  (part) =>
      part.rect.top >= m.f.bottom - 1 &&
      part.rect.left >= barRect(tester, row).right &&
      RegExp(r'\d').hasMatch(part.text) &&
      !part.text.contains('kcal') &&
      !part.text.contains(' da'),
);
