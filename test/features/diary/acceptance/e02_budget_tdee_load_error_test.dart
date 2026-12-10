// E2 (CRITERIA.md "Ladefehler sichtbar"): a failed daily TDEE load shows the
// budget card's load error; while it still loads, the stored goals stand.
// The harness' fixed TDEE override is dropped, so the real offsets provider
// reads the entries since the run's start from the log repository.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_burn_week_card/diary_balance_card_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

import 'tdee_load_error_harness.dart';

void main() {
  testWidgets('E2: failed TDEE entries show the balance load error', (
    tester,
  ) async {
    final harness = TdeeLoadHarness(
      entriesSinceRunStart: Stream.error(StateError('entries failed')),
    );
    await harness.pumpDiary(tester);
    final l10n = await AppLocalizations.delegate.load(const Locale('de'));

    expect(l10n.diaryBalanceLoadFailed, 'Balance konnte nicht geladen werden');
    expect(find.text(l10n.diaryBalanceLoadFailed), findsOneWidget);
    expect(find.byKey(DiaryBalanceCardKeys.retryButton), findsOneWidget);
    // The meals section shows its own load error with the same button text,
    // so the retry text is checked inside the balance card only.
    expect(
      find.descendant(
        of: find.byKey(DiaryBalanceCardKeys.retryButton),
        matching: find.text(l10n.caloriesRetryAction),
      ),
      findsOneWidget,
    );
    // No budget number in place of the error.
    expect(find.byKey(DiaryBudgetCardKeys.kcalValue), findsNothing);
  });

  testWidgets('E2: while the TDEE loads the stored goals give the budget', (
    tester,
  ) async {
    final harness = TdeeLoadHarness(
      entriesSinceRunStart: StreamController<List<CalorieEntry>>().stream,
    );
    await harness.pumpDiary(tester);
    final l10n = await AppLocalizations.delegate.load(const Locale('de'));

    expect(find.text(l10n.diaryBalanceLoadFailed), findsNothing);
    expect(find.byKey(DiaryBudgetCardKeys.kcalValue), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(DiaryBudgetCardKeys.kcalValue)).data,
      contains('2.200'),
    );
  });
}
