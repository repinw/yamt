import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/presentation/prepared_meal_edit_page.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import '../../../helpers/system_back_test_utils.dart' show openTestKeyboard;
import 'acceptance_harness.dart' show settle;
import 'meal_edit_harness.dart';
import 'rueckfrage_harness.dart';

// Source: K61 in lib/features/inventory/CRITERIA.md, section "Rückfrage vor
// Datenverlust" (Decision Eingabe; diary RA4, RA5). The editor is a full
// page: its ways out are the X and system back.

const _closeKey = Key('prepared_meal_edit_close');

typedef _Change = Future<void> Function(WidgetTester tester);

Future<void> _rename(WidgetTester tester) =>
    typeMealName(tester, 'Linsensuppe scharf');

Future<void> _to250(WidgetTester tester) async {
  await openLinsenField(tester);
  await typeLinsen(tester, 250);
}

Future<void> _removeKarotten(WidgetTester tester) async {
  await tester.tap(
    find.descendant(of: editorRow(1), matching: removeKeyOf('karotten')),
  );
  await settle(tester);
}

Future<void> _to250AndBack(WidgetTester tester) async {
  await _to250(tester);
  await typeLinsen(tester, 200);
}

/// The ways out of the editor: its X and system back.
enum _Editor { closeButton, back }

Future<void> _leave(WidgetTester tester, _Editor way) async {
  if (way == _Editor.closeButton) {
    await tester.tap(find.byKey(_closeKey));
    await settle(tester);
  } else {
    await tester.binding.handlePopRoute();
    await settle(tester);
  }
}

void _expectQuestion(WidgetTester tester) => expectQuestion(
  tester,
  title: 'Änderungen verwerfen?',
  deed: 'Verwerfen',
  sentence: 'Die Mahlzeit bleibt, wie sie war.',
  safe: safeContinue,
);

const List<_Editor> _ways = [_Editor.closeButton, _Editor.back];

void main() {
  final asks = <String, _Change>{
    'renamed it "Linsensuppe scharf"': _rename,
    'moved "Linsen" to 250 g': _to250,
    'tapped the x of "Karotten"': _removeKarotten,
  };

  for (final way in _ways) {
    testWidgets('K61: ${way.name} with nothing changed closes the editor, '
        'no question', (tester) async {
      await pumpLinsensuppe(tester);
      await openEditor(tester);

      await _leave(tester, way);

      expect(questionIsOpen(), isFalse);
      expect(find.byType(PreparedMealEditPage), findsNothing);
    });

    testWidgets('K61: ${way.name} after 250 g and back to 200 g closes the '
        'editor, no question', (tester) async {
      await pumpLinsensuppe(tester);
      await openEditor(tester);
      await _to250AndBack(tester);

      await _leave(tester, way);

      expect(questionIsOpen(), isFalse);
      expect(find.byType(PreparedMealEditPage), findsNothing);
    });

    for (final MapEntry(key: what, value: change) in asks.entries) {
      testWidgets('K61: ${way.name} after "$what" asks '
          '"Änderungen verwerfen?"', (tester) async {
        await pumpLinsensuppe(tester);
        await openEditor(tester);
        await change(tester);

        await _leave(tester, way);

        _expectQuestion(tester);
        expect(find.byType(PreparedMealEditPage), findsOneWidget);
      });
    }
  }

  testWidgets('K61: tap "Verwerfen": the editor closes, the meal and the '
      'Vorrat stay as before', (tester) async {
    final app = await pumpLinsensuppe(tester);
    await openEditor(tester);
    await _rename(tester);
    await _to250(tester);
    await _leave(tester, _Editor.closeButton);

    await tapDeed(tester);
    await settle(tester);

    expect(find.byType(PreparedMealEditPage), findsNothing);
    expect(app.meal.name, 'Linsensuppe');
    expect(app.stock('linsen'), 300);
    expect(app.stock('karotten'), 400);
    expect(storedIngredients(app), ['200 g Linsen', '100 g Karotten']);
  });

  for (final way in QuestionWayOut.values) {
    testWidgets('K61: ${way.name} on the question keeps the editor open '
        'with my changes', (tester) async {
      await pumpLinsensuppe(tester);
      await openEditor(tester);
      await _rename(tester);
      await _to250(tester);
      await _leave(tester, _Editor.closeButton);
      expect(questionIsOpen(), isTrue);

      await leaveQuestionBy(tester, way);

      expect(questionIsOpen(), isFalse);
      expect(find.byType(PreparedMealEditPage), findsOneWidget);
      expect(mealNameInEditor(tester), 'Linsensuppe scharf');
      expect(amountInRow(0, '250 g'), findsOneWidget);
    });
  }

  testWidgets('K61: system back with the keyboard open first closes only the '
      'keyboard, the next back asks', (tester) async {
    await pumpLinsensuppe(tester);
    await openEditor(tester);
    await _to250(tester);
    expect(
      tester.widget<TextField>(amountFieldOfRow(0)).focusNode!.hasFocus,
      isTrue,
      reason: 'the keyboard is open after typing',
    );
    // The view reports the open keyboard, as a device does.
    await openTestKeyboard(tester);

    await tester.binding.handlePopRoute();
    await settle(tester);

    expect(find.byType(PreparedMealEditPage), findsOneWidget);
    expect(questionIsOpen(), isFalse, reason: 'the first back is no leave');
    final field = amountFieldOfRow(0);
    if (field.evaluate().isNotEmpty) {
      expect(tester.widget<TextField>(field).focusNode!.hasFocus, isFalse);
    }

    await tester.binding.handlePopRoute();
    await settle(tester);

    _expectQuestion(tester);
  });

  testWidgets('K61: saving closes the editor without a question', (
    tester,
  ) async {
    await pumpLinsensuppe(tester);
    await openEditor(tester);
    await _rename(tester);

    await saveEditor(tester);

    expect(questionIsOpen(), isFalse);
    expect(find.byType(PreparedMealEditPage), findsNothing);
  });

  testWidgets('K61: the x of an ingredient acts at once, no question', (
    tester,
  ) async {
    await pumpLinsensuppe(tester);
    await openEditor(tester);

    await _removeKarotten(tester);

    expect(questionIsOpen(), isFalse);
    expect(find.byType(PreparedMealEditPage), findsOneWidget);
  });
}
