import 'package:flutter_test/flutter_test.dart';

import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';

// Source: K106 in lib/features/inventory/CRITERIA.md (#1062): picking from
// the portion list. After every pick the list is closed, the keyboard is
// open and the whole number is selected.

final EatenBefore _last = ateBefore('Bio Magerquark Natur', amount: 250);

Future<void> _pick(WidgetTester tester, String row) async {
  await openPortionList(tester);
  await pickPortion(tester, row);
}

void _expectAfter(WidgetTester tester, String number, String field) {
  expect(
    find.byKey(eatDockPortionListKey),
    findsNothing,
    reason: 'list closed',
  );
  expect(numberText(tester), number);
  expect(portionFieldText(tester), field);
  expect(keyboardOpen(tester), isTrue, reason: 'the keyboard is open');
  expect(
    numberSelected(tester),
    isTrue,
    reason: 'the whole number is selected',
  );
}

void main() {
  testWidgets(
    'K106: "Gramm", 250: I pick "Portion 150 g": 1, "Portion (150 g)"',
    (tester) async {
      await openItemPage(tester, magerquark(), before: [_last]);
      expectOpensReady(tester, number: '250');
      expect(portionFieldText(tester), 'Gramm');
      await _pick(tester, 'Portion (150 g)');
      _expectAfter(tester, '1', 'Portion (150 g)');
    },
  );

  testWidgets('K106: "Portion (150 g)", 2: I pick "Gramm": 300, "Gramm"', (
    tester,
  ) async {
    await openItemPage(tester, magerquark());
    expectOpensReady(tester);
    expect(portionFieldText(tester), 'Portion (150 g)');
    await pressKeys(tester, ['2']);
    await _pick(tester, 'Gramm');
    _expectAfter(tester, '300', 'Gramm');
  });

  testWidgets('K106: "Klein (90 g)", 3: I pick "Mittel 125 g": 1, "Mittel '
      '(125 g)"', (tester) async {
    await openApfelPage(tester);
    expectOpensReady(tester);
    expect(portionFieldText(tester), 'Klein (90 g)');
    await pressKeys(tester, ['3']);
    await _pick(tester, 'Mittel (125 g)');
    _expectAfter(tester, '1', 'Mittel (125 g)');
  });

  testWidgets('K106: "Portion (150 g)", 1: I pick "Zuletzt 250 g": 250, '
      '"Gramm"', (tester) async {
    await openItemPage(tester, magerquark(), before: [_last]);
    await _pick(tester, 'Portion (150 g)');
    _expectAfter(tester, '1', 'Portion (150 g)');
    await _pick(tester, 'Zuletzt (250 g)');
    _expectAfter(tester, '250', 'Gramm');
  });

  testWidgets('K106: "Gramm", 80: I pick "Alles 320 g": 320, "Gramm"', (
    tester,
  ) async {
    await openItemPage(tester, magerquark());
    await _pick(tester, 'Gramm');
    await pressKeys(tester, ['8', '0']);
    expect(numberText(tester), '80');
    await _pick(tester, 'Alles (320 g)');
    _expectAfter(tester, '320', 'Gramm');
  });

  group('K106: packs of 500 g, 1000 g left', () {
    Future<void> open(WidgetTester tester) =>
        openItemPage(tester, skyr(left: 1000, initial: 1000, quantity: 2));

    testWidgets('K106: "Gramm", 80: I pick "Packung 500 g": 1, "Packung (500 '
        'g)"', (tester) async {
      await open(tester);
      await _pick(tester, 'Gramm');
      await pressKeys(tester, ['8', '0']);
      await _pick(tester, 'Packung (500 g)');
      _expectAfter(tester, '1', 'Packung (500 g)');
    });

    testWidgets('K106: "Packung (500 g)", 1: I pick "¼ Packung 125 g": 1, '
        '"¼ Packung (125 g)"', (tester) async {
      await open(tester);
      await _pick(tester, 'Packung (500 g)');
      await _pick(tester, '¼ Packung (125 g)');
      _expectAfter(tester, '1', '¼ Packung (125 g)');
    });

    testWidgets('K106: "Packung (500 g)", 2: I pick "Gramm": 1000, "Gramm"', (
      tester,
    ) async {
      await open(tester);
      await _pick(tester, 'Packung (500 g)');
      await pressKeys(tester, ['2']);
      await _pick(tester, 'Gramm');
      _expectAfter(tester, '1000', 'Gramm');
    });

    testWidgets('K106: "¼ Packung (125 g)" with 3 gives 375 g', (tester) async {
      await open(tester);
      await _pick(tester, '¼ Packung (125 g)');
      await pressKeys(tester, ['3']);
      await _pick(tester, 'Gramm');
      _expectAfter(tester, '375', 'Gramm');
    });
  });
}
