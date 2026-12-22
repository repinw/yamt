// K32 for generic foods: when the save of one of several foods fails once, a
// message shows, the search stays open, and the retry saves each food once.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_snack_bar_view.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

void main() {
  searchTest('K32: Essen: the second of Apfel, Reis, gekocht and Brot fails '
      'to save: a message, the search stays, each food once after the '
      'retry', (tester) async {
    final app = await openCollecting(
      tester,
      essen,
      failDiaryAt: 2,
      off: await serverWith(
        eaten: [serverApfel, serverReisGekocht, serverReisRoh, serverBrot],
        perWord: true,
      ),
    );
    for (final (word, row) in [
      ('Apfel', 'Apfel'),
      ('Reis', 'Reis, gekocht'),
      ('Brot', 'Brot'),
    ]) {
      await typeSearch(tester, word);
      await collect(tester, row);
    }
    expect(barOf(3), findsWidgets);

    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);

    expect(find.byType(AppSnackBarView), findsOneWidget);
    expect(find.textContaining('StateError'), findsNothing);
    expect(find.byKey(searchFieldKey), findsOneWidget, reason: 'stays open');
    final saved = app.diary.entries.length;
    expect(saved, lessThan(3));
    expect(barOf(3 - saved), findsWidgets, reason: 'the rest stays collected');

    await tester.tap(find.text('Ins Tagebuch'));
    await settle(tester);

    expect(app.diary.entries.map((e) => e.name).toList()..sort(), [
      'Apfel',
      'Brot',
      'Reis, gekocht',
    ], reason: 'each food once');
    expect(find.byKey(openPageButtonKey), findsOneWidget);
  });

  searchTest('K32: Vorrat: the second of Apfel, Birne and Mehl fails to '
      'save: a message, the search stays, each food once after the '
      'retry', (tester) async {
    final app = await openCollecting(
      tester,
      ways['Vorrat']!,
      failVorratAt: 2,
      off: await serverWith(
        raw: [serverApfel, serverBirne, serverMehl],
        perWord: true,
      ),
    );
    for (final word in ['Apfel', 'Birne']) {
      await typeSearch(tester, word);
      await collect(tester, word);
    }
    await typeSearch(tester, 'Mehl');
    await tester.tap(plusOf('Mehl'));
    await settle(tester);
    await tester.tap(find.text('1 kg'));
    await settle(tester);
    await tester.tap(find.text('Dazunehmen'));
    await settle(tester);
    expect(barOf(3), findsWidgets);

    await tester.tap(find.text('In den Vorrat'));
    await settle(tester);

    expect(find.byType(AppSnackBarView), findsOneWidget);
    expect(find.byKey(searchFieldKey), findsOneWidget, reason: 'stays open');
    final saved = app.vorrat.items.length;
    expect(saved, lessThan(3));
    expect(barOf(3 - saved), findsWidgets);

    await tester.tap(find.text('In den Vorrat'));
    await settle(tester);

    expect(app.vorrat.items.map((i) => i.name).toList()..sort(), [
      'Apfel',
      'Birne',
      'Mehl',
    ], reason: 'each food once');
    final flour = app.vorrat.items.firstWhere((i) => i.name == 'Mehl');
    expect(flour.amountUnit, InventoryAmountUnit.gram);
    expect(flour.currentAmount, 1000);
    expect(find.byKey(openPageButtonKey), findsOneWidget);
  });
}
