// P37: after "Merken" the new Fassung shows this cooking's values: it has a
// last cooking of its own that is this cooking (same `cookingId`, same
// `cookedAt`), and the Original keeps the one it had (cookbook_new F7, F14).
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'p33_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  testWidgets('P37: the kept Fassung has this cooking as its last cooking, '
      'the Original keeps its own', (tester) async {
    await openEnd(tester, harness, changedRun());
    await finishCooking(tester, harness);
    await tapAndIdle(tester, harness, find.byKey(versionKeepKey));
    await tapAndIdle(tester, harness, find.text('Als neue Fassung'));
    final kept = (await storedVersions(tester, harness)).single;
    final repository = RecipeLastCookRepository(scope: scopeOf(harness));

    final original = await tester.runAsync(
      () => repository.own(recipeId: 't1'),
    );
    final ofKept = await tester.runAsync(
      () => repository.own(recipeId: 't1', versionId: kept.id),
    );

    expect(original, isNotNull, reason: 'the Original was cooked');
    expect(ofKept, isNotNull, reason: 'the kept Fassung shows its values');
    expect(ofKept!.cookingId, original!.cookingId);
    expect(ofKept.cookedAt, original.cookedAt);
    for (final pick in <double? Function(NutritionFacts)>[
      (f) => f.kcal,
      (f) => f.fat,
      (f) => f.saturatedFat,
      (f) => f.carbs,
      (f) => f.sugar,
      (f) => f.fiber,
      (f) => f.protein,
      (f) => f.salt,
    ]) {
      expect(pick(ofKept.total), pick(original.total));
    }
    expect(ofKept.runPortions, original.runPortions);
  });

  testWidgets('P38: "Nur dieses Mal": only the cooked version has a last '
      'cooking', (tester) async {
    await openEnd(tester, harness, changedRun());
    await finishCooking(tester, harness);
    await tapAndIdle(tester, harness, find.byKey(versionSkipKey));
    final repository = RecipeLastCookRepository(scope: scopeOf(harness));

    final all = await tester.runAsync(() => repository.watchAll().first);

    expect(all!.map((last) => last.versionId), [null]);
  });
}
