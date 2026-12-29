// LK9 at the Kochbuch: removing a recipe deletes its last cookings,
// "Rückgängig" brings them back, and a failure on the way never stops the
// removal.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/app_snack_bar_card.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/cookbook_new/data/recipe_assignment_repository.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_page.dart';
import 'package:yamt/features/cookbook_new/presentation/'
    'cookbook_remove_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_entry_ink_well.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_recipe_row.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_cook_run_repository.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../helpers/fake_recipe_assignment_client.dart';
import '../../../helpers/fake_signed_in_user.dart';
import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import '../../../support/prepared_meal_test_data.dart';
import '../../recipes/last_cook/last_cook_harness.dart';

final PreparedMeal _recipe =
    preparedMealTestData(id: 'pasta', imageAssetId: 'pasta-photo').copyWith(
      name: 'One-pan pasta',
      imageUrl: 'https://example.com/pasta.jpg',
      recipeUrl: 'https://example.com/pasta',
      recipeIngredients: const ['200 g Pasta', '150 g Tomato sauce'],
      recipeIngredientAssignments: const {
        '200 g Pasta': ['pasta-item'],
      },
    );

final Finder _recipeCard = find.byKey(CookbookRecipeRow.rowKey('pasta'));
final Finder _snackBar = find.byKey(CookbookRemoveFlow.snackBarKey);

Widget _app({
  required FakePreparedMealTemplateRepository templates,
  required HouseholdDataScope? scope,
}) {
  final router = GoRouter(
    initialLocation: AppRoutes.homeInventoryTemplates,
    routes: [
      GoRoute(
        path: AppRoutes.homeInventoryTemplates,
        builder: (context, state) => const CookbookPage(),
      ),
    ],
  );
  addTearDown(router.dispose);
  final container = ProviderContainer(
    overrides: [
      householdDataScopeProvider.overrideWithValue(scope),
      recipeAssignmentTemplateClientProvider.overrideWithValue(
        FakeRecipeAssignmentClient().request,
      ),
      preparedMealTemplateRepositoryProvider.overrideWithValue(templates),
      preparedMealRepositoryProvider.overrideWithValue(
        FakePreparedMealRepository(),
      ),
      authStateChangesProvider.overrideWith(
        (ref) => Stream.value(FakeSignedInUser('uid-1')),
      ),
      cookRunRepositoryProvider.overrideWithValue(FakeCookRunRepository()),
      inventoryItemRepositoryProvider.overrideWithValue(_EmptyVorrat()),
      shoppingListRepositoryProvider.overrideWithValue(_EmptyShoppingList()),
    ],
  );
  addTearDown(container.dispose);
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      locale: const Locale('en'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

Future<void> _remove(WidgetTester tester) async {
  await tester.ensureVisible(_recipeCard);
  await tester.pumpAndSettle();
  await tester.longPress(_recipeCard);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(CookbookEntryInkWell.removeKey));
  await tester.pumpAndSettle();
  await tapDeed(tester, settle: false);
  await tester.pumpAndSettle();
}

Future<void> _undo(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: _snackBar,
      matching: find.byKey(AppSnackBarCard.actionKey),
    ),
  );
  await tester.pumpAndSettle();
}

HouseholdDataScope _scope(LastCookHarness h) =>
    (householdId: 'h1', firestore: h.firestore, cipher: h.cipher);

Future<LastCookHarness> _householdWithLastCooks() async {
  final h = await LastCookHarness.open();
  await h.save(
    h.model('pasta', cookedAt: DateTime.utc(2026, 12, 20), kcal: 466),
  );
  await h.save(
    h.model(
      'pasta',
      versionId: 'spicy',
      cookedAt: DateTime.utc(2026, 12, 22),
      kcal: 510,
      cookingId: 'c2',
    ),
  );
  await h.save(
    h.model(
      'other',
      cookedAt: DateTime.utc(2026, 12, 21),
      kcal: 800,
      cookingId: 'c3',
    ),
  );
  return h;
}

