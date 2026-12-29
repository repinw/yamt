// K163 to K168 of lib/features/inventory/CRITERIA.md (#1021): where the
// Vorrat shows the comparison bar and the shared ingredient row, and where
// there is no kcal bar.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_list_entry.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/inventory_entry_tile.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_pack_choice_sheet.dart';
import 'package:yamt/features/inventory/presentation/widgets/prepared_meals/prepared_meal_pending_ingredient_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/kcal_bar_handles.dart';
import '../../../support/prepared_meal_test_data.dart';
import 'meal_edit_harness.dart';

InventoryItem _food(
  String name,
  double? kcal, {
  double fat = 1,
  double carbs = 2,
  double protein = 3,
  InventoryAmountUnit unit = InventoryAmountUnit.gram,
}) => InventoryItem.create(
  id: name,
  name: name,
  entryDate: DateTime.utc(2026, 12),
  storeName: 'Markt',
  quantity: 1,
  initialAmount: 1000,
  currentAmount: 1000,
  amountUnit: unit,
  nutrition: GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: kcal,
    per100Fat: fat,
    per100Carbs: carbs,
    per100Protein: protein,
  ),
);

final InventoryItem _rice = _food('Basmatireis', 350);
final InventoryItem _milk = _food(
  'Milch',
  47,
  unit: InventoryAmountUnit.milliliter,
);
final InventoryItem _unknown = _food('Energydrink', null);

PreparedMeal _meal(String name, double kcal, int portions, {bool? pieces}) =>
    preparedMealTestData(id: name, name: name).copyWith(
      totalKcal: kcal,
      totalPortions: portions,
      remainingPortions: portions,
      servedInPieces: pieces ?? false,
    );

Future<void> _pump(WidgetTester tester, Widget body) async {
  tester.view
    ..physicalSize = const Size(400, 1600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: body),
      ),
    ),
  );
  await tester.pump();
}

/// Opens what [open] shows over an empty page.
Future<void> _openSheet(
  WidgetTester tester,
  Future<Object?> Function(BuildContext context) open,
) async {
  await _pump(
    tester,
    Builder(
      builder: (context) => TextButton(
        onPressed: () => unawaited(open(context)),
        child: const Text('Öffnen'),
      ),
    ),
  );
  await tester.tap(find.text('Öffnen'));
  await tester.pumpAndSettle();
}

/// Every text on the screen that names kcal per 100 g or 100 ml.
final Finder _kcalPer100 = find.textContaining(RegExp('kcal.*/.*100'));

