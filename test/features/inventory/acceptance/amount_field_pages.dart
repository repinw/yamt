import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'acceptance_harness.dart' show settle;
import 'combine_harness.dart';
import 'meal_edit_harness.dart';

// The two pages of K158 to K155 behind one handle: Kombinieren and the meal
// editor. Each step of the criteria runs on both, "with the foods of that
// page": Kombinieren has "Reis" and "Linsen", the editor "Linsen" and
// "Karotten". The field of a row is the one `TextField` inside the row, so the
// builder is free to name its keys.

/// One of the two pages.
abstract class AmountPage {
  /// What the test names says.
  String get label;

  /// The food whose row the steps open.
  String get food;

  /// The other food of the page.
  String get other;

  /// The amount of [food] shown in its row and the number in its field.
  String get foodAmount;

  /// The number in the field of [other] when its row opens.
  String get otherAmount;

  /// Opens the page; the text scale, the size and the theme are set before.
  Future<void> pump(
    WidgetTester tester, {
    ThemeData? theme,
    InventoryAmountUnit unit = InventoryAmountUnit.gram,
  });

  /// The row of the food [name] on the page.
  Finder row(String name);

  /// The message under [name]'s row: the texts of K155.
  String? messageUnder(WidgetTester tester, String name) {
    final texts = find.descendant(
      of: row(name),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            ((widget.data ?? '') == 'Bitte gültige Zahlen eingeben.' ||
                (widget.data ?? '').startsWith('Nur noch ')),
      ),
    );
    if (texts.evaluate().isEmpty) return null;
    return tester.widget<Text>(texts.first).data;
  }

  /// How many number fields stand under the two rows of the page.
  int get fieldCount =>
      fieldOf(food).evaluate().length + fieldOf(other).evaluate().length;

  /// The field of [name]'s row.
  Finder fieldOf(String name) =>
      find.descendant(of: row(name), matching: find.byType(TextField));

  /// The text of the field of [name]'s row.
  String fieldText(WidgetTester tester, String name) =>
      tester.widget<TextField>(fieldOf(name)).controller!.text;

  /// Whether the amount "[amount] g" shows in [name]'s row.
  Finder amountIn(String name, String amount) =>
      find.descendant(of: row(name), matching: find.text(amount));

  /// Taps the name of the row [name].
  Future<void> tapRow(WidgetTester tester, String name) async {
    final target = find.descendant(of: row(name), matching: find.text(name));
    await tester.ensureVisible(target);
    await settle(tester);
    await tester.tap(target);
    await settle(tester);
  }

  /// Taps the amount [amount] ("80 g") of the row [name].
  Future<void> tapAmount(
    WidgetTester tester,
    String name,
    String amount,
  ) async {
    final target = amountIn(name, amount);
    await tester.ensureVisible(target);
    await settle(tester);
    await tester.tap(target);
    await settle(tester);
  }

  /// Types each of [states] into the open field of [name]'s row, one after
  /// the other, without closing it.
  Future<void> typeStates(
    WidgetTester tester,
    String name,
    List<String> states,
  ) async {
    final field = fieldOf(name);
    expect(field, findsOneWidget, reason: '"$name" has its field');
    await tester.showKeyboard(field);
    for (final state in states) {
      tester.testTextInput.enterText(state);
      await tester.pump();
    }
    await settle(tester);
  }

  /// Types [text] in one go.
  Future<void> type(WidgetTester tester, String name, String text) =>
      typeStates(tester, name, [text]);
}

/// Kombinieren: the hub of "Haferflocken" with "Reis" 125 g and "Linsen"
/// 80 g.
class CombinePage extends AmountPage {
  @override
  String get label => 'Kombinieren';

  @override
  String get food => 'Linsen';

  @override
  String get other => 'Reis';

  @override
  String get foodAmount => '80';

  @override
  String get otherAmount => '125';

  /// What the page holds.
  late CombineApp app;

  @override
  Future<void> pump(
    WidgetTester tester, {
    ThemeData? theme,
    InventoryAmountUnit unit = InventoryAmountUnit.gram,
  }) async {
    app = await pumpCombine(tester, theme: theme, unit: unit);
  }

  @override
  Finder row(String name) => combineRow(name.toLowerCase());
}

