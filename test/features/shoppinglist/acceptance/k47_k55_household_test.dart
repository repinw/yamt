import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'data_harness.dart';

// Source: K47 to K51 and K54 in lib/features/shoppinglist/CRITERIA.md (K52 is
// phone only, K53 has its own file, K55 is retired). The household list
// holds 6 open entries and 2 ticked ones, my private list 3 open entries.

final List<Map<String, dynamic>> _household = [
  for (var i = 1; i <= 5; i++) storedEntry('Haus $i', addedAt: past(i)),
  storedEntry('Milch', addedAt: past(6)),
  storedEntry('Altbrot', isDone: true, doneAt: past(7)),
  storedEntry('Altkäse', isDone: true, doneAt: past(8)),
];

final List<Map<String, dynamic>> _private = [
  storedEntry('Privat 1', addedAt: past(9)),
  storedEntry('Privat 2', addedAt: past(10)),
  storedEntry('Deo', addedAt: past(11)),
];

Future<ShoppingAcceptance> _pumpShared(WidgetTester tester) =>
    pumpShared(tester, household: _household, private: _private);

const _addButtons = [
  'Zum Haushalt hinzufügen',
  'Privat hinzufügen',
  'Artikel hinzufügen',
];

void _expectNoAddButtons() {
  for (final text in _addButtons) {
    expect(find.text(text), findsNothing, reason: 'no button "$text"');
  }
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K47: the switch shows Haushalt, Privat and Beide with the '
      'open counts, on "Zuhause" and "Im Laden"', (tester) async {
    await _pumpShared(tester);

    expect(find.text('Haushalt · 6'), findsOneWidget);
    expect(find.text('Privat · 3'), findsOneWidget);
    expect(find.text('Beide · 9'), findsOneWidget);

    await showShop(tester);

    expect(find.text('Haushalt · 6'), findsOneWidget);
    expect(find.text('Privat · 3'), findsOneWidget);
    expect(find.text('Beide · 9'), findsOneWidget);
  });

  testWidgets('K47: the switch stands above the recipe chips', (tester) async {
    await pumpShared(
      tester,
      household: [
        ..._household,
        storedEntry('Zwiebeln', addedAt: past(12), recipes: ['Lasagne']),
      ],
      private: _private,
    );

    expect(keyed('shopping_list_scope_bar'), findsOneWidget);
    expect(recipeChipAll, findsOneWidget);
    expect(
      isAbove(tester, keyed('shopping_list_scope_bar'), recipeChipAll),
      true,
    );
  });

  testWidgets('K48: Haushalt shows household entries and its line, and no '
      'add button', (tester) async {
    await _pumpShared(tester);
    await tapAndSettle(tester, scopeSegment('household'));

    expect(homeNames(tester), [
      'Haus 1',
      'Haus 2',
      'Haus 3',
      'Haus 4',
      'Haus 5',
      'Milch',
    ]);
    expect(find.text('Geteilt mit allen in deinem Haushalt.'), findsOneWidget);
    _expectNoAddButtons();
  });

  testWidgets('K48: Privat shows private entries and its line, and no add '
      'button', (tester) async {
    await _pumpShared(tester);
    await tapAndSettle(tester, scopeSegment('private'));

    expect(homeNames(tester), ['Privat 1', 'Privat 2', 'Deo']);
    expect(find.text('Nur du siehst diese Liste.'), findsOneWidget);
    _expectNoAddButtons();
  });

  testWidgets('K48: Beide shows both lists in one order and its line, and no '
      'add button', (tester) async {
    await _pumpShared(tester);
    await tapAndSettle(tester, scopeSegment('both'));

    expect(homeNames(tester), [
      'Haus 1',
      'Haus 2',
      'Haus 3',
      'Haus 4',
      'Haus 5',
      'Milch',
      'Privat 1',
      'Privat 2',
      'Deo',
    ]);
    expect(
      find.text('Beide Listen zusammen, für einen Gang durch den Laden.'),
      findsOneWidget,
    );
    _expectNoAddButtons();
  });

  testWidgets('K48: the same view holds for "Im Laden" and for the tiles of '
      'the tray', (tester) async {
    await _pumpShared(tester);
    await tapAndSettle(tester, scopeSegment('private'));

    await showShop(tester);

    expect(shopNames(tester), ['Privat 1', 'Privat 2', 'Deo']);

    await showHome(tester);

    // The ticked entries of the household list are not in the tray of the
    // private view.
    expect(keyed('shopping_list_tray_tiles'), findsOneWidget);
    expect(trayNames(tester), isNot(contains('Altbrot')));
  });

  testWidgets('K48: in Haushalt the tray input adds to the household list', (
    tester,
  ) async {
    await _pumpShared(tester);
    await tapAndSettle(tester, scopeSegment('household'));

    await addInTray(tester, 'Quark');

    expect(find.text('Haushalt · 7'), findsOneWidget);
    expect(find.text('Privat · 3'), findsOneWidget);
  });

  testWidgets('K49: private entries carry a lock in Beide', (tester) async {
    await _pumpShared(tester);
    await tapAndSettle(tester, scopeSegment('both'));

    final lock = find.byIcon(Icons.lock_outline_rounded);
    expect(
      find.descendant(of: homeTile('Deo'), matching: lock),
      findsOneWidget,
    );
    expect(
      find.descendant(of: homeTile('Milch'), matching: lock),
      findsNothing,
    );
  });

  testWidgets('K50: a private entry lands only on the private list', (
    tester,
  ) async {
    await _pumpShared(tester);
    await tapAndSettle(tester, scopeSegment('private'));

    await addInTray(tester, 'Proteinriegel');

    expect(find.text('Privat · 4'), findsOneWidget);
    expect(find.text('Haushalt · 6'), findsOneWidget);
    await tapAndSettle(tester, scopeSegment('household'));
    expect(homeNames(tester), isNot(contains('Proteinriegel')));
    expect(homeNames(tester), contains('Milch'));
  });

  testWidgets('K51: alone in the household there is no switch and all show', (
    tester,
  ) async {
    await pumpShared(
      tester,
      household: _household,
      private: _private,
      members: 1,
    );

    expect(keyed('shopping_list_scope_bar'), findsNothing);
    expect(find.textContaining('Haushalt ·'), findsNothing);
    expect(find.textContaining('Privat ·'), findsNothing);
    expect(find.textContaining('Beide ·'), findsNothing);
    expect(homeNames(tester), contains('Milch'));
    expect(homeNames(tester), contains('Deo'));
  });

  testWidgets('K54: in Beide a new item goes to the household list', (
    tester,
  ) async {
    await _pumpShared(tester);
    await tapAndSettle(tester, scopeSegment('both'));

    await addInTray(tester, 'Joghurt');

    expect(find.text('Haushalt · 7'), findsOneWidget);
    expect(find.text('Privat · 3'), findsOneWidget);
    expect(homeTile('Joghurt'), findsOneWidget);
    expect(
      find.descendant(
        of: homeTile('Joghurt'),
        matching: find.byIcon(Icons.lock_outline_rounded),
      ),
      findsNothing,
    );
  });

  testWidgets('K54: in Beide a tile of the tray goes to the household list, '
      'my private entry put back stays private (proposal 2026-12-22)', (
    tester,
  ) async {
    await pumpShared(
      tester,
      household: [
        ..._household,
        storedEntry('Skyr', isDone: true, doneAt: past(13)),
      ],
      private: [
        ..._private,
        storedEntry('Zahnseide', isDone: true, doneAt: past(14)),
      ],
    );
    await tapAndSettle(tester, scopeSegment('both'));
    expect(trayNames(tester), containsAll(['Skyr', 'Zahnseide']));

    await tapAndSettle(tester, trayTile('Skyr'));
    await tapAndSettle(tester, trayTile('Zahnseide'));

    expect(find.text('Haushalt · 7'), findsOneWidget);
    expect(find.text('Privat · 4'), findsOneWidget);
    expect(
      find.descendant(
        of: homeTile('Zahnseide'),
        matching: find.byIcon(Icons.lock_outline_rounded),
      ),
      findsOneWidget,
    );
  });
}
