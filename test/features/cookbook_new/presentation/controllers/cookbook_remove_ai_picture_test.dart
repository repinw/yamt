import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'cookbook_controller.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/prepared_meal_templates.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/recipes/domain/recipe_ai_picture.dart';

import '../../../../helpers/fake_cook_run_repository.dart';
import '../../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../../helpers/fake_recipe_picture_ledger.dart';
import '../../../../helpers/fake_signed_in_user.dart';
import '../../../../helpers/fake_vorrat_lists.dart';

void main() {
  final started = DateTime.utc(2026, 12, 20, 12);
  late FakeRecipePictureLedger ledger;
  late CookbookController controller;

  setUp(() {
    ledger = FakeRecipePictureLedger(
      templates: FakePreparedMealTemplateRepository(),
    );
    final container = ProviderContainer(
      overrides: [
        authStateChangesProvider.overrideWith(
          (ref) => Stream.value(FakeSignedInUser('uid-1')),
        ),
        cookRunRepositoryProvider.overrideWithValue(FakeCookRunRepository()),
        preparedMealTemplatesProvider.overrideWith(
          (ref) => Stream.value(const []),
        ),
        preparedMealsProvider.overrideWith(
          () => FakePreparedMeals(Stream.value(const [])),
        ),
        inventoryItemsProvider.overrideWith(
          () => FakeInventoryItems(Stream.value(const [])),
        ),
        ...ledger.overrides,
      ],
    );
    addTearDown(container.dispose);
    // The Kochbuch is open, so the controller lives.
    container.listen(cookbookControllerProvider, (_, _) {});
    controller = container.read(cookbookControllerProvider.notifier);
  });

  Future<void> settle() async {
    for (var i = 0; i < 5; i++) {
      await pumpEventQueue();
    }
  }

  Future<RecipeAiPicture?> stored() => ledger.pictures.load('r1');

  test('removing a recipe deletes its AI picture document', () async {
    await ledger.pictures.startSaved('r1', started);
    await ledger.pictures.saveUrl('r1', 'https://example.test/r1.jpg');
    await settle();

    controller.removeAiPicture('r1');
    await settle();

    expect(await stored(), isNull);
  });

  test('the undo writes the document back as it was', () async {
    await ledger.pictures.startSaved('r1', started);
    await ledger.pictures.saveUrl('r1', 'https://example.test/r1.jpg');
    await settle();

    final undo = controller.removeAiPicture('r1');
    await settle();
    await undo();
    await settle();

    final back = await stored();
    expect(back?.tries, 1);
    expect(back?.startedAt.toUtc(), started);
    expect(back?.url, 'https://example.test/r1.jpg');
  });

  test('a recipe without a document: delete and undo change nothing', () async {
    final undo = controller.removeAiPicture('r1');
    await settle();
    await undo();
    await settle();

    expect(await stored(), isNull);
  });

  test('an undo before the document was read keeps it', () async {
    await ledger.pictures.startSaved('r1', started);
    await settle();

    await controller.removeAiPicture('r1')();
    await settle();

    expect((await stored())?.tries, 1);
  });

  test('a document that cannot be read is not deleted', () async {
    await ledger.pictures.startSaved('r1', started);
    await settle();
    await ledger.firestore
        .collection('households')
        .doc('h1')
        .collection('recipe_ai_pictures')
        .doc('r1')
        .set({'payload': 'not sealed'});

    controller.removeAiPicture('r1');
    await settle();

    final raw = await ledger.firestore
        .collection('households')
        .doc('h1')
        .collection('recipe_ai_pictures')
        .doc('r1')
        .get();
    expect(raw.exists, isTrue, reason: 'the tries are not forgotten');
  });
}
