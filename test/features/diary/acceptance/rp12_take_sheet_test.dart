// RP12 (the sheet): ticking off a linked plan of a cooking with several meals
// or a meal in pieces asks "Wie viel hast du genommen?". Thursday 2026-12-24
// is today and the plan is for Thursday. Not covered: light and dark, text
// size 2.0 (phone only), closing by scrim and dragging (one way, back, is
// tested), the stock question when the entry is deleted later.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_plan_meal_sheet.dart';

import '../../cookbook_new/acceptance/acceptance_harness.dart';
import '../../cookbook_new/acceptance/recipe_plan_harness.dart';

const _nudeln = Pot('nudeln', 4, 1800, fat: 80, carbs: 200, protein: 60);
const _sosse = Pot('sosse', 4, 1000, fat: 40, carbs: 100, protein: 20);

Future<(PlanWorld, String)> _ticked(
  WidgetTester tester,
  List<Pot> pots, {
  int runPortions = 4,
  MealType? meal = MealType.dinner,
}) async {
  final world = await PlanWorld.open(tester);
  await world.start(tester);
  final id = (await world.planOnPage(tester, [24], meal: meal)).single;
  await world.cook(tester, pots: pots, runPortions: runPortions);
  await world.openDiaryOn(tester, 24);
  await world.tickOff(tester, id);
  return (world, id);
}

String _amount(WidgetTester tester, String mealId) => tester
    .widget<TextField>(find.byKey(PlanKeys.takeAmount(mealId)))
    .controller!
    .text;

Future<void> _enter(
  WidgetTester tester,
  PlanWorld world,
  String mealId,
  String amount,
) async {
  await tester.enterText(find.byKey(PlanKeys.takeAmount(mealId)), amount);
  await world.app.settle(tester);
}

