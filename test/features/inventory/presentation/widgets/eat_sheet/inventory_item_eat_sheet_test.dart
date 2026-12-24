import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/'
    'global_food_serving_suggestion_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/'
    'global_food_serving_suggestion.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_item_eat_sheet_result.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_inedible_line.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_page_scaffold.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_sheet.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_when_menu.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'inventory_item_eat_sheet_body.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../acceptance/eat_dock_handles.dart';
import '../../../acceptance/eat_head_handles.dart';

final _now = DateTime(2026, 5, 13, 12, 30);

InventoryItem _amountItem() {
  return InventoryItem.create(
    id: 'item-1',
    name: 'Milk',
    brand: 'Acme',
    entryDate: DateTime.parse('2026-04-07T10:00:00Z'),
    storeName: 'Store',
    quantity: 1,
    initialAmount: 1000,
    currentAmount: 1000,
    amountUnit: InventoryAmountUnit.gram,
    nutrition: const GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 64,
      per100Protein: 3.3,
      per100Carbs: 4.8,
      per100Fat: 3.5,
    ),
  );
}

class _FakeGlobalFoodServingSuggestionRepository
    implements GlobalFoodServingSuggestionRepository {
  GlobalFoodServingSuggestionSet nextResult =
      const GlobalFoodServingSuggestionSet.empty();
  Exception? recordFailure;
  final List<
    ({
      String foodFingerprint,
      String? globalFoodItemId,
      double amount,
      ConsumedUnit unit,
      DateTime selectedAt,
      String? label,
    })
  >
  calls =
      <
        ({
          String foodFingerprint,
          String? globalFoodItemId,
          double amount,
          ConsumedUnit unit,
          DateTime selectedAt,
          String? label,
        })
      >[];

  /// Only the portions the user named.
  @override
  Future<List<ServingSizeSuggestion>> readOwnPortions({
    required String foodFingerprint,
  }) async => const <ServingSizeSuggestion>[];

  @override
  Future<GlobalFoodServingSuggestionSet> readSuggestions({
    required String foodFingerprint,
    String? globalFoodItemId,
    int limit = 5,
  }) async {
    return nextResult;
  }

  @override
  Future<void> recordSelection({
    required String foodFingerprint,
    required double amount,
    required double totalAmount,
    required ConsumedUnit unit,
    required DateTime selectedAt,
    String? globalFoodItemId,
    String? label,
    bool share = true,
  }) async {
    final failure = recordFailure;
    if (failure != null) {
      throw failure;
    }
    calls.add((
      foodFingerprint: foodFingerprint,
      globalFoodItemId: globalFoodItemId,
      amount: amount,
      unit: unit,
      selectedAt: selectedAt,
      label: label,
    ));
  }

  @override
  Future<void> saveOwnPortion({
    required String foodFingerprint,
    required double amount,
    required ConsumedUnit unit,
    required String label,
    required DateTime savedAt,
    String? globalFoodItemId,
  }) async {}

  @override
  Future<void> deleteOwnPortion({
    required String foodFingerprint,
    required String label,
  }) async {}
}

InventoryItem _pieceItem() {
  return InventoryItem.create(
    id: 'item-2',
    name: 'Banana',
    brand: 'Acme',
    entryDate: DateTime.parse('2026-04-07T10:00:00Z'),
    storeName: 'Store',
    quantity: 3,
    initialQuantity: 3,
    nutrition: const GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 89,
      per100Protein: 1.1,
      per100Carbs: 23,
      per100Fat: 0.3,
    ),
  );
}

InventoryItem _pieceItemWithServingSuggestion({bool withServing = true}) {
  return InventoryItem.create(
    id: 'item-2-serving',
    name: 'Wrap',
    brand: 'Acme',
    entryDate: DateTime.parse('2026-04-07T10:00:00Z'),
    storeName: 'Store',
    quantity: 2,
    initialQuantity: 2,
    servingSize: withServing ? '75 g' : null,
    servingQuantity: withServing ? 75 : null,
    servingQuantityUnit: withServing ? 'g' : null,
    nutrition: const GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 250,
      per100Protein: 8,
      per100Carbs: 30,
      per100Fat: 10,
    ),
  );
}

