import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'recipe_step_acceptance_harness.dart';

const _expected =
    '1 Zwiebel würfeln und mit 1 Dose Thunfisch, 1 Dose Mais und '
    '2 EL Mayonnaise verrühren.';

const _marked = [
  '1 Zwiebel',
  '1 Dose Thunfisch',
  '1 Dose Mais',
  '2 EL Mayonnaise',
];

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox.shrink());

  testWidgets('K11: the sentence of step 2 reads with the line amounts', (
    tester,
  ) async {
    await openGuide(tester, harness, assignedRecipe(), 1);

    expect(sentence(_expected), findsOneWidget);
    await close(tester);
  });

  testWidgets('K11: each of the four amounts with its food is marked', (
    tester,
  ) async {
    await openGuide(tester, harness, assignedRecipe(), 1);

    final rich = tester.widget<RichText>(sentence(_expected));
    for (final phrase in _marked) {
      expect(isMarked(rich, phrase, _marked), isTrue, reason: phrase);
    }
    await close(tester);
  });

  testWidgets('K11: the amount scales with the portions of this cooking', (
    tester,
  ) async {
    // The recipe's own portions are 4; a cooking for 8 doubles the amounts
    // in the sentence as it does in the ingredient list of the run.
    final recipe = assignedRecipe();
    await harness.stock(tester, noodleStock());
    final run = guideRun(recipe, 1).copyWith(portions: 8);
    addRecipe(harness, recipe);
    await harness.store(tester, run);
    await harness.pumpRun(tester, run.id, locale: const Locale('de'));

    expect(
      sentence(
        '1 Zwiebel würfeln und mit 1 Dose Thunfisch, 1 Dose Mais und '
        '2 EL Mayonnaise verrühren.',
      ),
      findsNothing,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            plain(widget.text.toPlainText()).contains('4 EL Mayonnaise'),
      ),
      findsOneWidget,
    );
    await close(tester);
  });
}
