// N2 of lib/features/settings/CRITERIA.md (#1064): the automatic switch
// "Sportlich aktiv" follows every way that training days change. Each row is
// driven through the real save entry of its flow, on the real providers of a
// whole account; the sheet is opened again afterwards, as the user does.
//
// The Einführung and the Kalorienrechner share one save entry
// (`saveCalculatedGoal`), the profile page saves the training days of the
// run, the diary marks one day.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/application/calorie_goal_controller.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings_cycling.dart';
import 'package:yamt/features/diary/domain/diary_day_type.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';

import 'macro_goals_harness.dart';

/// Automatic switch, no training days, a goal and a profile.
DiaryAcceptanceHarness _account({List<int> weekdays = const []}) =>
    DiaryAcceptanceHarness(
      now: morningOf(runDay(0)),
      goalKcal: 1700,
      trainingWeekdays: weekdays,
      // The first goal started a week ago, so goals saved today are new ones.
      goalStart: runDay(-7),
    );

CalorieGoalSettings _settings(DiaryAcceptanceHarness account) =>
    account.container.read(calorieGoalControllerProvider).value!;

/// Opens Einstellungen and the sheet, to look at the switch; leaves the
/// sheet closed again.
Future<bool> _switchWhenOpened(WidgetTester tester) async {
  await openSheet(tester);
  final on = sportSwitchOn(tester);
  await closeSheetWithoutSaving(tester);
  return on;
}

void main() {
  group('N2: the profile has no training days', () {
    testWidgets('N2: Einführung: I pick Di and Do: the switch shows on', (
      tester,
    ) async {
      final account = _account();
      await openSettings(tester, account);
      expect(await _switchWhenOpened(tester), isFalse, reason: 'fixture');

      await saveProfileWithTrainingWeekdays(tester, account, [
        DateTime.tuesday,
        DateTime.thursday,
      ]);

      expect(await _switchWhenOpened(tester), isTrue);
    });

    testWidgets('N2: Kalorienrechner: I pick Mo and save: the switch shows '
        'on', (tester) async {
      final account = _account();
      await openSettings(tester, account);
      expect(await _switchWhenOpened(tester), isFalse, reason: 'fixture');

      await saveProfileWithTrainingWeekdays(tester, account, [DateTime.monday]);

      expect(await _switchWhenOpened(tester), isTrue);
    });

    testWidgets('N2: Profil: no weekly schedule, I add Sa to this run: the '
        'switch stays off, also after the day is removed again', (
      tester,
    ) async {
      final account = _account();
      await openSettings(tester, account);
      expect(await _switchWhenOpened(tester), isFalse, reason: 'fixture');

      await editProfileTrainingDays(tester, account, {runDay(5)});
      expect(
        _settings(account).isTrainingDay(runDay(5)),
        isTrue,
        reason: 'fixture: Sa is a training day of this run',
      );
      expect(await _switchWhenOpened(tester), isFalse, reason: 'Sa added');

      await editProfileTrainingDays(tester, account, <DateTime>{});
      expect(
        _settings(account).isTrainingDay(runDay(5)),
        isFalse,
        reason: 'fixture: the run has no training day again',
      );
      expect(await _switchWhenOpened(tester), isFalse, reason: 'removed');
    });

    testWidgets('N2: Tagebuch: I mark today alone as „Trainingstag“: the '
        'switch shows off (unchanged)', (tester) async {
      final account = _account();
      await pumpAccountDiary(tester, account);
      await toggleDetails(tester);
      final button = find.byKey(
        DiaryBudgetCardKeys.dayTypeButton(DiaryDayType.training),
      );
      await tester.ensureVisible(button);
      await tester.pump();
      await tester.tap(button);
      await settle(tester);
      expect(
        _settings(account).isTrainingDay(runDay(0)),
        isTrue,
        reason: 'fixture: today is marked as a training day',
      );
      await showSettingsPage(tester, account);

      expect(await _switchWhenOpened(tester), isFalse);
    });

    testWidgets('N2: no profile at all (no Kalorienrechner run yet): the '
        'switch shows off', (tester) async {
      final account = DiaryAcceptanceHarness(
        now: morningOf(runDay(0)),
        hasGoal: false,
      );
      await openSettings(tester, account);

      expect(await _switchWhenOpened(tester), isFalse);
    });
  });

  group('N2: the profile has the training days Mo and Mi (switch on)', () {
    final weekdays = [DateTime.monday, DateTime.wednesday];

    testWidgets('N2: Profil: schedule Mo and Mi, all days of this run '
        'removed: the switch stays on', (tester) async {
      final account = _account(weekdays: weekdays);
      await openSettings(tester, account);
      expect(await _switchWhenOpened(tester), isTrue, reason: 'fixture');

      await editProfileTrainingDays(tester, account, <DateTime>{});
      expect(
        [
          for (var i = 0; i < 7; i += 1)
            _settings(account).isTrainingDay(runDay(i)),
        ],
        everyElement(isFalse),
        reason: 'fixture: no day of this run is a training day',
      );
      expect(await _switchWhenOpened(tester), isTrue);
    });

    testWidgets('N2: Wochen-Check-in: I accept the new goal: the switch '
        'stays on', (tester) async {
      final account = _account(weekdays: weekdays);
      await openSettings(tester, account);
      expect(await _switchWhenOpened(tester), isTrue, reason: 'fixture');

      await acceptWeeklyCheckIn(tester, account);

      expect(await _switchWhenOpened(tester), isTrue);
    });

    testWidgets('N2: „Berechneter Verbrauch: Ziel neu berechnen“: I save the '
        'new goal: the switch stays on', (tester) async {
      final account = _account(weekdays: weekdays);
      await openSettings(tester, account);
      expect(await _switchWhenOpened(tester), isTrue, reason: 'fixture');

      await recalculateFromVerbrauch(tester, account);

      expect(await _switchWhenOpened(tester), isTrue);
    });

    testWidgets('N2: Kalorienrechner: I save again without changing the '
        'training days: the switch stays on', (tester) async {
      final account = _account(weekdays: weekdays);
      await openSettings(tester, account);
      expect(await _switchWhenOpened(tester), isTrue, reason: 'fixture');

      await saveProfileWithTrainingWeekdays(tester, account, weekdays);

      expect(await _switchWhenOpened(tester), isTrue);
    });
  });
}
