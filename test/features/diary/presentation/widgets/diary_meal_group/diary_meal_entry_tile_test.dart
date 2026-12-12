import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_macro_summary.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_entry_tile.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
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

  testWidgets('a merged row shows the count only on the badge', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      DiaryMealEntryTile(entry: _entry, onTap: () {}, count: 3),
    );

    final badge = find.byKey(DiaryMealsSectionKeys.entryCountBadge);
    expect(badge, findsOneWidget);
    expect(
      find.descendant(of: badge, matching: find.text('3')),
      findsOneWidget,
    );
    expect(find.text('3 entries'), findsNothing);
    // The count is heard once, as the label of the badge.
    final heard = <String>[];
    void collect(SemanticsNode node) {
      if (node.label.contains('3 entries')) heard.add(node.label);
      node.visitChildren((child) {
        collect(child);
        return true;
      });
    }

    collect(tester.getSemantics(find.byType(DiaryMealEntryTile)));
    expect(heard, hasLength(1), reason: 'heard: $heard');
    handle.dispose();
    expect(find.text('100 g'), findsOneWidget);
  });

  testWidgets('a single entry has no count badge', (tester) async {
    await _pump(tester, DiaryMealEntryTile(entry: _entry, onTap: () {}));

    expect(find.byKey(DiaryMealsSectionKeys.entryCountBadge), findsNothing);
  });

  for (final expanded in [false, true]) {
    testWidgets('an open arrow sits directly after the name '
        '(expanded: $expanded)', (tester) async {
      await _pump(
        tester,
        DiaryMealEntryTile(
          entry: _entry,
          onTap: () {},
          count: 2,
          expanded: expanded,
        ),
      );

      final name = tester.getRect(find.text('Pasta'));
      final arrow = tester.getRect(find.byIcon(Icons.expand_more_rounded));
      expect(arrow.left - name.right, inInclusiveRange(0, 24));
      expect(arrow.center.dy, closeTo(name.center.dy, name.height));
      expect(arrow.right, lessThan(tester.getRect(find.text('500 kcal')).left));
    });
  }

  testWidgets('a row that does not open has no arrow', (tester) async {
    await _pump(tester, DiaryMealEntryTile(entry: _entry, onTap: () {}));

    expect(find.byIcon(Icons.expand_more_rounded), findsNothing);
  });
}
