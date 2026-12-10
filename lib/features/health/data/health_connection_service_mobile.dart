import 'dart:developer' show log;
import 'dart:io' show Platform;

import 'package:android_intent_plus/android_intent.dart';
import 'package:health/health.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/health/data/health_access_probe.dart';
import 'package:yamt/features/health/data/health_connection_service.dart';
import 'package:yamt/features/health/data/health_settings_opener.dart';
import 'package:yamt/features/health/data/ios_health_connection_flag.dart';
import 'package:yamt/features/health/domain/health_connection_models.dart';

const _logName = 'HealthConnectionService';

const _androidReconnectRequiresRestartMessage =
    'Restart YAMT after disconnecting Health Connect before reconnecting.';

/// Create health connection service.
HealthConnectionService createHealthConnectionService({
  AppPreferences? preferences,
}) {
  return MobileHealthConnectionService(preferences: preferences);
}

/// Defines mobile health connection service.
class MobileHealthConnectionService implements HealthConnectionService {
  /// Creates an instance.
  new({
    Health? health,
    AppPreferences? preferences,
    bool? isAndroid,
    bool? isIOS,
    Future<String> Function()? packageNameLoader,
    Future<bool> Function(AndroidIntent intent)? androidIntentLauncher,
    this._appSettingsLauncher,
  }) : _health = health ?? Health(),
       _isAndroid = isAndroid ?? Platform.isAndroid,
       _isIOS = isIOS ?? Platform.isIOS,
       _iosFlag = IosHealthConnectionFlag(
         preferences,
         isIOS: isIOS ?? Platform.isIOS,
       ),
       _opener = HealthSettingsOpener(
         packageNameLoader: packageNameLoader,
         androidIntentLauncher: androidIntentLauncher,
       );

  final Health _health;
  final bool _isAndroid;
  final bool _isIOS;
  final IosHealthConnectionFlag _iosFlag;
  final HealthSettingsOpener _opener;
  final Future<void> Function()? _appSettingsLauncher;
  late final _probe = HealthAccessProbe(
    health: _health,
    isAndroid: _isAndroid,
    isIOS: _isIOS,
    iosFlag: _iosFlag,
  );
  bool _isConfigured = false;
  bool _requiresRestartAfterDisconnect = false;

