import 'dart:convert';
import 'dart:developer' show log;

import 'package:yamt/features/inventory/data/off_product_search_package_weight_resolver.dart';
import 'package:yamt/features/inventory/data/off_product_search_result.dart';
import 'package:yamt/features/inventory/data/off_product_search_text_payload_parser.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';

const _logName = 'OffProductSearchResponseParser';

/// The nutrition fields whose names end in their basis, "_100g" or "_100ml",
/// the energy first.
const _basisFields = <String>[
  'energy_kcal',
  'energy-kcal',
  'energy_kj',
  'energy-kj',
  'energy',
  'fat',
  'saturated_fat',
  'saturated-fat',
  'polyunsaturated_fat',
  'polyunsaturated-fat',
  'carbohydrates',
  'sugars',
  'proteins',
  'salt',
  'sodium',
  'fiber',
  'fibre',
];

/// Parses OFF search responses from JSON or legacy text payloads.
class OffProductSearchResponseParser {
  /// Creates an OFF product search response parser.
  const new({
    this.textPayloadParser = const OffProductSearchTextPayloadParser(),
    this.packageWeightResolver = const OffProductSearchPackageWeightResolver(),
  });

  /// The text payload parser.
  final OffProductSearchTextPayloadParser textPayloadParser;

  /// The package weight resolver.
  final OffProductSearchPackageWeightResolver packageWeightResolver;

  /// Parses an OFF search response body into product search results.
  List<OffProductSearchResult> parse(String body) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) {
      return const <OffProductSearchResult>[];
    }

    final decoded = _tryDecodeJson(trimmed);
    if (decoded != null) {
      return _parseJsonPayload(decoded);
    }

    return textPayloadParser.parse(trimmed);
  }

  /// The plain foods in the field `generic_foods` of a search answer (#967);
  /// none without the field. An entry that cannot be read is logged and left
  /// out alone.
  List<GenericFood> parseGenericFoods(String body) {
    final decoded = _tryDecodeJson(body.trim());
    final field = decoded is Map ? decoded['generic_foods'] : null;
    if (field == null) {
      return const <GenericFood>[];
    }
    if (field is! List) {
      log('The plain foods of a search answer are no list.', name: _logName);
      return const <GenericFood>[];
    }
    return [for (final entry in field) ?_parseGenericFood(entry)];
  }

  GenericFood? _parseGenericFood(Object? entry) {
    try {
      return GenericFood.fromJson(
        Map<String, dynamic>.from(entry! as Map<Object?, Object?>),
      );
    } on Object catch (error, stackTrace) {
      log(
        'A plain food of a search answer cannot be read.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Object? _tryDecodeJson(String body) {
    try {
      return jsonDecode(body);
    } on FormatException {
      return null;
    }
  }

  List<OffProductSearchResult> _parseJsonPayload(Object decoded) {
    final items = _extractJsonItems(decoded);
    return items
        .whereType<Object?>()
        .map(_parseJsonResult)
        .whereType<OffProductSearchResult>()
        .toList(growable: false);
  }

  List<dynamic> _extractJsonItems(Object decoded) {
    return switch (decoded) {
      final List<dynamic> list => list,
      final Map<String, dynamic> map when map['results'] is List<dynamic> =>
        map['results'] as List<dynamic>,
      final Map<String, dynamic> map when map['products'] is List<dynamic> =>
        map['products'] as List<dynamic>,
      final Map<String, dynamic> map when map['items'] is List<dynamic> =>
        map['items'] as List<dynamic>,
      final Map<String, dynamic> map when map['product'] is Map => <dynamic>[
        map['product'],
      ],
      final Map<String, dynamic> map
          when map['code'] != null &&
              (map['name'] != null ||
                  map['product_name'] != null ||
                  map['product_name_de'] != null) =>
        <dynamic>[map],
      _ => const <dynamic>[],
    };
  }

  OffProductSearchResult? _parseJsonResult(Object? rawItem) {
    if (rawItem is! Map) {
      return null;
    }

    final item = Map<String, dynamic>.from(rawItem);
    final code = _readText(item['code'] ?? item['barcode']);
    final name = _readName(item);
    if (code == null || name == null) {
      return null;
    }

    final serving = packageWeightResolver.resolveFromItem(item);

    return OffProductSearchResult(
      code: code,
      name: name,
      brand: _readText(item['brands'] ?? item['brand']),
      imageUrl: _readImageUrl(item),
      packageWeight: serving.packageWeight,
      servingSize: serving.servingSize,
      servingQuantity: serving.servingQuantity,
      servingQuantityUnit: serving.servingQuantityUnit,
      nutrition: _readNutrition(item),
      per100Ml: _readPer100Ml(item),
      score: _readScore(item['score'] ?? item['totalScore']) ?? 0,
    );
  }

  String? _readName(Map<String, dynamic> item) {
    return _readText(
      item['product_name'] ??
          item['name'] ??
          item['product_name_de'] ??
          item['generic_name'] ??
          item['generic_name_de'],
    );
  }

  String? _readImageUrl(Map<String, dynamic> item) {
    return _readText(
      item['image_url'] ??
          item['imageUrl'] ??
          item['image_front_url'] ??
          item['image_front_small_url'],
    );
  }

  GlobalFoodNutrition? _readNutrition(Map<String, dynamic> item) {
    final rawNutrition = item['nutrition'] ?? item['nutriments'];
    final nutritionMap = rawNutrition is Map
        ? Map<String, dynamic>.from(rawNutrition)
        : null;

    final qualityStatus = GlobalFoodNutritionQualityStatus.fromJson(
      item['nutrition_quality_status'] ??
          item['quality_status'] ??
          nutritionMap?['quality_status'],
    );

    final nutrition = GlobalFoodNutrition.fromJson(
      nutritionMap ?? item,
      fallback: nutritionMap == null ? null : item,
      qualityStatusOverride:
          qualityStatus == GlobalFoodNutritionQualityStatus.missing
          ? null
          : qualityStatus,
    );

    return nutrition.hasAnyNutritionValue ? nutrition : null;
  }

  /// Whether the server names the values per 100 ml: the kcal field says it,
  /// else the first other value that names a basis.
  bool _readPer100Ml(Map<String, dynamic> item) {
    final nutrition = item['nutrition'] ?? item['nutriments'];
    final maps = [if (nutrition is Map) nutrition, item];
    bool holds(String key) =>
        maps.any((map) => double.tryParse('${map[key]}') != null);
    for (final field in _basisFields) {
      if (holds('${field}_100g')) return false;
      if (holds('${field}_100ml')) return true;
    }
    return false;
  }

  String? _readText(Object? value) {
    final text = value?.toString().trim();
    return (text == null || text.isEmpty) ? null : text;
  }

  double? _readScore(Object? value) {
    if (value is num) {
      return value.toDouble();
    }
    final raw = value?.toString().trim();
    if (raw == null || raw.isEmpty) {
      return null;
    }
    return double.tryParse(raw);
  }
}
