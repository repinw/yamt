import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/presentation/prepared_meal_edit_page.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'acceptance_harness.dart' show settle;
import 'meal_edit_harness.dart';
import 'rueckfrage_harness.dart';

// Source: K60 in lib/features/inventory/CRITERIA.md, section "Rückfrage vor
// Datenverlust" (Decision A; diary RA1, RA2, RA3).

const _unbundleKey = Key('eat_meal_action_unbundle');

Future<void> _tapUnbundle(WidgetTester tester) async {
  await openMeal(tester);
  final unbundle = find.byKey(_unbundleKey);
  await tester.ensureVisible(unbundle);
  await tester.tap(unbundle);
  await settle(tester);
}

void _expectQuestion(WidgetTester tester) => expectQuestion(
  tester,
  title: 'Linsensuppe auflösen?',
  deed: 'Auflösen',
  sentence:
      'Wir legen die übrigen Zutaten zurück in den Vorrat und löschen die '
      'Mahlzeit.',
  safe: safeKeep,
);

void main() {
  testWidgets('K60: "Auflösen" opens the confirm dialog and the meal is still '
      'there while it is open', (tester) async {
    final app = await pumpLinsensuppe(tester);

    await _tapUnbundle(tester);

    _expectQuestion(tester);
    expect(
      app.meals.meals,
      hasLength(1),
      reason: 'not gone before the deed button',
    );
    expect(app.meal.remainingPortions, 4);
    expect(app.stock('linsen'), 300);
    expect(app.stock('karotten'), 400);
  });

  testWidgets('K60: tap "Auflösen": the meal is gone, the ingredients are '
      'back in the Vorrat, no "Rückgängig"', (tester) async {
    final app = await pumpLinsensuppe(tester);
    await _tapUnbundle(tester);

    await tapDeed(tester);
    await settle(tester);

    expect(app.meals.meals, isEmpty);
    expect(app.stock('linsen'), 500);
    expect(app.stock('karotten'), 500);
    expect(find.text('Rückgängig'), findsNothing);
  });

  for (final way in QuestionWayOut.values) {
    testWidgets('K60: ${way.name} leaves the meal with 4 portions, the '
        'ingredients as they were and its page open', (tester) async {
      final app = await pumpLinsensuppe(tester);
      await _tapUnbundle(tester);
      expect(questionIsOpen(), isTrue);

      await leaveQuestionBy(tester, way);

      expect(questionIsOpen(), isFalse, reason: 'the question closes');
      expect(app.meals.meals, hasLength(1));
      expect(app.meal.name, 'Linsensuppe');
      expect(app.meal.remainingPortions, 4);
      expect(app.stock('linsen'), 300);
      expect(app.stock('karotten'), 400);
      expect(
        find.byKey(const Key('eat_meal_action_edit')),
        findsOneWidget,
        reason: 'the meal page stays open',
      );
      expect(find.byType(PreparedMealEditPage), findsNothing);
    });
  }
}
