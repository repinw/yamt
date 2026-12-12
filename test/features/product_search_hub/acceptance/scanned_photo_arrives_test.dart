import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/data/storage_image_cache.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/app_snack_bar_view.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_nutrition/data/'
    'nutrition_label_ocr_repository.dart';
import 'package:yamt/features/product_nutrition/domain/'
    'nutrition_label_ocr_models.dart';
import 'package:yamt/features/product_search_hub/data/'
    'photo_upload_repository.dart';
import 'package:yamt/features/product_search_hub/data/'
    'product_photo_repository.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_models.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_form/manual_product_photo_section.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_page_route.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'manual_product_search_route_args.dart';
import 'package:yamt/l10n/app_localizations.dart';

// Acceptance tests for F1-F4, F6 and F8 of lib/features/product_search_hub/
// CRITERIA.md, for the tiles "Vorderseite" and "Nährwerte". Only the device
// is faked: the document scanner's platform channel, the image picker (the
// normal camera), the AI calls and the upload queue.

const _scannerChannel = MethodChannel('cunning_document_scanner');

class _FakeUploads extends Fake implements PhotoUploadRepository;

/// The AI reading of a nutrition table: always succeeds, after [gate].
class _FakeOcr extends Fake implements NutritionLabelOcrRepository {
  new(this.gate);

  final Completer<void>? gate;

  @override
  Future<NutritionLabelOcrResult> readNutritionLabel({
    required Uint8List imageBytes,
    required String mimeType,
    required String barcode,
  }) async {
    await gate?.future;
    return const NutritionLabelOcrResult.succeeded(
      draft: NutritionLabelOcrDraft(
        barcode: '',
        per100Kj: 1556,
        per100Kcal: 372,
        per100Fat: 7,
        per100SaturatedFat: 1.3,
        per100Carbs: 58.7,
        per100Sugar: 0.7,
        per100Protein: 13.5,
        per100Salt: 0.01,
      ),
    );
  }
}

/// The normal camera: answers its calls with [answers] in order, or with
/// nothing (the user closes the camera) when they run out. With a [gate] it
/// answers only after the gate opens.
class _FakeCamera extends Fake implements ImagePicker {
  new(this.answers, {this.gate});

  final List<String?> answers;
  final Completer<void>? gate;
  int calls = 0;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    final index = calls++;
    await gate?.future;
    final path = index < answers.length ? answers[index] : null;
    return path == null ? null : XFile(path);
  }
}

/// What the scanner does on one tap.
typedef _Scan = Future<Object?> Function();

late String _jpegPath;

/// A second, differently sized photo, to tell two photos apart.
late String _retryJpegPath;

/// The scanner taps seen so far.
int _scannerTaps = 0;

/// Whether a scan that never answers is pending.
bool _scannerStuck = false;

/// The scanner never answers (the app came back and no result arrived).
Future<Object?> _never() => Completer<Object?>().future;

ProductPhotoRepository _repository(
  ImagePicker camera, {
  Completer<void>? frontGate,
}) => ProductPhotoRepository(
  imagePicker: camera,
  storage: null,
  ownerId: 'user-1',
  templateClient: (_) async {
    await frontGate?.future;
    return '{"status":"ok","name":"Haferflocken zart"}';
  },
  barcodeReader: (_) async => null,
  imageCache: storageImageCacheManager,
  uploads: _FakeUploads(),
);

/// Answers the scanner with the next entry of [scans] on each tap; the last
/// entry repeats.
void _scannerDoes(List<_Scan> scans) {
  _scannerTaps = 0;
  _scannerStuck = false;
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_scannerChannel, (call) async {
        if (call.method == 'cleanCache') return null;
        if (call.method == 'scanDocuments') {
          final index = _scannerTaps++;
          // Like the real plugin: while the first scan has not answered,
          // every other call is refused.
          if (_scannerStuck) {
            throw PlatformException(
              code: 'ALREADY_ACTIVE',
              message: 'A scan is already active',
            );
          }
          if (index < scans.length && identical(scans[index], _never)) {
            _scannerStuck = true;
          }
          return await scans[index < scans.length ? index : scans.length - 1]();
        }
        throw MissingPluginException(call.method);
      });
}

_Scan _scanned(List<String> images, {Completer<void>? gate}) => () async {
  await gate?.future;
  return {'images': images, 'pdf': null, 'discardedPages': 0};
};

