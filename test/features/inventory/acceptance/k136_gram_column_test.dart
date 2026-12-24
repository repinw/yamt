import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_label_table.dart';

import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';

// Source: K136 in lib/features/inventory/CRITERIA.md (#1062; finding 22):
// counting a cooked meal in grams, the table names only the grams. "Chili sin
// Carne": 3 portions of 380 g.

String _header(WidgetTester tester) {
  final table = tester.widget<EatLabelTable>(find.byType(EatLabelTable));
  return norm(table.eatenHeader ?? '');
}

void main() {
  final rows = <(String, String, String)>[
    ('Gramm', '500', '500 g'),
    ('Gramm', '9', '9 g'),
    ('Portion (380 g)', '1', '1 Portion · 380 g'),
    ('Portion (380 g)', '2', '2 Portionen · 760 g'),
  ];
  for (final (field, number, header) in rows) {
    testWidgets('K136: "$field", $number: the column header reads "$header"', (
      tester,
    ) async {
      await openMealPage(tester, chili());
      expect(find.text('Chili sin Carne'), findsWidgets);
      if (field == 'Gramm') {
        await openPortionList(tester);
        await pickPortion(tester, 'Gramm');
      }
      await dockEnterNumber(tester, number);
      expect(portionFieldText(tester), field);
      expect(_header(tester), header);
      expect(_header(tester), isNot(contains('1,316')));
    });
  }
}
