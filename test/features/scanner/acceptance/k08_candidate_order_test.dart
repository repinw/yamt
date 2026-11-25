import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';

import 'acceptance_harness.dart';

typedef _Row = ({
  String label,
  List<String> server,
  String? catalog,
  String? ownAlias,
  String? othersAlias,
  List<String> listed,
});

void main() {
  const printed = 'Bananen Lose MT';
  const muesli = 'Protein Crunchy Müsli';

  final rows = <_Row>[
    (
      label: 'catalog plus two server hits',
      server: ['Bananen lose', 'Bananenchips'],
      catalog: muesli,
      ownAlias: null,
      othersAlias: null,
      listed: ['Bananen lose', 'Bananenchips', muesli],
    ),
    (
      label: 'server order is kept',
      server: ['Bananenchips', 'Bananen lose'],
      catalog: null,
      ownAlias: null,
      othersAlias: null,
      listed: ['Bananenchips', 'Bananen lose'],
    ),
    (
      label: 'own alias before server',
      server: ['Bananen lose'],
      catalog: null,
      ownAlias: 'Bananen',
      othersAlias: null,
      listed: ['Bananen', 'Bananen lose'],
    ),
    (
      label: "others' alias, server, catalog",
      server: ['Bananen lose'],
      catalog: 'Müsli',
      ownAlias: null,
      othersAlias: 'Bio Bananen',
      listed: ['Bio Bananen', 'Bananen lose', 'Müsli'],
    ),
    (
      label: "own alias before others' alias",
      server: [],
      catalog: null,
      ownAlias: 'Bananen',
      othersAlias: 'Bio Bananen',
      listed: ['Bananen', 'Bio Bananen'],
    ),
    (
      label: 'only a catalog hit',
      server: [],
      catalog: muesli,
      ownAlias: null,
      othersAlias: null,
      listed: [muesli],
    ),
    (
      label: 'no candidates',
      server: [],
      catalog: null,
      ownAlias: null,
      othersAlias: null,
      listed: [],
    ),
  ];

  for (final row in rows) {
    testWidgets('K8: ${row.label}', (tester) async {
      final h = AcceptanceHarness()
        ..serverHits = [
          for (var i = 0; i < row.server.length; i++)
            AcceptanceHarness.hit(row.server[i], n: i + 1),
        ];
      if (row.catalog != null) {
        h.catalog.catalog = [
          GlobalFoodItem.create(
            id: 'cat-1',
            name: row.catalog!,
            now: DateTime(2026, 11),
          ),
        ];
      }
      if (row.ownAlias != null) {
        h.aliases.seed(
          store: 'REWE',
          printedLine: printed,
          productId: 'alias-own',
          productName: row.ownAlias!,
          own: true,
        );
      }
      if (row.othersAlias != null) {
        h.aliases.seed(
          store: 'REWE',
          printedLine: printed,
          productId: 'alias-others',
          productName: row.othersAlias!,
          own: false,
          users: 2,
        );
      }
      h.aiReads(lines: [(id: 'l1', raw: printed, name: 'Bananen lose')]);
      await h.pump(tester);
      await h.scan(tester);

      final item = h.line(tester, 'l1');
      expect(h.candidateNames(item), row.listed);
      if (row.listed.isEmpty) {
        expect(find.byKey(suggestionKey('l1')), findsNothing);
        expect(h.isSelected(item), isFalse);
      }
    });
  }
}
