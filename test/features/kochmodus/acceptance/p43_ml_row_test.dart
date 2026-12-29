import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../../../helpers/look_text_checks.dart';
import '../kochmodus_fixtures.dart';
import 'p43_harness.dart';
import 'vorbereiten_harness.dart';

// P43: the row of an estimate in ml says "≈ 10 ml" and "nicht gewogen", the
// weight never breaks from its unit, also at a large text.

void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets('P43: "10 ml Olivenöl", the estimate is 10 ml: the row says '
        '"≈ 10 ml" in one piece and "nicht gewogen" (text scale $scale)', (
      tester,
    ) async {
      final e = await Estimating.open(
        tester,
        run: vorbereitenRun([
          textLine(
            'o',
            '10 ml Olivenöl',
            settlement: assigned({'est': 10}),
            addedItemIds: const ['est'],
          ),
          textLine('k', '200 g Karotten'),
        ]).withEstimateNotWeighed('o'),
        stock: [
          stockItem(
            'est',
            100,
            unit: InventoryAmountUnit.milliliter,
          ).copyWith(name: 'Olivenöl'),
        ],
        textScale: scale,
      );

      expect(e.textsOf(e.row('o')), containsAll(['≈ 10 ml', 'nicht gewogen']));
      final paragraph = paragraphOf('≈ 10 ml', within: e.row('o'));
      expect(paragraph, findsOneWidget);
      expectPartsOnOneLine(tester, paragraph, ['≈ 10 ml']);
    });
  }
}
