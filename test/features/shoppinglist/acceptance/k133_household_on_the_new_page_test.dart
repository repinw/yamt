import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'data_harness.dart';

// Source: K133 in lib/features/shoppinglist/CRITERIA.md (K47 to K51, K54;
// prototype 2026-12-22, render 19). I share a household and pick "Privat".

final List<Map<String, dynamic>> _household = [
  storedEntry('Milch', addedAt: past(1)),
  storedEntry('Eier', addedAt: past(3)),
  storedEntry('Altbrot', isDone: true, doneAt: past(5)),
];

final List<Map<String, dynamic>> _private = [
  storedEntry('Zahnpasta', addedAt: past(2)),
  storedEntry('Seife', isDone: true, doneAt: past(6)),
];

Future<ShoppingAcceptance> _openPrivate(WidgetTester tester) async {
  final app = await pumpShared(
    tester,
    household: _household,
    private: _private,
  );
  await tapAndSettle(tester, scopeSegment('private'));
  return app;
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K133: "Privat": "Zuhause" shows my private open entries, '
      'counted by "N offen"', (tester) async {
    await _openPrivate(tester);

    expect(homeNames(tester), ['Zahnpasta']);
    expect(titleCount(tester), '1 offen');
  });

  testWidgets('K133: "Privat": "Zuletzt verwendet" shows my private ticked '
      'entries', (tester) async {
    await _openPrivate(tester);

    expect(keyed('shopping_list_tray_tiles'), findsOneWidget);
    expect(trayNames(tester), ['Seife']);
  });

  testWidgets('K133: "Privat": "Im Laden" shows my private open entries, '
      'counted by "N offen"', (tester) async {
    await _openPrivate(tester);

    await showShop(tester);

    expect(shopNames(tester), ['Zahnpasta']);
    expect(titleCount(tester), '1 offen');
  });

  testWidgets('K133: "Privat": I type "Deo" and press OK: it is on my private '
      'list', (tester) async {
    await _openPrivate(tester);

    await addInTray(tester, 'Deo');

    expect(homeNames(tester), ['Zahnpasta', 'Deo']);
    expect(titleCount(tester), '2 offen');
    expect(find.text('Privat · 2'), findsOneWidget);
    expect(find.text('Haushalt · 2'), findsOneWidget);
  });

  testWidgets('K133: "Beide": household and private entries stand together '
      'in the order of adding, the private ones with a lock', (tester) async {
    await _openPrivate(tester);
    await addInTray(tester, 'Deo');

    await tapAndSettle(tester, scopeSegment('both'));

    expect(homeNames(tester), ['Milch', 'Zahnpasta', 'Eier', 'Deo']);
    final lock = find.byIcon(Icons.lock_outline_rounded);
    expect(
      find.descendant(of: homeTile('Zahnpasta'), matching: lock),
      findsOneWidget,
    );
    expect(
      find.descendant(of: homeTile('Deo'), matching: lock),
      findsOneWidget,
    );
    expect(
      find.descendant(of: homeTile('Milch'), matching: lock),
      findsNothing,
    );
    expect(find.descendant(of: homeTile('Eier'), matching: lock), findsNothing);
  });
}