Future<void> _settle(WidgetTester tester, LastCookHarness h) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
  }
}

void main() {
  testWidgets('LK9: removing the recipe deletes its last cookings of every '
      'version and only those', (tester) async {
    final h = (await tester.runAsync(_householdWithLastCooks))!;
    final templates = FakePreparedMealTemplateRepository(templates: [_recipe]);
    await tester.pumpWidget(_app(templates: templates, scope: _scope(h)));
    await tester.pumpAndSettle();

    await _remove(tester);
    await _settle(tester, h);

    expect(templates.templates, isEmpty);
    expect(await tester.runAsync(() => h.own('pasta')), isNull);
    expect(await tester.runAsync(() => h.own('pasta', 'spicy')), isNull);
    expect(await tester.runAsync(() => h.own('other')), isNotNull);
    expect(await tester.runAsync(h.documentCount), 1);
  });

  testWidgets('LK9: "Rückgängig" brings the recipe and all its last cookings '
      'back with their values', (tester) async {
    final h = (await tester.runAsync(_householdWithLastCooks))!;
    final templates = FakePreparedMealTemplateRepository(templates: [_recipe]);
    await tester.pumpWidget(_app(templates: templates, scope: _scope(h)));
    await tester.pumpAndSettle();
    await _remove(tester);
    await _settle(tester, h);

    await _undo(tester);
    await _settle(tester, h);

    expect(templates.templates, [_recipe]);
    final original = await tester.runAsync(() => h.own('pasta'));
    final spicy = await tester.runAsync(() => h.own('pasta', 'spicy'));
    expect(original?.perPortion.kcal, 466);
    expect(spicy?.perPortion.kcal, 510);
    expect(await tester.runAsync(h.documentCount), 3);
  });

  testWidgets('LK9: a server that refuses the delete does not stop the '
      'removal or its "Rückgängig"', (tester) async {
    final h = (await tester.runAsync(_householdWithLastCooks))!;
    h.firestore.refuse = FirebaseException(
      plugin: 'cloud_firestore',
      code: 'permission-denied',
    );
    final templates = FakePreparedMealTemplateRepository(templates: [_recipe]);
    await tester.pumpWidget(_app(templates: templates, scope: _scope(h)));
    await tester.pumpAndSettle();

    await _remove(tester);
    await _settle(tester, h);

    expect(templates.templates, isEmpty);
    expect(_recipeCard, findsNothing);
    expect(find.text('Could not remove One-pan pasta.'), findsNothing);

    await _undo(tester);
    await _settle(tester, h);

    expect(templates.templates, [_recipe]);
    expect(_recipeCard, findsOneWidget);
  });

  testWidgets('LK9: without a household key the removal and its '
      '"Rückgängig" still work', (tester) async {
    final templates = FakePreparedMealTemplateRepository(templates: [_recipe]);
    await tester.pumpWidget(_app(templates: templates, scope: null));
    await tester.pumpAndSettle();

    await _remove(tester);

    expect(templates.templates, isEmpty);
    expect(find.text('Could not remove One-pan pasta.'), findsNothing);
    expect(
      find.descendant(
        of: _snackBar,
        matching: find.text('One-pan pasta removed'),
      ),
      findsOneWidget,
    );

    await _undo(tester);

    expect(templates.templates, [_recipe]);
  });
}

class _EmptyVorrat implements InventoryItemRepository {
  @override
  Future<Set<String>> updateIcons(Map<String, ItemIconToStore> icons) async =>
      const {};

  @override
  Stream<List<InventoryItem>> watchAll() =>
      Stream.value(const <InventoryItem>[]);

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _EmptyShoppingList implements ShoppingListRepository {
  @override
  Future<void> updateIcons(
    Map<String, ItemIconToStore> icons, {
    required Set<String> privateIds,
  }) async {}

  @override
  bool holdsUnmigratedItems = false;

  @override
  Stream<List<ShoppingListItem>> watchAll() =>
      Stream.value(const <ShoppingListItem>[]);

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
