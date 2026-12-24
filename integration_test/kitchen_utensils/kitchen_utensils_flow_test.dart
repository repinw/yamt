import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/app_confirm_dialog.dart';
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

/// Keeps the utensils in memory and streams every change asynchronously, like
/// Firestore.
class _MemoryRepository implements KitchenUtensilRepository {
  final _changes = StreamController<List<KitchenUtensil>>.broadcast();
  var _utensils = <KitchenUtensil>[];

  @override
  Stream<List<KitchenUtensil>> watchAll() async* {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    yield List.of(_utensils);
    yield* _changes.stream;
  }

  @override
  Future<List<KitchenUtensil>> readAll() async => List.of(_utensils);

  @override
  Future<bool> save(KitchenUtensil utensil) async {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    _utensils = [
      for (final stored in _utensils)
        if (stored.id != utensil.id) stored,
      utensil,
    ];
    _changes.add(List.of(_utensils));
    return true;
  }

  @override
  Future<bool> update(
    String utensilId,
    KitchenUtensil Function(KitchenUtensil current) change,
  ) async {
    final current = _utensils.where((u) => u.id == utensilId).firstOrNull;
    return current != null && await save(change(current));
  }

  @override
  Future<bool> delete(String utensilId) async {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    _utensils = [
      for (final stored in _utensils)
        if (stored.id != utensilId) stored,
    ];
    _changes.add(List.of(_utensils));
    return true;
  }
}

/// Drives the page "Utensilien": add a utensil, open its tile, delete it,
/// confirm, and undo.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('adds a utensil, deletes it from its sheet, and undoes', (
    tester,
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
            _MemoryRepository(),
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
    final l10n = AppLocalizations.of(
      tester.element(find.byType(KitchenUtensilsPage)),
    )!;

    // Add a utensil with a name and an empty weight.
    await tester.tap(find.text(l10n.kitchenUtensilAddShort).first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, l10n.kitchenUtensilNameLabel),
      'Wok',
    );
    await tester.enterText(
      find.widgetWithText(TextField, l10n.kitchenUtensilWeightLabel),
      '800',
    );
    // The sheet scrolls on a small screen; bring its button into view.
    final save = find
        .widgetWithText(FilledButton, l10n.kitchenUtensilAddShort)
        .last;
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Wok'), findsOneWidget);

    // Tap the tile, "Delete utensil", and confirm.
    await tester.tap(find.text('Wok'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.kitchenUtensilEditTitle), findsOneWidget);
    final delete = find.text(l10n.kitchenUtensilDeleteAction);
    await tester.ensureVisible(delete);
    await tester.pumpAndSettle();
    await tester.tap(delete);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppConfirmDialog.deedKey));
    await tester.pumpAndSettle();
    expect(find.text('Wok'), findsNothing);
    expect(find.text(l10n.kitchenUtensilDeletedMessage), findsOneWidget);

    // Undo brings it back.
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Wok'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