/// The user leaves the scanner: the plugin answers with nothing.
Future<Object?> _cancel() async => null;

/// The scanner reports a failure.
Future<Object?> _fail() =>
    throw PlatformException(code: 'scan_failed', message: 'The scanner broke');

Future<void> _openEditor(
  WidgetTester tester,
  ProductPhotoRepository photos, {
  Completer<void>? ocrGate,
}) async {
  final config = InventoryReceiptManualProductConfig(
    item: InventoryItem.create(
      id: 'item-1',
      name: '',
      entryDate: DateTime.parse('2026-10-10T10:00:00Z'),
      storeName: 'Rewe',
      quantity: 1,
    ),
  );
  final router = GoRouter(
    routes: [
      GoRoute(
        path: AppRoutes.root,
        builder: (context, state) => Scaffold(
          body: FilledButton(
            key: const Key('open_editor'),
            onPressed: () => pushManualProductSearchPage<Object?>(
              context: context,
              args: ManualProductSearchRouteArgs.editor(
                config: config,
                showEatImmediatelyOption: false,
                initialAction:
                    InventoryReceiptManualProductAction.addToInventory,
                showActionSelector: false,
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.productSearchChildFlow,
        redirect: redirectInvalidManualProductSearchRoute,
        pageBuilder: buildManualProductSearchRoutePage,
      ),
    ],
  );
  addTearDown(router.dispose);
  final container = ProviderContainer(
    overrides: [
      productPhotoRepositoryProvider.overrideWithValue(photos),
      nutritionLabelOcrRepositoryProvider.overrideWithValue(_FakeOcr(ocrGate)),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        locale: const Locale('de'),
        routerConfig: router,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('open_editor')));
  await tester.pumpAndSettle();
}

/// Lets the work behind a tap run, with real time for the scanner, the photo
/// clean-up and the grace of a lost answer.
Future<void> _settle(WidgetTester tester, {int rounds = 12}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 250)),
    );
    await tester.pump(const Duration(milliseconds: 500));
  }
}

Future<void> _tap(WidgetTester tester, Key tile, {int rounds = 12}) async {
  await tester.ensureVisible(find.byKey(tile));
  await tester.tap(find.byKey(tile));
  await _settle(tester, rounds: rounds);
}

/// Closes the editor page.
Future<void> _leaveEditor(WidgetTester tester, Key tile) async {
  Navigator.of(tester.element(find.byKey(tile))).pop();
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

/// The cook leaves the app (the scanner opens over it) and comes back.
Future<void> _leaveAndReturn(WidgetTester tester) async {
  final binding = TestWidgetsFlutterBinding.instance;
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    binding.handleAppLifecycleStateChanged(state);
    await tester.pump();
  }
}

/// The bytes of the photo on the tile.
Uint8List _shownBytes(WidgetTester tester, Key tile) =>
    (tester.widget<Image>(_image(tile)).image as MemoryImage).bytes;

