import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/quick_calorie_entry.dart';
import 'package:yamt/features/calories/presentation/widgets/diary_calendar_day_cell.dart';
import 'package:yamt/features/calories/presentation/widgets/diary_plan_days_grid.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../support/fake_planned_entry_repository.dart';

// Saturday 2026-12-12.
final _today = DateTime(2026, 12, 12);
final _planDay = DateTime(2026, 12, 14);

Future<void> _pump(
  WidgetTester tester, {
  bool plain = false,
  String? title,
  Set<DateTime> selected = const {},
}) async {
  final plan = buildQuickCalorieEntry(
    id: 'plan',
    userId: 'user-1',
    name: 'Pasta',
    mealType: MealType.dinner,
    loggedAt: _planDay.add(const Duration(hours: 19)),
    now: _today,
    kcal: 700,
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        plannedEntryRepositoryProvider.overrideWithValue(
          FakePlannedEntryRepository(plans: [plan]),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: DiaryPlanDaysGrid(
              today: _today,
              selected: selected,
              onToggle: (_) {},
              plain: plain,
              title: title,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Material _material(WidgetTester tester, DateTime day) =>
    tester.widget<Material>(
      find
          .descendant(
            of: find.byKey(DiaryPlanDaysGrid.dayKey(day)),
            matching: find.byType(Material),
          )
          .first,
    );

void main() {
  group('defaults, as the diary sheets use the grid', () {
    testWidgets('dots, legend and the month header stay', (tester) async {
      await _pump(tester);

      expect(find.text('Dezember · 2 Wochen'), findsOneWidget);
      expect(find.text('• schon geplant'), findsOneWidget);
      expect(find.byKey(DiaryCalendarDayCell.dotKey(_planDay)), findsOneWidget);
      // Today keeps its own dot and tinted fill.
      expect(find.byKey(DiaryCalendarDayCell.dotKey(_today)), findsOneWidget);
    });
  });

  group('plain', () {
    testWidgets('no dot under any day, not even for a day with a plan', (
      tester,
    ) async {
      await _pump(tester, plain: true);

      expect(find.byKey(DiaryCalendarDayCell.dotKey(_planDay)), findsNothing);
      expect(find.byKey(DiaryCalendarDayCell.dotKey(_today)), findsNothing);
    });

    testWidgets('no legend "schon geplant"', (tester) async {
      await _pump(tester, plain: true);

      expect(find.text('• schon geplant'), findsNothing);
    });

    testWidgets('a title replaces the month header', (tester) async {
      await _pump(tester, plain: true, title: 'Nächste 14 Tage');

      expect(find.text('Nächste 14 Tage'), findsOneWidget);
      expect(find.textContaining('Dezember'), findsNothing);
    });

    testWidgets('today is a ring, a picked day is filled', (tester) async {
      await _pump(tester, plain: true, selected: {DateTime(2026, 12, 13)});

      final today = _material(tester, _today);
      expect(today.color, Colors.transparent);
      expect((today.shape! as CircleBorder).side.width, greaterThan(0));
      final picked = _material(tester, DateTime(2026, 12, 13));
      expect(picked.color, isNot(Colors.transparent));
      expect((picked.shape! as CircleBorder).side, BorderSide.none);
    });
  });

  testWidgets('a title without plain still replaces the header', (
    tester,
  ) async {
    await _pump(tester, title: 'Eigener Titel');

    expect(find.text('Eigener Titel'), findsOneWidget);
    expect(find.text('Dezember · 2 Wochen'), findsNothing);
    expect(find.text('• schon geplant'), findsOneWidget);
  });
}
