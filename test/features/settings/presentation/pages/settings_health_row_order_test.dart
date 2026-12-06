import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/app_version_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/health/application/health_connection_controller.dart';
import 'package:yamt/features/health/data/health_connection_service.dart';
import 'package:yamt/features/health/data/'
    'health_connection_service_provider.dart';
import 'package:yamt/features/health/domain/health_connection_models.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../helpers/memory_app_preferences.dart';
import '../../../calories/support/fake_calories_repositories.dart';

/// Answers `loadStatus` with [status], after the pending [gate] if one is
/// set, so a test can hold a reload in its loading state.
class _Service implements HealthConnectionService {
  new(this.status);

  final HealthConnectionStatus status;
  Completer<void>? gate;

  @override
  Future<HealthConnectionStatus> loadStatus() async {
    await gate?.future;
    return status;
  }

  @override
  Future<Object?> noSuchMethod(Invocation invocation) async => status;
}

const _available = HealthConnectionStatus(
  platform: HealthPlatform.android,
  healthConnectAvailability: HealthConnectAvailability.available,
  permissionState: HealthPermissionState.granted,
  historyAccess: HealthHistoryAccess.granted,
);

Future<ProviderContainer> _pump(
  WidgetTester tester,
  HealthConnectionService service,
) async {
  await tester.binding.setSurfaceSize(const Size(800, 4000));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final settings = FakeCalorieSettingsRepository();
  addTearDown(settings.dispose);
  final container = ProviderContainer(
    overrides: [
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      authStateChangesProvider.overrideWith((ref) => Stream<User?>.value(null)),
      calorieSettingsRepositoryProvider.overrideWithValue(settings),
      healthConnectionServiceProvider.overrideWith((ref) => service),
      appVersionProvider.overrideWith((ref) async => '1.1.0+2'),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SettingsPage()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

double _top(WidgetTester tester, Key key) =>
    tester.getTopLeft(find.byKey(key)).dy;

void main() {
  testWidgets('a usable Health Connect row leads the health section', (
    tester,
  ) async {
    await _pump(tester, _Service(_available));

    expect(
      _top(tester, SettingsPageKeys.healthConnectTile),
      lessThan(_top(tester, SettingsPageKeys.stepsTile)),
    );
  });

  testWidgets('an unsupported Health Connect row sits at the bottom of the '
      'section', (tester) async {
    await _pump(tester, _Service(const HealthConnectionStatus.unsupported()));

    expect(
      _top(tester, SettingsPageKeys.healthConnectTile),
      greaterThan(_top(tester, SettingsPageKeys.stepsTile)),
    );
    expect(
      _top(tester, SettingsPageKeys.healthConnectTile),
      greaterThan(_top(tester, SettingsPageKeys.macroGoalsTile)),
    );
  });

  testWidgets('an unsupported row stays at the bottom while it reloads', (
    tester,
  ) async {
    final service = _Service(const HealthConnectionStatus.unsupported());
    final container = await _pump(tester, service);

    service.gate = Completer<void>();
    container.invalidate(healthConnectionControllerProvider);
    await tester.pump();

    expect(container.read(healthConnectionControllerProvider).isLoading, true);
    expect(
      _top(tester, SettingsPageKeys.healthConnectTile),
      greaterThan(_top(tester, SettingsPageKeys.macroGoalsTile)),
    );
    service.gate!.complete();
    await tester.pumpAndSettle();
  });
}
