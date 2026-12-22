import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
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
    'eat_amount_ruler.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_count_wheel.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_inedible_line.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_page_scaffold.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_remember_portion.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_ruler.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_sheet.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_when_menu.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'inventory_item_eat_sheet_body.dart';
import 'package:yamt/l10n/app_localizations.dart';
import '../../../../../helpers/look_text_checks.dart';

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
}

InventoryItem _amountItemWithServing() {
  return InventoryItem.create(
    id: 'item-1-serving',
    name: 'Quark',
    brand: 'Acme',
    entryDate: DateTime.parse('2026-04-07T10:00:00Z'),
    storeName: 'Store',
    quantity: 1,
    initialAmount: 500,
    currentAmount: 500,
    amountUnit: InventoryAmountUnit.gram,
    weight: '500 g',
    servingSize: '125 g',
    servingQuantity: 125,
    servingQuantityUnit: 'g',
    nutrition: const GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 64,
      per100Protein: 3.3,
      per100Carbs: 4.8,
      per100Fat: 3.5,
    ),
  );
}

InventoryItem _slicedCheeseItem() {
  return InventoryItem.create(
    id: 'item-sliced-cheese',
    name: 'Sliced cheese',
    brand: 'Acme',
    entryDate: DateTime.parse('2026-04-07T10:00:00Z'),
    storeName: 'Store',
    quantity: 1,
    initialAmount: 200,
    currentAmount: 200,
    amountUnit: InventoryAmountUnit.gram,
    weight: '200 g',
    servingSize: '1 slice (25 g)',
    servingQuantity: 25,
    servingQuantityUnit: 'g',
    nutrition: const GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 350,
      per100Protein: 25,
      per100Carbs: 1,
      per100Fat: 27,
    ),
  );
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

InventoryItem _pieceItemWithServingSuggestion() {
  return InventoryItem.create(
    id: 'item-2-serving',
    name: 'Wrap',
    brand: 'Acme',
    entryDate: DateTime.parse('2026-04-07T10:00:00Z'),
    storeName: 'Store',
    quantity: 2,
    initialQuantity: 2,
    servingSize: '75 g',
    servingQuantity: 75,
    servingQuantityUnit: 'g',
    nutrition: const GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 250,
      per100Protein: 8,
      per100Carbs: 30,
      per100Fat: 10,
    ),
  );
}

InventoryItem _fractionalPieceAmountItem({int currentAmount = 1500}) {
  return InventoryItem.create(
    id: 'item-3',
    name: 'Apple',
    brand: 'Acme',
    entryDate: DateTime.parse('2026-04-07T10:00:00Z'),
    storeName: 'Store',
    quantity: 2,
    initialQuantity: 2,
    initialAmount: 2000,
    currentAmount: currentAmount,
    amountScale: inventoryPieceAmountScale,
    amountUnit: InventoryAmountUnit.piece,
    nutrition: const GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: 52,
      per100Protein: 0.3,
      per100Carbs: 14,
      per100Fat: 0.2,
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

const _confirmKey = Key('inventory_item_amount_dialog_confirm_button');

Future<void> _tapConfirmButton(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(_confirmKey));
  await tester.tap(find.byKey(_confirmKey));
  await tester.pumpAndSettle();
}

Future<void> _enterAmount(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(EatAmountRuler.fieldKey), text);
  await tester.pump();
}

String? _amountText(WidgetTester tester) {
  return tester
      .widget<TextField>(find.byKey(EatAmountRuler.fieldKey))
      .controller
      ?.text;
}

/// Turns the count wheel by [steps] places, up for a positive number.
Future<void> _turnWheel(WidgetTester tester, int steps) async {
  final wheel = find.byKey(EatCountWheel.wheelKey);
  await tester.ensureVisible(wheel);
  await tester.drag(wheel, Offset(0, -steps * AppFoodLabel.countWheelItem));
  await tester.pumpAndSettle();
}

