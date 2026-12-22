import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/presentation/widgets/'
    'receipt_item_missing_values_line.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../inventory/support/generic_food_server_examples.dart';

Future<ProductCandidate> _reisRoh() async {
  final food = await genericFoodFromServer(serverReisRoh);
  return ProductCandidate(
    id: 'p-reis',
    name: 'Reis, roh',
    source: CandidateSource.plainFood,
    nutrition: food.nutrition,
    genericFood: SavedGenericFood(
      id: food.id,
      unit: food.unit,
      portions: food.portions,
    ),
    iconName: food.icon,
  );
}

Future<void> _pump(WidgetTester tester, ReceiptLineItem line) =>
    tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: ReceiptItemMissingValuesLine(item: line)),
      ),
    );

void main() {
  final hint = find.byKey(const Key('receipt_item_missing_values_l1'));

  testWidgets('Reis, roh on a line sold by the kg shows no hint for the '
      'package size', (tester) async {
    final line = ReceiptLineItem(
      id: 'l1',
      rawName: 'REIS LOSE',
      totalPrice: 1.5,
      quantity: 0.754,
      unit: 'kg',
      status: ReceiptItemStatus.confirmed,
      matchedProduct: await _reisRoh(),
    );

    await _pump(tester, line);

    expect(hint, findsNothing);
    expect(find.textContaining('Noch offen'), findsNothing);
  });

  testWidgets('control: the same food on a line without a weight shows the '
      'hint', (tester) async {
    final line = ReceiptLineItem(
      id: 'l1',
      rawName: 'REIS',
      totalPrice: 1.5,
      status: ReceiptItemStatus.confirmed,
      matchedProduct: await _reisRoh(),
    );

    await _pump(tester, line);

    expect(hint, findsOneWidget);
    expect(find.text('Noch offen: Packungsgröße'), findsOneWidget);
  });
}
