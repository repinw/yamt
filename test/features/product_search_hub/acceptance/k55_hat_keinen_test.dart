// K55 (Fund G13, round 4 part C, proposal 2026-12-24): the form comes back
// with every choice I made in it, also "Hat keinen" at the barcode, so
// "Erstellen" can be tapped again at once. Holds for the form of "Selbst
// eintragen" in Essen and Vorrat, closed by the phone's back or by the X of
// the page; and for a barcode typed instead.
import 'package:flutter/widgets.dart' show Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_scaffold.dart';

import '../support/fake_search_vorrat.dart';
import 'acceptance_harness.dart';
import 'collect_scenario.dart';
import 'k55_support.dart';
import 'round2_harness.dart';
import 'round3_harness.dart';
import 'search_hub_scenario.dart';

const _eatPageKey = Key('eat_page_amount_field');
const _code = '4012345678901';
const _stockConfirmKey = Key('inventory_stock_add_confirm');

/// Whether "Hat keinen" is chosen: the barcode field is switched off then.
bool _hatKeinenChosen(WidgetTester tester) {
  expect(find.byKey(formBarcodeKey), findsOneWidget, reason: 'the form');
  return !tester.widget<TextField>(find.byKey(formBarcodeKey)).enabled!;
}

bool _erstellenTappable(WidgetTester tester) =>
    buttonEnabled(tester, find.text('Erstellen'));

/// "Selbst eintragen" with the name "Testbrot", 500 g, all values and the
/// barcode [code] typed in (K61's form); stops on the page of the food.
Future<void> _ownFoodWithCode(WidgetTester tester, String code) async {
  Future<void> fill(String key, String text) async {
    await tester.enterText(find.byKey(Key(key)), text);
    await tester.pump(const Duration(milliseconds: 200));
  }

  await tester.tap(find.byKey(ownActionKey));
  await settle(tester);
  await fill('receipt_review_manual_name_field', 'Testbrot');
  await fill('receipt_review_manual_barcode_field', code);
  await fill('receipt_review_manual_weight_field', '500');
  await tester.tap(
    find.byKey(const Key('receipt_review_manual_weight_unit_field')),
  );
  await tester.pump();
  await fill('receipt_review_manual_kcal_field', '360');
  await fill('receipt_review_manual_fat_field', '6');
  await fill('receipt_review_manual_saturated_fat_field', '1');
  await fill('receipt_review_manual_carbs_field', '60');
  await fill('receipt_review_manual_sugar_field', '1');
  await fill('receipt_review_manual_protein_field', '12');
  await fill('receipt_review_manual_salt_field', '0.1');
  await tester.tap(find.byKey(formSaveKey));
  await settle(tester);
}

/// Closes the page of the food by the phone's back ([byBack]) or by its X.
Future<void> _closePage(WidgetTester tester, {required bool byBack}) async {
  if (byBack) {
    await phoneBack(tester);
    return;
  }
  final close = find.descendant(
    of: find.byType(EatPageScaffold),
    matching: find.byIcon(Icons.close_rounded),
  );
  expect(close, findsOneWidget, reason: 'the X of the page');
  await tester.tap(close);
  await settle(tester);
}

void main() {
  for (final byBack in [true, false]) {
    final how = byBack ? 'back' : 'X';
    searchTest('K55 (G13): Essen, "Testbrot" with "Hat keinen", "Erstellen", '
        'the page closed by $how: the form again with "Hat keinen" chosen '
        'and "Erstellen" can be tapped', (tester) async {
      await openRound3(tester, essenSnack);
      await enterOwnFood(tester, 'Testbrot');
      expect(find.byKey(_eatPageKey), findsOneWidget, reason: 'the page');

      await _closePage(tester, byBack: byBack);

      expect(find.byKey(formNameKey), findsOneWidget, reason: 'the form');
      expect(fieldText(tester, 'receipt_review_manual_name_field'), 'Testbrot');
      expect(fieldText(tester, 'receipt_review_manual_weight_field'), '500');
      expect(fieldText(tester, 'receipt_review_manual_kcal_field'), '360');
      expect(_hatKeinenChosen(tester), isTrue, reason: '"Hat keinen" chosen');
      expect(_erstellenTappable(tester), isTrue, reason: '"Erstellen"');
    });
  }

  searchTest('K55 (G13): Essen, the form again, "Erstellen" without a change '
      'opens the page again with no question, and "Ins Tagebuch" saves '
      'Testbrot; a second "Erstellen" after closing again works too', (
    tester,
  ) async {
    final app = await openRound3(tester, essenSnack);
    await enterOwnFood(tester, 'Testbrot');
    await phoneBack(tester);

    await tester.tap(find.byKey(formSaveKey));
    await settle(tester);
    expect(find.byType(AlertDialog), findsNothing, reason: 'no question');
    expect(find.byKey(_eatPageKey), findsOneWidget, reason: 'the page again');

    await phoneBack(tester);
    expect(_hatKeinenChosen(tester), isTrue, reason: 'still chosen, round 2');
    await tester.tap(find.byKey(formSaveKey));
    await settle(tester);
    expect(find.byKey(_eatPageKey), findsOneWidget, reason: 'the page again');

    await confirmMainButton(tester);
    expect(app.diary.entries.map((e) => e.name), ['Testbrot']);
  });

  searchTest('K55 (G13): Vorrat, "Testbrot" with "Hat keinen", "Erstellen", '
      'the page closed: the form again with "Hat keinen" chosen; "Erstellen" '
      'opens the page and its main button puts Testbrot into the Vorrat', (
    tester,
  ) async {
    final app = await openRound3(tester, ways['Vorrat']!);
    await enterOwnFood(tester, 'Testbrot');
    await phoneBack(tester);

    expect(find.byKey(formNameKey), findsOneWidget, reason: 'the form');
    expect(_hatKeinenChosen(tester), isTrue, reason: '"Hat keinen" chosen');
    expect(_erstellenTappable(tester), isTrue, reason: '"Erstellen"');
    await tester.tap(find.byKey(formSaveKey));
    await settle(tester);
    expect(find.byType(AlertDialog), findsNothing, reason: 'no question');
    await tester.tap(find.byKey(_stockConfirmKey));
    await settle(tester);
    expect(app.vorrat.items.map((item) => item.name), contains('Testbrot'));
  });

  searchTest('K55 (G13): a barcode typed instead of "Hat keinen": the form '
      'again with the code, "Hat keinen" not chosen, and "Erstellen" can be '
      'tapped', (tester) async {
    await openRound3(tester, essenSnack);
    await _ownFoodWithCode(tester, _code);
    expect(find.byKey(_eatPageKey), findsOneWidget, reason: 'the page');
    await phoneBack(tester);

    expect(fieldText(tester, 'receipt_review_manual_barcode_field'), _code);
    expect(_hatKeinenChosen(tester), isFalse, reason: 'not "Hat keinen"');
    expect(_erstellenTappable(tester), isTrue, reason: '"Erstellen"');
    await tester.tap(find.byKey(formSaveKey));
    await settle(tester);
    expect(find.byKey(_eatPageKey), findsOneWidget, reason: 'the page again');
  });
}
