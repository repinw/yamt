// B48: large text (2.0) keeps names and values of the list whole.
//
// The order of the value groups is not asserted (see list_harness.dart). The
// carbs letter is read from the text,
// so this test does not wait for that task.
//
// The kcal "≈ 733 kcal" stands in the bar of the picture (B25, L5).
//
// Red for the right reason today: the heading reads "Rezepte" and the rows
// have no heart.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';

import '../../../helpers/look_text_checks.dart';
import 'acceptance_harness.dart';
import 'list_harness.dart';

const _name = 'Ägyptisches Koshari mit Linsen und Röstzwiebeln';

void main() {
  testWidgets('B48: at 2.0 the name shows whole, the value line breaks only '
      'between its groups, sort button and "Utensilien" show whole', (
    tester,
  ) async {
    final app = await CookbookAcceptance.open(
      recipes: [
        listRecipe('kos', _name, kcal: 733, fat: 13, carbs: 128, protein: 26),
      ],
    );
    app.listOptions(textScale: 2);
    await app.start(tester);

    expectShownInFull(tester, paragraphOf(_name));
    final row = find.byKey(ListKeys.row('kos'));
    final line = paragraphWhere(
      (words) => words.contains('E 26'),
      within: row,
      description: 'the value line',
    );
    final words = plainWords(tester.widget<RichText>(line).text.toPlainText());
    final carbs = RegExp(r'K\w* 128').firstMatch(words)?.group(0);
    expect(carbs, isNotNull, reason: 'a carbs group with 128: "$words"');
    final checked = expectPartsOnOneLine(tester, line, [
      'F 13',
      carbs!,
      'E 26',
    ]);
    expect(checked, greaterThan(0));
    expectShownInFull(
      tester,
      paragraphOf(
        '≈ 733 kcal',
        within: find.descendant(
          of: row,
          matching: find.byKey(AppKcalPicture.barKey),
        ),
      ),
    );
    expectShownInFull(
      tester,
      paragraphOf('Zuletzt gekocht', within: find.byKey(ListKeys.sort)),
    );
    expectShownInFull(tester, paragraphOf('Utensilien'));
    expectShownInFull(tester, paragraphOf('Alle Rezepte'));
    expect(
      find.byKey(ListKeys.rowHeart('kos')).hitTestable(),
      findsOneWidget,
      reason: 'the heart can still be tapped',
    );
  });
}
