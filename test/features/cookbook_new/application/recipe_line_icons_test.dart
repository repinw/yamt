import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/data/item_icon_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/features/cookbook_new/application/recipe_line_icons.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';

import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../helpers/memory_app_preferences.dart';

// recipeLineIconsProvider (#967): gives the lines of a saved recipe the drawn
// icon of their food and stores only that on the recipe.

PreparedMeal _recipe({
  List<String> lines = const ['1 Zwiebel', '200 g Mehl'],
  List<PreparedMealComponent> components = const [],
  String name = 'Brot',
}) => PreparedMeal(
  id: 'r',
  name: name,
  totalPortions: 2,
  remainingPortions: 2,
  totalKcal: 0,
  totalProtein: 0,
  totalCarbs: 0,
  totalFat: 0,
  createdAt: DateTime.utc(2026, 11),
  updatedAt: DateTime.utc(2026, 11),
  components: components,
  recipeIngredients: lines,
  recipeInstructions: const ['Alles mischen.'],
);

PreparedMealComponent _piece(String name, {bool aiEstimated = false}) {
  final item = InventoryItem.create(
    id: name,
    name: name,
    entryDate: DateTime.utc(2026, 10),
    storeName: 'Store',
    quantity: 4,
    initialQuantity: 4,
    aiEstimated: aiEstimated,
  );
  return PreparedMealComponent(
    inventoryItemId: name,
    name: name,
    brand: null,
    imageUrl: null,
    usedAmount: 1,
    usedUnit: InventoryAmountUnit.piece,
    totalKcal: 0,
    totalProtein: 0,
    totalCarbs: 0,
    totalFat: 0,
    sourceItemSnapshot: item,
  );
}

/// A food of a Vorlage, as a piece food: [name], saved from the receipt line
/// [printed]; [catalog] and [barcode] make it a known product, [aiEstimated]
/// an estimate of the AI, [id] tells two packs of one food apart.
PreparedMealComponent _food(
  String name, {
  String? printed,
  bool catalog = false,
  bool barcode = false,
  bool aiEstimated = false,
  String? id,
}) {
  final item = InventoryItem.create(
    id: id ?? name,
    name: name,
    ocrName: printed,
    entryDate: DateTime.utc(2026, 10),
    storeName: 'Store',
    quantity: 4,
    initialQuantity: 4,
    barcode: barcode ? '4000417025005' : null,
    globalFoodItemId: catalog ? 'catalog-1' : null,
    aiEstimated: aiEstimated,
  );
  return PreparedMealComponent(
    inventoryItemId: id ?? name,
    name: name,
    brand: null,
    imageUrl: null,
    usedAmount: 1,
    usedUnit: InventoryAmountUnit.piece,
    totalKcal: 0,
    totalProtein: 0,
    totalCarbs: 0,
    totalFat: 0,
    sourceItemSnapshot: item,
  );
}

