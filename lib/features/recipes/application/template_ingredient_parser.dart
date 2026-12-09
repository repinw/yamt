import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/recipes/domain/cook_line_text.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_embedded_amount.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_quantity.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_units.dart';

part 'template_ingredient_parser.g.dart';

/// Defines template ingredient parser.
class TemplateIngredientParser {
  /// The template ingredient parser.
  const new();

  /// What the recipe line [ingredient] needs for [selectedPortions] of
  /// [basePortions], read from its normal form ([normalizeCookLineText]).
  TemplateIngredientRequirement? parseRequirement({
    required String ingredient,
    required int selectedPortions,
    required int basePortions,
  }) => _parse(
    normalizeCookLineText(ingredient).trim(),
    selectedPortions,
    basePortions,
  );

  /// Whether the count labels [a] and [b] name the same measure, as "EL" and
  /// "Esslöffel" do.
  bool sameCountMeasure(String a, String b) {
    final measure =
        templateIngredientUnitConversions[normalizeIngredientToken(a)]?.measure;
    return measure != null &&
        measure ==
            templateIngredientUnitConversions[normalizeIngredientToken(b)]
                ?.measure;
  }

  /// What the name of a food or product says, read as written: a pack size
  /// ("Mozzarella 125 g"), but no number word ("Drei …" names no amount).
  TemplateIngredientRequirement? parseName(String name) =>
      _parse(name.trim(), 1, 1);

  TemplateIngredientRequirement? _parse(
    String trimmed,
    int selectedPortions,
    int basePortions,
  ) {
    if (selectedPortions < 1 || basePortions < 1) return null;

    final match = RegExp(r'^(\d+\s+\d+/\d+|\d+/\d+|\d+(?:[.,\s]\d+)*)\s*(.+)$')
        .firstMatch(trimmed);
    if (match == null) {
      return parseEmbeddedAmountRequirement(
        ingredient: trimmed,
        selectedPortions: selectedPortions,
        basePortions: basePortions,
      );
    }

    final rawQuantity = match.group(1);
    final rawTail = match.group(2);
    if (rawQuantity == null || rawTail == null) {
      return null;
    }

    final parsedQuantity = parseTemplateIngredientQuantity(rawQuantity);
    if (parsedQuantity == null || parsedQuantity <= 0) {
      return null;
    }

    final conversion = _resolveUnitConversion(rawTail);
    final packageCountLabel = _packageCountLabel(
      quantity: parsedQuantity,
      selectedPortions: selectedPortions,
      basePortions: basePortions,
    );
    final embeddedRequirement = parseEmbeddedAmountRequirement(
      ingredient: trimmed,
      selectedPortions: selectedPortions,
      basePortions: basePortions,
      packageCount: parsedQuantity,
      packageCountLabel: packageCountLabel,
    );
    if (conversion == null) {
      return embeddedRequirement;
    }
    if (embeddedRequirement != null &&
        _shouldPreferEmbeddedAmount(rawTail, conversion)) {
      return embeddedRequirement;
    }

    final ingredientName = conversion.consumesUnitToken
        ? rawTail.split(RegExp(r'\s+')).skip(1).join(' ').trim()
        : rawTail.trim();
    final scaledQuantity =
        parsedQuantity *
        conversion.multiplier *
        selectedPortions /
        basePortions;
    final roundedAmount = scaledQuantity.round();
    if (roundedAmount < 1) {
      return null;
    }

    return TemplateIngredientRequirement(
      amount: roundedAmount,
      unit: conversion.unit,
      name: ingredientName.isEmpty ? rawTail.trim() : ingredientName,
      countMeasureLabel: conversion.countMeasureLabel,
      allowsDirectPieceInventoryMatch:
          conversion.allowsDirectPieceInventoryMatch,
    );
  }

  /// Pending ingredient label.
  String pendingIngredientLabel({
    required String originalIngredient,
    required TemplateIngredientRequirement? requirement,
  }) {
    if (requirement == null) {
      return originalIngredient.trim();
    }
    return formatPendingIngredient(
      amount: requirement.amount,
      unit: requirement.unit,
      name: requirement.name,
      countMeasureLabel: requirement.countMeasureLabel,
      packageCountLabel: requirement.packageCountLabel,
    );
  }

