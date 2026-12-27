// B38 and B47: all recipes stand as a list under "Alle Rezepte"; an empty
// Kochbuch still works. The kcal stands in the bar of the picture (B25).
//
// Red for the right reason today: the heading reads "Rezepte"; the rows have
// no heart; the strip "Ohne Rezept" stands where the switch buttons and the
// row of cards belong.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';

import 'acceptance_harness.dart';
import 'list_harness.dart';

const _long = 'Hack-Spitzkohl-Pfanne mit Reis';

void main() {
  testWidgets('B38: each recipe is one row, stacked, not a grid tile', (
    tester,
  ) async {
    final app = await CookbookAcceptance.open(
      recipes: [
        listRecipe(
          'shak',
          'Shakshuka',
          kcal: 324,
          imageUrl: 'https://example.test/shakshuka.jpg',
        ),
        listRecipe('hack', _long, kcal: 403),
      ],
    );
    app.listOptions();
    await app.start(tester);

    final first = find.byKey(ListKeys.row('shak'));
    final second = find.byKey(ListKeys.row('hack'));
    expect(first, findsOneWidget, reason: 'a row for "Shakshuka"');
    expect(second, findsOneWidget, reason: 'a row for the second recipe');
    final screen =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    final a = tester.getRect(first);
    final b = tester.getRect(second);
    expect(a.left, b.left, reason: 'the rows share their left edge');
    expect(
      (a.top - b.top).abs(),
      greaterThanOrEqualTo(a.height.clamp(1, double.infinity)),
      reason: 'the rows stand one above the other',
    );
    expect(
      a.width,
      greaterThan(screen * 0.7),
      reason: 'a row is as wide as the page, no half-width tile',
    );
    await app.drainImageCache(tester);
  });

  testWidgets(
    'B38: a row has the picture on the left, then name, then values',
    (tester) async {
      final app = await CookbookAcceptance.open(
        recipes: [listRecipe('hack', _long, kcal: 403)],
      );
      app.listOptions();
      await app.start(tester);

      final row = find.byKey(ListKeys.row('hack'));
      final picture = find.descendant(
        of: row,
        matching: find.byKey(ListKeys.rowPicture('hack')),
      );
      final name = find.descendant(of: row, matching: find.text(_long));
      expect(picture, findsOneWidget, reason: 'the picture inside the row');
      expect(name, findsOneWidget, reason: 'the whole name inside the row');
      final values = valuesOfRow(tester, 'hack');
      expect(values.kcalText, '≈ 403 kcal', reason: 'the bar of the picture');

      final pictureRect = tester.getRect(picture);
      final nameRect = tester.getRect(name);
      expect(
        pictureRect.right,
        lessThanOrEqualTo(nameRect.left),
        reason: 'the picture stands left of the name',
      );
      final kcal = find.descendant(
        of: row,
        matching: find.byWidgetPredicate(
          (w) =>
              w is RichText &&
              w.text.toPlainText().replaceAll('\u00a0', ' ').contains('F 21'),
        ),
      );
      expect(
        tester.getTopLeft(kcal.first).dy,
        greaterThanOrEqualTo(nameRect.bottom - 1),
        reason: 'the value line stands under the name',
      );
      expect(
        tester.getTopLeft(kcal.first).dx,
        nameRect.left,
        reason: 'name and value line share their left edge',
      );
    },
  );

  testWidgets('B38: the heading "Alle Rezepte" has the sort button at its '
      'right end, below the row of cards', (tester) async {
    final app = await CookbookAcceptance.open(
      recipes: [listRecipe('shak', 'Shakshuka', kcal: 324)],
    );
    app.listOptions();
    await app.seedLastCooks(tester, [
      lastCookOf('shak', cookedAt: DateTime.utc(2026, 12, 22), kcal: 351),
    ]);
    await app.start(tester);

    final heading = find.text('Alle Rezepte');
    final sort = find.byKey(ListKeys.sort);
    expect(heading, findsOneWidget);
    expect(sort, findsOneWidget, reason: 'the sort button');
    final headingRect = tester.getRect(heading);
    final sortRect = tester.getRect(sort);
    expect(
      sortRect.left,
      greaterThan(headingRect.right),
      reason: 'the sort button stands right of "Alle Rezepte"',
    );
    expect(
      (sortRect.center.dy - headingRect.center.dy).abs(),
      lessThan(headingRect.height),
      reason: 'on the line of "Alle Rezepte"',
    );
    final screen =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    expect(
      sortRect.right,
      greaterThan(screen * 0.6),
      reason: 'at the right end of the line',
    );
    expect(
      tester.getTopLeft(heading).dy,
      greaterThan(tester.getBottomLeft(find.byKey(ListKeys.cards)).dy - 1),
      reason: 'below the row of cards',
    );
    expect(
      tester.getTopLeft(find.byKey(ListKeys.row('shak'))).dy,
      greaterThan(sortRect.bottom - 1),
      reason: 'the rows follow the heading',
    );
  });

  testWidgets('B47: an empty Kochbuch shows header, "Frei kochen", the '
      'switch row and "Rezept", no list, no sort button, no error', (
    tester,
  ) async {
    final app = await CookbookAcceptance.open();
    app.listOptions();
    await app.start(tester);

    expect(find.text('Utensilien'), findsOneWidget, reason: 'header, B10');
    expect(find.byKey(ListKeys.freeCooking), findsOneWidget, reason: 'B2');
    expect(
      find.byKey(ListKeys.switchButton(CardRow.recent)),
      findsOneWidget,
      reason: 'the three switch buttons, B26',
    );
    expect(find.text('Zuletzt gekocht'), findsWidgets);
    expect(find.text('Was du kochst, zeigen wir dir hier.'), findsOneWidget);
    expect(find.text('Alle Rezepte'), findsNothing, reason: 'no heading');
    expect(find.text('Rezept'), findsOneWidget, reason: 'the button, B4');
    expect(find.byKey(ListKeys.sort), findsNothing, reason: 'no sort button');
    expect(
      find.byWidgetPredicate((w) {
        final key = w.key;
        return key is ValueKey<String> &&
            (key.value.startsWith('cookbook-recipe-'));
      }),
      findsNothing,
      reason: 'no recipe row, no heart',
    );
    expect(
      find.text(
        'Noch keine Rezepte. Fotografier eins ab, füg es ein, tipp es oder '
        'nimm einen Link.',
      ),
      findsOneWidget,
      reason: 'the text of an empty Kochbuch',
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Erneut versuchen'), findsNothing);

    await tester.tap(find.text('Rezept'));
    await app.settle(tester);
    expect(
      find.text('Selbst tippen'),
      findsOneWidget,
      reason: '"Rezept" works',
    );
  });

  testWidgets('B47: the first saved recipe shows as a row and the sort '
      'button appears', (tester) async {
    final app = await CookbookAcceptance.open();
    app.listOptions();
    await app.start(tester);
    await app.typeWholeRecipe(tester);
    await app.tapText(tester, 'Ohne Anleitung speichern');
    final saved = app.saved('Nudelsalat');
    expect(saved, isNotNull, reason: 'the recipe is saved');

    app.router.go(AppRoutes.homeInventoryTemplates);
    await app.settle(tester);

    expect(
      find.byKey(ListKeys.row(saved!.id)),
      findsOneWidget,
      reason: 'the first recipe stands as a row',
    );
    expect(find.byKey(ListKeys.sort), findsOneWidget, reason: 'sort button');
    expect(find.text('Alle Rezepte'), findsOneWidget);
  });

  testWidgets('B38: a row has a heart at its right end; every recipe stands in '
      'the list, also those with a card; no Vorlage', (tester) async {
    final app = await CookbookAcceptance.open(
      recipes: [
        listRecipe('shak', 'Shakshuka', kcal: 324, pinned: true),
        listRecipe('hack', _long, kcal: 403),
        listVorlage('por', 'Porridge'),
      ],
    );
    app.listOptions();
    await app.seedLastCooks(tester, [
      lastCookOf('hack', cookedAt: DateTime.utc(2026, 12, 22), kcal: 403),
    ]);
    await app.start(tester);

    expect(await app.cardIds(tester), ['hack'], reason: 'it has a card');
    for (final id in ['shak', 'hack']) {
      final row = find.byKey(ListKeys.row(id));
      expect(row, findsOneWidget, reason: 'the row of "$id"');
      final heart = find.byKey(ListKeys.rowHeart(id));
      expect(heart, findsOneWidget, reason: 'the heart of "$id"');
      expect(
        tester.getCenter(heart).dx,
        greaterThan(
          tester
                  .getRect(
                    find.descendant(
                      of: row,
                      matching: find.text(id == 'shak' ? 'Shakshuka' : _long),
                    ),
                  )
                  .right -
              1,
        ),
        reason: 'the heart stands right of the name',
      );
    }
    expect(find.byKey(ListKeys.row('por')), findsNothing, reason: 'no Vorlage');
  });
}