class _OpenEatSheetButton extends StatelessWidget {
  const new({
    required this.item,
    required this.onResult,
    this.initialLoggedAt,
    this.initialMealType,
  });

  final InventoryItem item;
  final ValueChanged<InventoryItemEatRequest?> onResult;
  final DateTime? initialLoggedAt;
  final MealType? initialMealType;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () async {
        final result = await showInventoryItemEatSheet(
          context: context,
          item: item,
          initialLoggedAt: initialLoggedAt,
          initialMealType: initialMealType,
        );
        onResult(result);
      },
      child: const Text('open'),
    );
  }
}

Widget _buildTestApp({
  required InventoryItem item,
  required ValueChanged<InventoryItemEatRequest?> onResult,
  GlobalFoodServingSuggestionRepository? servingSuggestionRepository,
  DateTime? initialLoggedAt,
  MealType? initialMealType,
  Locale locale = const Locale('en'),
  DateTime? now,
}) {
  final overrides = [
    clockProvider.overrideWithValue(() => now ?? _now),
    if (servingSuggestionRepository != null)
      globalFoodServingSuggestionRepositoryProvider.overrideWithValue(
        servingSuggestionRepository,
      ),
  ];
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: _OpenEatSheetButton(
            item: item,
            onResult: onResult,
            initialLoggedAt: initialLoggedAt,
            initialMealType: initialMealType,
          ),
        ),
      ),
    ),
  );
}

const Key _confirmKey = eatDockMainButtonKey;

Future<void> _tapConfirmButton(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(_confirmKey));
  await tester.tap(find.byKey(_confirmKey));
  await tester.pumpAndSettle();
}

Future<void> _enterAmount(WidgetTester tester, String text) =>
    dockEnterAmount(tester, text);

String? _amountText(WidgetTester tester) => numberText(tester);

