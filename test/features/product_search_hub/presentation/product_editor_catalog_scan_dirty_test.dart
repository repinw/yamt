import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/inventory/data/global_barcode_candidate_repository.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/global_barcode_candidate.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'manual_product_form_field.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_form/manual_product_photo_section.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_barcode_scanner_page/'
    'product_search_barcode_scanner_page.dart';

import '../../../helpers/fake_barcode_sources.dart';
import '../../../helpers/fake_mobile_scanner_platform.dart';
import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import '../acceptance/rueckfrage_harness_editor.dart';
import '../support/fake_product_search_sources.dart';

// A scanned barcode that the catalog knows fills the editor with the catalog
// food. That is a change, also when the editor opened from a recent item.

const _barcode = '4006381333931';

List<Override> _catalogHit() {
  final now = DateTime.utc(2026, 4, 13, 10);
  final food = GlobalFoodItem.create(
    id: 'catalog-brot',
    name: 'Roggenbrot',
    barcode: _barcode,
    now: now,
  );
  return [
    authStateChangesProvider.overrideWith((ref) => Stream<User?>.value(null)),
    offProductSearchRepositoryProvider.overrideWithValue(
      FakeOffBarcodeRepository(),
    ),
    globalBarcodeCandidateRepositoryProvider.overrideWithValue(
      FakeGlobalBarcodeCandidateRepository(
        candidates: [
          GlobalBarcodeCandidate(
            id: 'candidate',
            barcode: _barcode,
            globalFoodItemId: 'catalog-brot',
            selectionCount: 1,
            uniqueUserCount: 1,
            completenessScore: computeGlobalBarcodeCandidateCompletenessScore(
              food,
            ),
            globalFoodItem: food,
            createdAt: now,
            updatedAt: now,
          ),
        ],
      ),
    ),
    globalFoodItemRepositoryProvider.overrideWithValue(
      FakeGlobalFoodItemRepository(),
    ),
  ];
}

Future<void> _scanCatalogBarcode(WidgetTester tester) async {
  final camera = FakeMobileScannerPlatform.install();
  await tester.ensureVisible(
    find.byKey(ManualProductPhotoSection.scanBarcodeKey),
  );
  await tester.tap(find.byKey(ManualProductPhotoSection.scanBarcodeKey));
  // The laser animates for good, so the scanner never settles.
  for (var i = 0; i < 50 && !camera.isRunning; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  camera.scan(_barcode);
  final pick = find.text('Roggenbrot');
  var picked = false;
  for (var i = 0; i < 100; i++) {
    if (find.byType(InventoryBarcodeScannerPage).evaluate().isEmpty) break;
    if (!picked && pick.hitTestable().evaluate().isNotEmpty) {
      picked = true;
      // The lookup offers the food; the cook picks it.
      await tester.tap(pick.last);
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  testWidgets('a catalog barcode scanned in an editor opened from a recent '
      'item is a change: the button is not "Fertig" and X asks', (
    tester,
  ) async {
    final app = await pumpProductEditor(
      tester,
      item: dinkelbrot().copyWith(barcode: '4000000000000'),
      isEdit: true,
      recent: dinkelbrot(id: 'recent').copyWith(barcode: '4000000000000'),
      overrides: _catalogHit(),
    );
    expect(find.text('Fertig'), findsOneWidget, reason: 'nothing changed yet');

    await _scanCatalogBarcode(tester);

    expect(
      fieldText(tester, ManualProductFormField.name),
      'Roggenbrot',
      reason: 'the catalog food filled the editor',
    );
    expect(find.text('Fertig'), findsNothing);
    await tester.tap(find.byKey(editorCloseKey));
    await tester.pumpAndSettle();

    expectQuestion(
      tester,
      title: 'Änderungen verwerfen?',
      deed: 'Verwerfen',
      sentence: 'Das Produkt bleibt, wie es war.',
      safe: safeContinue,
    );
    expect(app.closed, isFalse);
  });

  testWidgets('a catalog barcode scanned after a typed name makes X ask', (
    tester,
  ) async {
    final app = await pumpProductEditor(
      tester,
      item: searchItem(),
      overrides: _catalogHit(),
    );
    await typeInField(tester, ManualProductFormField.name, 'Brot');

    await _scanCatalogBarcode(tester);
    await tester.tap(find.byKey(editorCloseKey));
    await tester.pumpAndSettle();

    expectQuestion(
      tester,
      title: 'Produkt verwerfen?',
      deed: 'Verwerfen',
      sentence: 'Wir speichern das Produkt nicht.',
      safe: safeContinue,
    );
    expect(app.closed, isFalse);
  });
}
