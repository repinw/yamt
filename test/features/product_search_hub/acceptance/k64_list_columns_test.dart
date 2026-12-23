// K64: in the list of the collected foods the values are totals of the
// amount, which can be wider than "88,8". F, KH and E still stand under each
// other. Measured with the app fonts on the user's 384 dp phone.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../support/fake_search_vorrat.dart';
import 'collect_scenario.dart';
import 'r3_rows_helpers.dart';
import 'round3_harness.dart';
import 'search_hub_scenario.dart';

/// The row of the list that names [name].
Finder _listRow(String name) => find.ancestor(
  of: find.text(name),
  matching: find.byWidgetPredicate((widget) {
    final key = widget.key;
    return key is ValueKey<String> && key.value.startsWith('collected_row_');
  }, description: 'a row of the list'),
);

/// Collects "Apfel" (90 g) and [second], then opens the list.
Future<void> _listWith(
  WidgetTester tester,
  String second, {
  required double serving,
  required double fat,
  required double carbs,
  required double protein,
}) async {
  await openRound3(
    tester,
    essenSnack,
    theme: AppTheme.light(),
    hits: [
      hit('Apfel', brand: 'Vergro', serving: 90, nutrition: fullLabel(58)),
      hit(
        second,
        brand: 'Koelln',
        serving: serving,
        nutrition: label(kcal: 372, fat: fat, carbs: carbs, protein: protein),
      ),
    ],
  );
  await typeAndCollect(tester, 'Apfel', 'Vergro');
  await typeAndCollect(tester, second, 'Koelln');
  await openList(tester, 2);
}

void _expectColumnsLineUp(WidgetTester tester, String second) {
  for (final letters in ['F', 'KH', 'E']) {
    expect(
      columnX(tester, _listRow(second), letters),
      closeTo(columnX(tester, _listRow('Apfel'), letters), 0.5),
      reason: '"$letters" stands under "$letters"',
    );
  }
}

void main() {
  setUpAll(loadAppFonts);

  searchTest('K64: with "KH 117,4" in one row, KH and E still stand under '
      'those of the other row', (tester) async {
    await _listWith(
      tester,
      'Haferflocken',
      serving: 200,
      fat: 7,
      carbs: 58.7,
      protein: 13.5,
    );
    expect(find.textContaining('KH 117,4'), findsOneWidget);

    _expectColumnsLineUp(tester, 'Haferflocken');
    final row = _listRow('Haferflocken');
    double topOf(String text) => tester
        .getTopLeft(
          find.descendant(of: row, matching: find.textContaining(text)),
        )
        .dy;
    expect(topOf('KH 117,4'), topOf('F 14'), reason: 'one line');
    expect(topOf('E 27'), topOf('F 14'), reason: 'one line');
  });

  searchTest('K64: totals too wide for one line wrap and show in full', (
    tester,
  ) async {
    await _listWith(
      tester,
      'Mehl',
      serving: 1500,
      fat: 82.3,
      carbs: 82.3,
      protein: 82.3,
    );
    for (final text in ['F 1234,5', 'KH 1234,5', 'E 1234,5']) {
      expect(find.textContaining(text), findsOneWidget, reason: text);
    }
    _expectColumnsLineUp(tester, 'Mehl');
    expect(tester.takeException(), isNull, reason: 'no overflow');
  });
}
