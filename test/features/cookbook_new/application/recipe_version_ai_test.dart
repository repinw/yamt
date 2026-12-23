import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/application/recipe_assignment_service.dart';
import 'package:yamt/features/cookbook_new/application/recipe_estimate_service.dart';

import '../acceptance/version_harness.dart';

// The estimate and the assignment of one Fassung: the service reads the recipe
// in that version and writes only onto the version document.
void main() {
  final recipe = originalRecipe(hasEstimate: false, hasAssignment: false);

  Future<(VersionApp, String, String)> twoVersions() async {
    final app = await VersionApp.open(recipes: [recipe]);
    final a = versionOf(recipe, id: 'va', name: 'Fassung 1');
    final b = versionOf(recipe, id: 'vb', name: 'Fassung 2');
    await app.versions.save(a);
    await app.versions.save(b);
    await app.settle();
    return (app, a.id, b.id);
  }

  RecipeEstimateService estimator(VersionApp app) =>
      app.container.read(recipeEstimateServiceProvider);
  RecipeAssignmentService assigner(VersionApp app) =>
      app.container.read(recipeAssignmentServiceProvider);

  test('Z7: estimate with a versionId asks for the lines of the version and '
      'writes onto the version only', () async {
    final app = await VersionApp.open(recipes: [recipe]);
    final swapped = recipe.copyWith(
      recipeIngredients: [
        lineHack,
        '800 g Chinakohl',
        ...originalLines.skip(2),
      ],
    );
    await app.versions.save(versionOf(swapped, id: 'va', name: 'Fassung 1'));
    await app.settle();
    final recipeBefore = jsonEncode(recipe.toJson());

    await estimator(app).estimate(recipe.id, versionId: 'va');

    expect(app.estimates.calls, 1);
    expect(app.estimates.asked.single.lines, contains('800 g Chinakohl'));
    final stored = (await app.stored()).single;
    expect(stored.estimate!.isFor(stored.ingredients, stored.portions), isTrue);
    expect(jsonEncode(app.templates.templates.single.toJson()), recipeBefore);
    expect(app.templates.writeCount, 0);
  });

  test('Z3: two versions with the same lines do not share or mix up their '
      'calls', () async {
    final (app, a, b) = await twoVersions();
    app.estimates.hold();
    app.assignments.hold();

    final first = estimator(app).estimate(recipe.id, versionId: a);
    final second = estimator(app).estimate(recipe.id, versionId: b);
    final third = assigner(app).assign(recipe.id, versionId: a);
    final fourth = assigner(app).assign(recipe.id, versionId: b);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    app.estimates.release();
    app.assignments.release();
    await Future.wait([first, second, third, fourth]);

    expect(app.estimates.calls, 2);
    expect(app.assignments.calls, 2);
    for (final version in await app.stored()) {
      expect(version.estimate!.kcal, 999);
      expect(
        version.assignment!.isFor(version.ingredients, version.steps),
        isTrue,
      );
    }
  });

  test('Z3: the recipe and a version with the same lines are asked apart, and '
      'the answer of one is not written onto the other', () async {
    final (app, a, _) = await twoVersions();

    await estimator(app).estimate(recipe.id);
    final afterRecipe = await app.stored();

    expect(app.estimates.calls, 1);
    expect(afterRecipe.every((v) => v.estimate == null), isTrue);
    expect(app.templates.templates.single.recipeEstimate, isNotNull);

    await estimator(app).estimate(recipe.id, versionId: a);

    expect(app.estimates.calls, 2);
    final stored = await app.stored();
    expect(stored.firstWhere((v) => v.id == a).estimate, isNotNull);
    expect(stored.firstWhere((v) => v.id != a).estimate, isNull);
  });

  test('Z3: assign writes onto the version only', () async {
    final (app, a, _) = await twoVersions();
    final recipeBefore = jsonEncode(app.templates.templates.single.toJson());

    await assigner(app).assign(recipe.id, versionId: a);

    final stored = await app.stored();
    expect(stored.firstWhere((v) => v.id == a).assignment, isNotNull);
    expect(stored.firstWhere((v) => v.id != a).assignment, isNull);
    expect(jsonEncode(app.templates.templates.single.toJson()), recipeBefore);
  });

  test('Z3: a version that has its estimate and assignment is not asked '
      'again', () async {
    final full = originalRecipe();
    final app = await VersionApp.open(recipes: [full]);
    await app.versions.save(versionOf(full, id: 'va', name: 'Fassung 1'));
    await app.settle();

    await estimator(app).estimate(full.id, versionId: 'va');
    await assigner(app).assign(full.id, versionId: 'va');
    estimator(app).estimateInBackground(full.id, versionId: 'va');
    await app.settle();

    expect(app.estimates.calls, 0);
    expect(app.assignments.calls, 0);
  });

  test('F19: a version that another member deletes while its estimate runs '
      'does not come back', () async {
    final (app, a, b) = await twoVersions();
    app.estimates.hold();
    app.assignments.hold();

    estimator(app).estimateInBackground(recipe.id, versionId: a);
    final assigning = assigner(app).assign(recipe.id, versionId: a);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    await app.store.collection.doc(a).delete();
    app.estimates.release();
    app.assignments.release();
    await assigning.then<void>((_) {}, onError: (Object _) {});
    await app.settle();

    final left = await app.store.raw();
    expect(left.keys, [b]);
  });

  test('F19: a version that is gone before the estimate reads it is not '
      'asked and not written', () async {
    final app = await VersionApp.open(recipes: [recipe]);

    await estimator(app)
        .estimate(recipe.id, versionId: 'gone')
        .then<void>((_) {}, onError: (Object _) {});
    await app.settle();

    expect(app.estimates.calls, 0);
    expect(await app.store.raw(), isEmpty);
  });

  test('F17: a failed call of the background estimate is not thrown and '
      'leaves the version as it is', () async {
    final (app, a, _) = await twoVersions();
    app.estimates.failure = Exception('offline');
    final before = await app.store.raw();

    estimator(app).estimateInBackground(recipe.id, versionId: a);
    await app.settle();

    expect(app.estimates.calls, 1);
    expect(await app.store.raw(), before);
  });
}
