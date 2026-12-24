import 'dart:ui' show FontWeight;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';
import 'eat_head_pages.dart';
import 'eat_list_fixtures.dart';

// Sources: K134 and K135 in lib/features/inventory/CRITERIA.md (#1062): the
// ingredient list A: one piece with the picture (36 high) over the kcal strip
// (18 high), all strips of a list equally wide; line 2 with F, KH
// and E in columns, the letter grey and the number in the macro colour; the
// amount bold at the right, then the X where the page has one.

/// The leaf texts of a `Text.rich`, in order.
List<TextSpan> _leaves(Text text) {
  final leaves = <TextSpan>[];
  text.textSpan?.visitChildren((span) {
    if (span is TextSpan && (span.text ?? '').isNotEmpty) leaves.add(span);
    return true;
  });
  return leaves;
}

/// The values of one row, as the criterion writes them. [kcal] null: the kcal
/// are unknown, so the row has no strip.
void _expectRow(
  WidgetTester tester,
  String id, {
  required String name,
  required String amount,
  required String? kcal,
  required String fat,
  required String carbs,
  required String protein,
}) {
  expect(find.byKey(eatIngredientRowKey(id)), findsOneWidget);
  final piece = tester.getRect(find.byKey(eatIngredientPictureKey(id)));
  final image = tester.getRect(find.byKey(eatIngredientImageKey(id)));
  expect(image.width, closeTo(piece.width, 1), reason: 'fills the width');
  expect(textOf(tester, eatIngredientNameKey(id)), name);
  if (kcal == null) {
    expect(eatIngredientStrip(id), findsNothing);
    expect(image.height, closeTo(piece.height, 1), reason: 'fills the piece');
  } else {
    expect(stripText(tester, eatIngredientStrip(id)), kcal);
    final strip = tester.getRect(eatIngredientStrip(id));
    expect(image.height, closeTo(36, 1), reason: 'the picture is 36 high');
    expect(strip.height, closeTo(18, 1), reason: 'the strip is 18 high');
    expect(strip.top, closeTo(image.bottom, 1), reason: 'right below');
    expect(strip.width, closeTo(piece.width, 1));
    expect(
      stripTextWidget(
            tester,
            eatIngredientStrip(id),
          ).style?.fontWeight?.value ??
          400,
      greaterThanOrEqualTo(FontWeight.w600.value),
      reason: 'dark bold type',
    );
  }
  final rows = tableRows(tester);
  final accents = {
    'fat': rows['Fett']?.accent,
    'carbs': rows['Kohlenhydrate']?.accent,
    'protein': rows['Eiweiß']?.accent,
  };
  final expected = {
    'fat': ('F', fat),
    'carbs': ('KH', carbs),
    'protein': ('E', protein),
  };
  for (final macro in expected.keys) {
    final (letter, number) = expected[macro]!;
    final cell = textAt(tester, eatIngredientMacroKey(id, macro));
    expect(plainOf(cell), '$letter $number');
    final leaves = _leaves(cell);
    expect(leaves, hasLength(2), reason: 'a letter and a number');
    final letterColor = leaves[0].style?.color;
    final numberColor = leaves[1].style?.color;
    expect(numberColor, accents[macro], reason: '$macro number colour');
    expect(letterColor, isNot(numberColor), reason: 'the letter is grey');
  }
  final fatBox = tester.getRect(find.byKey(eatIngredientMacroKey(id, 'fat')));
  final carbsBox = tester.getRect(
    find.byKey(eatIngredientMacroKey(id, 'carbs')),
  );
  final proteinBox = tester.getRect(
    find.byKey(eatIngredientMacroKey(id, 'protein')),
  );
  expect(fatBox.left, lessThan(carbsBox.left));
  expect(carbsBox.left, lessThan(proteinBox.left));
  final nameBox = tester.getRect(find.byKey(eatIngredientNameKey(id)));
  expect(piece.right, lessThanOrEqualTo(nameBox.left + 1));
  expect(
    fatBox.top,
    greaterThanOrEqualTo(nameBox.bottom - 1),
    reason: 'line 2',
  );
  final amountText = textAt(tester, eatIngredientAmountKey(id));
  expect(plainOf(amountText), amount);
  expect(
    amountText.style?.fontWeight?.value ?? 400,
    greaterThanOrEqualTo(FontWeight.w600.value),
    reason: 'the amount is bold',
  );
  final amountBox = tester.getRect(find.byKey(eatIngredientAmountKey(id)));
  expect(amountBox.left, greaterThan(nameBox.left), reason: 'amount at right');
  expect(amountBox.left, greaterThanOrEqualTo(proteinBox.left));
  final remove = find.byKey(eatIngredientRemoveKey(id));
  if (remove.evaluate().isNotEmpty) {
    expect(
      tester.getRect(remove).left,
      greaterThanOrEqualTo(amountBox.right - 1),
      reason: 'the X is right of the amount',
    );
  }
}

