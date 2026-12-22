import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/scanner/data/adapters/'
    'yamt_receipt_manual_product_picker.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_line_item.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';
import 'package:yamt/features/scanner/presentation/widgets/'
    'receipt_item_missing_values_line.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../scanner/acceptance/share_harness.dart';
import '../support/generic_food_ways_support.dart';

/// The plain food as the search page hands it over for a receipt line, mapped
/// into the review the way the app maps every picked result.
Future<ProductCandidate> _picked(
  Map<String, Object?> server, {
  required String name,
  required GenericFoodAmount amount,
}) async => YamtReceiptManualProductPicker.mapResultToCandidate(
  await plainFoodResult(server, name: name, amount: amount),
);

ReceiptLineItem _line(
  String printed,
  ProductCandidate product, {
  double quantity = 1,
  String? unit,
  String? packageWeight,
}) => ReceiptLineItem(
  id: 'l1',
  rawName: printed,
  totalPrice: 1.99,
  quantity: quantity,
  unit: unit,
  packageWeight: packageWeight,
  status: ReceiptItemStatus.confirmed,
  matchedProduct: product,
);

ScannedReceipt Function(String) _receiptOf(ReceiptLineItem line) =>
    (draftId) => ScannedReceipt(
      id: 'receipt-gf17',
      draftId: draftId,
      storeName: 'REWE',
      dateTime: DateTime(2026, 12, 22),
      items: [line],
    );

double _shown(InventoryItem item) => inventoryAmountToDisplayValue(
  amount: item.currentAmount,
  unit: item.amountUnit!,
  scale: item.amountScale,
);

/// Saves the receipt once as it is, and once after the draft was closed and
/// opened again (the receipt that the draft repository loads).
typedef _Way = ({String label, bool reopened});

const _ways = <_Way>[
  (label: 'saved at once', reopened: false),
  (label: 'draft closed and opened again, then saved', reopened: true),
];

Future<ShareRig> _save(ReceiptLineItem line, {required bool reopened}) async {
  final rig = ShareRig();
  await rig.save.start(receiptOf: _receiptOf(line));
  if (reopened) {
    rig.save.receipt = (await rig.save.draft()).receipt!;
  }
  expect(await rig.again(), isFalse, reason: 'the save worked');
  return rig;
}

InventoryItem _vorrat(ShareRig rig) {
  expect(rig.save.inventory.items, hasLength(1), reason: 'one Vorrat item');
  return rig.save.inventory.items.single;
}

/// What the receipt's amount makes of the Vorrat item, then what GF2 to GF7
/// say of every row: the item is still the plain food.
void _expectSaved(
  ShareRig rig, {
  required String name,
  required double kcal,
  required String icon,
  required InventoryAmountUnit unit,
  required double amount,
  int? quantity,
  double? pieceWeight,
}) {
  final item = _vorrat(rig);
  expect(item.name, name);
  expect(item.amountUnit, unit, reason: 'unit of the amount');
  expect(_shown(item), amount, reason: 'amount');
  if (quantity != null) expect(item.quantity, quantity);
  if (pieceWeight != null) expect(item.servingQuantity, pieceWeight);
  expect(item.genericFood, isNotNull, reason: 'it is the plain food');
  expect(item.nutrition?.per100Kcal, kcal);
  expect(item.icon, ItemIcon.given(icon));
  expect(item.brand, isNull);
  expect(item.barcode, isNull);
  expect(item.aiEstimated, isFalse, reason: 'no KI food');
  expect(item.productSnapshot.aiEstimate, isNull);
  expect(rig.catalog, isEmpty, reason: 'nothing in the shared catalog');
  expect(rig.barcodes.calls, isEmpty, reason: 'no barcode record');
}

Future<void> _pumpHint(WidgetTester tester, ReceiptLineItem line) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: ReceiptItemMissingValuesLine(item: line)),
    ),
  );
}

typedef _Case = ({
  String label,
  Future<ProductCandidate> Function() product,
  double quantity,
  String? unit,
  String? packageWeight,
  bool hint,
  bool weightSaved,
});

