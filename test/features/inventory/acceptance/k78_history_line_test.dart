import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_activity_event_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_activity_event.dart';
import 'package:yamt/features/inventory/presentation/widgets/'
    'inventory_activity_timeline/inventory_activity_timeline.dart';
import 'package:yamt/l10n/app_localizations.dart';

import 'discard_free_harness.dart';

// Source: K78 in lib/features/inventory/CRITERIA.md, section "Aussortieren
// ohne Gründe" (issue #1041). The amount and its unit stand together with a
// no-break space (#1062).

const _anna = InventoryActivityActor(userId: 'anna', displayName: 'Anna');

class _RecordedEvents implements InventoryActivityEventRepository {
  final events = <InventoryActivityEvent>[];

  @override
  Future<bool> appendAll(List<InventoryActivityEvent> added) async {
    events.addAll(added);
    return true;
  }

  @override
  Stream<List<InventoryActivityEvent>> watchRecent({int limit = 100}) =>
      Stream.value(events);
}

/// Replaces the app with the Vorrat history that shows [events].
Future<void> _showHistory(
  WidgetTester tester,
  List<InventoryActivityEvent> events,
) async {
  final repository = _RecordedEvents()..events.addAll(events);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        inventoryActivityEventRepositoryProvider.overrideWithValue(repository),
      ],
      child: const MaterialApp(
        locale: Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: InventoryActivityTimeline(
            includeHomeShellChrome: false,
            topChromeActions: <Widget>[],
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('K78: sorting out 100 g through the trash records '
      '"aussortiert" and the history reads it without a reason', (
    tester,
  ) async {
    final recorded = _RecordedEvents();
    await pumpDiscardFree(
      tester,
      items: [skyr(500)],
      activity: recorded,
      actor: _anna,
    );
    await tapTrash(tester);
    await typeAmount(tester, '100');
    await tapAmountConfirm(tester);

    expect(recorded.events, hasLength(1));
    expect(
      recorded.events.single.type,
      InventoryActivityEventType.itemDiscarded,
    );
    expect(recorded.events.single.amount, 100);

    await _showHistory(tester, recorded.events);

    expect(
      find.text('Anna hat 100${noBreakSpace}g Skyr aussortiert.'),
      findsOneWidget,
    );
    expect(find.textContaining('Abgelaufen'), findsNothing);
  });

  testWidgets('K78: sorting out everything records a deleted item and the '
      'history says "gelöscht"', (tester) async {
    final recorded = _RecordedEvents();
    await pumpDiscardFree(
      tester,
      items: [skyr(500)],
      activity: recorded,
      actor: _anna,
    );
    await tapTrash(tester);
    await tapAmountFill(tester);
    await tapAmountConfirm(tester);
    await tapQuestionDeed(tester);

    expect(recorded.events, hasLength(1));
    expect(recorded.events.single.type, InventoryActivityEventType.itemDeleted);

    await _showHistory(tester, recorded.events);

    expect(find.textContaining('Anna hat'), findsOneWidget);
    expect(find.textContaining('Skyr gelöscht.'), findsOneWidget);
  });

  testWidgets('K78: an entry stored before the change, with a reason key, '
      'still parses and shows its line', (tester) async {
    final stored = InventoryActivityEvent.fromJson(<String, dynamic>{
      'id': 'old',
      'type': 'itemDiscarded',
      'actor_user_id': 'anna',
      'actor_display_name': 'Anna',
      'happened_at': DateTime(2026, 12, 1, 12).toIso8601String(),
      'item_id': 'skyr',
      'item_name': 'Skyr',
      'amount': 100,
      'amount_scale': 1,
      'item_amount_unit': 'gram',
      'before_quantity': 1,
      'after_quantity': 1,
      'before_current_amount': 500,
      'after_current_amount': 400,
      'reason': 'expired',
    });

    await _showHistory(tester, [stored]);

    expect(
      find.text('Anna hat 100${noBreakSpace}g Skyr aussortiert.'),
      findsOneWidget,
    );
    expect(find.textContaining('Abgelaufen'), findsNothing);
    expect(find.textContaining('abgelaufen'), findsNothing);
  });
}
