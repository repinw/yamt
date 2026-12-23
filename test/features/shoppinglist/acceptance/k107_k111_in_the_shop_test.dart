// Source: K107 to K111, K90 and K14 of lib/features/shoppinglist/CRITERIA.md
// (issue #1068): the side "Im Laden".
// Not tested (phone only): how long the check shows before the row goes, how
// the gap closes (K108); how the check looks in the circle (K90).
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import 'acceptance_harness.dart';

DateTime _at(int n) => acceptanceNow.subtract(Duration(hours: 100 - n));

final ({DateTime day, MealType mealType}) _wednesdayBreakfast = (
  day: DateTime(2026, 11, 18),
  mealType: MealType.breakfast,
);
final ({DateTime day, MealType mealType}) _fridayDinner = (
  day: DateTime(2026, 11, 20),
  mealType: MealType.dinner,
);

const _hint = 'Antippen, was du eingepackt hast.';

Finder get _foot => keyed('shopping_list_shop_foot');

/// The paragraphs of [container] that are not the name [name], with where
/// they stand.
List<({String text, Rect rect})> _partsBesides(
  WidgetTester tester,
  Finder container,
  String name,
) {
  final parts = <({String text, Rect rect})>[];
  for (final element
      in find
          .descendant(of: container, matching: find.byType(RichText))
          .evaluate()) {
    final render = element.renderObject! as RenderParagraph;
    final text = plainWords(render.text.toPlainText()).replaceAll('\u00AD', '');
    if (text.trim().isEmpty || isIconGlyph(text) || isNameText(text, name)) {
      continue;
    }
    final rect = render.localToGlobal(Offset.zero) & render.size;
    parts.add((text: text, rect: rect));
  }
  return parts;
}

