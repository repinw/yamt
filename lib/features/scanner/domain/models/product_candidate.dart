import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';

part 'product_candidate.freezed.dart';
part 'product_candidate.g.dart';

/// Die Herkunft bzw. Sicherheit eines Produktvorschlags.
enum CandidateSource {
  /// Der Nutzer hat dieselbe Belegzeile bei demselben Händler früher selbst
  /// diesem Produkt zugeordnet. Nur dieses Produkt füllt eine Zeile vor.
  aliasExact,

  /// Wurde aus früheren Einkäufen / Inventar abgeleitet.
  history,

  /// Wurde per Text-Ähnlichkeit (Fuzzy-Search) im Katalog gefunden.
  catalogFuzzy,

  /// Wurde manuell per Barcode-Scan zugeordnet.
  barcode,

  /// Wurde über die manuelle Freitextsuche vom Nutzer ausgewählt.
  manualSearch,

  /// Der Nutzer hat das Produkt in der Suche selbst eingetragen. Ohne
  /// Barcode bleibt es privat (`FoodSharing`).
  created,

  /// Eine KI-Schätzung. Sie bleibt privat und wird nie geteilt.
  aiEstimate,
}

/// Repräsentiert ein konkretes Produkt aus dem Katalog, das einer Belegzeile
/// zugeordnet werden kann.
@freezed
abstract class ProductCandidate with _$ProductCandidate {
  /// Erstellt eine Instanz von [ProductCandidate].
  const factory({
    /// Eindeutige ID im Katalog (z. B. GlobalFoodItem-ID oder Barcode).
    required String id,

    /// Vollständiger Artikelname (z. B. "Ja! Frische Vollmilch 3,8%").
    required String name,

    /// Marke (z. B. "Ja!", "Milbona", "Bauer").
    String? brand,

    /// Kategorie (z. B. "Milch & Molkereiprodukte").
    String? category,

    /// EAN / Barcode (falls bekannt).
    String? barcode,

    /// Bild-URL des Produkts.
    String? imageUrl,

    /// Packungsgröße als Text (z. B. "1 l", "500 g", "4x125g").
    String? packageSize,

    /// Konfidenzwert zwischen 0.0 und 1.0.
    @JsonKey(required: true, disallowNullValue: true)
    @Default(1.0)
    double confidence,

    /// Woher stammt dieser Vorschlag?
    @JsonKey(required: true, disallowNullValue: true)
    @Default(CandidateSource.catalogFuzzy)
    CandidateSource source,

    /// Whether this candidate must be added to the global food catalog before
    /// inventory items and receipt aliases may reference it.
    @JsonKey(required: true, disallowNullValue: true)
    @Default(false)
    bool requiresPersistence,

    /// Nährwerte pro 100g/ml.
    @JsonKey(fromJson: _nutritionFromJson, toJson: _nutritionToJson)
    GlobalFoodNutrition? nutrition,

    /// Printed serving, for example "1 Ei (60 g)".
    String? servingSize,

    /// Amount of one serving in [servingQuantityUnit]. For a product counted
    /// in pieces it is the weight of one piece.
    double? servingQuantity,

    /// Unit code of [servingQuantity], for example "g".
    String? servingQuantityUnit,
  }) = _ProductCandidate;

  const new _();

  /// Reads a candidate from the JSON that [toJson] wrote.
  factory fromJson(Map<String, dynamic> json) =>
      _$ProductCandidateFromJson(json);

  /// Energy in kcal per 100g/ml if available.
  double? get kcal => nutrition?.per100Kcal;

  /// Protein in grams per 100g/ml if available.
  double? get protein => nutrition?.per100Protein;

  /// Carbohydrates in grams per 100g/ml if available.
  double? get carbs => nutrition?.per100Carbs;

  /// Fat in grams per 100g/ml if available.
  double? get fat => nutrition?.per100Fat;

  /// Whether any macro nutrition value is present.
  bool get hasNutrition =>
      kcal != null || protein != null || carbs != null || fat != null;

  /// Compact formatted macro overview string
  /// (e.g. '64 kcal · F: 3.5g · KH: 4.8g · P: 3.4g').
  String? get formattedMacros {
    if (!hasNutrition) return null;
    final parts = <String>[];
    if (kcal != null) parts.add('${kcal!.round()} kcal');
    if (fat != null) parts.add('F: ${fat!.toStringAsFixed(1)}g');
    if (carbs != null) parts.add('KH: ${carbs!.toStringAsFixed(1)}g');
    if (protein != null) parts.add('P: ${protein!.toStringAsFixed(1)}g');
    return parts.join(' · ');
  }
}

GlobalFoodNutrition? _nutritionFromJson(Map<String, dynamic>? json) =>
    json == null ? null : GlobalFoodNutrition.fromJson(json);

Map<String, dynamic>? _nutritionToJson(GlobalFoodNutrition? nutrition) =>
    nutrition?.toJson();
