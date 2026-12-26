// I2: an edited line keeps its icon only while its food stays, on the edit
// page and on the page of the Fassung that "Bearbeiten" saves (F9, F10).
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/item_icon_finders.dart';
import 'edit_harness.dart';

const _lines = ['200 g Nudeln', '1 Zwiebel'];

PreparedMeal _recipe() => originalRecipe().copyWith(
  recipeIngredients: _lines,
  ignoredRecipeIngredients: const <String>[],
  recipeIngredientAmountConversions: const {},
  recipeLineWeights: const {},
  recipeEstimate: estimateOf(_lines, 4, values: const [100.0, 100.0]),
  recipeAiAssignment: null,
);

void main() {
  FakeItemIconServer server() => FakeItemIconServer(
    answers: {'Nudeln': 'reis', 'Zwiebel': 'zwiebel', 'Knoblauch': 'knoblauch'},
  );

  Finder pageRow(int i) => find.byKey(key('recipe-ingredient-$i'));

  Future<EditApp> open(WidgetTester tester, FakeItemIconServer server) async {
    final edit = await openEditor(
      tester,
      recipes: [_recipe()],
      extraOverrides: [iconServerOverride(server)],
    );
    expect(iconIn(edit.row(1), 'zwiebel'), findsOneWidget);
    return edit;
  }

  testWidgets('I2: "1 Zwiebel" becomes "2 Zwiebel": `zwiebel` stays and '
      'nothing is sent', (tester) async {
    final fake = server();
    final edit = await open(tester, fake);
    final before = List.of(fake.askedNames);

    await edit.setAmount(1, '2');

    expect(edit.rowText(1), contains('Zwiebel'));
    expect(iconIn(edit.row(1), 'zwiebel'), findsOneWidget);
    await edit.next();
    await edit.tapLabel('Als neue Fassung');

    expect(iconIn(pageRow(1), 'zwiebel'), findsOneWidget);
    expect(fake.askedNames, before, reason: 'Nothing new is sent.');
  });

  testWidgets('I2: "1 Zwiebel" swapped for "Knoblauch": "K", then '
      '`knoblauch`; "Knoblauch" is sent once', (tester) async {
    final fake = server();
    final edit = await open(tester, fake);
    fake.hold();

    await edit.swap(1, 'Knoblauch');

    expect(letterIn(edit.row(1), 'K'), findsOneWidget);
    expect(iconIn(edit.row(1), 'zwiebel'), findsNothing);
    await edit.next();
    await edit.tapLabel('Als neue Fassung');
    expect(letterIn(pageRow(1), 'K'), findsOneWidget);
    expect(iconIn(pageRow(1), 'zwiebel'), findsNothing);

    fake.release();
    await edit.pump();

    expect(iconIn(pageRow(1), 'knoblauch'), findsOneWidget);
    expect(fake.askedNames.where((name) => name == 'Knoblauch'), hasLength(1));
  });
}
