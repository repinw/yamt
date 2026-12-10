import 'dart:typed_data';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/session_shutdown_controller.dart';
import 'package:yamt/features/household/application/household_scope_provider.dart';
import 'package:yamt/features/inventory/data/prepared_meal_image_picker.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'firestore_kitchen_utensil_repository.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_image_store.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_repository.dart';
import 'package:yamt/features/kitchen_utensils/data/kitchen_utensil_store.dart';
import 'package:yamt/features/kitchen_utensils/presentation/'
    'kitchen_utensils_page.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensil_cover.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_firebase_storage.dart';
import '../../../support/fake_prepared_meal_image_picker.dart';

const _householdId = 'household-1';

/// Fails the first [failures] download URL requests, like a cold start
/// before the auth or App Check token is ready.
class _FlakyStorage extends Fake implements FirebaseStorage {
  new(this._inner, {required this.failures});

  final FakeFirebaseStorage _inner;
  int failures;

  /// How often a download URL was requested.
  int downloadUrlCalls = 0;

  @override
  Reference ref([String? path]) => _FlakyReference(this, _inner.ref(path));
}

class _FlakyReference extends Fake implements Reference {
  new(this._storage, this._inner);

  final _FlakyStorage _storage;
  final Reference _inner;

  @override
  String get fullPath => _inner.fullPath;

  @override
  Future<String> getDownloadURL() async {
    _storage.downloadUrlCalls += 1;
    if (_storage.failures > 0) {
      _storage.failures -= 1;
      throw FirebaseException(plugin: 'storage', code: 'unauthenticated');
    }
    return await _inner.getDownloadURL();
  }
}

class _Setup {
  new({required this.firestore, required this.storage, required this.cipher});

  final FakeFirebaseFirestore firestore;
  final FakeFirebaseStorage storage;
  final PayloadCipher cipher;

  Future<Map<String, dynamic>> storedUtensil() async {
    final snapshot = await firestore
        .collection('households/$_householdId/kitchen_utensils')
        .get();
    final store = FirestoreKitchenUtensilStore(
      firestore: firestore,
      cipher: cipher,
    );
    final documents = await store.readAll(householdId: _householdId);
    expect(snapshot.docs, hasLength(1));
    return documents.single.data;
  }
}

Future<_Setup> _setup() async {
  return _Setup(
    firestore: FakeFirebaseFirestore(),
    storage: FakeFirebaseStorage(),
    cipher: PayloadCipher(await PayloadCipher.newDataKey()),
  );
}

