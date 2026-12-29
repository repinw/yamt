import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/kcal_bar_colors.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient_row.dart';

import 'look_text_checks.dart';

/// The kcal bars inside [scope], or on the whole screen.
Finder kcalBarsIn([Finder? scope]) {
  final bars = find.byKey(AppKcalPicture.barKey);
  return scope == null ? bars : find.descendant(of: scope, matching: bars);
}

/// What the one kcal bar inside [scope] says: the "350 kcal" it shows, then
/// the "je 100 g" that a comparison bar gives only to the screen reader (L16).
/// Empty without a bar.
List<String> kcalBarLines(WidgetTester tester, Finder scope) {
  final bar = kcalBarsIn(scope);
  final shown = [
    for (final text in tester.widgetList<Text>(
      find.descendant(of: bar, matching: find.byType(Text)),
    ))
      plainWords(text.data ?? text.textSpan!.toPlainText()),
  ];
  if (shown.isEmpty) return shown;
  expect(shown, hasLength(1), reason: 'a bar has one line (L16)');
  return [...shown, ?spokenKcalReference(tester, scope)];
}

final RegExp _spokenReference = RegExp(
  r'kcal ((?:je|für) [\d.,]+ \p{L}+|pro \p{L}+)',
  unicode: true,
);

/// What the screen reader says the kcal of the one bar inside [scope] hold
/// for, right after them: "je 100 g", "pro Portion"; null when it says
/// nothing. Checks that the bar is grey for a comparison and light for an
/// amount, also a typed one ("für 200 g").
String? spokenKcalReference(WidgetTester tester, Finder scope) {
  final spoken = tester
      .widgetList<Semantics>(
        find.descendant(of: scope, matching: find.byType(Semantics)),
      )
      .map((node) => plainWords(node.properties.label ?? ''))
      .map((label) => _spokenReference.firstMatch(label)?[1])
      .nonNulls
      .firstOrNull;
  final colors = Theme.of(tester.element(scope)).colorScheme;
  expect(
    tester.widget<ColoredBox>(kcalBarsIn(scope)).color,
    spoken == null || spoken.startsWith('für')
        ? colors.onSurface
        : kcalComparisonBarColor(colors),
    reason: 'the colour of the bar whose kcal hold for "$spoken" (L16)',
  );
  return spoken;
}

/// The shared ingredient rows inside [scope] in their order, each as
/// "name | amount | kcal of the bar | macros", with "–" for what is missing.
List<String> ingredientRowsIn(WidgetTester tester, [Finder? scope]) => [
  for (final row in tester.widgetList<AppIngredientRow>(
    scope == null
        ? find.byType(AppIngredientRow)
        : find.descendant(of: scope, matching: find.byType(AppIngredientRow)),
  ))
    ingredientRowText(tester, row.ingredient.id),
];

/// The shared ingredient row [id], as in [ingredientRowsIn].
String ingredientRowText(WidgetTester tester, String id) {
  String part(String name) => tester
      .widgetList<Text>(find.byKey(Key('ingredient_${name}_$id')))
      .map((text) => plainWords(text.data ?? text.textSpan!.toPlainText()))
      .where((text) => text.isNotEmpty)
      .join();
  final row = _ingredientRow(id);
  final macros = [
    for (final macro in ['fat', 'carbs', 'protein']) part('macro_$macro'),
  ].where((text) => text.isNotEmpty).join(' ');
  return [
    part('name'),
    part('amount'),
    kcalBarLines(tester, row).join(' '),
    macros,
  ].map((text) => text.isEmpty ? '–' : text).join(' | ');
}

/// Whether the shared ingredient row [id] shows the arrow of a row that
/// opens something.
bool ingredientRowHasArrow(String id) => find
    .descendant(
      of: _ingredientRow(id),
      matching: find.byIcon(Icons.chevron_right_rounded),
    )
    .evaluate()
    .isNotEmpty;

Finder _ingredientRow(String id) => find.byWidgetPredicate(
  (widget) => widget is AppIngredientRow && widget.ingredient.id == id,
  description: 'the ingredient row "$id"',
);
