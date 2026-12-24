import 'dart:async';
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
import 'package:yamt/core/widgets/app_cached_network_image.dart';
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
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_firebase_storage.dart';
import '../../../helpers/fresh_image_caches_test_utils.dart';
import 'photo_http.dart';

const householdId = 'household-1';

/// The name of the utensil used by the harness.
const utensilName = 'Topf';

/// The key the pot icon of a tile or a photo area without a photo must carry
/// (U16, U12, U13). Asked from the builder.
const potIconKey = ValueKey<String>('kitchen_utensil_pot_icon');

/// The key of the square for the photo in the sheets "Utensil hinzufügen" and
/// "Utensil bearbeiten" (U18): the photo or the drawn pot stands in it, and
/// the x "Foto entfernen" on its top right corner. Asked from the builder.
const photoSquareKey = ValueKey<String>('kitchen_utensil_photo_square');

/// The key of the square of a tile: the photo or the drawn pot stands in it
/// (U16). Every tile carries one. Asked from the builder.
const tileSquareKey = ValueKey<String>('kitchen_utensil_tile_square');

const _red = (220, 30, 30);
const _green = (30, 200, 30);

/// Picker that hands out the bytes in [next], like the camera and the
/// gallery.
class ScriptedImagePicker implements PreparedMealImagePicker {
  /// Creates the picker.
  new([this.next]);

  /// The bytes the next pick returns.
  Uint8List? next;

  /// When set, a pick throws it, like a picker that fails.
  Exception? error;

  /// When set, a pick waits until it completes, like a photo that is still
  /// being prepared.
  Completer<void>? hold;

  /// How often the camera was opened.
  int cameraCalls = 0;

  /// How often the gallery was opened.
  int galleryCalls = 0;

  /// Whether the device has a camera; false for a tablet without one.
  bool hasCamera = true;

  @override
  bool get supportsCamera => hasCamera;

  @override
  Future<Uint8List?> pickFromCamera() async {
    cameraCalls++;
    await hold?.future;
    if (error case final error?) throw error;
    final bytes = next;
    return bytes == null ? null : Uint8List.fromList(bytes);
  }

