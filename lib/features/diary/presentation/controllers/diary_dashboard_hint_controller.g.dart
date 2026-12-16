// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diary_dashboard_hint_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the user has tapped a tile in edit mode since the app started,
/// so the hint line above the tiles has done its job. Not saved: a new start
/// of the app shows the hint again.
///
/// Kept alive on purpose (D9): the hint shows once for each start of the app,
/// not once for each visit to the diary page.

@ProviderFor(DiaryDashboardHintController)
final diaryDashboardHintControllerProvider =
    DiaryDashboardHintControllerProvider._();

/// Whether the user has tapped a tile in edit mode since the app started,
/// so the hint line above the tiles has done its job. Not saved: a new start
/// of the app shows the hint again.
///
/// Kept alive on purpose (D9): the hint shows once for each start of the app,
/// not once for each visit to the diary page.
final class DiaryDashboardHintControllerProvider
    extends $NotifierProvider<DiaryDashboardHintController, bool> {
  /// Whether the user has tapped a tile in edit mode since the app started,
  /// so the hint line above the tiles has done its job. Not saved: a new start
  /// of the app shows the hint again.
  ///
  /// Kept alive on purpose (D9): the hint shows once for each start of the app,
  /// not once for each visit to the diary page.
  DiaryDashboardHintControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'diaryDashboardHintControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$diaryDashboardHintControllerHash();

  @$internal
  @override
  DiaryDashboardHintController create() => DiaryDashboardHintController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$diaryDashboardHintControllerHash() =>
    r'0a9405c10bd66840bcfcbdc1ff2bfd6ef7e3363c';

/// Whether the user has tapped a tile in edit mode since the app started,
/// so the hint line above the tiles has done its job. Not saved: a new start
/// of the app shows the hint again.
///
/// Kept alive on purpose (D9): the hint shows once for each start of the app,
/// not once for each visit to the diary page.

abstract class _$DiaryDashboardHintController extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
