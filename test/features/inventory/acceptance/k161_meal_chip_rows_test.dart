// K161 (look finding of the phone test 2026-12-27): where the meal chips of
// the sheet "Für welche Tage?" wrap, a gap stands between their lines as
// between two chips of one line, also at text size 2.0.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_plan_days_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../calories/support/fake_planned_entry_repository.dart';

Widget _app(double textScale) => UncontrolledProviderScope(
  container: ProviderContainer.test(
    overrides: [
      plannedEntryRepositoryProvider.overrideWithValue(
        FakePlannedEntryRepository(),
      ),
    ],
  ),
  child: MaterialApp(
    theme: AppTheme.light(),
    locale: const Locale('de'),
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => showEatPlanDaysMealSheet(
              context,
              name: 'Shakshuka',
              today: DateTime(2026, 12, 9, 12),
              meal: MealType.dinner,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  ),
);

/// The chip as it is painted, without the room around it that only takes
/// taps.
Rect _painted(WidgetTester tester, MealType type) => tester.getRect(
  find
      .descendant(
        of: find.byKey(EatPlanDaysSheet.mealKey(type)),
        matching: find.byType(Material),
      )
      .first,
);

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K161: at text size 2.0 the lines of meal chips keep the gap '
      'that two chips of one line have', (tester) async {
    tester.view
      ..physicalSize = const Size(411, 2000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(2));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final chips = [
      for (final type in MealType.sectionOrder) _painted(tester, type),
    ];
    final tops = {for (final chip in chips) chip.top.round()}.toList()..sort();
    expect(tops.length, greaterThan(1), reason: 'the chips wrap');
    double? besideGap;
    for (var i = 1; i < chips.length; i++) {
      if (chips[i].top.round() == chips[i - 1].top.round()) {
        besideGap = chips[i].left - chips[i - 1].right;
      }
    }
    expect(besideGap, isNotNull, reason: 'two chips share a line');

    for (var line = 1; line < tops.length; line++) {
      final above = chips
          .where((chip) => chip.top.round() == tops[line - 1])
          .map((chip) => chip.bottom)
          .reduce((a, b) => a > b ? a : b);
      expect(
        tops[line] - above,
        greaterThanOrEqualTo(besideGap! - 0.5),
        reason: 'gap above line ${line + 1}',
      );
    }
  });
}
