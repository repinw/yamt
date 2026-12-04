// R2: a row tap opens "Vorbereiten" at that ingredient.
//
// Red for the right reason: today a tap on an ingredient row does nothing,
// so "Vorbereiten" never opens and the card "Hast du das da?" is missing.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_assign_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_item_picker_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import 'acceptance_harness.dart';

const _lines = ['1 kg Kartoffeln', '1 l Gemüsebrühe', '2 Zwiebeln'];

void main() {
  final soup = savedRecipe(
    id: 'soup',
    name: 'Kartoffelsuppe',
    portions: 4,
    lines: _lines,
    assignment: assignmentOf(
      _lines,
      const [],
      symbols: const ['vegetable', 'can', 'herb'],
    ),
  );

  Finder broth() => find.descendant(
    of: find.byKey(const ValueKey<String>('recipe-ingredient-1')),
    matching: find.textContaining('Gemüsebrühe', findRichText: true),
  );

  Future<CookbookAcceptance> openSoup(WidgetTester tester) async {
    final app = await CookbookAcceptance.open(
      recipes: [soup],
      stock: [
        stockNamed('k', 'Kartoffeln'),
        stockNamed(
          'b',
          'Gemüsebrühe',
          imageUrl: 'https://example.test/bruehe.jpg',
          unit: InventoryAmountUnit.milliliter,
        ),
      ],
    );
    await app.start(tester);
    await app.openRecipe(tester, 'soup');
    expect(broth(), findsOneWidget, reason: 'The row "1 l Gemüsebrühe".');
    return app;
  }

  testWidgets(
    'R2: a tap on "1 l Gemüsebrühe" opens "Hast du das da?" for that line, '
    'and the tap chooses nothing',
    (tester) async {
      final app = await openSoup(tester);

      await tester.tap(broth());
      await app.settle(tester);

      expect(textIgnoringCase('Hast du das da?'), findsOneWidget);
      final card = find.byKey(KochmodusAssignStep.cardKey);
      expect(card, findsOneWidget);
      expect(
        find.descendant(
          of: card,
          matching: find.textContaining('Gemüsebrühe', findRichText: true),
        ),
        findsOneWidget,
        reason: 'The card asks for the tapped line.',
      );
      expect(
        find.descendant(
          of: card,
          matching: find.textContaining('Kartoffeln', findRichText: true),
        ),
        findsNothing,
        reason: 'Not for the first line of the recipe.',
      );
      final run = await tester.runAsync(
        () => app.kitchen.runs.load('recipe-soup'),
      );
      expect(
        (run?.lines ?? const []).where(
          (line) => line.settlement is LineAssigned,
        ),
        isEmpty,
        reason: 'The tap itself assigns no Vorrat item.',
      );
      await app.drainImageCache(tester);
    },
  );

  testWidgets(
    'R2: after "Hab ich" with an item with a photo the row shows the photo '
    'and "Aus deinem Vorrat gewählt"',
    (tester) async {
      final app = await openSoup(tester);
      await tester.tap(broth());
      await app.settle(tester);
      expect(textIgnoringCase('Hast du das da?'), findsOneWidget);

      await tester.tap(find.byKey(KochmodusCardAnswers.haveKey));
      await app.settle(tester);
      await tester.tap(find.byKey(KochmodusItemPickerSheet.rowKey('b')));
      await app.settle(tester);
      app.router.pop();
      await app.settle(tester);

      final row = find.byKey(const ValueKey<String>('recipe-ingredient-1'));
      expect(row, findsOneWidget);
      expect(
        find.descendant(of: row, matching: find.byType(AppCachedNetworkImage)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: row,
          matching: find.text('Aus deinem Vorrat gewählt'),
        ),
        findsOneWidget,
      );
      await app.drainImageCache(tester);
    },
  );
}
