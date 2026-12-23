// Source: K139 of lib/features/shoppinglist/CRITERIA.md: what the window
// "Regelmäßig kaufen" shows when it opens, and "Wie oft?". Today is Wednesday,
// 23 December 2026.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'regular_purchase_harness.dart';

typedef _Open = ({
  String name,
  Map<String, dynamic> entry,
  String picked,
  int amount,
  String date,
  int? other,
});

final List<_Open> _openRows = [
  (
    name: 'Butter, quantity 1, no standing order',
    entry: storedEntry('Butter'),
    picked: 'Jede Woche',
    amount: 1,
    date: 'Mi, 30. Dez.',
    other: null,
  ),
  (
    name: 'Butter, quantity 3, no standing order',
    entry: storedEntry('Butter', quantity: 3),
    picked: 'Jede Woche',
    amount: 3,
    date: 'Mi, 30. Dez.',
    other: null,
  ),
  (
    name: 'Milch, 2 every 7 days, next 2 January',
    entry: storedEntry(
      'Milch',
      repeatEveryDays: 7,
      repeatQuantity: 2,
      nextDueDate: DateTime(2027, 1, 2),
    ),
    picked: 'Jede Woche',
    amount: 2,
    date: 'Sa, 2. Jan.',
    other: null,
  ),
  (
    name: 'Milch, 1 every 14 days, next 6 January',
    entry: storedEntry(
      'Milch',
      repeatEveryDays: 14,
      nextDueDate: DateTime(2027, 1, 6),
    ),
    picked: 'Alle 2 Wochen',
    amount: 1,
    date: 'Mi, 6. Jan.',
    other: null,
  ),
  (
    name: 'Milch, 1 every 28 days, next 20 January',
    entry: storedEntry(
      'Milch',
      repeatEveryDays: 28,
      nextDueDate: DateTime(2027, 1, 20),
    ),
    picked: 'Alle 4 Wochen',
    amount: 1,
    date: 'Mi, 20. Jan.',
    other: null,
  ),
  (
    name: 'Milch, 1 every 10 days, next 2 January',
    entry: storedEntry(
      'Milch',
      repeatEveryDays: 10,
      nextDueDate: DateTime(2027, 1, 2),
    ),
    picked: 'Andere',
    amount: 1,
    date: 'Sa, 2. Jan.',
    other: 10,
  ),
];

typedef _How = ({
  String name,
  Future<void> Function(WidgetTester) act,
  String picked,
  int days,
  String date,
  DateTime due,
});