  @override
  Future<HealthConnectionStatus> loadStatus() async {
    if (!_isSupportedPlatform) {
      return const HealthConnectionStatus.unsupported();
    }

    try {
      await _ensureConfigured();
      final healthConnectAvailability = await _probe
          .loadHealthConnectAvailability();
      final permissionState = await _probe.loadPermissionState();
      final historyAccess = await _probe.loadHistoryAccess();

      return _applyRestartRequiredMessage(
        HealthConnectionStatus(
          platform: _platform,
          healthConnectAvailability: healthConnectAvailability,
          permissionState: permissionState,
          historyAccess: historyAccess,
        ),
      );
    } on Object catch (error, stackTrace) {
      log(
        'Failed to inspect Health Connect status.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
      return HealthConnectionStatus(
        platform: _platform,
        healthConnectAvailability: _isAndroid
            ? HealthConnectAvailability.notInstalled
            : HealthConnectAvailability.notApplicable,
        permissionState: HealthPermissionState.unknown,
        historyAccess: HealthHistoryAccess.notApplicable,
        errorMessage: error.toString(),
      );
    }
  }

  @override
  Future<HealthConnectionStatus> requestAuthorization() async {
    if (!_isSupportedPlatform) {
      return const HealthConnectionStatus.unsupported();
    }

    await _ensureConfigured();
    if (_requiresRestartAfterDisconnect) {
      return _applyRestartRequiredMessage(await loadStatus());
    }

    if (_isAndroid) {
      final permission = await Permission.activityRecognition.request();
      if (!permission.isGranted) {
        if (permission.isPermanentlyDenied || permission.isRestricted) {
          await openAppPermissionSettings();
        }
        return (await loadStatus()).copyWith(
          errorMessage: healthActivityRecognitionPermissionErrorMessage,
        );
      }
    }

    final authorized = await _health.requestAuthorization(
      _probe.authorizationTypes,
      permissions: _probe.authorizationPermissions,
    );
    if (authorized && _isIOS) {
      await _iosFlag.markEnabled();
    }
    if (authorized && _isAndroid) {
      await _requestHistoryIfAvailable();
    }

    final status = await loadStatus();
    if (authorized) {
      return status;
    }
    return status.copyWith(
      errorMessage:
          status.errorMessage ?? 'Health access was not granted by system.',
    );
  }

  @override
  Future<HealthConnectionStatus> requestHistoryAuthorization() async {
    if (!_isSupportedPlatform) {
      return const HealthConnectionStatus.unsupported();
    }

    await _ensureConfigured();
    if (_requiresRestartAfterDisconnect) {
      return _applyRestartRequiredMessage(await loadStatus());
    }

    final authorized = await _health.requestHealthDataHistoryAuthorization();
    final status = await loadStatus();
    if (authorized) {
      return status;
    }
    return status.copyWith(
      errorMessage:
          status.errorMessage ??
          'Historic health access was not granted by system.',
    );
  }

  @override
  Future<void> installHealthConnect() async {
    if (!_isAndroid) {
      return;
    }
    await _ensureConfigured();
    await _health.installHealthConnect();
  }

  @override
  Future<void> openHealthPermissionSettings() async {
    if (_isIOS) {
      await openAppPermissionSettings();
      return;
    }
    if (!_isAndroid) {
      return;
    }

    if (await _opener.openAndroidPermissionSettings()) {
      return;
    }

    await installHealthConnect();
  }

  @override
  Future<void> openHealthApp() async {
    final opened = _isIOS
        ? await _opener.openAppleHealth()
        : _isAndroid && await _opener.openAndroidHealthHome();
    if (!opened) {
      throw StateError('Could not open the Health app.');
    }
  }

  @override
  Future<void> openAppPermissionSettings() async {
    if (!_isAndroid && !_isIOS) {
      return;
    }
    final launcher = _appSettingsLauncher;
    if (launcher != null) {
      await launcher();
      return;
    }
    await openAppSettings();
  }

  @override
  Future<HealthDisconnectResult> disconnect() async {
    if (!_isSupportedPlatform) {
      return HealthDisconnectResult.unsupported;
    }

    await _ensureConfigured();
    if (_isAndroid) {
      await _health.revokePermissions();
      _requiresRestartAfterDisconnect = true;
      return HealthDisconnectResult.disconnected;
    }

    // HealthKit access cannot be revoked programmatically on iOS, so
    // disconnect Apple Health locally inside YAMT instead.
    await _iosFlag.markDisabled();
    return HealthDisconnectResult.disconnected;
  }

  bool get _isSupportedPlatform => _isAndroid || _isIOS;

  HealthPlatform get _platform => _isAndroid
      ? HealthPlatform.android
      : _isIOS
      ? HealthPlatform.ios
      : HealthPlatform.unsupported;

  Future<void> _ensureConfigured() async {
    if (_isConfigured) {
      return;
    }
    await _health.configure();
    _isConfigured = true;
  }

  Future<void> _requestHistoryIfAvailable() async {
    final historyAvailable = await _health.isHealthDataHistoryAvailable();
    if (!historyAvailable) {
      return;
    }
    await _health.requestHealthDataHistoryAuthorization();
  }

  HealthConnectionStatus _applyRestartRequiredMessage(
    HealthConnectionStatus status,
  ) {
    if (!_isAndroid || !_requiresRestartAfterDisconnect) {
      return status;
    }
    return status.copyWith(
      errorMessage:
          status.errorMessage ?? _androidReconnectRequiresRestartMessage,
    );
  }
}
