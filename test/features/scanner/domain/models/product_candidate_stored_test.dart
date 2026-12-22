import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';

void main() {
  test('a draft stored before plain foods (no genericFood, no iconName) '
      'still opens as an ordinary product', () {
    final stored = jsonDecode(
      jsonEncode(
        const ReceiptLineItem(
          id: 'l1',
          rawName: 'REIS',
          totalPrice: 1,
          matchedProduct: ProductCandidate(id: 'p1', name: 'Reis'),
        ).toJson(),
      ),
    ) as Map<String, dynamic>;
    final product = stored['matchedProduct'] as Map<String, dynamic>
      ..remove('genericFood')
      ..remove('iconName');

    final line = ReceiptLineItem.fromJson(stored);

    expect(product.keys, isNot(contains('genericFood')));
    expect(line.matchedProduct?.name, 'Reis');
    expect(line.matchedProduct?.genericFood, isNull);
    expect(line.matchedProduct?.iconName, isNull);
    expect(line.matchedProduct?.staysPrivate, isFalse);
  });

  test('a plain food keeps its food and icon through the stored form', () {
    const food = SavedGenericFood(
      id: 'reis_roh',
      unit: InventoryAmountUnit.gram,
      portions: [
        GenericFoodPortion(
          id: 'portion',
          name: '1 Portion',
          amount: 55,
          counted: false,
        ),
      ],
    );
    const candidate = ProductCandidate(
      id: 'p1',
      name: 'Reis, roh',
      source: CandidateSource.plainFood,
      genericFood: food,
      iconName: 'reis',
    );

    final back = ProductCandidate.fromJson(
      jsonDecode(jsonEncode(candidate.toJson())) as Map<String, dynamic>,
    );

    expect(back.genericFood?.id, 'reis_roh');
    expect(back.genericFood?.portions.single.name, '1 Portion');
    expect(back.iconName, 'reis');
    expect(back.staysPrivate, isTrue);
  });
}
