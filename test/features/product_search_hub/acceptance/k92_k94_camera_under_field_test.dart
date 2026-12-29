// K92 to K94: the camera under the search field, when it opens and closes,
// and that it opens again after a scanned food was collected.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/barcode_icon.dart';
import 'package:yamt/core/widgets/barcode_scanner/app_barcode_scanner_page.dart';
import 'package:yamt/core/widgets/barcode_scanner/barcode_scanner_overlay_painter.dart';
import 'package:yamt/core/widgets/barcode_scanner/inline_barcode_scanner.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/product_search_hub/domain/product_search_hub_mode.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/models/product_search_receipt_line.dart';
import 'package:yamt/features/product_search_hub/presentation/product_search_hub_page.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_mobile_scanner_platform.dart';
import '../../../helpers/fake_voice_search_service.dart';
import '../support/scan_under_field.dart';
import 'acceptance_harness.dart';
import 'collect_scenario.dart';
import 'k51_code_support.dart';
import 'r3_rows_helpers.dart';
import 'replace_sheet_support.dart' show openReplace;
import 'round2_harness.dart';
import 'search_hub_scenario.dart';

final Finder _camera = find.byType(InlineBarcodeScanner);
final OffProductSearchResult _skyr = codeHit(
  'Skyr',
  brand: 'Milbona',
  nutrition: fullLabel(63),
);
final OffProductSearchResult _apple = foodHit(
  'Apfel',
  brand: 'Vergro',
  nutrition: fullLabel(58),
);

Future<void> _tapScan(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Scannen').first);
  await settleCamera(tester);
}

Future<void> _closeCamera(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Kamera schließen').first);
  await settleCamera(tester);
}

bool _keyboardOpen(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(searchFieldKey),
        matching: find.byType(EditableText),
      ),
    )
    .focusNode
    .hasFocus;

