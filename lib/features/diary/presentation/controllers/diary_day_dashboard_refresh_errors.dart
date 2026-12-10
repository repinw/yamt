import 'package:riverpod/misc.dart' show ProviderDisposedException;

/// Whether [error] says the provider it waited for was disposed meanwhile.
///
/// Riverpod reports it with [ProviderDisposedException]; the calorie providers
/// throw their own [StateError].
bool isDisposedDuringProviderLoad(Object error) {
  return error is ProviderDisposedException ||
      (error is StateError && error.message.contains('disposed'));
}