final List<_How> _howRows = [
  (
    name: 'nothing',
    act: (t) async {},
    picked: 'Jede Woche',
    days: 7,
    date: 'Mi, 30. Dez.',
    due: DateTime(2026, 12, 30),
  ),
  (
    name: 'tap "Alle 2 Wochen"',
    act: (t) => tapPick(t, 'Alle 2 Wochen'),
    picked: 'Alle 2 Wochen',
    days: 14,
    date: 'Mi, 6. Jan.',
    due: DateTime(2027, 1, 6),
  ),
  (
    name: 'tap "Alle 4 Wochen"',
    act: (t) => tapPick(t, 'Alle 4 Wochen'),
    picked: 'Alle 4 Wochen',
    days: 28,
    date: 'Mi, 20. Jan.',
    due: DateTime(2027, 1, 20),
  ),
  (
    name: 'tap "Andere"',
    act: (t) => tapPick(t, 'Andere'),
    picked: 'Andere',
    days: 7,
    date: 'Mi, 30. Dez.',
    due: DateTime(2026, 12, 30),
  ),
  (
    name: '"Andere", "+" three times',
    act: (t) async {
      await tapPick(t, 'Andere');
      await tapDaysMore(t, 3);
    },
    picked: 'Andere',
    days: 10,
    date: 'Sa, 2. Jan.',
    due: DateTime(2027, 1, 2),
  ),
  (
    name: '"Andere", "−" six times',
    act: (t) async {
      await tapPick(t, 'Andere');
      await tapDaysLess(t, 6);
    },
    picked: 'Andere',
    days: 1,
    date: 'Do, 24. Dez.',
    due: DateTime(2026, 12, 24),
  ),
  (
    name: '"Andere", "−" seven times (minus stops at 1)',
    act: (t) async {
      await tapPick(t, 'Andere');
      await tapDaysLess(t, 7);
    },
    picked: 'Andere',
    days: 1,
    date: 'Do, 24. Dez.',
    due: DateTime(2026, 12, 24),
  ),
  (
    name: '"Andere", type "90"',
    act: (t) async {
      await tapPick(t, 'Andere');
      await typeDays(t, '90');
    },
    picked: 'Andere',
    days: 90,
    date: 'Di, 23. März',
    due: DateTime(2027, 3, 23),
  ),
  (
    name: '"Andere", type "400" (becomes 365)',
    act: (t) async {
      await tapPick(t, 'Andere');
      await typeDays(t, '400', shown: '365');
    },
    picked: 'Andere',
    days: 365,
    date: 'Do, 23. Dez.',
    due: DateTime(2027, 12, 23),
  ),
  (
    name: '"Andere", clear the number and leave (the number before stays)',
    act: (t) async {
      await tapPick(t, 'Andere');
      await typeDays(t, '');
    },
    picked: 'Andere',
    days: 7,
    date: 'Mi, 30. Dez.',
    due: DateTime(2026, 12, 30),
  ),
  (
    name: '"Andere", type "0" and leave (the number before stays)',
    act: (t) async {
      await tapPick(t, 'Andere');
      await typeDays(t, '0');
    },
    picked: 'Andere',
    days: 7,
    date: 'Mi, 30. Dez.',
    due: DateTime(2026, 12, 30),
  ),
  (
    name: '"Andere", "+" seven times: "Alle 2 Wochen" is not marked',
    act: (t) async {
      await tapPick(t, 'Andere');
      await tapDaysMore(t, 7);
    },
    picked: 'Andere',
    days: 14,
    date: 'Mi, 6. Jan.',
    due: DateTime(2027, 1, 6),
  ),
  (
    name: '"Andere", then "Jede Woche"',
    act: (t) async {
      await tapPick(t, 'Andere');
      await tapPick(t, 'Jede Woche');
    },
    picked: 'Jede Woche',
    days: 7,
    date: 'Mi, 30. Dez.',
    due: DateTime(2026, 12, 30),
  ),
];

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K139: the window for "Butter": picture area, title, sentence, '
      '×, "Wie oft?", four picks, "Wie viel?", the date row and "Speichern"', (
    tester,
  ) async {
    await openRegularWindow(tester, [storedEntry('Butter')]);

    expect(
      find.byType(BottomSheet),
      findsNWidgets(2),
      reason: 'a sheet over the details sheet, not a dialog',
    );
    expect(find.byType(Dialog), findsNothing);
    expect(inWindow(find.text('Regelmäßig kaufen')), findsOneWidget);
    expect(
      paragraphTexts(tester, regularWindow),
      contains('Butter kommt dann von selbst wieder auf die Liste.'),
    );
    expect(closeIconIn(regularWindow), findsOneWidget);
    expect(inWindow(find.text('Wie oft?')), findsOneWidget);
    for (final pick in regularPicks) {
      expect(inWindow(find.text(pick)), findsOneWidget, reason: pick);
    }
    expect(inWindow(find.text('Wie viel?')), findsOneWidget);
    expect(inWindow(find.text('Zum ersten Mal')), findsOneWidget);
    expect(inWindow(find.text('Speichern')), findsOneWidget);
    expect(await markedPicks(tester), ['Jede Woche']);
    expect(amountShown(tester), 1);
    expect(dateShown(tester), 'Mi, 30. Dez.');
  });

  testWidgets('K139: the window has none of the old texts and no '
      '"Nicht mehr regelmäßig kaufen" without a standing order', (
    tester,
  ) async {
    await openRegularWindow(tester, [storedEntry('Butter')]);

    expect(inWindow(find.textContaining('Fällige Artikel')), findsNothing);
    expect(inWindow(find.textContaining('Intervall in Tagen')), findsNothing);
    expect(inWindow(find.textContaining('Erstmals am')), findsNothing);
    expect(inWindow(find.text('Abbrechen')), findsNothing);
    expect(inWindow(find.text('Nicht mehr regelmäßig kaufen')), findsNothing);
  });

  for (final row in _openRows) {
    testWidgets('K139: opens for ${row.name}', (tester) async {
      final entryName = row.entry['name'] as String;
      await openRegularWindow(tester, [row.entry], name: entryName);

      expect(await markedPicks(tester), [
        row.picked,
      ], reason: 'the marked pick');
      expect(amountShown(tester), row.amount, reason: 'Wie viel?');
      expect(dateShown(tester), row.date, reason: 'Zum ersten Mal');
      if (row.other != null) {
        expect(daysShown(tester), row.other, reason: 'Alle − n + Tage');
      }
      final stops = inWindow(find.text('Nicht mehr regelmäßig kaufen'));
      if ((row.entry['repeat_every_days'] as int) > 0) {
        expect(stops, findsOneWidget);
        expect(
          tester.getTopLeft(stops).dy,
          greaterThan(tester.getTopLeft(inWindow(find.text('Speichern'))).dy),
          reason: 'below "Speichern"',
        );
      } else {
        expect(stops, findsNothing);
      }
    });
  }

  for (final row in _howRows) {
    testWidgets('K139: how often, ${row.name}', (tester) async {
      final app = await openRegularWindow(tester, [storedEntry('Butter')]);

      await row.act(tester);

      expect(await markedPicks(tester), [
        row.picked,
      ], reason: 'the marked pick');
      expect(dateShown(tester), row.date, reason: 'Zum ersten Mal');
      if (row.picked == 'Andere') {
        expect(daysShown(tester), row.days, reason: 'the row Alle − n + Tage');
        final tokens = windowTokens(tester);
        expect(tokens, contains(row.days == 1 ? 'Tag' : 'Tage'));
        expect(tokens, isNot(contains(row.days == 1 ? 'Tage' : 'Tag')));
      } else {
        expect(daysNumberGone(tester), isTrue, reason: 'no row "Alle … Tage"');
      }
      final item = await saveAndRead(tester, app);
      expect(item.repeatEveryDays, row.days, reason: 'days stored');
      expect(sameDay(item.nextDueDate, row.due), isTrue, reason: 'date stored');
    });
  }

  testWidgets('K139: at 365 days "+" does nothing more', (tester) async {
    final app = await openRegularWindow(tester, [storedEntry('Butter')]);
    await tapPick(tester, 'Andere');
    await typeDays(tester, '365');

    await tapDaysMore(tester);

    expect(daysShown(tester), 365);
    final item = await saveAndRead(tester, app);
    expect(item.repeatEveryDays, 365);
  });
}

bool daysNumberGone(WidgetTester tester) =>
    daysNumber.evaluate().isEmpty &&
    !windowTokens(tester).contains('Tage') &&
    !windowTokens(tester).contains('Tag');
