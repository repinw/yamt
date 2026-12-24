import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import '../../inventory/acceptance/eat_dock_handles.dart';
import 'rueckfrage_harness_a.dart';

// Source: D6, RA2 and RA4 in lib/features/diary/CRITERIA.md (Rückfrage vor
// Datenverlust). The entry is "Haferflocken", 50 g; German texts.

enum _Leave { closeButton, back }

Future<void> _leave(WidgetTester tester, _Leave how) => switch (how) {
  _Leave.closeButton => tapDetailsClose(tester),
  _Leave.back => detailsBack(tester),
};

void _expectDiscardQuestion(WidgetTester tester) {
  expectQuestion(
    tester,
    title: 'Änderungen verwerfen?',
    deed: 'Verwerfen',
    sentence: 'Der Eintrag bleibt, wie er war.',
    safe: safeContinue,
  );
  expect(detailsPageIsOpen(), isTrue, reason: 'the page waits below');
}

void main() {
  for (final how in _Leave.values) {
    group('D6 (${how.name})', () {
      testWidgets('D6: nothing changed closes at once, no question', (
        tester,
      ) async {
        await openEntryDetails(tester, [oatsEntry()]);

        await _leave(tester, how);

        expect(questionIsOpen(), isFalse);
        expect(detailsPageIsOpen(), isFalse);
      });

      testWidgets('D6: a changed amount (80 g) asks first', (tester) async {
        final log = await openEntryDetails(tester, [oatsEntry()]);
        await typeAmount(tester, '80');

        await _leave(tester, how);

        _expectDiscardQuestion(tester);
        expect(log.entries.single.consumedAmount, 50);
      });

      testWidgets('D6: 80 g changed back to 50 g closes without a question', (
        tester,
      ) async {
        await openEntryDetails(tester, [oatsEntry()]);
        await typeAmount(tester, '80');
        await typeAmount(tester, '50');

        await _leave(tester, how);
        if (detailsPageIsOpen() && !questionIsOpen()) {
          // The first back only closes the keyboard (K138); the next leaves.
          await _leave(tester, how);
        }

        expect(questionIsOpen(), isFalse);
        expect(detailsPageIsOpen(), isFalse);
      });

      testWidgets('D6: a cleared amount field asks first', (tester) async {
        await openEntryDetails(tester, [oatsEntry()]);
        await typeAmount(tester, '');

        await _leave(tester, how);

        _expectDiscardQuestion(tester);
      });

      testWidgets(
        'D6: only moved to Abendessen (saved at once) closes, no question',
        (tester) async {
          final log = await openEntryDetails(tester, [oatsEntry()]);
          await pickMeal(tester, 'Abendessen');
          expect(log.entries.single.mealType, MealType.dinner);

          await _leave(tester, how);

          expect(questionIsOpen(), isFalse);
          expect(detailsPageIsOpen(), isFalse);
        },
      );
    });
  }

  group('D6/RA2/RA4: what the question does', () {
    testWidgets('D6: "Verwerfen" closes the page and the entry keeps 50 g', (
      tester,
    ) async {
      final log = await openEntryDetails(tester, [oatsEntry()]);
      await typeAmount(tester, '80');
      await tapDetailsClose(tester);
      _expectDiscardQuestion(tester);

      await tapDeed(tester);

      expect(questionIsOpen(), isFalse);
      expect(detailsPageIsOpen(), isFalse);
      expect(log.entries.single.consumedAmount, 50);
    });

    for (final way in QuestionWayOut.values) {
      testWidgets('D6: ${way.name} keeps the page open with 80 g', (
        tester,
      ) async {
        final log = await openEntryDetails(tester, [oatsEntry()]);
        await typeAmount(tester, '80');
        await tapDetailsClose(tester);
        _expectDiscardQuestion(tester);

        await leaveQuestionBy(tester, way);

        expect(questionIsOpen(), isFalse);
        expect(detailsPageIsOpen(), isTrue);
        expect(amountText(tester), '80');
        expect(log.entries.single.consumedAmount, 50);
      });
    }

    testWidgets('D6: saving the amount closes without a question', (
      tester,
    ) async {
      final log = await openEntryDetails(tester, [oatsEntry()]);
      await typeAmount(tester, '80');

      await tester.tap(find.byKey(eatDockMainButtonKey));
      await tester.pumpAndSettle();

      expect(questionIsOpen(), isFalse);
      expect(detailsPageIsOpen(), isFalse);
      expect(log.entries.single.consumedAmount, 80);
    });
  });
}
