import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_choice_sheet.dart';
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
    expect(textIn(_sheet, 'Regal'), findsOneWidget);
    expect(textIn(_sheet, 'Als Favorit speichern'), findsOneWidget);
    expect(textIn(_sheet, 'Von der Liste nehmen'), findsOneWidget);
    expect(
      textIn(_sheet, 'In den Wagen'),
      findsNothing,
      reason: 'a tap on the tile already ticks it off',
    );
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

  testWidgets('K12: Von der Liste nehmen removes the entry', (tester) async {
    final app = await pumpShoppingPage(tester, items: [entry('Eier')]);
    await longPressAndSettle(tester, tileOf('Eier'));

    await tester.tap(find.text('Von der Liste nehmen'));
    await settle(tester);
    // Changed 2026-12-17 (K12, K95): the question comes first; its row
    // takes the entry off the list.
    await tester.tap(find.byKey(AppChoiceSheet.choiceKey(0)));
    await settle(tester);

    expect(tileOf('Eier'), findsNothing);
    expect(cartChipOf('Eier'), findsNothing);
    final stillThere = (await app.stored()).where(
      (item) => item.name == 'Eier' && !item.isArchived,
    );
    expect(stillThere, isEmpty);
  });

  testWidgets(
    'K13: the button Als Favorit speichern, without the old sentence',
    (tester) async {
      await _openMilkDetails(tester);
      expect(textIn(_sheet, 'Als Favorit speichern'), findsOneWidget);
      expect(
        textIn(_sheet, 'Bleibt gespeichert, auch wenn die Liste leer ist'),
        findsNothing,
      );
    },
  );

  testWidgets('K13: Dauerauftrag row reads quantity, interval and next date', (
    tester,
  ) async {
    await _openMilkDetails(
      tester,
      repeatEveryDays: 7,
      repeatQuantity: 2,
      // The year is not part of the criterion; a later year keeps the real
      // clock from renewing the due date.
      nextDueDate: DateTime(2027, 11, 17),
    );
    expect(textIn(_sheet, 'Dauerauftrag'), findsWidgets);
    // Fixed: the three parts. Capitals, separators and layout are not.
    final row = find.descendant(
      of: _sheet,
      matching: find.byWidgetPredicate((widget) {
        if (widget is! Text) return false;
        final text = (widget.data ?? widget.textSpan?.toPlainText() ?? '')
            .toLowerCase();
        return text.contains('2 stück') &&
            text.contains('alle 7 tage') &&
            text.contains('17.11.');
      }, description: 'a text with "2 Stück", "alle 7 Tage" and "17.11."'),
    );
    expect(row, findsOneWidget);
    expect(textIn(_sheet, 'Als Favorit speichern'), findsOneWidget);
  });
}
