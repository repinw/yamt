import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../product_search_hub/acceptance/generic_scenario.dart'
    show serverFood;
import '../../product_search_hub/acceptance/search_hub_scenario.dart'
    show searchTest;
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'k58_k59_support.dart' show useScreen;

// Sources: K115, K116 and K117 in lib/features/inventory/CRITERIA.md (#1062).
// The placement of real photos is "Phone only", so the corner is tested with
// the tile that a food without a photo gets.

double _screenWidth(WidgetTester tester) =>
    tester.view.physicalSize.width / tester.view.devicePixelRatio;

void main() {
  group('K115: the top', () {
    testWidgets('K115: close button, the pill "Heute · ...", "Planen"; the '
        'picture flush in the top right corner; the pill is not at the right '
        'end', (tester) async {
      await openItemPage(tester, magerquark().copyWith(brand: 'Milbona'));
      expectDock(tester);
      final close = find.byIcon(Icons.close_rounded);
      final pill = find.byKey(const Key('eat_page_when_button'));
      final plan = find.text('Planen');
      final picture = find.byKey(eatPageCornerPictureKey);
      expect(close, findsOneWidget);
      expect(pill, findsOneWidget);
      expect(plan, findsOneWidget);
      expect(
        picture,
        findsOneWidget,
        reason: 'the picture stands in the corner',
      );

      expect(norm(textsUnder(tester, pill).join(' ')), startsWith('Heute ·'));
      expect(tester.getCenter(close).dx, lessThan(tester.getCenter(pill).dx));
      expect(tester.getCenter(pill).dx, lessThan(tester.getCenter(plan).dx));

      final rect = tester.getRect(picture);
      expect(
        rect.right,
        closeTo(_screenWidth(tester), 1),
        reason: 'flush right',
      );
      expect(rect.top, closeTo(0, 1), reason: 'flush at the top edge');
      expect((rect.width - rect.height).abs(), lessThan(1), reason: 'square');
      expect(
        rect.bottom,
        greaterThan(tester.getRect(pill).bottom),
        reason: 'down past the top row',
      );
      expect(
        tester.getRect(plan).overlaps(rect),
        isTrue,
        reason: '"Planen" lies over the picture',
      );
      expect(tester.getRect(pill).right, lessThan(rect.left + 1));
    });

    testWidgets('K115: the name stands large left, beside the picture; under '
        'it one small line "Milbona · 320 g im Vorrat"', (tester) async {
      await openItemPage(tester, magerquark().copyWith(brand: 'Milbona'));
      expectDock(tester);
      final name = find.text('Bio Magerquark Natur');
      expect(name, findsOneWidget);
      final picture = tester.getRect(find.byKey(eatPageCornerPictureKey));
      expect(tester.getRect(name).right, lessThanOrEqualTo(picture.left + 1));
      final line = find.text('Milbona · 320 g im Vorrat');
      expect(line, findsOneWidget);
      expect(
        tester.getTopLeft(line).dy,
        greaterThan(tester.getBottomLeft(name).dy - 1),
      );
    });

    testWidgets('K115: no photo and no icon: its first letter on a tile', (
      tester,
    ) async {
      await openItemPage(tester, magerquark());
      expectDock(tester);
      final picture = find.byKey(eatPageCornerPictureKey);
      expect(picture, findsOneWidget);
      expect(
        find.descendant(of: picture, matching: find.text('B')),
        findsOneWidget,
      );
    });

    testWidgets('K115: a cooked meal has the picture in the corner too', (
      tester,
    ) async {
      await openMealPage(tester, chili());
      expectDock(tester);
      expect(find.byKey(eatPageCornerPictureKey), findsOneWidget);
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
        expect(mainText(tester), contains('kcal'));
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
