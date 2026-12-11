import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';

/// Strict parsing (standing rule: no tolerant readers): a required key that is
/// present with an explicit null must be refused, not replaced by its default.
Map<String, dynamic> _json(Object model) =>
    jsonDecode(jsonEncode(model)) as Map<String, dynamic>;

void main() {
  const candidate = ProductCandidate(id: 'p1', name: 'Milch');
  const line = ReceiptLineItem(
    id: 'l1',
    rawName: 'Milch 1L',
    totalPrice: 1.19,
    candidates: [candidate],
  );
  final receipt = ScannedReceipt(
    id: 'r1',
    storeName: 'REWE',
    dateTime: DateTime(2026, 12, 8),
    items: const [line],
  );

  group('ProductCandidate.fromJson', () {
    test('a complete json reads', () {
      expect(ProductCandidate.fromJson(_json(candidate)).id, 'p1');
    });

    for (final key in ['confidence', 'source', 'requiresPersistence']) {
      test('$key: explicit null throws', () {
        final json = _json(candidate)..[key] = null;
        expect(() => ProductCandidate.fromJson(json), throwsA(anything));
      });
    }
  });

  group('ReceiptLineItem.fromJson', () {
    test('a complete json reads', () {
      expect(ReceiptLineItem.fromJson(_json(line)).id, 'l1');
    });

    test('a stored line without suggestionsUnavailable reads as false', () {
      final json = _json(line)..remove('suggestionsUnavailable');
      expect(ReceiptLineItem.fromJson(json).suggestionsUnavailable, isFalse);
    });

    test('suggestionsUnavailable true round-trips', () {
      final unavailable = line.copyWith(suggestionsUnavailable: true);
      expect(
        ReceiptLineItem.fromJson(_json(unavailable)).suggestionsUnavailable,
        isTrue,
      );
    });

    for (final key in [
      'discount',
      'quantity',
      'isDeposit',
      'isDiscount',
      'status',
      'isPrefilled',
      'candidates',
    ]) {
      test('$key: explicit null throws', () {
        final json = _json(line)..[key] = null;
        expect(() => ReceiptLineItem.fromJson(json), throwsA(anything));
      });
    }
  });

  group('ScannedReceipt.fromJson', () {
    test('a complete json reads', () {
      expect(ScannedReceipt.fromJson(_json(receipt)).id, 'r1');
    });

    for (final key in ['confidenceScore', 'currency', 'items']) {
      test('$key: explicit null throws', () {
        final json = _json(receipt)..[key] = null;
        expect(() => ScannedReceipt.fromJson(json), throwsA(anything));
      });
    }
  });
}
