// K24 (S62): the bar names the food taken last, also when it stood in the
// collection before; its place in the list stays. K31 (S63): while saving,
// back does nothing and no question comes.
import 'dart:async';

import 'package:flutter/widgets.dart' show Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show AlertDialog, BottomSheet;
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

const _amountKey = Key('eat_page_amount_field');
const _confirmKey = Key('inventory_item_amount_dialog_confirm_button');

/// A diary whose save waits until [release] is completed.
class _SlowDiary extends FlakyDiary {
  new();

  /// Lets the save finish.
  final release = Completer<void>();

  @override
  Future<void> saveEntryForCurrentUser(CalorieEntry entry) async {
    await release.future;
    await super.saveEntryForCurrentUser(entry);
  }
}

/// A Vorrat whose write waits until [release] is completed.
class _SlowVorrat extends FlakyVorrat {
  new() : super(const []);

  /// Lets the write finish.
  final release = Completer<void>();

  @override
  Future<bool> replaceItems(List<InventoryItem> items) async {
    await release.future;
    return await super.replaceItems(items);
  }
}

void main() {
  searchTest('K24 (S62): Apfel taken again on its page: the bar names '
      '"Apfel, 150 g", Apfel keeps its place before Banane', (tester) async {
    await openCollecting(
      tester,
      essen,
      off: await serverWith(eaten: [serverApfel, serverBanane], perWord: true),
    );
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Apfel');
    await typeSearch(tester, 'Banane');
    await collect(tester, 'Banane');
    expect(
      find.text(barText('Banane', '120 g')),
      findsOneWidget,
      reason: 'bar',
    );

    await typeSearch(tester, 'Apfel');
    await tester.tap(
      find.descendant(of: rowOf('Apfel'), matching: find.text('Apfel')).first,
    );
    await settle(tester);
    await tester.enterText(find.byKey(_amountKey), '150');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(_confirmKey));
    await settle(tester);

    expect(barOf(2), findsWidgets);
    expect(
      find.text(barText('Apfel', '150 g')),
      findsOneWidget,
      reason: 'the bar',
    );
    expect(find.text(barText('Banane', '120 g')), findsNothing);

    await openList(tester, 2);
    expect(
      centerY(tester, find.text('Apfel')),
      lessThan(centerY(tester, find.text('Banane'))),
      reason: 'Apfel stays first',
    );
  });

  searchTest('K31 (S63): back while saving does nothing, asks nothing, and '
      'the save finishes', (tester) async {
    final diary = _SlowDiary();
    final app = await openCollecting(
      tester,
      essen,
      diaryOverride: diary,
      hits: appleAndRice(),
    );
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');

    await tester.tap(find.text('Ins Tagebuch'));
    await tester.pump(const Duration(milliseconds: 100));
    await phoneBack(tester);
    await tester.tap(find.bySemanticsLabel('Zurück').first);
    await settle(tester);

    expect(find.byKey(searchFieldKey), findsOneWidget, reason: 'stays open');
    expect(find.text('Gesammeltes verwerfen?'), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(BottomSheet), findsNothing);

    diary.release.complete();
    await settle(tester);
    expect(app.diary.entries.map((e) => e.name), ['Apfel']);
    expect(find.byKey(openPageButtonKey), findsOneWidget, reason: 'closed');
  });

  searchTest('K31 (S63): the same in the Vorrat: back while saving does '
      'nothing, asks nothing', (tester) async {
    final vorrat = _SlowVorrat();
    final app = await openCollecting(
      tester,
      ways['Vorrat']!,
      vorratOverride: vorrat,
      hits: [
        hit('Skyr', brand: 'Milbona', size: '500 g', nutrition: fullLabel(63)),
      ],
    );
    await typeSearch(tester, 'Skyr');
    await collect(tester, 'Milbona');

    await tester.tap(find.text('In den Vorrat'));
    await tester.pump(const Duration(milliseconds: 100));
    await phoneBack(tester);

    expect(find.byKey(searchFieldKey), findsOneWidget, reason: 'stays open');
    expect(find.text('Gesammeltes verwerfen?'), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);

    vorrat.release.complete();
    await settle(tester);
    expect(app.vorrat.items.map((i) => i.name), ['Skyr']);
    expect(find.byKey(openPageButtonKey), findsOneWidget, reason: 'closed');
  });
}
