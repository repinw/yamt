import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'manual_product_form_field.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_form/manual_product_photo_section.dart';

import '../../../helpers/fake_mobile_scanner_platform.dart';
import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'rueckfrage_harness_editor.dart';

// Source: K6 in lib/features/product_search_hub/CRITERIA.md, section
// "Rückfrage vor Datenverlust" (Decision Eingabe; diary RA4, RA5). The editor
// is a full page: its ways out are the X and system back.
//
// Not driven: the editor opened from a receipt line. It gets the same item
// as from the search (an item with a name); the receipt pages are not part
// of this criterion (E24).

/// The ways out of the editor: its X and system back.
enum _Editor { closeButton, back }

const List<_Editor> _ways = [_Editor.closeButton, _Editor.back];

Future<void> _leave(WidgetTester tester, _Editor way) async {
  if (way == _Editor.closeButton) {
    await tester.tap(find.byKey(editorCloseKey));
  } else {
    await tester.binding.handlePopRoute();
  }
  await tester.pumpAndSettle();
}

void _expectNewProductQuestion(WidgetTester tester) => expectQuestion(
  tester,
  title: 'Produkt verwerfen?',
  deed: 'Verwerfen',
  sentence: 'Wir speichern das Produkt nicht.',
  safe: safeContinue,
);

void _expectSavedProductQuestion(WidgetTester tester) => expectQuestion(
  tester,
  title: 'Änderungen verwerfen?',
  deed: 'Verwerfen',
  sentence: 'Das Produkt bleibt, wie es war.',
  safe: safeContinue,
);

