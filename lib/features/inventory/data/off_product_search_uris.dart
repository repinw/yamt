import 'dart:ui' show Locale;

import 'package:yamt/features/inventory/domain/generic_food.dart';

/// The address of a search for [query] at the search server [searchUri].
///
/// With [isReceiptLine], [query] is sent as `raw` and [readableName] as
/// `name`. [locale] tells the server the user's country and language.
/// [genericFoodOrder] asks for plain foods as well (#967).
Uri buildOffProductSearchUri(
  Uri searchUri, {
  required Locale locale,
  required String query,
  required int limit,
  String? store,
  String? brand,
  String? weight,
  bool isReceiptLine = false,
  String? readableName,
  GenericFoodOrder? genericFoodOrder,
}) {
  final queryParameters = <String, String>{
    ...searchUri.queryParameters,
    isReceiptLine ? 'raw' : 'q': query,
    'limit': '$limit',
  };
  if (isReceiptLine &&
      readableName != null &&
      readableName.isNotEmpty &&
      readableName != query) {
    queryParameters['name'] = readableName;
  }
  if (store != null && store.isNotEmpty) {
    queryParameters['store'] = store;
  }
  if (brand != null && brand.isNotEmpty) {
    queryParameters['brand'] = brand;
  }
  if (weight != null && weight.isNotEmpty) {
    queryParameters['weight'] = weight;
  }
  if (genericFoodOrder != null) {
    queryParameters['generic'] = genericFoodOrder.name;
  }
  final country = locale.countryCode?.toLowerCase() ?? '';
  if (country.isNotEmpty) {
    queryParameters['country'] = country;
  }
  queryParameters['lang'] = locale.languageCode.toLowerCase();

  return searchUri.replace(queryParameters: queryParameters);
}

/// The address of the barcode lookup beside the search endpoint [searchUri].
Uri buildOffBarcodeUri(Uri searchUri, {required String barcode}) {
  return _besideSearch(searchUri, 'barcode').replace(
    queryParameters: <String, String>{
      ...searchUri.queryParameters,
      'code': barcode,
    },
  );
}

/// The address of the plain-food lookup beside the search endpoint
/// [searchUri] (#967).
Uri buildOffGenericFoodsUri(Uri searchUri) =>
    _besideSearch(searchUri, 'generic-foods');

Uri _besideSearch(Uri searchUri, String endpoint) {
  final pathSegments = searchUri.pathSegments.toList(growable: true);
  if (pathSegments.isNotEmpty && pathSegments.last == 'search') {
    pathSegments.removeLast();
  }
  return searchUri.replace(pathSegments: pathSegments..add(endpoint));
}
