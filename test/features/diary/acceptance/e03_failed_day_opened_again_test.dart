// E3 (CRITERIA.md "Ladefehler sichtbar"), the day opened again: after the
// late daily TDEE failure the card shows the load error; when the user goes
// to another day and back in the same app run, the error stays and the budget
// from the stored goals does not come back. The dashboard cache is the real
// one, over the test phone's preferences, so it holds what this run saved.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_day_dashboard_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_burn_week_card/diary_balance_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_day_navigator.dart';
import 'package:yamt/l10n/app_localizations.dart';

import 'acceptance_harness.dart';
import 'tdee_load_error_harness.dart';

Future<void> _pumpPast(WidgetTester tester, Duration total) async {
  const step = Duration(milliseconds: 500);
  for (var spent = Duration.zero; spent < total; spent += step) {
    await tester.pump(step);
  }
}

void main() {
  testWidgets('E3: the failed day, opened again, still shows the error', (
    tester,
  ) async {
    final harness = TdeeLoadHarness();
    // The first read of the entries since the run's start stays open, so the
    // stored goals give the budget; every later read fails, and the app
    // retries on its own before the failure is final.
    final firstRead = StreamController<List<CalorieEntry>>();
    addTearDown(firstRead.close);
    harness.log.onWatchEntriesFrom = (_) {
      harness.log.onWatchEntriesFrom = (_) =>
          Stream<List<CalorieEntry>>.error(Exception('entries failed'));
      return firstRead.stream;
    };
    await harness.pumpDiary(tester);
    final l10n = await AppLocalizations.delegate.load(const Locale('de'));
    final day = runDay(2);

    // The user looks at the day before: the budget from the stored goals.
    await tester.tap(find.byKey(DiaryDayNavigatorKeys.previous));
    await settle(tester);
    expect(find.byKey(DiaryBudgetCardKeys.kcalValue), findsOneWidget);

    // Then the load fails for good.
    firstRead.addError(Exception('entries failed'));
    await _pumpPast(tester, const Duration(seconds: 130));
    expect(find.text(l10n.diaryBalanceLoadFailed), findsOneWidget);

    // Another day and back: the day's dashboard is built again.
    for (var i = 0; i < 2; i += 1) {
      await tester.tap(find.byKey(DiaryDayNavigatorKeys.previous));
      await _pumpPast(tester, const Duration(seconds: 5));
    }
    expect(
      harness.container.read(diaryDayDashboardControllerProvider(day).exists),
      isFalse,
      reason: 'the day is left, so the next visit builds it again',
    );
    for (var i = 0; i < 2; i += 1) {
      await tester.tap(find.byKey(DiaryDayNavigatorKeys.next));
      await _pumpPast(tester, const Duration(seconds: 5));
    }
    await _pumpPast(tester, const Duration(seconds: 130));

    expect(find.text(l10n.diaryBalanceLoadFailed), findsOneWidget);
    expect(find.byKey(DiaryBalanceCardKeys.retryButton), findsOneWidget);
    expect(find.byKey(DiaryBudgetCardKeys.kcalValue), findsNothing);
  });
}
