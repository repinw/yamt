import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import 'acceptance_harness.dart';

Finder get _sheet => find.byType(BottomSheet);

final _plusIcons = <IconData>{
  Icons.add,
  Icons.add_circle_outline,
  Icons.add_rounded,
};
final _minusIcons = <IconData>{
  Icons.remove,
  Icons.remove_circle_outline,
  Icons.remove_rounded,
};

Finder _iconButton(Set<IconData> icons) => find.descendant(
  of: _sheet,
  matching: find.byWidgetPredicate(
    (widget) => widget is Icon && icons.contains(widget.icon),
  ),
);

Future<ShoppingAcceptance> _openMilkDetails(
  WidgetTester tester, {
  String? brand,
  int quantity = 2,
  bool isFavorite = false,
  int repeatEveryDays = 0,
  int repeatQuantity = 1,
  DateTime? nextDueDate,
}) async {
  final app = await pumpShoppingPage(
    tester,
    items: [
      entry(
        'Milch',
        brand: brand,
        quantity: quantity,
        isFavorite: isFavorite,
        repeatEveryDays: repeatEveryDays,
        repeatQuantity: repeatQuantity,
        nextDueDate: nextDueDate,
      ),
    ],
  );
  await longPressAndSettle(tester, tileOf('Milch'));
  return app;
}

void main() {
  testWidgets('K9: a long press opens the details of an entry', (tester) async {
    await _openMilkDetails(tester, brand: 'Berchtesgadener');

    expect(_sheet, findsOneWidget);
    expect(textIn(_sheet, 'Milch'), findsOneWidget);
    expect(textIn(_sheet, 'Berchtesgadener'), findsOneWidget);
    expect(textIn(_sheet, 'Kühlregal'), findsOneWidget);
    expect(
      textIn(_sheet, '2'),
      findsOneWidget,
      reason: 'the quantity 2 stands in the sheet',
    );
    expect(_iconButton(_minusIcons), findsOneWidget);
    expect(_iconButton(_plusIcons), findsOneWidget);
    expect(textIn(_sheet, 'Dauerauftrag'), findsOneWidget);
    expect(textIn(_sheet, 'Favorit'), findsOneWidget);
    expect(textIn(_sheet, 'Regal'), findsOneWidget);
    expect(textIn(_sheet, 'Von der Liste nehmen'), findsOneWidget);
    expect(textIn(_sheet, 'In den Wagen'), findsOneWidget);
  });

  testWidgets(
    'K10: plus in the details raises the quantity on sheet and tile',
    (tester) async {
      await _openMilkDetails(tester, brand: 'Berchtesgadener');

      await tester.tap(_iconButton(_plusIcons));
      await settle(tester);

      expect(textIn(_sheet, '3'), findsOneWidget);
      expect(
        tester
            .widget<Text>(
              find.byKey(ShoppingListPageKeys.tileQuantity('Milch')),
            )
            .data,
        '3',
      );
    },
  );

  testWidgets('K11: In den Wagen in the details ticks the entry off', (
    tester,
  ) async {
    await _openMilkDetails(tester);

    await tester.tap(find.text('In den Wagen'));
    await settle(tester);

    expect(cartChipOf('Milch'), findsOneWidget);
    expect(tileOf('Milch'), findsNothing);
  });

  testWidgets('K12: Von der Liste nehmen removes the entry', (tester) async {
    final app = await pumpShoppingPage(tester, items: [entry('Eier')]);
    await longPressAndSettle(tester, tileOf('Eier'));

    await tester.tap(find.text('Von der Liste nehmen'));
    await settle(tester);

    expect(tileOf('Eier'), findsNothing);
    expect(cartChipOf('Eier'), findsNothing);
    final stillThere = (await app.stored()).where(
      (item) => item.name == 'Eier' && !item.isArchived,
    );
    expect(stillThere, isEmpty);
  });

  testWidgets('K13: Favorit row says it stays saved', (tester) async {
    await _openMilkDetails(tester);
    expect(
      textIn(_sheet, 'Bleibt gespeichert, auch wenn die Liste leer ist'),
      findsOneWidget,
    );
  });

  testWidgets('K13: Dauerauftrag row shows quantity, interval and next date', (
    tester,
  ) async {
    // A due date far ahead, so that the real clock does not renew it.
    await _openMilkDetails(
      tester,
      repeatEveryDays: 7,
      repeatQuantity: 2,
      nextDueDate: DateTime(2035, 11, 17),
    );
    final shown = tester
        .widgetList<Text>(
          find.descendant(of: _sheet, matching: find.byType(Text)),
        )
        .map((text) => (text.data ?? '').toLowerCase())
        .join('\n');
    expect(shown, contains('2 stück alle 7 tage'));
    expect(shown, matches(RegExp(r'nächster termin:? 17\.11\.', dotAll: true)));
  });
}
