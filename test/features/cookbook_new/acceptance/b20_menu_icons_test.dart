// B20: the menu "⋯" of the recipe page shows the icons of its two actions.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'recipe_page_harness.dart';

void main() {
  final edit = find.byKey(key('recipe-edit'));
  final remove = find.byKey(key('recipe-remove'));

  Finder icon(Finder entry, IconData data) =>
      find.descendant(of: entry, matching: find.byIcon(data));

  Color? colorOf(WidgetTester tester, Finder finder) =>
      IconTheme.of(tester.element(finder)).color;

  testWidgets('B20: "Bearbeiten" has the pencil, "Entfernen" the trash', (
    tester,
  ) async {
    await openRecipePage(tester);
    await tester.tap(recipeMenu());
    await settlePage(tester);

    expect(icon(edit, Icons.edit_rounded), findsOneWidget);
    expect(icon(remove, Icons.delete_outline_rounded), findsOneWidget);
  });

  testWidgets('B20: while "Entfernen" is off its icon looks off too', (
    tester,
  ) async {
    await openRecipePage(tester, runs: [runOf(originalLines)]);
    await tester.tap(recipeMenu());
    await settlePage(tester);

    expect(
      colorOf(tester, icon(remove, Icons.delete_outline_rounded)),
      isNot(colorOf(tester, icon(edit, Icons.edit_rounded))),
    );
  });
}
