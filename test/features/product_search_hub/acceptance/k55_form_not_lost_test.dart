// K55 (S82, Fund F24 part 1): a completed hit is not lost when the page of
// the food is closed: the form opens again with all values, as after
// "Selbst eintragen". K13 (S86, Fund F9): the keyboard that was open is open
// again after the form (or the AI page) is closed without a food.
import 'dart:io';

import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter/widgets.dart'
    show EditableText, FocusManager, Image, Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/product_search_hub/data/food_estimate_repository.dart';
import 'package:yamt/features/product_search_hub/data/product_photo_repository.dart';
import 'package:yamt/features/product_search_hub/domain/product_photo.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_form/manual_product_photo_section.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import '../../inventory/acceptance/eat_dock_handles.dart';
import '../support/fake_search_vorrat.dart';
import 'acceptance_harness.dart';
import 'collect_scenario.dart';
import 'r3_rows_helpers.dart';
import 'round2_harness.dart';
import 'rueckfrage_harness_editor.dart';
import 'search_hub_scenario.dart';

/// The camera photo of [FakePhotos], with uploads that finish at once.
class _QuickPhotos extends FakePhotos {
  @override
  Future<ProductPhotoUpload> saveProductPhotos({
    required ProductPhoto? front,
    required ProductPhoto? nutritionTable,
    required String barcode,
    required String name,
  }) async => ProductPhotoUpload(
    frontAddress: 'gs://bucket/front.jpg',
    done: Future<void>.value(),
  );

  @override
  Future<ProductPhotoUpload> savePrivateFrontPhoto(ProductPhoto front) async =>
      ProductPhotoUpload(
        frontAddress: 'gs://bucket/private.jpg',
        done: Future<void>.value(),
      );
}

const _code = '4012345678901';
const _nameKey = Key('receipt_review_manual_name_field');
const _closeKey = Key('receipt_review_manual_close_button');

String _text(WidgetTester tester, String key) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(Key(key)),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

Future<void> _fill(WidgetTester tester, String key, String text) async {
  await tester.enterText(find.byKey(Key(key)), text);
  await tester.pump(const Duration(milliseconds: 200));
}

/// Closes the reopened form: it asks "Produkt verwerfen?" every time (K55,
/// K7), and "Verwerfen" brings the search back.
Future<void> _closeAndDiscard(WidgetTester tester) async {
  await tester.tap(find.byKey(_closeKey));
  await settle(tester);
  expectQuestion(
    tester,
    title: 'Produkt verwerfen?',
    deed: 'Verwerfen',
    sentence: 'Wir speichern das Produkt nicht.',
    safe: safeContinue,
  );
  await tester.tap(find.text('Verwerfen'));
  await settle(tester);
}

bool _fieldFocused(WidgetTester tester) {
  final editable = find.descendant(
    of: find.byKey(searchFieldKey),
    matching: find.byType(EditableText),
  );
  expect(editable, findsOneWidget, reason: 'the search field');
  return tester.widget<EditableText>(editable).focusNode.hasFocus;
}

/// Opens the form on the hit "Energydrink" (no values), fills the values in
/// and taps "Erstellen"; stops on the page of the food.
Future<void> _completeTheHit(WidgetTester tester, {bool photo = false}) async {
  await typeSearch(tester, 'Energydrink');
  final row = rowWith('Bullo', or: 'Energydrink');
  expect(row, findsOneWidget, reason: 'the row of the hit');
  await tester.tap(
    find.descendant(of: row, matching: find.textContaining('Bullo')).first,
  );
  await settle(tester);
  expect(find.byKey(_nameKey), findsOneWidget, reason: 'the form opens');
  await _fill(tester, 'receipt_review_manual_weight_field', '330');
  await tester.tap(
    find.byKey(const Key('receipt_review_manual_weight_unit_field')),
  );
  await tester.pump();
  await _fill(tester, 'receipt_review_manual_kcal_field', '45');
  await _fill(tester, 'receipt_review_manual_fat_field', '0');
  await _fill(tester, 'receipt_review_manual_saturated_fat_field', '0');
  await _fill(tester, 'receipt_review_manual_carbs_field', '11');
  await _fill(tester, 'receipt_review_manual_sugar_field', '11');
  await _fill(tester, 'receipt_review_manual_protein_field', '0');
  await _fill(tester, 'receipt_review_manual_salt_field', '0.1');
  if (photo) {
    await tester.ensureVisible(find.byKey(ManualProductPhotoSection.frontKey));
    await tester.tap(find.byKey(ManualProductPhotoSection.frontKey));
    await settle(tester);
    expect(_frontImage(), findsWidgets, reason: 'the front photo is taken');
  }
  await tester.tap(find.byKey(const Key('receipt_review_manual_save_button')));
  await settle(tester);
  expect(
    find.byKey(eatDockNumberKey),
    findsOneWidget,
    reason: 'the page of the food opens after "Erstellen"',
  );
}

