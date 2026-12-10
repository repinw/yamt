// E3 and E4 (CRITERIA.md "Ladefehler sichtbar"): a late daily TDEE failure
// replaces the interim budget from the stored goals, and "Erneut versuchen"
// reloads the daily TDEE. The app's default retry stays on: a failing load
// is retried (an Exception, never an Error) before it ends in the error.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_burn_week_card/diary_balance_card_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

import 'tdee_load_error_harness.dart';

Future<void> _pumpPast(WidgetTester tester, Duration total) async {
  const step = Duration(milliseconds: 500);
  for (var spent = Duration.zero; spent < total; spent += step) {
    await tester.pump(step);
  }
}

void main() {
  testWidgets('E3: a TDEE load failing late replaces the interim budget', (
    tester,
  ) async {
    final harness = TdeeLoadHarness();
    // Each (re)load of the entries since the run's start fails.
    harness.log.onWatchEntriesFrom = (_) =>
        Stream<List<CalorieEntry>>.error(Exception('entries failed'));
    await harness.pumpDiary(tester);
    final l10n = await AppLocalizations.delegate.load(const Locale('de'));

    // While the app retries, the stored goals give the budget.
    expect(find.byKey(DiaryBudgetCardKeys.kcalValue), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(DiaryBudgetCardKeys.kcalValue)).data,
      contains('2.200'),
    );
    expect(find.text(l10n.diaryBalanceLoadFailed), findsNothing);

    // Past all retries the load has failed for good. Measured: the failing
    // entries read is retried by the app's default retry, then the daily TDEE
    // retries again; the error reaches the card at 112 s of fake time.
    await _pumpPast(tester, const Duration(seconds: 130));

    expect(find.text(l10n.diaryBalanceLoadFailed), findsOneWidget);
    expect(find.byKey(DiaryBalanceCardKeys.retryButton), findsOneWidget);
    expect(find.byKey(DiaryBudgetCardKeys.kcalValue), findsNothing);
  });

  testWidgets('E4: "Erneut versuchen" reloads the daily TDEE', (tester) async {
    final harness = TdeeLoadHarness(
      entriesSinceRunStart: Stream.error(StateError('entries failed')),
    );
    await harness.pumpDiary(tester);
    final l10n = await AppLocalizations.delegate.load(const Locale('de'));
    expect(find.text(l10n.diaryBalanceLoadFailed), findsOneWidget);
    expect(find.byKey(DiaryBudgetCardKeys.kcalValue), findsNothing);

    // The data can be loaded again.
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