Future<void> _settle() async {
  for (var i = 0; i < 6; i++) {
    await pumpEventQueue(times: 30);
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

Future<void> _until(bool Function() done) async {
  for (var i = 0; i < 60 && !done(); i++) {
    await pumpEventQueue(times: 30);
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

Override _status(AppUpdateStatus status) =>
    appUpdateStatusProvider.overrideWith((ref) => Stream.value(status));

({ProviderContainer container, FakePreparedMealTemplateRepository templates})
_open(
  FakeItemIconServer server,
  List<PreparedMeal> recipes, {
  String recipeId = 'r',
  Override? status,
  void Function(ProviderContainer container)? before,
}) {
  final templates = FakePreparedMealTemplateRepository(templates: recipes);
  final container = ProviderContainer(
    overrides: [
      preparedMealTemplateRepositoryProvider.overrideWithValue(templates),
      itemIconHttpClientProvider.overrideWithValue(server.client),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      status ?? _status(const AppUpToDate()),
    ],
  );
  addTearDown(container.dispose);
  before?.call(container);
  container.listen(recipeLineIconsProvider(recipeId), (_, _) {});
  return (container: container, templates: templates);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final answers = {'Zwiebel': 'zwiebel', 'Mehl': 'gewuerz'};

  test('stores only recipeLineIcons, by the food of each line', () async {
    final server = FakeItemIconServer(answers: answers);
    final env = _open(server, [_recipe()]);
    await _until(() => env.templates.writeCount > 0);
    await _settle();

    final stored = env.templates.templates.single;
    expect(stored.recipeLineIcons, {
      'zwiebel': const ItemIcon(name: 'zwiebel', generation: 1),
      'mehl': const ItemIcon(name: 'gewuerz', generation: 1),
    });
    expect(
      stored.copyWith(recipeLineIcons: const {}),
      _recipe(),
      reason: 'nothing else of the recipe changed',
    );
    expect(server.askedNames.map((name) => name.toLowerCase()).toSet(), {
      'zwiebel',
      'mehl',
    }, reason: 'only the food goes, not the amount');
  });

  test('a recipe edited meanwhile keeps the edit', () async {
    final server = FakeItemIconServer(answers: answers)..hold();
    final env = _open(server, [_recipe()]);
    await _until(() => server.requests.isNotEmpty);

    await env.templates.save(_recipe(name: 'Brot neu'));
    server.release();
    await _until(
      () => env.templates.templates.single.recipeLineIcons.isNotEmpty,
    );
    await _settle();

    final stored = env.templates.templates.single;
    expect(stored.name, 'Brot neu');
    expect(stored.recipeLineIcons.keys.toSet(), {'zwiebel', 'mehl'});
  });

  test('a line whose food is gone by then gets no icon', () async {
    final server = FakeItemIconServer(answers: answers)..hold();
    final env = _open(server, [_recipe()]);
    await _until(() => server.requests.isNotEmpty);

    await env.templates.save(_recipe(lines: const ['200 g Mehl']));
    server.release();
    await _until(
      () => env.templates.templates.single.recipeLineIcons.isNotEmpty,
    );
    await _settle();

    expect(env.templates.templates.single.recipeLineIcons.keys, ['mehl']);
  });

  test(
    '"2 Zwiebel" and "1 Zwiebel" are one food: one name, one icon',
    () async {
      final server = FakeItemIconServer(answers: answers);
      final env = _open(server, [
        _recipe(lines: const ['1 Zwiebel', '2 Zwiebel']),
      ]);
      await _until(() => env.templates.writeCount > 0);
      await _settle();

      expect(server.askedNames, hasLength(1));
      expect(env.templates.templates.single.recipeLineIcons.keys, ['zwiebel']);
    },
  );

  test('a Vorlage food that the AI estimated is not asked', () async {
    final server = FakeItemIconServer(answers: {'Mehl': 'gewuerz'});
    final env = _open(server, [
      _recipe(
        lines: const [],
        components: [_piece('Lasagne', aiEstimated: true), _piece('Mehl')],
      ),
    ]);
    await _until(() => server.askedNames.isNotEmpty);
    await _settle();

    final asked = server.askedNames.map((name) => name.toLowerCase());
    expect(asked, isNot(contains('lasagne')));
    expect(asked, contains('mehl'));
    expect(env.templates.templates.single.recipeLineIcons.keys, ['mehl']);
  });

  test(
    'nothing is written while the app is below the minimum version',
    () async {
      final server = FakeItemIconServer(answers: answers);
      final env = _open(server, [
        _recipe(),
      ], status: _status(const AppUpdateRequired()));
      await _until(() => server.askedNames.isNotEmpty);
      await _settle();

      expect(env.templates.writeCount, 0);
      expect(env.templates.templates.single, _recipe());
    },
  );

  test('nothing is written while the status is unknown', () async {
    final server = FakeItemIconServer(answers: answers);
    final env = _open(
      server,
      [_recipe()],
      status: appUpdateStatusProvider.overrideWith(
        (ref) => StreamController<AppUpdateStatus>().stream,
      ),
    );
    await _until(() => server.askedNames.isNotEmpty);
    await _settle();

    expect(env.templates.writeCount, 0);
  });

  test('a recipe that is gone is no error and asks nothing', () async {
    final server = FakeItemIconServer(answers: answers);
    final env = _open(server, [_recipe()], recipeId: 'ghost');
    await _settle();

    expect(server.requests, isEmpty);
    expect(env.templates.writeCount, 0);
  });

  test('a recipe deleted before the write is no error', () async {
    final server = FakeItemIconServer(answers: answers)..hold();
    final env = _open(server, [_recipe()]);
    await _until(() => server.requests.isNotEmpty);

    await env.templates.delete('r');
    server.release();
    await _settle();

    expect(env.templates.templates, isEmpty);
  });

  group('E70: a food of a Vorlage called like its printed receipt line', () {
    PreparedMeal vorlage(List<PreparedMealComponent> components) =>
        _recipe(lines: const [], components: components);

    test('E70: my own product "GURKEN" saved from the printed "GURKEN" (no '
        'catalog product, no barcode): its name does not go out', () async {
      final server = FakeItemIconServer(answers: {'Mehl': 'gewuerz'});
      _open(server, [
        vorlage([_food('GURKEN', printed: 'GURKEN'), _food('Mehl')]),
      ]);
      await _until(() => server.askedNames.isNotEmpty);
      await _settle();

      expect(server.askedNames, ['Mehl'], reason: 'only "Mehl" goes out');
    });

    test('E70: the same food still shows the icon of a same-named item of '
        'the household', () async {
      final server = FakeItemIconServer(answers: {'Mehl': 'gewuerz'});
      final env = _open(
        server,
        [
          vorlage([_food('GURKEN', printed: 'GURKEN'), _food('Mehl')]),
        ],
        before: (container) => container
            .read(itemIconsProvider.notifier)
            .report('inventory', const [
              (
                itemId: 'v1',
                name: 'Gurken',
                icon: ItemIcon(name: 'gurke', generation: 1),
              ),
            ]),
      );
      await _until(() => env.templates.writeCount > 0);
      await _settle();

      expect(server.askedNames, ['Mehl']);
      expect(
        env.templates.templates.single.recipeLineIcons['gurken']?.name,
        'gurke',
      );
    });

    test('E70: a catalog product of that name: its name "GURKEN" goes '
        'out', () async {
      final server = FakeItemIconServer(answers: {'GURKEN': 'gurke'});
      _open(server, [
        vorlage([_food('GURKEN', printed: 'GURKEN', catalog: true)]),
      ]);
      await _until(() => server.askedNames.isNotEmpty);
      await _settle();

      expect(server.askedNames, ['GURKEN']);
    });

    test('E70: a product with a barcode of that name: its name "GURKEN" '
        'goes out, never the barcode', () async {
      final server = FakeItemIconServer(answers: {'GURKEN': 'gurke'});
      _open(server, [
        vorlage([_food('GURKEN', printed: 'GURKEN', barcode: true)]),
      ]);
      await _until(() => server.askedNames.isNotEmpty);
      await _settle();

      expect(server.askedNames, ['GURKEN']);
      expect(
        server.requests.any((r) => r.body.contains('4000417025005')),
        isFalse,
      );
    });

    test('E70: "Mozzarella 125 g", a piece food that the AI estimated: its '
        'name does not go out', () async {
      final server = FakeItemIconServer(answers: {'Mehl': 'gewuerz'});
      _open(server, [
        vorlage([_food('Mozzarella 125 g', aiEstimated: true), _food('Mehl')]),
      ]);
      await _until(() => server.askedNames.isNotEmpty);
      await _settle();

      expect(server.askedNames, ['Mehl'], reason: 'no "Mozzarella" goes out');
    });

    test('E70: two packs of one food in one line, one of them an AI '
        'estimate: the line is not asked', () async {
      final server = FakeItemIconServer(answers: {'Mehl': 'gewuerz'});
      _open(server, [
        vorlage([
          _food('Gurken', catalog: true, id: 'pack-1'),
          _food('Gurken', aiEstimated: true, id: 'pack-2'),
          _food('Mehl'),
        ]),
      ]);
      await _until(() => server.askedNames.isNotEmpty);
      await _settle();

      expect(server.askedNames, ['Mehl']);
    });

    test(
      'E70: two packs of one food in one line, one of them my own '
      'product called like its printed line: the line is not asked',
      () async {
        final server = FakeItemIconServer(answers: {'Mehl': 'gewuerz'});
        _open(server, [
          vorlage([
            _food('Gurken', catalog: true, id: 'pack-1'),
            _food('Gurken', printed: 'Gurken', id: 'pack-2'),
            _food('Mehl'),
          ]),
        ]);
        await _until(() => server.askedNames.isNotEmpty);
        await _settle();

        expect(server.askedNames, ['Mehl']);
      },
    );

    test('E70: a normal recipe with the ingredient line "2 GURKEN": '
        '"GURKEN" is asked, as before', () async {
      final server = FakeItemIconServer(answers: {'GURKEN': 'gurke'});
      _open(server, [
        _recipe(lines: const ['2 GURKEN']),
      ]);
      await _until(() => server.askedNames.isNotEmpty);
      await _settle();

      expect(server.askedNames, ['GURKEN']);
    });
  });
}
