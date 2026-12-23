// F20: without internet the app keeps a save on the phone and sends it when
// the connection is back; the estimate needs the AI (F17). The commit of a
// write never completes here, and the phone's cache holds the write at once.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/application/recipe_estimate_service.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import 'version_harness.dart';

void main() {
  const wait = Duration(seconds: 2);
  final idea = originalRecipe();
  final hand = originalRecipe(hasLineValues: false);

  Future<VersionApp> offline(PreparedMeal recipe) async {
    final store = await VersionStore.open(OfflineFirestore());
    return await VersionApp.open(recipes: [recipe], store: store);
  }

  test('F20: a save with only other amounts, a saved Rezeptidee: in the menu '
      'at once, with recomputed values', () async {
    final app = await offline(idea);

    final saved = await app.service
        .saveNew(
          recipe: idea,
          content: contentOf(
            idea,
            editLines(idea, amount: {3: ('2 Zwiebeln', 2)}),
          ),
          name: 'Fassung 1',
        )
        .timeout(wait);
    await app.settle();

    final shown = (await app.service.ofRecipe(idea.id).timeout(wait)).single;
    expect(shown.id, saved.id);
    expect(shown.estimate!.isFor(shown.ingredients, shown.portions), isTrue);
    expect(app.estimates.calls, 0);
  });

  test('F20: a save with only other amounts, typed by hand: in the menu at '
      'once, without values, and the estimate follows online', () async {
    final app = await offline(hand);
    app.estimates.failure = Exception('offline');

    final saved = await app.service
        .saveNew(
          recipe: hand,
          content: contentOf(
            hand,
            editLines(hand, amount: {3: ('2 Zwiebeln', 2)}),
          ),
          name: 'Fassung 1',
        )
        .timeout(wait);
    await app.settle();

    var shown = (await app.service.ofRecipe(hand.id).timeout(wait)).single;
    expect(shown.id, saved.id);
    expect(shown.estimate, isNull);

    app.estimates.failure = null;
    await app.container
        .read(recipeEstimateServiceProvider)
        .estimate(hand.id, versionId: saved.id);
    shown = (await app.service.ofRecipe(hand.id)).single;
    expect(shown.estimate, isNotNull);
    expect(shown.estimate!.isFor(shown.ingredients, shown.portions), isTrue);
  });

  test(
    'F20: a save with a swapped line: in the menu at once, without values',
    () async {
      final app = await offline(idea);
      app.estimates.failure = Exception('offline');
      app.assignments.failure = Exception('offline');

      await app.service
          .saveNew(
            recipe: idea,
            content: contentOf(
              idea,
              editLines(idea, swap: {1: '800 g Chinakohl'}),
            ),
            name: 'Mit Chinakohl',
          )
          .timeout(wait);
      await app.settle();

      final shown = (await app.service.ofRecipe(idea.id)).single;
      expect(shown.ingredients[1], '800 g Chinakohl');
      expect(shown.estimate, isNull);
      expect(shown.assignment, isNull);
    },
  );

  test('F20: a delete, then "Rückgängig", works as online', () async {
    final app = await offline(idea);
    final saved = await app.service
        .saveNew(
          recipe: idea,
          content: contentOf(idea, keepAll(idea)),
          name: 'Fassung 1',
        )
        .timeout(wait);
    await app.settle();

    await app.service.delete(saved).timeout(wait);
    await app.settle();
    expect(await app.service.ofRecipe(idea.id), isEmpty);

    await app.service.restore([saved]).timeout(wait);
    await app.settle();
    expect(await app.service.ofRecipe(idea.id), [saved]);
  });
}