void main() {
  group('K6: no question', () {
    for (final way in _ways) {
      testWidgets('K6: ${way.name} on "Produkt erstellen" with nothing '
          'typed closes the editor', (tester) async {
        final app = await pumpProductEditor(tester, item: searchItem());

        await _leave(tester, way);

        expect(questionIsOpen(), isFalse);
        expect(app.closed, isTrue);
      });

      testWidgets('K6: ${way.name} after "Dinkelbrot" typed and deleted '
          'again closes the editor', (tester) async {
        final app = await pumpProductEditor(tester, item: searchItem());
        await typeInField(tester, ManualProductFormField.name, 'Dinkelbrot');
        await typeInField(tester, ManualProductFormField.name, '');

        await _leave(tester, way);

        expect(questionIsOpen(), isFalse);
        expect(app.closed, isTrue);
      });

      testWidgets('K6: ${way.name} on an editor opened with the typed '
          'search text "Dinkelbrot", nothing changed, closes it', (
        tester,
      ) async {
        final app = await pumpProductEditor(
          tester,
          item: searchItem(name: 'Dinkelbrot'),
        );
        expect(fieldText(tester, ManualProductFormField.name), 'Dinkelbrot');

        await _leave(tester, way);

        expect(questionIsOpen(), isFalse);
        expect(app.closed, isTrue);
      });

      testWidgets('K6: ${way.name} on an editor opened after an unknown '
          'barcode, nothing changed, closes it', (tester) async {
        final app = await pumpProductEditor(
          tester,
          item: searchItem(barcode: '4006381333931'),
        );

        await _leave(tester, way);

        expect(questionIsOpen(), isFalse);
        expect(app.closed, isTrue);
      });

      testWidgets('K6: ${way.name} on an editor filled from a recent item, '
          'nothing changed, closes it', (tester) async {
        final app = await pumpProductEditor(
          tester,
          item: searchItem(),
          recent: dinkelbrot(id: 'recent'),
        );
        expect(fieldText(tester, ManualProductFormField.name), 'Dinkelbrot');

        await _leave(tester, way);

        expect(questionIsOpen(), isFalse);
        expect(app.closed, isTrue);
      });

      testWidgets('K6: ${way.name} on the editor of the saved Vorrat item '
          '"Dinkelbrot", nothing changed, closes it', (tester) async {
        final app = await pumpProductEditor(
          tester,
          item: dinkelbrot(),
          isEdit: true,
        );

        await _leave(tester, way);

        expect(questionIsOpen(), isFalse);
        expect(app.closed, isTrue);
      });
    }
  });

  group('K6: asks "Produkt verwerfen?"', () {
    for (final way in _ways) {
      testWidgets('K6: ${way.name} after name "Dinkelbrot" and 240 kcal '
          'on "Produkt erstellen"', (tester) async {
        final app = await pumpProductEditor(tester, item: searchItem());
        await typeInField(tester, ManualProductFormField.name, 'Dinkelbrot');
        await typeInField(tester, ManualProductFormField.kcal, '240');

        await _leave(tester, way);

        _expectNewProductQuestion(tester);
        expect(app.closed, isFalse);
      });

      testWidgets('K6: ${way.name} after only a photo of the front', (
        tester,
      ) async {
        final app = await pumpProductEditor(tester, item: searchItem());
        await takeFrontPhoto(tester);

        await _leave(tester, way);

        _expectNewProductQuestion(tester);
        expect(app.closed, isFalse);
      });

      testWidgets('K6: ${way.name} after only a scanned barcode', (
        tester,
      ) async {
        final scanner = FakeMobileScannerPlatform.install();
        final app = await pumpProductEditor(tester, item: searchItem());
        await tester.ensureVisible(
          find.byKey(ManualProductPhotoSection.scanBarcodeKey),
        );
        await tester.tap(find.byKey(ManualProductPhotoSection.scanBarcodeKey));
        await tester.pumpAndSettle();
        scanner.scan('4006381333931');
        await tester.pumpAndSettle();
        // The "no product found" snackbar sits on top of the editor X: let
        // it run out before tapping.
        await tester.pump(AppDurations.snackBar);
        await tester.pumpAndSettle();
        expect(
          fieldText(tester, ManualProductFormField.barcode),
          '4006381333931',
          reason: 'the scanned barcode lands in the editor',
        );

        await _leave(tester, way);

        _expectNewProductQuestion(tester);
        expect(app.closed, isFalse);
      });

      testWidgets('K6: ${way.name} after kcal changed in an editor opened '
          'filled in with the typed search text', (tester) async {
        final app = await pumpProductEditor(
          tester,
          item: searchItem(name: 'Dinkelbrot'),
        );
        await typeInField(tester, ManualProductFormField.kcal, '260');

        await _leave(tester, way);

        _expectNewProductQuestion(tester);
        expect(app.closed, isFalse);
      });

      testWidgets('K6: ${way.name} after kcal changed in an editor filled '
          'from a recent item', (tester) async {
        final app = await pumpProductEditor(
          tester,
          item: searchItem(),
          recent: dinkelbrot(id: 'recent'),
        );
        await typeInField(tester, ManualProductFormField.kcal, '250');

        await _leave(tester, way);

        _expectNewProductQuestion(tester);
        expect(app.closed, isFalse);
      });
    }

    for (final way in _ways) {
      testWidgets('K6: ${way.name} after kcal 240 to 250 in the saved '
          'Vorrat item asks "Änderungen verwerfen?"', (tester) async {
        final app = await pumpProductEditor(
          tester,
          item: dinkelbrot(),
          isEdit: true,
        );
        await typeInField(tester, ManualProductFormField.kcal, '250');

        await _leave(tester, way);

        _expectSavedProductQuestion(tester);
        expect(app.closed, isFalse);
      });
    }
  });

  group('K6: what I do on the question', () {
    Future<EditorApp> asked(WidgetTester tester) async {
      final app = await pumpProductEditor(tester, item: searchItem());
      await typeInField(tester, ManualProductFormField.name, 'Dinkelbrot');
      await typeInField(tester, ManualProductFormField.kcal, '240');
      await takeFrontPhoto(tester);
      await _leave(tester, _Editor.closeButton);
      expect(questionIsOpen(), isTrue, reason: 'the question opened');
      return app;
    }

    testWidgets('K6: tap "Verwerfen": the editor closes, nothing is saved', (
      tester,
    ) async {
      final app = await asked(tester);

      await tapDeed(tester);
      await tester.pumpAndSettle();

      expect(app.closed, isTrue);
      expect(app.result, isNull);
      expect(app.photos.saved, isEmpty);
    });

    for (final way in QuestionWayOut.values) {
      testWidgets('K6: ${way.name} on the question keeps the editor open '
          'with name, photo and nutrition', (tester) async {
        final app = await asked(tester);

        await leaveQuestionBy(tester, way);
        await tester.pumpAndSettle();

        expect(questionIsOpen(), isFalse);
        expect(app.closed, isFalse);
        expect(find.byKey(editorCloseKey), findsOneWidget);
        expect(fieldText(tester, ManualProductFormField.name), 'Dinkelbrot');
        expect(fieldText(tester, ManualProductFormField.kcal), '240');
        expect(
          find.byWidgetPredicate(
            (widget) => widget is Image && widget.image is MemoryImage,
          ),
          findsWidgets,
          reason: 'the front photo is still shown',
        );
      });
    }
  });
}
