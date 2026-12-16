import 'dart:developer' show log;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/inventory/data/rest_to_stock_question_repository.dart';

part 'rest_to_stock_question_controller.g.dart';

const _logName = 'RestToStockQuestionController';

/// Whether the app asks "Soll der Rest in den Vorrat?" after eating less than
/// the package. One choice for all foods, saved for the account; on until the
/// user turns it off.
///
/// The question is on while nothing is stored, while the stored choice is
/// loading, and while signed out. This state serves the settings row; the eat
/// flow reads the stored choice itself, so it never asks against an "off" the
/// stream has not delivered yet.
@riverpod
class RestToStockQuestionController extends _$RestToStockQuestionController {
  @override
  bool build() {
    final subscription = ref
        .watch(restToStockQuestionRepositoryProvider)
        .watchEnabled()
        .listen(
          (enabled) => state = enabled,
          onError: (Object error, StackTrace stackTrace) => log(
            'Failed to read the rest question setting.',
            name: _logName,
            error: error,
            stackTrace: stackTrace,
          ),
        );
    ref.onDispose(subscription.cancel);
    return true;
  }

  /// Whether the question shows now, as the account holds it.
  ///
  /// For the eat flow: unlike [state], it does not wait for the stream, so an
  /// "off" stored on this or another device counts right after a cold start.
  /// A failed read is logged and answers on: asking once too many is
  /// harmless.
  Future<bool> loadEnabled() async {
    try {
      return await ref
          .read(restToStockQuestionRepositoryProvider)
          .loadEnabled();
    } on Object catch (error, stackTrace) {
      log(
        'Could not read the rest question setting; asking.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
      return true;
    }
  }

  /// Turns the question on or off.
  Future<void> setEnabled({required bool enabled}) async {
    state = enabled;
    try {
      await ref
          .read(restToStockQuestionRepositoryProvider)
          .saveEnabled(enabled: enabled);
    } on Object catch (error, stackTrace) {
      log(
        'Failed to save the rest question setting.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
