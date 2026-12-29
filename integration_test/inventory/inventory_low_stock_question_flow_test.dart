import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_food_picture.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_low_stock_dialog.dart';

import '../../test/features/inventory/acceptance/acceptance_harness.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('eating a food up asks with its picture, and the button puts it '
      'on the shopping list', (tester) async {
    final app = await pumpVorrat(
      tester,
      items: [pack('skyr', 200, name: 'Skyr')],
      openItemId: 'skyr',
    );

    await eatGrams(tester, 200);

    final add = find.byKey(inventoryLowStockAddKey);
    expect(add, findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(AppFoodPicture),
      ),
      findsOneWidget,
    );

    await tester.tap(add);
    await settle(tester);

    expect(add, findsNothing);
    final open = await app.openShoppingEntries();
    expect(open.map((item) => item.name), ['Skyr']);
    expect(tester.takeException(), isNull);
  });
}
