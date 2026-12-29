// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_force.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The motion of the phone about every 20 ms. The sensor runs only while
/// something listens.

@ProviderFor(deviceForce)
final deviceForceProvider = DeviceForceProvider._();

/// The motion of the phone about every 20 ms. The sensor runs only while
/// something listens.

final class DeviceForceProvider
    extends
        $FunctionalProvider<
          Raw<Stream<DeviceForce>>,
          Raw<Stream<DeviceForce>>,
          Raw<Stream<DeviceForce>>
        >
    with $Provider<Raw<Stream<DeviceForce>>> {
  /// The motion of the phone about every 20 ms. The sensor runs only while
  /// something listens.
  DeviceForceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceForceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceForceHash();

  @$internal
  @override
  $ProviderElement<Raw<Stream<DeviceForce>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Raw<Stream<DeviceForce>> create(Ref ref) {
    return deviceForce(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Raw<Stream<DeviceForce>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Raw<Stream<DeviceForce>>>(value),
    );
  }
}

String _$deviceForceHash() => r'399fe755185bcdb0b936d36728e572985dd5f1fd';
