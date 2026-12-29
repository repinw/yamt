import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod/src/framework.dart' show Override;
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/core/router/fade_sheet_page.dart';
import 'package:yamt/core/widgets/app_snack_bar_card.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/calorie_log_repository_contract.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/calories/domain/quick_calorie_entry.dart';
import 'package:yamt/features/diary/presentation/diary_entry_details_page.dart';
import 'package:yamt/features/diary/presentation/widgets/'
    'diary_entry_label_section.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_page_scaffold.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_when_menu.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_when_text.dart';
import 'package:yamt/features/inventory/presentation/widgets/'
    'inventory_pack_choice_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/food_snack_bar_test_utils.dart';
import '../../../helpers/inventory_item_whole_list_writes.dart';
import '../../../helpers/look_text_checks.dart';
import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import '../../calories/support/fake_calories_repositories.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../../inventory/acceptance/eat_dock_handles.dart';
import '../../inventory/acceptance/eat_memory.dart';

class _MockUser extends Mock implements User;

class _MockAuth extends Mock implements FirebaseAuth;

/// Writes the delete and its stock change to the diary fake and records the
/// stock that went back and came out again.
class _ItemStore implements InventoryCalorieEntryCommitStore {
  const new(this.diary, {required this.restored, required this.takenBack});

  final CalorieLogRepositoryContract diary;
  final List<(String, int)> restored;
  final List<(String, int)> takenBack;

  @override
  Future<List<InventoryCalorieEntryCommitResult>?> saveEntryAndRestoreItems({
    required CalorieEntry entry,
    required Map<String, int> amountsByItemId,
  }) async {
    await diary.saveEntry(entry);
    return _restore(amountsByItemId);
  }

  @override
  Future<List<InventoryCalorieEntryCommitResult>?> deleteEntryAndRestoreItems({
    required CalorieEntry entry,
    required Map<String, int> amountsByItemId,
  }) async {
    await diary.deleteEntry(entry.id);
    return _restore(amountsByItemId);
  }

  List<InventoryCalorieEntryCommitResult> _restore(Map<String, int> amounts) {
    restored.addAll([for (final e in amounts.entries) (e.key, e.value)]);
    return [for (final itemId in amounts.keys) _result(itemId)];
  }

  @override
  Future<List<InventoryCalorieEntryCommitResult>?>
  commitEntryAndInventoryItems({
    required CalorieEntry entry,
    required List<PendingInventoryConsumption> pendingConsumptions,
  }) async {
    await diary.saveEntry(entry);
    takenBack.addAll([
      for (final pending in pendingConsumptions)
        (pending.itemId, pending.amount),
    ]);
    return [for (final pending in pendingConsumptions) _result(pending.itemId)];
  }
}

InventoryCalorieEntryCommitResult _result(String itemId) =>
    InventoryCalorieEntryCommitResult(
      itemId: itemId,
      quantity: 1,
      currentAmount: 500,
    );

class _Items with InventoryItemWholeListWrites {
  const new(this.ids, {this.brand});

  final List<String> ids;
  final String? brand;

  @override
  Future<List<InventoryItem>> readAll() async => [
    for (final id in ids)
      InventoryItem.create(
        id: id,
        name: 'Skyr',
        brand: brand,
        entryDate: DateTime(2026, 2, 20),
        storeName: 'Aldi',
        quantity: 1,
        initialAmount: 500,
        currentAmount: 500,
        amountUnit: InventoryAmountUnit.gram,
      ),
  ];

  @override
  Stream<List<InventoryItem>> watchAll() => Stream.fromFuture(readAll());

  @override
  Future<bool> replaceItems(List<InventoryItem> items) async => true;

  @override
  Future<bool> appendAll(List<InventoryItem> items) async => true;
}

final _now = DateTime(2026, 2, 26, 9, 30);
const _diaryText = 'Diary below';

CalorieEntry _skyr({
  String? sourceInventoryItemId,
  int? sourceInventoryAmountToRestore,
}) {
  return CalorieEntry.create(
    id: 'entry-1',
    userId: 'user-1',
    name: 'Skyr',
    brand: 'Milbona, Lidl',
    mealType: MealType.breakfast,
    consumedAmount: 200,
    consumedUnit: ConsumedUnit.grams,
    per100Kcal: 100,
    per100Protein: 10,
    per100Carbs: 5,
    per100Fat: 1,
    sourceInventoryItemId: sourceInventoryItemId,
    sourceInventoryAmountToRestore: sourceInventoryAmountToRestore,
    loggedAt: DateTime(2026, 2, 25, 8),
    createdAt: DateTime(2026, 2, 25, 8),
    updatedAt: DateTime(2026, 2, 25, 8),
  );
}

