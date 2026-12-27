// B30: "Vorlagen" starts with "Neue Vorlage", then the Vorlagen; a Vorlage
// name wraps over at most 3 lines (carried over from the retired B9).
//
// Red for the right reason today: the page has no switch button "Vorlagen";
// the Vorlagen stand as tiles in the strip "Ohne Rezept".
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/cookbook_entry_ink_well.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import 'acceptance_harness.dart';
import 'list_harness.dart';

const _long =
    'Haferflocken mit Skyr, Blaubeeren, Walnüssen und einem Löffel Honig';

int _lines(WidgetTester tester, Finder paragraph) {
  final render = tester.renderObject<RenderParagraph>(paragraph);
  final length = render.text.toPlainText().length;
  return render
      .getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: length))
      .map((box) => box.top.round())
      .toSet()
      .length;
}

Future<CookbookAcceptance> _open({
  double textScale = 1,
  List<(String, String)> vorlagen = const [
    ('por', 'Porridge'),
    ('kaese', 'Käsebrot'),
  ],
}) async {
  final app = await CookbookAcceptance.open(
    recipes: [
      for (final (id, name) in vorlagen) listVorlage(id, name),
      listRecipe('lin', 'Linsensuppe', kcal: 466),
    ],
  );
  app.listOptions(textScale: textScale);
  return app;
}

void main() {
  setUpAll(loadRealFonts);

  testWidgets('B30: the row starts with the tile "Neue Vorlage" (a plus, the '
      'words, no line under them), then the Vorlagen as cards in order', (
    tester,
  ) async {
    final app = await _open();
    await app.start(tester);

    await app.chooseRow(tester, CardRow.templates);

    final tile = find.byKey(ListKeys.newTemplate);
    expect(tile, findsOneWidget);
    expect(
      find.descendant(of: tile, matching: find.text('Neue Vorlage')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: tile, matching: find.byIcon(Icons.add_rounded)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: tile, matching: find.byType(Text)),
      findsOneWidget,
      reason: 'no line under the words',
    );
    expect(await app.cardIds(tester), ['por', 'kaese']);
    expect(
      tester.getTopLeft(tile).dx,
      lessThan(tester.getTopLeft(find.byKey(ListKeys.card('por'))).dx),
      reason: 'the tile leads the row',
    );
    expect(find.text('Neue Vorlage'), findsOneWidget, reason: 'nowhere else');
  });

  testWidgets('B30: "Porridge" shows its values and its name whole', (
    tester,
  ) async {
    final app = await _open();
    await app.start(tester);
    await app.chooseRow(tester, CardRow.templates);

    final card = find.byKey(ListKeys.card('por'));
    final values = valuesIn(tester, card, 'the card of "Porridge"');
    expect(values.kcalText, '412 kcal');
    expect((values.fat, values.carbs, values.protein), ('11', '62', '15'));
    expectShownInFull(tester, paragraphOf('Porridge', within: card));
  });

  testWidgets('B30: without any Vorlage the row shows only the tile, no '
      'empty line', (tester) async {
    final app = await _open(vorlagen: const []);
    await app.start(tester);

    await app.chooseRow(tester, CardRow.templates);

    expect(find.byKey(ListKeys.newTemplate), findsOneWidget);
    expect(await app.cardIds(tester), isEmpty);
    expect(find.byKey(ListKeys.emptyLine), findsNothing);
  });

  testWidgets('B30: the tile opens the Vorrat to pick foods', (tester) async {
    final app = await _open();
    await app.start(tester);
    await app.chooseRow(tester, CardRow.templates);

    await tester.tap(find.byKey(ListKeys.newTemplate));
    await app.settle(tester);

    // The page of the tile "Neue Vorlage" before: the Vorrat in pick mode.
    expect(find.byKey(ListKeys.newTemplate), findsNothing);
    expect(find.byKey(ListKeys.card('por')), findsNothing);
  });

  testWidgets('B30: a tap on the card opens the Vorlage; a long press on it '
      'offers "Planen" and "Entfernen"; on "Neue Vorlage" nothing', (
    tester,
  ) async {
    final app = await _open();
    await app.start(tester);
    await app.chooseRow(tester, CardRow.templates);

    await tester.longPress(find.byKey(ListKeys.newTemplate));
    await app.settle(tester);
    expect(find.byKey(CookbookEntryInkWell.planKey), findsNothing);
    expect(find.byKey(CookbookEntryInkWell.removeKey), findsNothing);

    await tester.longPress(find.byKey(ListKeys.card('por')));
    await app.settle(tester);
    expect(find.byKey(CookbookEntryInkWell.planKey), findsOneWidget);
    expect(find.byKey(CookbookEntryInkWell.removeKey), findsOneWidget);
    expect(find.text('Planen'), findsOneWidget);
    expect(find.text('Entfernen'), findsOneWidget);
  });

  testWidgets('B30: a Vorlage is no row of "Alle Rezepte"', (tester) async {
    final app = await _open();
    await app.start(tester);

    expect(find.byKey(ListKeys.row('por')), findsNothing);
    expect(find.byKey(ListKeys.row('lin')), findsOneWidget);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('B30: a long Vorlage name ends after 3 lines with "…" at '
        'text scale $scale; a screen reader reads the full name', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final app = await _open(
        textScale: scale,
        vorlagen: const [('lang', _long)],
      );
      await app.start(tester);
      await app.chooseRow(tester, CardRow.templates);

      final name = paragraphOf(
        _long,
        within: find.byKey(ListKeys.card('lang')),
      );
      expect(name, findsOneWidget);
      final render = tester.renderObject<RenderParagraph>(name);
      expect(render.didExceedMaxLines, isTrue, reason: 'cut by "…"');
      expect(_lines(tester, name), 3, reason: 'it shows 3 lines, not more');
      expect(
        tester.getSemantics(find.byKey(ListKeys.card('lang'))).label,
        contains(_long),
        reason: 'the full name for the screen reader',
      );
      handle.dispose();
    });
  }

  for (final name in ['Skyr', 'Skyr mit Honig', 'Haferflocken mit Skyr']) {
    testWidgets('B30: a short Vorlage name "$name" shows whole, no "…"', (
      tester,
    ) async {
      final app = await _open(vorlagen: [('v', name)]);
      await app.start(tester);
      await app.chooseRow(tester, CardRow.templates);

      final paragraph = paragraphOf(
        name,
        within: find.byKey(ListKeys.card('v')),
      );
      expectShownInFull(tester, paragraph);
      expect(_lines(tester, paragraph), lessThanOrEqualTo(3));
    });
  }
}
