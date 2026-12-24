// Support of the tests of K33 (round 5, A4): a hit the way the search server
// sends it, read by the real parser and its package weight resolver, so that
// "1pcs" without a weight reaches the page exactly as on the phone. The
// server sends the field "weight" and, when it knows a weight,
// "product_quantity" with "product_quantity_unit".
import 'dart:convert';

import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_response_parser.dart';

/// Every value the page needs to open without the editor (per 100 g).
const Map<String, Object> serverFullValues = {
  'energy-kcal_100g': 120,
  'fat_100g': 5,
  'saturated-fat_100g': 2,
  'carbohydrates_100g': 14,
  'sugars_100g': 3,
  'fiber_100g': 1.5,
  'proteins_100g': 6,
  'salt_100g': 0.5,
};

/// The values of a hit that the server knows no values for.
const Map<String, Object> serverNoValues = {};

var _serverCount = 0;

/// One hit from [name] (of [brand]) as the server sends it. [weight] is the
/// server's text in "weight", [quantity] and [quantityUnit] its
/// "product_quantity" and "product_quantity_unit", both left out when null.
OffProductSearchResult serverHit({
  required String name,
  String? brand,
  String? weight,
  Object? quantity,
  String? quantityUnit,
  Map<String, Object> values = serverFullValues,
  String? code,
}) {
  final item = <String, Object?>{
    'code': code ?? '40000000${(_serverCount++).toString().padLeft(5, '0')}',
    'product_name': name,
    'brands': ?brand,
    'weight': ?weight,
    'product_quantity': ?quantity,
    'product_quantity_unit': ?quantityUnit,
    'score': 1,
    ...values,
  };
  return const OffProductSearchResponseParser()
      .parse(
        jsonEncode({
          'results': [item],
        }),
      )
      .single;
}
