import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/device/local_notifications.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/app_version_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/health/data/health_connection_service.dart';
import 'package:yamt/features/health/data/'
    'health_connection_service_provider.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_local_notifications.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../calories/support/fake_calories_repositories.dart';

class _NoHealth implements HealthConnectionService {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<void> _pump(WidgetTester tester) async {
  final repo = FakeCalorieSettingsRepository();
  addTearDown(repo.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
        localNotificationsProvider.overrideWithValue(FakeLocalNotifications()),
        authStateChangesProvider.overrideWith(
          (ref) => Stream<User?>.value(null),
        ),
        calorieSettingsRepositoryProvider.overrideWithValue(repo),
        healthConnectionServiceProvider.overrideWith((ref) => _NoHealth()),
        appVersionProvider.overrideWith((ref) async => '1.1.0+2'),
      ],
      child: const MaterialApp(
        locale: Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SettingsPage()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('M5: no settings heading shows "1 im Haushalt" or any count', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('1 im Haushalt'), findsNothing);
    expect(find.textContaining(RegExp(r'^\d+ im Haushalt')), findsNothing);
  });

  testWidgets('M6: the settings subtitle "Verwalte deine Einstellungen" is '
      'gone', (tester) async {
    await _pump(tester);
    expect(find.text('Verwalte deine Einstellungen'), findsNothing);
  });
}
