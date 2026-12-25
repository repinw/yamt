import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/application/recipe_versions.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/kitchen_utensils/application/kitchen_utensil_list_provider.dart';
import 'package:yamt/features/kochmodus/application/cook_recipe_source.dart';
import 'package:yamt/features/kochmodus/application/cooking_edit.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_cooking_edit_controller.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../../../../helpers/fake_cook_run_repository.dart';
import '../../../../helpers/fake_vorrat_lists.dart';
import '../../../recipes/cook_run_fixtures.dart';
import '../../kochmodus_fixtures.dart';

// F16: the controller of "Für dieses Kochen ändern" keeps the changes until
// the cook takes them, and takes them onto the freshest stored run.
void main() {
  late FakeCookRunRepository repository;
  late ProviderContainer container;

  CookRun cooking() => buildCookRun(
    lines: [
      textLine('line-0', '500 g Rinderhack'),
      textLine('line-1', '800 g Spitzkohl'),
    ],
  );

  Future<KochmodusCookingEditController> open([CookRun? run]) async {
    repository = FakeCookRunRepository(runs: [run ?? cooking()]);
    container = ProviderContainer(
      overrides: [
        cookRunRepositoryProvider.overrideWithValue(repository),
        inventoryItemsProvider.overrideWith(
          () => FakeInventoryItems(Stream.value(const [])),
        ),
        kitchenUtensilListProvider.overrideWith(
          (ref) => Stream.value(const []),
        ),
        cookRecipeTemplateProvider.overrideWith((ref, recipeId) => null),
        recipeVersionsProvider.overrideWith(
          (ref, recipeId) => Stream.value(const []),
        ),
      ],
    );
    addTearDown(container.dispose);
    final provider = kochmodusCookingEditControllerProvider('recipe-t1');
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    return await container.read(provider.notifier);
  }

  KochmodusCookingEdit? shown() =>
      container.read(kochmodusCookingEditControllerProvider('recipe-t1')).value;

  test(
    'nothing changed: no changes to take, and applying writes nothing',
    () async {
      final controller = await open();
      final before = repository.runs;

      expect(shown()!.hasChanges, isFalse);
      expect(await controller.apply(), isTrue);
      expect(repository.runs, before);
    },
  );

  test('a change shows at once but is not stored before apply', () async {
    final controller = await open();

    controller.change(const CookingAmountChange('line-0', 400));

    expect(shown()!.hasChanges, isTrue);
    expect(repository.runs.single.lineOf('line-0')!.amount, isNull);

    expect(await controller.apply(), isTrue);

    expect(repository.runs.single.lineOf('line-0')!.amount, 400);
    expect(shown()!.hasChanges, isFalse);
  });

  test('stepping the portions up and back counts once: back at the stored '
      'portions there is nothing to take', () async {
    final controller = await open();

    controller
      ..change(const CookingPortionsChange(6))
      ..change(const CookingPortionsChange(8));
    expect(shown()!.hasChanges, isTrue);
    controller.change(const CookingPortionsChange(4));

    expect(shown()!.hasChanges, isFalse);
  });

  test('a typed line with a comma becomes several open lines, and the split '
      'is taken back with mergeSplit', () async {
    final controller = await open();

    controller.addIngredients('1 Zwiebel, 2 Tomaten; 0,5 l Milch');

    expect(shown()!.split, (
      text: '1 Zwiebel, 2 Tomaten; 0,5 l Milch',
      count: 3,
    ));
    controller.mergeSplit();

    expect(shown()!.split, isNull);
    expect(await controller.apply(), isTrue);
    final added = [
      for (final line in repository.runs.single.lines)
        if (line.origin != CookLineOrigin.recipe) line.text,
    ];
    expect(added, ['1 Zwiebel, 2 Tomaten; 0,5 l Milch']);
  });

  test('apply goes onto the freshest run: what another device answered '
      'meanwhile stays', () async {
    final controller = await open();
    controller.change(const CookingAmountChange('line-0', 400));

    await repository.mutate(
      'recipe-t1',
      (run) => run.settle('line-1', const LineIgnored()),
    );
    expect(await controller.apply(), isTrue);

    final run = repository.runs.single;
    expect(run.lineOf('line-0')!.amount, 400);
    expect(run.lineOf('line-1')!.settlement, isA<LineIgnored>());
  });

  test('a cooking that ended meanwhile stays ended', () async {
    final controller = await open();
    controller.change(const CookingAmountChange('line-0', 400));

    repository.runs = const [];

    expect(await controller.apply(), isTrue);
    expect(repository.runs, isEmpty);
  });
}
