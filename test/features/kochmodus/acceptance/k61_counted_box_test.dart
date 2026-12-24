// K61 (Look): the box "Ohne Topf" has the same rounding as the utensil tiles.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/kitchen_utensil_tile.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_counted_row.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'after_phone_test_harness.dart';
import 'kochen_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  testWidgets('K61: "Ohne Topf" is as round as a utensil tile', (tester) async {
    await openLook(
      tester,
      harness,
      step: CookRunStep.pots,
      pots: KochenPots.none,
    );
    await tapPlace(tester, harness, 'Utensilien');

    final tile = tester.widget<ClipRRect>(
      find
          .descendant(
            of: find.byKey(KitchenUtensilTile.squareKey),
            matching: find.byType(ClipRRect),
          )
          .first,
    );
    final box = tester.widget<DecoratedBox>(
      find
          .ancestor(
            of: find.byKey(KochmodusCountedRow.tileKey),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect((box.decoration as BoxDecoration).borderRadius, tile.borderRadius);
  });
}
