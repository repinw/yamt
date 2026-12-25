// F16, P24, P31: the page "Für dieses Kochen ändern" when the cooking is gone
// or the write fails, and what it makes of "Salz, Pfeffer".
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_amount_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_cooking_edit_row.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import '../amount_keypad.dart';
import 'review_harness.dart';
import 'vorbereiten_harness.dart';

const _gone = 'Dieses Kochen gibt es nicht mehr.';
const _failed = 'Wir konnten das Kochen nicht speichern.';
const _apply = 'Für dieses Kochen übernehmen';

void main() {
  // The page with the line "500 g Hackfleisch" changed to 400 g, not yet
  // applied.
  Future<ReviewPage> changed(
    WidgetTester tester, {
    bool failing = false,
  }) async {
    final w = await ReviewPage.open(
      tester,
      run: vorbereitenRun([pickedLine('a', '500 g Hackfleisch', 'hack', 500)]),
      stock: [food('hack', 'Hackfleisch', 1000)],
      failing: failing,
    );
    await w.openEdit();
    await w.tap(find.byKey(KochmodusCookingEditRow.amountKey('a')));
    await tapAmountDigits(w.tester, '400');
    await w.tap(find.byKey(KochmodusAmountSheet.applyKey));
    return w;
  }

  group('F16: the cooking ended or the write fails', () {
    testWidgets('F16: the cooking ended on another device while the page is '
        'open: "übernehmen" says it is gone', (tester) async {
      final w = await changed(tester);
      await tester.runAsync(() => w.harness.cook.removeRun(vorbereitenRunId));
      await w.harness.idle(tester);

      await w.tap(find.text(_apply));

      expect(find.text(_gone), findsWidgets);
    });

    testWidgets('F16: a failing write says "Wir konnten das Kochen nicht '
        'speichern.", and never "Fassung"', (tester) async {
      final w = await changed(tester, failing: true);
      w.runs!.fails = true;

      await w.tap(find.text(_apply));

      expect(find.text(_failed), findsWidgets);
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.textContaining('Fassung'),
        ),
        findsNothing,
      );
    });

    testWidgets('F16: the page of a cooking that does not exist says the '
        'cooking is gone, not the recipe', (tester) async {
      final w = await ReviewPage.open(tester);

      await w.openEdit();

      expect(find.text(_gone), findsOneWidget);
      expect(find.text('Das Rezept gibt es nicht mehr.'), findsNothing);
    });
  });

  group('P43, F16: "Salz, Pfeffer" added on "Für dieses Kochen ändern"', () {
    testWidgets('P43: both start open; "Vorbereiten" asks for them and '
        'does not say "Alles bereit"', (tester) async {
      final w = await ReviewPage.open(
        tester,
        run: vorbereitenRun([
          pickedLine('a', '500 g Hackfleisch', 'hack', 500),
        ]),
        stock: [food('hack', 'Hackfleisch', 1000)],
      );
      await w.openEdit();
      await w.tap(find.text('Zutat hinzufügen'));
      await w.tester.enterText(
        find.byKey(const ValueKey<String>('cooking-edit-add-line')),
        'Salz, Pfeffer',
      );
      await w.tester.pump();

      await w.tap(find.text(_apply));

      final run = await w.stored();
      for (final text in ['Salz', 'Pfeffer']) {
        final line = run.lines.singleWhere((line) => line.text == text);
        expect(line.settlement, const LineOpen(), reason: text);
        expect(run.isNotWeighed(line.id), isFalse, reason: text);
      }
      await w.openAssign();
      expect(w.screen, contains(vorbereitenQuestion));
      expect(w.screen, contains('Noch 2 offen'));
      expect(w.screen, isNot(contains('Alles bereit')));
    });
  });
}
