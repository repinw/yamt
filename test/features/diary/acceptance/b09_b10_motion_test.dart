// B9 and B10 of lib/features/diary/CRITERIA.md (#1006): soft motion on the
// budget card, and "Bewegung reduzieren" turning it off. How the motion
// feels, its small overshoot and that it reads as calm are "Phone only";
// these tests check that there is a motion at all (a frame between the old
// and the new state) and that without it the new state shows in the next
// frame.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/domain/diary_day_type.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';

import 'acceptance_harness.dart';

final DateTime _today = runDay(3);

DiaryAcceptanceHarness _account() => DiaryAcceptanceHarness(
  now: morningOf(_today),
  goalKcal: 2098,
  eaten: {_today: 1198},
);

Finder get _card => find.byKey(DiaryBudgetCardKeys.card);
Finder get _details => find.byKey(DiaryBudgetCardKeys.detailsChip);
Finder get _arrow => find.byKey(BudgetCardKeys.detailsArrow);
Finder get _training =>
    find.byKey(DiaryBudgetCardKeys.dayTypeButton(DiaryDayType.training));
Finder get _trainingWord =>
    find.byKey(BudgetCardKeys.dayTypeWord(DiaryDayType.training));

double _height(WidgetTester tester) => globalRect(tester, _card).height;

/// The widths of the eaten part of the kcal bar and of the three macro bars.
List<double> _eatenWidths(WidgetTester tester) => [
  globalRect(tester, find.byKey(BudgetCardKeys.kcalBarEaten)).width,
  for (final kind in DiaryBudgetMacroKind.values)
    globalRect(tester, find.byKey(BudgetCardKeys.macroBarEaten(kind))).width,
];

void _reduceMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const _ReducedMotion();
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

class _ReducedMotion extends FakeAccessibilityFeatures {
  const new();

  @override
  bool get disableAnimations => true;
}

/// Eats 600 kcal more and pumps frames of [step] until a bar has moved;
/// returns the widths of the first frame in which one did.
Future<List<double>> _firstMovedWidths(
  WidgetTester tester,
  DiaryAcceptanceHarness harness, {
  required Duration step,
}) async {
  final before = _eatenWidths(tester);
  await harness.eatWithoutSettling(tester, _today, 600);
  for (var i = 0; i < 40; i += 1) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(step);
    final now = _eatenWidths(tester);
    for (var index = 0; index < now.length; index += 1) {
      if ((now[index] - before[index]).abs() > 0.01) return now;
    }
  }
  fail('no bar moved after 600 kcal were eaten');
}

final Finder _detailsCircle = find.byKey(DiaryBudgetCardKeys.detailsCircle);

