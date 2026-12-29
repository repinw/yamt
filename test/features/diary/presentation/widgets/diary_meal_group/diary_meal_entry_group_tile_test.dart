import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/diary/domain/diary_meal_entry_group.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_macro_summary.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_entry_group_tile.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _bread = CalorieEntryBundleComponent(
  name: 'Bread',
  amountLabel: '80 g',
  totalKcal: 190,
  totalProtein: 6,
  totalCarbs: 36,
  totalFat: 2,
);

const _gouda = CalorieEntryBundleComponent(
  name: 'Gouda',
  amountLabel: '60 g',
  totalKcal: 217,
  totalProtein: 15,
  totalCarbs: 0,
  totalFat: 17,
);

DiaryMealEntry _entry(
  String id, {
  String? name,
  double kcal = 300,
  bool pending = false,
  bool estimated = false,
  List<CalorieEntryBundleComponent>? foods,
}) => DiaryMealEntry(
  id: id,
  mealType: MealType.lunch,
  name: name ?? id,
  totalKcal: kcal,
  totalProtein: 10,
  totalCarbs: 20,
  totalFat: 5,
  consumedAmount: 100,
  consumedUnit: ConsumedUnit.grams,
  nutritionPending: pending,
  nutritionEstimated: estimated,
  combinedFoods: foods,
);

Future<List<DiaryMealEntry>> _pump(
  WidgetTester tester,
  List<DiaryMealEntry> entries,
) async {
  final tapped = <DiaryMealEntry>[];
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: DiaryMealEntryGroupTile(
            group: DiaryMealEntryGroup(entries),
            onTapEntry: tapped.add,
          ),
        ),
      ),
    ),
  );
  return tapped;
}

void main() {
  testWidgets('a single entry shows kcal and amount and opens on tap', (
    tester,
  ) async {
    final tapped = await _pump(tester, [_entry('Rice')]);

    expect(find.text('300 kcal'), findsOneWidget);
    expect(find.text('100 g'), findsOneWidget);
    expect(find.byIcon(Icons.expand_more_rounded), findsNothing);
    expect(find.byKey(DiaryMealsSectionKeys.entryTile('Rice')), findsOneWidget);
    expect(
      tester.getSize(find.byType(InkWell)).height,
      greaterThanOrEqualTo(48),
    );

    await tester.tap(find.text('Rice'));
    expect(tapped.single.id, 'Rice');
  });

  testWidgets('a pending entry says so in place of kcal and macros', (
    tester,
  ) async {
    await _pump(tester, [_entry('Plan', pending: true)]);

    expect(find.text('kcal open'), findsOneWidget);
    expect(find.byType(DiaryMacroSummary), findsNothing);
  });

  testWidgets('an estimated entry marks its kcal', (tester) async {
    await _pump(tester, [_entry('Guess', estimated: true)]);

    expect(find.text('≈ 300 kcal'), findsOneWidget);
    expect(find.byType(DiaryMacroSummary), findsOneWidget);
  });

  testWidgets('a combined entry expands to food rows that open the entry', (
    tester,
  ) async {
    final tapped = await _pump(tester, [
      _entry('Bread + Gouda', kcal: 407, foods: const [_bread, _gouda]),
    ]);

    expect(find.text('2 foods'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(DiaryMealsSectionKeys.entryCountBadge),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.expand_more_rounded), findsOneWidget);

    await tester.tap(find.text('Bread + Gouda'));
    await tester.pumpAndSettle();

    expect(find.text('Gouda'), findsOneWidget);
    expect(find.text('60 g'), findsOneWidget);
    expect(find.text('217 kcal'), findsOneWidget);
    // Only the entry's own row carries the entry key.
    expect(
      find.byKey(DiaryMealsSectionKeys.entryTile('Bread + Gouda')),
      findsOneWidget,
    );
    final rows = find.byType(InkWell);
    expect(rows, findsNWidgets(3));
    expect(tester.getSize(rows.at(1)).height, greaterThanOrEqualTo(48));
    expect(
      tester.getTopLeft(rows.at(1)).dx - tester.getTopLeft(rows.at(0)).dx,
      greaterThan(0),
    );

    await tester.tap(find.text('Gouda'));
    expect(tapped.single.id, 'Bread + Gouda');
  });

  testWidgets('a merged group expands to its entries with their counts', (
    tester,
  ) async {
    final tapped = await _pump(tester, [
      _entry('apple-1', name: 'Apple', kcal: 50),
      _entry('apple-2', name: 'Apple', kcal: 50),
    ]);

    expect(find.text('100 kcal'), findsOneWidget);
    final badge = find.byKey(DiaryMealsSectionKeys.entryCountBadge);
    expect(
      find.descendant(of: badge, matching: find.text('2')),
      findsOneWidget,
    );
    expect(find.text('2 entries'), findsNothing);

    await tester.tap(find.text('Apple'));
    await tester.pumpAndSettle();
    expect(find.text('50 kcal'), findsNWidgets(2));

    await tester.tap(find.text('50 kcal').first);
    expect(tapped.single.id, 'apple-1');
  });
}
