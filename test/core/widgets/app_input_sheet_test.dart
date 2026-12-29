import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_input_sheet.dart';

import 'acceptance/acceptance_harness.dart';

Future<Outcome<String>> _open(
  WidgetTester tester, {
  String initialValue = '',
}) async {
  final outcome = Outcome<String>();
  setScreen(tester);
  await pumpOpener(
    tester,
    onOpen: (context) => outcome.track(
      showAppInputSheet(
        context,
        title: 'Name',
        actionLabel: 'Speichern',
        initialValue: initialValue,
      ),
    ),
  );
  await tapOpen(tester);
  return outcome;
}

void main() {
  testWidgets('submitting an empty field returns the empty string', (
    tester,
  ) async {
    final outcome = await _open(tester);

    await tester.tap(find.byKey(AppInputSheet.submitKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(outcome.done, isTrue);
    expect(outcome.value, '');
  });

  testWidgets('the done key returns the text as typed, untrimmed', (
    tester,
  ) async {
    final outcome = await _open(tester, initialValue: 'Alt');

    await tester.enterText(find.byKey(AppInputSheet.fieldKey), '  Neu ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(outcome.value, '  Neu ');
  });

  group('the content with the optional parameters', () {
    Future<void> pumpContent(
      WidgetTester tester,
      AppInputSheet sheet, {
      List<NavigatorObserver> observers = const [],
    }) => tester.pumpWidget(
      MaterialApp(
        navigatorObservers: observers,
        home: Scaffold(body: sheet),
      ),
    );

    FilledButton button(WidgetTester tester) =>
        tester.widget<FilledButton>(find.byKey(AppInputSheet.submitKey));

    testWidgets('the field shows the unit after the text and the keyboard '
        'asked for', (tester) async {
      await pumpContent(
        tester,
        const AppInputSheet(
          actionLabel: 'Dazunehmen',
          suffixText: 'g',
          keyboardType: TextInputType.number,
        ),
      );

      final field = tester.widget<TextField>(
        find.byKey(AppInputSheet.fieldKey),
      );
      expect(field.keyboardType, TextInputType.number);
      expect(
        find.descendant(
          of: find.byKey(AppInputSheet.fieldKey),
          matching: find.text('g'),
        ),
        findsOneWidget,
        reason: 'the unit shows in the field (F11)',
      );
    });

    testWidgets('the caller owns the controller: it fills the field and '
        'outlives the sheet', (tester) async {
      final controller = TextEditingController(text: '500');
      addTearDown(controller.dispose);
      await pumpContent(
        tester,
        AppInputSheet(actionLabel: 'Dazunehmen', controller: controller),
      );
      expect(find.text('500'), findsOneWidget);

      await tester.enterText(find.byKey(AppInputSheet.fieldKey), '750');
      expect(controller.text, '750');

      await tester.pumpWidget(const SizedBox());
      expect(
        () => controller.text = '1',
        returnsNormally,
        reason: 'the sheet did not dispose it',
      );
    });

    testWidgets('canSubmit decides about the button and the done key', (
      tester,
    ) async {
      String? taken;
      await pumpContent(
        tester,
        AppInputSheet(
          actionLabel: 'Dazunehmen',
          canSubmit: (text) => (double.tryParse(text) ?? 0) > 0,
          onSubmit: (text) => taken = text,
        ),
      );
      expect(button(tester).onPressed, isNull, reason: 'empty');

      await tester.enterText(find.byKey(AppInputSheet.fieldKey), '0');
      await tester.pump();
      expect(button(tester).onPressed, isNull, reason: '0');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(taken, isNull, reason: 'the done key does the same as the button');

      await tester.enterText(find.byKey(AppInputSheet.fieldKey), '750');
      await tester.pump();
      expect(button(tester).onPressed, isNotNull);
    });

    testWidgets('onSubmit takes the text and the sheet does not close', (
      tester,
    ) async {
      final taken = <String>[];
      await pumpContent(
        tester,
        AppInputSheet(
          actionLabel: 'Dazunehmen',
          initialValue: 'Alt',
          onSubmit: taken.add,
        ),
      );

      await tester.tap(find.byKey(AppInputSheet.submitKey));
      await tester.pump();
      await tester.enterText(find.byKey(AppInputSheet.fieldKey), '1 kg');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(taken, ['Alt', '1 kg']);
      expect(find.byKey(AppInputSheet.fieldKey), findsOneWidget);
    });
  });
}
