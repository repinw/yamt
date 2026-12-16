// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rest_to_stock_question_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the app asks "Soll der Rest in den Vorrat?" after eating less than
/// the package. One choice for all foods, saved for the account; on until the
/// user turns it off.
///
/// The question is on while nothing is stored, while the stored choice is
/// loading, and while signed out. This state serves the settings row; the eat
/// flow reads the stored choice itself, so it never asks against an "off" the
/// stream has not delivered yet.

@ProviderFor(RestToStockQuestionController)
final restToStockQuestionControllerProvider =
    RestToStockQuestionControllerProvider._();

/// Whether the app asks "Soll der Rest in den Vorrat?" after eating less than
/// the package. One choice for all foods, saved for the account; on until the
/// user turns it off.
///
/// The question is on while nothing is stored, while the stored choice is
/// loading, and while signed out. This state serves the settings row; the eat
/// flow reads the stored choice itself, so it never asks against an "off" the
/// stream has not delivered yet.
final class RestToStockQuestionControllerProvider
    extends $NotifierProvider<RestToStockQuestionController, bool> {
  /// Whether the app asks "Soll der Rest in den Vorrat?" after eating less than
  /// the package. One choice for all foods, saved for the account; on until the
  /// user turns it off.
  ///
  /// The question is on while nothing is stored, while the stored choice is
  /// loading, and while signed out. This state serves the settings row; the eat
  /// flow reads the stored choice itself, so it never asks against an "off" the
  /// stream has not delivered yet.
  RestToStockQuestionControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'restToStockQuestionControllerProvider',
        isAutoDispose: true,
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
    r'e2f8475c5c59e9a4ba1828ead6ad9f6d7cc44f32';

/// Whether the app asks "Soll der Rest in den Vorrat?" after eating less than
/// the package. One choice for all foods, saved for the account; on until the
/// user turns it off.
///
/// The question is on while nothing is stored, while the stored choice is
/// loading, and while signed out. This state serves the settings row; the eat
/// flow reads the stored choice itself, so it never asks against an "off" the
/// stream has not delivered yet.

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
