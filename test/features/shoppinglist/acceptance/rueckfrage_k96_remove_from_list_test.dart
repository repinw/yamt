import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'acceptance_harness.dart';

// Source: K96 in lib/features/shoppinglist/CRITERIA.md, section "Rückfrage
// vor Datenverlust" (Decision A; diary RA1, RA2, RA3), K12 and K72 (changed
// 2026-12-22: the sheet opens by a tap and has "Fertig"). Not tested (phone
// only): how the question looks above the details sheet.

Finder get _sheet => find.byType(BottomSheet);

Future<ShoppingAcceptance> _openDetails(WidgetTester tester) async {
  final app = await pumpListPage(
    tester,
    stored: [storedEntry('Eier', quantity: 10)],
  );
  await openEntrySheet(tester, 'Eier');
  expect(find.text('Von der Liste nehmen'), findsOneWidget);
  return app;
}

Future<void> _tapRemove(WidgetTester tester) =>
    tapAndSettle(tester, find.text('Von der Liste nehmen'));

Future<int?> _storedQuantity(ShoppingAcceptance app) async {
  final eggs = (await app.stored()).where(
    (item) => item.name == 'Eier' && item.isOpen,
  );
  return eggs.isEmpty ? null : eggs.single.quantity;
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K96: "Von der Liste nehmen" opens the question above the '
      'details sheet; "Eier" is still on the list', (tester) async {
    final app = await _openDetails(tester);

    await _tapRemove(tester);

    expectQuestion(
      tester,
      title: 'Eier von der Liste nehmen?',
      deed: 'Von der Liste nehmen',
      sentence: 'Wir löschen den Eintrag von der Einkaufsliste.',
      safe: safeKeep,
    );
    expect(await _storedQuantity(app), 10);
    expect(homeTile('Eier'), findsOneWidget);
  });

  testWidgets('K96/K12: the row takes "Eier" off the list, both sheets '
      'close, no "Rückgängig"', (tester) async {
    final app = await _openDetails(tester);
    await _tapRemove(tester);

    await tapDeed(tester);
    await settle(tester);

    expect(questionIsOpen(), isFalse);
    expect(find.text('Von der Liste nehmen'), findsNothing);
    expect(_sheet, findsNothing);
    expect(homeTile('Eier'), findsNothing);
    expect(await _storedQuantity(app), isNull);
    expect(find.text('Rückgängig'), findsNothing);
  });

  for (final way in QuestionWayOut.values) {
    testWidgets('K96: ${way.name} closes only the question; the details '
        'sheet of "Eier" stays open, "Eier" stays with 10', (tester) async {
      final app = await _openDetails(tester);
      await _tapRemove(tester);
      expect(questionIsOpen(), isTrue, reason: 'the question opened');

      await leaveQuestionBy(tester, way);

      expect(questionIsOpen(), isFalse);
      expect(
        find.text('Von der Liste nehmen'),
        findsOneWidget,
        reason: 'the details sheet is still open',
      );
      expect(await _storedQuantity(app), 10);
      expect(homeTile('Eier'), findsOneWidget);
    });
  }

  testWidgets('K96: "+", "Als Favorit speichern" and closing the sheet with '
      '"Fertig" ask nothing', (tester) async {
    final app = await _openDetails(tester);

    await tester.tap(
      find.descendant(
        of: _sheet,
        matching: find.byWidgetPredicate(
          (widget) => widget is Icon && plusIcons.contains(widget.icon),
        ),
      ),
    );
    await settle(tester);
    expect(questionIsOpen(), isFalse);
    await tapAndSettle(tester, find.text('Als Favorit speichern'));
    expect(questionIsOpen(), isFalse);
    await tapAndSettle(tester, keyed('shopping_list_sheet_done'));

    expect(questionIsOpen(), isFalse);
    expect(_sheet, findsNothing);
    expect(await _storedQuantity(app), 11);
  });
}
