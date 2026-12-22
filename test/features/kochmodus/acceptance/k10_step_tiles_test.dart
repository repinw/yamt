import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/item_icon_finders.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'recipe_step_acceptance_harness.dart';

// "Tipp auf eine Zutat oder sag, was du nimmst. Ohne Wiegen schätzen wir das
// Gewicht." (K10)
const _hint =
    'Tipp auf eine Zutat oder sag, was du nimmst. '
    'Ohne Wiegen schätzen wir das Gewicht.';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox.shrink());

  testWidgets('K10: step 2 shows one tile for each of the four lines it '
      'uses and none for "200 g Nudeln"', (tester) async {
    await openGuide(tester, harness, assignedRecipe(), 1);

    expect(allTiles, findsNWidgets(4));
    expect(find.byKey(tileKey('line-0')), findsNothing);
    for (final id in ['line-1', 'line-2', 'line-3', 'line-4']) {
      expect(find.byKey(tileKey(id)), findsOneWidget, reason: id);
    }
    await close(tester);
  });

  testWidgets('K10: each tile has its drawn icon or its letter, the amount '
      'with the food name and a weight', (tester) async {
    // Changed 2026-12-22 (#967): the server answers `zwiebel` for "Zwiebel"
    // and nothing fits for "Thunfisch".
    final server = FakeItemIconServer(answers: {'Zwiebel': 'zwiebel'});
    harness.extraOverrides = [iconServerOverride(server)];
    await openGuide(tester, harness, assignedRecipe(), 1);
    await pumpUntil(tester, () => server.askedNames.isNotEmpty);
    await harness.idle(tester);

    const expected = {
      'line-1': '1 Zwiebel',
      'line-2': '1 Dose Thunfisch',
      'line-3': '1 Dose Mais',
      'line-4': '2 EL Mayonnaise',
    };
    expect(
      iconIn(find.byKey(tileKey('line-1')), 'zwiebel'),
      findsOneWidget,
      reason: 'The tile of "1 Zwiebel" shows its drawing.',
    );
    expect(
      letterIn(find.byKey(tileKey('line-2')), 'T'),
      findsOneWidget,
      reason:
          'Nothing fits "Thunfisch": the tile of "1 Dose Thunfisch" '
          'shows its letter.',
    );
    expect(anyIconIn(find.byKey(tileKey('line-2'))), findsNothing);
    for (final MapEntry(key: id, value: name) in expected.entries) {
      final tile = find.byKey(tileKey(id));
      expect(
        find.descendant(of: tile, matching: textExactly(name)),
        findsOneWidget,
        reason: '$id amount and name',
      );
      expect(
        joined(tester, tile),
        matches(RegExp(r'\d[\d.,]*\s*(g|ml)\b')),
        reason: '$id weight',
      );
    }
    await close(tester);
  });

  testWidgets('K10: below the tiles reads the tip about tapping or '
      'saying what you take', (tester) async {
    await openGuide(tester, harness, assignedRecipe(), 1);

    expect(textExactly(_hint), findsOneWidget);
    await close(tester);
  });

  testWidgets('K10: a step to which the AI assigned no line shows no '
      'tile', (tester) async {
    await openGuide(tester, harness, assignedRecipe(), 0);

    expect(allTiles, findsNothing);
    await close(tester);
  });
}