void main() {
  testWidgets('GP8: a plan without a meal asks first for the meal, then how '
      'much was taken', (tester) async {
    final (world, _) = await _ticked(tester, [_nudeln, _sosse], meal: null);
    expect(find.byType(DiaryPlanMealSheet), findsOneWidget);
    expect(find.byKey(PlanKeys.takeSheet), findsNothing);
    await tester.tap(find.byKey(DiaryPlanMealSheet.mealKey(MealType.lunch)));
    await world.app.settle(tester);
    expect(find.byType(DiaryPlanMealSheet), findsNothing);
    expect(find.byKey(PlanKeys.takeSheet), findsOneWidget);
  });

  testWidgets('RP12: Nudeln and Soße are listed with 0, "Eintragen" waits', (
    tester,
  ) async {
    final (world, _) = await _ticked(tester, [_nudeln, _sosse]);
    final meals = [
      for (final m in ['nudeln', 'sosse']) await _mealOf(world, m),
    ];

    expect(find.byKey(PlanKeys.takeSheet), findsOneWidget);
    expect(find.text('Wie viel hast du genommen?'), findsOneWidget);
    for (final meal in meals) {
      expect(find.byKey(PlanKeys.takeRow(meal)), findsOneWidget);
      expect(_amount(tester, meal), '0');
      expect(
        find.descendant(
          of: find.byKey(PlanKeys.takeRow(meal)),
          matching: find.textContaining('Portionen'),
        ),
        findsOneWidget,
      );
    }
    expect(isEnabled(tester, 'Eintragen'), isFalse);
  });

  testWidgets('RP12: 1 Portion Nudeln and 1 Soße: the entry holds exactly '
      'those values and takes exactly those portions', (tester) async {
    final (world, id) = await _ticked(tester, [_nudeln, _sosse]);
    final nudeln = await _mealOf(world, 'nudeln');
    final sosse = await _mealOf(world, 'sosse');

    await _enter(tester, world, nudeln, '1');
    await _enter(tester, world, sosse, '1');
    expect(isEnabled(tester, 'Eintragen'), isTrue);
    // 450 + 250 kcal of one portion each.
    expect(
      find.descendant(
        of: find.byKey(PlanKeys.takeValues),
        matching: textWithKcal('700 kcal'),
      ),
      findsOneWidget,
    );
    await world.app.tapText(tester, 'Eintragen');

    expect((await world.eaten(24)).single.totalKcal, 700);
    expect((await world.meal(nudeln))!.remainingPortions, 3);
    expect((await world.meal(sosse))!.remainingPortions, 3);

    await world.app.tapText(tester, 'Rückgängig');

    expect(await world.eaten(24), isEmpty);
    expect((await world.plan(id)).linkedMealId, isNotNull);
    expect((await world.meal(nudeln))!.remainingPortions, 4);
    expect((await world.meal(sosse))!.remainingPortions, 4);
  });

  testWidgets('RP12: an amount above what is left cannot be chosen', (
    tester,
  ) async {
    final (world, _) = await _ticked(tester, [_nudeln, _sosse]);
    final sosse = await _mealOf(world, 'sosse');

    await _enter(tester, world, sosse, '9');

    expect(int.tryParse(_amount(tester, sosse)) ?? 0, lessThanOrEqualTo(4));
  });

  final closings = <String, Future<void> Function(WidgetTester)>{
    'the X': (tester) async {
      await tester.tap(find.byKey(AppSheet.closeKey));
    },
    'system back': (tester) async {
      await tester.binding.handlePopRoute();
    },
    'a drag down': (tester) async {
      await tester.drag(find.byKey(AppSheet.handleKey), const Offset(0, 900));
    },
  };
  for (final MapEntry(key: how, value: close) in closings.entries) {
    testWidgets('RP12: closing the sheet with $how leaves the plan linked and '
        'takes nothing', (tester) async {
      final (world, id) = await _ticked(tester, [_nudeln, _sosse]);
      final nudeln = await _mealOf(world, 'nudeln');

      await close(tester);
      await world.app.settle(tester);

      expect(find.byKey(PlanKeys.takeSheet), findsNothing);
      expect((await world.plan(id)).linkedMealId, isNotNull);
      expect((await world.meal(nudeln))!.remainingPortions, 4);
      expect(await world.eaten(24), isEmpty);
    });
  }

  testWidgets('RP12: Frikadellen, 12 pieces left: prefilled with 3 Stück', (
    tester,
  ) async {
    final (world, _) = await _ticked(tester, [_pieces(12)]);
    final meal = await _mealOf(world, 'frikadellen');

    expect(_amount(tester, meal), '3');
    expect(
      find.descendant(
        of: find.byKey(PlanKeys.takeRow(meal)),
        matching: find.textContaining('Stück'),
      ),
      findsOneWidget,
    );
    expect(isEnabled(tester, 'Eintragen'), isTrue);
  });

  testWidgets('RP12: Frikadellen, 2 pieces left: prefilled with 2, no more '
      'than is left', (tester) async {
    final (world, _) = await _ticked(tester, [_pieces(2)]);

    expect(_amount(tester, await _mealOf(world, 'frikadellen')), '2');
  });

  testWidgets('RP12: Nudeln eaten up: only Soße is listed, 0', (tester) async {
    final (world, _) = await _ticked(tester, [
      const Pot('nudeln', 4, 1800, left: 0),
      _sosse,
    ]);

    expect(
      find.byKey(PlanKeys.takeRow(await _mealOf(world, 'sosse'))),
      findsOneWidget,
    );
    expect(find.textContaining('Nudeln'), findsNothing);
    expect(isEnabled(tester, 'Eintragen'), isFalse);
  });

  testWidgets('RP12: Chili in two pots of 4 cooked for 8: both pots, 0 each', (
    tester,
  ) async {
    final (world, _) = await _ticked(tester, const [
      Pot('a', 4, 1600),
      Pot('b', 4, 1600),
    ], runPortions: 8);

    for (final pot in ['a', 'b']) {
      expect(_amount(tester, await _mealOf(world, pot)), '0');
    }
    expect(isEnabled(tester, 'Eintragen'), isFalse);
  });
}

Pot _pieces(int left) =>
    Pot('frikadellen', 12, 2400, inPieces: true, left: left);

/// The id of the meal of the pot [pot] of the one cooking of the test: the
/// meals are named after their pot, so the only meal that ends with it.
Future<String> _mealOf(PlanWorld world, String pot) async {
  final ids = await world.mealIds();
  return ids.singleWhere((id) => id.endsWith('-$pot'));
}
