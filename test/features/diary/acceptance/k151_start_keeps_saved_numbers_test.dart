// K151 of lib/features/diary/CRITERIA.md, and E3 for a saved copy: at app
// start the budget card goes from the saved numbers straight to the final
// ones. Every frame of the start is looked at, not only the end. The stored
// goals give 1.850 kcal on the day, the daily TDEE moves it to 1.800, so a
// budget from the stored goals is told apart from the final one (350 against
// 300 left). The run before the start saves the copy through the app itself.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/calories/application/calorie_budget_settings_provider.dart';
import 'package:yamt/features/calories/application/calorie_entry_saver.dart';
import 'package:yamt/features/calories/application/calorie_goal_controller.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_balance_details_controller.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_burn_week_card/diary_balance_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_accelerometer.dart';
import 'acceptance_harness.dart';

final DateTime _today = runDay(0);

/// The daily TDEE moves the goal of the day by this many kcal.
const double _tdeeMove = -50;

/// What the daily TDEE does in the run that is open.
class _DailyTdee {
  /// The offsets by day that the load delivers.
  Future<Map<String, double>> Function() load = _loaded;

  static Future<Map<String, double>> _loaded() async => {
    localDayKey(_today): _tdeeMove,
  };
}

/// The account: stored goals of 1.850, 1.500 kcal eaten today.
DiaryAcceptanceHarness _account({double eaten = 1500}) =>
    DiaryAcceptanceHarness(
      now: morningOf(_today),
      goalKcal: 1850,
      eaten: eaten > 0 ? {_today: eaten} : const {},
    );

/// What the budget card shows in one frame.
class _Frame {
  new({
    required this.kcal,
    required this.unit,
    required this.total,
    required this.targets,
    required this.failed,
    required this.retryShown,
  });

  final String kcal;
  final String unit;
  final String total;
  final Map<DiaryBudgetMacroKind, String> targets;
  final bool failed;
  final bool retryShown;

  bool get hasBudget => kcal.isNotEmpty;

  @override
  String toString() =>
      'kcal "$kcal $unit", total "$total", macro targets $targets, '
      'error shown: $failed';
}

_Frame _frameOf(WidgetTester tester, AppLocalizations l10n) => _Frame(
  kcal: budgetKcalText(tester),
  unit: budgetUnitText(tester),
  total: textUnder(tester, find.byKey(DiaryBudgetCardKeys.kcalTotal)),
  targets: {
    for (final kind in DiaryBudgetMacroKind.values)
      kind: textUnder(
        tester,
        find.byKey(DiaryBudgetCardKeys.macroTotal(kind)),
      ).split(' / ').last,
  },
  failed: find.text(l10n.diaryBalanceLoadFailed).evaluate().isNotEmpty,
  retryShown: find
      .byKey(DiaryBalanceCardKeys.retryButton)
      .evaluate()
      .isNotEmpty,
);

/// Opens the app on [account] like the harness, with the card's details
/// open from the first frame, and records every frame.
class _Start {
  new(this.tester, this.account, this.tdee);

  final WidgetTester tester;
  final DiaryAcceptanceHarness account;
  final _DailyTdee tdee;
  final List<_Frame> frames = <_Frame>[];
  late final AppLocalizations l10n;

