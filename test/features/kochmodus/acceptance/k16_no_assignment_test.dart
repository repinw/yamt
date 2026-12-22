import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_assign_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_guide_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_ingredient_row.dart';

import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/item_icon_finders.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'recipe_step_acceptance_harness.dart';

// A recipe the AI gave no answer for: no step assignment.
final PreparedMeal _unassigned = assignedRecipe(assigned: false);

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Finder row(int i) => find.byKey(KochmodusIngredientRow.rowKey('line-$i'));

  testWidgets('K16: every row and the card show the drawn icon of their line, '
      'as with an AI answer', (tester) async {
    // Changed 2026-12-22 (#967): no "general symbol" any more; the icon comes
    // from the server, not from the AI. Nothing fits "Thunfisch".
    final server = FakeItemIconServer(
      answers: {
        'Nudeln': 'reis',
        'Zwiebel': 'zwiebel',
        'Mais': 'mais',
        'Mayonnaise': 'joghurt',
      },
    );
    harness.extraOverrides = [iconServerOverride(server)];
    await openPrepare(
      tester,
      harness,
      _unassigned,
      page: const KochmodusAssignPage(recipeId: 't1'),
    );
    await pumpUntil(tester, () => server.askedNames.isNotEmpty);
    await harness.idle(tester);

    const icons = ['reis', 'zwiebel', null, 'mais', 'joghurt'];
    const letters = ['N', 'Z', 'T', 'M', 'M'];
    for (var i = 0; i < noodleLines.length; i++) {
      final icon = icons[i];
      if (icon == null) {
        expect(letterIn(row(i), letters[i]), findsOneWidget, reason: 'row $i');
        expect(anyIconIn(row(i)), findsNothing, reason: 'row $i');
      } else {
        expect(iconIn(row(i), icon), findsOneWidget, reason: 'row $i');
      }
    }
    // The card asks about the first open line, "200 g Nudeln".
    expect(
      iconIn(find.byKey(KochmodusAssignStep.cardKey), 'reis'),
      findsOneWidget,
    );
  });

  testWidgets('K16: without any icon every row and the card show their '
      'letter, no general symbol', (tester) async {
    final server = FakeItemIconServer()
      ..postFault = IconServerFault.unreachable;
    harness.extraOverrides = [iconServerOverride(server)];
    await openPrepare(
      tester,
      harness,
      _unassigned,
      page: const KochmodusAssignPage(recipeId: 't1'),
    );
    await harness.idle(tester);

    const letters = ['N', 'Z', 'T', 'M', 'M'];
    for (var i = 0; i < noodleLines.length; i++) {
      expect(letterIn(row(i), letters[i]), findsOneWidget, reason: 'row $i');
      expect(anyIconIn(row(i)), findsNothing, reason: 'row $i');
    }
    expect(
      letterIn(find.byKey(KochmodusAssignStep.cardKey), 'N'),
      findsOneWidget,
    );
  });

  for (var index = 0; index < noodleSteps.length; index++) {
    testWidgets('K16: step ${index + 1} shows its sentence unchanged and '
        'no tile', (tester) async {
      await openGuide(tester, harness, _unassigned, index);

      expect(sentence(noodleSteps[index]), findsOneWidget);
      expect(allTiles, findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('K16: cooking works to the last step', (tester) async {
    await openGuide(tester, harness, _unassigned, 0);

    for (var i = 1; i < noodleSteps.length; i++) {
      await tester.tap(find.byKey(KochmodusGuideStep.nextKey));
      await harness.idle(tester);
      expect(sentence(noodleSteps[i]), findsOneWidget);
    }
    expect(find.byKey(KochmodusGuideStep.portionKey), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
