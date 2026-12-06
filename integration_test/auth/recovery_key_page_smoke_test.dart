import 'package:cryptography/cryptography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/data/recovery_key.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/auth/domain/user_data_key_state.dart';
import 'package:yamt/features/auth/presentation/controllers/data_key_controller.dart';
import 'package:yamt/features/auth/presentation/recovery_key_page.dart';
import 'package:yamt/l10n/app_localizations.dart';

final _recoveryKey = RecoveryKey.generate();

class _ReadySession extends UserDataKeySession {
  @override
  Future<UserDataKeyState> build() async => UserDataKeyReady(
    uid: 'user-1',
    cipher: PayloadCipher(SecretKey(List<int>.filled(32, 1))),
    recoveryKey: _recoveryKey,
    recoveryKeyConfirmed: false,
  );
}

/// Smoke test for the unified look: the page opens and throws nothing.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the recovery key page opens with the key and its actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userDataKeySessionProvider.overrideWith(_ReadySession.new),
          canSaveRecoveryKeyToPasswordManagerProvider.overrideWithValue(true),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RecoveryKeyPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(_recoveryKey.formatted), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
