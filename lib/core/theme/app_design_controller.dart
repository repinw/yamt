import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/preferences/preference_key.dart';

part 'app_design_controller.g.dart';

/// Kept from the time the choice was only light, dark, or system.
const _design = StringPreference('app_theme_mode_v1');

/// The designs the user can pick.
enum AppDesign {
  /// Light or dark, as the system is.
  system,

  /// Light Graphit colors.
  light,

  /// Dark Graphit colors.
  dark,

  /// The user's own colors (`AppCustomColors`).
  custom,
}

/// The design the user picked. The choice is saved on the device; without
/// one the app follows the system.
@riverpod
class AppDesignController extends _$AppDesignController {
  @override
  AppDesign build() {
    final stored = _design.readSync(ref.watch(appPreferencesProvider));
    return AppDesign.values.asNameMap()[stored] ?? AppDesign.system;
  }

  /// Switches the app to [design] and saves the choice.
  Future<void> select(AppDesign design) async {
    state = design;
    await _design.write(ref.read(appPreferencesProvider), design.name);
  }
}
