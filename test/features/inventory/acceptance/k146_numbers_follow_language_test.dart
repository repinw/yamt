import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_group.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../diary/acceptance/am_harness.dart' show openEntry;
import 'eat_head_pages.dart' show phone;
import 'eat_list_fixtures.dart';

// Source: K146 in lib/features/inventory/CRITERIA.md (#1062, 2026-12-24) and
// diary R7: every number with decimals on a head page uses the decimal mark
// of the app's language; a count of portions reads "<x> von <y> Portionen"
// (English "<x> of <y> portions"), never with a slash. The diary list shows
// the same text for such an entry.

CalorieEntry _entry({required num eaten, required int of}) {
  final base = chiliEntry(at: DateTime(2026, 12, 12, 12));
  return base.copyWith(
    bundleConsumedPortions: eaten.toDouble(),
    bundleTotalPortions: of,
    bundleComponents: [
      const CalorieEntryBundleComponent(
        name: 'Tomaten, gehackt',
        amountLabel: '133.3 g',
        totalKcal: 30,
        totalProtein: 1,
        totalCarbs: 5,
        totalFat: 0.2,
        sourceInventoryItemId: 'tomaten',
      ),
    ],
  );
}

Future<void> _pumpGroup(WidgetTester tester, DiaryMealEntry entry) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: DiaryMealGroup(
          section: DiaryMealSection(
            mealType: MealType.lunch,
            entries: [entry],
            plannedEntries: const [],
            countsPlans: false,
            totalKcal: entry.totalKcal,
          ),
          targetKcal: 730,
          onCopy: () {},
          onTapEntry: (_) {},
          onTapPlan: (_) {},
        ),
      ),
    ),
  );
  await tester.pump();
}

DiaryMealEntry _listEntry(double eaten, int of) => DiaryMealEntry(
  id: 'e1',
  mealType: MealType.lunch,
  name: 'Nudeln',
  totalKcal: 786,
  totalProtein: 30,
  totalCarbs: 40,
  totalFat: 10,
  bundleConsumedPortions: eaten,
  bundleTotalPortions: of,
);

/// Texts that read [text] when no-break spaces count as spaces.
Finder _reading(String text) => find.byWidgetPredicate(
  (widget) =>
      widget is Text &&
      (widget.data ?? widget.textSpan?.toPlainText() ?? '')
          .replaceAll('\u00a0', ' ')
          .contains(text),
);

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K146: the ingredient row of a meal entry, 133,3 g: with a '
      'comma in German, never "133.3 g"', (tester) async {
    phone(tester);
    mockImageCache(tester);
    await openEntry(tester, _entry(eaten: 1, of: 3), meals: [chiliOf()]);
    expect(find.text('133,3 g'), findsWidgets);
    expect(find.textContaining('133.3'), findsNothing);
  });

  for (final (eaten, of, text) in [
    (1.0, 3, '1 von 3 Portionen'),
    (2.0, 4, '2 von 4 Portionen'),
    (1.5, 4, '1,5 von 4 Portionen'),
  ]) {
    testWidgets('K146: a meal entry of $eaten of $of portions reads "$text" '
        'on the entry page, never with a slash', (tester) async {
      phone(tester);
      mockImageCache(tester);
      await openEntry(
        tester,
        _entry(eaten: eaten, of: of),
        meals: [chiliOf()],
      );
      // The head keeps a number with its word by no-break spaces.
      expect(_reading(text), findsWidgets);
      expect(_reading('/$of Portionen'), findsNothing);
    });

    testWidgets('K146 / R7: the diary list shows "$text" for the same '
        'entry', (tester) async {
      await _pumpGroup(tester, _listEntry(eaten, of));
      expect(find.text(text), findsOneWidget);
      expect(find.textContaining('/$of Portionen'), findsNothing);
    });
  }
}
