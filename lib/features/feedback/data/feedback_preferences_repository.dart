import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/preferences/preference_key.dart';

part 'feedback_preferences_repository.g.dart';

const _shakeEnabled = FlagPreference.intSwitch(
  'feedback_shake_enabled_v1',
  whenMissing: true,
);

const _seenNews = PerUserPreference<StringPreference>(
  'feedback_seen_news_v1',
  StringPreference.new,
);

/// Remembers on this device whether shaking opens feedback, and which news
/// about the own reports each account has seen.
class FeedbackPreferencesRepository {
  /// Creates the repository on the device [_preferences].
  const new(this._preferences);

  final AppPreferences _preferences;

  /// Whether shaking the phone asks for feedback.
  bool isShakeEnabled() => _shakeEnabled.isOnSync(_preferences);

  /// Turns shaking on or off. Throws when the device does not save it.
  Future<void> saveShakeEnabled({required bool enabled}) async {
    if (!await _shakeEnabled.set(_preferences, on: enabled)) {
      throw StateError('The device did not save the shake switch.');
    }
  }

  /// The time of the latest news the account [uid] has seen, or null.
  DateTime? seenNewsAt(String uid) {
    final stored = _seenNews.forUser(uid).readSync(_preferences);
    return stored == null ? null : DateTime.parse(stored);
  }

  /// Remembers that the account [uid] saw the news up to [newsAt]. Throws when
  /// the device does not save it.
  Future<void> saveSeenNewsAt(String uid, DateTime newsAt) async {
    final saved = await _seenNews
        .forUser(uid)
        .write(_preferences, newsAt.toUtc().toIso8601String());
    if (!saved) throw StateError('The device did not save the seen news.');
  }
}

/// Provides the [FeedbackPreferencesRepository].
@riverpod
FeedbackPreferencesRepository feedbackPreferencesRepository(Ref ref) =>
    FeedbackPreferencesRepository(ref.watch(appPreferencesProvider));
