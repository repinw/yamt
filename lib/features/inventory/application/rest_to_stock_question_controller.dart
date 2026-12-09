import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/preferences/app_preferences.dart';

part 'rest_to_stock_question_controller.g.dart';

const _offKey = 'rest_to_stock_question_off_v1';
const _offValue = '1';

/// Whether the app asks "Soll der Rest in den Vorrat?" after eating less than
/// the package. One choice for all foods, saved on the device; on until the
/// user turns it off.
@Riverpod(keepAlive: true)
class RestToStockQuestionController extends _$RestToStockQuestionController {
  @override
  bool build() =>
      ref.watch(appPreferencesProvider).getStringSync(_offKey) != _offValue;

  /// Turns the question on or off.
  Future<void> setEnabled({required bool enabled}) async {
    state = enabled;
    final preferences = ref.read(appPreferencesProvider);
    if (enabled) {
      await preferences.remove(_offKey);
    } else {
      await preferences.setString(_offKey, _offValue);
    }
  }
}