/// The meal editor of "Linsensuppe": "Linsen" 200 g and "Karotten" 150 g,
/// 500 g of each in the Vorrat before cooking.
class EditorPage extends AmountPage {
  @override
  String get label => 'Gericht bearbeiten';

  @override
  String get food => 'Linsen';

  @override
  String get other => 'Karotten';

  @override
  String get foodAmount => '200';

  @override
  String get otherAmount => '150';

  /// What the page holds.
  late MealEditApp app;

  @override
  Future<void> pump(
    WidgetTester tester, {
    ThemeData? theme,
    InventoryAmountUnit unit = InventoryAmountUnit.gram,
  }) async {
    app = await pumpMealEdit(
      tester,
      theme: theme,
      unit: unit,
      items: [
        flour('linsen', 500, name: 'Linsen').copyWith(amountUnit: unit),
        flour('karotten', 500, name: 'Karotten').copyWith(amountUnit: unit),
      ],
      rows: [
        (name: 'Linsen', grams: 200, from: ['linsen']),
        (name: 'Karotten', grams: 150, from: ['karotten']),
      ],
    );
    await openEditor(tester);
  }

  @override
  Finder row(String name) => editorRow(name == 'Linsen' ? 0 : 1);
}

/// Both pages, one fresh handle each.
List<AmountPage> bothPages() => [CombinePage(), EditorPage()];

// ---------------------------------------------------------------------------
// The look of K158: a filled field, as K119 says it.

/// The colours of K119.
const lightLine = Color(0xFFC4C4BF);
const lightFocus = Color(0xFF4F6A00);
const darkLine = Color(0xFF393A3A);
const darkFocus = Color(0xFFC7F23A);

double contrastOf(Color a, Color b) {
  final high = math.max(a.computeLuminance(), b.computeLuminance());
  final low = math.min(a.computeLuminance(), b.computeLuminance());
  return (high + 0.05) / (low + 0.05);
}

/// The colour that shows behind [field]: the nearest box with a colour, else
/// the colour of the page.
Color backgroundBehind(WidgetTester tester, Finder field) {
  for (final element
      in find
          .ancestor(of: field, matching: find.byType(DecoratedBox))
          .evaluate()) {
    final decoration = (element.widget as DecoratedBox).decoration;
    if (decoration is BoxDecoration && decoration.color != null) {
      return decoration.color!;
    }
  }
  return Theme.of(tester.element(field)).scaffoldBackgroundColor;
}

/// Expects [field] to be a filled field in the colours of K119.
void expectFilledLook(
  WidgetTester tester,
  Finder field, {
  required double contrast,
  required Color line,
  required Color focusLine,
}) {
  final inside = find.descendant(
    of: field,
    matching: find.byType(InputDecorator),
  );
  expect(inside, findsWidgets, reason: 'the field is an input field');
  final decoration = tester.widget<InputDecorator>(inside.first).decoration;
  expect(decoration.filled, isTrue, reason: 'filled, not a line under text');
  final fill = decoration.fillColor;
  expect(fill, isNotNull);
  expect(
    contrastOf(fill!, backgroundBehind(tester, field)),
    greaterThanOrEqualTo(contrast),
    reason: 'the fill stands out from the background behind it',
  );
  final border = decoration.enabledBorder ?? decoration.border;
  expect(border, isA<OutlineInputBorder>());
  expect(
    (border! as OutlineInputBorder).borderRadius,
    BorderRadius.circular(12),
    reason: 'corners 12',
  );
  expect(border.borderSide.width, 1);
  expect(border.borderSide.color, line);
  final focused = decoration.focusedBorder ?? decoration.border;
  expect(focused, isA<OutlineInputBorder>());
  expect((focused! as OutlineInputBorder).borderSide.width, 2);
  expect(focused.borderSide.color, focusLine);
  final error = Theme.of(tester.element(field)).colorScheme.error;
  final errorBorder = decoration.errorBorder ?? decoration.border;
  expect(errorBorder, isA<OutlineInputBorder>());
  expect(errorBorder!.borderSide.color, error, reason: 'a red line on error');
}

/// The baseline of [finder] on the screen.
double baselineOf(WidgetTester tester, Finder finder) {
  final box = tester.renderObject<RenderBox>(finder);
  return box.localToGlobal(Offset.zero).dy +
      box.getDryBaseline(box.constraints, TextBaseline.alphabetic)!;
}
