import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/session_shutdown_controller.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/features/household/application/household_scope_provider.dart';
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
    'kitchen_utensil_pot_placeholder.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_firebase_storage.dart';

const _householdId = 'household-1';

/// Storage that counts the download URL requests.
class _CountingStorage extends Fake implements FirebaseStorage {
  new(this._inner);

  final FakeFirebaseStorage _inner;

  /// How often a download URL was requested.
  int downloadUrlCalls = 0;

  @override
  Reference ref([String? path]) => _CountingReference(this, _inner.ref(path));
}

class _CountingReference extends Fake implements Reference {
  new(this._storage, this._inner);

  final _CountingStorage _storage;
  final Reference _inner;

  @override
  String get fullPath => _inner.fullPath;

  @override
  Future<String> getDownloadURL() async {
    _storage.downloadUrlCalls += 1;
    return await _inner.getDownloadURL();
  }
}

void main() {
  testWidgets('a photo missing in storage is asked for once, the thumbnail '
      'and then the full photo, and not again', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final firestore = FakeFirebaseFirestore();
    final cipher = PayloadCipher(await PayloadCipher.newDataKey());
    final store = FirestoreKitchenUtensilStore(
      firestore: firestore,
      cipher: cipher,
    );
    await tester.runAsync(
      () => store.upsert(
        householdId: _householdId,
        utensilId: 'pot-1',
        data: {
          'id': 'pot-1',
          'name': 'Pot',
          'weight_grams': 420,
          'image_storage_path':
              'households/$_householdId/kitchen_utensils/pot-1/images/'
              'gone.jpg',
          'created_at': '2026-04-01T10:00:00.000Z',
          'updated_at': '2026-04-01T10:00:00.000Z',
        },
      ),
    );
    final storage = _CountingStorage(FakeFirebaseStorage());
    final repository = FirestoreKitchenUtensilRepository(
      household: (householdId: _householdId, store: store),
      sessionShutdownSignal: SessionShutdownSignal(),
    );
    final photos = KitchenUtensilPhotoRepository(
      storage: storage,
      householdId: _householdId,
      userId: 'user-1',
      preferences: SharedPreferencesStore(),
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
        kitchenUtensilPhotoRepositoryProvider.overrideWithValue(photos),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          locale: const Locale('en'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(storage.downloadUrlCalls, 2);
    expect(find.byType(AppCachedNetworkImage), findsNothing);
    expect(find.byType(KitchenUtensilPotPlaceholder), findsOneWidget);
  });
}