  /// Format pending ingredient.
  String formatPendingIngredient({
    required int amount,
    required TemplateIngredientUnit unit,
    required String name,
    String? countMeasureLabel,
    String? packageCountLabel,
  }) {
    final packageLabel = packageCountLabel?.trim();
    final amountLabel = countMeasureLabel?.trim();
    final unitLabel = unit == TemplateIngredientUnit.piece ? '' : unit.code;
    if (packageLabel?.isNotEmpty == true && unitLabel.isNotEmpty) {
      return '$packageLabel $amount$unitLabel $name';
    }
    final resolvedAmountLabel = amountLabel?.isNotEmpty == true
        ? amountLabel
        : unit.code;
    return '$amount $resolvedAmountLabel $name';
  }

  TemplateIngredientUnitConversion? _resolveUnitConversion(String rawTail) {
    final tokens = rawTail.split(RegExp(r'\s+'));
    final rawToken = tokens.isEmpty ? null : tokens.first.trim();
    final normalizedToken = tokens.isEmpty
        ? null
        : normalizeIngredientToken(tokens.first);

    if (normalizedToken != null) {
      if (_isPackageSizePrefixToken(
        rawToken: rawToken,
        normalizedToken: normalizedToken,
      )) {
        return const TemplateIngredientUnitConversion(
          unit: TemplateIngredientUnit.piece,
          multiplier: 1,
          consumesUnitToken: false,
        );
      }
      final mappedConversion =
          templateIngredientUnitConversions[normalizedToken];
      final conversion = mappedConversion == null
          ? null
          : mappedConversion.unit == TemplateIngredientUnit.piece
          ? mappedConversion.copyWith(countMeasureLabel: rawToken)
          : mappedConversion;
      if (conversion != null) {
        return conversion;
      }
      if (_unsupportedMeasureTokens.contains(normalizedToken)) {
        return null;
      }
    }

    return const TemplateIngredientUnitConversion(
      unit: TemplateIngredientUnit.piece,
      multiplier: 1,
      consumesUnitToken: false,
    );
  }

  bool _shouldPreferEmbeddedAmount(
    String rawTail,
    TemplateIngredientUnitConversion conversion,
  ) {
    if (conversion.unit != TemplateIngredientUnit.piece) {
      return false;
    }
    final tokens = rawTail.split(RegExp(r'\s+'));
    final firstToken = tokens.isEmpty
        ? ''
        : normalizeIngredientToken(tokens.first);
    return isEmbeddedAmountIngredientPrefixToken(firstToken) ||
        conversion.countMeasureLabel != null ||
        !conversion.consumesUnitToken;
  }

  bool _isPackageSizePrefixToken({
    required String? rawToken,
    required String normalizedToken,
  }) {
    final hasAbbreviationDot = rawToken?.contains('.') == true;
    return hasAbbreviationDot &&
        _packageSizePrefixTokens.contains(normalizedToken);
  }

  String _packageCountLabel({
    required double quantity,
    required int selectedPortions,
    required int basePortions,
  }) {
    final scaledQuantity = quantity * selectedPortions / basePortions;
    return '${formatTemplateIngredientQuantity(scaledQuantity)}x';
  }
}

/// Provides the template ingredient parser.
@Riverpod(keepAlive: true)
TemplateIngredientParser templateIngredientParser(Ref ref) {
  return const TemplateIngredientParser();
}

const _unsupportedMeasureTokens = <String>{
  'cup',
  'cups',
  'lb',
  'lbs',
  'ounce',
  'ounces',
  'oz',
  'pinch',
  'pinches',
  'pound',
  'pounds',
  'prise',
  'prisen',
};

const _packageSizePrefixTokens = <String>{
  'gr',
  'gross',
  'grosse',
  'groß',
  'große',
  'kl',
  'klein',
  'kleine',
};
