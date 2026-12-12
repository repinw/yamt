import 'dart:io';
import 'dart:math' as math;

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/session_shutdown_controller.dart';
import 'package:yamt/features/household/application/household_scope_provider.dart';
import 'package:yamt/features/inventory/data/prepared_meal_image_picker.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'firestore_kitchen_utensil_repository.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_photo_repository.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_repository.dart';
import 'package:yamt/features/kitchen_utensils/data/kitchen_utensil_store.dart';
import 'package:yamt/features/kitchen_utensils/presentation/'
    'kitchen_utensils_page.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensil_cover.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_firebase_storage.dart';

const householdId = 'household-1';

/// The initial of the utensil name used by the harness.
const utensilName = 'Topf';
const utensilInitial = 'T';

const _red = (220, 30, 30);
const _green = (30, 200, 30);

/// Picker that hands out the bytes in [next], like the file chooser.
class ScriptedImagePicker implements PreparedMealImagePicker {
  /// Creates the picker.
  new([this.next]);

  /// The bytes the next pick returns.
  Uint8List? next;

  @override
  bool get supportsCamera => false;

  @override
  Future<Uint8List?> pickFromCamera() async => null;

  @override
  Future<Uint8List?> pickFromFile() async {
    final bytes = next;
    return bytes == null ? null : Uint8List.fromList(bytes);
  }
}

/// Storage in front of [FakeFirebaseStorage] that can go offline, or accept
/// only some uploads, like a bad network.
class AcceptanceStorage extends Fake implements FirebaseStorage {
  /// Creates the storage in front of [inner].
  new(this.inner);

  /// The fake that holds the files.
  final FakeFirebaseStorage inner;

  /// Whether download URL requests fail like without network.
  bool offline = false;

  /// When set, only uploads of exactly these bytes work; others fail.
  Uint8List? onlyUploadBytes;

  @override
  Reference ref([String? path]) => _Ref(this, inner.ref(path));
}

class _Ref extends Fake implements Reference {
  new(this._storage, this._inner);

  final AcceptanceStorage _storage;
  final Reference _inner;

  @override
  String get fullPath => _inner.fullPath;

  @override
  Future<String> getDownloadURL() async {
    if (_storage.offline) {
      throw FirebaseException(plugin: 'storage', code: 'unavailable');
    }
    return await _inner.getDownloadURL();
  }

  @override
  UploadTask putData(Uint8List data, [SettableMetadata? metadata]) {
    final only = _storage.onlyUploadBytes;
    if (only != null && !listEquals(only, data)) {
      throw FirebaseException(plugin: 'storage', code: 'unavailable');
    }
    return _inner.putData(data, metadata);
  }

  @override
  Future<void> delete() => _inner.delete();

  @override
  Future<FullMetadata> getMetadata() => _inner.getMetadata();

  @override
  Future<Uint8List?> getData([int maxSize = 10485760]) =>
      _inner.getData(maxSize);

  @override
  Future<ListResult> listAll() => _inner.listAll();
}

/// Firestore, Storage, and the picker of one test.
class Setup {
  /// Creates the setup.
  new({
    required this.firestore,
    required this.fake,
    required this.cipher,
    required this.picker,
  }) : storage = AcceptanceStorage(fake);

  final FakeFirebaseFirestore firestore;

  /// The fake that holds the stored files.
  final FakeFirebaseStorage fake;

  /// The storage the app talks to.
  final AcceptanceStorage storage;
  final PayloadCipher cipher;
  final ScriptedImagePicker picker;

  /// The stored utensil documents, decrypted.
  Future<List<Map<String, dynamic>>> storedUtensils() async {
    final store = FirestoreKitchenUtensilStore(
      firestore: firestore,
      cipher: cipher,
    );
    final documents = await store.readAll(householdId: householdId);
    return [for (final document in documents) document.data];
  }

  /// Puts a utensil document into Firestore like an earlier app version did.
  Future<void> seedUtensil({String? imagePath, String id = 'pot-1'}) async {
    final store = FirestoreKitchenUtensilStore(
      firestore: firestore,
      cipher: cipher,
    );
    await store.upsert(
      householdId: householdId,
      utensilId: id,
      data: {
        'id': id,
        'name': utensilName,
        'weight_grams': 420,
        'image_storage_path': ?imagePath,
        'created_at': '2026-04-01T10:00:00.000Z',
        'updated_at': '2026-04-01T10:00:00.000Z',
      },
    );
  }