  Future<void> open() async {
    l10n = await AppLocalizations.delegate.load(const Locale('de'));
    tester.view
      ..physicalSize = const Size(1400, 4000)
      ..devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    FakeAccelerometer();
    // The harness' fixed daily TDEE is its last override (no extra ones
    // here); it is replaced by one that this test controls.
    final fixed = account.overrides();
    final overrides = [
      ...fixed.sublist(0, fixed.length - 1),
      goalTdeeOffsetsByDayProvider.overrideWith((ref) async {
        final settings = await ref.watch(calorieGoalControllerProvider.future);
        return GoalTdeeOffsets(settings: settings, byDay: await tdee.load());
      }),
    ];
    final container = account.container = ProviderContainer(
      overrides: overrides,
    );
    addTearDown(container.dispose);
    addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
    // The details are open from the first frame, to see the targets.
    container
      ..listen(diaryBalanceDetailsControllerProvider, (_, _) {})
      ..read(diaryBalanceDetailsControllerProvider.notifier).toggle();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          navigatorKey: account.navigatorKey,
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: DiaryWithEditBar()),
        ),
      ),
    );
    // The sign-in answers in a later frame, as on the phone, where the
    // splash screen covers it. From the first frame with a card on, every
    // frame is recorded.
    for (var i = 0; i < 20; i += 1) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 16));
      final frame = _frameOf(tester, l10n);
      if (frame.hasBudget || frame.failed) {
        frames.add(frame);
        break;
      }
    }
  }

  /// Runs [steps] frames of [step] each; the fakes' streams run in between.
  Future<void> frame({
    int steps = 12,
    Duration step = const Duration(milliseconds: 100),
  }) async {
    for (var i = 0; i < steps; i += 1) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(step);
      frames.add(_frameOf(tester, l10n));
    }
  }

  /// Logs [kcal] more today through the app's entry saver, then runs frames.
  Future<void> eat(double kcal) async {
    final save = account.container.read(calorieEntrySaverProvider);
    await tester.runAsync(() => save(_entry('logged-in-run', kcal)));
    await frame();
  }

  /// Closes the app, as the user does.
  Future<void> close() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await settle(tester);
  }

  Iterable<_Frame> get withBudget => frames.where((f) => f.hasBudget);
}

CalorieEntry _entry(String id, double kcal) {
  final at = DateTime(_today.year, _today.month, _today.day, 13);
  return CalorieEntry.create(
    id: id,
    userId: 'user-1',
    name: 'Essen $id',
    mealType: MealType.dinner,
    consumedAmount: 100,
    consumedUnit: ConsumedUnit.grams,
    per100Kcal: kcal,
    per100Protein: kcal * 0.25 / 4,
    per100Carbs: kcal * 0.5 / 4,
    per100Fat: kcal * 0.25 / 9,
    loggedAt: at,
    createdAt: at,
    updatedAt: at,
  );
}

/// The earlier app run: the daily TDEE loads at once, the day shows its final
/// numbers (300 left, target 1.800) and the phone saves its copy. Returns
/// the macro targets of that day.
Future<Map<DiaryBudgetMacroKind, String>> _earlierRun(
  WidgetTester tester,
  DiaryAcceptanceHarness account,
) async {
  final run = _Start(tester, account, _DailyTdee());
  await run.open();
  await run.frame(steps: 20);
  final last = run.frames.last;
  expect(last.kcal, '300', reason: 'setup: the final day of the earlier run');
  expect(last.total, contains('1.800'), reason: 'setup: the final target');
  expect(last.total, isNot(contains('1.850')), reason: 'setup');
  await run.close();
  return last.targets;
}

/// The kcal eaten at dinner, as the bar of its meal block says.
String _dinnerEaten(WidgetTester tester) => textUnder(
  tester,
  find.byKey(DiaryMealBarKeys.barNumber(MealType.dinner)),
).split(' / ').first;

/// Every frame has a budget (a blank card fails), is one of [kcal], and has
/// the target 1.800 with the macro targets [targets] of that day.
void _expectOnlyFinalTargets(
  _Start start,
  Map<DiaryBudgetMacroKind, String> targets, {
  required Set<String> kcal,
}) {
  var index = 0;
  for (final frame in start.frames) {
    final at = 'frame $index of ${start.frames.length}: $frame';
    index += 1;
    expect(frame.hasBudget, isTrue, reason: 'a blank card, $at');
    // The big number may roll from one value to the next: both are in the
    // tree during the motion, each one counts.
    expect(frame.kcal.split(' '), everyElement(isIn(kcal)), reason: at);
    expect(frame.unit, 'kcal übrig', reason: at);
    expect(frame.total, contains('1.800'), reason: at);
    expect(frame.total, isNot(contains('1.850')), reason: at);
    expect(frame.targets, targets, reason: at);
  }
}

