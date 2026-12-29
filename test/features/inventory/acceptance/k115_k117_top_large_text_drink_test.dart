import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../product_search_hub/acceptance/generic_scenario.dart'
    show serverFood;
import '../../product_search_hub/acceptance/search_hub_scenario.dart'
    show searchTest;
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';
import 'k58_k59_support.dart' show useScreen;

// Sources: K115, K116 and K117 in lib/features/inventory/CRITERIA.md (#1062).
// The placement of real photos is "Phone only", so the corner is tested with
// the tile that a food without a photo gets.

double _screenWidth(WidgetTester tester) =>
    tester.view.physicalSize.width / tester.view.devicePixelRatio;

void main() {
  setUpAll(loadAppFonts);

  group('K115: the top', () {
    testWidgets(
      'K115: close button, "Heute" above the meal, "Ändern", "Planen" '
      'with its arrow; the picture on the left under the top row',
      (tester) async {
        await openItemPage(tester, magerquark().copyWith(brand: 'Milbona'));
        expectDock(tester);
        final close = find.byIcon(Icons.close_rounded);
        final when = find.byKey(const Key('eat_page_when_text'));
        final plan = find.text('Planen');
        expect(close, findsOneWidget);
        expect(when, findsOneWidget);
        expect(plan, findsOneWidget);
        expect(find.byKey(eatHeadPictureKey), findsOneWidget);

        expect(textsUnder(tester, when).first, 'Heute');
        expect(find.text('Ändern'), findsOneWidget);
        expect(tester.getCenter(close).dx, lessThan(tester.getCenter(when).dx));
        expect(tester.getCenter(when).dx, lessThan(tester.getCenter(plan).dx));
        final picture = headPictureRect(tester);
        expect(
          picture.right,
          lessThan(_screenWidth(tester) / 2),
          reason: 'left',
        );
        expect(
          picture.top,
          greaterThanOrEqualTo(tester.getRect(when).bottom - 1),
        );
        expect(tester.getRect(plan).overlaps(picture), isFalse);
        expect(tester.getRect(when).right, lessThan(_screenWidth(tester) / 2));
      },
    );

    testWidgets('K115: the name stands large right of the picture, 14 dp '
        'away; under it one small line "Milbona · 320 g im Vorrat"', (
      tester,
    ) async {
      await openItemPage(tester, magerquark().copyWith(brand: 'Milbona'));
      expectDock(tester);
      expectHead(
        tester,
        name: 'Bio Magerquark Natur',
        line: 'Milbona · 320 g im Vorrat',
      );
    });

    testWidgets('K115: no photo and no icon: its first letter on a tile', (
      tester,
    ) async {
      await openItemPage(tester, magerquark());
      expectDock(tester);
      final picture = find.byKey(eatHeadPictureKey);
      expect(picture, findsOneWidget);
      expect(
        find.descendant(of: picture, matching: find.text('B')),
        findsOneWidget,
      );
    });

    testWidgets('K115: a cooked meal has the picture next to its name too', (
      tester,
    ) async {
      await openMealPage(tester, chili());
      expectDock(tester);
      expect(find.byKey(eatHeadPictureKey), findsOneWidget);
    });
  });

  group('K116: large text and a narrow phone', () {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('K116: 360 wide, text size $scale: the number, the portion '
          'field and the main button show whole, the dock stays above the '
          'keyboard, nothing overflows', (tester) async {
        useScreen(tester, scale);
        await openItemPage(tester, magerquark());
        expectOpensReady(tester, number: '1');
        tester.view.viewInsets = FakeViewPadding(
          bottom: 300 * tester.view.devicePixelRatio,
        );
        addTearDown(tester.view.resetViewInsets);
        await dockSettle(tester);

        expect(portionFieldText(tester), 'Portion (150 g)');
        expect(mainText(tester), contains('Ins Tagebuch'));
        expect(mainText(tester), isNot(contains('kcal')), reason: 'K139');
        final dock = tester.getRect(find.byKey(eatDockKey));
        expect(dock.top, greaterThanOrEqualTo(0));
        expect(dock.bottom, lessThanOrEqualTo(800 - 300 + 1));
        expect(dock.left, greaterThanOrEqualTo(0));
        expect(dock.right, lessThanOrEqualTo(360));
        for (final key in [
          eatDockNumberKey,
          eatDockPortionFieldKey,
          eatDockMainButtonKey,
        ]) {
          final rect = tester.getRect(find.byKey(key));
          expect(
            rect.bottom,
            lessThanOrEqualTo(800 - 300 + 1),
            reason: '$key above the keyboard',
          );
          expect(rect.right, lessThanOrEqualTo(360 + 1), reason: '$key inside');
        }
        expect(tester.takeException(), isNull, reason: 'no overflow');
      });
    }
  });

  group('K117: a drink without a package size reads "Je 100 ml"', () {
    Map<String, Object?> food(String name, String basis) => serverFood(
      id: name.toLowerCase(),
      name: name,
      note: null,
      icon: 'milch',
      basis: basis,
      kcal: 60,
      fat: 3,
      carbs: 5,
      protein: 3,
    );

    final rows = <(String, String, String, String)>[
      // name, basis, column, field
      ('Vollmilch', 'ml', 'Je 100 ml', 'Milliliter'),
      ('Rapsöl', 'ml', 'Je 100 ml', 'Milliliter'),
      ('Haferflocken', 'g', 'Je 100 g', 'Gramm'),
    ];
    for (final (name, basis, column, field) in rows) {
      searchTest('K117: "$name" per 100 $basis, no package size: "$column", '
          '"$field"', (tester) async {
        await openApfelPage(
          tester,
          server: food(name, basis),
          typed: name,
          row: name,
        );
        expectDock(tester);
        expect(find.text(column), findsWidgets);
        expect(
          find.text(basis == 'ml' ? 'Je 100 g' : 'Je 100 ml'),
          findsNothing,
        );
        expect(portionFieldText(tester), field);
      });
    }

    searchTest('K117: "milch 400ml" typed, tap Vollmilch: "Je 100 ml", number '
        '400, "Milliliter"', (tester) async {
      await openApfelPage(
        tester,
        server: food('Vollmilch', 'ml'),
        typed: 'milch 400ml',
        row: 'Vollmilch',
      );
      expectDock(tester);
      expect(find.text('Je 100 ml'), findsWidgets);
      expect(numberText(tester), '400');
      expect(portionFieldText(tester), 'Milliliter');
    });
  });
}
