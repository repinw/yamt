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

// Acceptance tests for F1-F4 and F6 of lib/features/product_search_hub/
// CRITERIA.md. Only the device is faked: the document scanner's platform
// channel and the image picker (the normal camera).

const _scannerChannel = MethodChannel('cunning_document_scanner');

class _FakeUploads extends Fake implements PhotoUploadRepository;

/// The normal camera: answers every call with [answers] in order, or with
/// nothing (the user leaves the camera) when they run out.
class _FakeCamera extends Fake implements ImagePicker {
  new(this.answers);

  final List<String?> answers;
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
    final path = index < answers.length ? answers[index] : null;
    return path == null ? null : XFile(path);
  }
}

/// What the scanner does on one tap.
typedef _Scan = Future<Object?> Function();

late String _jpegPath;

Future<ProductPhotoRepository> _repository(ImagePicker camera) async =>
    ProductPhotoRepository(
      imagePicker: camera,
      storage: null,
      ownerId: 'user-1',
      templateClient: (_) async => '{"status":"ok","name":"Haferflocken zart"}',
      barcodeReader: (_) async => null,
      imageCache: storageImageCacheManager,
      uploads: _FakeUploads(),
    );

/// Answers the scanner with the next entry of the scans on each tap.
void _scannerDoes(List<_Scan> scans) {
  var taps = 0;
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_scannerChannel, (call) async {
        if (call.method == 'cleanCache') return null;
        if (call.method == 'scanDocuments') {
          final index = taps++;
          return await scans[index < scans.length ? index : scans.length - 1]();
        }
        throw MissingPluginException(call.method);
      });
}

_Scan _scanned(List<String> images) =>
    () async => {'images': images, 'pdf': null, 'discardedPages': 0};

/// The user leaves the scanner: the plugin answers with nothing.
Future<Object?> _cancel() async => null;

/// The scanner reports a failure.
Future<Object?> _fail() =>
    throw PlatformException(code: 'scan_failed', message: 'The scanner broke');

Future<void> _openEditor(
  WidgetTester tester,
  ProductPhotoRepository photos,
) async {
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
    overrides: [productPhotoRepositoryProvider.overrideWithValue(photos)],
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

/// Taps the "Vorderseite" tile and lets the work behind it finish, with real
/// time for the scanner, the photo clean-up and the grace of a lost answer.
Future<void> _tapFront(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(ManualProductPhotoSection.frontKey));
  await tester.tap(find.byKey(ManualProductPhotoSection.frontKey));
  for (var i = 0; i < 12; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 250)),
    );
    await tester.pump(const Duration(milliseconds: 500));
  }
}

final Finder _frontImage = find.descendant(
  of: find.byKey(ManualProductPhotoSection.frontKey),
  matching: find.byType(Image),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    final dir = Directory.systemTemp.createTempSync('front_photo_');
    _jpegPath = '${dir.path}/front.jpg';
    File(_jpegPath)
        .writeAsBytesSync(img.encodeJpg(img.Image(width: 16, height: 16)));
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
  }) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final cam = _FakeCamera(camera);
    _scannerDoes(scans);
    await _openEditor(tester, await _repository(cam));
    return cam;
  }

  testWidgets('F1 – a scanned front photo shows on its tile, with no message', (
    tester,
  ) async {
    await pump(tester, [
      _scanned([_jpegPath]),
    ]);
    expect(_frontImage, findsNothing);

    await _tapFront(tester);

    expect(_frontImage, findsOneWidget);
    expect(find.byType(AppSnackBarView), findsNothing);
  });

  testWidgets('F2 – a cancel stays silent, the tile is as before (empty)', (
    tester,
  ) async {
    final camera = await pump(tester, [_cancel]);

    await _tapFront(tester);

    expect(find.byType(AppSnackBarView), findsNothing);
    expect(_frontImage, findsNothing);
    expect(camera.calls, 0, reason: 'a cancel is not a lost scan');
  });

  testWidgets('F2 – a cancel keeps the earlier photo on the tile', (
    tester,
  ) async {
    await pump(tester, [
      _scanned([_jpegPath]),
      _cancel,
    ]);
    await _tapFront(tester);
    expect(_frontImage, findsOneWidget);

    await _tapFront(tester);

    expect(find.byType(AppSnackBarView), findsNothing);
    expect(_frontImage, findsOneWidget);
  });

  testWidgets('F3 – a scan that ends with no page opens the normal camera', (
    tester,
  ) async {
    final camera = await pump(
      tester,
      [_scanned(const [])],
      camera: [_jpegPath],
    );

    await _tapFront(tester);

    expect(camera.calls, 1);
    expect(_frontImage, findsOneWidget);
  });

  testWidgets('F4 – a scanner failure shows a message, tile as before', (
    tester,
  ) async {
    // The normal camera, should it open, hands back nothing here, so the
    // tile can only be as before.
    await pump(tester, [_fail]);

    await _tapFront(tester);

    expect(find.byType(AppSnackBarView), findsOneWidget);
    expect(_frontImage, findsNothing);
  });

  testWidgets('F4 – a scanner failure keeps the earlier photo on the tile', (
    tester,
  ) async {
    await pump(tester, [
      _scanned([_jpegPath]),
      _fail,
    ]);
    await _tapFront(tester);
    expect(_frontImage, findsOneWidget);

    await _tapFront(tester);

    expect(find.byType(AppSnackBarView), findsOneWidget);
    expect(_frontImage, findsOneWidget);
  });

  testWidgets('F6 – after a lost photo the next tap brings the photo', (
    tester,
  ) async {
    await pump(tester, [
      _fail,
      _scanned([_jpegPath]),
    ]);
    await _tapFront(tester);
    expect(_frontImage, findsNothing);

    await _tapFront(tester);

    expect(_frontImage, findsOneWidget);
  });

  testWidgets('F6 – after a lost photo the next tap is never silent', (
    tester,
  ) async {
    // The scanner keeps failing and the camera gives nothing: the second tap
    // must still say something.
    await pump(tester, [_fail, _fail]);
    await _tapFront(tester);
    final first = find.byType(AppSnackBarView);
    expect(first, findsOneWidget);
    // Let the first message go.
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    expect(find.byType(AppSnackBarView), findsNothing);

    await _tapFront(tester);

    expect(find.byType(AppSnackBarView), findsOneWidget);
  });
}
