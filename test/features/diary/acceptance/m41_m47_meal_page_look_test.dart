// M41 to M47 of lib/features/diary/CRITERIA.md (#1015 step 2): the look of the
// meal page that the phone prototype had and the user accepted: kcal line and
// thin bar, macro tiles with words, one segmented control, "Alle essen" as a
// text button, the plus before "Hinzufügen", the empty text, the headings.
//
// Not tested here: the English words of M42 (the harness runs German), the
// "–" of an unknown macro (no entry of the fakes lacks a macro, see the
// report), and the phone-only parts (size and weight of the big number, how
// thin the bar looks).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart'
    show DiaryBudgetMacroKind;
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_label_table.dart';

import 'acceptance_harness.dart';
import 'meal_views_harness.dart';
import 'tile_edit_harness.dart';

Finder _tile(DiaryBudgetMacroKind kind) =>
    find.byKey(MealPageKeys.macroTile(kind));

Future<DiaryAcceptanceHarness> _pumpPage(
  WidgetTester tester, {
  List<CalorieEntry> eaten = const [],
  List<CalorieEntry> planned = const [],
  String meal = 'lunch',
  bool pause = false,
  String shares = '20,50,20,10',
}) async {
  final harness = await mealDay(
    eaten: eaten,
    planned: planned,
    view: FoodListView.bars,
    pauseToday: pause,
    shares: shares,
  );
  await harness.pumpHome(tester, location: AppRoutes.homeDiaryMealPath(meal));
  expect(find.byKey(MealPageKeys.page), findsOneWidget, reason: 'setup');
  return harness;
}

String _text(WidgetTester tester, Key key) {
  final finder = find.byKey(key);
  expect(finder, findsOneWidget, reason: '$key is on the page');
  final text = tester.widget<Text>(
    find.descendant(of: finder, matching: find.byType(Text), matchRoot: true),
  );
  return (text.data ?? text.textSpan?.toPlainText() ?? '')
      .replaceAll('\u00A0', ' ')
      .trim();
}

Color? _colorOf(WidgetTester tester, Key key) {
  final paragraph = tester.widget<RichText>(
    find.descendant(
      of: find.byKey(key),
      matching: find.byType(RichText),
      matchRoot: true,
    ),
  );
  return paragraph.text.style?.color;
}

bool _isOrange(Color color) {
  final hsl = HSLColor.fromColor(color);
  return hsl.hue >= 15 && hsl.hue <= 45 && hsl.saturation >= 0.6;
}

Rect _rect(WidgetTester tester, Key key) =>
    tester.getRect(find.byKey(key).first);

