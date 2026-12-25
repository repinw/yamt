import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/product_search_hub/presentation/product_ai_search_page.dart';

import 'p13_pick_harness.dart';

// P43: a food that only a one-tap "Mit KI schätzen" made is stored with
// `neverStocked`; a food confirmed on the page "Mit KI schätzen", with an
// amount at home, is real stock.

Finder _ai(PickWindow w) =>
    find.descendant(of: w.sheet, matching: find.text('Mit KI schätzen'));

void main() {
  testWidgets('P43: one-tap "Mit KI schätzen" stores the food as never '
      'stocked', (tester) async {
    final w = await PickWindow.open(tester, run: oneLine('240 g Reis'));
    await w.tapCard('Hab ich');

    await w.tap(_ai(w));

    final items = w.harness.cook.inventory.items;
    expect(items, hasLength(1));
    expect(items.single.neverStocked, isTrue);
  });

  testWidgets('P43: a food confirmed on the page "Mit KI schätzen" is real '
      'stock', (tester) async {
    final w = await PickWindow.open(tester, run: oneLine('800 g Spitzkohl'));
    await w.tapCard('Austauschen');
    await w.tap(_ai(w));
    await tester.enterText(
      find.byKey(ManualProductAiSearchPage.descriptionKey),
      'Kohl',
    );
    await tester.pump();
    await tester.ensureVisible(
      find.byKey(ManualProductAiSearchPage.analyzeKey),
    );
    await tester.tap(find.byKey(ManualProductAiSearchPage.analyzeKey));
    await w.harness.idle(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('In Vorrat'));
    await w.harness.idle(tester);
    await tester.pumpAndSettle();

    final items = w.harness.cook.inventory.items;
    expect(items, hasLength(1));
    expect(items.single.neverStocked, isFalse);
    expect(items.single.currentAmount, 100);
  });
}