CalorieEntry _preparedMeal() {
  final loggedAt = DateTime(2026, 2, 25, 12);
  return CalorieEntry.bundle(
    id: 'entry-1',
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
    bundleComponents: const [
      CalorieEntryBundleComponent(
        name: 'Beans',
        amountLabel: '150 g',
        totalKcal: 120,
        totalProtein: 8,
        totalCarbs: 18,
        totalFat: 1,
      ),
    ],
    loggedAt: loggedAt,
    createdAt: loggedAt,
    updatedAt: loggedAt,
  );
}

CalorieEntry _quickEntry() {
  final loggedAt = DateTime(2026, 2, 25, 15);
  return buildQuickCalorieEntry(
    id: 'entry-1',
    userId: 'user-1',
    name: 'Kuchen',
    mealType: MealType.snack,
    loggedAt: loggedAt,
    now: loggedAt,
    kcal: 350,
    fat: 18,
  );
}

/// Diary stand-in that opens the details page on its first frame, so the
/// page can close back to it.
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
          context.push<void>(AppRoutes.homeCaloriesEntryDetailsPath('entry-1')),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Text(_diaryText));
  }
}

Future<FakeCalorieLogRepository> _open(
  WidgetTester tester,
  List<CalorieEntry> entries, {
  List<Override> overrides = const <Override>[],
  Locale locale = const Locale('en'),
}) async {
  final logRepository = FakeCalorieLogRepository(initialEntries: entries);
  final settingsRepository = FakeCalorieSettingsRepository();
  addTearDown(logRepository.dispose);
  addTearDown(settingsRepository.dispose);
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  final auth = _MockAuth();
  when(() => auth.currentUser).thenReturn(user);

  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => const _OpenDetails()),
      GoRoute(
        path: AppRoutes.homeCaloriesEntryDetails,
        pageBuilder: (context, state) => FadeSheetPage<void>(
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
      firebaseAuthProvider.overrideWithValue(auth),
      clockProvider.overrideWithValue(() => _now),
      calorieLogRepositoryProvider.overrideWithValue(logRepository),
      calorieSettingsRepositoryProvider.overrideWithValue(settingsRepository),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        locale: locale,
        routerConfig: router,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return logRepository;
}

Finder get _saveButton => find.byKey(eatDockMainButtonKey);

/// The main button, to read its label and whether it is enabled.

bool _isPageOpen() => find.byType(DiaryEntryDetailsPage).evaluate().isNotEmpty;

/// Taps the undo of the top snack bar. The diary below the page shows the
/// same snack bar.
Future<void> _tapUndo(WidgetTester tester) async {
  await tester.tap(find.text('Undo').last);
  await tester.pumpAndSettle();
}

/// The day and the meal beside the close button.
List<String?> _whenTexts(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(
    find.descendant(
      of: find.byKey(EatWhenText.textKey),
      matching: find.byType(Text),
    ),
  ))
    text.data,
];

Future<void> _pickMeal(WidgetTester tester, String meal) async {
  await tester.tap(find.byKey(EatWhenMenu.buttonKey));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(CheckedPopupMenuItem<Object>, meal));
  await tester.pumpAndSettle();
}

