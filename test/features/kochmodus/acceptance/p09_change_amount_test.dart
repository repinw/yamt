import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_amount_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../amount_keypad.dart';
import '../kochmodus_fixtures.dart';
import 'vorbereiten_harness.dart';

// P9: "Menge ändern", and back to the recipe's amount; the second line of the
// row names the recipe's amount once the amount was changed.

Future<Vorbereiten> _open(WidgetTester tester, CookRun run) => Vorbereiten.open(
  tester,
  run: run,
  stock: [food('hack', 'Rinderhack', 1000), food('mayo', 'Mayonnaise', 1000)],
);

List<String> _second(Vorbereiten v) => v.textsOf(v.row('l'));

Future<void> _setAmount(Vorbereiten v, int amount) async {
  await v.tapRow('l');
  await v.tapInSheet('Menge ändern');
  await tapAmountDigits(v.tester, '$amount');
  await v.tap(find.byKey(KochmodusAmountSheet.applyKey));
  await v.tester.pumpAndSettle();
}

void main() {
  testWidgets('P9: "Menge ändern" to 400 g names the recipe amount: "Im Rezept '
      '500 g, geändert auf 400 g"; the recipe stays as it is', (tester) async {
    final v = await _open(
      tester,
      vorbereitenRun([pickedLine('l', '500 g Rinderhack', 'hack', 500)]),
    );

    await _setAmount(v, 400);

    expect((await v.stored()).lineOf('l')!.amount, 400);
    expect(_second(v), contains('Im Rezept 500 g, geändert auf 400 g'));
    expect(v.harness.cook.templates.templates.single.recipeIngredients, [
      '500 g Rinderhack',
    ]);
  });

  testWidgets('P9: the amount sheet offers "Rezept · 500 g"; taking it ends '
      'the "Im Rezept" line', (tester) async {
    final v = await _open(
      tester,
      vorbereitenRun([
        pickedLine('l', '500 g Rinderhack', 'hack', 400, own: 400),
      ]),
    );

    await v.tapRow('l');
    await v.tapInSheet('Menge ändern');
    expect(find.byKey(KochmodusAmountSheet.recipeKey), findsOneWidget);
    await v.tap(find.byKey(KochmodusAmountSheet.recipeKey));
    await v.tap(find.byKey(KochmodusAmountSheet.applyKey));
    await v.tester.pumpAndSettle();

    expect(_second(v).where((text) => text.startsWith('Im Rezept')), isEmpty);
  });

  testWidgets('P9: 6 portions, the portions only (750 g): no "Im Rezept" '
      'line', (tester) async {
    final v = await _open(
      tester,
      vorbereitenRun([
        pickedLine('l', '500 g Rinderhack', 'hack', 750),
      ], portions: 6),
    );

    expect(_second(v).where((text) => text.startsWith('Im Rezept')), isEmpty);
  });

  testWidgets('P9: 6 portions, changed to 700 g: "Im Rezept 750 g, geändert '
      'auf 700 g"', (tester) async {
    final v = await _open(
      tester,
      vorbereitenRun([
        textLine(
          'l',
          '500 g Rinderhack',
          settlement: assigned({'hack': 700}),
          amount: 700,
          amountPortions: 6,
        ),
      ], portions: 6),
    );

    expect(_second(v), contains('Im Rezept 750 g, geändert auf 700 g'));
  });

  testWidgets('P9: 2 EL Mayonnaise, 3 EL said in a step: "Im Rezept 2 EL, '
      'geändert auf 3 EL"', (tester) async {
    final v = await _open(
      tester,
      vorbereitenRun([
        textLine(
          'l',
          '2 EL Mayonnaise',
          settlement: assigned({'mayo': 45}),
          amount: 3,
        ),
      ]),
    );

    expect(_second(v), contains('Im Rezept 2 EL, geändert auf 3 EL'));
  });
}
