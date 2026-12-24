import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/cookbook_new/presentation/cookbook_page.dart';
import 'package:yamt/features/household/application/household_scope_provider.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/data/prepared_meal_image_picker.dart';
import 'package:yamt/features/inventory/data/prepared_meal_recipe_importer.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_photo_repository.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_repository.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_repository_contract.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kitchen_utensils/presentation/'
    'kitchen_utensils_page.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensil_sheet.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';
import 'package:yamt/l10n/app_localizations_en.dart';

import '../../../helpers/fake_cook_run_repository.dart';
import '../../../helpers/fake_kitchen_utensil_photo_repository.dart';
import '../../../helpers/fake_vorrat_lists.dart';
import '../../../helpers/root_navigator_test_utils.dart';
import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import '../../../support/fake_prepared_meal_image_picker.dart';

class _FakeKitchenUtensilRepository implements KitchenUtensilRepository {
  new({List<KitchenUtensil>? initialUtensils})
    : _utensils = List<KitchenUtensil>.from(
        initialUtensils ?? const <KitchenUtensil>[],
      );

  final StreamController<List<KitchenUtensil>> _controller =
      StreamController<List<KitchenUtensil>>.broadcast();
  List<KitchenUtensil> _utensils;

  @override
  Stream<List<KitchenUtensil>> watchAll() {
    return Stream<List<KitchenUtensil>>.multi((controller) {
      controller.add(List<KitchenUtensil>.from(_utensils));
      final subscription = _controller.stream.listen(controller.add);
      controller.onCancel = () {
        unawaited(subscription.cancel());
      };
    });
  }

  @override
  Future<List<KitchenUtensil>> readAll() async {
    return List<KitchenUtensil>.from(_utensils);
  }

  @override
  Future<bool> save(KitchenUtensil utensil) async {
    final index = _utensils.indexWhere((current) => current.id == utensil.id);
    if (index < 0) {
      _utensils = [..._utensils, utensil];
    } else {
      final nextUtensils = List<KitchenUtensil>.from(_utensils);
      nextUtensils[index] = utensil;
      _utensils = nextUtensils;
    }
    _controller.add(List<KitchenUtensil>.from(_utensils));
    return true;
  }

  @override
  Future<bool> update(
    String utensilId,
    KitchenUtensil Function(KitchenUtensil current) change,
  ) => throw UnimplementedError();

  @override
  Future<bool> delete(String utensilId) async {
    _utensils = _utensils
        .where((utensil) => utensil.id != utensilId)
        .toList(growable: false);
    _controller.add(List<KitchenUtensil>.from(_utensils));
    return true;
  }

  Future<void> dispose() => _controller.close();
}

class _FakePreparedMealTemplateRepository
    implements PreparedMealTemplateRepository {
  const new();

  @override
  Stream<List<PreparedMeal>> watchAll() {
    return Stream<List<PreparedMeal>>.value(const <PreparedMeal>[]);
  }

  @override
  Future<List<PreparedMeal>> readAll() async {
    return const <PreparedMeal>[];
  }

  @override
  Future<bool> save(PreparedMeal template) => _replaceAll([
    for (final stored in const <PreparedMeal>[])
      if (stored.id != template.id) stored,
    template,
  ]);

  @override
  Future<bool> update(
    String id,
    PreparedMeal? Function(PreparedMeal current) change,
  ) async => false;

  @override
  Future<bool> delete(String templateId) => _replaceAll([
    for (final stored in const <PreparedMeal>[])
      if (stored.id != templateId) stored,
  ]);

  Future<bool> _replaceAll(List<PreparedMeal> templates) async {
    return true;
  }
}

class _FakePreparedMealRecipeImporter extends PreparedMealRecipeImporter {
  const new();

  @override
  Future<PreparedMealRecipeImport?> importRecipe(
    String recipeUrl, {
    String? localeName,
  }) async {
    return null;
  }
}

