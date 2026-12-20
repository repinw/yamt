import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'rueckfrage_harness_ki.dart';

// Source: K8 in lib/features/product_search_hub/CRITERIA.md, section
// "Rückfrage vor Datenverlust" (Decision Eingabe; diary RA4). The KI search
// is a full page: its ways out are the X and system back.
//
// The criterion names the chip "Große Portion"; the app's chip reads
// "große Portion" (lower case), so the chip is found without regard to case.

/// The ways out of the editor: its X and system back.
enum _Editor { closeButton, back }

const List<_Editor> _ways = [_Editor.closeButton, _Editor.back];

Future<void> _leave(WidgetTester tester, _Editor way) async {
  if (way == _Editor.closeButton) {
    await tester.tap(find.byKey(kiCloseKey));
  } else {
    await tester.binding.handlePopRoute();
  }
  await tester.pumpAndSettle();
}

void _expectQuestion(WidgetTester tester) => expectQuestion(
  tester,
  title: 'KI-Suche verwerfen?',
  deed: 'Verwerfen',
  sentence: 'Wir speichern deine Fotos und deine Beschreibung nicht.',
  safe: safeContinue,
);

Finder get _shownPhotos => find.byWidgetPredicate(
  (widget) => widget is Image && widget.image is MemoryImage,
);

void main() {
  group('K8: no question', () {
    for (final way in _ways) {
      testWidgets('K8: ${way.name} with nothing done closes the page', (
        tester,
      ) async {
        final app = await pumpKiSearch(tester);

        await _leave(tester, way);

        expect(questionIsOpen(), isFalse);
        expect(app.closed, isTrue);
      });

      testWidgets('K8: ${way.name} after "Teller" typed and deleted again '
          'closes the page', (tester) async {
        final app = await pumpKiSearch(tester);
        await typeDescription(tester, 'Teller');
        await typeDescription(tester, '');

        await _leave(tester, way);

        expect(questionIsOpen(), isFalse);
        expect(app.closed, isTrue);
      });

      testWidgets('K8: ${way.name} on a saved KI food estimated again, '
          'nothing changed, closes the page', (tester) async {
        final app = await pumpKiSearch(tester, reestimates: true);
        expect(descriptionText(tester), 'Teller Nudeln mit Pesto');
        expect(_shownPhotos, findsWidgets);

        await _leave(tester, way);

        expect(questionIsOpen(), isFalse);
        expect(app.closed, isTrue);
      });

      testWidgets('K8: ${way.name} on a page opened with the search text '
          '"Nudeln", nothing changed, closes the page', (tester) async {
        final app = await pumpKiSearch(tester, initialPrompt: 'Nudeln');
        expect(descriptionText(tester), 'Nudeln');

        await _leave(tester, way);

        expect(questionIsOpen(), isFalse);
        expect(app.closed, isTrue);
      });
    }
  });

  group('K8: asks "KI-Suche verwerfen?"', () {
    for (final way in _ways) {
      testWidgets('K8: ${way.name} after one photo', (tester) async {
        final app = await pumpKiSearch(tester);
        await takePhoto(tester);

        await _leave(tester, way);

        _expectQuestion(tester);
        expect(app.closed, isFalse);
      });

      testWidgets('K8: ${way.name} after "Teller Nudeln mit Pesto" typed', (
        tester,
      ) async {
        final app = await pumpKiSearch(tester);
        await typeDescription(tester, 'Teller Nudeln mit Pesto');

        await _leave(tester, way);

        _expectQuestion(tester);
        expect(app.closed, isFalse);
      });

      testWidgets('K8: ${way.name} after only the chip "Große Portion"', (
        tester,
      ) async {
        final app = await pumpKiSearch(tester);
        await tapChip(tester, 'große portion');
        expect(descriptionText(tester), isNotEmpty);

        await _leave(tester, way);

        _expectQuestion(tester);
        expect(app.closed, isFalse);
      });

      testWidgets('K8: ${way.name} after the text of a saved KI food is '
          'changed', (tester) async {
        final app = await pumpKiSearch(tester, reestimates: true);
        await typeDescription(tester, 'Teller Nudeln mit Käse');

        await _leave(tester, way);

        _expectQuestion(tester);
        expect(app.closed, isFalse);
      });

      testWidgets('K8: ${way.name} after text is added to the opened '
          'search text "Nudeln"', (tester) async {
        final app = await pumpKiSearch(tester, initialPrompt: 'Nudeln');
        await typeDescription(tester, 'Nudeln mit Pesto');

        await _leave(tester, way);

        _expectQuestion(tester);
        expect(app.closed, isFalse);
      });
    }
  });

  group('K8: what I do on the question', () {
    Future<KiApp> asked(WidgetTester tester) async {
      final app = await pumpKiSearch(tester);
      await takePhoto(tester);
      await typeDescription(tester, 'Teller Nudeln mit Pesto');
      await _leave(tester, _Editor.closeButton);
      expect(questionIsOpen(), isTrue, reason: 'the question opened');
      return app;
    }

    testWidgets('K8: tap "Verwerfen": the page closes, nothing is sent', (
      tester,
    ) async {
      final app = await asked(tester);

      await tapDeed(tester);
      await tester.pumpAndSettle();

      expect(app.closed, isTrue);
      expect(app.sources.descriptions, isEmpty);
    });

    for (final way in QuestionWayOut.values) {
      testWidgets('K8: ${way.name} on the question keeps the page open '
          'with my photo and text', (tester) async {
        final app = await asked(tester);

        await leaveQuestionBy(tester, way);
        await tester.pumpAndSettle();

        expect(questionIsOpen(), isFalse);
        expect(app.closed, isFalse);
        expect(find.byKey(kiCloseKey), findsOneWidget);
        expect(descriptionText(tester), 'Teller Nudeln mit Pesto');
        expect(_shownPhotos, findsWidgets);
      });
    }
  });
}
