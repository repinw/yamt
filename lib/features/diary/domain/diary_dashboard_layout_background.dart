import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';

/// The backgrounds of the tiles of a diary dashboard layout.
extension DiaryDashboardBackgrounds on DiaryDashboardLayout {
  /// Whether tile [id] stands on its card colour and border.
  bool hasBackground(String id) => !noBackground.contains(id);

  /// Gives tile [id] its background back, or takes it off.
  DiaryDashboardLayout withBackground(String id, {required bool on}) =>
      DiaryDashboardLayout(
        tiles: tiles,
        hidden: hidden,
        noBackground: List.unmodifiable([
          ...noBackground.where((n) => n != id),
          if (!on) id,
        ]),
      );
}
