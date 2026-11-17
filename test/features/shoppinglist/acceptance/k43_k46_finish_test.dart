import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import 'acceptance_harness.dart';

final List<ShoppingListItem> _trip = [
  entry('Hackfleisch', isDone: true),
  entry('Brot', quantity: 2, isDone: true),
  entry('Spülmittel', isDone: true),
  for (var i = 1; i <= 6; i++) entry('Offen $i'),
];

Future<void> _openFinishPage(WidgetTester tester) async {
  await tapAndSettle(tester, find.byKey(ShoppingListPageKeys.finishButton));
}

Finder get _finishPage => find.ancestor(
  of: find.byKey(ShoppingListPageKeys.finishConfirmButton),
  matching: find.byType(Scaffold),
);

void main() {
  testWidgets('K43: Fertig opens the finish page with the ticked entries', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpShoppingPage(tester, items: _trip);

    await _openFinishPage(tester);

    expect(find.text('Einkauf abschließen'), findsWidgets);
    expect(find.text('3 Artikel erledigt'), findsOneWidget);
    for (final (name, count) in [
      ('Hackfleisch', '1×'),
      ('Brot', '2×'),
      ('Spülmittel', '1×'),
    ]) {
      final row = find.widgetWithText(ListTile, name);
      expect(row, findsOneWidget, reason: name);
      expect(textIn(row, count), findsOneWidget, reason: '$name $count');
    }
    expect(
      textWords(
        '6 Artikel bleiben offen und stehen beim nächsten Einkauf wieder oben.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('K44: finishing removes the ticked entries only', (tester) async {
    useTallScreen(tester);
    final app = await pumpShoppingPage(tester, items: _trip);
    await _openFinishPage(tester);

    await tapAndSettle(
      tester,
      find.byKey(ShoppingListPageKeys.finishConfirmButton),
    );

    final onList = [
      for (final item in await app.stored())
        if (!item.isArchived) item.name,
    ];
    expect(onList.toSet(), {for (var i = 1; i <= 6; i++) 'Offen $i'});
    expect(cartChipOf('Brot'), findsNothing);
    expect(tileOf('Offen 1'), findsOneWidget);
  });

  testWidgets(
    'K45: one main button, no receipt scan, a hint about the Vorrat',
    (tester) async {
      useTallScreen(tester);
      await pumpShoppingPage(tester, items: _trip);

      await _openFinishPage(tester);

      expect(
        find.descendant(of: _finishPage, matching: find.byType(FilledButton)),
        findsOneWidget,
      );
      expect(
        textIn(
          find.byKey(ShoppingListPageKeys.finishConfirmButton),
          'Einkauf abschließen',
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: _finishPage, matching: find.byType(OutlinedButton)),
        findsNothing,
      );
      expect(
        find.descendant(of: _finishPage, matching: find.byType(TextButton)),
        findsNothing,
      );
      expect(find.textContaining('scannen'), findsNothing);
      expect(find.textContaining('zuordnen'), findsNothing);
      expect(find.textContaining('Vorrat'), findsOneWidget);
      expect(find.textContaining('Beleg'), findsOneWidget);
    },
  );

  testWidgets(
    'K46: a ticked favorite stays a favorite that one tap puts back',
    (tester) async {
      useTallScreen(tester);
      final app = await pumpShoppingPage(
        tester,
        items: [entry('Brot', isFavorite: true, isDone: true), entry('Milch')],
      );
      await _openFinishPage(tester);
      await tapAndSettle(
        tester,
        find.byKey(ShoppingListPageKeys.finishConfirmButton),
      );

      expect(tileOf('Brot'), findsNothing);
      expect(cartChipOf('Brot'), findsNothing);
      final bread = await app.storedNamed('Brot');
      expect(bread, isNotNull);
      expect(bread!.isFavorite, isTrue);
      expect(bread.isOpen, isFalse);

      final saved = find.byKey(const ValueKey('saved-products'));
      final row = find.descendant(
        of: saved,
        matching: find.widgetWithText(ListTile, 'Brot'),
      );
      await tapAndSettle(
        tester,
        find.descendant(of: row, matching: find.byIcon(Icons.add)),
      );

      expect(tileOf('Brot'), findsOneWidget);
      expect((await app.storedNamed('Brot'))!.isOpen, isTrue);
    },
  );
}
