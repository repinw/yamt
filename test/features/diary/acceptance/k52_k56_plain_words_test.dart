import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/activity/presentation/widgets/weight_card/'
    'diary_weight_missing_prompt_card.dart';
import 'package:yamt/features/calories/domain/diary_day_status.dart';
import 'package:yamt/features/diary/application/diary_burn_week_balance/'
    'diary_daily_balance_metrics.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/'
    'diary_budget_macro_column.dart';
import 'package:yamt/features/diary/presentation/diary_quick_eat_flow.dart';
import 'package:yamt/features/diary/presentation/widgets/'
    'diary_meals_section_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/tiles/'
    'diary_macros_tile.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/tiles/'
    'diary_tdee_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';
import 'package:yamt/l10n/app_localizations_de.dart';

import '../../../helpers/l10n_test_utils.dart';
import '../../home/acceptance/action_panel_harness.dart';

Future<void> _pumpDe(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: Center(child: child)),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('K52: the weight card button reads "Jetzt eintragen"', (
    tester,
  ) async {
    await _pumpDe(
      tester,
      DiaryWeightMissingPromptCard(onTrack: () {}, onDismiss: () {}),
    );

    expect(find.text('Jetzt eintragen'), findsOneWidget);
    expect(find.text('JETZT TRACKEN'), findsNothing);
  });

  testWidgets('K53: the budget card names the carbs "Kohlenhydrate"', (
    tester,
  ) async {
    const metrics = DiaryDailyBalanceMetrics(
      bufferAdjustmentKcal: 0,
      realEatenKcal: 1000,
      eatenKcal: 1000,
      realDayLeftKcal: 1000,
      dayLeftKcal: 1000,
      targetKcal: 2000,
    );
    final data = DiaryBudgetCardData(
      day: DateTime(2026, 4, 27),
      status: DiaryDayStatus.today,
      metrics: metrics,
      isPauseDay: false,
      macros: const [
        (
          kind: DiaryBudgetMacroKind.protein,
          eaten: 80,
          planned: 0,
          target: 150,
        ),
        (kind: DiaryBudgetMacroKind.carbs, eaten: 150, planned: 0, target: 250),
        (kind: DiaryBudgetMacroKind.fat, eaten: 20, planned: 0, target: 60),
      ],
    );
    await _pumpDe(
      tester,
      SizedBox(
        width: 240,
        child: DiaryBudgetMacroColumn(
          data: data,
          showDetails: false,
          showEaten: false,
          numberFormat: NumberFormat.decimalPattern('de'),
        ),
      ),
    );

    expect(find.text('Kohlenhydrate'), findsOneWidget);
    expect(find.text('Kohlenh.'), findsNothing);
  });

  testWidgets('K54: the food pick menu entry reads "Mit KI schätzen"', (
    tester,
  ) async {
    await openActionPanel(tester, HomeTabPanel.tagebuch);

    final entry = find.byKey(
      DiaryMealsSectionKeys.quickEatSource(DiaryQuickEatSource.ai),
    );
    expect(
      find.descendant(of: entry, matching: find.text('Mit KI schätzen')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: entry,
        matching: find.text('Beschreib eine Mahlzeit, die KI schätzt sie'),
      ),
      findsOneWidget,
    );
    expect(find.text('KI'), findsNothing);
  });

  group('K55 dashboard tile names', () {
    testWidgets('the macros tile is called "Nährwerte"', (tester) async {
      final l10n = await pumpLocalizations(tester, locale: const Locale('de'));
      expect(diaryMacrosTile.label(l10n), 'Nährwerte');
    });

    testWidgets('the TDEE tile is called "Verbrauch"', (tester) async {
      final l10n = await pumpLocalizations(tester, locale: const Locale('de'));
      expect(diaryTdeeTile.label(l10n), 'Verbrauch');
    });
  });

  group('K56 check-in and goal texts in plain German', () {
    late AppLocalizations l10n;

    setUp(() => l10n = AppLocalizationsDe());

    void plain(String text, {List<String> mustHave = const []}) {
      for (final old in ['Run', 'TDEE', 'Check-in', 'Makro', 'Ø']) {
        expect(text, isNot(contains(old)), reason: text);
      }
      for (final word in mustHave) {
        expect(text, contains(word), reason: text);
      }
    }

    test('the run kicker says "Abschnitt"', () {
      expect(l10n.diaryCheckInRunKicker(8, '14.–20.'), 'Abschnitt 8 · 14.–20.');
    });

    test('the check-in is the "7-Tage-Rückblick"', () {
      expect(l10n.caloriesWeeklyCheckInDialogTitle, '7-Tage-Rückblick');
      expect(l10n.caloriesWeeklyCheckInRedoAction, 'Rückblick wiederholen');
      plain(l10n.diaryCheckInBlockedTitle, mustHave: ['Rückblick']);
      plain(l10n.caloriesWeeklyCheckInHintReadyTitle, mustHave: ['Rückblick']);
    });

    test('macros read "Nährwerte"', () {
      expect(l10n.diaryCheckInMacros, 'Nährwerte');
      expect(l10n.profileEditMacrosLabel, 'Nährwerte');
      plain(l10n.diaryQuickEntryAiHint, mustHave: ['Nährwerte']);
      plain(l10n.diaryQuickEatQuickEntryDescription, mustHave: ['Nährwerte']);
    });

    test('the TDEE is the "Berechneter Verbrauch"', () {
      plain(l10n.diaryCheckInTdeeChart, mustHave: ['Berechneter Verbrauch']);
      plain(l10n.caloriesLearnedTdeeLabel, mustHave: ['Berechneter Verbrauch']);
      plain(
        l10n.caloriesNewGoalTdee('2.000'),
        mustHave: ['Berechneter Verbrauch'],
      );
      plain(
        l10n.caloriesLearnedTdeeSheetTitle,
        mustHave: ['Berechneter Verbrauch'],
      );
      plain(
        l10n.diaryDashboardTdeeAgainst('2.000', '2.300'),
        mustHave: ['Verbrauch'],
      );
    });

    test('a run is an "Abschnitt"', () {
      plain(l10n.caloriesGoalReachedContinue, mustHave: ['Abschnitt']);
      plain(l10n.caloriesGoalReachedBody, mustHave: ['7-Tage-Abschnitt']);
      plain(l10n.diaryCheckInTrainingDaysCaption, mustHave: ['Abschnitt']);
      plain(l10n.diaryCheckInSameAsLastRun, mustHave: ['Abschnitt']);
      plain(l10n.diaryBudgetWeekTitle, mustHave: ['Abschnitt']);
      plain(l10n.diaryBudgetRunEndedNotice('3. Mai'), mustHave: ['Abschnitt']);
      plain(l10n.profileTrainingEffectTitle, mustHave: ['Abschnitt']);
    });
  });
}