Finder _image(Key tile) =>
    find.descendant(of: find.byKey(tile), matching: find.byType(Image));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    final dir = Directory.systemTemp.createTempSync('front_photo_');
    _jpegPath = '${dir.path}/front.jpg';
    File(_jpegPath)
        .writeAsBytesSync(img.encodeJpg(img.Image(width: 16, height: 16)));
    _retryJpegPath = '${dir.path}/retry.jpg';
    File(_retryJpegPath)
        .writeAsBytesSync(img.encodeJpg(img.Image(width: 40, height: 24)));
  });

  setUp(() {
    // The image cache of the repository wants a folder.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => Directory.systemTemp.path,
        );
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_scannerChannel, null);
  });

  Future<_FakeCamera> pump(
    WidgetTester tester,
    List<_Scan> scans, {
    List<String?> camera = const [],
    Completer<void>? cameraGate,
    Completer<void>? aiGate,
  }) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final cam = _FakeCamera(camera, gate: cameraGate);
    _scannerDoes(scans);
    await _openEditor(
      tester,
      _repository(cam, frontGate: aiGate),
      ocrGate: aiGate,
    );
    return cam;
  }

  final tiles = <String, Key>{
    'Vorderseite': ManualProductPhotoSection.frontKey,
    'Nährwerte': ManualProductPhotoSection.nutritionTableKey,
  };

  for (final MapEntry(key: name, value: tile) in tiles.entries) {
    testWidgets('F1 – a scanned photo shows on the $name tile, no message', (
      tester,
    ) async {
      await pump(tester, [
        _scanned([_jpegPath]),
      ]);
      expect(_image(tile), findsNothing);

      await _tap(tester, tile);

      expect(_image(tile), findsOneWidget);
      expect(find.byType(AppSnackBarView), findsNothing);
    });

    testWidgets('F2 – a cancel stays silent, $name tile empty as before', (
      tester,
    ) async {
      final camera = await pump(tester, [_cancel]);

      await _tap(tester, tile);

      expect(find.byType(AppSnackBarView), findsNothing);
      expect(_image(tile), findsNothing);
      expect(camera.calls, 0, reason: 'a cancel is not a lost scan');
    });

    testWidgets('F2 – a cancel keeps the earlier photo on the $name tile', (
      tester,
    ) async {
      await pump(tester, [
        _scanned([_jpegPath]),
        _cancel,
      ]);
      await _tap(tester, tile);
      expect(_image(tile), findsOneWidget);

      await _tap(tester, tile);

      expect(find.byType(AppSnackBarView), findsNothing);
      expect(_image(tile), findsOneWidget);
    });

    testWidgets('F2 – closing the fallback camera without a photo is silent '
        '($name)', (tester) async {
      final camera = await pump(tester, [_scanned(const [])]);

      await _tap(tester, tile);

      expect(camera.calls, 1, reason: 'the normal camera opened');
      expect(find.byType(AppSnackBarView), findsNothing);
      expect(_image(tile), findsNothing);
    });

    testWidgets('F3 – a scan with no page opens the camera, its photo shows '
        'on the $name tile', (tester) async {
      final camera = await pump(
        tester,
        [_scanned(const [])],
        camera: [_jpegPath],
      );

      await _tap(tester, tile);

      expect(camera.calls, 1);
      expect(_image(tile), findsOneWidget);
    });

    testWidgets('F4 – a scanner failure opens the camera, its photo shows on '
        'the $name tile', (tester) async {
      final camera = await pump(tester, [_fail], camera: [_jpegPath]);

      await _tap(tester, tile);

      expect(camera.calls, 1);
      expect(_image(tile), findsOneWidget);
    });

    testWidgets('F6 – after a failure and a closed camera the next tap is not '
        'silent ($name)', (tester) async {
      await pump(tester, [
        _fail,
        _scanned([_jpegPath]),
      ]);
      await _tap(tester, tile);
      expect(_image(tile), findsNothing);

      await _tap(tester, tile);

      expect(_scannerTaps, 2, reason: 'the second tap opened the scanner');
      expect(_image(tile), findsOneWidget);
    });

    testWidgets('F8 – a scan that answers after I left the editor shows a '
        'message ($name)', (tester) async {
      final gate = Completer<void>();
      await pump(tester, [
        _scanned([_jpegPath], gate: gate),
      ]);
      await tester.ensureVisible(find.byKey(tile));
      await tester.tap(find.byKey(tile));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      expect(_scannerTaps, 1, reason: 'the scanner is busy');

      await _leaveEditor(tester, tile);
      gate.complete();
      await _settle(tester);

      expect(find.byType(AppSnackBarView), findsOneWidget);
    });

    testWidgets('F8 – a camera photo that comes after I left the editor shows '
        'a message ($name)', (tester) async {
      final gate = Completer<void>();
      final camera = await pump(
        tester,
        [_scanned(const [])],
        camera: [_jpegPath],
        cameraGate: gate,
      );
      await tester.ensureVisible(find.byKey(tile));
      await tester.tap(find.byKey(tile));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 400)),
      );
      expect(camera.calls, 1, reason: 'the camera is busy');

      await _leaveEditor(tester, tile);
      gate.complete();
      await _settle(tester);

      expect(find.byType(AppSnackBarView), findsOneWidget);
    });

    testWidgets('F5 – a scanner that gives no answer shows a message, the '
        'camera stays closed ($name)', (tester) async {
      final camera = await pump(tester, [_never], camera: [_jpegPath]);
      await tester.ensureVisible(find.byKey(tile));
      await tester.tap(find.byKey(tile));
      await tester.pump();
      await _leaveAndReturn(tester);

      await _settle(tester, rounds: 14);

      expect(find.byType(AppSnackBarView), findsOneWidget);
      expect(camera.calls, 0, reason: 'the camera must not open by itself');
      expect(_image(tile), findsNothing);
    });

    testWidgets('F6 – after a lost answer the next tap opens the camera and '
        'its photo shows ($name)', (tester) async {
      final camera = await pump(tester, [_never], camera: [_jpegPath]);
      await tester.ensureVisible(find.byKey(tile));
      await tester.tap(find.byKey(tile));
      await tester.pump();
      await _leaveAndReturn(tester);
      await _settle(tester, rounds: 14);
      expect(camera.calls, 0);

      await _tap(tester, tile);

      expect(camera.calls, 1, reason: 'the normal camera opened');
      expect(_image(tile), findsOneWidget);
    });

    testWidgets('F6 – after a lost answer the next tap opens the camera, '
        'closing it is silent ($name)', (tester) async {
      final camera = await pump(tester, [_never]);
      await tester.ensureVisible(find.byKey(tile));
      await tester.tap(find.byKey(tile));
      await tester.pump();
      await _leaveAndReturn(tester);
      await _settle(tester, rounds: 14);
      // Let the lost-answer message go before the next tap.
      await tester.pump(const Duration(seconds: 30));
      await tester.pumpAndSettle();
      expect(find.byType(AppSnackBarView), findsNothing);

      await _tap(tester, tile);

      expect(camera.calls, 1, reason: 'the normal camera opened');
      expect(find.byType(AppSnackBarView), findsNothing);
      expect(_image(tile), findsNothing);
    });

    testWidgets('F9 – a late scan after the lost message shows on the $name '
        'tile', (tester) async {
      final late = Completer<void>();
      await pump(tester, [
        _scanned([_jpegPath], gate: late),
      ]);
      await tester.ensureVisible(find.byKey(tile));
      await tester.tap(find.byKey(tile));
      await tester.pump();
      await _leaveAndReturn(tester);
      await _settle(tester, rounds: 14);
      expect(
        find.byType(AppSnackBarView),
        findsOneWidget,
        reason: 'the lost message showed first',
      );
      expect(_image(tile), findsNothing);

      late.complete();
      await _settle(tester);

      expect(_image(tile), findsOneWidget);
    });

    testWidgets('F9/F8 – a late scan after I left the editor shows a message '
        '($name)', (tester) async {
      final late = Completer<void>();
      await pump(tester, [
        _scanned([_jpegPath], gate: late),
      ]);
      await tester.ensureVisible(find.byKey(tile));
      await tester.tap(find.byKey(tile));
      await tester.pump();
      await _leaveAndReturn(tester);
      await _settle(tester, rounds: 14);
      // Let the lost message go, so that a message below is a new one.
      await tester.pump(const Duration(seconds: 30));
      await tester.pumpAndSettle();
      expect(find.byType(AppSnackBarView), findsNothing);

      await _leaveEditor(tester, tile);
      late.complete();
      await _settle(tester);

      expect(find.byType(AppSnackBarView), findsOneWidget);
    });

    testWidgets('F10 – a late scan while a retry photo is being read is not '
        'used, a message shows ($name)', (tester) async {
      final late = Completer<void>();
      final ai = Completer<void>();
      await pump(tester, [
        _scanned([_jpegPath], gate: late),
        _scanned([_retryJpegPath]),
      ], aiGate: ai);
      // The first scan answers too slowly: the lost message shows.
      await tester.ensureVisible(find.byKey(tile));
      await tester.tap(find.byKey(tile));
      await tester.pump();
      await _leaveAndReturn(tester);
      await _settle(tester, rounds: 14);
      expect(find.byType(AppSnackBarView), findsOneWidget);
      await tester.pump(const Duration(seconds: 30));
      await tester.pumpAndSettle();
      expect(find.byType(AppSnackBarView), findsNothing);
      // The cook taps again; the retry photo is on the tile and being read.
      await _tap(tester, tile, rounds: 6);
      expect(_image(tile), findsOneWidget);
      final retryBytes = _shownBytes(tester, tile);

      late.complete();
      await _settle(tester, rounds: 6);

      expect(
        find.byType(AppSnackBarView),
        findsOneWidget,
        reason: 'the late photo is not used, and the cook is told',
      );
      expect(_shownBytes(tester, tile), retryBytes);

      ai.complete();
      await _settle(tester, rounds: 6);

      expect(_shownBytes(tester, tile), retryBytes);
      if (tile == ManualProductPhotoSection.frontKey) {
        expect(
          find.text('Haferflocken zart'),
          findsWidgets,
          reason: 'the reading of the retry photo carried on',
        );
      }
    });
  }
}
