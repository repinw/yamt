import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_macro_summary.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_entry_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _entry = DiaryMealEntry(
  id: 'plan',
  mealType: MealType.lunch,
  name: 'Pasta',
  totalKcal: 500,
  totalProtein: 10,
  totalCarbs: 20,
  totalFat: 5,
  consumedAmount: 100,
  consumedUnit: ConsumedUnit.grams,
);

Future<void> _pump(WidgetTester tester, Widget tile) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: tile),
    ),
  );
}

void main() {
  testWidgets('the tag sits under the macros, the amount replaces the stored '
      'one', (tester) async {
    await _pump(
      tester,
      DiaryMealEntryTile(
        entry: _entry,
        onTap: () {},
        tag: const Text('Meal Prep'),
        portionText: '2 portions',
      ),
    );

    expect(find.text('2 portions'), findsOneWidget);
    expect(find.text('100 g'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Meal Prep')).dy,
      greaterThan(tester.getBottomLeft(find.byType(DiaryMacroSummary)).dy),
    );
  });

  testWidgets('a merged row shows the amount and the count as two lines', (
    tester,
  ) async {
    await _pump(
      tester,
      DiaryMealEntryTile(entry: _entry, onTap: () {}, count: 3),
    );

    expect(find.text('100 g'), findsOneWidget);
    expect(find.text('3 entries'), findsOneWidget);
  });

  testWidgets('a count equal to the amount shows only once', (tester) async {
    await _pump(
      tester,
      DiaryMealEntryTile(
        entry: _entry,
        onTap: () {},
        count: 2,
        countLabel: '2 foods',
        portionText: '2 foods',
      ),
    );

    expect(find.text('2 foods'), findsOneWidget);
  });
}
