import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'diary_dashboard_hint_controller.g.dart';

/// Whether the user has tapped a tile in edit mode since the app started,
/// so the hint line above the tiles has done its job. Not saved: a new start
/// of the app shows the hint again.
///
/// Kept alive on purpose (D9): the hint shows once for each start of the app,
/// not once for each visit to the diary page.
@Riverpod(keepAlive: true)
class DiaryDashboardHintController extends _$DiaryDashboardHintController {
  @override
  bool build() => false;

  /// The user has tapped a tile; the hint stays away from now on.
  void markSeen() => state = true;
}
