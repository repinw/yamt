// E4 (CRITERIA.md "Ladefehler sichtbar"), the cases beyond the plain retry:
// two days of the dashboard alive at once, and a failure that the app
// retries on its own. The harness' fixed TDEE override is dropped, so the
// real offsets provider reads the entries from the log repository.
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
  testWidgets('E4: retry on one day also brings the budget back on the other '
      'day', (tester) async {
    final harness = TdeeLoadHarness(
      entriesSinceRunStart: Stream.error(StateError('entries failed')),
    );
    await harness.pumpDiary(tester);
    final l10n = await AppLocalizations.delegate.load(const Locale('de'));
    final today = runDay(3);
    // Day A (today) stays alive through another listener, as the home widget
    // sync keeps it in the app.
    final aliveA = harness.container.listen(
      diaryDayDashboardControllerProvider(today),
      (_, _) {},
    );
    addTearDown(aliveA.close);
    await settle(tester);
    expect(find.text(l10n.diaryBalanceLoadFailed), findsOneWidget);

    // Day B: the load error is there as well.
    await tester.tap(find.byKey(DiaryDayNavigatorKeys.previous));
    await settle(tester);
    expect(find.text(l10n.diaryBalanceLoadFailed), findsOneWidget);

    // The data can be loaded again (no daily TDEE offset on any day); the
    // retry is tapped on day B.
    harness.log.onWatchEntriesFrom = (_) =>
        Stream<List<CalorieEntry>>.value(const <CalorieEntry>[]);
    await tester.tap(find.byKey(DiaryBalanceCardKeys.retryButton));
    await tester.pump();
    await settle(tester);
    expect(find.text(l10n.diaryBalanceLoadFailed), findsNothing);
    expect(find.byKey(DiaryBudgetCardKeys.kcalValue), findsOneWidget);

    // Day A shows the budget again, too.
    await tester.tap(find.byKey(DiaryDayNavigatorKeys.next));
    await settle(tester);
    expect(
      aliveA.read().error,
      isNull,
      reason: 'the kept-alive day A has no error after the data loads again',
    );
    expect(find.text(l10n.diaryBalanceLoadFailed), findsNothing);
    expect(find.byKey(DiaryBudgetCardKeys.kcalValue), findsOneWidget);
  });

  testWidgets('E4: retry after the app retried an Exception on its own', (
    tester,
  ) async {
    final harness = TdeeLoadHarness();
    harness.log.onWatchEntriesFrom = (_) =>
        Stream<List<CalorieEntry>>.error(Exception('entries failed'));
    await harness.pumpDiary(tester);
    final l10n = await AppLocalizations.delegate.load(const Locale('de'));
    await _pumpPast(tester, const Duration(seconds: 130));
    expect(find.text(l10n.diaryBalanceLoadFailed), findsOneWidget);
    expect(find.byKey(DiaryBudgetCardKeys.kcalValue), findsNothing);

    harness.log.onWatchEntriesFrom = (_) =>
        Stream<List<CalorieEntry>>.value(const <CalorieEntry>[]);
    await tester.tap(find.byKey(DiaryBalanceCardKeys.retryButton));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(l10n.diaryBalanceLoadFailed), findsNothing);
    expect(find.byKey(DiaryBudgetCardKeys.kcalValue), findsOneWidget);
  });
}