Finder _frontImage() => find.descendant(
  of: find.byKey(ManualProductPhotoSection.frontKey),
  matching: find.byType(Image),
);

void _expectFormWithValues(WidgetTester tester) {
  expect(find.byKey(_nameKey), findsOneWidget, reason: 'the form is back');
  expect(_text(tester, 'receipt_review_manual_name_field'), 'Energydrink');
  expect(_text(tester, 'receipt_review_manual_barcode_field'), _code);
  expect(_text(tester, 'receipt_review_manual_kcal_field'), '45');
  expect(_text(tester, 'receipt_review_manual_carbs_field'), '11');
}

List<OffProductSearchResult> _hits() => [
  foodHit('Energydrink', brand: 'Bullo', code: _code, nutrition: label()),
  foodHit('Apfel', brand: 'Vergro', serving: 90, nutrition: fullLabel(58)),
];

void main() {
  for (final collected in [false, true]) {
    searchTest('K55: ${collected ? 'Apfel collected' : 'nothing collected'}, '
        'front photo and values, "Erstellen", its page closed: the form '
        'has the photo and the values again', (tester) async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (_) async => Directory.systemTemp.path,
          );
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              const MethodChannel('plugins.flutter.io/path_provider'),
              null,
            ),
      );
      await openCollecting(
        tester,
        essen,
        hits: _hits(),
        moreOverrides: [
          productPhotoRepositoryProvider.overrideWithValue(_QuickPhotos()),
        ],
      );
      if (collected) {
        await typeSearch(tester, 'Apfel');
        await collect(tester, 'Vergro');
      }
      await _completeTheHit(tester, photo: true);
      await backOutOfFoodPage(tester);

      _expectFormWithValues(tester);
      expect(_frontImage(), findsWidgets, reason: 'the front photo is back');
      // The image cache of the photo ends a timer of its own.
      await tester.pump(const Duration(seconds: 11));
    });
  }

  for (final collected in [false, true]) {
    searchTest('K55: ${collected ? 'Apfel collected' : 'nothing collected'}, '
        '"Energydrink" completed with "Erstellen", its page closed: the '
        'form opens again with the values', (tester) async {
      await openCollecting(tester, essen, hits: _hits());
      if (collected) {
        await typeSearch(tester, 'Apfel');
        await collect(tester, 'Vergro');
      }
      await _completeTheHit(tester);
      await backOutOfFoodPage(tester);

      _expectFormWithValues(tester);
      await _closeAndDiscard(tester);
      if (collected) expect(barOf(1), findsWidgets, reason: 'Apfel stays');
    });
  }

  searchTest('K55: Apfel collected, the form again, "Erstellen" again, '
      '"Hinzufügen": count 2', (tester) async {
    await openCollecting(tester, essen, hits: _hits());
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await _completeTheHit(tester);
    await backOutOfFoodPage(tester);
    _expectFormWithValues(tester);
    await tester.tap(
      find.byKey(const Key('receipt_review_manual_save_button')),
    );
    await settle(tester);
    expect(find.text('Hinzufügen'), findsOneWidget);
    await tester.tap(find.text('Hinzufügen'));
    await settle(tester);
    expect(barOf(2), findsWidgets, reason: 'Apfel and Energydrink');
  });

  for (final open in [true, false]) {
    searchTest('K13 (S86): keyboard ${open ? 'open' : 'closed'} before, '
        '"Selbst eintragen", the page closed, the form closed: the '
        'search field ${open ? 'has' : 'has not'} the focus', (tester) async {
      await openCollecting(tester, essen, hits: _hits());
      await typeSearch(tester, 'Apfel');
      await collect(tester, 'Vergro');
      if (open) {
        await tester.showKeyboard(find.byKey(searchFieldKey));
      } else {
        FocusManager.instance.primaryFocus?.unfocus();
      }
      await tester.pump();
      expect(_fieldFocused(tester), open, reason: 'before the action');

      await enterOwnFood(tester, 'Hafergrütze');
      await backOutOfFoodPage(tester);
      expect(find.byKey(_nameKey), findsOneWidget, reason: 'the form is back');
      await _closeAndDiscard(tester);

      expect(barOf(1), findsWidgets, reason: 'only Apfel is collected');
      expect(
        _fieldFocused(tester),
        open,
        reason: open ? 'the keyboard is open again' : 'it stays closed',
      );
    });
  }

  searchTest('K55: Apfel collected, "Energydrink" completed, page closed, '
      'the form closed: it asks "Produkt verwerfen?"; "Weiter bearbeiten" '
      'keeps the form with its values', (tester) async {
    await openCollecting(tester, essen, hits: _hits());
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await _completeTheHit(tester);
    await backOutOfFoodPage(tester);
    await tester.tap(find.byKey(_closeKey));
    await settle(tester);

    expectQuestion(
      tester,
      title: 'Produkt verwerfen?',
      deed: 'Verwerfen',
      sentence: 'Wir speichern das Produkt nicht.',
      safe: safeContinue,
    );
    await tester.tap(find.text(safeContinue));
    await settle(tester);
    _expectFormWithValues(tester);
  });

  searchTest('K55 (K7): Apfel collected, "Selbst eintragen" saved, page '
      'closed, the form closed: it asks "Produkt verwerfen?"', (tester) async {
    await openCollecting(tester, essen, hits: _hits());
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await enterOwnFood(tester, 'Hafergrütze');
    await backOutOfFoodPage(tester);
    expect(find.byKey(_nameKey), findsOneWidget, reason: 'the form is back');
    await tester.tap(find.byKey(_closeKey));
    await settle(tester);

    expectQuestion(
      tester,
      title: 'Produkt verwerfen?',
      deed: 'Verwerfen',
      sentence: 'Wir speichern das Produkt nicht.',
      safe: safeContinue,
    );
  });

  for (final photo in [false, true]) {
    searchTest('K13 (S86): keyboard open, completed hit '
        '${photo ? 'with a photo ' : ''}opened by a row tap, page closed, '
        'form closed with "Verwerfen": the search field has the focus', (
      tester,
    ) async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (_) async => Directory.systemTemp.path,
          );
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              const MethodChannel('plugins.flutter.io/path_provider'),
              null,
            ),
      );
      await openCollecting(
        tester,
        essen,
        hits: _hits(),
        moreOverrides: [
          productPhotoRepositoryProvider.overrideWithValue(_QuickPhotos()),
        ],
      );
      await typeSearch(tester, 'Apfel');
      await collect(tester, 'Vergro');
      await tester.showKeyboard(find.byKey(searchFieldKey));
      await tester.pump();
      expect(_fieldFocused(tester), isTrue, reason: 'before the row tap');

      await _completeTheHit(tester, photo: photo);
      await backOutOfFoodPage(tester);
      _expectFormWithValues(tester);
      await _closeAndDiscard(tester);

      expect(barOf(1), findsWidgets, reason: 'only Apfel is collected');
      expect(_fieldFocused(tester), isTrue, reason: 'the keyboard is back');
      if (photo) await tester.pump(const Duration(seconds: 11));
    });
  }

  searchTest('K13 (S86): keyboard open, "Mit KI schätzen", the AI page '
      'closed without an estimate: the keyboard is open again', (tester) async {
    await openCollecting(
      tester,
      essen,
      hits: _hits(),
      moreOverrides: [
        foodEstimateRepositoryProvider.overrideWithValue(
          const FixedEstimates(),
        ),
      ],
    );
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await tester.showKeyboard(find.byKey(searchFieldKey));
    await tester.pump();
    expect(_fieldFocused(tester), isTrue, reason: 'before the action');

    await tester.tap(find.byKey(aiActionKey));
    await settle(tester);
    await backOutOfFoodPage(tester);

    expect(barOf(1), findsWidgets);
    expect(_fieldFocused(tester), isTrue, reason: 'the keyboard is open again');
  });
}
