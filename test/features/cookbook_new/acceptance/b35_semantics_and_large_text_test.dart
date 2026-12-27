// B35: screen reader, touch areas and large text on the new parts of the
// Kochbuch page. The kcal bar parts are in b25_kcal_bar_test.dart.
//
// Red for the right reason today: the switch buttons, hearts, cards and the
// tile "Neue Vorlage" do not exist.
import 'dart:ui' show Tristate;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import 'acceptance_harness.dart';
import 'list_harness.dart';

const _longRecipe = 'Ägyptisches Koshari mit Linsen und Röstzwiebeln';
const _longVorlage =
    'Haferflocken mit Skyr, Blaubeeren, Walnüssen und einem Löffel Honig';

Future<CookbookAcceptance> _open(
  WidgetTester tester, {
  double textScale = 1,
}) async {
  final app = await CookbookAcceptance.open(
    recipes: [
      listRecipe('sha', 'Shakshuka', kcal: 324, pinned: true),
      listRecipe(
        'kos',
        _longRecipe,
        kcal: 733,
        fat: 13,
        carbs: 128,
        protein: 26,
      ),
      listVorlage('lang', _longVorlage),
    ],
  );
  app.listOptions(textScale: textScale);
  await app.seedLastCooks(tester, [
    lastCookOf(
      'sha',
      cookedAt: DateTime.utc(2026, 12, 22),
      kcal: 351,
      fat: 22,
      carbs: 17,
      protein: 22,
    ),
    lastCookOf('kos', cookedAt: DateTime.utc(2026, 12, 21), kcal: 733),
  ]);
  return app;
}

void main() {
  setUpAll(loadRealFonts);

  testWidgets('B35: a switch button reads its word and whether it is chosen, '
      'and is at least 48 dp high', (tester) async {
    final handle = tester.ensureSemantics();
    final app = await _open(tester);
    await app.start(tester);

    for (final row in CardRow.values) {
      final node = tester.getSemantics(find.byKey(ListKeys.switchButton(row)));
      expect(node.label, contains(row.label));
      expect(
        node.flagsCollection.isSelected,
        row == CardRow.recent ? Tristate.isTrue : Tristate.isFalse,
        reason: '"${row.label}" chosen',
      );
      expect(
        tester.getSize(find.byKey(ListKeys.switchButton(row))).height,
        greaterThanOrEqualTo(48),
      );
    }
    handle.dispose();
  });

  testWidgets(
    'B35: the hearts of the rows read "Favorit" and their state as a switch, '
    'at least 48 x 48 dp',
    (tester) async {
      final handle = tester.ensureSemantics();
      final app = await _open(tester);
      await app.start(tester);

      for (final (id, on) in [('sha', true), ('kos', false)]) {
        final heart = find.byKey(ListKeys.rowHeart(id));
        final node = tester.getSemantics(heart);
        expect(node.label, contains('Favorit'));
        expect(
          node.flagsCollection.isToggled,
          on ? Tristate.isTrue : Tristate.isFalse,
        );
        expect(
          node.flagsCollection.isToggled,
          isNot(Tristate.none),
          reason: 'a switch',
        );
        final size = tester.getSize(heart);
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
      }
      handle.dispose();
    },
  );

  testWidgets('B35: a recipe card reads name, kcal once, F, K, E; the whole '
      'card is the touch area; a row reads the same, the heart on its own', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final app = await _open(tester);
    await app.start(tester);

    final card = tester.getSemantics(find.byKey(ListKeys.card('sha')));
    expect(card.label, contains('Shakshuka'));
    expect(RegExp('351').allMatches(card.label).length, 1, reason: 'kcal once');
    for (final number in ['22', '17']) {
      expect(card.label, contains(number));
    }
    final row = tester.getSemantics(find.byKey(ListKeys.row('sha')));
    expect(row.label, contains('Shakshuka'));
    expect(RegExp('351').allMatches(row.label).length, 1, reason: 'kcal once');
    expect(row.label, isNot(contains('Favorit')), reason: 'heart on its own');
    handle.dispose();
  });

  testWidgets('B35: a Vorlage card reads its full name; the tile "Neue '
      'Vorlage" is a button of at least 48 x 48 dp', (tester) async {
    final handle = tester.ensureSemantics();
    final app = await _open(tester);
    await app.start(tester);
    await app.chooseRow(tester, CardRow.templates);

    expect(
      tester.getSemantics(find.byKey(ListKeys.card('lang'))).label,
      contains(_longVorlage),
    );
    final tile = find.byKey(ListKeys.newTemplate);
    final node = tester.getSemantics(tile);
    expect(node.label, contains('Neue Vorlage'));
    expect(node.flagsCollection.isButton, isTrue);
    expect(tester.getSize(tile).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(tile).height, greaterThanOrEqualTo(48));
    handle.dispose();
  });

  testWidgets('B35: "Frei kochen" is a button of at least 48 dp height', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final app = await _open(tester);
    await app.start(tester);

    final button = find.byKey(ListKeys.freeCooking);
    final node = tester.getSemantics(button);
    expect(node.label, contains('Frei kochen'));
    expect(node.flagsCollection.isButton, isTrue);
    expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
    handle.dispose();
  });

  group('at text size 2.0 on a phone', () {
    testWidgets('B35: the switch buttons show their whole words, none cut', (
      tester,
    ) async {
      final app = await _open(tester, textScale: 2);
      await app.start(tester);
      tester.view.physicalSize = const Size(360, 2400);
      await tester.pump();

      for (final row in CardRow.values) {
        final word = paragraphOf(
          row.label,
          within: find.byKey(ListKeys.switchButton(row)),
        );
        expectShownInFull(tester, word);
      }
      expect(tester.takeException(), isNull, reason: 'nothing overflows');
    });

    testWidgets('B35: recipe names whole, Vorlage names in at most 3 lines '
        'with "…", the card grows in height', (tester) async {
      final app = await _open(tester, textScale: 2);
      await app.start(tester);
      tester.view.physicalSize = const Size(360, 2400);
      await tester.pump();

      expectShownInFull(
        tester,
        nameOf(_longRecipe, within: find.byKey(ListKeys.card('kos'))),
      );
      await app.chooseRow(tester, CardRow.templates);
      expect(
        tester.getSize(find.byKey(ListKeys.card('lang'))).height,
        greaterThan(100),
        reason: 'the card grows',
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('B35: the empty lines of B31 show whole over several lines', (
      tester,
    ) async {
      final app = await CookbookAcceptance.open(
        recipes: [listRecipe('lin', 'Linsensuppe', kcal: 466)],
      );
      app.listOptions(textScale: 2);
      await app.start(tester);
      tester.view.physicalSize = const Size(360, 2400);
      await tester.pump();

      expectShownInFull(
        tester,
        paragraphOf('Was du kochst, zeigen wir dir hier.'),
      );
      await app.chooseRow(tester, CardRow.favourites);
      expectShownInFull(
        tester,
        paragraphOf(
          'Tipp bei einem Rezept auf das Herz, dann zeigen wir es dir hier.',
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
