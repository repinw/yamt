// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diary_dashboard_layout_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The diary dashboard layout of the signed-in user, resolved against
/// [diaryDashboardTileSpecs]. Drags change it live; [save] stores it.
///
/// The actions that save return false when the layout was not saved; the
/// layout on screen keeps the change, except for [setBackground].
///
/// The view "Balken" of the food list belongs to the pace marker: the layout
/// never shows it while the marker is off, turning the marker off switches
/// the view to "Liste", and choosing "Balken" or resetting the layout turns
/// the marker on. This controller keeps the rule, so it lives while the diary
/// page does, as the marker's switch does.

@ProviderFor(DiaryDashboardLayoutController)
final diaryDashboardLayoutControllerProvider =
    DiaryDashboardLayoutControllerProvider._();

/// The diary dashboard layout of the signed-in user, resolved against
/// [diaryDashboardTileSpecs]. Drags change it live; [save] stores it.
///
/// The actions that save return false when the layout was not saved; the
/// layout on screen keeps the change, except for [setBackground].
///
/// The view "Balken" of the food list belongs to the pace marker: the layout
/// never shows it while the marker is off, turning the marker off switches
/// the view to "Liste", and choosing "Balken" or resetting the layout turns
/// the marker on. This controller keeps the rule, so it lives while the diary
/// page does, as the marker's switch does.
final class DiaryDashboardLayoutControllerProvider
    extends
        $NotifierProvider<
          DiaryDashboardLayoutController,
          DiaryDashboardLayout
        > {
  /// The diary dashboard layout of the signed-in user, resolved against
  /// [diaryDashboardTileSpecs]. Drags change it live; [save] stores it.
  ///
  /// The actions that save return false when the layout was not saved; the
  /// layout on screen keeps the change, except for [setBackground].
  ///
  /// The view "Balken" of the food list belongs to the pace marker: the layout
  /// never shows it while the marker is off, turning the marker off switches
  /// the view to "Liste", and choosing "Balken" or resetting the layout turns
  /// the marker on. This controller keeps the rule, so it lives while the diary
  /// page does, as the marker's switch does.
  DiaryDashboardLayoutControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'diaryDashboardLayoutControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$diaryDashboardLayoutControllerHash();

  @$internal
  @override
  DiaryDashboardLayoutController create() => DiaryDashboardLayoutController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DiaryDashboardLayout value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DiaryDashboardLayout>(value),
    );
  }
}

String _$diaryDashboardLayoutControllerHash() =>
    r'ee6bf0b2cd8f37791ab702875270742b87d7670d';

/// The diary dashboard layout of the signed-in user, resolved against
/// [diaryDashboardTileSpecs]. Drags change it live; [save] stores it.
///
/// The actions that save return false when the layout was not saved; the
/// layout on screen keeps the change, except for [setBackground].
///
/// The view "Balken" of the food list belongs to the pace marker: the layout
/// never shows it while the marker is off, turning the marker off switches
/// the view to "Liste", and choosing "Balken" or resetting the layout turns
/// the marker on. This controller keeps the rule, so it lives while the diary
/// page does, as the marker's switch does.

abstract class _$DiaryDashboardLayoutController
    extends $Notifier<DiaryDashboardLayout> {
  DiaryDashboardLayout build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DiaryDashboardLayout, DiaryDashboardLayout>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DiaryDashboardLayout, DiaryDashboardLayout>,
              DiaryDashboardLayout,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
