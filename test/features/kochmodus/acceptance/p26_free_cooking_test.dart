import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_portion_line.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_portion_lines.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'p13_pick_harness.dart';

// P26: free cooking asks for a food with the same card and the same window
// as a recipe. The free page is "Portionen": a said ingredient stands open
// in a card ("Übernehmen"), or has its pencil. Needs the window of #940.

const _said = '400 g Hack';

CookRun _run() =>
    freeRun([
      cookedLine('l', _said),
    ], pots: CookPotsChosen(pots: const [cookPotA], inCans: false)).copyWith(
      step: CookRunStep.portion,
      meals: const [
        CookMealDraft(
          potId: 'pot-a',
          name: 'Eintopf',
          count: 4,
          inPieces: false,
          grossWeight: 2400,
        ),
      ],
    );

Future<KochmodusCookingHarness> _open(
  WidgetTester tester, {
  bool stock = true,
}) async {
  final harness = await KochmodusCookingHarness.open();
  harness.extraOverrides = pickSearchOverrides(const PickSeams());
  if (stock) {
    await harness.stock(tester, [macroFood('rind', 'Rinderhack', 1000)]);
  }
  await harness.store(tester, _run());
  await harness.pumpRun(tester, 'recipe-t1', locale: const Locale('de'));
  return harness;
}

String _flat(WidgetTester tester, Finder of) => [
  for (final rich in tester.widgetList<RichText>(
    find.descendant(of: of, matching: find.byType(RichText)),
  ))
    rich.text.toPlainText().replaceAll(RegExp(r'\s+'), ' ').trim(),
].join(' ');

Future<void> _tap(
  WidgetTester tester,
  KochmodusCookingHarness harness,
  Finder target,
) async {
  await tester.ensureVisible(target.first);
  await harness.idle(tester);
  await tester.tap(target.first);
  await harness.idle(tester);
}

void main() {
  group('P26', () {
    testWidgets('P26: "Übernehmen" asks "Was hast du da?", "Hab ich" opens '
        'the same window with "Für 400 g Hack"', (tester) async {
      final harness = await _open(tester);

      await _tap(tester, harness, find.byKey(KochmodusPortionLines.takeNewKey));
      expect(find.text('Was hast du da?'), findsOneWidget);
      await _tap(tester, harness, find.text('Hab ich'));

      final sheet = find.byKey(pickSheetKey);
      expect(sheet, findsOneWidget);
      expect(_flat(tester, sheet), contains('Für 400 g Hack'));
      expect(find.byKey(pickFieldKey), findsOneWidget);
      expect(pickOwn('rind'), findsOneWidget);
    });

    testWidgets('P26: "Austauschen", pick "Rinderhack": "400 g Rinderhack", '
        'no "statt"', (tester) async {
      final harness = await _open(tester);
      await _tap(tester, harness, find.byKey(KochmodusPortionLines.takeNewKey));

      await _tap(tester, harness, find.text('Austauschen'));
      await _tap(tester, harness, pickOwn('rind'));

      final screen = _flat(tester, find.byType(MaterialApp));
      expect(screen, contains('400 g Rinderhack'));
      expect(screen, isNot(contains('statt')));
      final stored = await harness.storedRun(tester, 'recipe-t1');
      expect(stored.reservations, {'rind': 400});
    });

    testWidgets('P26: the pencil of an open said line asks "Was hast du '
        'da?" first, then opens the same window', (tester) async {
      final harness = await _open(tester, stock: false);

      await _tap(
        tester,
        harness,
        find.byKey(KochmodusPortionLine.editKey('l')),
      );
      expect(find.text('Was hast du da?'), findsOneWidget);
      await _tap(tester, harness, find.text('Hab ich'));

      expect(find.byKey(pickSheetKey), findsOneWidget);
      expect(
        _flat(tester, find.byKey(pickSheetKey)),
        contains('Für 400 g Hack'),
      );
    });

    testWidgets('P26: no window pick is made by the app: the said line stays '
        'open until I choose', (tester) async {
      final harness = await _open(tester);

      await _tap(tester, harness, find.byKey(KochmodusPortionLines.takeNewKey));
      await _tap(tester, harness, find.text('Hab ich'));

      final stored = await harness.storedRun(tester, 'recipe-t1');
      expect(stored.lineOf('l')!.settlement, isA<LineOpen>());
      expect(stored.reservations, isEmpty);
    });
  });
}