void main() {
  setUpAll(loadAppFonts);

  group('K107: what a row shows', () {
    // name, brand, note, quantity, planned, under the name, amount at right
    final rows = <(String, String?, String?, int, bool, String?, String?)>[
      ('Mozzarella', 'Galbani', null, 2, false, 'Galbani', '2×'),
      (
        'Zahnpasta',
        null,
        'die blaue ohne Minze',
        1,
        false,
        'die blaue ohne Minze',
        null,
      ),
      ('Hackfleisch', null, '500 g', 1, false, null, '500 g'),
      (
        'Eier',
        'Bio',
        'Größe M',
        1,
        true,
        'Bio · Größe M · Für Mi · Frühstück',
        null,
      ),
      (
        'Spaghetti',
        null,
        '200 g, 1 Packung',
        1,
        false,
        '200 g, 1 Packung',
        null,
      ),
    ];
    for (final (name, brand, note, quantity, planned, under, amount) in rows) {
      testWidgets('K107: $name: under the name ${under ?? 'nothing'}, amount '
          '${amount ?? 'none'}', (tester) async {
        await pumpListPage(
          tester,
          stored: [
            storedEntry(
              name,
              brand: brand,
              note: note,
              quantity: quantity,
              plannedFor: planned ? _wednesdayBreakfast : null,
              addedAt: _at(1),
            ),
          ],
        );
        await showShop(tester);

        final nameRect = tester.getRect(nameParagraph(shopRow(name), name));
        final parts = _partsBesides(tester, shopRow(name), name);
        expect(
          [for (final part in parts) part.text]..sort(),
          [?under, ?amount]..sort(),
        );
        for (final part in parts) {
          if (part.text == amount) {
            expect(
              part.rect.left,
              greaterThanOrEqualTo(nameRect.right - 1),
              reason: 'the amount stands at the right of the name',
            );
          } else {
            expect(
              part.rect.top,
              greaterThanOrEqualTo(nameRect.bottom - 1),
              reason: 'the line stands under the name',
            );
          }
        }
        expect(
          find.descendant(of: shopRow(name), matching: find.byType(Image)),
          findsNothing,
          reason: 'no photo in this test',
        );
        expect(rowCheck(name), findsOneWidget, reason: 'the empty circle');
      });
    }

    testWidgets('K107: the amount does not cut the name', (tester) async {
      await pumpListPage(
        tester,
        stored: [storedEntry('Kidneybohnen', quantity: 2, note: '400 g')],
      );
      await showShop(tester);

      final paragraph = nameParagraph(shopRow('Kidneybohnen'), 'Kidneybohnen');
      final lines = paintedLines(tester, paragraph);
      expect(lines.join().replaceAll('-', ''), 'Kidneybohnen');
      expect(lines.join(), isNot(contains('…')));
    });

    testWidgets('K107: at the largest text size the amount stands under the '
        'name, which is not cut', (tester) async {
      await pumpListPage(
        tester,
        textScale: 2,
        stored: [storedEntry('Kidneybohnen', quantity: 2, note: '400 g')],
      );
      await showShop(tester);

      final paragraph = nameParagraph(shopRow('Kidneybohnen'), 'Kidneybohnen');
      final nameRect = tester.getRect(paragraph);
      final parts = _partsBesides(
        tester,
        shopRow('Kidneybohnen'),
        'Kidneybohnen',
      );
      expect([for (final part in parts) part.text], ['2 × 400 g']);
      expect(
        parts.single.rect.top,
        greaterThanOrEqualTo(nameRect.bottom - 1),
        reason: 'the amount stands on a line of its own under the name',
      );
      final lines = paintedLines(tester, paragraph);
      expect(
        lines.join(),
        isNot(contains('…')),
        reason: '"Kid-ney…" is the fault',
      );
      expect(lines.join().replaceAll('-', ''), 'Kidneybohnen');
      expectPartsOnOneLine(
        tester,
        find.byWidgetPredicate(
          (widget) =>
              widget is RichText &&
              plainWords(widget.text.toPlainText()) == '2 × 400 g',
        ),
        ['2 × 400 g'],
      );
    });
  });

  group('K108: ticking off', () {
    testWidgets('K108: the foot says what to do and has "Ergänzen"', (
      tester,
    ) async {
      await pumpListPage(
        tester,
        stored: [
          storedEntry('Milch', addedAt: _at(1)),
          storedEntry('Eier', addedAt: _at(2)),
          storedEntry('Brot', addedAt: _at(3)),
          storedEntry('Quark', isDone: true, doneAt: _at(4)),
        ],
      );
      await showShop(tester);

      expect(textIn(_foot, _hint), findsOneWidget);
      expect(
        textIn(keyed('shopping_list_shop_add'), 'Ergänzen'),
        findsOneWidget,
      );
      expect(
        keyed('shopping_list_shop_take_back'),
        findsNothing,
        reason: 'nothing ticked since I opened the page',
      );
    });

    testWidgets('K108: Eier ticked: the row goes, the foot offers it, the '
        'title reads "2 offen", on Zuhause it is first under "Zuletzt '
        'verwendet"', (tester) async {
      await pumpListPage(
        tester,
        stored: [
          storedEntry('Milch', addedAt: _at(1)),
          storedEntry('Eier', addedAt: _at(2)),
          storedEntry('Brot', addedAt: _at(3)),
          storedEntry('Quark', isDone: true, doneAt: _at(4)),
        ],
      );
      await showShop(tester);

      await tickOff(tester, 'Eier');

      expect(shopNames(tester), ['Milch', 'Brot']);
      expect(textIn(_foot, 'Eier'), findsOneWidget);
      expect(
        textIn(keyed('shopping_list_shop_take_back'), 'Zurückholen'),
        findsOneWidget,
      );
      expect(titleCount(tester), '2 offen');
      await showHome(tester);
      expect(homeNames(tester), ['Milch', 'Brot']);
      expect(trayNames(tester).first, 'Eier');
    });
  });

  group('K90: the check stands in the circle', () {
    final checkIcons = {Icons.check, Icons.check_rounded};
    Finder checkIn(Finder of) => find.descendant(
      of: of,
      matching: find.byWidgetPredicate(
        (widget) => widget is Icon && checkIcons.contains(widget.icon),
        description: 'a check mark',
      ),
    );

    String? addressOf(Widget widget) {
      if (widget is AppCachedNetworkImage) return widget.imageUrl;
      if (widget is CachedNetworkImage) return widget.imageUrl;
      if (widget is Image && widget.image is NetworkImage) {
        return (widget.image as NetworkImage).url;
      }
      return null;
    }

    testWidgets('K90: a tap fills the circle with a check, the image stays '
        'until the row goes', (tester) async {
      const url = 'https://images.example.test/vollmilch.jpg';
      await pumpListPage(
        tester,
        stored: [
          storedEntry(
            'Vollmilch',
            stockItemId: 'milk',
            imageUrl: url,
            addedAt: _at(1),
          ),
        ],
      );
      await showShop(tester);
      final image = find.descendant(
        of: shopRow('Vollmilch'),
        matching: find.byWidgetPredicate((widget) => addressOf(widget) == url),
      );
      expect(image, findsWidgets, reason: 'the row shows the image');
      expect(checkIn(rowCheck('Vollmilch')), findsNothing);

      await tester.tap(shopRow('Vollmilch'));
      await tester.pump();

      expect(checkIn(rowCheck('Vollmilch')), findsOneWidget);
      expect(checkIn(shopRow('Vollmilch')), findsOneWidget);
      expect(image, findsWidgets, reason: 'the image stays under the check');
    });
  });

  group('K109: "Zurückholen"', () {
    List<Map<String, dynamic>> stored() => [
      storedEntry('Milch', addedAt: _at(1)),
      storedEntry(
        'Kidneybohnen',
        quantity: 2,
        note: '400 g',
        recipes: ['Chili con Carne'],
        plannedFor: _fridayDinner,
        addedAt: _at(2),
      ),
      storedEntry('Eier', addedAt: _at(3)),
      storedEntry('Brot', addedAt: _at(4)),
    ];

    testWidgets('K109: the foot brings back the entry ticked last, then the '
        'one before, with everything', (tester) async {
      await pumpListPage(tester, stored: stored());
      await showShop(tester);
      await tickOff(tester, 'Kidneybohnen');
      await tickOff(tester, 'Eier');

      expect(textIn(_foot, 'Eier'), findsOneWidget);
      await tapAndSettle(tester, keyed('shopping_list_shop_take_back'));

      expect(shopNames(tester), ['Milch', 'Eier', 'Brot']);
      expect(textIn(_foot, 'Kidneybohnen'), findsOneWidget);
      await tapAndSettle(tester, keyed('shopping_list_shop_take_back'));

      expect(shopNames(tester), ['Milch', 'Kidneybohnen', 'Eier', 'Brot']);
      final texts = paragraphTexts(tester, shopRow('Kidneybohnen'));
      expect(texts, contains('2 × 400 g'));
      expect(texts, contains('Für Fr · Abendessen'));
      expect(
        keyed('shopping_list_recipe_chip_Chili con Carne'),
        findsOneWidget,
      );
      expect(textIn(_foot, _hint), findsOneWidget);
      expect(keyed('shopping_list_shop_take_back'), findsNothing);
    });

    testWidgets('K109: after I leave the list and open it again the foot '
        'reads the hint, and what I ticked stands under "Zuletzt '
        'verwendet"', (tester) async {
      final app = await pumpListPage(tester, stored: stored());
      await showShop(tester);
      await tickOff(tester, 'Eier');

      await app.leaveAndReopen(tester);
      await showShop(tester);

      expect(textIn(_foot, _hint), findsOneWidget);
      expect(keyed('shopping_list_shop_take_back'), findsNothing);
      await showHome(tester);
      expect(trayNames(tester), contains('Eier'));
    });
  });

  testWidgets('K110: "Ergänzen" goes to Zuhause with the tray', (tester) async {
    await pumpListPage(tester, stored: [storedEntry('Milch', addedAt: _at(1))]);
    await showShop(tester);

    await tapAndSettle(tester, keyed('shopping_list_shop_add'));

    expect(keyed('shopping_list_home_list'), findsOneWidget);
    expect(keyed('shopping_list_shop_list'), findsNothing);
    expect(keyed('shopping_list_tray'), findsOneWidget);
  });

  group('K111: nothing is open', () {
    testWidgets('K111: Zuhause, no open entry: "Noch nichts auf der Liste." '
        'and the tray stays with its tiles', (tester) async {
      await pumpListPage(
        tester,
        stored: [storedEntry('Brot', isDone: true, doneAt: _at(1))],
      );

      expect(find.text('Noch nichts auf der Liste.'), findsOneWidget);
      expect(titleCount(tester), '0 offen');
      expect(keyed('shopping_list_tray'), findsOneWidget);
      expect(trayNames(tester), ['Brot']);
    });

    testWidgets('K111: Im Laden, no open entry, nothing ticked since I '
        'opened the page: "Noch nichts auf der Liste."', (tester) async {
      await pumpListPage(
        tester,
        stored: [storedEntry('Brot', isDone: true, doneAt: _at(1))],
      );
      await showShop(tester);

      expect(find.text('Noch nichts auf der Liste.'), findsOneWidget);
      expect(find.text('Alles gekauft.'), findsNothing);
      expect(titleCount(tester), '0 offen');
    });

    testWidgets('K111: Im Laden, the last open entry ticked just now: "Alles '
        'gekauft."', (tester) async {
      await pumpListPage(
        tester,
        stored: [storedEntry('Milch', addedAt: _at(1))],
      );
      await showShop(tester);

      await tickOff(tester, 'Milch');

      expect(find.text('Alles gekauft.'), findsOneWidget);
      expect(find.text('Noch nichts auf der Liste.'), findsNothing);
      expect(titleCount(tester), '0 offen');
    });
  });

  group('K14: the plan stands Im Laden only', () {
    testWidgets('K14: an entry for Wednesday breakfast shows "Für Mi · '
        'Frühstück" under the name Im Laden, not on its tile', (tester) async {
      await pumpListPage(
        tester,
        stored: [
          storedEntry(
            'Haferflocken',
            plannedFor: _wednesdayBreakfast,
            addedAt: _at(1),
          ),
        ],
      );

      expect(
        paragraphTexts(tester, homeTile('Haferflocken')),
        isNot(contains('Für Mi · Frühstück')),
      );
      expect(find.textContaining('Frühstück'), findsNothing);

      await showShop(tester);

      expect(
        paragraphTexts(tester, shopRow('Haferflocken')),
        contains('Für Mi · Frühstück'),
      );
    });
  });
}
