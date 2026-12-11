// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'household_access_lost_notice.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the user still has to be told that the server ended their
/// membership in a shared household and the app went back to the own one.
///
/// It is raised from the loss until [acknowledge]. It starts over for every
/// account: a notice or a leave marker of the account before is dropped. A
/// household that the user leaves on this device raises no notice: the leave
/// names it with [markLeaving] first.

@ProviderFor(HouseholdAccessLostNotice)
final householdAccessLostNoticeProvider = HouseholdAccessLostNoticeProvider._();

/// Whether the user still has to be told that the server ended their
/// membership in a shared household and the app went back to the own one.
///
/// It is raised from the loss until [acknowledge]. It starts over for every
/// account: a notice or a leave marker of the account before is dropped. A
/// household that the user leaves on this device raises no notice: the leave
/// names it with [markLeaving] first.
final class HouseholdAccessLostNoticeProvider
    extends
        $NotifierProvider<HouseholdAccessLostNotice, HouseholdAccessLostState> {
  /// Whether the user still has to be told that the server ended their
  /// membership in a shared household and the app went back to the own one.
  ///
  /// It is raised from the loss until [acknowledge]. It starts over for every
  /// account: a notice or a leave marker of the account before is dropped. A
  /// household that the user leaves on this device raises no notice: the leave
  /// names it with [markLeaving] first.
  HouseholdAccessLostNoticeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'householdAccessLostNoticeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$householdAccessLostNoticeHash();

  @$internal
  @override
  HouseholdAccessLostNotice create() => HouseholdAccessLostNotice();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HouseholdAccessLostState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HouseholdAccessLostState>(value),
    );
  }
}

String _$householdAccessLostNoticeHash() =>
    r'878747aab5b3ec24085a7536bbf2d88e9f77db93';

/// Whether the user still has to be told that the server ended their
/// membership in a shared household and the app went back to the own one.
///
/// It is raised from the loss until [acknowledge]. It starts over for every
/// account: a notice or a leave marker of the account before is dropped. A
/// household that the user leaves on this device raises no notice: the leave
/// names it with [markLeaving] first.

abstract class _$HouseholdAccessLostNotice
    extends $Notifier<HouseholdAccessLostState> {
  HouseholdAccessLostState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<HouseholdAccessLostState, HouseholdAccessLostState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<HouseholdAccessLostState, HouseholdAccessLostState>,
              HouseholdAccessLostState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
