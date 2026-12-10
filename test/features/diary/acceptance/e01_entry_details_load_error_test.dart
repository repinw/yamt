// E1 (CRITERIA.md "Ladefehler sichtbar"): the details page tells a failed
// read apart from an entry that does not exist. The repository is the real
// Firestore one over fake_cloud_firestore; a stored document that cannot be
// read makes the read fail.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/diary/presentation/diary_entry_details_page.dart';
import 'package:yamt/l10n/app_localizations.dart';

Future<void> _openDetails(
  WidgetTester tester,
  FakeFirebaseFirestore firestore,
  UserDataCipher cipher,
) async {
  final repository = FirestoreCalorieLogRepository(
    dataCipher: cipher,
    firestore: firestore,
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 10, 10)),
        calorieLogRepositoryProvider.overrideWithValue(repository),
      ],
      child: const MaterialApp(
        locale: Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DiaryEntryDetailsPage(entryId: 'entry-1'),
      ),
    ),
  );
  // The fake Firestore answers on real time.
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
}

void main() {
  late UserDataCipher cipher;
  late AppLocalizations l10n;

  setUpAll(() async {
    cipher = (
      uid: 'user-1',
      cipher: PayloadCipher(await PayloadCipher.newDataKey()),
    );
    l10n = await AppLocalizations.delegate.load(const Locale('de'));
  });

  testWidgets('E1: a failed read shows the load error, not "not found"', (
    tester,
  ) async {
    final firestore = FakeFirebaseFirestore();
    // The document exists but cannot be read.
    await firestore.doc('users/user-1/calorie_entries/entry-1').set({
      'payload': 'not a valid payload',
      'logged_at': Timestamp.fromDate(DateTime(2026, 12, 10, 8)),
    });

    await _openDetails(tester, firestore, cipher);

    expect(
      l10n.caloriesLoadFailed,
      'Kalorien-Einträge konnten nicht geladen werden.',
    );
    expect(find.text(l10n.caloriesLoadFailed), findsOneWidget);
    expect(find.text(l10n.caloriesEntryNotFound), findsNothing);
  });

  testWidgets('E1: a missing entry still shows "not found"', (tester) async {
    final firestore = FakeFirebaseFirestore();

    await _openDetails(tester, firestore, cipher);

    expect(l10n.caloriesEntryNotFound, 'Eintrag wurde nicht gefunden.');
    expect(find.text(l10n.caloriesEntryNotFound), findsOneWidget);
    expect(find.text(l10n.caloriesLoadFailed), findsNothing);
  });
}
