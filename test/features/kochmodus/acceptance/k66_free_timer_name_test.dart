import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/kochmodus/application/cook_timer_alarms.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_cook_list.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_timer_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_view_switch.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_voice_bar.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'kochen_harness.dart';
import 'recipe_step_acceptance_harness.dart';

// K66: a free timer is named after its step: "Schritt 1", then "Schritt 1 · 2"
// while one of that step runs; in "Zutaten" after the step the bar marks;
// the phone notification carries the same name.
const _freeTimer = Key('kochmodus-free-timer');

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> startFree(WidgetTester tester) async {
    await tester.tap(find.byKey(_freeTimer));
    await harness.idle(tester);
    await tester.tap(find.byKey(KochmodusTimerSheet.choiceKey(0)));
    await harness.idle(tester);
  }

  Future<List<String>> names(WidgetTester tester) async => [
    for (final timer in (await stored(tester, harness)).timers) timer.label,
  ];

  testWidgets('K66: on step 1 the free timer is "Schritt 1"', (tester) async {
    await openExample(tester, harness);

    await startFree(tester);

    expect(await names(tester), ['Schritt 1']);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('K66: a second one on step 1 while the first runs is '
      '"Schritt 1 · 2"', (tester) async {
    await openExample(tester, harness);

    await startFree(tester);
    await startFree(tester);

    expect(await names(tester), ['Schritt 1', 'Schritt 1 · 2']);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('K66: a free timer while "2 Min starten" of the step runs is '
      '"Schritt 4 · 2"', (tester) async {
    await openExample(tester, harness, at: 3);
    await tapText(tester, harness, '2 Min starten');
    expect(await names(tester), ['Schritt 4']);

    await startFree(tester);

    expect(await names(tester), ['Schritt 4', 'Schritt 4 · 2']);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('K66: a free timer on step 4 first is "Schritt 4 · 2", the own '
      'time of the step keeps "Schritt 4", both count', (tester) async {
    await openExample(tester, harness, at: 3);

    await startFree(tester);
    expect(await names(tester), ['Schritt 4 · 2']);
    await tapText(tester, harness, '2 Min starten');

    expect(await names(tester), ['Schritt 4 · 2', 'Schritt 4']);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('K66: a double tap on "2 Min starten" still starts one timer', (
    tester,
  ) async {
    await openExample(tester, harness, at: 3);

    await tester.tap(find.text('2 Min starten'));
    await tester.tap(find.text('2 Min starten'), warnIfMissed: false);
    await harness.idle(tester);

    expect(await names(tester), ['Schritt 4']);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('K66: "Timer" under "Zutaten" on step 4, which has its own '
      'time, is "Schritt 4 · 2"', (tester) async {
    await openExample(tester, harness, at: 3);
    await tester.tap(find.byKey(KochmodusViewSwitch.ingredientsKey));
    await harness.idle(tester);

    await tester.tap(find.byKey(KochmodusCookList.timerKey));
    await harness.idle(tester);
    await tester.tap(find.byKey(KochmodusTimerSheet.choiceKey(0)));
    await harness.idle(tester);

    expect(await names(tester), ['Schritt 4 · 2']);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('K66: the cooking list without the guide stays "Timer 1", '
      '"Timer 2"', (tester) async {
    await openExample(tester, harness, withGuide: false);

    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byKey(KochmodusCookList.timerKey));
      await harness.idle(tester);
      await tester.tap(find.byKey(KochmodusTimerSheet.choiceKey(0)));
      await harness.idle(tester);
    }

    expect(await names(tester), ['Timer 1', 'Timer 2']);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  Future<void> speak(WidgetTester tester, String words) async {
    await tester.tap(find.byKey(KochmodusVoiceBar.speakKey));
    await harness.idle(tester);
    harness.voice.say(words);
    await harness.idle(tester);
  }

  testWidgets('K66: a spoken timer on step 4, which has its own time, is '
      '"Schritt 4 · 2"', (tester) async {
    await openExample(tester, harness, at: 3);

    await speak(tester, 'Timer 5 Minuten');

    expect(await names(tester), ['Schritt 4 · 2']);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('K66: a spoken timer on step 1 is "Schritt 1", a second one '
      '"Schritt 1 · 2"', (tester) async {
    await openExample(tester, harness);

    await speak(tester, 'Timer 5 Minuten');
    await speak(tester, 'Timer 7 Minuten');

    expect(await names(tester), ['Schritt 1', 'Schritt 1 · 2']);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('K66: the notification of a free timer carries its name', (
    tester,
  ) async {
    // The whole app, so the timer alarms listen; it speaks English here.
    final recipe = kochenRecipe();
    harness.utensils.utensils = [utensil('pan', 'Große Pfanne', weight: 1077)];
    addRecipe(harness, recipe);
    await harness.stock(tester, noodleStock());
    final run = kochenRun(recipe);
    await harness.store(tester, run);
    await harness.pumpApp(
      tester,
      initialLocation: AppRoutes.homeCookRunPath(run.id),
    );
    await harness.idle(tester);

    await startFree(tester);

    final l10n = harness.l10n(tester);
    final timer = (await stored(tester, harness)).timers.single;
    expect(timer.label, l10n.kochmodusGuideTimerLabel(1));
    final scheduled =
        harness.notifications.scheduled[cookTimerNotificationId(timer.id)];
    expect(scheduled, isNotNull, reason: 'the timer is scheduled');
    expect(scheduled!.title, l10n.kochmodusTimerAlarmTitle(timer.label));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
