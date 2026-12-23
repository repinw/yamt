// Source: K118 and K121 of lib/features/shoppinglist/CRITERIA.md (issue
// #1068), the cases added 2026-12-22 by the session after the review: the
// text while loading, the day rule of a plan need, and deleting every ticked
// entry of a name.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'acceptance_harness.dart';
import 'data_harness.dart';
import 'tray_harness.dart';

({DateTime day, MealType mealType}) _mealIn(int days) =>
    (day: DateTime(2026, 11, 16 + days), mealType: MealType.dinner);

void main() {
  setUpAll(loadAppFonts);

  group('K118: while the Vorrat items or the plan needs load', () {
    testWidgets('K118: "Geht aus" shows no tiles and not "Im Vorrat geht '
        'gerade nichts aus."', (tester) async {
      await pumpTrayPage(tester, suggestions: const AsyncLoading());

      await pickTrayWord(tester, TrayWord.stock);

      expect(trayNames(tester), isEmpty);
      expect(find.text('Im Vorrat geht gerade nichts aus.'), findsNothing);
    });

    testWidgets('K118: once both have loaded, with nothing needed, the text '
        'shows', (tester) async {
      await pumpTrayPage(tester);

      await pickTrayWord(tester, TrayWord.stock);

      expect(find.text('Im Vorrat geht gerade nichts aus.'), findsOneWidget);
    });
  });

  group('K118: the day under a plan need', () {
    const rows = [
      (3, 'Für Do'),
      (6, 'Für So'),
      (7, 'Für 23. Nov.'),
      (8, 'Für 24. Nov.'),
      (14, 'Für 30. Nov.'),
    ];
    for (final (days, line) in rows) {
      testWidgets('K118: a meal in $days days reads "$line"', (tester) async {
        await pumpTrayPage(
          tester,
          suggestions: AsyncData([planNeed('Eier', _mealIn(days))]),
        );

        await pickTrayWord(tester, TrayWord.stock);

        expect(trayLines(tester, 'Eier'), [line]);
      });
    }
  });

  group('K121: "Löschen" removes every ticked entry of the name', () {
    final base = acceptanceNow.subtract(const Duration(hours: 5));

    Map<String, dynamic> ticked(String id, {String? brand}) => storedEntry(
      'Zwiebel',
      id: id,
      brand: brand,
      isDone: true,
      doneAt: base,
      addedAt: base.subtract(const Duration(hours: 1)),
    );

    testWidgets('K121: two ticked entries, one with a brand: both are gone, '
        'also after a restart; a favorite and a private entry stay', (
      tester,
    ) async {
      final app = await pumpShoppingPage(
        tester,
        items: [
          for (final json in [
            ticked('z1'),
            ticked('z2', brand: 'Bio'),
            storedEntry(
              'Zwiebel',
              id: 'z3',
              brand: 'Demeter',
              isFavorite: true,
              isArchived: true,
            ),
          ])
            ShoppingListItem.fromJson(json),
          ShoppingListItem.fromJson(
            storedEntry('Zwiebel', id: 'p1', isDone: true, doneAt: base),
            isPrivate: true,
          ),
          ShoppingListItem.fromJson(
            storedEntry('Zwiebel', id: 'p2', addedAt: base),
            isPrivate: true,
          ),
        ],
        members: 2,
        phone: const Size(390, 844),
        appTheme: true,
      );
      await tapAndSettle(tester, scopeSegment('household'));
      await longPressAndSettle(tester, trayTile('Zwiebel').first);
      await tapAndSettle(tester, keyed('shopping_list_tray_sheet_delete'));

      await tapDeed(tester);

      expect(trayTile('Zwiebel'), findsNothing);
      final stored = await app.stored();
      expect(
        stored.where((i) => !i.isPrivate && i.isDone && i.name == 'Zwiebel'),
        isEmpty,
      );
      expect(stored.where((i) => i.id == 'z3'), hasLength(1));
      expect(stored.where((i) => i.id == 'p1'), hasLength(1));
      expect(stored.where((i) => i.id == 'p2'), hasLength(1));
      await app.leaveAndReopen(tester);
      await tapAndSettle(tester, scopeSegment('household'));
      expect(trayTile('Zwiebel'), findsNothing);
    });

    // An open "Zwiebel" on the list that the tile stands for would hide the
    // tile, so the open entry sits on the other list (none in "Beide").
    for (final (scope, gone, stays, openOn) in [
      ('both', ['z1', 'p1'], <String>[], <String>[]),
      ('household', ['z1'], ['p1', 'o2'], ['o2']),
      ('private', ['p1'], ['z1', 'o1'], ['o1']),
    ]) {
      testWidgets('K121: household of two, "Zwiebel" ticked on each list, '
          'view "$scope": only $gone go; open entries stay', (tester) async {
        final app = await pumpShoppingPage(
          tester,
          items: [
            ShoppingListItem.fromJson(ticked('z1')),
            if (openOn.contains('o1'))
              ShoppingListItem.fromJson(
                storedEntry('Zwiebel', id: 'o1', addedAt: base),
              ),
            ShoppingListItem.fromJson(
              storedEntry('Zwiebel', id: 'p1', isDone: true, doneAt: base),
              isPrivate: true,
            ),
            if (openOn.contains('o2'))
              ShoppingListItem.fromJson(
                storedEntry('Zwiebel', id: 'o2', addedAt: base),
                isPrivate: true,
              ),
          ],
          members: 2,
          phone: const Size(390, 844),
          appTheme: true,
        );
        await tapAndSettle(tester, scopeSegment(scope));
        await longPressAndSettle(tester, trayTile('Zwiebel').first);
        await tapAndSettle(tester, keyed('shopping_list_tray_sheet_delete'));

        await tapDeed(tester);

        final ids = [for (final item in await app.stored()) item.id];
        for (final id in gone) {
          expect(ids, isNot(contains(id)), reason: '$id is deleted');
        }
        for (final id in stays) {
          expect(ids, contains(id), reason: '$id stays');
        }
      });
    }
  });
}