Widget _buildKitchenHarness({
  required KitchenUtensilRepository repository,
  PreparedMealImagePicker? imagePicker,
}) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: AppRoutes.root,
        builder: (context, state) => const KitchenUtensilsPage(),
      ),
    ],
  );

  final container = ProviderContainer(
    overrides: [
      householdDataOwnerUserIdProvider.overrideWith((ref) => 'owner-1'),
      kitchenUtensilRepositoryProvider.overrideWithValue(repository),
      kitchenUtensilPhotoRepositoryProvider.overrideWithValue(
        FakeKitchenUtensilPhotoRepository(),
      ),
      preparedMealImagePickerProvider.overrideWithValue(
        imagePicker ?? FakePreparedMealImagePicker(),
      ),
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

Widget _buildCookbookHarness({
  required KitchenUtensilRepository kitchenRepository,
}) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: AppRoutes.root,
        builder: (context, state) => const CookbookPage(),
      ),
      GoRoute(
        path: AppRoutes.homeKitchenUtensils,
        builder: (context, state) => const KitchenUtensilsPage(),
      ),
    ],
  );

  final container = ProviderContainer(
    overrides: [
      householdDataOwnerUserIdProvider.overrideWith((ref) => 'owner-1'),
      kitchenUtensilRepositoryProvider.overrideWithValue(kitchenRepository),
      kitchenUtensilPhotoRepositoryProvider.overrideWithValue(
        FakeKitchenUtensilPhotoRepository(),
      ),
      authStateChangesProvider.overrideWith((ref) => Stream<User?>.value(null)),
      cookRunRepositoryProvider.overrideWithValue(FakeCookRunRepository()),
      preparedMealTemplateRepositoryProvider.overrideWithValue(
        const _FakePreparedMealTemplateRepository(),
      ),
      preparedMealRecipeImporterProvider.overrideWithValue(
        const _FakePreparedMealRecipeImporter(),
      ),
      preparedMealImagePickerProvider.overrideWithValue(
        FakePreparedMealImagePicker(),
      ),
      inventoryItemsProvider.overrideWith(
        () => FakeInventoryItems(Stream.value(const <InventoryItem>[])),
      ),
      preparedMealsProvider.overrideWith(
        () => FakePreparedMeals(Stream.value(const <PreparedMeal>[])),
      ),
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

/// The label of the empty-weight field (U18), as the English texts have it.
final String _weightLabel = AppLocalizationsEn().kitchenUtensilWeightLabel;

void main() {
  testWidgets('utensil sheet opens on root navigator by default', (
    tester,
  ) async {
    final rootObserver = RecordingNavigatorObserver();
    final nestedObserver = RecordingNavigatorObserver();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preparedMealImagePickerProvider.overrideWithValue(
            FakePreparedMealImagePicker(),
          ),
        ],
        child: nestedNavigatorHarness(
          rootObserver: rootObserver,
          nestedObserver: nestedObserver,
          locale: const Locale('en'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          child: Scaffold(
            body: Builder(
              builder: (context) {
                return TextButton(
                  onPressed: () {
                    unawaited(showKitchenUtensilSheet(context: context));
                  },
                  child: const Text('Open'),
                );
              },
            ),
          ),
        ),
      ),
    );

    rootObserver.clear();
    nestedObserver.clear();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expectRootPopupRoutePushed(
      rootObserver: rootObserver,
      nestedObserver: nestedObserver,
    );
    expect(find.widgetWithText(TextField, 'Name'), findsOneWidget);
  });

  testWidgets('adds edits and deletes a kitchen utensil', (tester) async {
    final repository = _FakeKitchenUtensilRepository();
    addTearDown(repository.dispose);

    await tester.pumpWidget(_buildKitchenHarness(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('No utensils saved yet.'), findsOneWidget);

    await tester.tap(find.text('Add').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Pot');
    await tester.enterText(find.widgetWithText(TextField, _weightLabel), '420');
    await tester.tap(find.widgetWithText(FilledButton, 'Add').last);
    await tester.pumpAndSettle();

    expect(find.text('Pot'), findsOneWidget);
    expect(find.text('420\u00a0g'), findsOneWidget);

    await tester.tap(find.text('Pot'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, _weightLabel), '430');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('430\u00a0g'), findsOneWidget);

    await tester.tap(find.text('Pot'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete utensil'));
    await tester.pumpAndSettle();
    await tapDeed(tester);
    await tester.pumpAndSettle();

    expect(find.text('Pot'), findsNothing);
    expect(find.text('No utensils saved yet.'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(find.text('Pot'), findsOneWidget);
    expect(find.text('430\u00a0g'), findsOneWidget);
  });

  testWidgets('the add sheet is titled "Add utensil", with no hint for the '
      'weight, and the edit sheet keeps its button', (tester) async {
    final repository = _FakeKitchenUtensilRepository(
      initialUtensils: [
        KitchenUtensil(
          id: 'pot',
          name: 'Pot',
          weightGrams: 420,
          createdAt: DateTime.utc(2026, 11),
          updatedAt: DateTime.utc(2026, 11),
        ),
      ],
    );
    addTearDown(repository.dispose);
    await tester.pumpWidget(_buildKitchenHarness(repository: repository));
    await tester.pumpAndSettle();
    const helper = 'Empty, without the lid. Put it on the scale once.';

    await tester.tap(find.text('Add').first);
    await tester.pumpAndSettle();

    Finder inSheet(String text) => find.descendant(
      of: find.byType(KitchenUtensilSheet),
      matching: find.text(text),
    );
    expect(inSheet('Add utensil'), findsOneWidget);
    expect(inSheet(helper), findsNothing, reason: 'the weight hint is gone');
    expect(find.widgetWithText(FilledButton, 'Add'), findsWidgets);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pot'));
    await tester.pumpAndSettle();

    expect(inSheet(helper), findsNothing);
    expect(inSheet('Add utensil'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Save'), findsOneWidget);
  });

  testWidgets('validates name or photo and weight', (tester) async {
    final repository = _FakeKitchenUtensilRepository();
    addTearDown(repository.dispose);

    await tester.pumpWidget(_buildKitchenHarness(repository: repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Add').last);
    await tester.pumpAndSettle();

    expect(find.text('Please enter a weight greater than 0.'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, _weightLabel), '100');
    await tester.tap(find.widgetWithText(FilledButton, 'Add').last);
    await tester.pumpAndSettle();

    expect(find.text('Add a name or photo.'), findsOneWidget);
  });

  testWidgets('opens kitchen utensils from cookbook action', (tester) async {
    final kitchenRepository = _FakeKitchenUtensilRepository();
    addTearDown(kitchenRepository.dispose);

    await tester.pumpWidget(
      _buildCookbookHarness(kitchenRepository: kitchenRepository),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cookbook'), findsOneWidget);

    await tester.tap(find.text('Utensils'));
    await tester.pumpAndSettle();

    expect(find.text('Utensils'), findsOneWidget);
    expect(find.text('No utensils saved yet.'), findsOneWidget);
  });
}
