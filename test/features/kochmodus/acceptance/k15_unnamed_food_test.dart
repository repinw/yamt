import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'recipe_step_acceptance_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox.shrink());

  testWidgets('K15: "Alles verrühren." stays as it is, nothing marked, and '
      'the tiles of Thunfisch, Mais, Mayonnaise stand below', (tester) async {
    await openGuide(tester, harness, assignedRecipe(), 2);

    expect(sentence('Alles verrühren.'), findsOneWidget);
    final rich = tester.widget<RichText>(sentence('Alles verrühren.'));
    expect(
      {for (final (_, style) in styledChars(rich.text)) style},
      hasLength(1),
      reason: 'nothing is marked',
    );
    expect(allTiles, findsNWidgets(3));
    for (final (id, name) in [
      ('line-2', 'Thunfisch'),
      ('line-3', 'Mais'),
      ('line-4', 'Mayonnaise'),
    ]) {
      final tile = find.byKey(tileKey(id));
      expect(
        find.descendant(of: tile, matching: textExactly(name)),
        findsOneWidget,
        reason: id,
      );
      expect(
        joined(tester, tile),
        matches(RegExp(r'\d[\d.,]*\s*(g|ml)\b')),
        reason: '$id weight',
      );
    }
    await close(tester);
  });

  testWidgets('K15: the step that names all its foods gets the amounts', (
    tester,
  ) async {
    await openGuide(tester, harness, assignedRecipe(), 1);

    expect(
      sentence(
        '1 Zwiebel würfeln und mit 1 Dose Thunfisch, 1 Dose Mais und '
        '2 EL Mayonnaise verrühren.',
      ),
      findsOneWidget,
    );
    await close(tester);
  });

  testWidgets('K15: "Zwiebel würfeln, dann alles verrühren." (assigned '
      'Zwiebel, Mais) names only the onion', (tester) async {
    const steps = ['Zwiebel würfeln, dann alles verrühren.'];
    final recipe = assignedRecipe(
      steps: steps,
      stepLines: const [
        [(1, 'Zwiebel'), (3, '')],
      ],
    );
    await openGuide(tester, harness, recipe, 0);

    expect(
      sentence('1 Zwiebel würfeln, dann alles verrühren.'),
      findsOneWidget,
    );
    expect(allTiles, findsNWidgets(2));
    expect(find.byKey(tileKey('line-1')), findsOneWidget);
    expect(find.byKey(tileKey('line-3')), findsOneWidget);
    await close(tester);
  });
}
