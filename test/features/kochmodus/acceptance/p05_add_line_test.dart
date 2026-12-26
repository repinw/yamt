import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_type_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import '../kochmodus_fixtures.dart';
import 'vorbereiten_harness.dart';

// P5: "Zutat hinzufügen" stands under the list; a typed line becomes new
// lines of this cooking only.

const _answered = 11;

Future<Vorbereiten> _open(WidgetTester tester) => Vorbereiten.open(
  tester,
  run: vorbereitenRun([
    for (var i = 0; i < _answered; i++)
      textLine('a$i', '10 g Zutat $i', settlement: const LineIgnored()),
  ]),
);

Future<void> _add(Vorbereiten v, String text) async {
  await v.tap(find.text('Zutat hinzufügen'));
  await v.tester.enterText(find.byKey(KochmodusTypeSheet.fieldKey), text);
  await v.tester.pump();
  await v.tap(find.byKey(KochmodusTypeSheet.addKey));
  await v.tester.pumpAndSettle();
}

void main() {
  testWidgets('P5: "Zutat hinzufügen" is the last row under the list and the '
      'top bar has no plus', (tester) async {
    final v = await _open(tester);

    final add = find.text('Zutat hinzufügen');
    expect(add, findsOneWidget);
    expect(
      tester.getTopLeft(add).dy,
      greaterThan(tester.getBottomLeft(v.row('a${_answered - 1}')).dy - 1),
    );
    expect(find.byTooltip('Weitere Zutat'), findsNothing);
  });

  testWidgets('P5: "Zutat hinzufügen" stands under the list while open lines '
      'show the card', (tester) async {
    final v = await Vorbereiten.open(
      tester,
      run: vorbereitenRun([textLine('a', '10 g Zutat'), textLine('b', '1 Ei')]),
    );

    expect(find.text('Zutat hinzufügen'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Zutat hinzufügen')).dy,
      greaterThan(tester.getBottomLeft(v.row('b')).dy - 1),
    );
  });

  for (final (typed, lines, count, asked) in [
    (
      'Zimt, Nelken; Muskat',
      ['Zimt', 'Nelken', 'Muskat'],
      'Noch 3 offen',
      'Zimt',
    ),
    (
      'Salz, Pfeffer; Muskat',
      ['Salz', 'Pfeffer', 'Muskat'],
      'Noch 3 offen',
      'Salz',
    ),
    ('0,5 l Milch', ['0,5 l Milch'], 'Noch 1 offen', 'Milch'),
    ('1,5 kg Mehl, 2 Eier', ['1,5 kg Mehl', '2 Eier'], 'Noch 2 offen', 'Mehl'),
  ]) {
    testWidgets('P5: typed "$typed" becomes $lines, "$count"', (tester) async {
      final v = await _open(tester);
      final recipeBefore =
          v.harness.cook.templates.templates.single.recipeIngredients;

      await _add(v, typed);

      final run = await v.stored();
      expect([for (final line in run.lines.skip(_answered)) line.text], lines);
      expect(find.text(count), findsOneWidget);
      // The page shows the card again, asking for the first new line.
      expect(v.flat(v.card), contains(asked));
      // This cooking only: the recipe stays as it was.
      expect(
        v.harness.cook.templates.templates.single.recipeIngredients,
        recipeBefore,
      );
    });
  }

  // User decision 2026-12-24: one line is not split at a full stop. Since
  // 2026-12-25 (P43, P31 retired) Salz and Pfeffer start open like any line.
  testWidgets('P5: typed "Salz. Pfeffer" stays one line that starts open: '
      '"Noch 1 offen", no "nicht gewogen"', (tester) async {
    final v = await _open(tester);

    await _add(v, 'Salz. Pfeffer');

    final run = await v.stored();
    final added = run.lines.skip(_answered).single;
    expect(added.text, 'Salz. Pfeffer');
    expect(added.settlement, const LineOpen());
    expect(run.isNotWeighed(added.id), isFalse);
    expect(find.text('Noch 1 offen'), findsOneWidget);
    expect(v.textsOf(v.row(added.id)), contains('offen'));
    expect(v.textsOf(v.row(added.id)), isNot(contains('nicht gewogen')));
  });

  testWidgets('P5: after a split, "Als eine Zeile" takes it back', (
    tester,
  ) async {
    final v = await _open(tester);
    await _add(v, 'Zimt, Nelken');
    expect(find.text('Noch 2 offen'), findsOneWidget);

    await v.tap(find.text('Als eine Zeile'));

    final run = await v.stored();
    expect(
      [for (final line in run.lines.skip(_answered)) line.text],
      ['Zimt, Nelken'],
    );
    expect(find.text('Noch 1 offen'), findsOneWidget);
  });
}
