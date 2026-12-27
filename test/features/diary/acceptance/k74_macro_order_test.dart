// K74: the budget card lists protein, carbs, fat; everywhere else the diary
// names the macros in the order fat, carbs, protein. The order on screen of a
// food row and of a meal is covered by L1 and M7.
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/calories/domain/diary_day_status.dart';
import 'package:yamt/features/diary/application/diary_burn_week_balance/diary_daily_balance_metrics.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_macro_column.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_macro_summary.dart';
import 'package:yamt/l10n/app_localizations.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    locale: const Locale('de'),
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SizedBox(width: 200, child: child)),
  ),
);

void main() {
  for (final showEaten in [false, true]) {
    testWidgets('K74: the budget card lists Eiweiß, Kohlenh., Fett from the top'
        '${showEaten ? ', eaten view' : ''}', (tester) async {
      await _pump(
        tester,
        DiaryBudgetMacroColumn(
          data: DiaryBudgetCardData(
            day: DateTime(2026, 4, 27),
            status: DiaryDayStatus.today,
            metrics: const DiaryDailyBalanceMetrics(
              bufferAdjustmentKcal: 0,
              realEatenKcal: 1000,
              eatenKcal: 1000,
              realDayLeftKcal: 1000,
              dayLeftKcal: 1000,
              targetKcal: 2000,
            ),
            isPauseDay: false,
            macros: const [
              (
                kind: DiaryBudgetMacroKind.protein,
                eaten: 80,
                planned: 0,
                target: 150,
              ),
              (
                kind: DiaryBudgetMacroKind.carbs,
                eaten: 150,
                planned: 0,
                target: 200,
              ),
              (
                kind: DiaryBudgetMacroKind.fat,
                eaten: 20,
                planned: 0,
                target: 60,
              ),
            ],
          ),
          showDetails: false,
          showEaten: showEaten,
          numberFormat: NumberFormat.decimalPattern('de'),
        ),
      );

      double top(String label) => tester.getTopLeft(find.text(label)).dy;
      expect(top('Eiweiß'), lessThan(top('Kohlenh.')));
      expect(top('Kohlenh.'), lessThan(top('Fett')));
    });
  }

  testWidgets('K74: a screen reader reads a row as fat, carbs, protein', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, const DiaryMacroSummary(protein: 8, carbs: 24, fat: 2));

    expect(
      find.bySemanticsLabel(
        'Fett 2 Gramm, Kohlenhydrate 24 Gramm, Eiweiß 8 Gramm',
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });
}
