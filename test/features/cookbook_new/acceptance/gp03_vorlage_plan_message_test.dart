// GP3 in lib/features/diary/CRITERIA.md: the message after planning a Vorlage
// from its Kochbuch card names the Vorlage and the day.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_plan_flow.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/cookbook_entry_ink_well.dart';

import 'list_harness.dart';
import 'recipe_plan_harness.dart';

void main() {
  // Today is the 23rd.
  for (final (day, message) in [
    ('23', 'Frühstücks-Bowl für heute geplant'),
    ('24', 'Frühstücks-Bowl für morgen geplant'),
  ]) {
    testWidgets('GP3: the message names the Vorlage: "$message"', (
      tester,
    ) async {
      final world = await PlanWorld.open(
        tester,
        recipes: [listVorlage('bowl', 'Frühstücks-Bowl')],
      );
      await world.start(tester);
      await world.app.chooseRow(tester, CardRow.templates);
      await tester.longPress(find.byKey(ListKeys.card('bowl')));
      await world.app.settle(tester);
      await tester.tap(find.byKey(CookbookEntryInkWell.planKey));
      await world.app.settle(tester);
      await tester.tap(find.text(day));
      await tester.tap(find.text('OK'));
      await world.app.settle(tester);

      expect(
        find.descendant(
          of: find.byKey(RecipePlanFlow.snackBarKey),
          matching: find.text(message),
        ),
        findsOneWidget,
      );
    });
  }
}
