// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'household_scope_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The household that the profile names as active, or `null` while signed
/// out or before the own household exists.

@ProviderFor(householdDataOwnerUserId)
final householdDataOwnerUserIdProvider = HouseholdDataOwnerUserIdProvider._();

/// The household that the profile names as active, or `null` while signed
/// out or before the own household exists.

final class HouseholdDataOwnerUserIdProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// The household that the profile names as active, or `null` while signed
  /// out or before the own household exists.
  HouseholdDataOwnerUserIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'householdDataOwnerUserIdProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$householdDataOwnerUserIdHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return householdDataOwnerUserId(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$householdDataOwnerUserIdHash() =>
    r'3583a19dd0ca02faf370a81da0d544eea0cd546f';

/// The own household of the signed-in user, or `null` while signed out or
/// before it exists.

@ProviderFor(ownHouseholdId)
final ownHouseholdIdProvider = OwnHouseholdIdProvider._();

/// The own household of the signed-in user, or `null` while signed out or
/// before it exists.

final class OwnHouseholdIdProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// The own household of the signed-in user, or `null` while signed out or
  /// before it exists.
  OwnHouseholdIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ownHouseholdIdProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ownHouseholdIdHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return ownHouseholdId(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$ownHouseholdIdHash() => r'd939753bd2b9535b5c0abb0e68ce21d8f53d2ea7';

/// The id of the household whose data the user sees now: the one that the
/// profile names, or `null` while there is none.

@ProviderFor(activeHouseholdId)
final activeHouseholdIdProvider = ActiveHouseholdIdProvider._();

/// The id of the household whose data the user sees now: the one that the
/// profile names, or `null` while there is none.

final class ActiveHouseholdIdProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// The id of the household whose data the user sees now: the one that the
  /// profile names, or `null` while there is none.
  ActiveHouseholdIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeHouseholdIdProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeHouseholdIdHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return activeHouseholdId(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$activeHouseholdIdHash() => r'ad94adb0ceae6ae983bf1fc355cb4a1fbe51c8d5';