void main() {
  late FakeMobileScannerPlatform phone;

  Future<void> open(WidgetTester tester, String way) async {
    phone = FakeMobileScannerPlatform.install();
    await openForCode(
      tester,
      ways[way]!,
      hits: [_skyr],
      wordHits: [_apple],
      stock: [vorratFood('Quark', left: 200, initial: 500, manual: true)],
    );
  }

  for (final way in ways.keys) {
    searchTest('K92: $way: "Scannen" opens the camera under the field, 220 dp '
        'high, over "Zuletzt"; the read code shows its hits and collects '
        'nothing', (tester) async {
      await open(tester, way);
      expect(_camera, findsNothing);
      await _tapScan(tester);

      expect(find.byType(ProductSearchHubPage), findsOneWidget);
      final picture = tester.getRect(_camera);
      final field = tester.getRect(find.byKey(searchFieldKey));
      expect(picture.height, 220);
      expect(picture.top, greaterThanOrEqualTo(field.bottom));
      expect(
        tester.getRect(find.text('Zuletzt')).top,
        greaterThanOrEqualTo(picture.bottom),
      );
      expect(find.text('Barcode ins Bild halten'), findsOneWidget);

      phone.scan(scannedCode);
      await settleCamera(tester);
      expect(_camera, findsNothing);
      expect(phone.isRunning, isFalse);
      expect(fieldText(tester), scannedCode);
      expect(searchRows, findsOneWidget);
      expect(barOf(1), findsNothing);
    });
  }

  searchTest('K92: a code seen on one frame only does not count', (
    tester,
  ) async {
    await open(tester, 'Essen');
    await _tapScan(tester);
    phone.glimpse(scannedCode);
    await settleCamera(tester);
    expect(_camera, findsOneWidget);
    expect(fieldText(tester), isEmpty);
  });

  searchTest('K92: the lamp goes on and off', (tester) async {
    await open(tester, 'Essen');
    await _tapScan(tester);
    await tester.tap(find.bySemanticsLabel('Taschenlampe einschalten'));
    await settleCamera(tester);
    await tester.tap(find.bySemanticsLabel('Taschenlampe ausschalten'));
    await settleCamera(tester);
    expect(find.bySemanticsLabel('Taschenlampe einschalten'), findsOneWidget);
  });

  searchTest('K93, K11: "Scannen" closes an open keyboard; the "x" in its '
      'place closes the camera and leaves the search open', (tester) async {
    await open(tester, 'Essen');
    await tester.tap(find.byKey(searchFieldKey));
    await settleCamera(tester);
    expect(_keyboardOpen(tester), isTrue);
    await _tapScan(tester);
    expect(_keyboardOpen(tester), isFalse);
    expect(find.bySemanticsLabel('Scannen'), findsNothing);

    await _closeCamera(tester);
    expect(_camera, findsNothing);
    expect(phone.isRunning, isFalse);
    expect(find.bySemanticsLabel('Scannen'), findsWidgets);
    expect(find.byType(ProductSearchHubPage), findsOneWidget);
  });

  searchTest('K93: a tap on the search field closes the camera', (
    tester,
  ) async {
    await open(tester, 'Essen');
    await _tapScan(tester);
    await tester.tap(find.byKey(searchFieldKey));
    await settleCamera(tester);
    expect(_camera, findsNothing);
    expect(phone.isRunning, isFalse);
    expect(_keyboardOpen(tester), isTrue);
  });

  searchTest('K93: typed text closes the camera', (tester) async {
    await open(tester, 'Essen');
    await _tapScan(tester);
    await typeSearch(tester, 'Apfel');
    expect(_camera, findsNothing);
    expect(phone.isRunning, isFalse);
  });

  for (final (page, button) in [
    ('AI page', find.byKey(aiActionKey)),
    ('own entry', find.byKey(ownActionKey)),
    ('page of a food', searchRows),
  ]) {
    searchTest('K93: off while the $page is on top, on again behind it', (
      tester,
    ) async {
      await open(tester, 'Essen');
      await _tapScan(tester);
      await tester.tap(button.first);
      await settleCamera(tester);
      expect(phone.isRunning, isFalse);

      await tester.binding.handlePopRoute();
      await settleCamera(tester);
      expect(_camera, findsOneWidget);
      expect(phone.isRunning, isTrue);
    });
  }

  searchTest('K93: off while the list is on top, on again behind it', (
    tester,
  ) async {
    await open(tester, 'Essen');
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await _tapScan(tester);
    await openList(tester, 1);
    expect(phone.isRunning, isFalse);
    await tester.binding.handlePopRoute();
    await settleCamera(tester);
    expect(phone.isRunning, isTrue);
  });

  for (final way in ['Rezept', 'Produkt ersetzen']) {
    searchTest('$way keeps the scan sheet of its own', (tester) async {
      phone = FakeMobileScannerPlatform.install();
      if (way == 'Rezept') {
        await openForCode(tester, rezept('250 g Mehl'));
      } else {
        await openReplace(tester);
      }
      await tester.tap(find.byType(BarcodeIcon).first);
      await settleCamera(tester);
      expect(find.byType(AppBarcodeScannerPage), findsOneWidget);
      expect(_camera, findsNothing);
    });
  }

  searchTest('K93: off in the background, on again afterwards', (tester) async {
    await open(tester, 'Essen');
    await _tapScan(tester);
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );
    [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await settleCamera(tester);
    expect(phone.isRunning, isFalse);

    [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await settleCamera(tester);
    expect(phone.isRunning, isTrue);
  });

  for (final mode in [
    ProductSearchHubMode.diary,
    ProductSearchHubMode.inventory,
  ]) {
    searchTest('K93: a barcode button (${mode.name}) opens the search with the '
        'camera and an empty field; the "x" leaves the search open; back '
        'closes both', (tester) async {
      final phone = FakeMobileScannerPlatform.install();
      await openForCode(
        tester,
        ProductSearchHubRouteArgs(
          mode: mode,
          initialIntent: ProductSearchHubInitialIntent.barcode,
        ),
      );
      expect(phone.isRunning, isTrue);
      expect(fieldText(tester), isEmpty);
      await _closeCamera(tester);
      expect(find.byType(ProductSearchHubPage), findsOneWidget);

      await _tapScan(tester);
      await tester.binding.handlePopRoute();
      await settleCamera(tester);
      expect(find.byType(ProductSearchHubPage), findsNothing);
      expect(phone.isRunning, isFalse);
    });
  }

  searchTest('K94: a scanned food collected with the plus: the camera is '
      'open again; a food taken out of the list does not open it', (
    tester,
  ) async {
    await open(tester, 'Essen');
    await scanUnderField(tester, scannedCode);
    await tester.tap(find.bySemanticsLabel(RegExp(r'dazunehmen$')));
    await settleCamera(tester);
    expect(barOf(1), findsWidgets);
    expect(_camera, findsOneWidget);
    expect(phone.isRunning, isTrue);
    expect(fieldText(tester), isEmpty);

    // A new scan closes the camera; taking out the first food leaves it so.
    phone.scan(scannedCode);
    await settleCamera(tester);
    expect(_camera, findsNothing);
    await openList(tester, 1);
    await tester.tap(find.bySemanticsLabel('Skyr entfernen'));
    await settleCamera(tester);
    if (find.byKey(searchFieldKey).evaluate().isEmpty) {
      await tester.binding.handlePopRoute();
      await settleCamera(tester);
    }
    expect(find.byKey(searchFieldKey), findsOneWidget);
    expect(_camera, findsNothing);
    expect(phone.isRunning, isFalse);
  });

  searchTest('K94: a scan, the camera opened and closed with the "x", then '
      'the plus: it stays closed', (tester) async {
    await open(tester, 'Essen');
    await scanUnderField(tester, scannedCode);
    await _tapScan(tester);
    await _closeCamera(tester);
    await tester.tap(find.bySemanticsLabel(RegExp(r'dazunehmen$')));
    await settleCamera(tester);
    expect(barOf(1), findsWidgets);
    expect(_camera, findsNothing);
  });

  searchTest('K93: speaking closes the camera', (tester) async {
    await open(tester, 'Essen');
    await _tapScan(tester);
    final voice = ProviderScope.containerOf(
      tester.element(find.byType(ProductSearchHubPage)),
    ).read(voiceSearchServiceProvider) as FakeVoiceSearchService;
    await tester.tap(find.byIcon(Icons.mic_none_rounded).first);
    await settleCamera(tester);
    voice.say('Apfel');
    await settleCamera(tester);
    expect(fieldText(tester), 'Apfel');
    expect(_camera, findsNothing);
  });

  searchTest('K94: a scanned food collected on its page with "Hinzufügen": '
      'the camera is open again', (tester) async {
    await open(tester, 'Essen');
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    expect(_camera, findsNothing, reason: 'typed words: stays closed');

    await scanUnderField(tester, scannedCode);
    await tester.tap(searchRows);
    await settleCamera(tester);
    await confirmByAdding(tester);
    expect(barOf(2), findsWidgets);
    expect(phone.isRunning, isTrue);
  });

  searchTest('K94: nothing found for the scan, then "Selbst eintragen": the '
      'camera is open again', (tester) async {
    phone = FakeMobileScannerPlatform.install();
    await openForCode(tester, essen, wordHits: [_apple]);
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    expect(_camera, findsNothing, reason: 'typed words: stays closed');

    await scanUnderField(tester, scannedCode);
    await enterOwnFood(tester, 'Mein Riegel');
    await confirmByAdding(tester);
    expect(barOf(2), findsWidgets);
    expect(phone.isRunning, isTrue);
  });

  searchTest('K94: the first food: nothing found for the scan, "Selbst '
      'eintragen", "Noch etwas": the camera is open again', (tester) async {
    phone = FakeMobileScannerPlatform.install();
    await openForCode(tester, essen);
    await scanUnderField(tester, scannedCode);
    await enterOwnFood(tester, 'Mein Riegel');
    await tester.tap(find.text('Noch etwas'));
    await settleCamera(tester);
    expect(barOf(1), findsWidgets);
    expect(phone.isRunning, isTrue);
  });

  searchTest('K94: a scan, then typed words, then the plus: the camera stays '
      'closed', (tester) async {
    await open(tester, 'Essen');
    await scanUnderField(tester, scannedCode);
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    expect(_camera, findsNothing);
  });

  group('K92 (Look)', () {
    setUpAll(loadAppFonts);
    for (final (name, theme) in [
      ('light', AppTheme.light()),
      ('dark', AppTheme.dark()),
    ]) {
      searchTest('K92, K97: camera and receipt line at text size 2.0 on 360 '
          'dp, $name: nothing overflows, field and "x" on screen, the hint '
          'outside the frame', (tester) async {
        final phone = FakeMobileScannerPlatform.install();
        await openCollecting(
          tester,
          ProductSearchHubRouteArgs.selection(
            item: beleg('Kölln Haferflocken').item!,
            receiptLine: const ProductSearchReceiptLine(
              name: 'KOELLN HAFERFL. ZART KERNIG 500G',
              quantity: '2x',
              price: '3,58 €',
            ),
          ),
          theme: theme,
          width: 360,
          textScale: 2,
        );
        await _tapScan(tester);
        expect(phone.isRunning, isTrue);
        for (final part in [
          find.byKey(searchFieldKey),
          find.bySemanticsLabel('Kamera schließen').first,
          _camera,
        ]) {
          final rect = tester.getRect(part);
          expect(rect.left, greaterThanOrEqualTo(0));
          expect(rect.right, lessThanOrEqualTo(360));
        }
        final hint = tester.getRect(find.text('Barcode ins Bild halten'));
        final picture = tester.getRect(_camera);
        final frame = barcodeReticleRect(
          picture.size,
          AppSizes.inlineBarcodeScanWindow,
        ).shift(picture.topLeft);
        expect(hint.bottom, lessThanOrEqualTo(picture.bottom));
        expect(hint.overlaps(frame), isFalse, reason: 'text in the frame');
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('K92 (Look), landscape 640 x 360', () {
    setUpAll(loadAppFonts);
    for (final (way, line) in [('a receipt line', true), ('Essen', false)]) {
      for (final (scale, refused) in [
        (1.0, false),
        (2.0, false),
        (1.0, true),
        (2.0, true),
      ]) {
        searchTest('${refused ? 'K98' : 'K92'}: $way, text size $scale: '
            '${refused ? '"Kamera erlauben"' : 'frame, hint and lamp'}, the '
            'field and both actions in view', (tester) async {
          tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
          addTearDown(tester.view.resetPadding);
          final phone = FakeMobileScannerPlatform.install();
          if (refused) {
            phone.startError = MobileScannerErrorCode.permissionDenied;
            fakeCameraPermission(tester);
          }
          await openCollecting(
            tester,
            line
                ? ProductSearchHubRouteArgs.selection(
                    item: beleg('Kölln Haferflocken').item!,
                    receiptLine: const ProductSearchReceiptLine(
                      name: 'KOELLN HAFERFL. ZART KERNIG 500G',
                      quantity: '2x',
                      price: '3,58 €',
                    ),
                  )
                : essen,
            width: 640,
            textScale: scale,
          );
          tester.view
            ..devicePixelRatio = 1
            ..physicalSize = const Size(640, 360);
          await settleCamera(tester);
          await _tapScan(tester);

          expect(tester.takeException(), isNull);
          expect(find.byKey(searchFieldKey).hitTestable(), findsOneWidget);
          final field = tester.getRect(find.byKey(searchFieldKey));
          if (refused) {
            expect(find.text('Kamera erlauben').hitTestable(), findsOneWidget);
          } else {
            final picture = tester.getRect(_camera);
            final frame = barcodeReticleRect(
              picture.size,
              AppSizes.inlineBarcodeScanWindow,
            ).shift(picture.topLeft);
            // Large text makes the field higher; a bit of the frame's top may
            // go under it then, never its middle.
            expect(
              scale == 1 ? frame.top : frame.top + frame.height / 4,
              greaterThanOrEqualTo(field.bottom),
              reason: 'the frame',
            );
            expect(
              find.bySemanticsLabel('Taschenlampe einschalten').hitTestable(),
              findsOneWidget,
            );
            expect(
              find.text('Barcode ins Bild halten').hitTestable(),
              findsOneWidget,
            );
          }
          for (final action in [aiActionKey, ownActionKey]) {
            await tester.ensureVisible(find.byKey(action));
            await tester.pump();
            expect(find.byKey(action).hitTestable(), findsOneWidget);
          }
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  searchTest('K92: the lamp in the English app', (tester) async {
    FakeMobileScannerPlatform.install();
    await openCollecting(tester, essen, locale: const Locale('en'));
    await tester.tap(find.bySemanticsLabel('Scan').first);
    await settleCamera(tester);
    await tester.tap(find.bySemanticsLabel('Turn on the flashlight'));
    await settleCamera(tester);
    expect(find.bySemanticsLabel('Turn off the flashlight'), findsOneWidget);
  });

  searchTest('K98: the camera is not allowed: why, and "Kamera erlauben"; '
      'once allowed the picture shows', (tester) async {
    phone = FakeMobileScannerPlatform.install()
      ..startError = MobileScannerErrorCode.permissionDenied;
    fakeCameraPermission(tester, onRequest: () => phone.startError = null);
    await openForCode(tester, essen);
    await _tapScan(tester);
    expect(find.text('Zum Scannen brauchen wir die Kamera.'), findsOneWidget);
    expect(find.byKey(searchFieldKey).hitTestable(), findsOneWidget);
    expect(find.byKey(ownActionKey).hitTestable(), findsOneWidget);

    await tester.tap(find.text('Kamera erlauben'));
    await settleCamera(tester);
    expect(phone.isRunning, isTrue);
    expect(find.text('Barcode ins Bild halten'), findsOneWidget);
  });

  for (final couldAsk in [true, false]) {
    searchTest(
      'K98: "Kamera erlauben", ${couldAsk ? 'asked, refused again: '
                'no settings' : 'the phone may not ask: its settings open'}',
      (tester) async {
        phone = FakeMobileScannerPlatform.install()
          ..startError = MobileScannerErrorCode.permissionDenied;
        final asked = fakeCameraPermission(
          tester,
          answer: PermissionStatus.permanentlyDenied,
          couldAsk: couldAsk,
        );
        await openForCode(tester, essen);
        await _tapScan(tester);
        await tester.tap(find.text('Kamera erlauben'));
        await settleCamera(tester);
        expect(
          asked.where((call) => call == 'openAppSettings'),
          hasLength(couldAsk ? 0 : 1),
        );
        expect(
          find.text('Zum Scannen brauchen wir die Kamera.'),
          findsOneWidget,
        );
      },
    );
  }

  searchTest('K98: the camera does not start: the card says what to do', (
    tester,
  ) async {
    phone = FakeMobileScannerPlatform.install()
      ..startError = MobileScannerErrorCode.genericError;
    await openForCode(tester, essen);
    await _tapScan(tester);
    expect(
      find.text(
        'Die Kamera geht gerade nicht. Schließ sie und versuch es noch '
        'einmal.',
      ),
      findsOneWidget,
    );
    expect(find.text('Kamera erlauben'), findsNothing);
    phone.startError = null;
    await _closeCamera(tester);
    await _tapScan(tester);
    expect(phone.isRunning, isTrue);
  });
}