/// The first load attempt of the daily TDEE is still open: [gate] holds it.
_DailyTdee _gated(Completer<Map<String, double>> gate) {
  return _DailyTdee()..load = () => gate.future;
}

void main() {
  testWidgets('K151: the same data as the saved copy: the card keeps 300 and '
      'the target 1.800 through the whole start', (tester) async {
    final account = _account();
    final targets = await _earlierRun(tester, account);
    final gate = Completer<Map<String, double>>();

    final start = _Start(tester, account, _gated(gate));
    await start.open();
    expect(start.frames.first.kcal, '300', reason: 'the first frame');
    // The live day has loaded, the daily TDEE is still loading.
    await start.frame();
    expect(gate.isCompleted, isFalse);
    expect(start.frames.last.kcal, '300', reason: 'before the gate opens');
    // The daily TDEE has loaded.
    gate.complete({localDayKey(_today): _tdeeMove});
    await start.frame();
    await start.frame(steps: 4, step: const Duration(seconds: 1));

    expect(start.frames.last.kcal, '300');
    _expectOnlyFinalTargets(start, targets, kcal: {'300'});
  });

  testWidgets('K151: data changed since the copy: from the saved numbers '
      'straight to the final ones, never a budget from the stored goals', (
    tester,
  ) async {
    final account = _account();
    final targets = await _earlierRun(tester, account);
    // Logged on another phone while this app was closed: 200 kcal more.
    await tester.runAsync(() => account.log.saveEntry(_entry('other', 200)));
    final gate = Completer<Map<String, double>>();

    final start = _Start(tester, account, _gated(gate));
    await start.open();
    expect(start.frames.first.kcal, '300', reason: 'the first frame');
    await start.frame();
    expect(start.frames.last.kcal, '300', reason: 'before the gate opens');
    gate.complete({localDayKey(_today): _tdeeMove});
    await start.frame();
    await start.frame(steps: 4, step: const Duration(seconds: 1));

    expect(start.frames.last.kcal, '100', reason: 'the final budget');
    // 150 would be the budget from the stored goals (1.850 - 1.700).
    _expectOnlyFinalTargets(start, targets, kcal: {'300', '100'});
  });

  testWidgets('K151: no saved copy: the budget from the stored goals while '
      'the daily TDEE loads (E2), then the final one', (tester) async {
    final account = _account();
    final gate = Completer<Map<String, double>>();

    final start = _Start(tester, account, _gated(gate));
    await start.open();
    await start.frame();
    expect(start.frames.last.kcal, '350', reason: 'interim, from stored goals');
    expect(start.frames.last.total, contains('1.850'));
    gate.complete({localDayKey(_today): _tdeeMove});
    await start.frame();
    await start.frame(steps: 4, step: const Duration(seconds: 1));

    expect(start.frames.last.kcal, '300');
    expect(start.frames.last.total, contains('1.800'));
    for (final frame in start.withBudget) {
      expect(
        frame.kcal.split(' '),
        everyElement(isIn({'350', '300'})),
        reason: '$frame',
      );
    }
  });

  testWidgets('K151: logging 200 kcal during the first load attempt: not '
      'lost, never 150', (tester) async {
    final account = _account();
    final targets = await _earlierRun(tester, account);
    final gate = Completer<Map<String, double>>();

    final start = _Start(tester, account, _gated(gate));
    await start.open();
    expect(start.frames.first.kcal, '300', reason: 'the first frame');
    await start.frame();
    await start.eat(200);
    expect(gate.isCompleted, isFalse);
    expect(start.frames.last.kcal, '300', reason: 'before the gate opens');
    gate.complete({localDayKey(_today): _tdeeMove});
    await start.frame();
    await start.frame(steps: 4, step: const Duration(seconds: 1));

    expect(start.frames.last.kcal, '100', reason: 'the entry is not lost');
    // 150 would be the budget from the stored goals (1.850 - 1.700).
    _expectOnlyFinalTargets(start, targets, kcal: {'300', '100'});
  });

  testWidgets('K151/E2/E3: the first attempt of the daily TDEE fails: the '
      'saved numbers hold only until then; a food logged shows at once; '
      'after the last attempt the error; the retry ends at the final '
      'numbers (E4)', (tester) async {
    final account = _account();
    final targets = await _earlierRun(tester, account);
    // The first attempt of the daily TDEE is held, then it fails; the later
    // attempts fail at once.
    final firstAttempt = Completer<void>();
    final tdee = _DailyTdee()
      ..load = () async {
        await firstAttempt.future;
        throw Exception('failed');
      };

    final start = _Start(tester, account, tdee);
    await start.open();
    expect(start.frames.first.kcal, '300', reason: 'the first frame');
    await start.frame();
    expect(start.frames.last.kcal, '300', reason: 'during the first attempt');
    expect(_dinnerEaten(tester), isNot('200'), reason: 'nothing at dinner');
    final holding = start.frames.length;

    // The first attempt fails. The app retries by itself, with growing
    // pauses; soon after the failure, well before the retries end, the live
    // day shows the budget from the stored goals.
    firstAttempt.complete();
    await start.frame(steps: 10, step: const Duration(milliseconds: 500));
    expect(start.frames.length, greaterThan(holding));
    // Saved numbers until the failure; then the big number may roll from 300
    // to 350 (both are in the tree during the motion); then 350 only.
    var phase = 0; // 0 saved, 1 rolling, 2 stored goals
    for (final (index, frame) in start.frames.indexed) {
      final at = 'frame $index: $frame';
      final tokens = frame.kcal.split(' ');
      expect(frame.hasBudget, isTrue, reason: 'a blank card, $at');
      if (tokens.every((t) => t == '300') && phase == 0) {
        expect(frame.total, contains('1.800'), reason: at);
        expect(frame.targets, targets, reason: at);
      } else if (tokens.every((t) => t == '350')) {
        phase = 2;
        expect(frame.total, contains('1.850'), reason: at);
      } else {
        expect(phase, lessThan(2), reason: 'back from the stored goals, $at');
        expect(tokens.toSet(), {'300', '350'}, reason: 'only the roll, $at');
        phase = 1;
      }
    }
    expect(start.frames.last.kcal, '350', reason: 'soon after the failure');
    expect(start.frames.last.total, contains('1.850'));

    // A food logged during the retries shows at once: card and meal list.
    final before = start.frames.length;
    await start.eat(200);
    for (final frame in start.frames.skip(before)) {
      expect(frame.kcal.split(' '), everyElement(isIn({'350', '150'})));
    }
    expect(start.frames.last.kcal, '150', reason: '${start.frames.last}');
    expect(start.frames.last.total, contains('1.850'));
    expect(_dinnerEaten(tester), '200', reason: 'the meal list at dinner');

    // After the last attempt: the error, no budget (E3).
    await start.frame(steps: 260, step: const Duration(milliseconds: 500));
    final last = start.frames.last;
    expect(last.failed, isTrue, reason: 'the error shows: $last');
    expect(last.retryShown, isTrue, reason: 'Erneut versuchen: $last');
    expect(last.hasBudget, isFalse, reason: 'no budget under the error');

    // E4: the data can be loaded again.
    tdee.load = _DailyTdee._loaded;
    await tester.tap(find.byKey(DiaryBalanceCardKeys.retryButton));
    await start.frame();
    await start.frame(steps: 4, step: const Duration(seconds: 1));
    final after = start.frames.last;
    expect(after.failed, isFalse, reason: '$after');
    expect(after.kcal, '100', reason: '$after');
    expect(after.total, contains('1.800'), reason: '$after');
    expect(after.targets, targets, reason: '$after');
  });
}
