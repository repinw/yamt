// K60 (review 2026-12-25): pieces read "1 piece" and "<n> pieces" in English,
// never "1 Pieces" or "1 pieces"; German stays "Stück". This holds at the
// right end of a row (K50), in the bar (K24), in the lists (K26, K34) and in
// the note of the amount sheet (K35). The unit switch keeps "Pieces".
import 'package:flutter/widgets.dart' show Locale, Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/l10n/app_localizations.dart';

import 'a2_support.dart';
import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _de = lookupAppLocalizations(const Locale('de'));

Finder _openList(AppLocalizations l10n, int count) =>
    find.bySemanticsLabel(l10n.productSearchLabelOpenList(count));

Future<void> _add(
  WidgetTester tester,
  AppLocalizations l10n,
  String food,
) async {
  final plus = find.bySemanticsLabel(l10n.productSearchLabelAdd(food));
  expect(plus, findsOneWidget, reason: 'the plus of $food');
  await tester.tap(plus);
  await settle(tester);
}

/// The text [text] in [row], read with plain spaces.
Finder _textIn(Finder row, String text) => find.descendant(
  of: row,
  matching: find.byWidgetPredicate(
    (widget) => widget is Text && plainSpaces(widget.data ?? '') == text,
    description: 'a text that reads "$text"',
  ),
);

void main() {
  // (locale, typed, right end of the row, bar amount, list amount)
  final table = <(String, String, String, String, String)>[
    ('en', 'Eier', '1 piece', '1 piece', '1 piece, 55 g'),
    ('en', 'eier 110 g', '110 g', '2 pieces', '2 pieces, 110 g'),
    ('en', 'eier 165 g', '165 g', '3 pieces', '3 pieces, 165 g'),
    ('de', 'Eier', '1 Stück', '1 Stück', '1 Stück, 55 g'),
    ('de', 'eier 110 g', '110 g', '2 Stück', '2 Stück, 110 g'),
  ];
  for (final (code, typed, end, bar, list) in table) {
    searchTest('K60: $code, "$typed" in Essen: the row ends "$end", the bar '
        'says "$bar", the list "$list"', (tester) async {
      final l10n = code == 'en' ? _en : _de;
      await openCollecting(
        tester,
        essen,
        locale: Locale(code),
        vorrat: [
          vorratFood(
            'Frische Eier',
            left: 3,
            unit: InventoryAmountUnit.piece,
            serving: 55,
          ),
        ],
      );
      await typeSearch(tester, typed);

      expect(
        _textIn(rowWith('Frische Eier'), end),
        findsOneWidget,
        reason: 'the right end of line 2 reads "$end"',
      );
      expect(find.textContaining('Pieces'), findsNothing);
      expect(find.textContaining('1 pieces'), findsNothing);
      await _add(tester, l10n, 'Frische Eier');
      expect(
        find.text(barText('Frische Eier', bar)),
        findsOneWidget,
        reason: 'the bar',
      );
      expect(find.textContaining('Pieces'), findsNothing);
      expect(find.textContaining('1 pieces'), findsNothing);

      await tester.tap(_openList(l10n, 1).first);
      await settle(tester);
      expect(find.text(list), findsOneWidget, reason: 'the list row');
    });
  }

  group('Vorrat, English, a generic Apfel in pieces', () {
    Future<void> openApple(WidgetTester tester) async {
      await openCollecting(
        tester,
        ways['Vorrat']!,
        locale: const Locale('en'),
        off: await serverWith(
          eaten: [serverApfel],
          raw: [serverApfel],
          perWord: true,
        ),
      );
      await typeSearch(tester, 'Apfel');
      await _add(tester, _en, 'Apfel');
    }

    Future<void> openSheet(WidgetTester tester) async {
      await tester.tap(_openList(_en, 1).first);
      await settle(tester);
      await tester.tap(
        find.bySemanticsLabel(_en.productSearchLabelChangeCount('Apfel')),
      );
      await settle(tester);
    }

    searchTest('K60: the bar says "1 piece, 125 g" in line 2', (tester) async {
      await openApple(tester);

      expect(textWithAnySpace('1 piece, 125 g'), findsOneWidget);
      expect(find.textContaining('1 Pieces'), findsNothing);
    });

    searchTest('K60: the unit switch keeps "Pieces" and the note says "about '
        '1 piece" and "about 6 pieces"', (tester) async {
      await openApple(tester);
      await openSheet(tester);

      expect(find.text('Pieces'), findsOneWidget, reason: 'the unit switch');
      await tester.tap(find.text(_en.productSearchUnitGrams));
      await settle(tester);
      await typeInSheet(tester, '60');
      expect(find.text('about 1 piece'), findsOneWidget);
      await typeInSheet(tester, '750');
      expect(find.text('about 6 pieces'), findsOneWidget);
    });

    searchTest('K60: the list of the Vorrat says "6 pieces"', (tester) async {
      await openApple(tester);
      await openSheet(tester);
      await typeInSheet(tester, '6');
      await tester.tap(find.text(_en.productSearchApplyAction));
      await settle(tester);

      expect(find.text('6 pieces'), findsOneWidget);
      expect(find.textContaining('6 Pieces'), findsNothing);
      expect(find.textContaining('6 pieces,'), findsNothing);
    });
  });

  searchTest('K60: German keeps "Stück" in the note of the sheet', (
    tester,
  ) async {
    await openCollecting(
      tester,
      ways['Vorrat']!,
      off: await serverWith(
        eaten: [serverApfel],
        raw: [serverApfel],
        perWord: true,
      ),
    );
    await typeSearch(tester, 'Apfel');
    await _add(tester, _de, 'Apfel');
    await tester.tap(_openList(_de, 1).first);
    await settle(tester);
    await tester.tap(
      find.bySemanticsLabel(_de.productSearchLabelChangeCount('Apfel')),
    );
    await settle(tester);
    await tester.tap(find.text(_de.productSearchUnitGrams));
    await settle(tester);
    await typeInSheet(tester, '750');

    expect(find.text('etwa 6 Stück'), findsOneWidget);
  });
}