Future<void> _tapKey(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

Future<void> _openWhenMenu(WidgetTester tester) async {
  await tester.tap(find.byKey(EatWhenMenu.buttonKey));
  await tester.pumpAndSettle();
}

DateTime _targetLoggedAtDate() {
  final today = DateUtils.dateOnly(_now);
  if (today.day > 1) {
    return addLocalDays(today, -1);
  }
  return addLocalDays(today, -2);
}

Future<void> _pickLoggedAtDate(WidgetTester tester, DateTime targetDate) async {
  await _openWhenMenu(tester);
  await tester.tap(find.byKey(EatWhenMenu.pickDayKey));
  await tester.pumpAndSettle();

  final today = DateUtils.dateOnly(_now);
  if (targetDate.year != today.year || targetDate.month != today.month) {
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
  }

  await tester.tap(find.text('${targetDate.day}').last);
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK').last);
  await tester.pumpAndSettle();
}

String _mealTypeLabel(MealType mealType) {
  return switch (mealType) {
    MealType.breakfast => 'Breakfast',
    MealType.lunch => 'Lunch',
    MealType.dinner => 'Dinner',
    MealType.snack => 'Snack',
  };
}

Future<void> _pumpSheet(
  WidgetTester tester,
  InventoryItem item, {
  ValueChanged<InventoryItemEatRequest?>? onResult,
  GlobalFoodServingSuggestionRepository? servingSuggestionRepository,
  DateTime? initialLoggedAt,
  MealType? initialMealType,
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(
    _buildTestApp(
      item: item,
      onResult: onResult ?? (_) {},
      servingSuggestionRepository: servingSuggestionRepository,
      initialLoggedAt: initialLoggedAt,
      initialMealType: initialMealType,
      locale: locale,
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('header shows brand, name, stock and a fallback image', (
    tester,
  ) async {
    await _pumpSheet(
      tester,
      _amountItem().copyWith(imageUrl: 'not-a-valid-url'),
    );

    expect(find.text('Milk'), findsOneWidget);
    expect(find.textContaining('Acme'), findsOneWidget);
    // K130: a no-break space stands between number and unit.
    expect(find.textContaining('1000\u00a0g in stock'), findsOneWidget);
    expect(find.byKey(eatHeadPictureKey), findsOneWidget);
  });

  testWidgets('shows the stock in German', (tester) async {
    await _pumpSheet(tester, _amountItem(), locale: const Locale('de'));

    expect(find.textContaining('1000\u00a0g im Vorrat'), findsOneWidget);
    expect(find.text('Nährwerte'), findsOneWidget);
  });

  testWidgets('confirm shows the calories and pops with the request', (
    tester,
  ) async {
    InventoryItemEatRequest? result;
    await _pumpSheet(
      tester,
      _amountItem(),
      onResult: (value) => result = value,
    );
    final targetMealType = MealType.sectionOrder.firstWhere(
      (mealType) => mealType != MealType.defaultForDateTime(_now),
    );

    await _enterAmount(tester, '120');
    expect(stripText(tester, eatHeadStrip), '77 kcal');
    expect(mainText(tester), isNot(contains('kcal')), reason: 'K139');
    await _openWhenMenu(tester);
    await tester.tap(
      find.widgetWithText(
        CheckedPopupMenuItem<Object>,
        _mealTypeLabel(targetMealType),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Today · ${_mealTypeLabel(targetMealType)}'),
      findsOneWidget,
    );
    await _tapConfirmButton(tester);

    expect(result?.inventoryAmount, 120);
    expect(result?.mealType, targetMealType);
    // The dock always names what is eaten, in the unit of the food.
    expect(result?.calorieAmount, 120);
    expect(result?.calorieUnit, ConsumedUnit.grams);
    expect(DateUtils.dateOnly(result!.loggedAt), DateUtils.dateOnly(_now));
    expect(find.byKey(eatDockNumberKey), findsNothing);
  });

  testWidgets('uses the preselected time and meal', (tester) async {
    InventoryItemEatRequest? result;
    final initialLoggedAt = DateTime(2026, 4, 27, 13, 45);
    await _pumpSheet(
      tester,
      _amountItem(),
      initialLoggedAt: initialLoggedAt,
      initialMealType: MealType.lunch,
      onResult: (value) => result = value,
    );

    await _tapConfirmButton(tester);

    expect(result?.mealType, MealType.lunch);
    expect(result?.loggedAt, initialLoggedAt);
  });

  testWidgets('another day from the when menu is logged', (tester) async {
    InventoryItemEatRequest? result;
    final targetDate = _targetLoggedAtDate();
    await _pumpSheet(
      tester,
      _amountItem(),
      onResult: (value) => result = value,
    );

    await _pickLoggedAtDate(tester, targetDate);
    expect(find.textContaining('Today'), findsNothing);
    await _tapConfirmButton(tester);

    expect(
      DateUtils.dateOnly(result!.loggedAt),
      DateUtils.dateOnly(targetDate),
    );
  });

  testWidgets('the plan button plans the food at once on the day on top', (
    tester,
  ) async {
    InventoryItemEatRequest? result;
    await _pumpSheet(
      tester,
      _amountItem(),
      onResult: (value) => result = value,
    );

    await tester.tap(find.byKey(EatPageScaffold.planButtonKey));
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsNothing);
    expect(result?.isPlan, isTrue);
    expect(result?.planDays, isEmpty);
    expect(DateUtils.dateOnly(result!.loggedAt), DateUtils.dateOnly(_now));
  });

  testWidgets('a later day from the when menu turns the confirm into a plan', (
    tester,
  ) async {
    InventoryItemEatRequest? result;
    await _pumpSheet(
      tester,
      _amountItem(),
      onResult: (value) => result = value,
    );
    final today = DateUtils.dateOnly(_now);
    final tomorrow = DateTime(today.year, today.month, today.day + 1);

    await _openWhenMenu(tester);
    await tester.tap(find.byKey(EatWhenMenu.pickDayKey));
    await tester.pumpAndSettle();
    if (tomorrow.month != today.month) {
      await tester.tap(find.byTooltip('Next month'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('${tomorrow.day}').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK').last);
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: find.byKey(_confirmKey), matching: find.text('Plan')),
      findsOneWidget,
    );
    await _tapConfirmButton(tester);
    expect(DateUtils.dateOnly(result!.loggedAt), tomorrow);
    // A later day is a plan anyway; the flag marks only an explicit plan.
    expect(result?.isPlan, isFalse);
  });

  testWidgets('shows the per-100 column before the piece weight is known', (
    tester,
  ) async {
    await _pumpSheet(tester, _pieceItem(), onResult: (_) {});

    expect(
      find.byKey(const Key('inventory_item_nutrition_table')),
      findsOneWidget,
    );
    expect(find.textContaining('100'), findsWidgets);
  });

  testWidgets(
    'a learned piece weight is listed as a portion of a piece without one',
    (tester) async {
      final repository = _FakeGlobalFoodServingSuggestionRepository()
        ..nextResult = GlobalFoodServingSuggestionSet(
          globalSuggestions: [
            GlobalFoodServingSuggestion(
              id: 'wrap_35',
              itemKey: 'global_off-wrap',
              amount: 35,
              unit: ConsumedUnit.grams,
              selectionCount: 3,
              uniqueUserCount: 2,
              createdAt: DateTime.parse('2026-04-10T10:00:00.000Z'),
              updatedAt: DateTime.parse('2026-04-10T10:00:00.000Z'),
            ),
          ],
        );
      await _pumpSheet(
        tester,
        _pieceItemWithServingSuggestion(withServing: false)
            .copyWith(globalFoodItemId: 'off-wrap'),
        servingSuggestionRepository: repository,
        locale: const Locale('de'),
      );

      expect(await listOf(tester), contains('Stück (35 g)'));
    },
  );

  testWidgets(
    'a piece weight of the food itself wins over what others learned',
    (tester) async {
      final repository = _FakeGlobalFoodServingSuggestionRepository()
        ..nextResult = GlobalFoodServingSuggestionSet(
          globalSuggestions: [
            GlobalFoodServingSuggestion(
              id: 'wrap_35',
              itemKey: 'global_off-wrap',
              amount: 35,
              unit: ConsumedUnit.grams,
              selectionCount: 3,
              uniqueUserCount: 2,
              createdAt: DateTime.parse('2026-04-10T10:00:00.000Z'),
              updatedAt: DateTime.parse('2026-04-10T10:00:00.000Z'),
            ),
          ],
        );
      await _pumpSheet(
        tester,
        _pieceItemWithServingSuggestion().copyWith(
          globalFoodItemId: 'off-wrap',
        ),
        servingSuggestionRepository: repository,
        locale: const Locale('de'),
      );

      final rows = await listOf(tester);
      expect(rows, contains('Stück (75 g)'));
      expect(rows, isNot(contains('Stück (35 g)')));
    },
  );

  testWidgets('the last eaten total is never the weight of one piece', (
    tester,
  ) async {
    final repository = _FakeGlobalFoodServingSuggestionRepository()
      ..nextResult = const GlobalFoodServingSuggestionSet(
        personalSuggestion: ServingSizeSuggestion(
          amount: 200,
          unit: ConsumedUnit.grams,
        ),
      );
    await _pumpSheet(
      tester,
      _pieceItemWithServingSuggestion().copyWith(globalFoodItemId: 'off-wrap'),
      servingSuggestionRepository: repository,
      locale: const Locale('de'),
    );

    final rows = await listOf(tester);
    expect(rows, contains('Stück (75 g)'), reason: 'the product serving stays');
    expect(rows.where((row) => row.contains('200')), isEmpty);
  });

  testWidgets('a learned amount is prefilled', (tester) async {
    final repository = _FakeGlobalFoodServingSuggestionRepository()
      ..nextResult = const GlobalFoodServingSuggestionSet(
        personalSuggestion: ServingSizeSuggestion(
          amount: 135,
          unit: ConsumedUnit.grams,
        ),
      );
    await _pumpSheet(
      tester,
      _amountItem().copyWith(globalFoodItemId: 'off-milk'),
      servingSuggestionRepository: repository,
    );

    expect(_amountText(tester), '135');
  });

  testWidgets('the inedible part keeps the stock and lowers the calories', (
    tester,
  ) async {
    InventoryItemEatRequest? result;
    await _pumpSheet(
      tester,
      _amountItem(),
      onResult: (value) => result = value,
    );

    await _enterAmount(tester, '120');
    await _tapKey(tester, EatInedibleLine.toggleKey);
    await tester.enterText(find.byKey(EatInedibleLine.fieldKey), '20');
    await _tapConfirmButton(tester);

    expect(result?.inventoryAmount, 120);
    expect(result?.calorieAmount, 100);
    expect(result?.calorieUnit, ConsumedUnit.grams);
  });

  testWidgets('an inedible part as large as the amount shows an error', (
    tester,
  ) async {
    InventoryItemEatRequest? result;
    await _pumpSheet(
      tester,
      _amountItem(),
      onResult: (value) => result = value,
    );

    await _enterAmount(tester, '120');
    await _tapKey(tester, EatInedibleLine.toggleKey);
    await tester.enterText(find.byKey(EatInedibleLine.fieldKey), '120');
    await _tapConfirmButton(tester);

    expect(result, isNull);
    expect(
      find.text('The deducted amount must be smaller than the eaten amount.'),
      findsOneWidget,
    );
  });

  testWidgets('says "Plan" on a later day and hides the plan button', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp(
        item: _amountItem(),
        onResult: (_) {},
        now: DateTime(2026, 9, 26, 12),
        initialLoggedAt: DateTime(2026, 9, 28, 8),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: find.byKey(_confirmKey), matching: find.text('Plan')),
      findsOneWidget,
    );
    expect(find.byKey(EatPageScaffold.planButtonKey), findsNothing);
  });

  testWidgets('plans only: plans on today, logs on a day before', (
    tester,
  ) async {
    final results = <InventoryItemEatSheetResult>[];
    Future<void> pump(DateTime loggedAt) async {
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            clockProvider.overrideWithValue(() => DateTime(2026, 9, 26, 12)),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: InventoryItemEatSheetBody(
              item: _amountItem(),
              confirmIntent: InventoryItemEatSheetIntent.logOnly,
              initialLoggedAt: loggedAt,
              plansOnly: true,
              onSubmitted: results.add,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await pump(DateTime(2026, 9, 26, 12));
    expect(
      find.descendant(of: find.byKey(_confirmKey), matching: find.text('Plan')),
      findsOneWidget,
    );
    await _tapConfirmButton(tester);
    expect(results.last.request.isPlan, isTrue);

    await pump(DateTime(2026, 9, 25, 12));
    expect(
      find.descendant(
        of: find.byKey(_confirmKey),
        matching: find.text('To diary'),
      ),
      findsOneWidget,
    );
    await _tapConfirmButton(tester);
    expect(results.last.request.isPlan, isFalse);
  });

  testWidgets('the trash button shows only with onRemove and runs it', (
    tester,
  ) async {
    var removed = 0;
    Future<void> pump({VoidCallback? onRemove}) async {
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [clockProvider.overrideWithValue(() => _now)],
          child: MaterialApp(
            locale: const Locale('de'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: InventoryItemEatSheetBody(
              item: _amountItem(),
              confirmIntent: InventoryItemEatSheetIntent.logOnly,
              onRemove: onRemove,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await pump();
    expect(find.byKey(eatDockBinKey), findsNothing);

    await pump(onRemove: () => removed += 1);
    expect(find.byTooltip('Aussortieren'), findsOneWidget);
    await tester.tap(find.byKey(eatDockBinKey));
    expect(removed, 1);
  });
}