Future<void> _tapCardLine(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

/// A Vorrat with the pack `inventory-1` and a commit store that records
/// the stock that went back and came out.
List<Override> _stockOverrides({
  required List<(String, int)> restored,
  required List<(String, int)> takenBack,
}) => [
  inventoryItemRepositoryProvider.overrideWithValue(
    const _Items(['inventory-1']),
  ),
  inventoryCalorieEntryCommitStoreProvider.overrideWith(
    (ref) => _ItemStore(
      ref.watch(calorieLogRepositoryProvider),
      restored: restored,
      takenBack: takenBack,
    ),
  ),
];

void main() {
  testWidgets('opens the entry with its label and amount', (tester) async {
    await _open(tester, [_skyr()]);

    expect(find.text('Skyr'), findsOneWidget);
    expect(find.text('Milbona'), findsOneWidget);
    expect(find.byKey(DiaryEntryLabelSection.labelKey), findsOneWidget);
    expect(find.text('Per 100 g'), findsOneWidget);
    expect(paragraphOf('200 g'), findsOneWidget);
    expect(numberText(tester), '200');
    expect(_whenTexts(tester), ['Feb\u00A025', 'Breakfast']);
    expect(find.text('200 kcal'), findsOneWidget);
    // "Nochmal eintragen" leads, delete and plan sit beside it.
    expect(
      find.descendant(of: _saveButton, matching: find.text('Log again')),
      findsOneWidget,
    );
    expect(find.byKey(eatDockBinKey), findsOneWidget);
    expect(find.byKey(EatPageScaffold.planButtonKey), findsOneWidget);
  });

  testWidgets('a changed amount turns "Nochmal" into "Speichern"', (
    tester,
  ) async {
    await _open(tester, [_skyr()]);

    await dockEnterAmount(tester, '150');
    await tester.pump();

    expect(
      find.descendant(of: _saveButton, matching: find.text('Save')),
      findsOneWidget,
    );
    expect(find.byKey(EatPageScaffold.planButtonKey), findsNothing);
  });

  testWidgets('an invalid amount keeps "Speichern" and hides plan', (
    tester,
  ) async {
    await _open(tester, [_skyr()]);

    await dockEnterNumber(tester, '');

    expect(
      find.descendant(of: _saveButton, matching: find.text('Save')),
      findsOneWidget,
    );
    expect(mainEnabled(tester), isFalse);
    expect(find.byKey(EatPageScaffold.planButtonKey), findsNothing);
  });

  testWidgets('plans the same food for a later day and closes', (tester) async {
    final plans = FakePlannedEntryRepository();
    final repository = await _open(
      tester,
      [_skyr()],
      overrides: [plannedEntryRepositoryProvider.overrideWithValue(plans)],
    );

    await tester.tap(find.byKey(EatPageScaffold.planButtonKey));
    await tester.pumpAndSettle();
    // The picker starts on tomorrow.
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    final plan = plans.plans.single;
    expect(plan.id, isNot('entry-1'));
    expect(plan.consumedAmount, 200);
    // Same meal and time of day as the entry, on the picked day.
    expect(plan.mealType, MealType.breakfast);
    expect(plan.loggedAt.day, 27);
    expect(plan.loggedAt.hour, repository.entries.single.loggedAt.hour);
    expect(repository.entries, hasLength(1));
    expect(_isPageOpen(), isFalse);
  });

  testWidgets('a plan of a Vorrat entry keeps its Vorrat stock', (
    tester,
  ) async {
    final plans = FakePlannedEntryRepository();
    await _open(
      tester,
      [
        _skyr(
          sourceInventoryItemId: 'inventory-1',
          sourceInventoryAmountToRestore: 200,
        ),
      ],
      overrides: [plannedEntryRepositoryProvider.overrideWithValue(plans)],
    );

    await tester.tap(find.byKey(EatPageScaffold.planButtonKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // Eating the plan takes the same stock from this item, like a plan from
    // the eat page.
    final plan = plans.plans.single;
    expect(plan.sourceInventoryItemId, 'inventory-1');
    expect(plan.sourceInventoryAmountToRestore, 200);
  });

  testWidgets('saves a changed amount, closes, and can undo it', (
    tester,
  ) async {
    final repository = await _open(tester, [_skyr()]);

    await dockEnterAmount(tester, '150');
    await tester.pump();

    expect(find.text('150 kcal'), findsOneWidget);
    expect(paragraphOf('150 g'), findsOneWidget);
    expect(repository.entries.single.consumedAmount, 200);

    await tester.tap(_saveButton);
    await tester.pumpAndSettle();

    final saved = repository.entries.single;
    expect(saved.consumedAmount, 150);
    expect(saved.totalKcal, 150);
    expect(saved.totalProtein, 15);
    expect(_isPageOpen(), isFalse);
    expect(find.text(_diaryText), findsOneWidget);
    expectFoodSnackBar(tester, 'Entry updated', 'Skyr');

    await _tapUndo(tester);

    expect(repository.entries.single.consumedAmount, 200);
    expect(repository.entries.single.totalKcal, 200);
  });

  testWidgets('an invalid amount disables saving', (tester) async {
    await _open(tester, [_skyr()]);

    await dockEnterAmount(tester, '0');
    await tester.pump();

    expect(mainEnabled(tester), isFalse);
    expect(
      find.text('Please enter a number greater than zero.'),
      findsOneWidget,
    );
  });

  testWidgets('a changed amount moves the stock of an inventory entry', (
    tester,
  ) async {
    final restored = <(String, int)>[];
    final takenBack = <(String, int)>[];
    final repository = await _open(
      tester,
      [
        _skyr(
          sourceInventoryItemId: 'inventory-1',
          sourceInventoryAmountToRestore: 200,
        ),
      ],
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(
          const _Items(['inventory-1']),
        ),
        inventoryCalorieEntryCommitStoreProvider.overrideWith(
          (ref) => _ItemStore(
            ref.watch(calorieLogRepositoryProvider),
            restored: restored,
            takenBack: takenBack,
          ),
        ),
      ],
    );

    await dockEnterAmount(tester, '300');
    await tester.pump();
    await tester.tap(_saveButton);
    await tester.pumpAndSettle();

    expect(repository.entries.single.consumedAmount, 300);
    expect(repository.entries.single.sourceInventoryAmountToRestore, 300);
    expect(takenBack, [('inventory-1', 100)]);

    await _tapUndo(tester);

    expect(repository.entries.single.consumedAmount, 200);
    expect(repository.entries.single.sourceInventoryAmountToRestore, 200);
    expect(restored, [('inventory-1', 100)]);
  });

  testWidgets('SB4: removes the entry with its picture and no amount line, '
      'closes, and can undo it', (tester) async {
    final repository = await _open(tester, [_skyr()]);

    await _tapCardLine(tester, eatDockBinKey);
    expect(
      repository.entries,
      isNotEmpty,
      reason: 'nothing goes before the answer',
    );
    await tapDeed(tester);
    await tester.pumpAndSettle();

    expect(repository.entries, isEmpty);
    expect(_isPageOpen(), isFalse);
    expect(find.text('Entry removed'), findsOneWidget);
    final card = tester.widget<AppSnackBarCard>(find.byType(AppSnackBarCard));
    expect(card.picture, isNotNull);
    expect(card.detail, isNull);

    await _tapUndo(tester);

    expect(repository.entries.single.id, 'entry-1');
  });

  testWidgets('removing an inventory entry can return its stock', (
    tester,
  ) async {
    final restored = <(String, int)>[];
    final takenBack = <(String, int)>[];
    final repository = await _open(
      tester,
      [
        _skyr(
          sourceInventoryItemId: 'inventory-1',
          sourceInventoryAmountToRestore: 200,
        ),
      ],
      overrides: [
        inventoryItemRepositoryProvider.overrideWithValue(
          const _Items(['inventory-1']),
        ),
        inventoryCalorieEntryCommitStoreProvider.overrideWith(
          (ref) => _ItemStore(
            ref.watch(calorieLogRepositoryProvider),
            restored: restored,
            takenBack: takenBack,
          ),
        ),
      ],
    );

    await _tapCardLine(tester, eatDockBinKey);
    await tester.tap(find.text('Return to inventory'));
    await tester.pumpAndSettle();

    expect(repository.entries, isEmpty);
    expect(restored, [('inventory-1', 200)]);
    expect(_isPageOpen(), isFalse);
    expect(find.text('Returned to inventory'), findsOneWidget);

    await _tapUndo(tester);

    expect(repository.entries.single.id, 'entry-1');
    expect(takenBack, [('inventory-1', 200)]);
  });

  testWidgets('moves the entry to another meal at once and can undo it', (
    tester,
  ) async {
    final repository = await _open(tester, [_skyr()]);

    await _pickMeal(tester, 'Snack');

    expect(repository.entries.single.mealType, MealType.snack);
    expect(repository.entries.single.updatedAt, _now);
    expect(_isPageOpen(), isTrue);
    expect(_whenTexts(tester), ['Feb\u00A025', 'Snack']);
    expect(find.text('Skyr moved to Snack'), findsOneWidget);

    await _tapUndo(tester);

    expect(repository.entries.single.mealType, MealType.breakfast);
    expect(_whenTexts(tester), ['Feb\u00A025', 'Breakfast']);
  });

  testWidgets('keeps the stored meal when the move fails', (tester) async {
    final repository = await _open(tester, [_skyr()]);
    repository.saveShouldFail = true;

    await _pickMeal(tester, 'Snack');

    expect(repository.entries.single.mealType, MealType.breakfast);
    expect(_whenTexts(tester), ['Feb\u00A025', 'Breakfast']);
    expect(find.text('Could not save entry.'), findsWidgets);
  });

  testWidgets('SB4: logs the same food again, names it and closes', (
    tester,
  ) async {
    final repository = await _open(tester, [_skyr()]);

    await _tapCardLine(tester, eatDockMainButtonKey);

    expect(repository.entries, hasLength(2));
    final repeated = repository.entries.last;
    expect(repeated.id, isNot('entry-1'));
    expect(repeated.consumedAmount, 200);
    expect(repeated.loggedAt, _now);
    expect(_isPageOpen(), isFalse);
    expect(find.text('Skyr logged'), findsOneWidget);
    expect(find.text('200 g · just now'), findsOneWidget);
  });

  testWidgets('"Nochmal" on a Vorrat entry asks for the pack and takes stock', (
    tester,
  ) async {
    final restored = <(String, int)>[];
    final takenBack = <(String, int)>[];
    final repository = await _open(tester, [
      _skyr(
        sourceInventoryItemId: 'inventory-1',
        sourceInventoryAmountToRestore: 200,
      ),
    ], overrides: _stockOverrides(restored: restored, takenBack: takenBack));

    await _tapCardLine(tester, eatDockMainButtonKey);
    expect(find.byKey(inventoryPackChoiceSkipKey), findsOneWidget);
    await tester.tap(find.byKey(inventoryPackChoiceRowKey('inventory-1')));
    await tester.pumpAndSettle();

    expect(repository.entries, hasLength(2));
    final repeated = repository.entries.last;
    expect(repeated.loggedAt, _now);
    expect(repeated.sourceInventoryItemId, 'inventory-1');
    expect(repeated.sourceInventoryAmountToRestore, 200);
    expect(takenBack, [('inventory-1', 200)]);
    expect(_isPageOpen(), isFalse);
    expect(find.text('Skyr logged'), findsOneWidget);
    expect(find.text('200 g · just now'), findsOneWidget);

    await _tapUndo(tester);

    expect(repository.entries.single.id, 'entry-1');
    expect(restored, [('inventory-1', 200)]);
  });

  testWidgets('"Nochmal" without taking stock logs only the food', (
    tester,
  ) async {
    final takenBack = <(String, int)>[];
    final repository = await _open(tester, [
      _skyr(
        sourceInventoryItemId: 'inventory-1',
        sourceInventoryAmountToRestore: 200,
      ),
    ], overrides: _stockOverrides(restored: [], takenBack: takenBack));

    await _tapCardLine(tester, eatDockMainButtonKey);
    await tester.tap(find.byKey(inventoryPackChoiceSkipKey));
    await tester.pumpAndSettle();

    expect(repository.entries, hasLength(2));
    expect(repository.entries.last.sourceInventoryItemId, isNull);
    expect(takenBack, isEmpty);
    expect(_isPageOpen(), isFalse);
  });

  testWidgets('a dismissed pack question logs nothing', (tester) async {
    final repository = await _open(tester, [
      _skyr(
        sourceInventoryItemId: 'inventory-1',
        sourceInventoryAmountToRestore: 200,
      ),
    ], overrides: _stockOverrides(restored: [], takenBack: []));

    await _tapCardLine(tester, eatDockMainButtonKey);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(repository.entries, hasLength(1));
    expect(_isPageOpen(), isTrue);
  });

  testWidgets('shows a prepared meal with its foods and without a ruler', (
    tester,
  ) async {
    await _open(tester, [_preparedMeal()], locale: const Locale('de'));

    expect(find.text('Chili'), findsOneWidget);
    expect(find.text('Mahlzeit'), findsOneWidget);
    expect(paragraphOf('0,5 von 4 Portionen'), findsOneWidget);
    expect(find.textContaining('Je 100'), findsNothing);
    expect(find.byKey(eatDockNumberKey), findsNothing);
    expect(find.text('Beans'), findsOneWidget);
    expect(find.text('150 g'), findsOneWidget);
    // A meal's portions cannot repeat: no plan, and the button only closes.
    expect(
      find.descendant(of: _saveButton, matching: find.text('Speichern')),
      findsOneWidget,
    );
    expect(find.byKey(EatPageScaffold.planButtonKey), findsNothing);
    expect(find.byKey(eatDockBinKey), findsOneWidget);
  });

  testWidgets('shows a quick entry with its typed values only', (tester) async {
    await _open(tester, [_quickEntry()], locale: const Locale('de'));

    expect(find.text('Kuchen'), findsOneWidget);
    expect(find.text('Gegessen'), findsOneWidget);
    expect(find.textContaining('Je 100'), findsNothing);
    expect(find.text('100 g'), findsNothing);
    expect(find.byKey(eatDockNumberKey), findsNothing);
    expect(mainEnabled(tester), isTrue);
  });

  testWidgets('shows a message for a missing entry', (tester) async {
    await _open(tester, const <CalorieEntry>[]);

    expect(find.text('Entry not found.'), findsOneWidget);
  });

  testWidgets('fits a small screen', (tester) async {
    tester.view.physicalSize = const Size(320, 520);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _open(tester, [_skyr()]);

    expect(tester.takeException(), isNull);
  });

  group('AM2: portions and stock on a diary entry (German)', () {
    EatMemory ownPortions() => EatMemory()
      ..seedOwn('Skyr', brand: 'Milbona, Lidl', label: 'Schüssel', weight: 100);

    List<Override> stockWith(
      EatMemory memory,
      List<(String, int)> restored,
      List<(String, int)> takenBack,
    ) => [
      ...memory.provide,
      inventoryItemRepositoryProvider.overrideWithValue(
        const _Items(['inventory-1'], brand: 'Milbona, Lidl'),
      ),
      inventoryCalorieEntryCommitStoreProvider.overrideWith(
        (ref) => _ItemStore(
          ref.watch(calorieLogRepositoryProvider),
          restored: restored,
          takenBack: takenBack,
        ),
      ),
    ];

    CalorieEntry fromStock() => _skyr(
      sourceInventoryItemId: 'inventory-1',
      sourceInventoryAmountToRestore: 200,
    );

    testWidgets('AM2: I pick my portion "Schüssel 100 g", type 2 and save: the '
        'entry holds 200 g counted as 2x Schüssel', (tester) async {
      final repository = await _open(
        tester,
        [_skyr()],
        locale: const Locale('de'),
        overrides: [...ownPortions().provide],
      );
      await openPortionList(tester);
      await pickPortion(tester, 'Schüssel (100 g)');
      await dockEnterNumber(tester, '2');
      expect(mainText(tester), contains('Speichern'));
      await tester.tap(mainButton);
      await tester.pumpAndSettle();

      final saved = repository.entries.single;
      expect(saved.consumedAmount, 200);
      expect(saved.portionLabel, 'Schüssel');
      expect(saved.portionAmount, 100);
    });

    testWidgets('AM2: "+ Neue Portion" on an entry: "Löffel" 15 g is saved '
        'for the food and the dock shows it; the entry stays as it was', (
      tester,
    ) async {
      final memory = EatMemory();
      final repository = await _open(
        tester,
        [_skyr()],
        locale: const Locale('de'),
        overrides: [...memory.provide],
      );
      await openPortionList(tester);
      await pickPortion(tester, '+ Neue Portion');
      await tester.enterText(find.byKey(eatDockNewPortionAmountKey), '15');
      await tester.enterText(find.byKey(eatDockNewPortionNameKey), 'Löffel');
      await dockSettle(tester);
      await tester.tap(find.byKey(eatDockNewPortionSaveKey));
      await dockSettle(tester);

      expect(
        memory
            .ownOf('Skyr', brand: 'Milbona, Lidl')
            .map((p) => (p.label, p.amount)),
        [('Löffel', 15.0)],
      );
      expect(portionFieldText(tester), 'Löffel (15 g)');
      expect(repository.entries.single.consumedAmount, 200);
      expect(repository.entries.single.portionLabel, isNull);
    });

    testWidgets('AM2: more than the entry and the Vorrat hold together locks '
        'the main button (200 g entry + 500 g Vorrat)', (tester) async {
      await _open(
        tester,
        [fromStock()],
        locale: const Locale('de'),
        overrides: stockWith(EatMemory(), [], []),
      );
      await dockEnterAmount(tester, '700');
      expect(mainEnabled(tester), isTrue, reason: '700 g are there in all');
      await dockEnterAmount(tester, '701');
      expect(mainEnabled(tester), isFalse, reason: '701 g are more');
    });

    testWidgets('AM2: a change of the portion only (2x Schüssel 100 g = the '
        'same 200 g) saves without moving stock', (tester) async {
      final restored = <(String, int)>[];
      final takenBack = <(String, int)>[];
      final repository = await _open(
        tester,
        [fromStock()],
        locale: const Locale('de'),
        overrides: stockWith(ownPortions(), restored, takenBack),
      );
      await openPortionList(tester);
      await pickPortion(tester, 'Schüssel (100 g)');
      await dockEnterNumber(tester, '2');
      await tester.tap(mainButton);
      await tester.pumpAndSettle();

      final saved = repository.entries.single;
      expect(saved.consumedAmount, 200);
      expect(saved.portionLabel, 'Schüssel');
      expect(takenBack, isEmpty);
      expect(restored, isEmpty);
    });
  });
}