  /// Puts a photo into storage, as saved before small pictures existed.
  String seedPhoto(Uint8List bytes, {String id = 'pot-1'}) {
    final path = 'households/$householdId/kitchen_utensils/$id/images/old.jpg';
    fake.files.add(path);
    fake.contents[path] = bytes;
    return path;
  }

  /// The full path of the stored file with exactly these [bytes].
  String? pathOfBytes(Uint8List bytes) {
    for (final entry in fake.contents.entries) {
      if (listEquals(entry.value, bytes)) return entry.key;
    }
    return null;
  }

  /// The stored files in the same folder as [path], except [path].
  List<String> besides(String path) {
    final folder = path.substring(0, path.lastIndexOf('/') + 1);
    return [
      for (final file in fake.files)
        if (file != path && file.startsWith(folder)) file,
    ];
  }
}

/// Creates the setup with empty Firestore and Storage.
Future<Setup> createSetup(WidgetTester tester) async {
  // The device memory of image URLs; it lives on across a simulated restart
  // inside one test and starts empty in the next.
  SharedPreferences.setMockInitialValues({});
  // The image cache of the covers asks the platform for a folder.
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (call) async => Directory.systemTemp.path,
  );
  // The image cache schedules a clean-up timer; let it run out.
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 11));
  });
  return Setup(
    firestore: FakeFirebaseFirestore(),
    fake: FakeFirebaseStorage(),
    cipher: PayloadCipher(await PayloadCipher.newDataKey()),
    picker: ScriptedImagePicker(),
  );
}

/// The app with "Küchenutensilien" at the root and a blank page at `/away`.
class App {
  /// Creates the app.
  new(this.widget, this.router);

  /// The widget to pump.
  final Widget widget;

  /// The router of the app.
  final GoRouter router;
}

/// Builds a fresh app (empty provider state) on the stores of [setup].
App buildApp(
  Setup setup, {
  Future<Uint8List> Function(Uint8List)? makeThumbnail,
}) {
  final store = FirestoreKitchenUtensilStore(
    firestore: setup.firestore,
    cipher: setup.cipher,
  );
  final household = (householdId: householdId, store: store);
  final repository = FirestoreKitchenUtensilRepository(
    household: household,
    sessionShutdownSignal: SessionShutdownSignal(),
  );
  final photos = makeThumbnail == null
      ? KitchenUtensilPhotoRepository(
          storage: setup.storage,
          householdId: householdId,
          userId: 'user-1',
          preferences: SharedPreferencesStore(),
        )
      : KitchenUtensilPhotoRepository(
          storage: setup.storage,
          householdId: householdId,
          userId: 'user-1',
          preferences: SharedPreferencesStore(),
          makeThumbnail: makeThumbnail,
        );
  final router = GoRouter(
    routes: [
      GoRoute(
        path: AppRoutes.root,
        builder: (context, state) => const KitchenUtensilsPage(),
      ),
      GoRoute(
        path: '/away',
        builder: (context, state) => const Scaffold(body: Text('away')),
      ),
    ],
  );
  final container = ProviderContainer(
    overrides: [
      householdDataOwnerUserIdProvider.overrideWith((ref) => 'owner-1'),
      kitchenUtensilRepositoryProvider.overrideWithValue(repository),
      kitchenUtensilPhotoRepositoryProvider.overrideWithValue(photos),
      preparedMealImagePickerProvider.overrideWithValue(setup.picker),
    ],
  );
  addTearDown(container.dispose);
  return App(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
    router,
  );
}

