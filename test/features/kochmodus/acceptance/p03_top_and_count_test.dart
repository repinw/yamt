import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_discard_menu.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'vorbereiten_harness.dart';

// P3: the top of "Vorbereiten": the recipe's name, "Pause", "Noch 3 offen".

// [answered] lines left out, then [open] lines without an answer.
List<CookRunLine> _lines({required int answered, required int open}) => [
  for (var i = 0; i < answered; i++)
    textLine('a$i', '10 g Zutat $i', settlement: const LineIgnored()),
  for (var i = 0; i < open; i++) textLine('o$i', '10 g Offen $i'),
];

void main() {
  testWidgets('P3: the top bar has back, the name, "Pause" and the menu; '
      'no "Später" and no "8 von 11 geklärt"', (tester) async {
    await Vorbereiten.open(
      tester,
      run: vorbereitenRun(_lines(answered: 8, open: 3)),
    );

    expect(find.byTooltip('Zurück'), findsOneWidget);
    expect(find.text('Eintopf'), findsOneWidget);
    expect(find.text('Pause'), findsOneWidget);
    expect(find.byKey(KochmodusDiscardMenu.menuKey), findsOneWidget);
    expect(find.text('Später'), findsNothing);
    expect(find.text('8 von 11 geklärt'), findsNothing);
  });

  for (final (answered, open, text) in [
    (8, 3, 'Noch 3 offen'),
    (10, 1, 'Noch 1 offen'),
  ]) {
    testWidgets('P3: 11 lines, $answered answered: "$text"', (tester) async {
      await Vorbereiten.open(
        tester,
        run: vorbereitenRun(_lines(answered: answered, open: open)),
      );

      expect(find.text(text), findsOneWidget);
    });
  }

  testWidgets('P3: 11 lines, all answered, none "Kaufen": no count, '
      '"Alles bereit"', (tester) async {
    final v = await Vorbereiten.open(
      tester,
      run: vorbereitenRun(_lines(answered: 11, open: 0)),
    );

    expect(v.screen, isNot(contains('Noch ')));
    expect(find.text('Alles bereit'), findsOneWidget);
  });

  testWidgets('P3: "Pause" with something held says the Vorrat stays '
      'planned', (tester) async {
    await _pause(
      tester,
      lines: [
        pickedLine('a', '500 g Rinderhack', 'hack', 500),
        textLine('b', '10 g Offen'),
      ],
      expected: 'Pausiert. Der Vorrat bleibt verplant.',
    );
  });

  testWidgets('P3: "Pause" with nothing held says only "Pausiert."', (
    tester,
  ) async {
    await _pause(
      tester,
      lines: [
        textLine('a', '10 g Zutat', settlement: const LineIgnored()),
        textLine('b', '10 g Offen'),
      ],
      expected: 'Pausiert.',
    );
  });
}

Future<void> _pause(
  WidgetTester tester, {
  required List<CookRunLine> lines,
  required String expected,
}) async {
  final v = await Vorbereiten.open(
    tester,
    run: vorbereitenRun(lines),
    stock: [food('hack', 'Rinderhack', 1000)],
  );

  await v.tap(find.text('Pause'));

  expect(find.byKey(homeKey), findsOneWidget);
  expect(find.text(expected), findsOneWidget);
  expect((await v.stored()).lines, hasLength(lines.length));
}
