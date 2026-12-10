import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_choice_sheet.dart';
import 'package:yamt/core/widgets/app_sheet.dart';

import 'acceptance_harness.dart';

const _lead = 'Das lässt sich nicht rückgängig machen.';

void main() {
  late Outcome<String> outcome;

  Future<void> open(
    WidgetTester tester, {
    List<AppChoice<String>>? choices,
    String? lead = _lead,
  }) async {
    setScreen(tester);
    outcome = Outcome<String>();
    await pumpOpener(
      tester,
      onOpen: (context) => outcome.track(
        showAppChoiceSheet<String>(
          context,
          title: 'Beleg verwerfen?',
          lead: lead,
          choices:
              choices ??
              const [
                AppChoice(
                  value: 'delete',
                  label: 'Beleg löschen',
                  consequence: 'Wir löschen den Beleg und seine Fotos.',
                  destructive: true,
                ),
                AppChoice(
                  value: 'keep',
                  label: 'Artikel behalten',
                  consequence: 'Wir löschen nur den Beleg.',
                ),
              ],
        ),
      ),
    );
    await tapOpen(tester);
  }

  testWidgets('C1: a sheet from below opens with title, lead and rows', (
    tester,
  ) async {
    await open(tester);

    expect(find.byKey(AppSheet.handleKey), findsOneWidget);
    expect(find.byKey(AppSheet.closeKey), findsOneWidget);
    expect(find.text('Beleg verwerfen?'), findsOneWidget);
    expect(find.text(_lead), findsOneWidget);
    expect(find.byKey(AppChoiceSheet.choiceKey(0)), findsOneWidget);
    expect(find.byKey(AppChoiceSheet.choiceKey(1)), findsOneWidget);
    expect(tester.getRect(find.byType(AppSheet)).bottom, closeTo(800, 1));
  });

  testWidgets('C1: the lead line is in the muted text colour', (tester) async {
    await open(tester);

    expect(textColor(tester, find.text(_lead)), scheme.onSurfaceVariant);
  });

  testWidgets('C1: no dialog in the middle of the screen', (tester) async {
    await open(tester);

    expect(find.byType(Dialog), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('C1: without a lead no lead line shows', (tester) async {
    await open(tester, lead: null);

    expect(find.text(_lead), findsNothing);
    expect(find.byKey(AppChoiceSheet.choiceKey(0)), findsOneWidget);
  });

  testWidgets('C2: a row shows the deed and below it what happens', (
    tester,
  ) async {
    await open(tester);

    final row = find.byKey(AppChoiceSheet.choiceKey(1));
    final label = find.descendant(
      of: row,
      matching: find.text('Artikel behalten'),
    );
    final consequence = find.descendant(
      of: row,
      matching: find.text('Wir löschen nur den Beleg.'),
    );
    expect(label, findsOneWidget);
    expect(consequence, findsOneWidget);
    expect(
      tester.getRect(consequence).top,
      greaterThanOrEqualTo(tester.getRect(label).bottom - 1),
    );
    expect(textColor(tester, consequence), scheme.onSurfaceVariant);
    final labelWeight = textWeight(tester, label)?.value ?? 400;
    final consequenceWeight = textWeight(tester, consequence)?.value ?? 400;
    expect(labelWeight, greaterThan(consequenceWeight));
  });

  testWidgets('C2: the whole row is one tap target', (tester) async {
    await open(tester);
    final row = tester.getRect(find.byKey(AppChoiceSheet.choiceKey(1)));

    await tester.tapAt(Offset(row.right - 6, row.center.dy));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(outcome.value, 'keep');
  });

  testWidgets('C3: the dangerous choice is red, the other one is not', (
    tester,
  ) async {
    await open(tester);

    final danger = find.descendant(
      of: find.byKey(AppChoiceSheet.choiceKey(0)),
      matching: find.text('Beleg löschen'),
    );
    final safe = find.descendant(
      of: find.byKey(AppChoiceSheet.choiceKey(1)),
      matching: find.text('Artikel behalten'),
    );
    expect(textColor(tester, danger), scheme.error);
    expect(textColor(tester, safe), scheme.onSurface);
  });

  testWidgets('C3: the sentence stays muted in both rows', (tester) async {
    await open(tester);

    for (final text in [
      'Wir löschen den Beleg und seine Fotos.',
      'Wir löschen nur den Beleg.',
    ]) {
      expect(textColor(tester, find.text(text)), scheme.onSurfaceVariant);
    }
  });

  testWidgets('C4: tapping a row closes the sheet and returns its value', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(find.byKey(AppChoiceSheet.choiceKey(0)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byKey(AppSheet.handleKey), findsNothing);
    expect(outcome.value, 'delete');
  });

  for (final way in WayOut.values) {
    testWidgets('C4: ${way.name} closes the sheet and nothing happens', (
      tester,
    ) async {
      await open(tester);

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

  testWidgets('C4: there is no "Abbrechen" button or row', (tester) async {
    await open(tester);

    expect(find.text('Abbrechen'), findsNothing);
    expect(find.byType(TextButton), findsNothing);
  });

  testWidgets('C5: a confirmation with one deed has exactly one row', (
    tester,
  ) async {
    await open(
      tester,
      choices: const [
        AppChoice(
          value: 'delete',
          label: 'Löschen',
          consequence: 'Wir löschen den Eintrag.',
          destructive: true,
        ),
      ],
    );

    expect(find.byKey(AppChoiceSheet.choiceKey(0)), findsOneWidget);
    expect(find.byKey(AppChoiceSheet.choiceKey(1)), findsNothing);
    expect(find.text('Abbrechen'), findsNothing);
  });
}
