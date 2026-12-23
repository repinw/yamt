// Shared steps of the K55 tests: the hit "Energydrink" without values, its
// form, and a camera whose photo uploads finish at once.
import 'dart:io';

import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter/widgets.dart' show EditableText, Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/product_search_hub/domain/product_photo.dart';

import '../support/fake_search_vorrat.dart';
import 'collect_scenario.dart';
import 'r3_rows_helpers.dart';
import 'rueckfrage_harness_editor.dart';
import 'search_hub_scenario.dart';

/// The barcode of the hit "Energydrink".
const energyCode = '4012345678901';

/// Key of the name field of the form.
const formNameKey = Key('receipt_review_manual_name_field');

/// Key of the barcode field of the form.
const formBarcodeKey = Key('receipt_review_manual_barcode_field');

/// Key of "Erstellen" in the form.
const formSaveKey = Key('receipt_review_manual_save_button');

/// The camera photo of [FakePhotos], with uploads that finish at once. Every
/// upload is noted in [saved] by the name it was made for.
class CountingPhotos extends FakePhotos {
  @override
  Future<ProductPhotoUpload> saveProductPhotos({
    required ProductPhoto? front,
    required ProductPhoto? nutritionTable,
    required String barcode,
    required String name,
  }) async {
    saved.add(name);
    return ProductPhotoUpload(
      frontAddress: 'gs://bucket/front.jpg',
      done: Future<void>.value(),
    );
  }

  @override
  Future<ProductPhotoUpload> savePrivateFrontPhoto(ProductPhoto front) async {
    saved.add(front.path);
    return ProductPhotoUpload(
      frontAddress: 'gs://bucket/private.jpg',
      done: Future<void>.value(),
    );
  }
}

/// Lets the photo cache find a folder for the rest of the test.
void mockPathProvider() {
  const channel = MethodChannel('plugins.flutter.io/path_provider');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        ..setMockMethodCallHandler(
          channel,
          (_) async => Directory.systemTemp.path,
        );
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
}

/// The text of the form field with [key].
String fieldText(WidgetTester tester, String key) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(Key(key)),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

/// Types [text] into the form field with [key].
Future<void> fillField(WidgetTester tester, String key, String text) async {
  await tester.enterText(find.byKey(Key(key)), text);
  await tester.pump(const Duration(milliseconds: 200));
}

/// The hits of the K55 tests: "Energydrink" without values, and "Apfel".
List<OffProductSearchResult> energyHits() => [
  foodHit('Energydrink', brand: 'Bullo', code: energyCode, nutrition: label()),
  foodHit('Apfel', brand: 'Vergro', serving: 90, nutrition: fullLabel(58)),
];

/// Taps the row of "Energydrink" and expects the form.
Future<void> openEnergyForm(WidgetTester tester) async {
  await typeSearch(tester, 'Energydrink');
  final row = rowWith('Bullo', or: 'Energydrink');
  expect(row, findsOneWidget, reason: 'the row of the hit');
  await tester.tap(
    find.descendant(of: row, matching: find.textContaining('Bullo')).first,
  );
  await settle(tester);
  expect(find.byKey(formNameKey), findsOneWidget, reason: 'the form opens');
}

/// Fills in the values of the open form of "Energydrink".
Future<void> fillEnergyValues(WidgetTester tester) async {
  await fillField(tester, 'receipt_review_manual_weight_field', '330');
  await tester.tap(
    find.byKey(const Key('receipt_review_manual_weight_unit_field')),
  );
  await tester.pump();
  await fillField(tester, 'receipt_review_manual_kcal_field', '45');
  await fillField(tester, 'receipt_review_manual_fat_field', '0');
  await fillField(tester, 'receipt_review_manual_saturated_fat_field', '0');
  await fillField(tester, 'receipt_review_manual_carbs_field', '11');
  await fillField(tester, 'receipt_review_manual_sugar_field', '11');
  await fillField(tester, 'receipt_review_manual_protein_field', '0');
  await fillField(tester, 'receipt_review_manual_salt_field', '0.1');
}
