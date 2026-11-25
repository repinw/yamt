import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import '../acceptance/acceptance_harness.dart';

List<String> _openNames(ShoppingAcceptance app) => [
  for (final item in app.repository.savedItems)
    if (item.isOpen) item.name,
];

ShoppingListItem _stored(ShoppingAcceptance app, String name) =>
    app.repository.savedItems.singleWhere((item) => item.name == name);

void main() {
  testWidgets('a double tap on "+ X" takes it back once and later adds work', (
    tester,
  ) async {
    final app = await pumpShoppingPage(tester);
    await openAddLine(tester);
    await typeAndSubmit(tester, 'Brot');
    await typeAndSubmit(tester, 'Eier');
    final eggs = find.byKey(ShoppingListPageKeys.addSheetAdded(1));
    expect(eggs, findsOneWidget);

    await tester.tap(eggs);
    await tester.tap(eggs);
    await settle(tester);
    await typeAndSubmit(tester, 'Skyr');

    expect(tester.takeException(), isNull);
    expect(_openNames(app), ['Brot', 'Skyr']);
    expect(addedLabel('Eier'), findsNothing);
    expect(addedLabel('Skyr'), findsOneWidget);
  });

  testWidgets('"Milch, Eier, Brot," then the cross with a slow save puts all '
      'three on the list', (tester) async {
    final app = await pumpShoppingPage(tester);
    app.repository.saveDelay = const Duration(milliseconds: 300);
    await openAddLine(tester);

    await tester.enterText(addInput, 'Milch, Eier, Brot,');
    await tester.pump();
    await tester.tap(closeIconIn(addLine).first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await settle(tester);

    expect(addLine, findsNothing);
    expect(_openNames(app)..sort(), ['Brot', 'Eier', 'Milch']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a comma between two digits does not split "1,5 l Milch"', (
    tester,
  ) async {
    final app = await pumpShoppingPage(tester);
    await openAddLine(tester);

    await typeInAddField(tester, '1,5 l Milch');

    expect(addInputText(tester), '1,5 l Milch');
    expect(app.repository.savedItems, isEmpty);
    expect(find.textContaining('+ '), findsNothing);
  });

  testWidgets('a comma after a word still splits and keeps the rest', (
    tester,
  ) async {
    final app = await pumpShoppingPage(tester);
    await openAddLine(tester);

    await typeInAddField(tester, 'Milch, 1,5 l Eier');

    expect(_openNames(app), ['Milch']);
    expect(addInputText(tester), '1,5 l Eier');
  });

  group('a typed other form of a listed product raises it', () {
    // Typed form, product on the list, and the catalog product that must not
    // be added instead.
    final rows = <(String, String, String)>[
      ('Banane', 'Bananen', 'Bananenchips'),
      ('Tomate', 'Tomaten', 'Tomatenmark'),
      ('Zwiebel', 'Zwiebeln', 'Frühlingszwiebeln'),
      ('Gurken', 'Gurke', 'Gurkensalat'),
    ];
    for (final (typed, listed, other) in rows) {
      testWidgets('"$typed" + Enter raises "$listed", adds no "$other"', (
        tester,
      ) async {
        final app = await pumpShoppingPage(tester, items: [entry(listed)]);
        await openAddLine(tester);

        await typeAndSubmit(tester, typed);

        expect(_openNames(app), [listed]);
        expect(_stored(app, listed).quantity, 2);
        expect(
          app.repository.savedItems.where((item) => item.name == other),
          isEmpty,
        );
      });
    }
  });

  testWidgets('"Fertig" shows at text scale 2 with an entry ticked and the '
      'add line closed', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpShoppingPage(
      tester,
      wrap: (page) => Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: page,
        ),
      ),
      items: [entry('Milch', isDone: true), entry('Eier')],
    );

    expect(find.byKey(ShoppingListPageKeys.finishButton), findsOneWidget);
    expect(
      find.byKey(ShoppingListPageKeys.finishButton).hitTestable(),
      findsOneWidget,
    );
    expect(find.byKey(ShoppingListPageKeys.addButton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
