import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';

void main() {
  group('what the plus takes in the diary (K23)', () {
    // (portions of the food, left in the Vorrat, plus takes)
    final table = <String, (List<double>, double?, double)>{
      'Apfel, 90 g, 125 g, 165 g': ([90, 125, 165], null, 90),
      'Banane, 120 g': ([120], null, 120),
      'Reis, gekocht, 160 g': ([160], null, 160),
      'a serving of 25 g': ([25], null, 25),
      'servings of 1 g and 30 g': ([1, 30], null, 30),
      'a serving of 4 g': ([4], null, 100),
      'a serving of 5 g': ([5], null, 5),
      'no serving': (<double>[], null, 100),
      'own pack, serving 150 g, 500 g left': ([150], 500, 150),
      'own pack, serving 150 g, 100 g left': ([150], 100, 100),
      'own pack, no serving, 60 g left': (<double>[], 60, 60),
    };
    for (final entry in table.entries) {
      test(entry.key, () {
        final (portions, left, takes) = entry.value;
        expect(collectedPlusPortion(portions, left: left), takes);
      });
    }
  });

  group('pieces and grams (K35), a piece of 125 g', () {
    // (grams, pieces they make)
    for (final (grams, pieces) in [(750.0, 6), (800.0, 6), (60.0, 1)]) {
      test('$grams g make $pieces pieces, at least one', () {
        expect(collectedPieceCount(grams, 125), pieces);
      });
    }

    test('6 pieces weigh 750 g, 1 piece 125 g', () {
      expect(collectedPiecesWeight(6, 125), 750);
      expect(collectedPiecesWeight(1, 125), 125);
    });

    test('800 g switched to 6 pieces and back, nothing changed: 800 g', () {
      expect(collectedPiecesWeight(6, 125, from: 800), 800);
    });

    test('800 g switched to pieces, changed to 7, back: 875 g', () {
      expect(collectedPiecesWeight(7, 125, from: 800), 875);
    });
  });

  group('an empty amount (K26, K30, K35)', () {
    test('zero grams or less is empty, any grams is not', () {
      const unit = InventoryAmountUnit.gram;
      expect(const CollectedMeasure(0, unit).isEmpty, isTrue);
      expect(const CollectedMeasure(-1, unit).isEmpty, isTrue);
      expect(const CollectedMeasure(0.5, unit).isEmpty, isFalse);
    });

    test('no pack and no piece is empty', () {
      const unit = InventoryAmountUnit.gram;
      expect(const CollectedPacks(0).isEmpty, isTrue);
      expect(const CollectedPacks(2).isEmpty, isFalse);
      expect(const CollectedPieces(0, 125, unit).isEmpty, isTrue);
      expect(const CollectedPieces(6, 125, unit).isEmpty, isFalse);
    });
  });
}
