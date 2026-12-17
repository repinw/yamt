import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/core/router/hero_sheet_page.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/calories/domain/quick_calorie_entry.dart';
import 'package:yamt/features/diary/presentation/diary_entry_details_page.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_amount_ruler.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_scaffold.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_when_menu.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/inventory_item_whole_list_writes.dart';
import '../../calories/support/fake_calories_repositories.dart';

class _MockUser extends Mock implements User;

/// A Vorrat that holds one pack of "Milch" per id of [ids].
class VorratWithMilk with InventoryItemWholeListWrites {
  /// Creates a Vorrat with the packs [ids]; none means the item is gone.
  const new(this.ids);

  /// Ids of the packs in the Vorrat.
  final List<String> ids;

  @override
  Future<List<InventoryItem>> readAll() async => [
    for (final id in ids)
      InventoryItem.create(
        id: id,
        name: 'Milch',
        entryDate: DateTime(2026, 2, 20),
        storeName: 'Aldi',
        quantity: 1,
        initialAmount: 1000,
        currentAmount: 800,
        amountUnit: InventoryAmountUnit.milliliter,
      ),
  ];

  @override
  Stream<List<InventoryItem>> watchAll() => Stream.fromFuture(readAll());

  @override
  Future<bool> replaceItems(List<InventoryItem> items) async => true;

  @override
  Future<bool> appendAll(List<InventoryItem> items) async => true;
}

/// The wall clock of the details tests: 2026-02-26, 9:30.
final detailsNow = DateTime(2026, 2, 26, 9, 30);

/// Marker text of the page below the details page.
const diaryBelowText = 'Tagebuch darunter';

/// Id of the entry that [openEntryDetails] opens.
const detailsEntryId = 'entry-1';

final _loggedAt = DateTime(2026, 2, 25, 8);

/// "Haferflocken", 50 g, as a plain entry (a product eaten straight into the
/// diary).
CalorieEntry oatsEntry({MealType mealType = MealType.breakfast}) =>
    CalorieEntry.create(
      id: detailsEntryId,
      userId: 'user-1',
      name: 'Haferflocken',
      mealType: mealType,
      consumedAmount: 50,
      consumedUnit: ConsumedUnit.grams,
      per100Kcal: 370,
      per100Protein: 13,
      per100Carbs: 60,
      per100Fat: 7,
      loggedAt: _loggedAt,
      createdAt: _loggedAt,
      updatedAt: _loggedAt,
    );

/// A Schnelleintrag "Kuchen", 300 kcal.
CalorieEntry quickCake() => buildQuickCalorieEntry(
  id: detailsEntryId,
  userId: 'user-1',
  name: 'Kuchen',
  mealType: MealType.snack,
  loggedAt: DateTime(2026, 2, 25, 15),
  now: DateTime(2026, 2, 25, 15),
  kcal: 300,
);

/// A KI estimate eaten straight into the diary.
CalorieEntry estimatedPasta() => CalorieEntry.create(
  id: detailsEntryId,
  userId: 'user-1',
  name: 'Nudelauflauf',
  mealType: MealType.lunch,
  consumedAmount: 300,
  consumedUnit: ConsumedUnit.grams,
  per100Kcal: 150,
  per100Protein: 6,
  per100Carbs: 20,
  per100Fat: 5,
  loggedAt: DateTime(2026, 2, 25, 12),
  createdAt: DateTime(2026, 2, 25, 12),
  updatedAt: DateTime(2026, 2, 25, 12),
).copyWith(nutritionEstimated: true);

/// "Milch", 200 ml, eaten from the Vorrat pack `vorrat-1`.
CalorieEntry milkFromVorrat() => CalorieEntry.create(
  id: detailsEntryId,
  userId: 'user-1',
  name: 'Milch',
  mealType: MealType.breakfast,
  consumedAmount: 200,
  consumedUnit: ConsumedUnit.milliliters,
  per100Kcal: 64,
  per100Protein: 3,
  per100Carbs: 5,
  per100Fat: 3.5,
  sourceInventoryItemId: 'vorrat-1',
  sourceInventoryAmountToRestore: 200,
  loggedAt: _loggedAt,
  createdAt: _loggedAt,
  updatedAt: _loggedAt,
);

CalorieEntryBundleComponent _food(
  String name, {
  String? itemId,
  int? restore,
}) => CalorieEntryBundleComponent(
  name: name,
  amountLabel: '100 g',
  totalKcal: 100,
  totalProtein: 5,
  totalCarbs: 10,
  totalFat: 2,
  sourceInventoryItemId: itemId,
  sourceInventoryAmountToRestore: restore,
);

