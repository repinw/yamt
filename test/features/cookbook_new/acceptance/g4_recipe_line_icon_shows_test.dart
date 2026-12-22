import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/item_icon_finders.dart';
import 'assignment_harness.dart';

// G4 and G16 (#967) for a recipe line: the drawing shows as soon as the
// answer is in, whether or not storing it on the recipe works.

Finder _row(int index) =>
    find.byKey(ValueKey<String>('recipe-ingredient-$index'));

void main() {
  testWidgets('G4: "ca. 500 g Hackfleisch" shows `hack` as soon as the answer '
      'is in, also when storing it on the recipe fails', (tester) async {
    final server = FakeItemIconServer(answerForOthers: 'hack')..hold();
    final z = await AssignmentAcceptance.open(
      recipes: [
        savedRecipe(
          id: 'old',
          name: 'Alt',
          lines: const ['ca. 500 g Hackfleisch'],
        ),
      ],
    );
    z.app.extraOverrides = [
      ...z.app.extraOverrides,
      iconServerOverride(server),
    ];
    z.app.templates.failWrites = true;
    await z.app.start(tester);
    await z.app.openRecipe(tester, 'old');
    await z.app.settle(tester);
    expect(letterIn(_row(0), 'H'), findsOneWidget, reason: 'the letter first');

    server.release();
    await z.app.settle(tester);

    expect(server.askedNames, hasLength(1));
    expect(
      iconIn(_row(0), 'hack'),
      findsOneWidget,
      reason: 'the answer shows although it could not be stored',
    );
    expect(find.byType(SnackBar), findsNothing);
  });
}
