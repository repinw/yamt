import 'package:health/health.dart';
import 'package:yamt/features/health/data/ios_health_connection_flag.dart';
import 'package:yamt/features/health/domain/health_connection_models.dart';

const _androidAuthorizationTypes = <HealthDataType>[HealthDataType.WEIGHT];

const _iosAuthorizationTypes = <HealthDataType>[HealthDataType.WEIGHT];
const _iosPermissionStatusTypes = <HealthDataType>[HealthDataType.WEIGHT];
const _iosPermissionStatusPermissions = <HealthDataAccess>[
  HealthDataAccess.WRITE,
];

/// Which health data yamt asks for, and what the system has granted.
class HealthAccessProbe {
  /// Creates the probe for the platform [_isAndroid] or [_isIOS].
  const new({
    required this._health,
    required this._isAndroid,
    required this._isIOS,
    required this._iosFlag,
  });

  final Health _health;
  final bool _isAndroid;
  final bool _isIOS;
  final IosHealthConnectionFlag _iosFlag;

  /// The data types yamt asks access for.
  List<HealthDataType> get authorizationTypes =>
      _isAndroid ? _androidAuthorizationTypes : _iosAuthorizationTypes;

  /// The access yamt asks for each of [authorizationTypes].
  List<HealthDataAccess> get authorizationPermissions =>
      authorizationTypes.map(_authorizationAccessForType).toList();

  /// Whether Health Connect is installed and current; not applicable off
  /// Android.
  Future<HealthConnectAvailability> loadHealthConnectAvailability() async {
    if (!_isAndroid) {
      return HealthConnectAvailability.notApplicable;
    }
    final status = await _health.getHealthConnectSdkStatus();
    return switch (status) {
      HealthConnectSdkStatus.sdkAvailable =>
        HealthConnectAvailability.available,
      HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired =>
        HealthConnectAvailability.updateRequired,
      HealthConnectSdkStatus.sdkUnavailable ||
      null => HealthConnectAvailability.notInstalled,
    };
  }

  /// Whether yamt holds the access it asks for.
  Future<HealthPermissionState> loadPermissionState() async {
    if (_isIOS) {
      if (!await _iosFlag.isEnabled()) {
        return HealthPermissionState.notGranted;
      }

      // HealthKit does not reveal read authorization status on iOS.
      // Use the required weight write permission as the best available
      // signal for whether YAMT currently has usable Apple Health access.
      final hasPermissions = await _health.hasPermissions(
        _iosPermissionStatusTypes,
        permissions: _iosPermissionStatusPermissions,
      );
      return _permissionStateFromHasPermissions(hasPermissions);
    }

    final hasPermissions = await _health.hasPermissions(
      authorizationTypes,
      permissions: authorizationPermissions,
    );
    return _permissionStateFromHasPermissions(hasPermissions);
  }

  /// Whether yamt may read the health history; only Health Connect has
  /// this access.
  Future<HealthHistoryAccess> loadHistoryAccess() async {
    if (!_isAndroid) {
      return HealthHistoryAccess.notApplicable;
    }
    final historyAvailable = await _health.isHealthDataHistoryAvailable();
    if (!historyAvailable) {
      return HealthHistoryAccess.notApplicable;
    }
    final historyAuthorized = await _health.isHealthDataHistoryAuthorized();
    return historyAuthorized
        ? HealthHistoryAccess.granted
        : HealthHistoryAccess.notGranted;
  }

  HealthDataAccess _authorizationAccessForType(HealthDataType type) {
    return switch (type) {
      HealthDataType.WEIGHT => HealthDataAccess.READ_WRITE,
      _ => HealthDataAccess.READ,
    };
  }
}

HealthPermissionState _permissionStateFromHasPermissions(bool? hasPermissions) {
  return switch (hasPermissions) {
    true => HealthPermissionState.granted,
    false => HealthPermissionState.notGranted,
    null => HealthPermissionState.unknown,
  };
}
