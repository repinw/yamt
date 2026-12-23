import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_catalog.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_catalog_data.dart';

void main() {
  test('no name stands in two groups', () {
    final keys = [
      for (final (:de, :en) in shoppingCatalogGroups)
        for (final name in {...de, ...en}) shoppingCatalogKey(name),
    ];

    expect(keys.toSet(), hasLength(keys.length));
  });
}
