// Source: K119 to K121 of lib/features/shoppinglist/CRITERIA.md (issue #1068):
// "Favoriten", taking a favorite off the list, and the sheet of a tray tile.
// Not tested (phone only): how pale the name of a favorite looks that is not
// on the list (K119).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'acceptance_harness.dart';
import 'tray_harness.dart';

void main() {
  setUpAll(loadAppFonts);

  group('K119: "Favoriten" keeps every favorite and toggles it', () {
    const url = 'https://images.example.test/kaese.jpg';

    List<Map<String, dynamic>> stored() => [
      storedEntry(
        'Käseaufschnitt',
        isFavorite: true,
        addedAt: hoursBefore(6),
        stockItemId: 'kaese',
        imageUrl: url,
      ),
      storedEntry('Leberwurst fein', isFavorite: true, addedAt: hoursBefore(5)),
      storedFavoriteOff('Eiweißbrot'),
    ];

    Future<ShoppingAcceptance> open(WidgetTester tester) async {
      final app = await pumpTrayPage(tester, stored: stored());
      await pickTrayWord(tester, TrayWord.favorites);
      return app;
    }

    testWidgets('K119: all three stand there, by name A to Z; the two on the '
        'list have a check, "Eiweißbrot" has none', (tester) async {
      await open(tester);

      expect(trayNames(tester), [
        'Eiweißbrot',
        'Käseaufschnitt',
        'Leberwurst fein',
      ]);
      expect(trayCheck('Käseaufschnitt'), findsOneWidget);
      expect(trayCheck('Leberwurst fein'), findsOneWidget);
      expect(trayCheck('Eiweißbrot'), findsNothing);
    });

    testWidgets('K119: every picture shows in full color, also of the '
        'favorite that is not on the list', (tester) async {
      await open(tester);

      for (final name in ['Eiweißbrot', 'Käseaufschnitt', 'Leberwurst fein']) {
        expect(trayPictureInFullColor(tester, name), isTrue, reason: name);
      }
    });

    testWidgets('K119: the check does not hide the picture', (tester) async {
      await open(tester);

      expect(trayCheck('Käseaufschnitt'), findsOneWidget);
      expect(imageIn(trayTile('Käseaufschnitt'), url), findsWidgets);
    });

    testWidgets('K119: a tap on "Eiweißbrot" puts it on the list as the '
        'newest, quantity 1; its tile stays, now with a check', (tester) async {
      final app = await open(tester);

      await tapAndSettle(tester, trayTile('Eiweißbrot'));

      final bread = (await app.storedNamed('Eiweißbrot'))!;
      expect(bread.isOpen, isTrue);
      expect(bread.quantity, 1);
      expect(homeNames(tester).last, 'Eiweißbrot');
      expect(trayNames(tester), [
        'Eiweißbrot',
        'Käseaufschnitt',
        'Leberwurst fein',
      ]);
      expect(trayCheck('Eiweißbrot'), findsOneWidget);
      expect(sheetIsOpen, isFalse);
    });

    testWidgets('K119: a favorite with a standing order comes with its '
        'amount', (tester) async {
      final app = await pumpTrayPage(
        tester,
        stored: [
          storedFavoriteOff(
            'Haferflocken',
            repeatEveryDays: 7,
            repeatQuantity: 3,
          ),
        ],
      );
      await pickTrayWord(tester, TrayWord.favorites);

      await tapAndSettle(tester, trayTile('Haferflocken'));

      expect((await app.storedNamed('Haferflocken'))!.quantity, 3);
    });

    testWidgets('K119: a tap on "Leberwurst fein" (quantity 1, no note) takes '
        'it off the list; its tile stays without the check; it is still a '
        'favorite', (tester) async {
      final app = await open(tester);

      await tapAndSettle(tester, trayTile('Leberwurst fein'));

      final sausage = (await app.storedNamed('Leberwurst fein'))!;
      expect(sausage.isOpen, isFalse);
      expect(sausage.isFavorite, isTrue);
      expect(homeTile('Leberwurst fein'), findsNothing);
      expect(trayTile('Leberwurst fein'), findsOneWidget);
      expect(trayCheck('Leberwurst fein'), findsNothing);
      expect(questionIsOpen(), isFalse);
    });

    testWidgets('K119: with no favorite the text says so', (tester) async {
      await pumpTrayPage(tester);

      await pickTrayWord(tester, TrayWord.favorites);

      expect(
        find.text(
          'Noch keine Favoriten. Tippe oben auf einen Artikel und speichere '
          'ihn als Favorit.',
        ),
        findsOneWidget,
      );
    });
  });

  group('K120: taking a favorite with an amount or a note off the list asks '
      'first', () {
    // The favorite "Hackfleisch" on the list, per row of the table.
    final rows = <(String, Map<String, dynamic>, bool)>[
      (
        'quantity 1, no note, no plan, no recipe',
        storedEntry('Hackfleisch', isFavorite: true, addedAt: hoursBefore(2)),
        false,
      ),
      (
        'quantity 2',
        storedEntry(
          'Hackfleisch',
          isFavorite: true,
          quantity: 2,
          addedAt: hoursBefore(2),
        ),
        true,
      ),
      (
        'quantity 1, note "500 g"',
        storedEntry(
          'Hackfleisch',
          isFavorite: true,
          note: '500 g',
          addedAt: hoursBefore(2),
        ),
        true,
      ),
      (
        'quantity 1, planned for Wednesday',
        storedEntry(
          'Hackfleisch',
          isFavorite: true,
          plannedFor: wednesdayBreakfast,
          addedAt: hoursBefore(2),
        ),
        true,
      ),
      (
        'quantity 1, for the recipe "Lasagne"',
        storedEntry(
          'Hackfleisch',
          isFavorite: true,
          recipes: ['Lasagne'],
          addedAt: hoursBefore(2),
        ),
        true,
      ),
    ];

    for (final (label, json, asks) in rows) {
      testWidgets(
        'K120: $label: ${asks ? 'the question of K96' : 'off at once'}',
        (tester) async {
          final app = await pumpTrayPage(tester, stored: [json]);
          await pickTrayWord(tester, TrayWord.favorites);

          await tapAndSettle(tester, trayTile('Hackfleisch'));

          expect(questionIsOpen(), asks);
          final hack = (await app.storedNamed('Hackfleisch'))!;
          expect(hack.isOpen, asks);
          if (asks) {
            expectQuestion(
              tester,
              title: 'Hackfleisch von der Liste nehmen?',
              deed: 'Von der Liste nehmen',
              sentence: 'Wir löschen den Eintrag von der Einkaufsliste.',
              safe: safeKeep,
            );
          }
        },
      );
    }

    final amount = storedEntry(
      'Hackfleisch',
      isFavorite: true,
      quantity: 2,
      note: '500 g',
      addedAt: hoursBefore(2),
    );

    testWidgets('K120: "Von der Liste nehmen" takes it off; its tile stays '
        'without the check; it is still a favorite', (tester) async {
      final app = await pumpTrayPage(tester, stored: [amount]);
      await pickTrayWord(tester, TrayWord.favorites);
      await tapAndSettle(tester, trayTile('Hackfleisch'));

      await tapDeed(tester);

      expect(questionIsOpen(), isFalse);
      final hack = (await app.storedNamed('Hackfleisch'))!;
      expect(hack.isOpen, isFalse);
      expect(hack.isFavorite, isTrue);
      expect(trayTile('Hackfleisch'), findsOneWidget);
      expect(trayCheck('Hackfleisch'), findsNothing);
    });

    for (final way in QuestionWayOut.values) {
      testWidgets('K120: ${way.name} keeps it on the list with everything and '
          'the check', (tester) async {
        final app = await pumpTrayPage(tester, stored: [amount]);
        await pickTrayWord(tester, TrayWord.favorites);
        await tapAndSettle(tester, trayTile('Hackfleisch'));
        expect(questionIsOpen(), isTrue);

        await leaveQuestionBy(tester, way);

        expect(questionIsOpen(), isFalse);
        final hack = (await app.storedNamed('Hackfleisch'))!;
        expect(hack.isOpen, isTrue);
        expect(hack.quantity, 2);
        expect(hack.note, '500 g');
        expect(trayCheck('Hackfleisch'), findsOneWidget);
      });
    }

    testWidgets('K120: the amount and the note are not lost before the deed '
        'button is tapped', (tester) async {
      final app = await pumpTrayPage(tester, stored: [amount]);
      await pickTrayWord(tester, TrayWord.favorites);

      await tapAndSettle(tester, trayTile('Hackfleisch'));

      final hack = (await app.storedNamed('Hackfleisch'))!;
      expect((hack.quantity, hack.note), (2, '500 g'));
    });
  });

  group('K121: a long press on a tile of the tray opens its sheet', () {
    Future<void> pressTile(WidgetTester tester, String name) =>
        longPressAndSettle(tester, trayTile(name));

    testWidgets('K121: the sheet of "Skyr" shows its name, quantity 1 with '
        '"−" and "+", "Als Favorit speichern" and "Auf die Liste"', (
      tester,
    ) async {
      await pumpTrayPage(tester, suggestions: AsyncData([usedUp('Skyr')]));
      await pickTrayWord(tester, TrayWord.stock);

      await pressTile(tester, 'Skyr');

      expect(sheetIsOpen, isTrue);
      expect(
        find.descendant(of: openSheet, matching: find.text('Skyr')),
        findsWidgets,
      );
      expect(
        paragraphTexts(tester, keyed('shopping_list_sheet_quantity')).join(' '),
        contains('1'),
      );
      expect(
        find.descendant(
          of: openSheet,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Icon &&
                (widget.icon == Icons.remove ||
                    widget.icon == Icons.remove_rounded),
          ),
        ),
        findsOneWidget,
        reason: 'a minus',
      );
      expect(plusIn(openSheet), findsWidgets, reason: 'a plus');
      expect(find.text('Als Favorit speichern'), findsOneWidget);
      expect(keyed('shopping_list_tray_sheet_add'), findsOneWidget);
      expect(
        find.descendant(
          of: keyed('shopping_list_tray_sheet_add'),
          matching: find.text('Auf die Liste'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('K121: the sheet of a favorite offers "Favorit entfernen"', (
      tester,
    ) async {
      await pumpTrayPage(tester, stored: [storedFavoriteOff('Eiweißbrot')]);
      await pickTrayWord(tester, TrayWord.favorites);

      await pressTile(tester, 'Eiweißbrot');

      expect(find.text('Favorit entfernen'), findsOneWidget);
    });

    testWidgets('K121: "Auf die Liste" puts the item on the list with the '
        'quantity of the sheet', (tester) async {
      final app = await pumpTrayPage(
        tester,
        suggestions: AsyncData([usedUp('Skyr')]),
      );
      await pickTrayWord(tester, TrayWord.stock);
      await pressTile(tester, 'Skyr');
      await tester.tap(plusIn(openSheet).first);
      await settle(tester);

      await tapAndSettle(tester, keyed('shopping_list_tray_sheet_add'));

      final skyr = (await app.storedNamed('Skyr'))!;
      expect(skyr.isOpen, isTrue);
      expect(skyr.quantity, 2);
    });

    testWidgets('K121: "Auf die Liste" for a ticked entry brings it back '
        'fresh, with the quantity of the sheet', (tester) async {
      final app = await pumpTrayPage(
        tester,
        stored: [
          storedTicked(
            'Zwiebel',
            at: hoursBefore(2),
            quantity: 3,
            note: '1 kg',
            plannedFor: fridayDinner,
          ),
        ],
      );
      await pressTile(tester, 'Zwiebel');
      await tester.tap(plusIn(openSheet).first);
      await settle(tester);

      await tapAndSettle(tester, keyed('shopping_list_tray_sheet_add'));

      final onion = (await app.storedNamed('Zwiebel'))!;
      expect(onion.isOpen, isTrue);
      expect(onion.quantity, 2, reason: 'the 1 of the sheet and one more');
      expect(onion.note, isNull);
      expect(onion.plannedFor, isNull);
    });

    group('K117: the entry is deleted by another member while its sheet is '
        'open', () {
      Future<ShoppingAcceptance> openAndLoseIt(
        WidgetTester tester, {
        bool isPrivate = false,
      }) async {
        final json = storedTicked(
          'Kidneybohnen',
          at: hoursBefore(2),
          brand: 'Kaufland',
          quantity: 2,
          note: '400 g',
          recipes: ['Chili con Carne'],
          plannedFor: fridayDinner,
        );
        final app = await pumpTrayPage(
          tester,
          members: 2,
          stored: isPrivate ? const [] : [json],
          privateStored: isPrivate ? [json] : const [],
        );
        if (isPrivate) {
          await tapAndSettle(tester, keyed('shopping_list_scope_private'));
        }
        await pressTile(tester, 'Kidneybohnen');
        expect(sheetIsOpen, isTrue);
        app.repository.emitWatchItems(const []);
        await settle(tester);
        expect(await app.stored(), isEmpty);
        return app;
      }

      Future<void> setThreeAndAdd(WidgetTester tester) async {
        expect(sheetIsOpen, isTrue, reason: 'the sheet stays open');
        await tester.tap(plusIn(openSheet).first);
        await tester.tap(plusIn(openSheet).first);
        await settle(tester);
        await tapAndSettle(tester, keyed('shopping_list_tray_sheet_add'));
      }

      testWidgets('K117: "Auf die Liste" puts the product on the list as a '
          'fresh open entry with quantity 3', (tester) async {
        final app = await openAndLoseIt(tester);

        await setThreeAndAdd(tester);

        final stored = await app.storedNamed('Kidneybohnen');
        expect(stored, isNotNull, reason: 'the product is on the list');
        final beans = stored!;
        expect(beans.isOpen, isTrue);
        expect(beans.quantity, 3);
        expect(beans.brand, 'Kaufland');
        expect(beans.note, anyOf(isNull, isEmpty));
        expect(beans.recipes, isEmpty);
        expect(beans.plannedFor, isNull);
        expect(beans.isPrivate, isFalse);
        expect(homeTile('Kidneybohnen'), findsOneWidget);
      });

      testWidgets('K117: from the private list it stays private', (
        tester,
      ) async {
        final app = await openAndLoseIt(tester, isPrivate: true);

        await setThreeAndAdd(tester);

        final stored = await app.storedNamed('Kidneybohnen');
        expect(stored, isNotNull, reason: 'the product is on the list');
        final beans = stored!;
        expect(beans.isOpen, isTrue);
        expect(beans.quantity, 3);
        expect(beans.isPrivate, isTrue);
      });
    });

    group('which tile has "Löschen"', () {
      testWidgets('K121: a ticked entry under "Zuletzt verwendet": yes', (
        tester,
      ) async {
        await pumpTrayPage(
          tester,
          stored: [storedTicked('Zwiebel', at: hoursBefore(2))],
        );

        await pressTile(tester, 'Zwiebel');

        expect(keyed('shopping_list_tray_sheet_delete'), findsOneWidget);
      });

      testWidgets('K121: a Vorrat item with "Leer" under "Zuletzt verwendet": '
          'no', (tester) async {
        await pumpTrayPage(tester, suggestions: AsyncData([usedUp('Skyr')]));

        await pressTile(tester, 'Skyr');

        expect(sheetIsOpen, isTrue);
        expect(keyed('shopping_list_tray_sheet_delete'), findsNothing);
      });

      testWidgets('K121: a Vorrat item with "Fast leer" under "Geht aus": no', (
        tester,
      ) async {
        await pumpTrayPage(
          tester,
          suggestions: AsyncData([nearlyEmpty('Butter')]),
        );
        await pickTrayWord(tester, TrayWord.stock);

        await pressTile(tester, 'Butter');

        expect(sheetIsOpen, isTrue);
        expect(keyed('shopping_list_tray_sheet_delete'), findsNothing);
      });

      testWidgets('K121: a plan need under "Geht aus": no', (tester) async {
        await pumpTrayPage(
          tester,
          suggestions: AsyncData([planNeed('Eier', wednesdayBreakfast)]),
        );
        await pickTrayWord(tester, TrayWord.stock);

        await pressTile(tester, 'Eier');

        expect(sheetIsOpen, isTrue);
        expect(keyed('shopping_list_tray_sheet_delete'), findsNothing);
      });

      testWidgets('K121: a favorite under "Favoriten": no', (tester) async {
        await pumpTrayPage(tester, stored: [storedFavoriteOff('Eiweißbrot')]);
        await pickTrayWord(tester, TrayWord.favorites);

        await pressTile(tester, 'Eiweißbrot');

        expect(sheetIsOpen, isTrue);
        expect(keyed('shopping_list_tray_sheet_delete'), findsNothing);
      });
    });

    group('deleting a ticked entry', () {
      Future<ShoppingAcceptance> openDelete(
        WidgetTester tester, {
        bool favorite = false,
        int repeatEveryDays = 0,
      }) async {
        final app = await pumpTrayPage(
          tester,
          stored: [
            storedTicked(
              'Zwiebel',
              at: hoursBefore(2),
              isFavorite: favorite,
              repeatEveryDays: repeatEveryDays,
              repeatQuantity: 2,
              nextDueDate: repeatEveryDays > 0
                  ? acceptanceNow.add(const Duration(days: 3))
                  : null,
            ),
          ],
        );
        await pressTile(tester, 'Zwiebel');
        await tapAndSettle(tester, keyed('shopping_list_tray_sheet_delete'));
        return app;
      }

      testWidgets('K121: the question "Zwiebel löschen?" opens above the '
          'sheet', (tester) async {
        await openDelete(tester);

        expectQuestion(
          tester,
          title: 'Zwiebel löschen?',
          deed: 'Löschen',
          sentence: 'Wir löschen den Artikel aus „Zuletzt verwendet“.',
          safe: safeKeep,
        );
        expect(sheetIsOpen, isTrue);
        expect(find.text('Von der Liste nehmen'), findsNothing);
      });

      testWidgets('K121: "Löschen" closes both and the entry is gone for '
          'good, also after a restart', (tester) async {
        final app = await openDelete(tester);

        await tapDeed(tester);

        expect(questionIsOpen(), isFalse);
        expect(sheetIsOpen, isFalse);
        expect(trayTile('Zwiebel'), findsNothing);
        expect(await app.storedNamed('Zwiebel'), isNull);
        await app.leaveAndReopen(tester);
        expect(trayTile('Zwiebel'), findsNothing);
        expect(find.text('Rückgängig'), findsNothing);
      });

      for (final way in QuestionWayOut.values) {
        testWidgets('K121: ${way.name} closes only the question; the sheet '
            'and "Zwiebel" stay', (tester) async {
          final app = await openDelete(tester);

          await leaveQuestionBy(tester, way);

          expect(questionIsOpen(), isFalse);
          expect(sheetIsOpen, isTrue);
          expect(await app.storedNamed('Zwiebel'), isNotNull);
        });
      }

      testWidgets('K121: a favorite is gone from "Zuletzt verwendet", still '
          'under "Favoriten" without a check', (tester) async {
        final app = await openDelete(tester, favorite: true);

        await tapDeed(tester);

        expect(trayTile('Zwiebel'), findsNothing);
        expect((await app.storedNamed('Zwiebel'))!.isFavorite, isTrue);
        await pickTrayWord(tester, TrayWord.favorites);
        expect(trayTile('Zwiebel'), findsOneWidget);
        expect(trayCheck('Zwiebel'), findsNothing);
      });

      testWidgets('K121: with a standing order it is gone from "Zuletzt '
          'verwendet" and comes back on the list when it is due', (
        tester,
      ) async {
        final app = await openDelete(tester, repeatEveryDays: 7);

        await tapDeed(tester);
        expect(trayTile('Zwiebel'), findsNothing);
        app.clock.advance(const Duration(days: 4));
        await app.leaveAndReopen(tester);

        expect(homeNames(tester), ['Zwiebel']);
      });
    });
  });
}
