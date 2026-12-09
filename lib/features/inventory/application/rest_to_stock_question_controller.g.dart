// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rest_to_stock_question_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the app asks "Soll der Rest in den Vorrat?" after eating less than
/// the package. One choice for all foods, saved on the device; on until the
/// user turns it off.

@ProviderFor(RestToStockQuestionController)
final restToStockQuestionControllerProvider =
    RestToStockQuestionControllerProvider._();

/// Whether the app asks "Soll der Rest in den Vorrat?" after eating less than
/// the package. One choice for all foods, saved on the device; on until the
/// user turns it off.
final class RestToStockQuestionControllerProvider
    extends $NotifierProvider<RestToStockQuestionController, bool> {
  /// Whether the app asks "Soll der Rest in den Vorrat?" after eating less than
  /// the package. One choice for all foods, saved on the device; on until the
  /// user turns it off.
  RestToStockQuestionControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'restToStockQuestionControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$restToStockQuestionControllerHash();

  @$internal
  @override
  RestToStockQuestionController create() => RestToStockQuestionController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$restToStockQuestionControllerHash() =>
    r'9da4c0bd1a4be13157537873a318c13868eaac1a';

/// Whether the app asks "Soll der Rest in den Vorrat?" after eating less than
/// the package. One choice for all foods, saved on the device; on until the
/// user turns it off.

abstract class _$RestToStockQuestionController extends $Notifier<bool> {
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
