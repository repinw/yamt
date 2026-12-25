// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diary_entry_food_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The diary entry food service.

@ProviderFor(diaryEntryFoodService)
final diaryEntryFoodServiceProvider = DiaryEntryFoodServiceProvider._();

/// The diary entry food service.

final class DiaryEntryFoodServiceProvider
    extends
        $FunctionalProvider<
          DiaryEntryFoodService,
          DiaryEntryFoodService,
          DiaryEntryFoodService
        >
    with $Provider<DiaryEntryFoodService> {
  /// The diary entry food service.
  DiaryEntryFoodServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'diaryEntryFoodServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$diaryEntryFoodServiceHash();

  @$internal
  @override
  $ProviderElement<DiaryEntryFoodService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DiaryEntryFoodService create(Ref ref) {
    return diaryEntryFoodService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DiaryEntryFoodService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DiaryEntryFoodService>(value),
    );
  }
}

String _$diaryEntryFoodServiceHash() =>
    r'af05197d3cf0eb9bd1ae08283e1a325c56bee575';
