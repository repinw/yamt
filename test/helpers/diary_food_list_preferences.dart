import 'dart:convert';

import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';

import 'memory_app_preferences.dart';

/// The key under which the diary saves the dashboard layout of [userId].
String diaryLayoutPreferenceKey(String userId) =>
    'diary_dashboard_layout_v1:$userId';

/// [layout] with the food list in the view "Liste", whose rows carry the
/// entry keys that the flows drive. A new install shows "Balken".
DiaryDashboardLayout withFoodListView(DiaryDashboardLayout layout) =>
    layout.withMode(DiaryTileIds.entries, DiaryTileModes.list);

/// Preferences of [userId] with the default diary layout, the food list in
/// the view "Liste", the pace marker off (the flows read plain meal totals;
/// the marker is on for a new install, M36), and the extra [initialStrings]
/// and [initialInts].
MemoryAppPreferences preferencesWithFoodListView({
  String userId = 'user-1',
  Map<String, String> initialStrings = const {},
  Map<String, int> initialInts = const {},
}) {
  final layout = withFoodListView(
    DiaryDashboardLayout.initial(diaryDashboardTileSpecs),
  );
  return MemoryAppPreferences(
    initialStrings: {
      diaryLayoutPreferenceKey(userId): jsonEncode(layout.toJson()),
      ...initialStrings,
    },
    initialInts: {'diary_pace_marker_v2': 0, ...initialInts},
  );
}