/// Lets real asynchronous work (isolates, image codecs) and the frames
/// after it run for about [seconds] of app time.
Future<void> settle(WidgetTester tester, {int seconds = 3}) async {
  for (var i = 0; i < seconds * 10; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Keeps settling until [done] holds, for at most [maxSeconds] of real time.
///
/// Image work runs in isolates and its speed depends on the machine, so the
/// tests wait for the result instead of for a fixed time.
Future<void> settleUntil(
  WidgetTester tester,
  bool Function() done, {
  int maxSeconds = 10,
}) async {
  final watch = Stopwatch()..start();
  while (!done() && watch.elapsed < Duration(seconds: maxSeconds)) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Waits until a small picture is stored next to the photo with [photo].
Future<void> settleUntilSmallPicture(
  WidgetTester tester,
  Setup setup,
  Uint8List photo,
) {
  return settleUntil(tester, () {
    final full = setup.pathOfBytes(photo);
    return full != null && setup.besides(full).isNotEmpty;
  });
}

/// Opens the page on a fresh app.
Future<App> openPage(
  WidgetTester tester,
  Setup setup, {
  Future<Uint8List> Function(Uint8List)? makeThumbnail,
}) async {
  await tester.pumpWidget(const SizedBox());
  final app = buildApp(setup, makeThumbnail: makeThumbnail);
  await tester.pumpWidget(app.widget);
  await settle(tester);
  return app;
}

/// Adds the utensil [utensilName] with [photo] (or none) in the sheet.
Future<void> addUtensil(
  WidgetTester tester,
  Setup setup, {
  Uint8List? photo,
}) async {
  await tester.tap(find.byTooltip('Utensil hinzufügen'));
  await settle(tester, seconds: 1);
  await tester.enterText(find.widgetWithText(TextField, 'Name'), utensilName);
  await tester.enterText(find.widgetWithText(TextField, 'Gewicht (g)'), '420');
  if (photo != null) {
    setup.picker.next = photo;
    await tester.tap(find.text('Foto hinzufügen'));
    await settle(tester, seconds: 1);
  }
  await tester.tap(find.widgetWithText(FilledButton, 'Hinzufügen'));
  await settle(tester);
}

/// Opens "Utensil bearbeiten" from the card menu.
Future<void> openEditSheet(WidgetTester tester) async {
  await tester.tap(
    find.byWidgetPredicate((widget) => widget is PopupMenuButton).first,
  );
  await settle(tester, seconds: 1);
  await tester.tap(find.text('Bearbeiten'));
  await settle(tester, seconds: 1);
}

/// The image URLs of all covers on screen (list card first, then the sheet).
List<String?> coverUrls(WidgetTester tester) {
  return [
    for (final cover in tester.widgetList<KitchenUtensilCover>(
      find.byType(KitchenUtensilCover),
    ))
      cover.imageUrl,
  ];
}

/// The URL the storage fake hands out for [path].
String urlOf(String path) => 'https://example.test/$path';

/// Whether a cover shows the first letter of the utensil name.
Finder initialOnCover() {
  return find.descendant(
    of: find.byType(KitchenUtensilCover),
    matching: find.text(utensilInitial),
  );
}

/// A solid-colour JPEG.
Uint8List solidJpeg(int width, int height, (int, int, int) color) {
  final photo = img.Image(width: width, height: height);
  img.fill(photo, color: img.ColorRgb8(color.$1, color.$2, color.$3));
  return Uint8List.fromList(img.encodeJpg(photo, quality: 92));
}

/// A red photo.
Uint8List redJpeg([int width = 400, int height = 300]) =>
    solidJpeg(width, height, _red);

/// A blue photo.
Uint8List blueJpeg([int width = 400, int height = 300]) =>
    solidJpeg(width, height, (30, 30, 220));

/// A photo with a green middle square, red margins, and a red marker in the
/// top-left corner of the photo.
Uint8List markedJpeg(int width, int height) {
  final photo = img.Image(width: width, height: height);
  final side = math.min(width, height);
  img.fill(photo, color: img.ColorRgb8(_red.$1, _red.$2, _red.$3));
  final x0 = (width - side) ~/ 2;
  final y0 = (height - side) ~/ 2;
  img.fillRect(
    photo,
    x1: x0,
    y1: y0,
    x2: x0 + side - 1,
    y2: y0 + side - 1,
    color: img.ColorRgb8(_green.$1, _green.$2, _green.$3),
  );
  final marker = (side * 0.15).floor();
  img.fillRect(
    photo,
    x1: 0,
    y1: 0,
    x2: marker - 1,
    y2: marker - 1,
    color: img.ColorRgb8(_red.$1, _red.$2, _red.$3),
  );
  return Uint8List.fromList(img.encodeJpg(photo, quality: 92));
}

/// Decodes a stored picture, or null when it is no image.
img.Image? decodePicture(Uint8List? bytes) {
  if (bytes == null) return null;
  return img.decodeImage(bytes);
}

/// Whether the pixel is mostly red, green, or blue.
String dominantColor(img.Image image, int x, int y) {
  final pixel = image.getPixel(x, y);
  final r = pixel.r.toInt();
  final g = pixel.g.toInt();
  final b = pixel.b.toInt();
  if (r > g + 60 && r > b + 60) return 'red';
  if (g > r + 60 && g > b + 60) return 'green';
  if (b > r + 60 && b > g + 60) return 'blue';
  return 'other($r,$g,$b)';
}
