import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';

/// The plain foods of the search server as it sends them in the field
/// `generic_foods` (#967). Values and portions are the real ones of
/// `generic_foods.json`; the names of the portions are the German labels.
/// "Counted" marks follow the new rule of the server: whole pieces only.
const serverApfel = <String, Object?>{
  'id': 'apfel',
  'name': 'Apfel',
  'note': 'roh',
  'icon': 'apfel',
  'basis': 'g',
  'nutrition': {
    'energy_kcal': 58.0,
    'fat': 0.5,
    'saturated_fat': 0.2,
    'carbohydrates': 11.7,
    'sugars': 10.49,
    'proteins': 0.42,
    'salt': 0.0,
  },
  'portions': [
    {'id': 'small', 'name': '1 Stück, klein', 'amount': 90.0, 'counted': true},
    {
      'id': 'medium',
      'name': '1 Stück, mittel',
      'amount': 125.0,
      'counted': true,
    },
    {'id': 'large', 'name': '1 Stück, groß', 'amount': 165.0, 'counted': true},
  ],
};

/// Banane, one counted piece of 120 g.
const serverBanane = <String, Object?>{
  'id': 'banane',
  'name': 'Banane',
  'note': 'roh',
  'icon': 'banane',
  'basis': 'g',
  'nutrition': {
    'energy_kcal': 79.0,
    'fat': 0.4,
    'saturated_fat': 0.07,
    'carbohydrates': 15.89,
    'sugars': 13.89,
    'proteins': 1.32,
    'salt': 0.0,
  },
  'portions': [
    {'id': 'piece', 'name': '1 Stück', 'amount': 120.0, 'counted': true},
  ],
};

/// Reis, roh: no counted portion.
const serverReisRoh = <String, Object?>{
  'id': 'reis_roh',
  'name': 'Reis',
  'note': 'roh',
  'icon': 'reis',
  'basis': 'g',
  'nutrition': {
    'energy_kcal': 351.0,
    'fat': 0.62,
    'saturated_fat': 0.13,
    'carbohydrates': 77.1,
    'sugars': 0.28,
    'proteins': 7.93,
    'salt': 0.04,
  },
  'portions': [
    {'id': 'portion', 'name': '1 Portion', 'amount': 55.0, 'counted': false},
  ],
};

/// Reis, gekocht: no counted portion.
const serverReisGekocht = <String, Object?>{
  'id': 'reis_gekocht',
  'name': 'Reis',
  'note': 'gekocht',
  'icon': 'reis',
  'basis': 'g',
  'nutrition': {
    'energy_kcal': 117.0,
    'fat': 0.35,
    'saturated_fat': 0.04,
    'carbohydrates': 24.8,
    'sugars': 0.1,
    'proteins': 3.3,
    'salt': 0.02,
  },
  'portions': [
    {'id': 'portion', 'name': '1 Portion', 'amount': 160.0, 'counted': false},
  ],
};

/// Milch, 3,5 % Fett: counted in ml, no counted portion.
const serverMilch = <String, Object?>{
  'id': 'milch',
  'name': 'Milch',
  'note': '3,5 % Fett',
  'icon': 'milch',
  'basis': 'ml',
  'nutrition': {
    'energy_kcal': 62.0,
    'fat': 3.49,
    'saturated_fat': 2.21,
    'carbohydrates': 4.03,
    'sugars': 4.03,
    'proteins': 3.55,
    'salt': 0.09,
  },
  'portions': [
    {
      'id': 'glass_small',
      'name': '1 Glas, klein',
      'amount': 150.0,
      'counted': false,
    },
    {'id': 'glass', 'name': '1 Glas', 'amount': 200.0, 'counted': false},
  ],
};

/// Mehl: two portions, none counted.
const serverMehl = <String, Object?>{
  'id': 'mehl',
  'name': 'Mehl',
  'note': 'Weizen, Type 405',
  'icon': 'mehl',
  'basis': 'g',
  'nutrition': {
    'energy_kcal': 348.0,
    'fat': 0.93,
    'saturated_fat': 0.12,
    'carbohydrates': 71.77,
    'sugars': 0.31,
    'proteins': 10.46,
    'salt': 0.0,
  },
  'portions': [
    {'id': 'tbsp', 'name': '1 EL', 'amount': 9.0, 'counted': false},
    {
      'id': 'cup',
      'name': '1 Tasse (200 ml)',
      'amount': 110.0,
      'counted': false,
    },
  ],
};

/// Toastbrot: the server sends no note as null.
const serverToastbrot = <String, Object?>{
  'id': 'toastbrot',
  'name': 'Toastbrot',
  'note': null,
  'icon': 'toast',
  'basis': 'g',
  'nutrition': {
    'energy_kcal': 261.0,
    'fat': 3.59,
    'saturated_fat': 2.19,
    'carbohydrates': 46.8,
    'sugars': 3.7,
    'proteins': 8.29,
    'salt': 1.5,
  },
  'portions': [
    {'id': 'slice', 'name': '1 Scheibe', 'amount': 28.0, 'counted': false},
  ],
};

/// A brand product as the search answers it.
const serverVollmilch = <String, Object?>{
  'code': '4000000000017',
  'name': 'Vollmilch',
  'brand': 'Ja!',
};

/// The body of a search answer with [products] and, when given,
/// [genericFoods] (any JSON, also a broken one).
String searchAnswerBody({
  List<Map<String, Object?>> products = const [],
  Object? genericFoods,
}) {
  return jsonEncode({
    'results': products,
    if (genericFoods != null) 'generic_foods': genericFoods,
  });
}

/// The plain food that the server entry [json] gives, read by the real
/// repository from a canned answer.
Future<GenericFood> genericFoodFromServer(Map<String, Object?> json) async {
  final repository = HttpOffProductSearchRepository(
    client: MockClient(
      (_) async => http.Response(
        searchAnswerBody(genericFoods: [json]),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      ),
    ),
    searchUri: Uri.parse('https://example.com/search'),
    deviceLocale: () => const Locale('de'),
  );
  final answer = await repository.searchWithGenericFoods(
    query: json['name']! as String,
    order: GenericFoodOrder.raw,
    limit: 5,
  );
  return answer.genericFoods.single;
}

/// What a portion holds, comparable.
List<(String, String, double, bool)> portionSummary(
  List<GenericFoodPortion> portions,
) => [for (final p in portions) (p.id, p.name, p.amount, p.counted)];
