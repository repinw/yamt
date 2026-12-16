import 'dart:async';

import 'package:yamt/features/inventory/data/rest_to_stock_question_repository.dart';

/// Holds the rest question setting in memory. Starts on.
///
/// The value lives here, not in a provider, so it outlives rebuilds of the
/// auto-disposed controller: use one instance per test.
class FakeRestToStockQuestionRepository
    implements RestToStockQuestionRepository {
  /// Creates the setting, on unless [enabled] says otherwise.
  new({this.enabled = true});

  /// The stored choice.
  bool enabled;

  final _saves = StreamController<bool>.broadcast();

  @override
  Stream<bool> watchEnabled() async* {
    yield enabled;
    yield* _saves.stream;
  }

  @override
  Future<bool> loadEnabled() async => enabled;

  @override
  Future<void> saveEnabled({required bool enabled}) async {
    this.enabled = enabled;
    _saves.add(enabled);
  }
}
