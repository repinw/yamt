// K13 (S68): the Vorrat cannot be loaded. On the empty start the page shows
// only "Zuletzt ausgewählte Produkte konnten nicht geladen werden." with
// "Erneut versuchen"; the quiet line "Den Vorrat konnten wir nicht laden."
// shows only for a typed word.
import 'dart:async';

import 'package:flutter/widgets.dart' show Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'collect_scenario.dart';
import 'search_hub_scenario.dart';

const _quiet = 'Den Vorrat konnten wir nicht laden.';
const _recent = 'Zuletzt ausgewählte Produkte konnten nicht geladen werden.';

/// A Vorrat that cannot be read.
class _UnreadableVorrat extends FlakyVorrat {
  new() : super(const <InventoryItem>[]);

  @override
  Future<List<InventoryItem>> readAll() async {
    await Future<void>.delayed(Duration.zero);
    throw StateError('vorrat read failed');
  }

  @override
  Future<List<InventoryItem>> readRecentManualItems({
    required int limit,
  }) async {
    await Future<void>.delayed(Duration.zero);
    throw StateError('vorrat read failed');
  }

  @override
  Stream<List<InventoryItem>> watchAll() async* {
    await Future<void>.delayed(Duration.zero);
    throw StateError('vorrat watch failed');
  }
}

void main() {
  for (final way in ['Essen', 'Vorrat']) {
    searchTest('K13 (S68): $way, empty start, the Vorrat fails: only the '
        'message and "Erneut versuchen", no quiet line', (tester) async {
      await openCollecting(
        tester,
        ways[way]!,
        vorratOverride: _UnreadableVorrat(),
      );

      expect(find.text(_recent), findsOneWidget);
      expect(find.text('Erneut versuchen'), findsOneWidget);
      expect(find.text(_quiet), findsNothing);
    });

    searchTest('K13 (S68): $way, a typed word, the Vorrat fails: the quiet '
        'line stays', (tester) async {
      await openCollecting(
        tester,
        ways[way]!,
        vorratOverride: _UnreadableVorrat(),
        hits: [hit('Apfel', brand: 'Vergro', nutrition: fullLabel(58))],
      );
      await typeSearch(tester, 'Apfel');

      expect(find.text(_quiet), findsOneWidget);
      expect(find.text(_recent), findsNothing);
      expect(rowOf('Vergro'), findsOneWidget);
    });
  }

  searchTest('K13 (S68): the retry button of the start does something', (
    tester,
  ) async {
    await openCollecting(tester, essen, vorratOverride: _UnreadableVorrat());
    await tester.tap(
      find.byKey(
        const Key('product_search_hub_recently_selected_retry_button'),
      ),
    );
    await settle(tester);

    expect(find.text(_recent), findsOneWidget, reason: 'it still fails');
    expect(find.text(_quiet), findsNothing);
  });
}