Widget _harness(
  _Setup setup, {
  FirebaseStorage? storage,
  PreparedMealImagePicker? picker,
}) {
  final repository = FirestoreKitchenUtensilRepository(
    household: (
      householdId: _householdId,
      store: FirestoreKitchenUtensilStore(
        firestore: setup.firestore,
        cipher: setup.cipher,
      ),
    ),
    sessionShutdownSignal: SessionShutdownSignal(),
    imageStore: FirebaseKitchenUtensilImageStore(
      storage: storage ?? setup.storage,
    ),
    makeThumbnail: (bytes) async => Uint8List.fromList([...bytes, 0]),
  );
  final router = GoRouter(
    routes: [
      GoRoute(
        path: AppRoutes.root,
        builder: (context, state) => const KitchenUtensilsPage(),
      ),
    ],
  );
  final container = ProviderContainer(
    overrides: [
      householdDataOwnerUserIdProvider.overrideWith((ref) => 'owner-1'),
      kitchenUtensilRepositoryProvider.overrideWithValue(repository),
      preparedMealImagePickerProvider.overrideWithValue(
        picker ?? FakePreparedMealImagePicker(),
      ),
    ],
  );
  addTearDown(container.dispose);
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      locale: const Locale('en'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

Future<void> _addPotWithPhoto(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Add utensil'));
  await tester.pumpAndSettle();
  await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Pot');
  await tester.enterText(find.widgetWithText(TextField, 'Weight (g)'), '420');
  await tester.tap(find.text('Add photo'));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(FilledButton, 'Add'));
  await tester.pumpAndSettle();
}

String? _coverUrl(WidgetTester tester) {
  return tester
      .widget<KitchenUtensilCover>(find.byType(KitchenUtensilCover))
      .imageUrl;
}

Future<void> _seedPotWithImage(_Setup setup, {String? imagePath}) async {
  final store = FirestoreKitchenUtensilStore(
    firestore: setup.firestore,
    cipher: setup.cipher,
  );
  await store.upsert(
    householdId: _householdId,
    utensilId: 'pot-1',
    data: {
      'id': 'pot-1',
      'name': 'Pot',
      'weight_grams': 420,
      'image_storage_path': ?imagePath,
      'created_at': '2026-04-01T10:00:00.000Z',
      'updated_at': '2026-04-01T10:00:00.000Z',
    },
  );
}

void main() {
  testWidgets('a photo added with a new utensil is uploaded with its '
      'thumbnail to the household path, the photo path is stored in the '
      'document, and the list card and the edit sheet load the thumbnail', (
    tester,
  ) async {
    final setup = await _setup();
    final bytes = Uint8List.fromList([1, 2, 3]);

    await tester.pumpWidget(
      _harness(setup, picker: FakePreparedMealImagePicker(fileBytes: bytes)),
    );
    await tester.pumpAndSettle();
    await _addPotWithPhoto(tester);

    expect(setup.storage.uploads, hasLength(2));
    final uploadedPath = setup.storage.uploads.first;
    expect(
      uploadedPath,
      matches(
        RegExp(
          '^households/$_householdId/kitchen_utensils/[^/]+/images/'
          r'[^/]+\.jpg$',
        ),
      ),
    );
    expect(setup.storage.contents[uploadedPath], bytes);
    expect(setup.storage.contentTypes[uploadedPath], 'image/jpeg');

    final thumbnailPath = kitchenUtensilThumbnailStoragePath(uploadedPath);
    expect(
      thumbnailPath,
      uploadedPath.replaceFirst(RegExp(r'\.jpg$'), '_thumb.jpg'),
    );
    expect(setup.storage.uploads.last, thumbnailPath);
    expect(setup.storage.contents[thumbnailPath], [1, 2, 3, 0]);
    expect(setup.storage.contentTypes[thumbnailPath], 'image/jpeg');

    final stored = await tester.runAsync(setup.storedUtensil);
    expect(stored!['image_storage_path'], uploadedPath);
    expect(uploadedPath, contains('/kitchen_utensils/${stored['id']}/'));

    expect(_coverUrl(tester), 'https://example.test/$thumbnailPath');

    await tester.tap(find.byTooltip('Show menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    final sheetCover = tester
        .widgetList<KitchenUtensilCover>(find.byType(KitchenUtensilCover))
        .last;
    expect(sheetCover.imageUrl, 'https://example.test/$thumbnailPath');
  });

  testWidgets('a utensil saved before thumbnails shows its full photo', (
    tester,
  ) async {
    final setup = await _setup();
    const imagePath =
        'households/$_householdId/kitchen_utensils/pot-1/images/old.jpg';
    setup.storage.files.add(imagePath);
    await tester.runAsync(() => _seedPotWithImage(setup, imagePath: imagePath));

    await tester.pumpWidget(_harness(setup));
    await tester.pumpAndSettle();

    expect(_coverUrl(tester), 'https://example.test/$imagePath');
  });

  test('deleting a photo also deletes its thumbnail', () async {
    final setup = await _setup();
    const imagePath =
        'households/$_householdId/kitchen_utensils/pot-1/images/a.jpg';
    final thumbnailPath = kitchenUtensilThumbnailStoragePath(imagePath);
    setup.storage.files.addAll([imagePath, thumbnailPath]);
    final repository = FirestoreKitchenUtensilRepository(
      household: (
        householdId: _householdId,
        store: FirestoreKitchenUtensilStore(
          firestore: setup.firestore,
          cipher: setup.cipher,
        ),
      ),
      sessionShutdownSignal: SessionShutdownSignal(),
      imageStore: FirebaseKitchenUtensilImageStore(storage: setup.storage),
    );

    expect(await repository.deleteImage(imagePath), isTrue);

    expect(setup.storage.files, isEmpty);
  });

  test('a photo whose thumbnail cannot be made is not saved', () async {
    final setup = await _setup();
    final repository = FirestoreKitchenUtensilRepository(
      household: (
        householdId: _householdId,
        store: FirestoreKitchenUtensilStore(
          firestore: setup.firestore,
          cipher: setup.cipher,
        ),
      ),
      sessionShutdownSignal: SessionShutdownSignal(),
      imageStore: FirebaseKitchenUtensilImageStore(storage: setup.storage),
      makeThumbnail: (_) async => throw const FormatException('broken'),
    );

    final path = await repository.uploadImage(
      utensilId: 'pot-1',
      imageId: 'a',
      bytes: Uint8List.fromList([1, 2, 3]),
    );

    expect(path, isNull);
    expect(setup.storage.files, isEmpty);
  });

  testWidgets('a utensil without a photo shows its initial', (tester) async {
    final setup = await _setup();
    await tester.runAsync(() => _seedPotWithImage(setup));

    await tester.pumpWidget(_harness(setup));
    await tester.pumpAndSettle();

    expect(_coverUrl(tester), isNull);
    expect(
      find.descendant(
        of: find.byType(KitchenUtensilCover),
        matching: find.text('P'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a photo missing in storage falls back to the initial and is '
      'not asked for again', (tester) async {
    final setup = await _setup();
    await tester.runAsync(
      () => _seedPotWithImage(
        setup,
        imagePath:
            'households/$_householdId/kitchen_utensils/pot-1/images/gone.jpg',
      ),
    );

    final storage = _FlakyStorage(setup.storage, failures: 0);

    await tester.pumpWidget(_harness(setup, storage: storage));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // The thumbnail and then the full photo, each once.
    expect(storage.downloadUrlCalls, 2);
    expect(_coverUrl(tester), isNull);
    expect(
      find.descendant(
        of: find.byType(KitchenUtensilCover),
        matching: find.text('P'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a photo whose download URL fails once still shows on the '
      'open list once storage answers', (tester) async {
    final setup = await _setup();
    const imagePath =
        'households/$_householdId/kitchen_utensils/pot-1/images/a.jpg';
    setup.storage.files.add(imagePath);
    await tester.runAsync(() => _seedPotWithImage(setup, imagePath: imagePath));

    await tester.pumpWidget(
      _harness(setup, storage: _FlakyStorage(setup.storage, failures: 1)),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(_coverUrl(tester), 'https://example.test/$imagePath');
  });
}