/// Types [count] into the field that a tap on the count wheel opens.
Future<void> _typeCount(WidgetTester tester, String count) async {
  final wheel = find.byKey(EatCountWheel.wheelKey);
  await tester.ensureVisible(wheel);
  await tester.tap(wheel);
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(EatCountWheel.fieldKey), count);
  await tester.tap(find.byKey(EatCountWheel.doneKey));
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String text) async {
  final finder = find.text(text).last;
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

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

    expect(find.text('Acme'), findsOneWidget);
    expect(find.text('Milk'), findsOneWidget);
    expect(find.text('1000 g in stock'), findsOneWidget);
    expect(
      find.byKey(const Key('inventory_item_eat_sheet_hero_fallback')),
      findsOneWidget,
    );
  });

  testWidgets('shows the stock in German', (tester) async {
    await _pumpSheet(tester, _amountItem(), locale: const Locale('de'));

    expect(find.text('1000 g im Vorrat'), findsOneWidget);
    expect(find.text('Nährwerte'), findsOneWidget);
  });

  testWidgets('amount field starts unfocused and done unfocuses it', (
    tester,
  ) async {
    await _pumpSheet(tester, _amountItem());

    final field = find.byKey(EatAmountRuler.fieldKey);
    expect(_amountText(tester), '1');
    expect(tester.widget<TextField>(field).focusNode?.hasFocus, isFalse);

    await tester.tap(field);
    await tester.pump();
    expect(tester.widget<TextField>(field).focusNode?.hasFocus, isTrue);

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(tester.widget<TextField>(field).focusNode?.hasFocus, isFalse);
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
    expect(find.text('77 kcal'), findsOneWidget);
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
    expect(result?.calorieAmount, isNull);
    expect(DateUtils.dateOnly(result!.loggedAt), DateUtils.dateOnly(_now));
    expect(find.byKey(EatAmountRuler.fieldKey), findsNothing);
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

  testWidgets('an amount above the stock shows an error and stays open', (
    tester,
  ) async {
    InventoryItemEatRequest? result;
    await _pumpSheet(
      tester,
      _amountItem(),
      onResult: (value) => result = value,
    );

    await _enterAmount(tester, '1001');
    await _tapConfirmButton(tester);

    expect(result, isNull);
    expect(find.text('Please enter valid numbers.'), findsOneWidget);
    expect(find.byKey(_confirmKey), findsOneWidget);
  });

  testWidgets('the all mark and the product serving set the amount', (
    tester,
  ) async {
    await _pumpSheet(tester, _amountItemWithServing());

    await _tapText(tester, 'Serving 125 g');
    expect(_amountText(tester), '125');

    await _tapText(tester, '½ 250 g');
    expect(_amountText(tester), '250');

    await _tapText(tester, 'All 500 g');
    expect(_amountText(tester), '500');
  });

  testWidgets('dragging the ruler snaps to its step', (tester) async {
    await _pumpSheet(tester, _amountItem());

    final slider = find.byKey(EatRuler.sliderKey);
    await tester.ensureVisible(slider);
    await tester.tapAt(tester.getCenter(slider));
    await tester.pump();

    final amount = int.parse(_amountText(tester)!);
    expect(amount % 25, 0);
    expect(amount, inInclusiveRange(400, 600));
  });

  testWidgets('the wheel counts the product slice in halves or typed', (
    tester,
  ) async {
    InventoryItemEatRequest? result;
    await _pumpSheet(
      tester,
      _slicedCheeseItem(),
      onResult: (value) => result = value,
    );

    expect(find.text('slice'), findsOneWidget);
    expect(find.text('= 25 g'), findsOneWidget);

    final wheel = find.byKey(EatCountWheel.wheelKey);
    await tester.ensureVisible(wheel);
    await tester.drag(wheel, const Offset(0, -AppFoodLabel.countWheelItem));
    await tester.pumpAndSettle();
    expect(find.text('= 37.5 g'), findsOneWidget);

    await tester.tap(wheel);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(EatCountWheel.fieldKey), '3');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('= 75 g'), findsOneWidget);

    await _tapConfirmButton(tester);
    expect(result?.portionBaseAmount, 25);
    expect(result?.portionCount, 3);
    expect(result?.portionLabel, 'slice');
  });

  testWidgets('a cleared portion weight stays empty and is rejected', (
    tester,
  ) async {
    InventoryItemEatRequest? result;
    await _pumpSheet(
      tester,
      _slicedCheeseItem(),
      onResult: (value) => result = value,
    );

    await _enterAmount(tester, '');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await _tapConfirmButton(tester);

    expect(result, isNull);
    expect(_amountText(tester), '');
    expect(find.text('slice'), findsOneWidget);
  });

  testWidgets('the field and the wheel show what is logged', (tester) async {
    InventoryItemEatRequest? result;
    await _pumpSheet(
      tester,
      _slicedCheeseItem(),
      onResult: (value) => result = value,
    );

    // A weight is counted to one decimal, and the field says so.
    await _enterAmount(tester, '33,33');
    expect(_amountText(tester), '33.3');

    // A typed count over the stock becomes all of it.
    final wheel = find.byKey(EatCountWheel.wheelKey);
    await tester.ensureVisible(wheel);
    await tester.tap(wheel);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(EatCountWheel.fieldKey), '20');
    await tester.tap(find.byKey(EatCountWheel.doneKey));
    await tester.pumpAndSettle();

    await _tapConfirmButton(tester);
    expect(result?.inventoryAmount, 200);
  });

  testWidgets('a mark picked after clearing the field shows in it', (
    tester,
  ) async {
    InventoryItemEatRequest? result;
    await _pumpSheet(
      tester,
      _amountItemWithServing(),
      onResult: (value) => result = value,
    );

    await _enterAmount(tester, '');
    await _tapText(tester, 'Serving 125 g');
    expect(_amountText(tester), '125');

    await _enterAmount(tester, '0');
    expect(_amountText(tester), '0');
    await _tapText(tester, '½ 250 g');
    expect(_amountText(tester), '250');

    await _tapConfirmButton(tester);
    expect(result?.inventoryAmount, 250);
  });

  testWidgets('a remembered portion becomes a mark and names the entry', (
    tester,
  ) async {
    InventoryItemEatRequest? result;
    final repository = _FakeGlobalFoodServingSuggestionRepository();
    await _pumpSheet(
      tester,
      _slicedCheeseItem().copyWith(globalFoodItemId: 'off-sliced-cheese'),
      servingSuggestionRepository: repository,
      onResult: (value) => result = value,
    );

    await _enterAmount(tester, '30');
    await _tapKey(tester, EatRememberPortion.linkKey);
    expect(find.text('Name for 30 g'), findsOneWidget);
    await tester.enterText(
      find.byKey(EatRememberPortion.nameFieldKey),
      'Scheibe',
    );
    await _tapKey(tester, EatRememberPortion.saveKey);

    await _tapText(tester, 'Scheibe 30 g');
    expect(find.text('Scheibe'), findsOneWidget);
    expect(find.text('= 30 g'), findsOneWidget);
    await _tapConfirmButton(tester);

    expect(repository.calls, isEmpty);
    expect(result?.inventoryAmount, 30);
    expect(result?.calorieAmount, isNull);
    expect(result?.portionBaseAmount, 30);
    expect(result?.portionBaseUnit, ConsumedUnit.grams);
    expect(result?.portionCount, 1);
    expect(result?.portionLabel, 'Scheibe');
  });

  testWidgets('a remembered portion is not saved when the page is closed', (
    tester,
  ) async {
    final repository = _FakeGlobalFoodServingSuggestionRepository();
    await _pumpSheet(
      tester,
      _slicedCheeseItem().copyWith(globalFoodItemId: 'off-sliced-cheese'),
      servingSuggestionRepository: repository,
    );

    await _enterAmount(tester, '30');
    await _tapKey(tester, EatRememberPortion.linkKey);
    await tester.enterText(
      find.byKey(EatRememberPortion.nameFieldKey),
      'Scheibe',
    );
    await _tapKey(tester, EatRememberPortion.saveKey);
    await tester.tap(
      find.byKey(const Key('inventory_item_amount_dialog_cancel_button')),
    );
    await tester.pumpAndSettle();

    expect(repository.calls, isEmpty);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('pieces without a weight ask for the weight of one piece', (
    tester,
  ) async {
    InventoryItemEatRequest? result;
    await _pumpSheet(tester, _pieceItem(), onResult: (value) => result = value);

    // "1 × [ ] g", with "Piece" under the empty weight.
    expect(find.text('Piece'), findsOneWidget);
    expect(_amountText(tester), '');
    expect(find.byKey(EatRememberPortion.linkKey), findsNothing);
    await _tapConfirmButton(tester);

    expect(result, isNull);
    expect(
      find.text('Please enter a number greater than zero.'),
      findsOneWidget,
    );

    await _enterAmount(tester, '80');
    expect(find.text('Please enter a number greater than zero.'), findsNothing);
    expect(find.text('Please enter valid numbers.'), findsNothing);
    await _turnWheel(tester, 1);
    expect(find.text('= 160 g'), findsOneWidget);
    await _tapConfirmButton(tester);

    expect(result?.inventoryAmount, 2);
    expect(result?.calorieAmount, 160);
    expect(result?.calorieUnit, ConsumedUnit.grams);
    expect(result?.portionBaseAmount, 80);
    expect(result?.portionCount, 2);
  });

  testWidgets('piece sizes are chips and a new size is remembered', (
    tester,
  ) async {
    InventoryItemEatRequest? result;
    final repository = _FakeGlobalFoodServingSuggestionRepository()
      ..nextResult = GlobalFoodServingSuggestionSet(
        globalSuggestions: [
          for (final (amount, label) in [(53.0, 'S'), (58.0, 'M')])
            GlobalFoodServingSuggestion(
              id: 'egg_$label',
              itemKey: 'fingerprint_egg',
              amount: amount,
              unit: ConsumedUnit.grams,
              label: label,
              selectionCount: 1,
              uniqueUserCount: 1,
              createdAt: DateTime.parse('2026-04-10T10:00:00.000Z'),
              updatedAt: DateTime.parse('2026-04-10T10:00:00.000Z'),
            ),
        ],
      );
    await _pumpSheet(
      tester,
      _pieceItem(),
      servingSuggestionRepository: repository,
      onResult: (value) => result = value,
    );

    await _tapText(tester, 'M 58 g');
    expect(_amountText(tester), '58');
    expect(find.text('M'), findsOneWidget);
    expect(find.byKey(EatRememberPortion.linkKey), findsNothing);

    await _enterAmount(tester, '68');
    expect(find.text('Piece'), findsOneWidget);
    await _tapKey(tester, EatRememberPortion.linkKey);
    expect(find.text('Name for 68 g'), findsOneWidget);
    await tester.enterText(find.byKey(EatRememberPortion.nameFieldKey), 'L');
    await _tapKey(tester, EatRememberPortion.saveKey);

    expect(find.text('L 68 g'), findsOneWidget);
    expect(find.byKey(EatRememberPortion.linkKey), findsNothing);

    await _turnWheel(tester, 1);
    await _tapConfirmButton(tester);

    expect(repository.calls, isEmpty);
    expect(result?.inventoryAmount, 2);
    expect(result?.calorieAmount, 136);
    expect(result?.portionBaseAmount, 68);
    expect(result?.portionLabel, 'L');
  });

  testWidgets('the piece weight unit switches to milliliters', (tester) async {
    InventoryItemEatRequest? result;
    await _pumpSheet(tester, _pieceItem(), onResult: (value) => result = value);

    await _enterAmount(tester, '200');
    final unitButton = find.byKey(EatAmountRuler.unitKey);
    await tester.ensureVisible(unitButton);
    await tester.pumpAndSettle();
    await tester.tap(unitButton);
    await tester.pump();
    await _tapConfirmButton(tester);

    expect(result?.calorieAmount, 200);
    expect(result?.calorieUnit, ConsumedUnit.milliliters);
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

  testWidgets('the wheel counts whole pieces up to the stock', (tester) async {
    InventoryItemEatRequest? result;
    await _pumpSheet(tester, _pieceItem(), onResult: (value) => result = value);

    // A banana of 100 g has 89 kcal; the wheel multiplies it.
    await _enterAmount(tester, '100');
    expect(find.text('89 kcal'), findsOneWidget);
    await _turnWheel(tester, 1);
    expect(find.text('= 200 g'), findsOneWidget);
    expect(find.text('178 kcal'), findsOneWidget);

    // The wheel ends at the three bananas in stock.
    await _turnWheel(tester, 5);
    expect(find.text('= 300 g'), findsOneWidget);
    expect(find.text('267 kcal'), findsOneWidget);

    // A typed count is whole, and more than the stock becomes all of it.
    await tester.tap(find.byKey(EatCountWheel.wheelKey));
    await tester.pumpAndSettle();
    expect(find.text('Number of pieces'), findsOneWidget);
    await tester.enterText(find.byKey(EatCountWheel.fieldKey), '1,6');
    await tester.tap(find.byKey(EatCountWheel.doneKey));
    await tester.pumpAndSettle();
    expect(find.text('= 200 g'), findsOneWidget);
    await _typeCount(tester, '10');
    expect(find.text('= 300 g'), findsOneWidget);

    await _tapConfirmButton(tester);
    expect(result?.inventoryAmount, 3);
    expect(result?.portionCount, 3);
    expect(result?.portionBaseAmount, 100);
    expect(result?.calorieAmount, 300);
  });

  testWidgets('the piece row keeps its weight field on a small phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360 * 3, 800 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await _pumpSheet(tester, _pieceItemWithServingSuggestion());

    // Wheel, "×", the weight with its g/ml button, and "= 75 g".
    expect(find.text('= 75 g'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(EatAmountRuler.fieldKey)).width,
      greaterThanOrEqualTo(AppSizes.minTapTarget),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('fractional pieces keep the scaled stock amount', (tester) async {
    InventoryItemEatRequest? result;
    await _pumpSheet(
      tester,
      _fractionalPieceAmountItem(),
      onResult: (value) => result = value,
    );

    // Half pieces stay: the wheel counts this stock in halves.
    await _turnWheel(tester, 1);
    await _enterAmount(tester, '150');
    expect(find.text('= 225 g'), findsOneWidget);
    await _tapConfirmButton(tester);

    expect(result?.inventoryAmount, 1500);
    expect(result?.calorieAmount, 225);
    expect(result?.calorieUnit, ConsumedUnit.grams);
    expect(result?.portionBaseAmount, 150);
    expect(result?.portionCount, 1.5);
  });

  testWidgets('a typed count over a stock with parts takes all of it', (
    tester,
  ) async {
    InventoryItemEatRequest? result;
    await _pumpSheet(
      tester,
      _fractionalPieceAmountItem(currentAmount: 1250),
      onResult: (value) => result = value,
    );

    // 1.25 apples are left; the wheel takes them all, not 1.3.
    await _enterAmount(tester, '100');
    await _typeCount(tester, '5');
    expect(find.text('1.25'), findsOneWidget);
    expect(find.text('= 125 g'), findsOneWidget);
    await _tapConfirmButton(tester);

    expect(result?.inventoryAmount, 1250);
    expect(result?.portionCount, 1.25);
    expect(result?.calorieAmount, 125);
  });

  testWidgets('the product serving fills in the piece weight', (tester) async {
    await _pumpSheet(tester, _pieceItemWithServingSuggestion());

    expect(_amountText(tester), '75');
    expect(find.text('= 75 g'), findsOneWidget);
  });

  testWidgets('a learned piece weight wins over the product serving', (
    tester,
  ) async {
    final repository = _FakeGlobalFoodServingSuggestionRepository()
      ..nextResult = const GlobalFoodServingSuggestionSet(
        personalSuggestion: ServingSizeSuggestion(
          amount: 35,
          unit: ConsumedUnit.grams,
        ),
      );
    await _pumpSheet(
      tester,
      _pieceItemWithServingSuggestion().copyWith(globalFoodItemId: 'off-wrap'),
      servingSuggestionRepository: repository,
    );

    expect(_amountText(tester), '35');
  });

  testWidgets('a learned amount is prefilled and marked on the ruler', (
    tester,
  ) async {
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
    expect(paragraphOf('135 g'), findsWidgets);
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
    expect(find.byKey(EatPageScaffold.deleteButtonKey), findsNothing);

    await pump(onRemove: () => removed += 1);
    expect(find.byTooltip('Aussortieren'), findsOneWidget);
    await tester.tap(find.byKey(EatPageScaffold.deleteButtonKey));
    expect(removed, 1);
  });
}