/// A several-food entry "Reisbowl"; with [fromVorrat] one food took stock.
CalorieEntry riceBowl({bool fromVorrat = false}) =>
    CalorieEntry.create(
      id: detailsEntryId,
      userId: 'user-1',
      name: 'Reisbowl',
      mealType: MealType.lunch,
      consumedAmount: 1,
      consumedUnit: ConsumedUnit.grams,
      per100Kcal: 200,
      per100Protein: 10,
      per100Carbs: 20,
      per100Fat: 4,
      loggedAt: DateTime(2026, 2, 25, 12),
      createdAt: DateTime(2026, 2, 25, 12),
      updatedAt: DateTime(2026, 2, 25, 12),
    ).copyWith(
      bundleComponents: [
        _food('Reis'),
        _food(
          'Milch',
          itemId: fromVorrat ? 'vorrat-1' : null,
          restore: fromVorrat ? 200 : null,
        ),
      ],
    );

/// Portions of the prepared meal "Chili".
CalorieEntry chiliPortions() {
  final at = DateTime(2026, 2, 25, 12);
  return CalorieEntry.bundle(
    id: detailsEntryId,
    userId: 'user-1',
    name: 'Chili',
    mealType: MealType.lunch,
    totalKcal: 420,
    totalProtein: 28,
    totalCarbs: 35,
    totalFat: 18,
    bundleSourcePreparedMealId: 'prepared-1',
    bundleConsumedPortions: 0.5,
    bundleTotalPortions: 4,
    bundleComponents: [_food('Bohnen')],
    loggedAt: at,
    createdAt: at,
    updatedAt: at,
  );
}

/// Stands in for the diary and opens the details page on its first frame, so
/// the page can close back to it.
class _OpenDetails extends StatefulWidget {
  const new();

  @override
  State<_OpenDetails> createState() => _OpenDetailsState();
}

class _OpenDetailsState extends State<_OpenDetails> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(
          context.push<void>(
            AppRoutes.homeCaloriesEntryDetailsPath(detailsEntryId),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Text(diaryBelowText));
  }
}

/// Opens the details page of the entry [entries] holds, in German. Returns
/// the diary the entries live in.
Future<FakeCalorieLogRepository> openEntryDetails(
  WidgetTester tester,
  List<CalorieEntry> entries, {
  List<Override> overrides = const <Override>[],
}) async {
  final log = FakeCalorieLogRepository(initialEntries: entries);
  final settings = FakeCalorieSettingsRepository();
  addTearDown(log.dispose);
  addTearDown(settings.dispose);
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => const _OpenDetails()),
      GoRoute(
        path: AppRoutes.homeCaloriesEntryDetails,
        pageBuilder: (context, state) => HeroSheetPage<void>(
          key: state.pageKey,
          child: DiaryEntryDetailsPage(
            entryId: state.pathParameters['entryId']!,
          ),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  final container = ProviderContainer(
    overrides: [
      authStateChangesProvider.overrideWith((ref) => Stream<User?>.value(user)),
      firebaseFirestoreProvider.overrideWith((ref) => null),
      userProfileProvider.overrideWith((ref) => Stream.value(null)),
      clockProvider.overrideWithValue(() => detailsNow),
      calorieLogRepositoryProvider.overrideWithValue(log),
      calorieSettingsRepositoryProvider.overrideWithValue(settings),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        locale: const Locale('de'),
        routerConfig: router,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return log;
}

/// The overrides that put [vorrat] under the details page.
List<Override> vorratOverrides(VorratWithMilk vorrat) => [
  inventoryItemRepositoryProvider.overrideWithValue(vorrat),
];

/// Whether the details page is open.
bool detailsPageIsOpen() =>
    find.byType(DiaryEntryDetailsPage).evaluate().isNotEmpty;

/// Taps the trash "Eintrag entfernen" of the open details page.
Future<void> tapRemoveEntry(WidgetTester tester) async {
  final trash = find.byKey(EatPageScaffold.deleteButtonKey);
  await tester.ensureVisible(trash);
  await tester.pumpAndSettle();
  await tester.tap(trash);
  await tester.pumpAndSettle();
}

/// Types [text] into the amount field of the details page.
Future<void> typeAmount(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(EatAmountRuler.fieldKey), text);
  await tester.pump();
}

/// The text of the amount field.
String amountText(WidgetTester tester) => tester
    .widget<TextField>(find.byKey(EatAmountRuler.fieldKey))
    .controller!
    .text;

/// Moves the open entry to [meal] with the meal menu (it saves at once).
Future<void> pickMeal(WidgetTester tester, String meal) async {
  await tester.tap(find.byKey(EatWhenMenu.buttonKey));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(CheckedPopupMenuItem<Object>, meal));
  await tester.pumpAndSettle();
  // The snack bar of the change sits on top of the X; let it pass.
  await tester.pump(const Duration(seconds: 6));
  await tester.pumpAndSettle();
}

/// Closes the details page with its X.
Future<void> tapDetailsClose(WidgetTester tester) async {
  final close = find.byKey(DiaryEntryDetailsPage.closeButtonKey);
  await tester.ensureVisible(close);
  await tester.pumpAndSettle();
  await tester.tap(close);
  await tester.pumpAndSettle();
}

/// Closes the details page with system back.
Future<void> detailsBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}
