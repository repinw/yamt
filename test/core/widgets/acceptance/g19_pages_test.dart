import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/data/item_icon_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/features/cookbook_new/application/recipe_line_icons.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';

import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../helpers/memory_app_preferences.dart';
import 'icon_choice_actions.dart';
import 'icon_choice_fixtures.dart';
import 'icon_choice_harness.dart';

// Source: G19, G20, G23 and E77 in lib/core/widgets/CRITERIA.md (#967,
// changed 2026-12-28), G9 and G11 (changed lines). Real pages over the
// household harness (fake Firestore, real repositories) and the real
// provider of the recipe lines. The gate is closed with
// `ItemIcons.allowAsking(allowed: false)` (contract of the builder), as the
// app root does it; the root itself is in g20_g21_g22_app_root_test.dart.

/// The gate of the icons closed from the start, as the app root closes it.
class _ClosedItemIcons extends ItemIcons {
  @override
  KnownItemIcons build() {
    final known = super.build();
    allowAsking(allowed: false);
    return known;
  }
}

final Override _switchOff = itemIconsProvider.overrideWith(
  _ClosedItemIcons.new,
);

Finder get _anyPage => find.byType(Scaffold).first;

PreparedMealComponent _food(String name, {bool catalog = false}) {
  final item = InventoryItem.create(
    id: name,
    name: name,
    ocrName: name,
    entryDate: DateTime.utc(2026, 10),
    storeName: 'Store',
    quantity: 4,
    initialQuantity: 4,
    globalFoodItemId: catalog ? 'catalog-1' : null,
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

PreparedMeal _vorlage(List<PreparedMealComponent> components) => PreparedMeal(
  id: 'r',
  name: 'Brot',
  totalPortions: 2,
  remainingPortions: 2,
  totalKcal: 0,
  totalProtein: 0,
  totalCarbs: 0,
  totalFat: 0,
  createdAt: DateTime.utc(2026, 11),
  updatedAt: DateTime.utc(2026, 11),
  components: components,
  recipeInstructions: const ['Alles mischen.'],
);

void main() {
  testWidgets('G19: a Vorrat item "Halloumi" without a picture, switch off: '
      'no icon request, the letter "H"', (tester) async {
    final server = FakeItemIconServer(answerForOthers: 'milch');
    final world = await IconWorld.open(tester, server: server);
    await world.seed(tester, vorrat: [vorratItem('Halloumi')]);
    await world.start(
      tester,
      location: AppRoutes.homeInventory,
      extraOverrides: [_switchOff],
    );
    await pumpForAsking(tester);
    await settle(tester);

    expect(server.askedNames, isEmpty);
    expect(letterIn(_anyPage, 'H'), findsWidgets);
    await drain(tester);
  });

  testWidgets('G19: icons that are already there stay with the switch off: '
      '"Butter" shows `butter`', (tester) async {
    final server = FakeItemIconServer(answerForOthers: 'milch');
    final world = await IconWorld.open(tester, server: server);
    await world.seed(
      tester,
      vorrat: [
        vorratItem('Butter', icon: 'butter'),
        vorratItem('Brot'),
      ],
    );
    await world.start(
      tester,
      location: AppRoutes.homeInventory,
      extraOverrides: [_switchOff],
    );
    await pumpForAsking(tester);
    await settle(tester);

    expect(server.askedNames, isEmpty);
    expect(iconOnScreen('butter'), findsWidgets);
    expect(letterIn(_anyPage, 'B'), findsWidgets, reason: '"Brot" shows "B"');
    await drain(tester);
  });

  testWidgets('G19: the recipe line "2 EL Olivenöl" on the recipe page, '
      'switch off: no icon request, the letter "O"', (tester) async {
    final server = FakeItemIconServer(answerForOthers: 'oel');
    final world = await IconWorld.open(tester, server: server);
    await world.seed(tester, recipes: [recipeOf('Olivenöl')]);
    await world.start(
      tester,
      location: AppRoutes.homeRecipePath('r1'),
      extraOverrides: [_switchOff],
    );
    await pumpForAsking(tester);
    await settle(tester);

    expect(server.askedNames, isEmpty);
    expect(letterIn(_anyPage, 'O'), findsWidgets);
    await drain(tester);
  });

  testWidgets('G19: the diary entry "Olivenöl" eaten before, switch off: '
      'no icon request', (tester) async {
    final server = FakeItemIconServer(answerForOthers: 'oel');
    final world = await IconWorld.open(tester, server: server);
    await world.seed(tester, diary: [diaryEntry('Olivenöl')]);
    await world.start(
      tester,
      location: AppRoutes.homeDiary,
      extraOverrides: [_switchOff],
    );
    await pumpForAsking(tester);
    await settle(tester);

    expect(server.askedNames, isEmpty);
    await drain(tester);
  });

  group(
    'G19: the Vorlage and the recipe lines through their real provider',
    () {
      Future<
        ({FakeItemIconServer server, FakePreparedMealTemplateRepository store})
      >
      open(List<PreparedMeal> recipes) async {
        final server = FakeItemIconServer(answerForOthers: 'gurke');
        final store = FakePreparedMealTemplateRepository(templates: recipes);
        final container = ProviderContainer(
          overrides: [
            preparedMealTemplateRepositoryProvider.overrideWithValue(store),
            itemIconHttpClientProvider.overrideWithValue(server.client),
            appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
            appUpdateStatusProvider.overrideWith(
              (ref) => Stream.value(const AppUpToDate()),
            ),
            _switchOff,
          ],
        );
        addTearDown(container.dispose);
        container.listen(recipeLineIconsProvider('r'), (_, _) {});
        for (var i = 0; i < 8; i++) {
          await pumpEventQueue(times: 30);
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
        return (server: server, store: store);
      }

      test('G19: the Vorlage with the food "GURKEN", the catalog product: '
          'nothing goes out when I open it', () async {
        final env = await open([
          _vorlage([_food('GURKEN', catalog: true)]),
        ]);

        expect(env.server.askedNames, isEmpty);
      });

      test('G19: the recipe lines "2 EL Olivenöl" and "400 g Rispentomaten": '
          'nothing goes out', () async {
        final recipe = _vorlage(
          const [],
        ).copyWith(recipeIngredients: ['2 EL Olivenöl', '400 g Rispentomaten']);
        final env = await open([recipe]);

        expect(env.server.askedNames, isEmpty);
      });
    },
  );

  group('G9, G11 and E77: the check of the drawings goes on, carrying no '
      'name', () {
    testWidgets('E77: an item with the icon `halloumi` of another member '
        'shows `halloumi` once the new drawings are fetched; the fetch '
        'carries no name', (tester) async {
      final server = FakeItemIconServer(answerForOthers: 'milch')
        ..pictures = 'B'
        ..drawAll(['halloumi']);
      final world = await IconWorld.open(tester, server: server);
      await world.seed(
        tester,
        vorrat: [vorratItem('Halloumi', icon: 'halloumi')],
      );
      await world.start(
        tester,
        location: AppRoutes.homeInventory,
        extraOverrides: [_switchOff],
      );
      await pumpUntil(tester, () => server.gets.isNotEmpty);
      await settle(tester);

      expect(server.gets, isNotEmpty, reason: 'the fetch of the drawings');
      expect(server.posts, isEmpty, reason: 'no request with names');
      expect(server.askedNames, isEmpty);
      for (final request in server.gets) {
        expect(request.body, isEmpty, reason: 'a fetch carries no name');
        expect(request.url.hasQuery, isFalse);
      }
      expect(iconOnScreen('halloumi'), findsWidgets);
      await drain(tester);
    });

    testWidgets('G11: "Icon ändern" offers the newest drawings and my pick '
        'holds, with the switch off', (tester) async {
      final server = FakeItemIconServer(answerForOthers: 'milch')
        ..pictures = 'B'
        ..drawAll(['tabak']);
      final world = await IconWorld.open(tester, server: server);
      await world.seed(tester, vorrat: [vorratItem('Olivenöl', icon: 'oel')]);
      await world.start(
        tester,
        location: AppRoutes.homeInventory,
        extraOverrides: [_switchOff],
      );

      await chooseOnVorratPage(tester, world, 'Olivenöl', 'tabak');
      await settle(tester);

      expect(server.posts, isEmpty, reason: 'no name goes out');
      expect(server.gets, isNotEmpty, reason: 'the newest drawings');
      expect(iconOnScreen('tabak'), findsWidgets, reason: 'the pick holds');
      await drain(tester);
    });
  });

  testWidgets('G23: Anna (switch on) asks "Milch"; on my phone, with my '
      'switch off, I see `milch` and send nothing; a new "Milch" in my '
      'Vorrat shows `milch`', (tester) async {
    final server = FakeItemIconServer(answers: {'Milch': 'milch'});
    final world = await IconWorld.open(tester, server: server);
    await world.seed(tester, shopping: [shoppingEntry('Milch')]);
    // Anna's phone: the gate is open.
    await world.start(tester, uid: 'user-2');
    await pumpUntil(tester, () => server.askedNames.isNotEmpty);
    await settle(tester);
    expect(server.askedNames, ['Milch'], reason: "Anna's phone asks");

    // My phone: my switch is off.
    await world.start(tester, extraOverrides: [_switchOff]);
    await settle(tester);

    expect(server.askedNames, ['Milch'], reason: 'my phone sends nothing');
    expect(iconOnScreen('milch'), findsWidgets, reason: 'I see `milch` too');

    // Through the repository of the phone that runs: a new "Milch" comes
    // into my Vorrat.
    await tester.runAsync(
      () => world.container.read(inventoryItemRepositoryProvider).appendAll([
        vorratItem('Milch'),
      ]),
    );
    await world.goTo(tester, AppRoutes.homeInventory);
    await settle(tester);
    expect(server.askedNames, ['Milch']);
    expect(iconOnScreen('milch'), findsWidgets);
    await drain(tester);
  });
}
