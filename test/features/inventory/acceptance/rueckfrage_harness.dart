import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_ruler.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'prepared_meal_edit_header.dart';

import 'acceptance_harness.dart' show settle;
import 'meal_edit_harness.dart';

export 'meal_edit_harness.dart' show MealEditApp;

/// The kitchen of K60 and K61: the meal "Linsensuppe" with 4 portions, made
/// of 200 g "Linsen" and 100 g "Karotten"; each Vorrat pack held 500 g.
Future<MealEditApp> pumpLinsensuppe(
  WidgetTester tester, {
  String? imageUrl,
  List<Override> overrides = const [],
}) async {
  final app = await pumpMealEdit(
    tester,
    imageUrl: imageUrl,
    overrides: overrides,
    items: [
      flour('linsen', 500, name: 'Linsen'),
      flour('karotten', 500, name: 'Karotten'),
    ],
    rows: [
      (name: 'Linsen', grams: 200, from: ['linsen']),
      (name: 'Karotten', grams: 100, from: ['karotten']),
    ],
  );
  await app.meals.save(app.meal.copyWith(name: 'Linsensuppe'));
  await settle(tester);
  expect(app.meal.name, 'Linsensuppe');
  expect(app.meal.totalPortions, 4);
  return app;
}

/// Taps the ingredient "Linsen" of the editor so that its ruler opens.
Future<void> openLinsenRuler(WidgetTester tester) async {
  await tester.tap(
    find.descendant(of: editorRow(0), matching: find.text('Linsen')),
  );
  await settle(tester);
}

/// Sets the open ruler to [grams].
Future<void> setRuler(WidgetTester tester, int grams) async {
  tester.widget<Slider>(find.byKey(EatRuler.sliderKey)).onChanged!(
    grams.toDouble(),
  );
  await settle(tester);
}

/// Types [name] into the name field of the meal editor.
Future<void> typeMealName(WidgetTester tester, String name) async {
  await tester.enterText(find.byKey(PreparedMealEditHeader.nameKey), name);
  await settle(tester);
}

/// The text of the name field of the meal editor.
String mealNameInEditor(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(PreparedMealEditHeader.nameKey),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;
