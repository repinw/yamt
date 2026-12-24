import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/domain/user_profile.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_photo_repository.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_repository.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_repository_contract.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kitchen_utensils/presentation/'
    'kitchen_utensils_page.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/helpers/fake_kitchen_utensil_photo_repository.dart';
import '../../test/helpers/fake_signed_in_user.dart';

/// Serves a fixed list through a real asynchronous stream.
class _FakeRepository implements KitchenUtensilRepository {
  new(this._utensils);

  final List<KitchenUtensil> _utensils;

  @override
  Stream<List<KitchenUtensil>> watchAll() async* {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    yield _utensils;
  }

  @override
  Future<List<KitchenUtensil>> readAll() async => _utensils;

  @override
  Future<bool> save(KitchenUtensil utensil) async => true;

  @override
  Future<bool> update(
    String utensilId,
    KitchenUtensil Function(KitchenUtensil current) change,
  ) async => _utensils.any((utensil) => utensil.id == utensilId);

  @override
  Future<bool> delete(String utensilId) async => true;
}

/// Smoke test for the unified look: the page opens empty and with utensils
/// and throws nothing.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> openPage(
    WidgetTester tester,
    List<KitchenUtensil> utensils,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateChangesProvider.overrideWith(
            (ref) => Stream.value(FakeSignedInUser('user-1')),
          ),
          userProfileProvider.overrideWith(
            (ref) => Stream.value(
              const UserProfile(uid: 'user-1', householdId: 'owner-1'),
            ),
          ),
          kitchenUtensilRepositoryProvider.overrideWithValue(
            _FakeRepository(utensils),
          ),
          kitchenUtensilPhotoRepositoryProvider.overrideWithValue(
            FakeKitchenUtensilPhotoRepository(),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: KitchenUtensilsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the kitchen utensils page opens without utensils', (
    tester,
  ) async {
    await openPage(tester, const []);

    expect(find.byType(KitchenUtensilsPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the kitchen utensils page opens with a utensil', (tester) async {
    final now = DateTime(2026, 12, 6);
    await openPage(tester, [
      KitchenUtensil(
        id: 'pot',
        name: 'Pot',
        weightGrams: 850,
        createdAt: now,
        updatedAt: now,
      ),
    ]);

    expect(find.text('Pot'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the add sheet and the edit sheet open without an error', (
    tester,
  ) async {
    final now = DateTime(2026, 12, 6);
    await openPage(tester, [
      KitchenUtensil(
        id: 'pot',
        name: 'Pot',
        weightGrams: 850,
        createdAt: now,
        updatedAt: now,
      ),
    ]);
    final l10n = AppLocalizations.of(
      tester.element(find.byType(KitchenUtensilsPage)),
    )!;

    await tester.tap(find.text(l10n.kitchenUtensilAddShort).first);
    await tester.pumpAndSettle();
    expect(find.text(l10n.kitchenUtensilAddTitle), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pot'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.kitchenUtensilEditTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
