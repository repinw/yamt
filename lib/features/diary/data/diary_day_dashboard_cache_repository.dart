import 'dart:convert';
import 'dart:developer' show log;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/preferences/preference_key.dart';
import 'package:yamt/features/diary/application/diary_day_dashboard_data.dart';

part 'diary_day_dashboard_cache_repository.g.dart';

const _cacheLogName = 'DiaryDayDashboardCacheRepository';
const _cacheVersion = 7;
const _versionedKeyPrefix = 'diary_day_dashboard_v';
const _snapshot = PerUserPreference<StringPreference>(
  '$_versionedKeyPrefix$_cacheVersion',
  StringPreference.new,
);

/// Stores the last good diary dashboard snapshot of each day for instant
/// startup.
class DiaryDayDashboardCacheRepository {
  /// Creates the diary dashboard cache repository.
  const new();

  /// Reads the cached snapshot synchronously.
  DiaryDayDashboardSnapshot? readSync({
    required AppPreferences preferences,
    required String userId,
    required DateTime day,
  }) {
    final dayKey = localDayKey(day);
    final raw = _snapshot
        .forUser(userId, segment: dayKey)
        .readSync(preferences);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return null;
      }
      final json = Map<String, dynamic>.from(decoded);
      if (json['version'] != _cacheVersion ||
          json['user_id'] != userId ||
          json['day_key'] != dayKey) {
        return null;
      }
      final data = DiaryDayDashboardSnapshot.fromJson(
        Map<String, dynamic>.from(json['data'] as Map? ?? const {}),
      );
      if (localDayKey(data.selectedDay) != dayKey ||
          data.weekOverview.days.isEmpty) {
        return null;
      }
      return data;
    } on Object catch (error, stackTrace) {
      log(
        'Ignoring malformed diary dashboard cache.',
        name: _cacheLogName,
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Saves [data] and removes the entries of older cache versions.
  Future<bool> save({
    required AppPreferences preferences,
    required String userId,
    required DiaryDayDashboardSnapshot data,
  }) async {
    final dayKey = localDayKey(data.selectedDay);
    final encoded = jsonEncode(<String, dynamic>{
      'version': _cacheVersion,
      'user_id': userId,
      'day_key': dayKey,
      'data': data.toJson(),
    });
    final saved = await _snapshot
        .forUser(userId, segment: dayKey)
        .write(preferences, encoded);
    // Earlier versions used their own keys, which nothing reads anymore.
    for (final key in await preferences.keys()) {
      if (key.startsWith(_versionedKeyPrefix) && !_snapshot.owns(key)) {
        await StringPreference(key).remove(preferences);
      }
    }
    return saved;
  }
}

/// Provides the diary dashboard cache repository.
@riverpod
DiaryDayDashboardCacheRepository diaryDayDashboardCacheRepository(Ref ref) {
  return const DiaryDayDashboardCacheRepository();
}
