import 'package:flutter_test/flutter_test.dart';

import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';

// Source: K103 in lib/features/inventory/CRITERIA.md (#1062): typing replaces
// the selected number. The page of "Bio Magerquark Natur", eaten 250 g last
// time, opens ready, so "250" is selected (K110).

final EatenBefore _last = ateBefore('Bio Magerquark Natur', amount: 250);

/// The kcal the head shows, e.g. "121 kcal" (K127, K139: not on the button).
bool _showsKcal(WidgetTester tester, String kcal) =>
    RegExp('(^|\\s)$kcal kcal').hasMatch(stripText(tester, eatHeadStrip));

void main() {
  testWidgets('K103: "250" selected, I press 1, 8, 0: the number is 180, not '
      '250180', (tester) async {
    await openItemPage(tester, magerquark(), before: [_last]);
    expectOpensReady(tester, number: '250');
    await pressKeys(tester, ['1', '8', '0']);
    expect(numberText(tester), '180');
  });

  testWidgets('K103: "250" selected, I press delete: the number is empty', (
    tester,
  ) async {
    await openItemPage(tester, magerquark(), before: [_last]);
    expectOpensReady(tester, number: '250');
    await pressKeys(tester, ['delete']);
    expect(numberText(tester), '');
  });

  testWidgets('K103: "180" typed, not selected, I press delete: the number is '
      '18', (tester) async {
    await openItemPage(tester, magerquark(), before: [_last]);
    expectOpensReady(tester, number: '250');
    await pressKeys(tester, ['1', '8', '0']);
    expect(numberSelected(tester), isFalse);
    await pressKeys(tester, ['delete']);
    expect(numberText(tester), '18');
  });

  testWidgets('K103: "1" selected, I press 1, comma, 5: the number is 1,5', (
    tester,
  ) async {
    await openApfelPage(tester);
    expectOpensReady(tester, number: '1');
    await pressKeys(tester, ['1', ',', '5']);
    expect(numberText(tester), '1,5');
  });

  testWidgets('K103: the kcal in the head follow every key', (tester) async {
    await openItemPage(tester, magerquark(), before: [_last]);
    expectOpensReady(tester, number: '250');
    await pressKeys(tester, ['1']);
    expect(_showsKcal(tester, '1'), isTrue, reason: '1 g: ${mainText(tester)}');
    await pressKeys(tester, ['8']);
    expect(
      _showsKcal(tester, '12'),
      isTrue,
      reason: '18 g: ${mainText(tester)}',
    );
    await pressKeys(tester, ['0']);
    expect(
      _showsKcal(tester, '121'),
      isTrue,
      reason: '180 g: ${mainText(tester)}',
    );
  });

  testWidgets('K103: I close the keyboard and tap the number: the keyboard '
      'opens again and the whole number is selected again', (tester) async {
    await openItemPage(tester, magerquark(), before: [_last]);
    expectOpensReady(tester, number: '250');
    await pressKeys(tester, ['1', '8', '0']);
    await closeKeyboard(tester);

    await tapNumber(tester);

    expect(keyboardOpen(tester), isTrue);
    expect(numberText(tester), '180');
    expect(numberSelected(tester), isTrue, reason: 'selected again');
  });
}
