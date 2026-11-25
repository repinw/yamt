import 'package:flutter_test/flutter_test.dart';

import 'acceptance_harness.dart';

void main() {
  const printed = 'Bananen Lose MT';
  final rows = <({String label, String? readable, String? sentName})>[
    (
      label: 'a different readable name',
      readable: 'Bananen lose',
      sentName: 'Bananen lose',
    ),
    (
      label: 'a readable name equal to the printed line',
      readable: printed,
      sentName: null,
    ),
    (label: 'no readable name', readable: null, sentName: null),
    (label: 'an empty readable name', readable: '', sentName: null),
  ];

  for (final row in rows) {
    testWidgets('K1: search sends raw and name for ${row.label}', (
      tester,
    ) async {
      final h = AcceptanceHarness()
        ..serverHits = [AcceptanceHarness.hit('Bananen lose')]
        ..aiReads(lines: [(id: 'l1', raw: printed, name: row.readable)]);
      await h.pump(tester);
      await h.scan(tester);

      final searches = h.receiptLineSearches;
      expect(searches, isNotEmpty, reason: 'the review step must search');
      for (final uri in searches) {
        expect(uri.queryParameters['raw'], printed);
        if (row.sentName == null) {
          expect(uri.queryParameters.containsKey('name'), isFalse);
        } else {
          expect(uri.queryParameters['name'], row.sentName);
        }
      }
    });
  }
}