void main() {
  group('M41', () {
    final eaten300 = [food('e1', 'Putenbrust', MealType.lunch, kcal: 300)];
    final planned200 = [food('p1', 'Skyr', MealType.lunch, kcal: 200)];

    testWidgets('M41: 300 eaten, target 730, 200 planned: "300", '
        '"/ 730 kcal" and "+200 geplant" in one line above the macro tiles', (
      tester,
    ) async {
      await _pumpPage(tester, eaten: eaten300, planned: planned200);

      expect(_text(tester, MealPageKeys.kcalNumber), '300');
      expect(_text(tester, MealPageKeys.kcalTarget), '/ 730 kcal');
      expect(_text(tester, MealPageKeys.kcalPlanned), '+200 geplant');
      final line = _rect(tester, MealPageKeys.kcalLine);
      final number = _rect(tester, MealPageKeys.kcalNumber);
      final target = _rect(tester, MealPageKeys.kcalTarget);
      final planned = _rect(tester, MealPageKeys.kcalPlanned);
      expect(number.left, lessThan(target.left), reason: 'number, then target');
      expect(planned.left, greaterThan(target.right), reason: 'plan on right');
      expect(
        planned.right,
        greaterThan(line.center.dx),
        reason: '"+200 geplant" stands at the right end',
      );
      expect(
        (number.center.dy - planned.center.dy).abs(),
        lessThan(number.height),
        reason: 'one line',
      );
      expect(
        _rect(tester, MealPageKeys.kcalBar).bottom,
        lessThanOrEqualTo(
          _rect(
            tester,
            MealPageKeys.macroTile(DiaryBudgetMacroKind.protein),
          ).top,
        ),
        reason: 'line and bar stand above the macro tiles',
      );
    });

    testWidgets('M41: the big number is the eaten kcal on both sides of the '
        'switch', (tester) async {
      await _pumpPage(tester, eaten: eaten300, planned: planned200);

      for (final side in [
        MealPageKeys.switchWithPlanned,
        MealPageKeys.switchEaten,
      ]) {
        await tester.tap(find.byKey(side));
        await settle(tester);
        expect(_text(tester, MealPageKeys.kcalNumber), '300');
      }
    });

    testWidgets('M41: nothing planned: no "+N geplant"', (tester) async {
      await _pumpPage(tester, eaten: eaten300);

      expect(_text(tester, MealPageKeys.kcalNumber), '300');
      expect(find.byKey(MealPageKeys.kcalPlanned), findsNothing);
      expect(find.textContaining('geplant'), findsNothing);
    });

    testWidgets('M41: the thin bar has the parts of the bar in the diary: '
        'eaten and planned on the scale of the target', (tester) async {
      await _pumpPage(tester, eaten: eaten300, planned: planned200);

      final bar = _rect(tester, MealPageKeys.kcalBar);
      final eaten = _rect(tester, MealPageKeys.kcalBarEaten);
      final planned = _rect(tester, MealPageKeys.kcalBarPlanned);
      expect(bar.height, lessThanOrEqualTo(14), reason: 'a thin bar');
      expect(
        find.descendant(
          of: find.byKey(MealPageKeys.kcalBar),
          matching: find.byType(Text),
        ),
        findsNothing,
        reason: 'no numbers in the bar',
      );
      expect(eaten.width / bar.width, closeTo(300 / 730, 0.04));
      expect(planned.width / bar.width, closeTo(200 / 730, 0.04));
      expect(find.byKey(MealPageKeys.kcalBarOver), findsNothing);
    });

    testWidgets('M41: 900 eaten, target 730: the number shows in the '
        '"drüber" colour and the bar has a "drüber" part', (tester) async {
      await _pumpPage(
        tester,
        eaten: [food('e1', 'Viel', MealType.lunch, kcal: 900)],
      );

      expect(_text(tester, MealPageKeys.kcalNumber), '900');
      expect(_text(tester, MealPageKeys.kcalTarget), '/ 730 kcal');
      expect(
        _isOrange(_colorOf(tester, MealPageKeys.kcalNumber)!),
        isTrue,
        reason: 'the number is in the "drüber" colour',
      );
      expect(
        fillColorOf(tester, find.byKey(MealPageKeys.kcalBarOver)),
        isNotNull,
      );
      expect(_rect(tester, MealPageKeys.kcalBarOver).width, greaterThan(0));
    });

    testWidgets('M41: 400 eaten, 700 planned, target 730: the thin bar has '
        'the parts of M10: green to 400, plan colour to the target, orange '
        'above', (tester) async {
      await _pumpPage(
        tester,
        eaten: [food('e1', 'Essen', MealType.lunch, kcal: 400)],
        planned: [food('p1', 'Skyr', MealType.lunch, kcal: 700)],
      );

      final bar = _rect(tester, MealPageKeys.kcalBar);
      final eaten = _rect(tester, MealPageKeys.kcalBarEaten);
      final planned = _rect(tester, MealPageKeys.kcalBarPlanned);
      final over = _rect(tester, MealPageKeys.kcalBarOver);
      expect(eaten.width / bar.width, closeTo(400 / 1100, 0.04));
      expect(planned.width / bar.width, closeTo(330 / 1100, 0.04));
      expect(over.width / bar.width, closeTo(370 / 1100, 0.04));
      expect(
        _isOrange(fillColorOf(tester, find.byKey(MealPageKeys.kcalBarOver))!),
        isTrue,
        reason: 'everything above the target is orange, also when planned',
      );
    });

    testWidgets('M41: 300 eaten, target 730: the number is not in the '
        '"drüber" colour', (tester) async {
      await _pumpPage(tester, eaten: eaten300);

      expect(_isOrange(_colorOf(tester, MealPageKeys.kcalNumber)!), isFalse);
    });

    testWidgets('M41: no target (pause day), 400 eaten: "400" and "kcal", no '
        'filled part', (tester) async {
      await _pumpPage(
        tester,
        pause: true,
        eaten: [food('e1', 'Essen', MealType.lunch, kcal: 400)],
        planned: planned200,
      );

      expect(_text(tester, MealPageKeys.kcalNumber), '400');
      expect(_text(tester, MealPageKeys.kcalTarget), 'kcal');
      expect(_text(tester, MealPageKeys.kcalPlanned), '+200 geplant');
      final eaten = find.byKey(MealPageKeys.kcalBarEaten);
      expect(
        eaten.evaluate().isEmpty || tester.getRect(eaten).width < 0.5,
        isTrue,
        reason: 'no filled part without a target',
      );
    });
  });

  group('M42', () {
    final eaten = [
      food(
        'e1',
        'Putenbrust',
        MealType.lunch,
        kcal: 200,
        protein: 12,
        carbs: 40.4,
        fat: 7.6,
      ),
    ];

    testWidgets('M42: each tile has the value on top and the macro word '
        'below, both centred', (tester) async {
      await _pumpPage(tester, eaten: eaten);

      for (final (kind, value, word) in [
        (DiaryBudgetMacroKind.protein, '12 g', 'Eiweiß'),
        (DiaryBudgetMacroKind.carbs, '40 g', 'Kohlenh.'),
        (DiaryBudgetMacroKind.fat, '8 g', 'Fett'),
      ]) {
        expect(
          _text(tester, MealPageKeys.macroValue(kind)),
          value,
          reason: '$kind',
        );
        expect(
          _text(tester, MealPageKeys.macroWord(kind)),
          word,
          reason: '$kind',
        );
        final tile = tester.getRect(_tile(kind));
        final top = _rect(tester, MealPageKeys.macroValue(kind));
        final below = _rect(tester, MealPageKeys.macroWord(kind));
        expect(top.bottom, lessThanOrEqualTo(below.top + 0.5), reason: word);
        expect(top.center.dx, closeTo(tile.center.dx, 2), reason: word);
        expect(below.center.dx, closeTo(tile.center.dx, 2), reason: word);
        expect(
          isBold(weightOf(tester, find.byKey(MealPageKeys.macroValue(kind)))),
          isTrue,
          reason: 'the value of $word is bold',
        );
      }
    });

    testWidgets('M42: the tiles do not carry the single letters E, K, F', (
      tester,
    ) async {
      await _pumpPage(tester, eaten: eaten);

      for (final kind in DiaryBudgetMacroKind.values) {
        for (final letter in ['E', 'K', 'F', 'P', 'C']) {
          expect(
            find.descendant(of: _tile(kind), matching: find.text(letter)),
            findsNothing,
            reason: 'letter $letter on $kind',
          );
        }
      }
    });
  });

  group('M43', () {
    final eaten = [food('e1', 'Putenbrust', MealType.lunch, kcal: 300)];
    final planned = [food('p1', 'Skyr', MealType.lunch, kcal: 100)];

    testWidgets('M43: both sides are in one control, standing right-aligned '
        'above the table', (tester) async {
      await _pumpPage(tester, eaten: eaten, planned: planned);

      final control = find.byKey(MealPageKeys.switchControl);
      expect(control, findsOneWidget);
      for (final side in [
        MealPageKeys.switchEaten,
        MealPageKeys.switchWithPlanned,
      ]) {
        expect(
          find.descendant(of: control, matching: find.byKey(side)),
          findsOneWidget,
          reason: 'one control holds both sides',
        );
      }
      final rect = tester.getRect(control);
      final page = tester.getRect(find.byKey(MealPageKeys.page));
      expect(rect.center.dx, greaterThan(page.center.dx), reason: 'right');
      expect(page.right - rect.right, lessThan(40), reason: 'right-aligned');
      expect(rect.width, lessThan(page.width * 0.8), reason: 'not full width');
    });

    testWidgets('M43: the two sides touch each other, the chosen one is '
        'marked', (tester) async {
      await _pumpPage(tester, eaten: eaten, planned: planned);

      final left = _rect(tester, MealPageKeys.switchEaten);
      final right = _rect(tester, MealPageKeys.switchWithPlanned);
      expect(left.right, lessThanOrEqualTo(right.left + 2));
      expect(right.left - left.right, lessThan(6), reason: 'no gap: not chips');
      expect(find.byKey(MealPageKeys.switchSelected), findsOneWidget);
    });
  });

  group('M44', () {
    testWidgets('M44: two planned entries: "Alle essen" is a text button '
        'in the row of "Geplant"', (tester) async {
      await _pumpPage(
        tester,
        planned: [
          food('p1', 'Skyr', MealType.lunch, kcal: 100),
          food('p2', 'Quark', MealType.lunch, kcal: 100),
        ],
      );

      final button = find.byKey(MealPageKeys.eatAll);
      expect(button, findsOneWidget);
      expect(
        find.descendant(of: button, matching: find.text('Alle essen')),
        findsOneWidget,
        reason: 'the words, not only an icon',
      );
      final heading = _rect(tester, MealPageKeys.plannedHeading);
      final tap = tester.getRect(button);
      expect(
        (tap.center.dy - heading.center.dy).abs(),
        lessThan(heading.height),
        reason: 'in the heading row',
      );
      expect(tap.left, greaterThan(heading.left));
    });

    testWidgets('M44: one planned entry: no "Alle essen"', (tester) async {
      await _pumpPage(
        tester,
        planned: [food('p1', 'Skyr', MealType.lunch, kcal: 100)],
      );

      expect(find.byKey(MealPageKeys.eatAll), findsNothing);
      expect(find.text('Alle essen'), findsNothing);
    });
  });

  group('M45', () {
    testWidgets('M45: the fixed button shows a plus before "Hinzufügen"', (
      tester,
    ) async {
      await _pumpPage(
        tester,
        eaten: [food('e1', 'Putenbrust', MealType.lunch, kcal: 300)],
      );

      final button = find.byKey(MealPageKeys.addButton);
      final icon = find.descendant(
        of: button,
        matching: find.byKey(MealPageKeys.addIcon),
      );
      final word = find.descendant(
        of: button,
        matching: find.text('Hinzufügen'),
      );
      expect(icon, findsOneWidget);
      expect(word, findsOneWidget);
      expect(
        tester.getRect(icon).right,
        lessThanOrEqualTo(tester.getRect(word).left + 1),
      );
      expect(
        (tester.getRect(icon).center.dy - tester.getRect(word).center.dy).abs(),
        lessThan(6),
        reason: 'one row',
      );
      final plus = tester.widget<Icon>(
        find.descendant(of: icon, matching: find.byType(Icon), matchRoot: true),
      );
      expect(plus.icon, Icons.add_rounded, reason: 'a plus');
    });
  });

  group('M46', () {
    testWidgets('M46: an empty meal time says "Noch nichts eingetragen" in '
        'place of both headings; the kcal line still shows 0', (tester) async {
      await _pumpPage(
        tester,
        meal: 'breakfast',
        eaten: [food('e1', 'Putenbrust', MealType.lunch, kcal: 300)],
      );

      expect(_text(tester, MealPageKeys.emptyText), 'Noch nichts eingetragen');
      expect(find.byKey(MealPageKeys.eatenHeading), findsNothing);
      expect(find.byKey(MealPageKeys.plannedHeading), findsNothing);
      expect(_text(tester, MealPageKeys.kcalNumber), '0');
      for (final kind in DiaryBudgetMacroKind.values) {
        expect(_tile(kind), findsOneWidget);
      }
      // Since 2026-12-22 the switch and the table say nothing here (M63).
      expect(
        find.byKey(MealPageKeys.switchControl),
        findsNothing,
        reason: 'no switch for an empty meal time',
      );
      expect(find.byType(EatLabelTable), findsNothing, reason: 'no table');
    });

    testWidgets('M46: a meal time with an entry has no empty text', (
      tester,
    ) async {
      await _pumpPage(
        tester,
        eaten: [food('e1', 'Putenbrust', MealType.lunch, kcal: 300)],
      );

      expect(find.byKey(MealPageKeys.emptyText), findsNothing);
      expect(find.text('Noch nichts eingetragen'), findsNothing);
    });
  });

  group('M47', () {
    final eaten = [food('e1', 'Putenbrust', MealType.lunch, kcal: 300)];
    final planned = [food('p1', 'Skyr', MealType.lunch, kcal: 100)];

    testWidgets('M47: "Gegessen" and "Geplant" are bold, as bold as the '
        'meal names of "Balken"', (tester) async {
      final harness = await mealDay(
        eaten: eaten,
        planned: planned,
        view: FoodListView.bars,
      );
      await harness.pumpHome(tester);
      final nameWeight = weightOf(
        tester,
        find.byKey(MealBarKeys.headingName('lunch')),
      );
      await tester.tap(find.byKey(MealBarKeys.heading('lunch')));
      await settle(tester);

      expect(isBold(nameWeight), isTrue, reason: 'setup: the meal name');
      for (final key in [
        MealPageKeys.eatenHeading,
        MealPageKeys.plannedHeading,
      ]) {
        expect(
          isBold(weightOf(tester, find.byKey(key))),
          isTrue,
          reason: '$key',
        );
        expect(
          (weightOf(tester, find.byKey(key))!.value - nameWeight!.value).abs(),
          lessThanOrEqualTo(100),
          reason: '$key is about as bold as the meal name',
        );
      }
    });

    testWidgets('M47: 8 dp stand between "Gegessen" and its first row', (
      tester,
    ) async {
      await _pumpPage(tester, eaten: eaten, planned: planned);

      final heading = _rect(tester, MealPageKeys.eatenHeading);
      final row = tester.getRect(
        find.byKey(DiaryMealsSectionKeys.entryTile('e1')).first,
      );
      expect(row.top - heading.bottom, closeTo(8, 0.5));
    });
  });
}
