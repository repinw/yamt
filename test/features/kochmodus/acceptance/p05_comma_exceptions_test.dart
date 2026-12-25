import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_type_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import '../kochmodus_fixtures.dart';
import 'vorbereiten_harness.dart';

// P5: the split of a typed line follows T7, including its exceptions of
// 2026-12-25: a pasted "300 g Paprikaschote(n), rote (klein geschnitten)"
// stays one line.

Future<Vorbereiten> _open(WidgetTester tester) => Vorbereiten.open(
  tester,
  run: vorbereitenRun([
    textLine('a', '10 g Zutat', settlement: const LineIgnored()),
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
  for (final (typed, lines, count) in [
    (
      '300 g Paprikaschote(n), rote (klein geschnitten)',
      ['300 g Paprikaschote(n), rote (klein geschnitten)'],
      'Noch 1 offen',
    ),
    (
      '2 Eier, gekocht und geschält, 1 Zwiebel',
      ['2 Eier, gekocht und geschält', '1 Zwiebel'],
      'Noch 2 offen',
    ),
    ('300 g Hack, 2 Zwiebeln', ['300 g Hack', '2 Zwiebeln'], 'Noch 2 offen'),
    (
      '1 Dose Tomaten (gehackt; geschält)',
      ['1 Dose Tomaten (gehackt; geschält)'],
      'Noch 1 offen',
    ),
  ]) {
    testWidgets('P5: typed "$typed" becomes $lines, "$count"', (tester) async {
      final v = await _open(tester);

      await _add(v, typed);

      final run = await v.stored();
      expect([for (final line in run.lines.skip(1)) line.text], lines);
      expect(find.text(count), findsOneWidget);
    });
  }
}
