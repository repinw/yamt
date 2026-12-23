// K13 (S75): the keyboard that was open is open again after "Mit KI
// schätzen" and "Selbst eintragen" joined the collection, like after the
// plus. A keyboard that was closed stays closed.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/product_search_hub/data/'
    'food_estimate_repository.dart';

import 'acceptance_harness.dart';
import 'collect_scenario.dart';
import 'r3_rows_helpers.dart';
import 'search_hub_scenario.dart';

bool _fieldFocused(WidgetTester tester) {
  final editable = find.descendant(
    of: find.byKey(searchFieldKey),
    matching: find.byType(EditableText),
  );
  expect(editable, findsOneWidget, reason: 'the search field');
  return tester.widget<EditableText>(editable).focusNode.hasFocus;
}

void main() {
  for (final open in [true, false]) {
    for (final own in [false, true]) {
      searchTest('K13 (S75): keyboard ${open ? 'open' : 'closed'} before, '
          '${own ? '"Selbst eintragen"' : '"Mit KI schätzen"'} joined: the '
          'search field ${open ? 'has' : 'has not'} the focus', (tester) async {
        await openCollecting(
          tester,
          essen,
          hits: appleAndRice(),
          moreOverrides: [
            foodEstimateRepositoryProvider.overrideWithValue(
              const FixedEstimates(),
            ),
          ],
        );
        await typeSearch(tester, 'Apfel');
        await collect(tester, 'Vergro');
        if (open) {
          await tester.showKeyboard(find.byKey(searchFieldKey));
          await tester.pump();
        } else {
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pump();
        }
        expect(_fieldFocused(tester), open, reason: 'before the action');

        if (own) {
          await enterOwnFood(tester, 'Hafergrütze');
        } else {
          await askTheAi(tester);
        }
        await confirmByAdding(tester);

        expect(barOf(2), findsWidgets, reason: 'the new food joined');
        expect(
          _fieldFocused(tester),
          open,
          reason: open
              ? 'the keyboard is open again'
              : 'the keyboard stays closed',
        );
      });
    }
  }
}