void main() {
  group('B9: motion', () {
    testWidgets('B9: opening the details grows the card softly and turns '
        'the arrow', (tester) async {
      await _account().pumpDiary(tester);
      final before = _height(tester);

      await tester.tap(_details);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final mid = _height(tester);
      final turn = arrowTurn(tester, _arrow);
      await settle(tester);
      final after = _height(tester);

      expect(mid, greaterThan(before), reason: 'it has started to grow');
      expect(mid, lessThan(after), reason: 'and is not at its full height yet');
      expect(turn, greaterThan(0), reason: 'the arrow has started to turn');
      expect(turn, lessThan(1), reason: 'and is not turned yet');
      expect(arrowTurn(tester, _arrow), closeTo(1, 0.02));
    });

    testWidgets('B9: closing shrinks the card softly', (tester) async {
      await _account().pumpDiary(tester);
      await toggleDetails(tester);
      final before = _height(tester);

      await tester.tap(_details);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final mid = _height(tester);
      await settle(tester);
      final after = _height(tester);

      expect(mid, lessThan(before));
      expect(mid, greaterThan(after));
    });

    testWidgets('B9: the extra lines spring in: right after opening they '
        'are not fully there yet', (tester) async {
      await _account().pumpDiary(tester);

      await tester.tap(_details);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 30));

      expect(
        effectiveOpacity(tester, find.byKey(DiaryBudgetCardKeys.ledger)),
        lessThan(1),
      );
      await settle(tester);
      expect(
        effectiveOpacity(tester, find.byKey(DiaryBudgetCardKeys.ledger)),
        1,
      );
    });

    testWidgets('B9: adding an entry: every kcal and macro bar glides to its '
        'new value', (tester) async {
      final harness = _account();
      await harness.pumpDiary(tester);
      final before = _eatenWidths(tester);

      final first = await _firstMovedWidths(
        tester,
        harness,
        step: const Duration(milliseconds: 16),
      );
      await settle(tester);
      final after = _eatenWidths(tester);

      for (var i = 0; i < before.length; i += 1) {
        expect(after[i], greaterThan(before[i]), reason: 'bar $i grew');
        expect(
          first[i],
          lessThan(after[i] - 0.5),
          reason: 'bar $i is on its way, not at its new value yet',
        );
      }
    });

    testWidgets('B9: tapping "Training": the word on the button springs '
        'open', (tester) async {
      await _account().pumpDiary(tester);
      expect(_trainingWord, findsNothing, reason: 'no word before the tap');

      await tester.tap(_training);
      double? first;
      for (var i = 0; i < 40 && first == null; i += 1) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump(const Duration(milliseconds: 16));
        if (_trainingWord.evaluate().isNotEmpty) {
          first = globalRect(tester, _trainingWord).width;
        }
      }
      await settle(tester);

      expect(first, isNotNull, reason: 'the word shows');
      expect(
        first,
        lessThan(globalRect(tester, _trainingWord).width - 0.5),
        reason: 'it opens, it does not appear at full width',
      );
    });

    for (final (name, key, what) in [
      ('Details', DiaryBudgetCardKeys.detailsChip, _detailsCircle),
      ('Nach Plan', DiaryBudgetCardKeys.afterPlanChip, find.text('Nach Plan')),
    ]) {
      testWidgets('B9: the button "$name" gives slightly while pressed', (
        tester,
      ) async {
        await DiaryAcceptanceHarness(
          now: morningOf(_today),
          goalKcal: 2098,
          eaten: {_today: 1198},
          planned: {_today: 630},
        ).pumpDiary(tester);
        final word = find.descendant(of: find.byKey(key), matching: what);
        expect(scaleOf(tester, word), closeTo(1, 0.001));

        final gesture = await tester.startGesture(
          tester.getCenter(find.byKey(key)),
        );
        await tester.pump(const Duration(milliseconds: 200));

        expect(scaleOf(tester, word), lessThan(0.999));

        await gesture.cancel();
        await settle(tester);
        expect(scaleOf(tester, word), closeTo(1, 0.001));
      });
    }
  });

  group('B10: "Bewegung reduzieren"', () {
    testWidgets('B10: opening the details: the next frame shows the full '
        'card, every line and the turned arrow', (tester) async {
      _reduceMotion(tester);
      await _account().pumpDiary(tester);
      await tester.tap(_details);
      await tester.pump();

      final next = _height(tester);
      expect(find.byKey(DiaryBudgetCardKeys.kcalTotal), findsOneWidget);
      expect(
        effectiveOpacity(tester, find.byKey(DiaryBudgetCardKeys.ledger)),
        1,
      );
      expect(arrowTurn(tester, _arrow), closeTo(1, 0.02));
      await settle(tester);
      expect(next, closeTo(_height(tester), 0.5));
    });

    testWidgets('B10: closing: the next frame shows the closed card and '
        'the arrow down', (tester) async {
      _reduceMotion(tester);
      await _account().pumpDiary(tester);
      await toggleDetails(tester);
      await tester.tap(_details);
      await tester.pump();

      final next = _height(tester);
      expect(find.byKey(DiaryBudgetCardKeys.ledger), findsNothing);
      expect(arrowTurn(tester, _arrow), closeTo(0, 0.02));
      await settle(tester);
      expect(next, closeTo(_height(tester), 0.5));
    });

    testWidgets('B10: adding an entry: the next frame that shows it has '
        'every bar at its new value', (tester) async {
      _reduceMotion(tester);
      final harness = _account();
      await harness.pumpDiary(tester);

      final first = await _firstMovedWidths(
        tester,
        harness,
        step: Duration.zero,
      );
      await settle(tester);
      final after = _eatenWidths(tester);

      for (var i = 0; i < after.length; i += 1) {
        expect(first[i], closeTo(after[i], 0.5), reason: 'bar $i');
      }
    });

    testWidgets('B10: tapping "Training": the word shows at full width in '
        'the first frame', (tester) async {
      _reduceMotion(tester);
      await _account().pumpDiary(tester);

      await tester.tap(_training);
      double? first;
      for (var i = 0; i < 40 && first == null; i += 1) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump();
        if (_trainingWord.evaluate().isNotEmpty) {
          first = globalRect(tester, _trainingWord).width;
        }
      }
      await settle(tester);

      expect(first, isNotNull);
      expect(first, closeTo(globalRect(tester, _trainingWord).width, 0.5));
    });

    testWidgets('B10: no button shrinks while pressed', (tester) async {
      _reduceMotion(tester);
      await _account().pumpDiary(tester);
      final word = find.descendant(of: _details, matching: _detailsCircle);

      final gesture = await tester.startGesture(tester.getCenter(_details));
      await tester.pump(const Duration(milliseconds: 200));

      expect(scaleOf(tester, word), closeTo(1, 0.001));
      await gesture.cancel();
    });
  });
}
