// Source: K118 of lib/features/shoppinglist/CRITERIA.md (issue #1068): the word
// "Geht aus". The plan needs reach the page through the suggestions it gets,
// as the plan needs of the app do (one suggestion per food, with `plannedFor`
// for what a meal needs).
// Rows that rest on how the app merges and orders plan needs before the page
// gets them are marked in the test name with "(order)".
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'tray_harness.dart';

void main() {
  setUpAll(loadAppFonts);

  final pastBreakfast = (
    day: DateTime(2026, 11, 15),
    mealType: wednesdayBreakfast.mealType,
  );

  group('K118: "Geht aus": what the plan needs, then Vorrat items that run '
      'out', () {
    // A meal planned for Wednesday breakfast needs "Eier"; "Skyr" is used up,
    // "Butter" is nearly empty; none is on the list.
    final suggestions = AsyncData([
      nearlyEmpty('Butter'),
      usedUp('Skyr'),
      planNeed('Eier', wednesdayBreakfast),
    ]);

    testWidgets('K118: the tiles stand Eier with "Für Mi", Skyr with "Leer", '
        'Butter with "Fast leer"', (tester) async {
      await pumpTrayPage(tester, suggestions: suggestions);

      await pickTrayWord(tester, TrayWord.stock);

      expect(trayNames(tester), ['Eier', 'Skyr', 'Butter']);
      expect(trayLines(tester, 'Eier'), ['Für Mi']);
      expect(trayLines(tester, 'Skyr'), ['Leer']);
      expect(trayLines(tester, 'Butter'), ['Fast leer']);
    });

    testWidgets('K118: a tap on "Eier" puts it on the list as the newest '
        'entry, quantity 1, with the plan note', (tester) async {
      final app = await pumpTrayPage(
        tester,
        stored: [storedEntry('Milch', addedAt: hoursBefore(4))],
        suggestions: suggestions,
      );
      await pickTrayWord(tester, TrayWord.stock);

      await tapAndSettle(tester, trayTile('Eier'));

      expect(homeNames(tester), ['Milch', 'Eier']);
      final eggs = (await app.storedNamed('Eier'))!;
      expect(eggs.isOpen, isTrue);
      expect(eggs.quantity, 1);
      expect(eggs.plannedFor?.mealType, wednesdayBreakfast.mealType);
      expect(eggs.plannedFor?.day.day, wednesdayBreakfast.day.day);
      expect(trayTile('Eier'), findsNothing, reason: 'gone from "Geht aus"');
      expect(sheetIsOpen, isFalse, reason: 'no step to pick a quantity');
      await showShop(tester);
      expect(
        paragraphTexts(tester, shopRow('Eier')).join(' | '),
        contains('Für Mi · Frühstück'),
      );
    });

    testWidgets('K118: a tap on "Skyr" puts it on the list, quantity 1, and '
        'its tile is gone from "Geht aus" and "Zuletzt verwendet"', (
      tester,
    ) async {
      final app = await pumpTrayPage(tester, suggestions: suggestions);
      await pickTrayWord(tester, TrayWord.stock);

      await tapAndSettle(tester, trayTile('Skyr'));

      final skyr = (await app.storedNamed('Skyr'))!;
      expect(skyr.isOpen, isTrue);
      expect(skyr.quantity, 1);
      expect(homeNames(tester), ['Skyr']);
      expect(trayTile('Skyr'), findsNothing);
      await pickTrayWord(tester, TrayWord.recent);
      expect(trayTile('Skyr'), findsNothing);
    });

    testWidgets('K118: "Milch" needed for Wednesday and used up: one tile '
        '"Milch" with "Für Mi", no tile with "Leer"', (tester) async {
      await pumpTrayPage(
        tester,
        suggestions: AsyncData([
          planNeed('Milch', wednesdayBreakfast),
          usedUp('Milch'),
        ]),
      );

      await pickTrayWord(tester, TrayWord.stock);

      expect(trayTile('Milch'), findsOneWidget);
      expect(trayLines(tester, 'Milch'), ['Für Mi']);
    });

    testWidgets('K118: two plan needs, for Friday and for Wednesday: the '
        'Wednesday one first (order)', (tester) async {
      await pumpTrayPage(
        tester,
        suggestions: AsyncData([
          planNeed('Lachs', fridayDinner),
          planNeed('Eier', wednesdayBreakfast),
        ]),
      );

      await pickTrayWord(tester, TrayWord.stock);

      expect(trayNames(tester), ['Eier', 'Lachs']);
      expect(trayLines(tester, 'Lachs'), ['Für Fr']);
    });

    testWidgets('K118: a plan need whose name is on the list in any brand '
        'has no tile', (tester) async {
      await pumpTrayPage(
        tester,
        stored: [storedEntry('Eier', brand: 'Bio', addedAt: hoursBefore(2))],
        suggestions: AsyncData([planNeed('Eier', wednesdayBreakfast)]),
      );

      await pickTrayWord(tester, TrayWord.stock);

      expect(trayTile('Eier'), findsNothing);
    });

    testWidgets('K118: a plan need for a meal in the past has no tile '
        '(order)', (tester) async {
      await pumpTrayPage(
        tester,
        suggestions: AsyncData([planNeed('Eier', pastBreakfast)]),
      );

      await pickTrayWord(tester, TrayWord.stock);

      expect(trayTile('Eier'), findsNothing);
    });

    testWidgets('K118: a plan need for a meal earlier today (breakfast seen '
        'at noon) shows its tile', (tester) async {
      await pumpTrayPage(
        tester,
        suggestions: AsyncData([
          planNeed('Eier', (
            day: DateTime(2026, 11, 16),
            mealType: wednesdayBreakfast.mealType,
          )),
        ]),
      );

      await pickTrayWord(tester, TrayWord.stock);

      expect(trayTile('Eier'), findsOneWidget);
      expect(trayLines(tester, 'Eier'), ['Für Mo']);
    });

    testWidgets('K118: a plan need does not show under "Zuletzt verwendet"', (
      tester,
    ) async {
      await pumpTrayPage(tester, suggestions: suggestions);

      expect(trayTile('Eier'), findsNothing);
      expect(trayTile('Skyr'), findsOneWidget);
    });

    testWidgets('K118: the line names the day only, with the short weekday', (
      tester,
    ) async {
      final days = {
        for (final (index, short) in [
          'Mo',
          'Di',
          'Mi',
          'Do',
          'Fr',
          'Sa',
          'So',
        ].indexed)
          short: DateTime(2026, 11, 16 + index),
      };
      for (final MapEntry(key: short, value: day) in days.entries) {
        await pumpTrayPage(
          tester,
          suggestions: AsyncData([
            planNeed('Eier', (day: day, mealType: wednesdayBreakfast.mealType)),
          ]),
        );
        await pickTrayWord(tester, TrayWord.stock);

        expect(trayLines(tester, 'Eier'), ['Für $short'], reason: short);
      }
    });

    testWidgets('K118: when nothing is needed and nothing runs out the text '
        'says so', (tester) async {
      await pumpTrayPage(tester);

      await pickTrayWord(tester, TrayWord.stock);

      expect(find.text('Im Vorrat geht gerade nichts aus.'), findsOneWidget);
    });

    testWidgets('K118: no "Aufgebraucht", no heading "Für deinen Plan"', (
      tester,
    ) async {
      await pumpTrayPage(tester, suggestions: suggestions);

      await pickTrayWord(tester, TrayWord.stock);

      expect(find.textContaining('Aufgebraucht'), findsNothing);
      expect(textWords('Für deinen Plan'), findsNothing);
    });

    testWidgets('K118: the tile of a plan need shows the image of its Vorrat '
        'item (K89)', (tester) async {
      const url = 'https://images.example.test/eier.jpg';
      await pumpTrayPage(
        tester,
        suggestions: AsyncData([
          ShoppingSuggestion(
            name: 'Eier',
            plannedFor: wednesdayBreakfast,
            stock: (itemId: 'stock-eier', imageUrl: url),
          ),
        ]),
      );

      await pickTrayWord(tester, TrayWord.stock);

      expect(imageIn(trayTile('Eier'), url), findsWidgets);
    });
  });
}
