// GP20 in lib/features/diary/CRITERIA.md: the review hint ends with one full
// stop, also after a short month that brings its own.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/calories/application/calorie_weekly_checkin_models.dart';
import 'package:yamt/features/calories/domain/pending_calorie_goal_weekly_check_in.dart';
import 'package:yamt/features/diary/presentation/widgets/'
    'diary_weekly_checkin_hint_card/diary_weekly_checkin_hint_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

CalorieWeeklyCheckInData _weekEnding(DateTime last) => CalorieWeeklyCheckInData(
  pendingWeeklyCheckIn: PendingCalorieGoalWeeklyCheckIn(
    windowStartDate: last.subtract(const Duration(days: 6)),
    windowEndDate: last,
    dueDate: last.add(const Duration(days: 1)),
  ),
  shouldAutoOpen: true,
  days: const [],
  calculation: null,
  blockedReason: null,
  missingIntakeDays: const [],
  missingWeightDays: const [],
  freshness: CalorieLearnedTdeeFreshness.fresh,
  latestLearnedTdeeAt: null,
  lowConfidence: false,
  goalBeforeKcal: 2000,
);

void main() {
  for (final (language, last, end) in [
    ('de', DateTime(2026, 12, 30), ' - 30. Dez.'),
    ('en', DateTime(2026, 12, 30), ' - Dec 30.'),
    ('de', DateTime(2026, 5, 7), ' - 7. Mai.'),
    ('en', DateTime(2026, 5, 7), ' - May 7.'),
  ]) {
    testWidgets('GP20 ($language): the hint ends with "$end"', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(language),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DiaryWeeklyCheckInHintBody(checkInData: _weekEnding(last)),
        ),
      );
      final text = tester.widget<Text>(find.byType(Text)).data!;
      expect(text, endsWith(end));
      expect(text, isNot(endsWith('..')));
    });
  }
}
