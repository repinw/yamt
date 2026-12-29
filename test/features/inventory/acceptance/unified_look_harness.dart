import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/inventory_page.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_item_actions_card.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/'
    'shopping_shelf_choice_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/fake_shopping_shelf_choice_repository.dart';
import '../../../helpers/household_members_overrides.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';
import 'acceptance_harness.dart' show acceptanceNow;

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

/// A food that can be combined (it has nutrition values).
InventoryItem food(String id, String name, {String? imageUrl}) =>
    InventoryItem.create(
      id: id,
      name: name,
      entryDate: DateTime.utc(2026, 11),
      storeName: 'Aldi',
      quantity: 1,
      weight: '500 g',
      initialAmount: 500,
      currentAmount: 500,
      amountUnit: InventoryAmountUnit.gram,
      imageUrl: imageUrl,
      nutrition: const GlobalFoodNutrition(
        qualityStatus: GlobalFoodNutritionQualityStatus.verified,
        per100Kcal: 67,
        per100Fat: 0.2,
        per100Carbs: 4,
        per100Sugar: 4,
        per100Protein: 12,
        per100Salt: 0.1,
      ),
    );

/// The width of a phone in dp, the status bar height in dp.
const phoneWidth = 411.0;
const statusBarHeight = 28.0;

/// Opens the Vorrat page with [items] in German on a 411 dp wide phone with a
/// status bar, in the app theme. Only the data layer is faked.
Future<void> pumpVorratPage(
  WidgetTester tester, {
  required List<InventoryItem> items,
  List<PreparedMeal> meals = const [],
  ThemeData? theme,
  FakeInventoryItemRepository? repository,
  List<Override> extraOverrides = const [],
}) async {
  // The picture of a food is cached on disk; the cache wants a folder.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async => Directory.systemTemp.path,
      );
  addTearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        ),
  );
  const ratio = 3.0;
  tester.view
    ..devicePixelRatio = ratio
    ..physicalSize = const Size(phoneWidth * ratio, 900 * ratio)
    ..padding = const FakeViewPadding(top: statusBarHeight * ratio)
    ..viewPadding = const FakeViewPadding(top: statusBarHeight * ratio);
  addTearDown(tester.view.reset);
  final vorrat = repository ?? FakeInventoryItemRepository(items);
  final shopping = FakeShoppingListRepository();
  final shelves = FakeShoppingShelfChoiceRepository();
  final auth = _MockFirebaseAuth();
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  when(() => auth.currentUser).thenReturn(user);
  final container = ProviderContainer(
    overrides: [
      ...householdMembersOverrides(memberCount: 1),
      firebaseAuthProvider.overrideWithValue(auth),
      inventoryItemRepositoryProvider.overrideWithValue(vorrat),
      shoppingListRepositoryProvider.overrideWithValue(shopping),
      shoppingShelfChoiceRepositoryProvider.overrideWithValue(shelves),
      preparedMealRepositoryProvider.overrideWithValue(
        FakePreparedMealRepository(meals: meals),
      ),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      clockProvider.overrideWithValue(() => acceptanceNow),
      ...extraOverrides,
    ],
  );
  addTearDown(container.dispose);
  addTearDown(shelves.dispose);
  addTearDown(shopping.dispose);
  container.listen(inventoryItemsControllerProvider, (_, _) {});
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: theme ?? AppTheme.light(),
        // Some flows of the page ("In Vorrat" of Kombinieren) read the router.
        home: InheritedGoRouter(
          goRouter: GoRouter(
            routes: [GoRoute(path: '/', builder: (_, _) => const SizedBox())],
          ),
          child: const Scaffold(
            body: InventoryPage(includeHomeShellChrome: true),
          ),
        ),
      ),
    ),
  );
  await settle(tester);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    // The image cache schedules a 10 s clean-up when a picture loads.
    await tester.pump(const Duration(seconds: 11));
  });
}

/// The row of the food [id] in the Vorrat list.
Finder rowOf(String id) => find.byKey(ValueKey('inventory_entry_row_$id'));

/// Enters the selection by a long press on the row of [id].
Future<void> enterSelectionByLongPress(WidgetTester tester, String id) async {
  await tester.longPress(rowOf(id));
  await settle(tester);
}

/// Enters the selection from the eat page: opens the food [id], taps
/// "Mit anderem Lebensmittel kombinieren".
Future<void> enterSelectionFromEatPage(WidgetTester tester, String id) async {
  await tester.tap(rowOf(id));
  await settle(tester);
  final link = find.byKey(EatItemActionsCard.combineKey);
  expect(link, findsOneWidget, reason: 'the eat page offers the combine link');
  await tester.ensureVisible(link);
  await tester.tap(link);
  await settle(tester);
}

/// Lets the fake Firestore, the streams and the animations finish.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}