void main() {
  setUpAll(loadRealFonts);

  testWidgets('K163: the tiles show the comparison bar and are equally high, '
      'with or without a bar', (tester) async {
    final entries = <(InventoryListEntry, List<String>)>[
      (InventoryFoodEntry(_rice), ['350 kcal', 'je 100 g']),
      (InventoryFoodEntry(_unknown), []),
      (
        InventoryMealEntry(_meal('Chili', 1552, 4)),
        ['388 kcal', 'pro Portion'],
      ),
      (
        InventoryMealEntry(_meal('Frikadellen', 1552, 12, pieces: true)),
        ['129 kcal', 'pro Stück'],
      ),
      // K170: with an open recipe row the known part is not the whole.
      (
        InventoryMealEntry(
          _meal(
            'Eintopf',
            1200,
            4,
          ).copyWith(pendingRecipeIngredients: const ['200 g Reis']),
        ),
        [],
      ),
    ];
    await _pump(
      tester,
      Wrap(
        children: [
          for (final (entry, _) in entries)
            SizedBox(
              width: 180,
              child: InventoryEntryTile(key: ValueKey(entry.id), entry: entry),
            ),
        ],
      ),
    );

    final tiles = [
      for (final (entry, _) in entries) find.byKey(ValueKey(entry.id)),
    ];
    for (final (index, (entry, bar)) in entries.indexed) {
      expect(kcalBarLines(tester, tiles[index]), bar, reason: entry.id);
    }
    expect(
      tester.getSize(tiles[1]).height,
      tester.getSize(tiles[0]).height,
      reason: 'a food without kcal',
    );
    expect(find.textContaining('kcal'), findsNWidgets(3), reason: 'bars only');
  });

  testWidgets('K164: "Vom Vorrat abziehen?" shows each pack with its '
      'comparison bar and no "kcal/100 g"', (tester) async {
    await _openSheet(
      tester,
      (context) => showInventoryPackChoiceSheet(context, packs: [_rice, _milk]),
    );

    expect(find.text('Vom Vorrat abziehen?'), findsOneWidget);
    expect(kcalBarsIn(), findsNWidgets(2));
    expect(find.text('350 kcal'), findsOneWidget);
    expect(find.text('47 kcal'), findsOneWidget);
    expect(find.textContaining('je 100'), findsNothing, reason: 'L16');
    expect(_kcalPer100, findsNothing);
  });

  testWidgets('K165: "Zutat aus dem Vorrat ergänzen" shows the comparison '
      'bar beside each food', (tester) async {
    await _openSheet(
      tester,
      (context) => showPendingIngredientSelectionSheet(
        context: context,
        ingredient: 'Mehl',
        stock: (
          best: null,
          candidates: [_rice, _milk, _unknown],
          hidesByUnit: false,
        ),
      ),
    );

    List<String> bar(InventoryItem item) =>
        kcalBarLines(tester, find.byKey(pendingIngredientOptionKey(item.id)));
    expect(bar(_rice), ['350 kcal', 'je 100 g']);
    expect(bar(_milk), ['47 kcal', 'je 100 ml']);
    expect(bar(_unknown), isEmpty);
    expect(find.textContaining('kcal'), findsNWidgets(2), reason: 'bars only');
  });

  group('a meal of beans and onion', () {
    Future<void> pump(WidgetTester tester) => pumpMealEdit(
      tester,
      items: [
        _food('Kidneybohnen', 105, fat: 0.5, carbs: 15, protein: 8),
        _food('Zwiebel', 28, fat: 0.2, carbs: 5, protein: 1),
      ],
      rows: [
        (name: 'Kidneybohnen', grams: 240, from: ['Kidneybohnen']),
        (name: 'Zwiebel', grams: 90, from: ['Zwiebel']),
      ],
    );
    const beans = 'Kidneybohnen | 240 g | 252 kcal | F 1,2 KH 36 E 19,2';
    const onion = 'Zwiebel | 90 g | 25 kcal | F 0,2 KH 4,5 E 0,9';

    testWidgets('K167: list A on the page of the meal is the shared row, '
        'without an arrow', (tester) async {
      await pump(tester);
      await openMeal(tester);

      expect(ingredientRowsIn(tester), [beans, onion]);
      expect(
        find.descendant(
          of: editorRows,
          matching: find.byIcon(Icons.chevron_right_rounded),
        ),
        findsNothing,
      );
    });

    testWidgets('K168: "Gericht bearbeiten" shows the shared row, underlined '
        'amount, no arrow; a typed amount changes the values; K166: its head '
        'has no kcal bar', (tester) async {
      await pump(tester);
      await openEditor(tester);

      expect(ingredientRowsIn(tester), [beans, onion]);
      expect(kcalBarsIn(), findsNWidgets(2), reason: 'only on the rows');
      expect(
        find.descendant(
          of: editorRows,
          matching: find.byIcon(Icons.chevron_right_rounded),
        ),
        findsNothing,
      );
      final amount = tester.widget<Text>(
        find.descendant(of: editorRow(0), matching: find.text('240 g')),
      );
      expect(amount.style?.decoration, TextDecoration.underline);

      await openAmountField(tester, 0, name: 'Kidneybohnen');
      await typeAmount(tester, 0, '120');
      expect(
        ingredientRowsIn(tester).first,
        'Kidneybohnen | 120 g | 126 kcal | F 0,6 KH 18 E 9,6',
      );
    });
  });
}
