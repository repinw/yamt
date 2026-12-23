// Source: K100 to K105 of lib/features/shoppinglist/CRITERIA.md (issue #1068).
// Not tested (phone only): the colors and the size of the stand-in and the
// amount (K102); where exactly a given name breaks at a given width and font
// (K104).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';

/// The time of adding of the [n]th entry of a test: an hour apart.
DateTime _at(int n) => acceptanceNow.subtract(Duration(hours: 100 - n));

Finder get _sheet => find.byType(BottomSheet);

void main() {
  setUpAll(loadAppFonts);

  group('K100: two states', () {
    testWidgets('K100: the page opens on Zuhause with "4 offen" and the '
        'switch', (tester) async {
      await pumpListPage(
        tester,
        stored: [
          storedEntry('Milch', addedAt: _at(1)),
          storedEntry('Eier', addedAt: _at(2)),
          storedEntry('Brot', addedAt: _at(3)),
          storedEntry('Käse', addedAt: _at(4)),
          storedEntry('Quark', isDone: true, doneAt: _at(5)),
          storedEntry('Skyr', isDone: true, doneAt: _at(6)),
        ],
      );

      expect(find.text('Einkauf'), findsOneWidget);
      expect(titleCount(tester), '4 offen');
      expect(
        find.descendant(
          of: keyed('shopping_list_state_home'),
          matching: find.text('Zuhause'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: keyed('shopping_list_state_shop'),
          matching: find.text('Im Laden'),
        ),
        findsOneWidget,
      );
      expect(
        keyed('shopping_list_home_list'),
        findsOneWidget,
        reason: 'Zuhause is picked: its list shows',
      );
      expect(keyed('shopping_list_shop_list'), findsNothing);
    });

    testWidgets('K100: "Im Laden" shows the same 4 entries as rows and the '
        'title still reads "4 offen"', (tester) async {
      await pumpListPage(
        tester,
        stored: [
          storedEntry('Milch', addedAt: _at(1)),
          storedEntry('Eier', addedAt: _at(2)),
          storedEntry('Brot', addedAt: _at(3)),
          storedEntry('Käse', addedAt: _at(4)),
          storedEntry('Quark', isDone: true, doneAt: _at(5)),
        ],
      );

      await showShop(tester);

      expect(keyed('shopping_list_shop_list'), findsOneWidget);
      expect(keyed('shopping_list_home_list'), findsNothing);
      expect(shopNames(tester), ['Milch', 'Eier', 'Brot', 'Käse']);
      expect(titleCount(tester), '4 offen');
    });

    testWidgets('K100: no tab bar, no sort button, no progress line, no '
        '"Im Wagen", no "Fertig" on the page, no three-dot button', (
      tester,
    ) async {
      await pumpListPage(
        tester,
        stored: [
          storedEntry('Milch', addedAt: _at(1)),
          storedEntry('Eier', isDone: true, doneAt: _at(2)),
        ],
      );

      for (final side in [showHome, showShop]) {
        await side(tester);
        expect(find.text('Vorschläge'), findsNothing);
        expect(find.textContaining('Vorschläge'), findsNothing);
        expect(keyed('shopping_list_tab_list'), findsNothing);
        expect(keyed('shopping_list_tab_suggestions'), findsNothing);
        expect(keyed('shopping_list_tab_favorites'), findsNothing);
        expect(keyed('shopping_list_order_button'), findsNothing);
        expect(keyed('shopping_list_progress_label'), findsNothing);
        expect(find.textContaining('im Wagen'), findsNothing);
        expect(find.text('Im Wagen'), findsNothing);
        expect(keyed('shopping_list_finish_button'), findsNothing);
        expect(find.text('Fertig'), findsNothing);
        expect(find.text('Einkauf abschließen'), findsNothing);
        expect(find.byIcon(Icons.more_vert), findsNothing);
        expect(find.byIcon(Icons.more_horiz), findsNothing);
      }
    });
  });

  group('K101: the order of adding, the oldest first', () {
    testWidgets('K101: I add Milch, then Eier, then Brot: Milch, Eier, Brot, '
        'on both states', (tester) async {
      final app = await pumpListPage(tester);
      for (final name in ['Milch', 'Eier', 'Brot']) {
        app.clock.advance(const Duration(minutes: 5));
        await addInTray(tester, name);
      }

      expect(homeNames(tester), ['Milch', 'Eier', 'Brot']);
      await showShop(tester);
      expect(shopNames(tester), ['Milch', 'Eier', 'Brot']);
    });

    testWidgets('K101: raising Milch by typing it again keeps its place', (
      tester,
    ) async {
      final app = await pumpListPage(tester);
      for (final name in ['Milch', 'Eier', 'Brot']) {
        app.clock.advance(const Duration(minutes: 5));
        await addInTray(tester, name);
      }
      app.clock.advance(const Duration(minutes: 5));
      await addInTray(tester, 'Milch');

      expect(homeNames(tester), ['Milch', 'Eier', 'Brot']);
      expect(
        paragraphTexts(tester, homeTile('Milch')).any((t) => t == '2×'),
        isTrue,
        reason: 'Milch shows 2×',
      );
    });

    testWidgets('K101: Eier ticked Im Laden and put back from "Zuletzt '
        'verwendet" comes last', (tester) async {
      final app = await pumpListPage(tester);
      for (final name in ['Milch', 'Eier', 'Brot']) {
        app.clock.advance(const Duration(minutes: 5));
        await addInTray(tester, name);
      }
      await showShop(tester);
      await tickOff(tester, 'Eier');
      await showHome(tester);
      app.clock.advance(const Duration(minutes: 5));
      await tapAndSettle(tester, trayTile('Eier'));

      expect(homeNames(tester), ['Milch', 'Brot', 'Eier']);
      await showShop(tester);
      expect(shopNames(tester), ['Milch', 'Brot', 'Eier']);
    });

    testWidgets('K101: Eier ticked and taken back at once keeps its place', (
      tester,
    ) async {
      final app = await pumpListPage(tester);
      for (final name in ['Milch', 'Eier', 'Brot']) {
        app.clock.advance(const Duration(minutes: 5));
        await addInTray(tester, name);
      }
      await showShop(tester);
      await tickOff(tester, 'Eier');
      app.clock.advance(const Duration(minutes: 5));
      await tapAndSettle(tester, keyed('shopping_list_shop_take_back'));

      expect(shopNames(tester), ['Milch', 'Eier', 'Brot']);
      await showHome(tester);
      expect(homeNames(tester), ['Milch', 'Eier', 'Brot']);
    });

    testWidgets('K101: a standing order that comes due after Brot was added '
        'stands last', (tester) async {
      await pumpListPage(
        tester,
        stored: [
          storedEntry('Milch', addedAt: _at(1)),
          storedEntry('Eier', addedAt: _at(2)),
          storedEntry('Brot', addedAt: _at(3)),
          storedEntry(
            'Butter',
            isDone: true,
            doneAt: _at(0),
            repeatEveryDays: 7,
            // Due after Brot was added, and before now.
            nextDueDate: acceptanceNow.subtract(const Duration(hours: 12)),
          ),
        ],
      );

      expect(homeNames(tester), ['Milch', 'Eier', 'Brot', 'Butter']);
    });

    testWidgets('K101: entries stored without a time of adding stand first, '
        'A to Z; what is added later stands after them', (tester) async {
      final app = await pumpListPage(
        tester,
        stored: [storedEntry('Zwiebeln'), storedEntry('Brot')],
      );
      app.clock.advance(const Duration(minutes: 5));
      await addInTray(tester, 'Käse');

      expect(homeNames(tester), ['Brot', 'Zwiebeln', 'Käse']);
    });
  });

  group('K102: what a tile shows', () {
    // name, quantity, note, brand, plan, line under the name (none: null)
    final rows = <(String, int, String?, String?, bool, String?)>[
      ('Gurke', 1, null, null, false, null),
      ('Bananen', 6, null, null, false, '6×'),
      ('Hackfleisch', 1, '500 g', null, false, '500 g'),
      ('Kidneybohnen', 2, '400 g', null, false, '2 × 400 g'),
      ('Petersilie', 1, '½ Bund', null, false, '½ Bund'),
      ('Zahnpasta', 1, 'die blaue ohne Minze', null, false, null),
      ('Zahnpasta', 3, 'die blaue ohne Minze', null, false, '3×'),
      ('Spaghetti', 1, '200 g, 1 Packung', null, false, null),
      ('Milch', 1, null, 'Weihenstephan', false, null),
      ('Eier', 1, null, null, true, null),
    ];
    for (final (name, quantity, note, brand, planned, expected) in rows) {
      testWidgets('K102: $name, quantity $quantity, note ${note ?? '-'}, '
          'brand ${brand ?? '-'}${planned ? ', planned' : ''}: line '
          '${expected ?? 'none'}', (tester) async {
        await pumpListPage(
          tester,
          stored: [
            storedEntry(
              name,
              quantity: quantity,
              note: note,
              brand: brand,
              plannedFor: planned
                  ? (day: DateTime(2026, 11, 18), mealType: MealType.breakfast)
                  : null,
              addedAt: _at(1),
            ),
          ],
        );

        final besides = paragraphTexts(
          tester,
          homeTile(name),
        ).where((text) => !isNameText(text, name)).toList();
        expect(besides, expected == null ? isEmpty : [expected]);
      });
    }

    testWidgets('K102: a name without an icon shows its first letter as a '
        'capital', (tester) async {
      await pumpListPage(
        tester,
        stored: [storedEntry('Zaubertrank', addedAt: _at(1))],
      );

      expect(
        find.descendant(of: homeTile('Zaubertrank'), matching: find.text('Z')),
        findsOneWidget,
      );
      // At 390 dp the name may break at a syllable (K104): compare it
      // without its breaks.
      expect(
        paragraphTexts(
          tester,
          homeTile('Zaubertrank'),
        ).map((text) => text.replaceAll('-', '')),
        contains('Zaubertrank'),
      );
    });
  });

  group('K103: four tiles in a row', () {
    List<List<String>> rowsOf(WidgetTester tester, List<String> names) {
      final rows = <double, List<String>>{};
      for (final name in names) {
        final top = tester.getTopLeft(homeTile(name)).dy.roundToDouble();
        rows.putIfAbsent(top, () => []).add(name);
      }
      return [for (final key in rows.keys.toList()..sort()) rows[key]!];
    }

    testWidgets('K103: six entries stand four and two on a 390 dp phone', (
      tester,
    ) async {
      await pumpListPage(
        tester,
        stored: [
          for (var i = 0; i < 6; i++)
            storedEntry('Ding${'abcdef'[i]}', addedAt: _at(i)),
        ],
      );

      final names = homeNames(tester);
      expect(names, hasLength(6));
      final rows = rowsOf(tester, names);
      expect([for (final row in rows) row.length], [4, 2]);
    });

    testWidgets('K103: the tiles of the tray stand four in a row', (
      tester,
    ) async {
      await pumpListPage(
        tester,
        stored: [
          for (var i = 0; i < 6; i++)
            storedEntry('Rest${'abcdef'[i]}', isDone: true, doneAt: _at(i)),
        ],
      );

      final names = trayNames(tester);
      expect(names.length, greaterThanOrEqualTo(5));
      final tops = [
        for (final name in names.take(5))
          tester.getTopLeft(trayTile(name)).dy.roundToDouble(),
      ];
      expect(
        tops.take(4).toSet(),
        hasLength(1),
        reason: 'four in the first row',
      );
      expect(tops[4], greaterThan(tops[0]), reason: 'the fifth is in the next');
    });

    testWidgets('K103: at a larger text size a row holds fewer, never fewer '
        'than two', (tester) async {
      await pumpListPage(
        tester,
        textScale: 2,
        stored: [
          for (var i = 0; i < 6; i++)
            storedEntry('Ding${'abcdef'[i]}', addedAt: _at(i)),
        ],
      );

      final names = homeNames(tester);
      expect(names, hasLength(6));
      final rows = rowsOf(tester, names);
      expect(rows.first.length, inInclusiveRange(2, 3));
    });
  });

  group('K104: a long name breaks at a syllable', () {
    // Narrows the phone from 390 dp until the name needs more than one line,
    // and returns what its paragraph paints there.
    Future<List<String>> firstBreak(
      WidgetTester tester,
      String name, {
      bool cut = false,
    }) async {
      await pumpListPage(tester, stored: [storedEntry(name, addedAt: _at(1))]);
      var lines = <String>[];
      for (var width = 390.0; width >= 150; width -= 10) {
        await setPhoneWidth(tester, width);
        final paragraph = nameParagraph(homeTile(name), name);
        lines = paintedLines(tester, paragraph);
        expect(
          paintedLineCount(tester, paragraph),
          lessThanOrEqualTo(2),
          reason: 'at most two lines at $width dp',
        );
        final broken = lines.length > 1;
        if (cut ? broken && lines.last.endsWith('…') : broken) return lines;
      }
      return lines;
    }

    void expectBrokenAt(List<String> lines, String name, Set<String> firsts) {
      expect(lines, hasLength(2), reason: '"$name" stands in two lines');
      expect(
        firsts,
        contains(lines.first),
        reason: '"$name" breaks at a syllable with a hyphen: $lines',
      );
      expect(
        lines.first.replaceAll('-', '') + lines.last,
        name,
        reason: 'no letter is lost: $lines',
      );
    }

    testWidgets('K104: "Leberwurst fein" breaks between its words', (
      tester,
    ) async {
      final lines = await firstBreak(tester, 'Leberwurst fein');
      expect(lines, ['Leberwurst', 'fein']);
    });

    testWidgets('K104: "Käseaufschnitt" breaks at a syllable with a hyphen', (
      tester,
    ) async {
      final lines = await firstBreak(tester, 'Käseaufschnitt');
      expectBrokenAt(lines, 'Käseaufschnitt', {'Kä-', 'Käse-', 'Käseauf-'});
    });

    testWidgets('K104: "Hackfleisch" is "Hack-" / "fleisch"', (tester) async {
      final lines = await firstBreak(tester, 'Hackfleisch');
      expect(lines, ['Hack-', 'fleisch']);
    });

    testWidgets('K104: "Rahmspinat" breaks at a syllable, never inside a '
        'letter group', (tester) async {
      final lines = await firstBreak(tester, 'Rahmspinat');
      expectBrokenAt(lines, 'Rahmspinat', {'Rahm-', 'Rahmspi-'});
    });

    for (final name in ['LASAGNE BOLOGNESE', 'Eiweißbrot Proteinkorn']) {
      testWidgets('K104: "$name" (three lines) is cut after two, the second '
          'line holds letters before "…"', (tester) async {
        final lines = await firstBreak(tester, name, cut: true);
        expect(lines, hasLength(2), reason: 'two lines: $lines');
        expect(lines.last, endsWith('…'));
        expect(
          lines.last.replaceAll(RegExp(r'[…\-]'), '').trim(),
          isNotEmpty,
          reason: 'a line with only "…" is a fault: $lines',
        );
      });
    }

    testWidgets('K104: "Milch" is one line, no hyphen, no "…"', (tester) async {
      await pumpListPage(
        tester,
        stored: [storedEntry('Milch', addedAt: _at(1))],
      );

      final lines = paintedLines(
        tester,
        nameParagraph(homeTile('Milch'), 'Milch'),
      );
      expect(lines, ['Milch']);
    });

    // The phone of the finding is 360 x 780 dp. At the small text size 0.90
    // (and 0.93) the tile there is 74 dp wide, "Eiweißbrot" fits on a line,
    // "Eiweißbrot -" does not, and the dash then stands alone on a line of its
    // own and is cut away: the second line is only "…". At 1.0 it is
    // "- Protein…"; the test keeps that size, it must stay good.
    for (final scale in [0.9, 0.93, 1.0]) {
      testWidgets('K104: "Eiweißbrot - Proteinkorn mit Leinsamen" on a tile of '
          'a 360 dp phone at text size $scale: no line is only a dash or only '
          '"…", the second line holds letters before "…"', (tester) async {
        const name = 'Eiweißbrot - Proteinkorn mit Leinsamen';
        await pumpListPage(
          tester,
          stored: [storedEntry(name, addedAt: _at(1))],
          width: 360,
          height: 780,
          textScale: scale,
        );

        final paragraph = nameParagraph(homeTile(name), name);
        final lines = paintedLines(tester, paragraph);
        expect(paintedLineCount(tester, paragraph), lessThanOrEqualTo(2));
        expect(lines, hasLength(2), reason: 'two lines: $lines');
        expect(lines.last, endsWith('…'));
        for (final line in lines) {
          expect(
            line.replaceAll(RegExp(r'[…\-\s]'), ''),
            isNotEmpty,
            reason: 'a line with only a dash or only "…" is a fault: $lines',
          );
        }
        expect(
          lines.last.replaceAll(RegExp(r'[…\-\s]'), ''),
          isNotEmpty,
          reason: 'the second line holds letters before "…": $lines',
        );
      });
    }

    testWidgets('K104: "Paprikaschote(n), rote (klein gewürfelt)" on a tile '
        'of a 360 dp phone: the "…" follows a letter, a digit or a closing '
        'bracket, never a comma or an opening bracket', (tester) async {
      const name = 'Paprikaschote(n), rote (klein gewürfelt)';
      await pumpListPage(
        tester,
        stored: [storedEntry(name, addedAt: _at(1))],
        width: 360,
        height: 780,
      );

      final paragraph = nameParagraph(homeTile(name), name);
      final lines = paintedLines(tester, paragraph);
      expect(paintedLineCount(tester, paragraph), lessThanOrEqualTo(2));
      expect(lines, hasLength(2), reason: 'two lines: $lines');
      expect(lines.last, endsWith('…'));
      expect(
        lines.last,
        matches(RegExp(r'[\p{L}\p{N})]…$', unicode: true)),
        reason: 'a letter, a digit or ")" right before the "…": $lines',
      );
      expect(
        lines.last.replaceAll(RegExp(r'[…\-\s]'), ''),
        isNotEmpty,
        reason: 'the second line holds letters before "…": $lines',
      );
    });

    testWidgets('K104: a long name in a row "Im Laden" stands in at most two '
        'lines, the last with letters before "…"', (tester) async {
      const name = 'Eiweißbrot Proteinkorn Vollkorn Sonnenblumenkerne';
      await pumpListPage(tester, stored: [storedEntry(name, addedAt: _at(1))]);
      await showShop(tester);

      final paragraph = nameParagraph(shopRow(name), name);
      expect(paintedLineCount(tester, paragraph), lessThanOrEqualTo(2));
      final lines = paintedLines(tester, paragraph);
      expect(lines, hasLength(2));
      expect(lines.last, endsWith('…'));
      expect(lines.last.replaceAll(RegExp(r'[…\-]'), '').trim(), isNotEmpty);
    });
  });

  group('K105: tap on Zuhause opens, tap Im Laden ticks off', () {
    testWidgets('K105: a tap on a tile opens its details and ticks nothing '
        'off', (tester) async {
      await pumpListPage(
        tester,
        stored: [storedEntry('Milch', addedAt: _at(1))],
      );

      await tapAndSettle(tester, homeTile('Milch'));

      expect(_sheet, findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await settle(tester);
      expect(_sheet, findsNothing);
      expect(homeNames(tester), ['Milch']);
      expect(titleCount(tester), '1 offen');
    });

    testWidgets('K105: a tap on a row Im Laden ticks the entry off', (
      tester,
    ) async {
      await pumpListPage(
        tester,
        stored: [
          storedEntry('Milch', addedAt: _at(1)),
          storedEntry('Eier', addedAt: _at(2)),
        ],
      );
      await showShop(tester);

      await tapAndSettle(tester, shopRow('Milch'));

      expect(_sheet, findsNothing, reason: 'no details sheet Im Laden');
      expect(shopNames(tester), ['Eier']);
      await showHome(tester);
      expect(homeNames(tester), ['Eier']);
      expect(trayNames(tester), contains('Milch'));
    });

    testWidgets('K105: a tap on a tile in the tray puts it on the list', (
      tester,
    ) async {
      await pumpListPage(
        tester,
        stored: [
          storedEntry('Milch', addedAt: _at(1)),
          storedEntry('Quark', isDone: true, doneAt: _at(2)),
        ],
      );

      await tapAndSettle(tester, trayTile('Quark'));

      expect(homeNames(tester), ['Milch', 'Quark']);
    });
  });
}
