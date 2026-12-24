import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../diary/acceptance/am_harness.dart' show haferflocken, openEntry;
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_pages.dart' show phone;

// Source: K140 in lib/features/inventory/CRITERIA.md (#1062, finding 14):
// in every portion list of a head page a row with an amount reads
// "<Name> (<Menge>)", the same text as the closed field after picking it.
// "Zuletzt" and "Alles" follow. Rows without an amount stay as they are.

/// A row that still has a name and its amount with only a space between.
final _oldStyle = RegExp(r'\S \d[\d.,/]* ?(g|ml|Stück|Portionen)$');

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K140: "Löffel 1/2" 15 g, "Portion" 150 g, "¼ Packung", '
      '"Zuletzt" 120 g, "Alles" 320 g: every row with its amount in '
      'brackets', (tester) async {
    phone(tester);
    final memory = EatMemory()
      ..seedOwn('Bio Magerquark Natur', label: 'Löffel 1/2', weight: 15);
    await openItemPage(
      tester,
      magerquark(),
      memory: memory,
      before: [ateBefore('Bio Magerquark Natur', amount: 120)],
    );
    final rows = await listOf(tester);
    for (final row in [
      'Löffel 1/2 (15 g)',
      'Portion (150 g)',
      '¼ Packung (125 g)',
      'Zuletzt (120 g)',
      'Alles (320 g)',
    ]) {
      expect(rows, contains(row), reason: 'the list has "$row"');
    }
    expect(
      rows.where(_oldStyle.hasMatch),
      isEmpty,
      reason: 'no name and amount with only a space: $rows',
    );
    for (final row in ['Gramm', '+ Neue Portion']) {
      expect(rows, contains(row), reason: '"$row" stays as it is');
    }
  });

  testWidgets('K140: the row and the closed field read the same after the '
      'pick: "Löffel 1/2 (15 g)"', (tester) async {
    phone(tester);
    final memory = EatMemory()
      ..seedOwn('Bio Magerquark Natur', label: 'Löffel 1/2', weight: 15);
    await openItemPage(tester, magerquark(), memory: memory);
    await openPortionList(tester);
    await pickPortion(tester, 'Löffel 1/2 (15 g)');
    expect(portionFieldText(tester), 'Löffel 1/2 (15 g)');
  });

  testWidgets('K140: "Alles 10 Stück": "Eier", 10 Stück left, reads "Alles '
      '(10 Stück)"; "Stück" without a weight has no brackets', (tester) async {
    phone(tester);
    await openItemPage(tester, eier());
    final rows = await listOf(tester);
    expect(rows, contains('Alles (10 Stück)'));
    expect(rows, contains('Stück'));
    expect(rows.where(_oldStyle.hasMatch), isEmpty, reason: '$rows');
  });

  testWidgets('K140: "Chili sin Carne" cooked meal, 4 portions left: '
      '"Portion (380 g)" and "Alles (1520 g)"; no old style rows', (
    tester,
  ) async {
    phone(tester);
    await openMealPage(tester, chili(portions: 4));
    final rows = await listOf(tester);
    expect(rows, contains('Portion (380 g)'));
    expect(rows, contains('Alles (1520 g)'));
    expect(rows.where(_oldStyle.hasMatch), isEmpty, reason: '$rows');
  });

  testWidgets('K140: the diary entry page writes its rows the same way: '
      'my portion "Schüssel" 100 g reads "Schüssel (100 g)"', (tester) async {
    phone(tester);
    final memory = EatMemory()
      ..seedOwn('Haferflocken', brand: 'Kölln', label: 'Schüssel', weight: 100);
    await openEntry(tester, haferflocken(), memory: memory);
    final rows = await listOf(tester);
    expect(rows, contains('Schüssel (100 g)'));
    expect(rows.where(_oldStyle.hasMatch), isEmpty, reason: '$rows');
  });
}
