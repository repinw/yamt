// K80: what a screen reader hears of the text part of a tile on "Bereitlegen"
// besides "250 g Hörnchennudeln, Optionen": the note, the weight and the state
// below the name, joined with " · ". A tile with nothing below the name has
// no value.
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/look_text_checks.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'line_menu_harness.dart';
import 'prep_tiles_harness.dart';

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  testWidgets('K80: a tile with a note, a weight and a state reads them as '
      'its value, joined with " · "', (tester) async {
    final semantics = tester.ensureSemantics();
    await openPrep(tester, harness);

    expect(
      plainWords(tester.getSemantics(prepText(3)).value),
      matches(
        RegExp(r'^in feine Streifen geschnitten · ≈ [\d.,]+ g · wiegen$'),
      ),
    );
    semantics.dispose();
  });

  testWidgets('K80: a tile with nothing below the name has no value', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await openPrep(tester, harness);

    expect(tester.getSemantics(prepText(1)).value, isEmpty);
    semantics.dispose();
  });
}
