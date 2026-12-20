import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/widgets/'
    'diary_entry_delete_dialogs.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'rueckfrage_harness_a.dart';

// Source: D2 and RA1-RA3 in lib/features/diary/CRITERIA.md (Rückfrage vor
// Datenverlust). German texts.

const _row = 'Eintrag entfernen';
const _sentence = 'Wir löschen den Eintrag aus dem Tagebuch.';

Future<void> _expectConfirmDialogFor(
  WidgetTester tester,
  CalorieEntry entry,
) async {
  final log = await openEntryDetails(tester, [entry]);
  await tapRemoveEntry(tester);

  expectQuestion(
    tester,
    title: '${entry.name} entfernen?',
    deed: _row,
    sentence: _sentence,
    safe: safeKeep,
  );
  expect(log.entries, hasLength(1), reason: 'nothing is deleted yet');
  expect(detailsPageIsOpen(), isTrue);
}

/// Today's stock question shows, not the confirm dialog.
void _expectStockQuestion({String? title}) {
  expect(questionIsOpen(), isFalse, reason: 'no confirm dialog');
  expect(find.byType(AlertDialog), findsOneWidget);
  if (title != null) {
    expect(find.text(title), findsWidgets);
  }
}

void main() {
  group('D2: entries without stock get the confirm dialog', () {
    testWidgets('D2: Schnelleintrag "Kuchen" asks "Kuchen entfernen?"', (
      tester,
    ) async {
      await _expectConfirmDialogFor(tester, quickCake());
    });

    testWidgets('D2: a product eaten into the diary asks with its name', (
      tester,
    ) async {
      await _expectConfirmDialogFor(tester, oatsEntry());
    });

    testWidgets('D2: a KI estimate asks with its name', (tester) async {
      await _expectConfirmDialogFor(tester, estimatedPasta());
    });

    testWidgets('D2: a several-food entry without stock asks with its name', (
      tester,
    ) async {
      await _expectConfirmDialogFor(tester, riceBowl());
    });
  });

  group("D2: entries that took stock keep today's stock question", () {
    testWidgets('D2: eaten from the Vorrat: the stock question, no sheet', (
      tester,
    ) async {
      final log = await openEntryDetails(tester, [
        milkFromVorrat(),
      ], overrides: vorratOverrides(const VorratWithMilk(['vorrat-1'])));
      await tapRemoveEntry(tester);

      _expectStockQuestion(title: 'Eintrag entfernen');
      expect(find.byKey(diaryEntryReturnToInventoryButtonKey), findsOneWidget);
      expect(log.entries, hasLength(1));
    });

    testWidgets('D2: Vorrat item gone: the question without its item', (
      tester,
    ) async {
      await openEntryDetails(tester, [
        milkFromVorrat(),
      ], overrides: vorratOverrides(const VorratWithMilk([])));
      await tapRemoveEntry(tester);

      _expectStockQuestion(title: 'Nahrungsmittel nicht mehr im Vorrat');
    });

    testWidgets('D2: portions of a prepared meal: the stock question', (
      tester,
    ) async {
      await openEntryDetails(tester, [chiliPortions()]);
      await tapRemoveEntry(tester);

      _expectStockQuestion();
    });

    testWidgets('D2: a several-food entry with stock: the stock question', (
      tester,
    ) async {
      await openEntryDetails(tester, [
        riceBowl(fromVorrat: true),
      ], overrides: vorratOverrides(const VorratWithMilk(['vorrat-1'])));
      await tapRemoveEntry(tester);

      _expectStockQuestion(title: 'Eintrag entfernen');
    });
  });

  group('D2/RA2/RA3: what the confirm dialog does', () {
    testWidgets(
      'D2: the deed button removes the entry, closes the page, undo works',
      (tester) async {
        final log = await openEntryDetails(tester, [oatsEntry()]);
        await tapRemoveEntry(tester);
        expectQuestion(
          tester,
          title: 'Haferflocken entfernen?',
          deed: _row,
          sentence: _sentence,
          safe: safeKeep,
        );

        await tapDeed(tester);

        expect(log.entries, isEmpty);
        expect(detailsPageIsOpen(), isFalse);
        expect(find.text('Eintrag entfernt'), findsWidgets);
        expect(find.text('Rückgängig'), findsWidgets);

        await tester.tap(find.text('Rückgängig').last);
        await tester.pumpAndSettle();
        expect(log.entries.single.id, detailsEntryId);
      },
    );

    for (final way in QuestionWayOut.values) {
      testWidgets('D2: ${way.name} leaves the entry and the page', (
        tester,
      ) async {
        final log = await openEntryDetails(tester, [oatsEntry()]);
        await tapRemoveEntry(tester);
        expect(questionIsOpen(), isTrue);

        await leaveQuestionBy(tester, way);

        expect(questionIsOpen(), isFalse);
        expect(log.entries, hasLength(1));
        expect(detailsPageIsOpen(), isTrue);
        expect(find.text('Haferflocken'), findsWidgets);
        expect(find.text('Eintrag entfernt'), findsNothing);
      });
    }
  });
}
