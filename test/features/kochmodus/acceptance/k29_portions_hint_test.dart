// K29 of the kochmodus criteria (user decision 2026-12-22): with other
// portions than the recipe's, a hint stands directly above the sentence of the
// step. Both tables of the criterion, one test per row.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'portions_hint_harness.dart';
import 'recipe_step_acceptance_harness.dart';
import 'step_text_harness.dart';

const _mix =
    'Zwiebel würfeln und mit Thunfisch, Mais und Mayonnaise verrühren.';
const _all = 'Alles verrühren.';

/// Opens [step] as the only step of the recipe of the noodles; the AI
/// assigned the tiles of the step by its text.
Future<void> _open(
  WidgetTester tester,
  KochmodusCookingHarness harness,
  String step, {
  required int portions,
  int basePortions = ownPortions,
  Set<int> ignored = const {},
  Locale locale = const Locale('de'),
}) {
  final tiles = step == _mix
      ? const [(1, 'Zwiebel'), (2, 'Thunfisch'), (3, 'Mais'), (4, 'Mayonnaise')]
      : step == _all
      ? const [(2, ''), (3, ''), (4, '')]
      : const <(int, String)>[];
  return openTextStep(
    tester,
    harness,
    lines: noodleLines,
    steps: [step],
    stepLines: [tiles],
    portions: portions,
    basePortions: basePortions,
    ignored: ignored,
    locale: locale,
  );
}

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  final whole = '${hintFirst(4)} $hintSecond';

  // Table 1: which hint above which step.
  for (final (step, portions, expected, why)
      in <(String, int, String?, String)>[
        (_mix, 4, null, "the recipe's portions, with tiles"),
        ('Wasser aufsetzen.', 4, null, "the recipe's portions, without tiles"),
        (
          'Mit 500 ml Wasser aufgießen.',
          4,
          null,
          "the recipe's portions, a number",
        ),
        (_mix, 8, whole, 'with tiles'),
        (_all, 2, whole, 'with tiles, fewer portions'),
        ('Mit 500 ml Wasser aufgießen.', 8, hintFirst(4), 'a number, no tiles'),
        (
          'Nach 10 Minuten 200 ml Sahne zugeben.',
          8,
          hintFirst(4),
          'a time and another number, no tiles',
        ),
        ('Abschmecken und servieren.', 8, null, 'no tiles, no number'),
        ('10 Minuten köcheln lassen.', 8, null, 'no tiles, only a time'),
        ('Zwei Eier verquirlen.', 8, null, 'no tiles, a number as a word'),
      ]) {
    testWidgets('K29: "$step" at $portions portions: ${expected ?? 'no hint'} '
        '($why)', (tester) async {
      await _open(tester, harness, step, portions: portions);

      if (expected == null) {
        expect(portionsHint, findsNothing);
      } else {
        expect(portionsHint, findsOneWidget);
        expect(hintText(tester), expected);
      }
      expect(sentence(step), findsOneWidget, reason: 'the sentence is as is');
      await closePage(tester);
    });
  }

  testWidgets('K29: a step whose tiles are all "weggelassen" shows the whole '
      'hint', (tester) async {
    await _open(tester, harness, _all, portions: 8, ignored: const {2, 3, 4});

    expect(allTiles, findsNWidgets(3));
    expect(hintText(tester), whole);
    await closePage(tester);
  });

  // Table 2: the number in the hint is the recipe's own portions.
  for (final (base, cooked) in [(4, 8), (2, 1), (1, 2)]) {
    testWidgets('K29: the recipe for $base cooked for $cooked: "'
        '${hintFirst(base)}"', (tester) async {
      await _open(tester, harness, _mix, portions: cooked, basePortions: base);

      expect(hintText(tester), '${hintFirst(base)} $hintSecond');
      await closePage(tester);
    });
  }

  for (final (base, text) in [
    (4, 'Amounts in the text are for 4 servings.'),
    (1, 'Amounts in the text are for 1 serving.'),
  ]) {
    testWidgets('K29: in English, the recipe for $base reads "$text"', (
      tester,
    ) async {
      await _open(
        tester,
        harness,
        _mix,
        portions: 8,
        basePortions: base,
        locale: const Locale('en'),
      );

      expect(hintText(tester), '$text Your amounts are on the tiles.');
      await closePage(tester);
    });
  }

  testWidgets('K29: the hint stands directly above the sentence, nothing '
      'between them', (tester) async {
    await _open(tester, harness, _mix, portions: 8);

    final hint = tester.getRect(portionsHint);
    final text = tester.getRect(sentence(_mix));
    expect(hint.bottom, lessThanOrEqualTo(text.top + 0.5));
    final between =
        [
          for (final element in find.byType(RichText).evaluate())
            if (!_inside(element, portionsHint) &&
                element.widget != tester.widget(sentence(_mix)))
              tester.getRect(find.byWidget(element.widget)),
        ].where(
          (rect) =>
              rect.center.dy > hint.bottom - 0.5 &&
              rect.center.dy < text.top + 0.5,
        );
    expect(
      between,
      isEmpty,
      reason: 'no text between the hint and the sentence',
    );
    expect(
      hint.left,
      closeTo(text.left, 1),
      reason: 'the hint is aligned with the sentence',
    );
    await closePage(tester);
  });
}

bool _inside(Element element, Finder scope) {
  var found = false;
  final roots = scope.evaluate().map((e) => e.widget).toSet();
  if (roots.contains(element.widget)) return true;
  element.visitAncestorElements((ancestor) {
    found = roots.contains(ancestor.widget);
    return !found;
  });
  return found;
}
