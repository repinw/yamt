// B22: the line I just added stands in the visible part of the page, above
// the keyboard and the button at the bottom.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'add_field_pages.dart';

void main() {
  setUpAll(loadRealFonts);

  void expectInView(WidgetTester tester, Finder row) {
    expect(row, findsOneWidget);
    final page = find.ancestor(
      of: row,
      matching: find.byWidgetPredicate(
        (widget) => widget is SingleChildScrollView || widget is ListView,
      ),
    );
    final view = tester.getRect(page.first);
    final added = tester.getRect(row);
    final what = '${row.evaluate().single.widget} at $added in $view';
    expect(added.top, greaterThanOrEqualTo(view.top - 1), reason: what);
    expect(added.bottom, lessThanOrEqualTo(view.bottom + 1), reason: what);
  }

  testWidgets('B22: guided page 2, each new ingredient', (tester) async {
    await openGuidedIngredients(tester);

    for (var i = 1; i <= 8; i++) {
      await addWithEnter(tester, const [ingredientHint], 'Zutat $i');
      expectInView(tester, find.text('Zutat $i'));
    }

    // Typing the next one brings the field back into view.
    final field = addField(const [ingredientHint]);
    await tester.enterText(field, 'Zutat 9');
    await settlePage(tester);
    expectInView(tester, field);
  });

  testWidgets('B22: guided page 3, each new step', (tester) async {
    await openGuidedSteps(tester);

    for (var i = 1; i <= 8; i++) {
      await addWithEnter(tester, const [stepHint, nextStepHint], 'Schritt $i');
      expectInView(tester, find.text('Schritt $i'));
    }
  });

  testWidgets('B22: the editor of a new recipe, ingredients and steps', (
    tester,
  ) async {
    await openNewEditor(tester);

    for (var i = 1; i <= 5; i++) {
      await addWithEnter(tester, const [nextIngredientHint], 'Zutat $i');
      expectInView(tester, find.text('Zutat $i'));
    }
    for (var i = 1; i <= 5; i++) {
      await addWithEnter(tester, const [stepHint, nextStepHint], 'Schritt $i');
      expectInView(tester, find.text('Schritt $i'));
    }
  });

  testWidgets('B22: "Bearbeiten", ingredients and steps', (tester) async {
    final app = await openSmallEditor(tester);

    final open = find.byKey(key('recipe-editor-add-line'));
    await tester.ensureVisible(open);
    await app.tapKey('recipe-editor-add-line');
    var rows = app.rowCount;
    for (var i = 1; i <= 3; i++) {
      await addWithEnter(tester, const [nextIngredientHint], '1 Apfel');
      expectInView(tester, app.row(rows));
      rows++;
    }
    for (var i = 3; i <= 5; i++) {
      await addWithEnter(tester, const [nextStepHint], 'Neu $i');
      expectInView(tester, find.byKey(key('recipe-editor-step-$i')));
    }
  });
}
