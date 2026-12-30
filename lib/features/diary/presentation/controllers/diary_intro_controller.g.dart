// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diary_intro_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the sheet that explains the diary is still to be shown to the
/// signed-in user on this device.

@ProviderFor(DiaryIntroController)
final diaryIntroControllerProvider = DiaryIntroControllerProvider._();

/// Whether the sheet that explains the diary is still to be shown to the
/// signed-in user on this device.
final class DiaryIntroControllerProvider
    extends $NotifierProvider<DiaryIntroController, bool> {
  /// Whether the sheet that explains the diary is still to be shown to the
  /// signed-in user on this device.
  DiaryIntroControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'diaryIntroControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$diaryIntroControllerHash();

  @$internal
  @override
  DiaryIntroController create() => DiaryIntroController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$diaryIntroControllerHash() =>
    r'7448e0c7f3f3f5ccc70cd3d09a1369e2e2f9f45c';

/// Whether the sheet that explains the diary is still to be shown to the
/// signed-in user on this device.

abstract class _$DiaryIntroController extends $Notifier<bool> {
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
