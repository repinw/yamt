import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_suggestion_card.dart';

import 'acceptance_harness.dart';

Finder _card(String name) => find.widgetWithText(ShoppingSuggestionCard, name);

Finder _cross(String name) => find.descendant(
  of: _card(name),
  matching: find.byIcon(Icons.close_rounded),
);

List<String> _cardOrder(WidgetTester tester, List<String> names) {
  final lefts = {
    for (final name in names)
      if (_card(name).evaluate().isNotEmpty)
        name: tester.getTopLeft(_card(name)).dx,
  };
  return lefts.keys.toList()..sort((a, b) => lefts[a]!.compareTo(lefts[b]!));
}

void main() {
  testWidgets('K31: the Vorrat suggests used up and almost empty products', (
    tester,
  ) async {
    useTallScreen(tester, width: 1400, height: 1200);
    await pumpShoppingPage(
      tester,
      suggestions: const AsyncData([
        ShoppingSuggestion(name: 'Skyr', isOutOfStock: true),
        ShoppingSuggestion(name: 'Butter', isLowStock: true),
      ]),
    );

    expect(textIn(_card('Skyr'), 'Aufgebraucht'), findsOneWidget);
    expect(textIn(_card('Butter'), 'Fast leer'), findsOneWidget);
  });

  testWidgets('K32: the cross sends a suggestion to the end of the queue', (
    tester,
  ) async {
    useTallScreen(tester, width: 1400, height: 1200);
    await pumpShoppingPage(
      tester,
      suggestions: const AsyncData([
        ShoppingSuggestion(name: 'Skyr', isOutOfStock: true),
        ShoppingSuggestion(name: 'Haferflocken', isOutOfStock: true),
        ShoppingSuggestion(name: 'Butter', isLowStock: true),
      ]),
    );
    const names = ['Skyr', 'Haferflocken', 'Butter'];
    expect(_cardOrder(tester, names), ['Skyr', 'Haferflocken', 'Butter']);

    await tapAndSettle(tester, _cross('Skyr'));

    expect(_cardOrder(tester, names), ['Haferflocken', 'Butter', 'Skyr']);
  });

  testWidgets('K33: a tap on a suggestion puts it on the list', (tester) async {
    useTallScreen(tester, width: 1400, height: 1200);
    final app = await pumpShoppingPage(
      tester,
      suggestions: const AsyncData([
        ShoppingSuggestion(name: 'Skyr', isOutOfStock: true),
      ]),
    );

    await tapAndSettle(tester, _card('Skyr'));

    final skyr = await app.storedNamed('Skyr');
    expect(skyr, isNotNull);
    expect(skyr!.quantity, 1);
    expect(skyr.isOpen, isTrue);
    expect(_card('Skyr'), findsNothing);
    expect(find.text('Skyr'), findsOneWidget, reason: 'only the tile is left');
    expect(shelfHeading('Kühlregal'), findsOneWidget);
    expect(isAbove(tester, shelfHeading('Kühlregal'), find.text('Skyr')), true);
  });
}