void main() {
  for (final way in _ways) {
    group('GF17 ${way.label}', () {
      test(
        'GF17: "REIS 1KG", 1 ×, Reis, roh picked: "Reis, roh", 1000 g',
        () async {
          final line = _line(
            'REIS 1KG',
            await _picked(
              serverReisRoh,
              name: 'Reis, roh',
              amount: const GenericFoodMeasure(100),
            ),
            packageWeight: '1 kg',
          );

          final rig = await _save(line, reopened: way.reopened);

          _expectSaved(
            rig,
            name: 'Reis, roh',
            kcal: 351,
            icon: 'reis',
            unit: InventoryAmountUnit.gram,
            amount: 1000,
          );
        },
      );

      test(
        'GF17: "BANANEN LOSE", 0,754 kg, Banane picked: "Banane", 754 g',
        () async {
          final line = _line(
            'BANANEN LOSE',
            await _picked(
              serverBanane,
              name: 'Banane',
              amount: const GenericFoodPieces(1, 120),
            ),
            quantity: 0.754,
            unit: 'kg',
          );

          final rig = await _save(line, reopened: way.reopened);

          _expectSaved(
            rig,
            name: 'Banane',
            kcal: 79,
            icon: 'banane',
            unit: InventoryAmountUnit.gram,
            amount: 754,
          );
        },
      );

      test('GF17: "BANANEN", 3 ×, no weight, Banane picked: "Banane", '
          '3 Stück of 120 g', () async {
        final line = _line(
          'BANANEN',
          await _picked(
            serverBanane,
            name: 'Banane',
            amount: const GenericFoodPieces(1, 120),
          ),
          quantity: 3,
        );

        final rig = await _save(line, reopened: way.reopened);

        _expectSaved(
          rig,
          name: 'Banane',
          kcal: 79,
          icon: 'banane',
          unit: InventoryAmountUnit.piece,
          amount: 3,
          pieceWeight: 120,
        );
      });

      test(
        'GF17: "2 × REIS 1KG", Reis, roh picked: 2 × 1 kg, 2000 g together',
        () async {
          final line = _line(
            '2 × REIS 1KG',
            await _picked(
              serverReisRoh,
              name: 'Reis, roh',
              amount: const GenericFoodMeasure(100),
            ),
            quantity: 2,
            packageWeight: '1 kg',
          );

          final rig = await _save(line, reopened: way.reopened);

          _expectSaved(
            rig,
            name: 'Reis, roh',
            kcal: 351,
            icon: 'reis',
            unit: InventoryAmountUnit.gram,
            amount: 2000,
            quantity: 2,
          );
        },
      );

      test(
        'GF17: "REIS", 1 ×, no weight, Reis, roh picked: 1 without a weight, '
        'still the plain food',
        () async {
          final line = _line(
            'REIS',
            await _picked(
              serverReisRoh,
              name: 'Reis, roh',
              amount: const GenericFoodMeasure(100),
            ),
          );

          final rig = await _save(line, reopened: way.reopened);

          final item = _vorrat(rig);
          expect(item.quantity, 1);
          expect(item.weight ?? '', isEmpty, reason: 'no weight');
          expect(item.genericFood, isNotNull, reason: 'the plain food');
          expect(item.name, 'Reis, roh');
          expect(item.icon, const ItemIcon.given('reis'));
          expect(rig.catalog, isEmpty);
          expect(rig.barcodes.calls, isEmpty);
        },
      );

      test(
        'GF17: "MEHL", weight field "Bio" (no amount), Mehl picked: no weight '
        'in the Vorrat, still the plain food',
        () async {
          final line = _line(
            'MEHL',
            await _picked(
              serverMehl,
              name: 'Mehl',
              amount: const GenericFoodMeasure(100),
            ),
            packageWeight: 'Bio',
          );

          final rig = await _save(line, reopened: way.reopened);

          final item = _vorrat(rig);
          expect(item.weight ?? '', isEmpty, reason: '"Bio" is no weight');
          expect(item.genericFood, isNotNull);
          expect(item.name, 'Mehl');
        },
      );

      test('GF17: "BANANEN", 3 ×: a picked amount of 500 g does not matter, '
          'still 3 Stück of 120 g', () async {
        final line = _line(
          'BANANEN',
          await _picked(
            serverBanane,
            name: 'Banane',
            amount: const GenericFoodMeasure(500),
          ),
          quantity: 3,
        );

        final rig = await _save(line, reopened: way.reopened);

        _expectSaved(
          rig,
          name: 'Banane',
          kcal: 79,
          icon: 'banane',
          unit: InventoryAmountUnit.piece,
          amount: 3,
          pieceWeight: 120,
        );
      });

      test('GF17: "BANANEN", 1 ×, no weight, Banane picked with 500 g: '
          '1 Stück of 120 g, not 500 g', () async {
        final line = _line(
          'BANANEN',
          await _picked(
            serverBanane,
            name: 'Banane',
            amount: const GenericFoodMeasure(500),
          ),
        );

        final rig = await _save(line, reopened: way.reopened);

        _expectSaved(
          rig,
          name: 'Banane',
          kcal: 79,
          icon: 'banane',
          unit: InventoryAmountUnit.piece,
          amount: 1,
          pieceWeight: 120,
        );
      });

      test('GF17: "APFEL", 2 ×, no weight, Apfel picked with 90 g: '
          '2 Stück of 125 g ("1 Stück, mittel")', () async {
        final line = _line(
          'APFEL',
          await _picked(
            serverApfel,
            name: 'Apfel',
            amount: const GenericFoodMeasure(90),
          ),
          quantity: 2,
        );

        final rig = await _save(line, reopened: way.reopened);

        _expectSaved(
          rig,
          name: 'Apfel',
          kcal: 58,
          icon: 'apfel',
          unit: InventoryAmountUnit.piece,
          amount: 2,
          pieceWeight: 125,
        );
      });
    });
  }

  test(
    'GF17: the picked plain food is no KI food on the receipt line',
    () async {
      final candidate = await _picked(
        serverReisRoh,
        name: 'Reis, roh',
        amount: const GenericFoodMeasure(100),
      );

      expect(candidate.source, isNot(CandidateSource.aiEstimate));
      expect(candidate.name, 'Reis, roh');
    },
  );

  group('GF17 the hint and the saved weight of a line agree', () {
    final cases = <_Case>[
      (
        label: 'Mehl, weight field "Bio"',
        product: () => _picked(
          serverMehl,
          name: 'Mehl',
          amount: const GenericFoodMeasure(100),
        ),
        quantity: 1,
        unit: null,
        packageWeight: 'Bio',
        hint: true,
        weightSaved: false,
      ),
      (
        label: 'Reis, roh on a line sold by the kg',
        product: () => _picked(
          serverReisRoh,
          name: 'Reis, roh',
          amount: const GenericFoodMeasure(100),
        ),
        quantity: 0.754,
        unit: 'kg',
        packageWeight: null,
        hint: false,
        weightSaved: true,
      ),
      (
        label: 'Reis, roh on a line without a weight',
        product: () => _picked(
          serverReisRoh,
          name: 'Reis, roh',
          amount: const GenericFoodMeasure(100),
        ),
        quantity: 1,
        unit: null,
        packageWeight: null,
        hint: true,
        weightSaved: false,
      ),
      (
        label: 'Banane (counted portion) on a line without a weight',
        product: () => _picked(
          serverBanane,
          name: 'Banane',
          amount: const GenericFoodMeasure(500),
        ),
        quantity: 3,
        unit: null,
        packageWeight: null,
        hint: false,
        weightSaved: true,
      ),
    ];

    for (final c in cases) {
      testWidgets('GF17: ${c.label}: hint ${c.hint}, weight saved '
          '${c.weightSaved}', (tester) async {
        final line = _line(
          'LINE',
          await c.product(),
          quantity: c.quantity,
          unit: c.unit,
          packageWeight: c.packageWeight,
        );

        final rig = (await tester.runAsync(
          () => _save(line, reopened: false),
        ))!;
        await _pumpHint(tester, line);

        final item = _vorrat(rig);
        expect(
          (item.weight ?? '').isNotEmpty,
          c.weightSaved,
          reason: 'saved weight "${item.weight}"',
        );
        expect(
          find.text('Noch offen: Packungsgröße'),
          c.hint ? findsOneWidget : findsNothing,
        );
      });
    }

    testWidgets('GF17: an ordinary product on a line sold by the kg keeps its '
        'hint as before, and the save keeps the weight of the line', (
      tester,
    ) async {
      final line = _line(
        'MEHL LOSE',
        const ProductCandidate(
          id: 'p-mehl',
          name: 'Mehl',
          nutrition: GlobalFoodNutrition(
            qualityStatus: GlobalFoodNutritionQualityStatus.verified,
            per100Kcal: 348,
            per100Fat: 0.9,
            per100SaturatedFat: 0.1,
            per100Carbs: 71,
            per100Sugar: 0.3,
            per100Protein: 10,
            per100Salt: 0,
          ),
        ),
        quantity: 0.754,
        unit: 'kg',
      );

      final rig = (await tester.runAsync(() => _save(line, reopened: false)))!;
      await _pumpHint(tester, line);

      expect(_shown(_vorrat(rig)), 754);
      expect(find.text('Noch offen: Packungsgröße'), findsOneWidget);
    });
  });

  group('GF17 the hint "Noch offen: Packungsgröße"', () {
    testWidgets('GF17: control, a product without a package size shows the '
        'hint on its line', (tester) async {
      final line = _line(
        'REIS',
        ProductCandidate(
          id: 'p-reis',
          name: 'Reis',
          nutrition: (await genericFoodFromServer(serverReisRoh)).nutrition,
        ),
      );

      await _pumpHint(tester, line);

      expect(find.text('Noch offen: Packungsgröße'), findsOneWidget);
    });

    testWidgets('GF17: "BANANEN", 3 ×, no weight: no hint, the weight of one '
        'piece is known', (tester) async {
      final line = _line(
        'BANANEN',
        await _picked(
          serverBanane,
          name: 'Banane',
          amount: const GenericFoodPieces(1, 120),
        ),
        quantity: 3,
      );

      await _pumpHint(tester, line);

      expect(find.textContaining('Noch offen'), findsNothing);
    });

    testWidgets('GF17: "REIS", 1 ×, no weight, Reis, roh picked with 100 g: '
        'the hint "Noch offen: Packungsgröße"', (tester) async {
      final line = _line(
        'REIS',
        await _picked(
          serverReisRoh,
          name: 'Reis, roh',
          amount: const GenericFoodMeasure(100),
        ),
      );

      await _pumpHint(tester, line);

      expect(find.text('Noch offen: Packungsgröße'), findsOneWidget);
    });

    testWidgets('GF17: "REIS 1KG": no hint, the line says 1 kg', (
      tester,
    ) async {
      final line = _line(
        'REIS 1KG',
        await _picked(
          serverReisRoh,
          name: 'Reis, roh',
          amount: const GenericFoodMeasure(100),
        ),
        packageWeight: '1 kg',
      );

      await _pumpHint(tester, line);

      expect(find.textContaining('Noch offen'), findsNothing);
    });
  });
}
