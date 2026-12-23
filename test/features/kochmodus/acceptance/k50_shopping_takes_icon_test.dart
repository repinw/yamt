// K50: a line that the cooking mode puts on the shopping list takes its icon
// along, and its name is not sent to the server again (#967, core widgets
// G15).
//
// What the test sees is what the list stores: the entry's `icon` (the
// contract field `ShoppingListItem.icon`). How the shopping page draws it is
// the business of the shopping list criteria (K7, K89).
//
// Red for the right reason: the entry is stored without an icon today, and
// the server is never asked. The file does not compile until the builder
// adds `itemIconHttpClientProvider` and `ShoppingListItem.icon`.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_ingredient_row.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_ready_card.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';

import '../../../helpers/fake_item_icon_server.dart';
import '../../../helpers/item_icon_finders.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'recipe_step_acceptance_harness.dart';

void main() {
  testWidgets('K50: "Kaufen" puts "1 Dose Mais" on the list with the icon '
      '`mais`; "Mais" is not sent again', (tester) async {
    final harness = await KochmodusCookingHarness.open();
    final server = FakeItemIconServer(answers: {'Mais': 'mais'});
    final list = FakeShoppingListRepository();
    addTearDown(list.dispose);
    harness.extraOverrides = [
      iconServerOverride(server),
      shoppingListRepositoryProvider.overrideWithValue(list),
    ];
    await openPrepare(
      tester,
      harness,
      assignedRecipe(
        ingredients: const ['1 Dose Mais'],
        steps: const ['Mais erhitzen.'],
        assigned: false,
        stepLines: const [[]],
        lineWeights: const {},
      ),
      stock: const [],
      page: const KochmodusAssignPage(recipeId: 't1'),
    );
    await pumpUntil(tester, () => server.askedNames.isNotEmpty);
    await harness.idle(tester);
    final row = find.byKey(KochmodusIngredientRow.rowKey('line-0'));
    expect(
      iconIn(row, 'mais'),
      findsOneWidget,
      reason: 'Given: it shows mais.',
    );
    final askedBefore = server.askedNames.length;

    await tester.tap(find.byKey(KochmodusCardAnswers.shopKey));
    await harness.idle(tester);
    await tester.tap(find.byKey(KochmodusReadyCard.mainKey));
    await harness.idle(tester);

    final entries = await tester.runAsync(list.readAll);
    expect(entries, hasLength(1), reason: 'The line is on the list.');
    expect(entries!.single.name, contains('Mais'));
    expect(
      entries.single.icon?.name,
      'mais',
      reason: 'The entry takes the icon of the line along.',
    );
    expect(
      server.askedNames,
      hasLength(askedBefore),
      reason: 'Nothing is sent to the server again.',
    );
  });
}
