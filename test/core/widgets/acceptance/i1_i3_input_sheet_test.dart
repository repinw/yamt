import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_input_sheet.dart';
import 'package:yamt/core/widgets/app_sheet.dart';

import 'acceptance_harness.dart';

const _keyboard = 300.0;

void main() {
  late Outcome<String> outcome;

  Future<void> open(WidgetTester tester) async {
    setScreen(tester, keyboard: _keyboard);
    outcome = Outcome<String>();
    await pumpOpener(
      tester,
      onOpen: (context) => outcome.track(
        showAppInputSheet(
          context,
          title: 'Name ändern',
          actionLabel: 'Speichern',
          initialValue: 'Haferflocken',
        ),
      ),
    );
    await tapOpen(tester);
  }

  Finder editable() => find.descendant(
    of: find.byKey(AppInputSheet.fieldKey),
    matching: find.byType(EditableText),
    matchRoot: true,
  );

  testWidgets('I1: title, field with the value and the main button show', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Name ändern'), findsOneWidget);
    expect(
      tester.widget<EditableText>(editable()).controller.text,
      'Haferflocken',
    );
    expect(
      find.descendant(
        of: find.byKey(AppInputSheet.submitKey),
        matching: find.text('Speichern'),
        matchRoot: true,
      ),
      findsOneWidget,
    );
  });

  testWidgets('I1: the field has focus and the keyboard is open', (
    tester,
  ) async {
    await open(tester);

    expect(tester.widget<EditableText>(editable()).focusNode.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('I1: the main button stands beside the field', (tester) async {
    await open(tester);

    final field = tester.getRect(find.byKey(AppInputSheet.fieldKey));
    final button = tester.getRect(find.byKey(AppInputSheet.submitKey));
    expect(button.left, greaterThanOrEqualTo(field.right - 1));
    expect(button.center.dy, inInclusiveRange(field.top, field.bottom));
  });

  testWidgets('I1: the sheet sits on the keyboard, field and button visible', (
    tester,
  ) async {
    await open(tester);

    const keyboardTop = 800 - _keyboard;
    expect(
      tester.getRect(find.byType(AppSheet)).bottom,
      closeTo(keyboardTop, 1),
    );
    expect(
      tester.getRect(find.byKey(AppInputSheet.fieldKey)).bottom,
      lessThanOrEqualTo(keyboardTop),
    );
    expect(
      tester.getRect(find.byKey(AppInputSheet.submitKey)).bottom,
      lessThanOrEqualTo(keyboardTop),
    );
  });

  testWidgets('I2: the input sheet shows handle and X', (tester) async {
    await open(tester);

    expect(find.byKey(AppSheet.handleKey), findsOneWidget);
    expect(find.byKey(AppSheet.closeKey), findsOneWidget);
    expect(find.text('Abbrechen'), findsNothing);
  });

  for (final way in WayOut.values) {
    testWidgets('I2: ${way.name} closes the input sheet without saving', (
      tester,
    ) async {
      await open(tester);
      await tester.enterText(find.byKey(AppInputSheet.fieldKey), 'Neu');

      await leaveBy(
        tester,
        way,
        closeKey: AppSheet.closeKey,
        handleKey: AppSheet.handleKey,
      );

      expect(find.byKey(AppSheet.handleKey), findsNothing);
      expect(outcome.done, isTrue);
      expect(outcome.value, isNull);
    });
  }

  testWidgets('I3: the main button closes the sheet and returns the value', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(
      find.byKey(AppInputSheet.fieldKey),
      'Haferflocken zart',
    );

    await tester.tap(find.byKey(AppInputSheet.submitKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byKey(AppSheet.handleKey), findsNothing);
    expect(outcome.value, 'Haferflocken zart');
  });

  testWidgets(
    'I3: the done key closes the sheet and returns the value as typed',
    (tester) async {
      await open(tester);
      await tester.enterText(find.byKey(AppInputSheet.fieldKey), '  Dinkel  ');

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.byKey(AppSheet.handleKey), findsNothing);
      expect(outcome.value, '  Dinkel  ');
    },
  );
}
