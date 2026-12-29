import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/barcode_icon.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

const _voiceButton = Key('product_search_hub_voice_search_button');
const _clearButton = Key('product_search_hub_search_clear_button');

void main() {
  final hints = <String, (ProductSearchHubRouteArgs, String)>{
    'Essen': (ways['Essen']!, 'Essen suchen'),
    'Vorrat': (ways['Vorrat']!, 'Vorrat auffüllen'),
    'Kombinieren': (ways['Kombinieren']!, 'Was kommt dazu?'),
    'Beleg': (beleg('HAFERFL ZART'), 'Was ist HAFERFL ZART?'),
    'Rezept': (rezept('250 g Haferflocken'), 'Lebensmittel suchen'),
  };
  for (final entry in hints.entries) {
    searchTest('K9: the field names the way in, no title ("${entry.key}")', (
      tester,
    ) async {
      await openSearch(tester, entry.value.$1);
      expect(find.text(entry.value.$2), findsOneWidget);
      expect(find.text('Lebensmittel essen'), findsNothing);
      expect(find.text('Zum Vorrat hinzufügen'), findsNothing);
    });
  }

  searchTest('K9: a back arrow stands left of the field, the scan button '
      'right of it', (tester) async {
    await openSearch(tester, ways['Essen']!);
    expect(find.bySemanticsLabel('Zurück'), findsWidgets);
    expect(find.bySemanticsLabel('Scannen'), findsWidgets);
    final back = find.bySemanticsLabel('Zurück').first;
    final scan = find.bySemanticsLabel('Scannen').first;
    final field = tester.getRect(find.byKey(searchFieldKey));
    // The arrow stands inside the field at its left, before the hint, in place
    // of the magnifier (F7).
    expect(
      find.descendant(
        of: find.byKey(searchFieldKey),
        matching: find.byIcon(Icons.search_rounded),
      ),
      findsNothing,
    );
    expect(tester.getCenter(back).dx, greaterThan(field.left));
    expect(
      tester.getCenter(back).dx,
      lessThan(tester.getTopLeft(find.text('Essen suchen')).dx),
    );
    expect(tester.getCenter(scan).dx, greaterThan(field.center.dx));
    expect(find.text('Essen suchen'), findsOneWidget);
  });

  searchTest('K9: an empty field shows a microphone, typing shows an x that '
      'empties it', (tester) async {
    await openSearch(tester, ways['Essen']!);
    expect(find.byKey(_voiceButton), findsOneWidget);
    expect(find.byKey(_clearButton), findsNothing);
    expect(find.text('Essen suchen'), findsOneWidget);

    await typeSearch(tester, 'Apfel');
    expect(find.byKey(_voiceButton), findsNothing);
    await tester.tap(find.byKey(_clearButton));
    await tester.pump();
    expect(find.text('Essen suchen'), findsOneWidget);
    expect(find.byKey(_voiceButton), findsOneWidget);
  });

  for (final way in ['Essen', 'Vorrat']) {
    searchTest('K10: the back arrow leaves the search ($way)', (tester) async {
      await openSearch(tester, ways[way]!, pushed: true);
      expect(find.byKey(searchFieldKey), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Zurück').first);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(find.byKey(searchFieldKey), findsNothing);
      expect(find.byKey(openPageButtonKey), findsOneWidget);
    });

    searchTest("K10: the phone's back leaves the search ($way)", (
      tester,
    ) async {
      await openSearch(tester, ways[way]!, pushed: true);
      expect(find.bySemanticsLabel('Zurück'), findsWidgets);

      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(find.byKey(searchFieldKey), findsNothing);
      expect(find.byKey(openPageButtonKey), findsOneWidget);
    });
  }

  searchTest('K11: at the start the scan button shows icon and "Scannen"', (
    tester,
  ) async {
    await openSearch(tester, ways['Essen']!);
    expect(find.text('Scannen'), findsOneWidget);
    expect(find.byType(BarcodeIcon), findsOneWidget);
    expect(find.bySemanticsLabel('Scannen'), findsWidgets);
  });

  searchTest('K11: while I type the scan button is the icon only, still '
      'labelled "Scannen"', (tester) async {
    await openSearch(tester, ways['Essen']!);
    await typeSearch(tester, 'Apfel');
    expect(find.text('Scannen'), findsNothing);
    expect(find.byType(BarcodeIcon), findsOneWidget);
    expect(find.bySemanticsLabel('Scannen'), findsWidgets);
  });
}
