import 'dart:developer' show log;

import 'package:android_intent_plus/android_intent.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

const _logName = 'HealthConnectionService';

const _manageHealthPermissionsAction =
    'android.health.connect.action.MANAGE_HEALTH_PERMISSIONS';
const _healthHomeSettingsAction =
    'android.health.connect.action.HEALTH_HOME_SETTINGS';
const _legacyHealthConnectSettingsAction =
    'androidx.health.ACTION_HEALTH_CONNECT_SETTINGS';
const _intentExtraPackageName = 'android.intent.extra.PACKAGE_NAME';
const _appleHealthUrl = 'x-apple-health://';

/// Opens the system screens of Health Connect and Apple Health.
class HealthSettingsOpener {
  /// Creates the opener; tests pass [_packageNameLoader] and
  /// [_androidIntentLauncher] instead of the platform calls.
  const new({this._packageNameLoader, this._androidIntentLauncher});

  final Future<String> Function()? _packageNameLoader;
  final Future<bool> Function(AndroidIntent intent)? _androidIntentLauncher;

  /// Opens the Health Connect permissions of this app, else the Health
  /// Connect home, else its legacy settings. False when none opened.
  Future<bool> openAndroidPermissionSettings() async {
    final packageName = await _loadPackageName();
    return await _launchAndroidIntent(
          AndroidIntent(
            action: _manageHealthPermissionsAction,
            arguments: <String, Object>{_intentExtraPackageName: packageName},
          ),
        ) ||
        await openAndroidHealthHome();
  }

  /// Opens the Health Connect home, else its legacy settings. False when
  /// neither opened.
  Future<bool> openAndroidHealthHome() async {
    return await _launchAndroidIntent(
          const AndroidIntent(action: _healthHomeSettingsAction),
        ) ||
        await _launchAndroidIntent(
          const AndroidIntent(action: _legacyHealthConnectSettingsAction),
        );
  }

  /// Opens the Apple Health app. False when it did not open.
  Future<bool> openAppleHealth() => launchUrl(Uri.parse(_appleHealthUrl));

  Future<bool> _launchAndroidIntent(AndroidIntent intent) async {
    try {
      final launcher = _androidIntentLauncher;
      if (launcher != null) {
        return await launcher(intent);
      }

      await intent.launch();
      return true;
    } on Object catch (error, stackTrace) {
      log(
        'Failed to open Health Connect settings intent.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  Future<String> _loadPackageName() async {
    final packageNameLoader = _packageNameLoader;
    if (packageNameLoader != null) {
      return await packageNameLoader();
    }
    return (await PackageInfo.fromPlatform()).packageName;
  }
}