  @override
  Future<Uint8List?> pickFromFile() async {
    galleryCalls++;
    await hold?.future;
    if (error case final error?) throw error;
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
  Future<void> seedUtensil({
    String? imagePath,
    String id = 'pot-1',
    String name = utensilName,
    int grams = 420,
  }) async {
    final store = FirestoreKitchenUtensilStore(
      firestore: firestore,
      cipher: cipher,
    );
    await store.upsert(
      householdId: householdId,
      utensilId: id,
      data: {
        'id': id,
        'name': name,
        'weight_grams': grams,
        'image_storage_path': ?imagePath,
        'created_at': '2026-04-01T10:00:00.000Z',
        'updated_at': '2026-04-01T10:00:00.000Z',
      },
    );
  }

  /// Puts an old 256 x 256 small picture next to the photo at [fullPath], as
  /// the app made it before 2026-12-23.
  void seedOldSmall(String fullPath) {
    final path = fullPath.replaceFirst(RegExp(r'\.jpg$'), '_thumb.jpg');
    final bytes = solidJpeg(256, 256, _red);
    fake.files.add(path);
    fake.contents[path] = bytes;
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
  // Photos load: the test client of flutter_test would answer 400.
  servePhotos();
  // The phone of the criteria: 411 x 891 dp (U20, U26).
  tester.view
    ..physicalSize = const Size(411, 891)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // The image cache of the covers asks the platform for a folder.
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (call) async => Directory.systemTemp.path,
  );
  // After the folder above: reading the old manager creates it.
  // No photo of an earlier test in the memory or on the disk (U14, U16, U21).
  useFreshImageCaches();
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

/// The app with "Utensilien" at the root and a blank page at `/away`.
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
  double textScale = 1,
  Widget Function()? rootBuilder,
  ThemeData? theme,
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
        builder: (context, state) =>
            rootBuilder?.call() ?? const KitchenUtensilsPage(),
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
        theme: theme,
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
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

/// How many photos on screen are loaded: network images that no longer show
/// the pot icon as their place holder.
int _loadedPhotos(WidgetTester tester) => find
    .byType(AppCachedNetworkImage)
    .evaluate()
    .where(
      (element) => find
          .descendant(
            of: find.byElementPredicate((e) => e == element),
            matching: potIcons(),
          )
          .evaluate()
          .isEmpty,
    )
    .length;

/// Waits until [count] photos on screen are loaded (no pot icon in them), so
/// that a slow machine does not leave a pot where the photo will be.
Future<void> photosShown(WidgetTester tester, int count) async {
  await settleUntil(tester, () => _loadedPhotos(tester) == count);
  expect(_loadedPhotos(tester), count, reason: '$count photos are loaded');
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
  double textScale = 1,
  Widget Function()? rootBuilder,
}) async {
  await tester.pumpWidget(const SizedBox());
  final app = buildApp(
    setup,
    makeThumbnail: makeThumbnail,
    textScale: textScale,
    rootBuilder: rootBuilder,
  );
  await tester.pumpWidget(app.widget);
  await settle(tester);
  return app;
}

/// Taps "Hinzufügen" on the page, so the sheet "Utensil hinzufügen" opens.
Future<void> openAddSheet(WidgetTester tester) async {
  expect(
    find.text('Hinzufügen'),
    findsWidgets,
    reason: 'the page has a button "Hinzufügen" (U15)',
  );
  await tester.tap(find.text('Hinzufügen').first);
  await settle(tester, seconds: 1);
}

/// Chooses [photo] from the gallery in the open sheet.
Future<void> pickFromGallery(
  WidgetTester tester,
  Setup setup,
  Uint8List photo,
) async {
  setup.picker.next = photo;
  expect(find.text('Galerie'), findsOneWidget, reason: 'the button "Galerie"');
  await tester.tap(find.text('Galerie'));
  await settle(tester, seconds: 1);
}

/// Takes [photo] with the camera in the open sheet.
Future<void> takePhoto(
  WidgetTester tester,
  Setup setup,
  Uint8List photo,
) async {
  setup.picker.next = photo;
  expect(find.text('Foto machen'), findsOneWidget, reason: '"Foto machen"');
  await tester.tap(find.text('Foto machen'));
  await settle(tester, seconds: 1);
}

/// Takes another photo [photo] from the gallery; "Galerie" stays where it was
/// (U18), no choice opens first.
Future<void> changePhoto(WidgetTester tester, Setup setup, Uint8List photo) =>
    pickFromGallery(tester, setup, photo);

/// The small x on the photo of the open sheet (U18).
Finder removeX() => find.byTooltip('Foto entfernen');

/// Removes the photo with the x on it, at once and without a question.
Future<void> removePhoto(WidgetTester tester) async {
  expect(removeX(), findsOneWidget, reason: 'the x "Foto entfernen" shows');
  await tester.tap(removeX());
  await settle(tester, seconds: 1);
}

/// Types the name into the open sheet.
Future<void> typeName(WidgetTester tester, String name) async {
  await tester.enterText(find.widgetWithText(TextField, 'Name'), name);
  await tester.pump();
}

/// Types the empty weight into the open sheet.
Future<void> typeWeight(WidgetTester tester, String grams) async {
  final field = find.widgetWithText(TextField, 'Gewicht, leer');
  expect(
    field,
    findsOneWidget,
    reason: 'the weight field reads "Gewicht, leer"',
  );
  await tester.enterText(field, grams);
  await tester.pump();
}

/// Taps the save button of the open add sheet.
Future<void> saveAdd(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(FilledButton, 'Hinzufügen').last);
  await settle(tester);
}

/// Adds the utensil [name] with [photo] (or none) in the sheet.
Future<void> addUtensil(
  WidgetTester tester,
  Setup setup, {
  Uint8List? photo,
  String name = utensilName,
  String grams = '420',
}) async {
  await openAddSheet(tester);
  if (name.isNotEmpty) await typeName(tester, name);
  await typeWeight(tester, grams);
  if (photo != null) await pickFromGallery(tester, setup, photo);
  await saveAdd(tester);
}

/// Opens "Utensil bearbeiten" with a tap on the tile named [name].
Future<void> openEditSheet(
  WidgetTester tester, {
  String name = utensilName,
}) async {
  await tester.tap(find.text(name).first);
  await settle(tester, seconds: 1);
}

/// The image URLs of all photos on screen, as the network image widgets
/// carry them (page first, then the sheet).
List<String> coverUrls(WidgetTester tester) {
  return [
    for (final image in tester.widgetList<AppCachedNetworkImage>(
      find.byType(AppCachedNetworkImage),
    ))
      image.imageUrl,
  ];
}

/// The one photo URL on screen; fails with [reason] when there is none.
String singleUrl(WidgetTester tester, String reason) {
  final urls = coverUrls(tester);
  expect(urls, hasLength(1), reason: reason);
  return urls.single;
}

/// The pot icons on screen.
Finder potIcons() => find.byKey(potIconKey);

/// The URL the storage fake hands out for [path].
String urlOf(String path) => 'https://example.test/$path';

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
