// P1: "Planen" opens the eat page's sheet "Für welche Tage?" with the meal
// choice. Today is Wednesday 2026-12-23, 18:30.
//
// Red for the right reason today: "Planen" opens an own sheet "Shakshuka
// planen" with seven day chips, a picture and a value line; there is no
// sheet "Für welche Tage?" with 14 days.
import 'dart:ui' show Tristate;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/widgets/app_sheet.dart';

import '../../../helpers/kcal_bar_handles.dart';
import 'acceptance_harness.dart';
import 'list_harness.dart';
import 'recipe_plan_harness.dart';

Future<PlanWorld> _opened(
  WidgetTester tester, {
  bool viaLongPress = false,
}) async {
  final world = await PlanWorld.open(tester);
  world.now = DateTime(2026, 12, 23, 18, 30);
  await world.start(tester);
  if (viaLongPress) {
    await tester.longPress(find.byKey(ListKeys.row('shakshuka')));
    await world.app.settle(tester);
    await world.app.tapText(tester, 'Planen');
  } else {
    await world.app.openRecipe(tester, 'shakshuka');
    await world.openSheet(tester);
  }
  return world;
}

Future<void> _pick(WidgetTester tester, PlanWorld world, Key day) async {
  await tester.tap(find.byKey(day));
  await world.app.settle(tester);
}

Finder _inSheet(Finder finder) =>
    find.descendant(of: PlanKeys.sheet, matching: finder);

bool _picked(WidgetTester tester, MealType type) =>
    tester
        .getSemantics(find.byKey(PlanKeys.meal(type)))
        .flagsCollection
        .isSelected ==
    Tristate.isTrue;

void main() {
  for (final viaLongPress in [false, true]) {
    final way = viaLongPress
        ? 'long press on its row'
        : '"Planen" on the photo';

    testWidgets('P1: $way opens the sheet of the eat page with the name and '
        '14 days, no day picked', (tester) async {
      final world = await _opened(tester, viaLongPress: viaLongPress);

      expect(PlanKeys.sheet, findsOneWidget);
      expect(find.text('Für welche Tage?'), findsOneWidget);
      expect(_inSheet(find.text('Shakshuka')), findsOneWidget);
      expect(_inSheet(find.text('Nächste 14 Tage')), findsOneWidget);
      for (var i = 0; i < 14; i++) {
        final day = DateTime(2026, 12, 23 + i);
        expect(
          find.byKey(PlanKeys.sheetDay(day)),
          findsOneWidget,
          reason: 'the cell of $day',
        );
      }
      expect(
        find.byKey(PlanKeys.sheetDay(DateTime(2027, 1, 6))),
        findsNothing,
        reason: 'only 14 days',
      );
      expect(isEnabled(tester, 'Tage wählen'), isFalse);
      expect(world.now, DateTime(2026, 12, 23, 18, 30));
    });
  }

  testWidgets('P1: the sheet offers the four meals; the one of the time of '
      'day is picked (18:30: "Abendessen"); I can pick another', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final world = await _opened(tester);

    for (final meal in ['Frühstück', 'Mittagessen', 'Abendessen', 'Snack']) {
      expect(_inSheet(find.text(meal)), findsOneWidget, reason: 'meal $meal');
    }
    for (final type in MealType.values) {
      if (type == MealType.dinner) continue;
      expect(_picked(tester, type), isFalse, reason: '${type.name} not picked');
    }
    expect(_picked(tester, MealType.dinner), isTrue);

    await tester.tap(find.byKey(PlanKeys.meal(MealType.lunch)));
    await world.app.settle(tester);

    expect(_picked(tester, MealType.lunch), isTrue);
    expect(_picked(tester, MealType.dinner), isFalse, reason: 'exactly one');
    handle.dispose();
  });

  testWidgets('P1: the button follows the days picked', (tester) async {
    final world = await _opened(tester);

    await _pick(tester, world, PlanKeys.day(23));
    expect(isEnabled(tester, '1 Tag planen'), isTrue);
    await _pick(tester, world, PlanKeys.day(23));
    expect(isEnabled(tester, 'Tage wählen'), isFalse);
    await _pick(tester, world, PlanKeys.day(24));
    await _pick(tester, world, PlanKeys.day(26));
    expect(isEnabled(tester, '2 Tage planen'), isTrue);
    for (final day in [23, 25, 27, 28, 29, 30, 31]) {
      await _pick(tester, world, PlanKeys.day(day));
    }
    for (var day = 1; day <= 5; day++) {
      await _pick(tester, world, PlanKeys.januaryDay(day));
    }
    expect(isEnabled(tester, '14 Tage planen'), isTrue);
  });

  testWidgets('P1: the sheet shows no recipe picture, no kcal or macros and '
      'no line "1 Portion, …"; no sheet "Shakshuka planen"', (tester) async {
    await _opened(tester);

    expect(find.text('Shakshuka planen'), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('recipe-plan-picture')),
      findsNothing,
    );
    expect(_inSheet(find.textContaining('Portion')), findsNothing);
    expect(_inSheet(find.textContaining('kcal')), findsNothing);
    expect(_inSheet(find.textContaining('geschätzt')), findsNothing);
    expect(_inSheet(find.byType(Image)), findsNothing);
  });

  for (final way in [
    'the X',
    'a tap beside the sheet',
    'back',
    'dragging it down',
  ]) {
    testWidgets('P1: closing the sheet by $way plans nothing and leaves the '
        'recipe page as it was', (tester) async {
      final world = await _opened(tester);
      await _pick(tester, world, PlanKeys.day(24));

      switch (way) {
        case 'the X':
          await tester.tap(find.byKey(AppSheet.closeKey));
        case 'a tap beside the sheet':
          await tester.tapAt(const Offset(10, 10));
        case 'back':
          await tester.binding.handlePopRoute();
        default:
          await tester.drag(
            find.text('Für welche Tage?'),
            const Offset(0, 1500),
          );
      }
      await world.app.settle(tester);

      expect(PlanKeys.sheet, findsNothing);
      expect(find.byKey(PlanKeys.planButton), findsOneWidget);
      expect(await world.plans(), isEmpty);
    });
  }

  testWidgets('B54: the sheet "Für welche Tage?" has no kcal bar', (
    tester,
  ) async {
    await _opened(tester);

    expect(kcalBarsIn(PlanKeys.sheet), findsNothing);
  });
}
