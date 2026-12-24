// F18: removing a recipe does not wait for its Fassungen. The read of the
// Fassungen may hang (an empty cache asks the server) or fail; the recipe is
// removed and its "Rückgängig" shows at once, the Fassungen follow, and the
// undo brings them back after their deletion, also when it comes first.
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/data/recipe_version_repository.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/cookbook_controller.dart';

import '../../../helpers/failing_firestore.dart';
import 'version_harness.dart';

/// A version repository whose read of all versions from the server waits for
/// [readGate] and whose read and write can fail.
class _SlowVersions extends RecipeVersionRepository {
  new({required super.scope}) : super();

  /// While set, [readAllFromServer] waits for it.
  Completer<void>? readGate;

  /// Fails [readAllFromServer] with it, after the gate.
  FirebaseException? readFailure;

  /// Fails [save] with it.
  FirebaseException? saveFailure;

  @override
  Future<List<RecipeVersion>> readAllFromServer() async {
    await readGate?.future;
    if (readFailure case final failure?) throw failure;
    return await super.readAllFromServer();
  }

  @override
  Future<void> save(RecipeVersion version) async {
    if (saveFailure case final failure?) throw failure;
    await super.save(version);
  }
}

/// Whether [result] came within a second.
Future<bool> _finishesAtOnce(Future<bool> result) => Future.any([
  result.then((_) => true),
  Future<bool>.delayed(const Duration(seconds: 1), () => false),
]);

typedef _Hanging = ({
  VersionApp app,
  _SlowVersions versions,
  CookbookController Function() controller,
  List<RecipeVersion> saved,
  Completer<void> gate,
});

void main() {
  final recipe = originalRecipe();

  /// The household with a recipe that has two Fassungen; the read of all
  /// Fassungen hangs from now on.
  Future<_Hanging> hanging() async {
    final store = await VersionStore.open();
    final versions = _SlowVersions(scope: store.scope);
    final app = await VersionApp.open(
      recipes: [recipe],
      store: store,
      repository: versions,
    );
    final saved = [
      for (final name in ['Mit Hähnchenhack', 'Fassung 2'])
        await app.service.saveNew(
          recipe: recipe,
          content: contentOf(recipe, keepAll(recipe)),
          name: name,
        ),
    ];
    await app.settle();
    final gate = Completer<void>();
    versions.readGate = gate;
    addTearDown(() {
      if (!gate.isCompleted) gate.complete();
    });
    // Nobody listens, so the controller is new for every call, as after the
    // Kochbuch page closed.
    CookbookController controller() =>
        app.container.read(cookbookControllerProvider('de').notifier);
    return (
      app: app,
      versions: versions,
      controller: controller,
      saved: saved,
      gate: gate,
    );
  }

  test('F18: the recipe is removed at once while the read of its Fassungen '
      'hangs', () async {
    final h = await hanging();

    final removing = h.controller().remove(recipe);

    expect(
      await _finishesAtOnce(removing),
      isTrue,
      reason: 'remove waits for the server to read the Fassungen',
    );
    expect(await removing, isTrue);
    expect(h.app.templates.templates, isEmpty);
  });

  test('F18: the Fassungen are still deleted once the read answers', () async {
    final h = await hanging();
    await _finishesAtOnce(h.controller().remove(recipe));

    h.gate.complete();
    await h.app.settle();

    expect(await h.app.stored(), isEmpty);
  });

  test('F18: "Rückgängig" after the read answered brings the recipe and all '
      'its Fassungen back', () async {
    final h = await hanging();
    await _finishesAtOnce(h.controller().remove(recipe));
    h.gate.complete();
    await h.app.settle();

    expect(await h.controller().restore(recipe), isTrue);
    await h.app.settle();

    expect(h.app.templates.templates.single, recipe);
    expect(await h.app.stored(), unorderedEquals(h.saved));
  });

  test('F18: "Rückgängig" before the read answered waits for the deletion and '
      'then brings all Fassungen back', () async {
    final h = await hanging();
    await _finishesAtOnce(h.controller().remove(recipe));

    final restoring = h.controller().restore(recipe);
    await pumpEventQueue();
    h.gate.complete();

    expect(await restoring.timeout(const Duration(seconds: 2)), isTrue);
    await h.app.settle();
    expect(h.app.templates.templates.single, recipe);
    expect(
      await h.app.stored(),
      unorderedEquals(h.saved),
      reason: 'the deletion must not land after the undo and take them again',
    );
  });

  test('F18: a Fassungen read that fails does not stop removing or '
      'restoring the recipe', () async {
    final h = await hanging();
    h.versions.readFailure = permissionDenied();
    h.gate.complete();

    expect(await h.controller().remove(recipe), isTrue);
    await h.app.settle();
    expect(h.app.templates.templates, isEmpty);

    expect(await h.controller().restore(recipe), isTrue);
    expect(h.app.templates.templates.single, recipe);
  });

  test('F18: Fassungen that cannot be written back do not stop restoring '
      'the recipe', () async {
    final h = await hanging();
    h.gate.complete();
    expect(await h.controller().remove(recipe), isTrue);
    await h.app.settle();
    h.versions.saveFailure = permissionDenied();

    final restored = await h.controller().restore(recipe);

    expect(h.app.templates.templates.single, recipe);
    expect(restored, isTrue);
  });
}
