// P5: "Als eine Zeile" takes a split back; when that write fails the failure
// shows.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_type_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import '../kochmodus_fixtures.dart';
import 'review_harness.dart';
import 'vorbereiten_harness.dart';

void main() {
  testWidgets('P5: "Als eine Zeile" fails: "Wir konnten das Kochen nicht '
      'speichern." shows', (tester) async {
    final w = await ReviewPage.open(
      tester,
      run: vorbereitenRun([
        for (var i = 0; i < 2; i++)
          textLine('a$i', '10 g Zutat $i', settlement: const LineIgnored()),
      ]),
      failing: true,
    );
    await w.openAssign();
    await w.tap(find.text('Zutat hinzufügen'));
    await tester.enterText(
      find.byKey(KochmodusTypeSheet.fieldKey),
      'Zimt, Nelken',
    );
    await tester.pump();
    await w.tap(find.byKey(KochmodusTypeSheet.addKey));
    expect(find.text('Als eine Zeile'), findsOneWidget);
    w.runs!.fails = true;

    await w.tap(find.text('Als eine Zeile'));

    expect(find.text('Wir konnten das Kochen nicht speichern.'), findsWidgets);
  });
}
