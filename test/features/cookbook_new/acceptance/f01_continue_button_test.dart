// F1: the main button of the recipe page while its cooking is in its steps.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import 'recipe_page_harness.dart';

// The recipe has seven steps here, so that "step 7, the last" exists.
final List<String> _steps = [for (var i = 1; i <= 7; i++) 'Schritt Text $i.'];

// A cooking in its steps: every line settled, as the table starts from.
CookRun _cooking({
  int step = 3,
  bool withGuide = true,
  List<String>? steps,
  CookRunStep at = CookRunStep.cook,
  List<CookTimer> timers = const [],
}) => runOf(
  originalLines,
  steps: steps ?? _steps,
  settle: {
    for (var i = 0; i < originalLines.length; i++) i: const LineIgnored(),
  },
).copyWith(step: at, withGuide: withGuide, guideStep: step - 1, timers: timers);

void main() {
  Finder cook() => find.byKey(key('recipe-cook'));

  // The table "Where the cooking stands" of F1, a row each.
  final rows = <(String, CookRun, String)>[
    (
      'step 3 of 7, "Mit Anleitung" on',
      _cooking(),
      'Weiter kochen · Schritt 3',
    ),
    ('step 1', _cooking(step: 1), 'Weiter kochen · Schritt 1'),
    ('step 7, the last', _cooking(step: 7), 'Weiter kochen · Schritt 7'),
    (
      'step 3, a timer runs',
      _cooking(
        timers: [
          CookTimer(
            id: 't1',
            label: 'Reis',
            endsAt: DateTime.utc(2026, 12, 23, 13),
            deviceId: 'dev',
          ),
        ],
      ),
      'Weiter kochen · Schritt 3',
    ),
    (
      '"Mit Anleitung" off: one place "Kochen"',
      _cooking(withGuide: false),
      'Weiter kochen',
    ),
    (
      'a recipe without instructions: one place "Kochen"',
      _cooking(steps: const []),
      'Weiter kochen',
    ),
    (
      '"Portionen", or the end',
      settledRun(step: CookRunStep.portion),
      'Weiter kochen',
    ),
  ];

  for (final (name, run, label) in rows) {
    testWidgets('F1: $name: the main button reads "$label"', (tester) async {
      await openRecipePage(tester, runs: [run]);

      expect(txt(label, within: cook()), findsOneWidget);
      // Never the old text.
      expect(txt('Weiter', within: cook()), findsNothing);
    });
  }

  testWidgets('F1: the texts before the steps stay: "Weiter vorbereiten" in '
      '"Vorbereiten" and when paused, "Kochen" at the pots', (tester) async {
    for (final (run, label) in [
      (settledRun(), 'Kochen'),
      (settledRun(step: CookRunStep.pots), 'Kochen'),
      (_cooking(at: CookRunStep.paused), 'Weiter vorbereiten'),
    ]) {
      await openRecipePage(tester, runs: [run]);
      expect(txt(label, within: cook()), findsOneWidget, reason: label);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('F1: the pots ("Bereitlegen", "Utensilien", "Mise en place" '
      'are not stored apart) read "Kochen"', (tester) async {
    await openRecipePage(tester, runs: [_cooking(at: CookRunStep.pots)]);

    expect(txt('Kochen', within: cook()), findsOneWidget);
  });

  testWidgets('F1: a line added in the steps that is still open reads '
      '"Weiter vorbereiten"', (tester) async {
    final settled = _cooking();
    await openRecipePage(
      tester,
      runs: [
        settled.copyWith(
          step: CookRunStep.cook,
          lines: [...settled.lines, addedLine('added-1', '50 g Sahne')],
        ),
      ],
    );

    expect(txt('Weiter vorbereiten', within: cook()), findsOneWidget);
  });

  testWidgets('F1: another member moves the cooking to step 4: the button '
      'changes without reopening the page', (tester) async {
    final page = await openRecipePage(tester, runs: [_cooking()]);
    expect(txt('Weiter kochen · Schritt 3', within: cook()), findsOneWidget);

    await tester.runAsync(
      () => page.app.cookRuns.mutate(
        _cooking().id,
        (run) => run.copyWith(guideStep: 3),
      ),
    );
    await settlePage(tester);

    expect(txt('Weiter kochen · Schritt 4', within: cook()), findsOneWidget);
    expect(txt('Weiter kochen · Schritt 3', within: cook()), findsNothing);
  });

  for (final scale in [1.3, 2.0]) {
    testWidgets('F1: at 320 dp and text size $scale the label wraps between '
        'words, is whole, and "Schritt 3" does not split', (tester) async {
      await openRecipePage(
        tester,
        runs: [_cooking()],
        width: 320,
        textScale: scale,
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(cook()).width,
        lessThanOrEqualTo(320),
        reason: 'The button fits the screen.',
      );
      expect(txt('Weiter kochen · Schritt 3', within: cook()), findsOneWidget);
      // The join itself: a fixed space between the word and the number.
      final raw = find
          .descendant(of: cook(), matching: find.byType(RichText))
          .evaluate()
          .map((e) => (e.widget as RichText).text.toPlainText())
          .join(' ');
      expect(raw, isNot(contains('Schritt 3')), reason: 'a plain space');
      expect(raw, matches(RegExp('Schritt[\u00a0\u202f]3')));
    });
  }
}