/// All strips of the list are equally wide, and the macro columns of the
/// rows stand one under the other.
void _expectListAligned(WidgetTester tester, List<String> ids) {
  final widths = {
    for (final id in ids)
      if (eatIngredientStrip(id).evaluate().isNotEmpty)
        tester.getRect(eatIngredientStrip(id)).width.round(),
  };
  expect(widths, hasLength(1), reason: 'strips of one list: one width');
  for (final macro in macroWords.keys) {
    final lefts = {
      for (final id in ids)
        tester
            .getRect(find.byKey(eatIngredientMacroKey(id, macro)))
            .left
            .round(),
    };
    expect(lefts, hasLength(1), reason: 'the $macro column is one column');
  }
}

void main() {
  setUpAll(loadAppFonts);

  group('K134: the rows of the cooked meal page', () {
    testWidgets('K134: Kidneybohnen 240 g: "252 kcal", F 1,2, KH 36, E 19; '
        'Zwiebel 90 g: "25 kcal", F 0,2, KH 4,4, E 1; the columns and the '
        'strips line up', (tester) async {
      phone(tester);
      mockImageCache(tester);
      await openMealPage(tester, chiliOf());
      expect(find.text('Chili sin Carne'), findsWidgets);
      expect(find.byKey(eatIngredientListKey), findsOneWidget);
      _expectRow(
        tester,
        'bohnen',
        name: 'Kidneybohnen',
        amount: '240 g',
        kcal: '252 kcal',
        fat: '1,2',
        carbs: '36',
        protein: '19',
      );
      _expectRow(
        tester,
        'zwiebel',
        name: 'Zwiebel',
        amount: '90 g',
        kcal: '25 kcal',
        fat: '0,2',
        carbs: '4,4',
        protein: '1',
      );
      _expectListAligned(tester, [for (final food in listFoods) food.id]);
      for (final food in listFoods) {
        expect(find.byKey(eatIngredientPictureKey(food.id)), findsOneWidget);
        expect(
          plainOf(textAt(tester, eatIngredientMacroKey(food.id, 'fat'))),
          isNot(contains('kcal')),
          reason: 'no kcal in line 2',
        );
      }
    });
  });

  group('K134: Kombinieren', () {
    GlobalFoodNutrition nutrition({
      double? kcal = 84,
      double? fat,
      double carbs = 14,
      double protein = 5,
    }) => GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.verified,
      per100Kcal: kcal,
      per100Fat: fat,
      per100Carbs: carbs,
      per100Protein: protein,
    );

    testWidgets('K134: the rows show the values of the amount typed: '
        'Kidneybohnen 240 g and Zwiebel 90 g as on the meal page', (
      tester,
    ) async {
      phone(tester);
      mockImageCache(tester);
      await openKombinieren(tester, listItem(listFoods[0]), [
        listItem(listFoods[3]),
      ]);
      await setRowAmount(tester, 'bohnen', '240');
      await setRowAmount(tester, 'zwiebel', '90');
      _expectRow(
        tester,
        'bohnen',
        name: 'Kidneybohnen',
        amount: '240 g',
        kcal: '252 kcal',
        fat: '1,2',
        carbs: '36',
        protein: '19',
      );
      _expectRow(
        tester,
        'zwiebel',
        name: 'Zwiebel',
        amount: '90 g',
        kcal: '25 kcal',
        fat: '0,2',
        carbs: '4,4',
        protein: '1',
      );
      _expectListAligned(tester, ['bohnen', 'zwiebel']);
    });

    testWidgets('K134: a food without a fat value: "F –"; a food without '
        'kcal: no strip, the picture fills the piece, the piece keeps the '
        'width of the list', (tester) async {
      phone(tester);
      final noFat = mealFood(
        'nofat',
        'Haferflocken',
      ).copyWith(nutrition: nutrition());
      final noKcal = mealFood(
        'nokcal',
        'Brot',
      ).copyWith(nutrition: nutrition(kcal: null, fat: 0.8));
      await openKombinieren(tester, noFat, [noKcal]);
      await setRowAmount(tester, 'nofat', '100');
      await setRowAmount(tester, 'nokcal', '100');
      _expectRow(
        tester,
        'nofat',
        name: 'Haferflocken',
        amount: '100 g',
        kcal: '84 kcal',
        fat: '–',
        carbs: '14',
        protein: '5',
      );
      _expectRow(
        tester,
        'nokcal',
        name: 'Brot',
        amount: '100 g',
        kcal: null,
        fat: '0,8',
        carbs: '14',
        protein: '5',
      );
      expect(
        tester.getRect(find.byKey(eatIngredientPictureKey('nokcal'))).width,
        closeTo(
          tester.getRect(find.byKey(eatIngredientPictureKey('nofat'))).width,
          1,
        ),
      );
    });

    testWidgets('K134: a food with "3.480 kcal": whole, with a dot; every '
        'strip of the list gets that width', (tester) async {
      phone(tester);
      final big = mealFood('big', 'Butterschmalz', kcal: 348);
      await openKombinieren(tester, big, [
        mealFood('small', 'Gurke', kcal: 12),
      ]);
      await setRowAmount(tester, 'big', '1000');
      await setRowAmount(tester, 'small', '100');
      expect(stripText(tester, eatIngredientStrip('big')), '3.480 kcal');
      expect(stripText(tester, eatIngredientStrip('small')), '12 kcal');
      final widths = [
        tester.getRect(eatIngredientStrip('big')).width,
        tester.getRect(eatIngredientStrip('small')).width,
      ];
      expect(widths[0], closeTo(widths[1], 1), reason: 'equally wide');
      final text = stripLines(tester, eatIngredientStrip('big'));
      expect(text.lines, 1, reason: 'one line, whole text');
      expect(text.overflows, isFalse);
    });

    testWidgets('K134: a long name wraps between words and shows every '
        'word, no "…"; at text size 2.0 the strip keeps its text on one '
        'line, "KH 36" stays whole, the amount stays on one line', (
      tester,
    ) async {
      phone(tester, scale: 2, width: 360);
      mockImageCache(tester);
      const long = 'Bio Kidneybohnen aus kontrolliert ökologischem Anbau';
      final item = listItem(listFoods[0]).copyWith(name: long);
      await openKombinieren(tester, item, [listItem(listFoods[3])]);
      await setRowAmount(tester, 'bohnen', '240');
      final name = textAt(tester, eatIngredientNameKey('bohnen'));
      expect(plainOf(name), long);
      expect(name.overflow, isNot(TextOverflow.ellipsis));
      expect(name.maxLines, isNull);
      final amount = tester.renderObject<RenderParagraph>(
        find.byKey(eatIngredientAmountKey('bohnen')),
      );
      expect(amount.size.height, lessThan(amount.text.style!.fontSize! * 2.2));
      final strip = stripLines(tester, eatIngredientStrip('bohnen'));
      expect(strip.lines, 1, reason: 'the strip text on one line');
      expect(strip.overflows, isFalse);
      final carbs = tester.renderObject<RenderParagraph>(
        find.byKey(eatIngredientMacroKey('bohnen', 'carbs')),
      );
      final part = carbs.text.toPlainText();
      final boxes = carbs.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: part.length),
      );
      expect(
        boxes.map((box) => box.top.round()).toSet(),
        hasLength(1),
        reason: '"KH 36" stands on one line',
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('K135: what the rows do', () {
    testWidgets('K135: cooked meal, no portion gone: the X takes a food out '
        'of the meal; a tap on the amount does nothing; no add row', (
      tester,
    ) async {
      phone(tester);
      await openMealPage(tester, chiliOf());
      expect(find.text('Chili sin Carne'), findsWidgets);
      expect(find.byKey(eatIngredientRemoveKey('bohnen')), findsOneWidget);
      expect(find.byKey(eatIngredientAddKey), findsNothing);
      await tester.ensureVisible(find.byKey(eatIngredientAmountKey('bohnen')));
      await tester.tap(find.byKey(eatIngredientAmountKey('bohnen')));
      await dockSettle(tester);
      expect(find.byKey(eatIngredientAmountFieldKey('bohnen')), findsNothing);
    });

    testWidgets('K135: cooked meal with a portion gone: no X', (tester) async {
      phone(tester);
      await openMealPage(tester, chiliOf(portions: 2));
      expect(find.byKey(eatIngredientRowKey('bohnen')), findsOneWidget);
      expect(find.byKey(eatIngredientRemoveKey('bohnen')), findsNothing);
    });

    testWidgets('K135: Kombinieren: a tap on the amount opens the field; the '
        'typed amount changes the row, the head macros and the table; the X '
        'takes the food out; "+ Lebensmittel hinzufügen" stands there', (
      tester,
    ) async {
      phone(tester);
      await openKombinieren(tester, listItem(listFoods[0]), [
        listItem(listFoods[1]),
        listItem(listFoods[3]),
      ]);
      expect(find.byKey(eatIngredientAddKey), findsOneWidget);
      await setRowAmount(tester, 'bohnen', '240');
      await setRowAmount(tester, 'mais', '100');
      expect(find.byKey(eatIngredientAmountFieldKey('mais')), findsOneWidget);
      expect(plainOf(textAt(tester, eatIngredientAmountKey('mais'))), '100 g');
      expectMacrosFollowTable(tester);
      final before = textOf(tester, eatHeadMacroValueKey('carbs'));
      await setRowAmount(tester, 'mais', '200');
      expect(textOf(tester, eatHeadMacroValueKey('carbs')), isNot(before));
      expectMacrosFollowTable(tester);
      expectKcalFollowTable(tester);

      await tester.ensureVisible(find.byKey(eatIngredientRemoveKey('zwiebel')));
      await tester.tap(find.byKey(eatIngredientRemoveKey('zwiebel')));
      await dockSettle(tester);
      expect(find.byKey(eatIngredientRowKey('zwiebel')), findsNothing);
      expect(find.byKey(eatIngredientRowKey('bohnen')), findsOneWidget);
    });

    testWidgets('K135: Kombinieren: the X of the Vorrat item takes it out '
        'too', (tester) async {
      phone(tester);
      await openKombinieren(tester, listItem(listFoods[0]), [
        listItem(listFoods[1]),
      ]);
      await tester.ensureVisible(find.byKey(eatIngredientRemoveKey('bohnen')));
      await tester.tap(find.byKey(eatIngredientRemoveKey('bohnen')));
      await dockSettle(tester);
      expect(find.byKey(eatIngredientRowKey('bohnen')), findsNothing);
    });
  });

  group('K135 (changed): the list stands open, without X and add row', () {
    void expectOpenList(WidgetTester tester, List<String> ids) {
      expect(find.byKey(eatIngredientListKey), findsOneWidget);
      for (final id in ids) {
        expect(find.byKey(eatIngredientRowKey(id)), findsOneWidget);
        expect(find.byKey(eatIngredientRemoveKey(id)), findsNothing);
      }
      expect(find.byKey(eatIngredientAddKey), findsNothing);
      expect(
        find.byKey(const Key('eat_sheet_components_toggle')),
        findsNothing,
        reason: 'no header that folds the list',
      );
    }

    Future<void> expectAmountDoesNothing(WidgetTester tester, String id) async {
      await tester.ensureVisible(find.byKey(eatIngredientAmountKey(id)));
      await tester.tap(find.byKey(eatIngredientAmountKey(id)));
      await dockSettle(tester);
      expect(find.byKey(eatIngredientAmountFieldKey(id)), findsNothing);
    }

    final ids = [for (final food in listFoods) food.id];

    testWidgets('K135: the cooked meal opened only to eat (the diary\'s '
        '"Essen"): the list stands open as list A, no X, no add row, the '
        'amount cannot be tapped', (tester) async {
      phone(tester);
      mockImageCache(tester);
      await openMealOnlyToEat(tester, chiliOf());
      expectDock(tester);
      expectOpenList(tester, ids);
      // The page lists what is eaten: 1 of 3 portions, and it follows the
      // typed number (session decision 2026-12-24).
      expect(textOf(tester, eatIngredientAmountKey('bohnen')), '80 g');
      expect(stripText(tester, eatIngredientStrip('bohnen')), '84 kcal');
      await dockEnterNumber(tester, '2');
      expect(textOf(tester, eatIngredientAmountKey('bohnen')), '160 g');
      await expectAmountDoesNothing(tester, 'bohnen');
    });

    testWidgets('K135: diary entry of "Chili sin Carne", 1 portion: the list '
        'stands open with every food, without my tap', (tester) async {
      phone(tester);
      mockImageCache(tester);
      await openEntry(
        tester,
        chiliEntry(at: DateTime(2026, 12, 12, 12)),
        meals: [chiliOf()],
      );
      expect(find.text('Chili sin Carne'), findsWidgets);
      expectOpenList(tester, ids);
      expect(textOf(tester, eatIngredientAmountKey('bohnen')), '240 g');
      await expectAmountDoesNothing(tester, 'bohnen');
    });

    testWidgets('K135: plan page of a meal of several foods: the same', (
      tester,
    ) async {
      phone(tester);
      mockImageCache(tester);
      await openPlan(
        tester,
        chiliEntry(at: DateTime(2026, 12, 13, 12)),
        meals: [chiliOf()],
      );
      expect(find.text('Chili sin Carne'), findsWidgets);
      expectOpenList(tester, ids);
      await expectAmountDoesNothing(tester, 'bohnen');
    });

    testWidgets('K135: the AI estimate on the Vorrat item\'s page: the list '
        'stands open; a line with kcal only shows "F – KH – E –" and the '
        'first letter as its picture', (tester) async {
      phone(tester);
      await openEstimateOnVorratPage(tester);
      expect(find.text('Rice bowl'), findsWidgets);
      expectOpenList(tester, ['Rice', 'Oil']);
      // The lines follow the eaten amount: the whole portion of 200 g.
      await dockEnterAmount(tester, '200');
      expect(stripText(tester, eatIngredientStrip('Rice')), '120 kcal');
      for (final macro in macroWords.keys) {
        final text = plainOf(
          textAt(tester, eatIngredientMacroKey('Rice', macro)),
        );
        expect(text.endsWith('–'), isTrue, reason: 'no value: "–"');
      }
      expect(
        find.descendant(
          of: find.byKey(eatIngredientPictureKey('Rice')),
          matching: find.text('R'),
        ),
        findsOneWidget,
      );
      await expectAmountDoesNothing(tester, 'Rice');
    });

    testWidgets('K135: the estimate page of the search: the list stands open '
        'with the line "Linsen", no X, no add row', (tester) async {
      phone(tester);
      await openEstimateSearchPage(tester);
      expect(find.text('Linsensuppe'), findsWidgets);
      expectOpenList(tester, ['Linsen']);
      expect(stripText(tester, eatIngredientStrip('Linsen')), '100 kcal');
      await expectAmountDoesNothing(tester, 'Linsen');
    });
  });
}
