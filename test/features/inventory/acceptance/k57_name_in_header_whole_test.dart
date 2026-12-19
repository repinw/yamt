import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/look_text_checks.dart';
import 'k57_k58_support.dart';

// Source: K57 in lib/features/inventory/CRITERIA.md (#1062).
void expectNameWhole(WidgetTester tester) {
  final name = paragraphOf(k57Name, within: eatHeader);
  expect(name, findsOneWidget, reason: 'the large name stands in the header');
  expectShownInFull(tester, name);
  expectNotClipped(tester, name, 'the name');
  expect(tester.takeException(), isNull);
}

void main() {
  for (final scale in k57Scales) {
    testWidgets('K57: the name on the diary entry details page shows in '
        'full, no "…" (text scale $scale)', (tester) async {
      await openDetailsPage(tester, scale);
      expectNameWhole(tester);
    });

    testWidgets('K57: the name on the eat page "Aus Vorrat essen" shows in '
        'full, no "…" (text scale $scale)', (tester) async {
      await openVorratEatPage(tester, scale);
      expectNameWhole(tester);
    });
  }
}
