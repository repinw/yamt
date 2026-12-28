// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'household_key_session.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Resolves the household key of the active household.
///
/// The [HouseholdKeyResolver] says which key the user has and what happens
/// when it is lost.
///
/// Without network the key in the phone's copy opens the household. Such a
/// session, and one that failed, asks the server again once there is network,
/// without a tap, and changes only when it has something new to say.

@ProviderFor(HouseholdKeySession)
final householdKeySessionProvider = HouseholdKeySessionProvider._();

/// Resolves the household key of the active household.
///
/// The [HouseholdKeyResolver] says which key the user has and what happens
/// when it is lost.
///
/// Without network the key in the phone's copy opens the household. Such a
/// session, and one that failed, asks the server again once there is network,
/// without a tap, and changes only when it has something new to say.
final class HouseholdKeySessionProvider
    extends $AsyncNotifierProvider<HouseholdKeySession, HouseholdKeyState> {
  /// Resolves the household key of the active household.
  ///
  /// The [HouseholdKeyResolver] says which key the user has and what happens
  /// when it is lost.
  ///
  /// Without network the key in the phone's copy opens the household. Such a
  /// session, and one that failed, asks the server again once there is network,
  /// without a tap, and changes only when it has something new to say.
  HouseholdKeySessionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'householdKeySessionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$householdKeySessionHash();

  @$internal
  @override
  HouseholdKeySession create() => HouseholdKeySession();
}

String _$householdKeySessionHash() =>
    r'c3212457768ab7359512b38b5a112ec72fc5651d';

/// Resolves the household key of the active household.
///
/// The [HouseholdKeyResolver] says which key the user has and what happens
/// when it is lost.
///
/// Without network the key in the phone's copy opens the household. Such a
/// session, and one that failed, asks the server again once there is network,
/// without a tap, and changes only when it has something new to say.

abstract class _$HouseholdKeySession extends $AsyncNotifier<HouseholdKeyState> {
  FutureOr<HouseholdKeyState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<HouseholdKeyState>, HouseholdKeyState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<HouseholdKeyState>, HouseholdKeyState>,
              AsyncValue<HouseholdKeyState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The cipher for the active household, or `null` while the household key
/// is not ready.

@ProviderFor(householdCipher)
final householdCipherProvider = HouseholdCipherProvider._();

/// The cipher for the active household, or `null` while the household key
/// is not ready.

final class HouseholdCipherProvider
    extends
        $FunctionalProvider<
          HouseholdCipher?,
          HouseholdCipher?,
          HouseholdCipher?
        >
    with $Provider<HouseholdCipher?> {
  /// The cipher for the active household, or `null` while the household key
  /// is not ready.
  HouseholdCipherProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'householdCipherProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$householdCipherHash();

  @$internal
  @override
  $ProviderElement<HouseholdCipher?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  HouseholdCipher? create(Ref ref) {
    return householdCipher(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HouseholdCipher? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HouseholdCipher?>(value),
    );
  }
}

String _$householdCipherHash() => r'130c8d13f4d2724731d34c93929d7bb01653531d';
