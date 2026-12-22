import 'dart:async';

import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/features/calories/data/burn_week_run_state_repository.dart';
import 'package:yamt/features/calories/data/calorie_log_repository_contract.dart';
import 'package:yamt/features/calories/data/'
    'calorie_product_cache_repository_contract.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/domain/burn_week_run_state.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/calorie_product_lookup_models.dart';
import 'package:yamt/features/health/data/health_connection_service.dart';
import 'package:yamt/features/health/data/health_weight_service.dart';
import 'package:yamt/features/health/data/manual_health_weight_repository.dart';
import 'package:yamt/features/health/domain/health_connection_models.dart';
import 'package:yamt/features/health/domain/health_weight_sample.dart';
import 'package:yamt/features/health/domain/manual_health_weight_entry.dart';

class FakeCalorieLogRepository implements CalorieLogRepositoryContract {
  new({List<CalorieEntry>? initialEntries})
    : _entries = initialEntries ?? <CalorieEntry>[];

  final List<CalorieEntry> _entries;
  final _changes = StreamController<void>.broadcast();
  final Map<String, StreamController<List<CalorieEntry>>> _controllersByDay =
      <String, StreamController<List<CalorieEntry>>>{};

  Object? watchError;
  bool saveShouldFail = false;

  /// When set, saves wait for this future before they complete.
  Future<void>? saveGate;
  bool deleteShouldFail = false;
  Duration initialEmissionDelay = Duration.zero;
  Future<List<CalorieEntry>> Function(DateTime day)? onReadEntriesForDay;
  Future<List<CalorieEntry>> Function(
    DateTime startInclusive,
    DateTime endExclusive,
  )?
  onReadEntriesInRange;
  Future<DateTime?> Function()? onReadFirstEntryDate;

  /// The start day of every [watchEntriesFrom] subscription, in order.
  final List<DateTime> watchEntriesFromStarts = <DateTime>[];

  /// The start day of every [readEntriesInRange] call, in order.
  final List<DateTime> readEntriesInRangeStarts = <DateTime>[];

  /// When set, replaces the stream of [watchEntriesFrom].
  Stream<List<CalorieEntry>> Function(DateTime startInclusive)?
  onWatchEntriesFrom;

  List<CalorieEntry> get entries => List<CalorieEntry>.unmodifiable(_entries);

  @override
  Stream<List<CalorieEntry>> watchEntriesForDay(DateTime day) {
    if (watchError != null) {
      return Stream<List<CalorieEntry>>.error(watchError!);
    }

    final normalizedDay = _normalize(day);
    final key = _dayKey(normalizedDay);

    return Stream<List<CalorieEntry>>.multi((controller) {
      Timer? initialEmissionTimer;
      Future<void> emitInitial() async {
        if (!controller.isClosed) {
          final entries = await readEntriesForDay(normalizedDay);
          if (!controller.isClosed) {
            controller.add(entries);
          }
        }
      }

      if (initialEmissionDelay == Duration.zero) {
        unawaited(emitInitial());
      } else {
        initialEmissionTimer = Timer(initialEmissionDelay, emitInitial);
      }
      final streamSubscription = _controllerFor(key).stream.listen(
        controller.add,
        onError: controller.addError,
        onDone: controller.close,
      );
      controller.onCancel = () {
        initialEmissionTimer?.cancel();
        unawaited(streamSubscription.cancel());
      };
    });
  }

  @override
  Stream<List<CalorieEntry>> watchEntriesFrom(DateTime startInclusive) {
    final override = onWatchEntriesFrom;
    if (override != null) return override(startInclusive);
    final start = _normalize(startInclusive);
    watchEntriesFromStarts.add(start);
    List<CalorieEntry> current() => [
      for (final entry in _entries)
        if (!entry.loggedAt.isBefore(start)) entry,
    ]..sort((left, right) => left.loggedAt.compareTo(right.loggedAt));
    return Stream<List<CalorieEntry>>.multi((controller) {
      controller.add(current());
      final subscription = _changes.stream.listen(
        (_) => controller.add(current()),
      );
      controller.onCancel = subscription.cancel;
    });
  }

  @override
  Future<List<CalorieEntry>> readEntriesForDay(DateTime day) async {
    final normalizedDay = _normalize(day);
    final customReader = onReadEntriesForDay;
    if (customReader != null) {
      return await customReader(normalizedDay);
    }
    return _entriesForDay(normalizedDay);
  }

  @override
  Future<List<CalorieEntry>> readEntriesInRange({
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) async {
    final start = _normalize(startInclusive);
    final end = _normalize(endExclusive);
    readEntriesInRangeStarts.add(start);
    final customReader = onReadEntriesInRange;
    if (customReader != null) {
      return await customReader(start, end);
    }
    final entries =
        _entries
            .where((entry) {
              final loggedAt = entry.loggedAt;
              return !loggedAt.isBefore(start) && loggedAt.isBefore(end);
            })
            .toList(growable: false)
          ..sort((left, right) => left.loggedAt.compareTo(right.loggedAt));
    return entries;
  }

  @override
  Future<DateTime?> readFirstEntryDate() async {
    final customReader = onReadFirstEntryDate;
    if (customReader != null) {
      return await customReader();
    }
    if (_entries.isEmpty) {
      return null;
    }
    final sorted = List<CalorieEntry>.from(_entries)
      ..sort((left, right) => left.loggedAt.compareTo(right.loggedAt));
    return sorted.first.loggedAt;
  }

  @override
  Future<void> saveEntry(CalorieEntry entry) => saveEntryForCurrentUser(entry);

  @override
  Future<void> saveEntryForCurrentUser(CalorieEntry entry) async {
    await saveGate;
    if (saveShouldFail) {
      throw StateError('saveShouldFail');
    }

    final index = _entries.indexWhere((item) => item.id == entry.id);
    if (index >= 0) {
      _entries[index] = entry;
    } else {
      _entries.add(entry);
    }
    _emitDay(_normalize(entry.loggedAt));
  }

  @override
  Future<bool> deleteEntry(String entryId) async {
    if (deleteShouldFail) {
      return false;
    }

    final index = _entries.indexWhere((item) => item.id == entryId);
    if (index < 0) {
      return true;
    }

    final removed = _entries.removeAt(index);
    _emitDay(_normalize(removed.loggedAt));
    return true;
  }

  @override
  CalorieEntry? cachedById(String entryId) => null;

  @override
  Future<bool> updateEntryIcon(String entryId, ItemIconToStore icon) async {
    final entry = await getById(entryId);
    if (entry == null) return false;
    final next = storedWithIcon(entry.toJson(), icon);
    if (next != null) await saveEntry(CalorieEntry.fromJson(next));
    return true;
  }

  @override
  Future<CalorieEntry?> getById(String entryId) async {
    final index = _entries.indexWhere((entry) => entry.id == entryId);
    if (index < 0) {
      return null;
    }
    return _entries[index];
  }

  Future<void> dispose() async {
    for (final controller in _controllersByDay.values) {
      await controller.close();
    }
    await _changes.close();
  }

  List<CalorieEntry> _entriesForDay(DateTime day) {
    final entries =
        _entries
            .where((entry) {
              return entry.loggedAt.year == day.year &&
                  entry.loggedAt.month == day.month &&
                  entry.loggedAt.day == day.day;
            })
            .toList(growable: false)
          ..sort((left, right) => left.loggedAt.compareTo(right.loggedAt));
    return entries;
  }

  void _emitDay(DateTime day) {
    if (!_changes.isClosed) _changes.add(null);
    final key = _dayKey(day);
    final controller = _controllersByDay[key];
    if (controller == null || controller.isClosed) {
      return;
    }

    controller.add(_entriesForDay(day));
  }

  StreamController<List<CalorieEntry>> _controllerFor(String key) {
    return _controllersByDay.putIfAbsent(
      key,
      StreamController<List<CalorieEntry>>.broadcast,
    );
  }

  DateTime _normalize(DateTime day) {
    return DateTime(day.year, day.month, day.day);
  }

  String _dayKey(DateTime day) {
    return '${day.year}-${day.month}-${day.day}';
  }
}

class FakeCalorieSettingsRepository implements CalorieSettingsRepository {
  new({CalorieGoalSettings? initialSettings})
    : _settings = initialSettings ?? const CalorieGoalSettings.empty();

  CalorieGoalSettings _settings;
  final _controller = StreamController<CalorieGoalSettings>.broadcast();
  bool saveShouldFail = false;
  Exception? readError;
  Future<void> Function(CalorieGoalSettings settings)? onSaveSettings;

  @override
  Stream<CalorieGoalSettings> watchSettings() {
    return Stream<CalorieGoalSettings>.multi((controller) {
      controller.add(_settings);
      final subscription = _controller.stream.listen(
        controller.add,
        onError: controller.addError,
        onDone: controller.close,
      );
      controller.onCancel = () {
        unawaited(subscription.cancel());
      };
    });
  }

  @override
  Future<CalorieGoalSettings> readSettings() async {
    final readError = this.readError;
    if (readError != null) {
      throw readError;
    }
    return _settings;
  }

  @override
  Future<void> saveSettings(CalorieGoalSettings settings) async {
    if (saveShouldFail) {
      throw StateError('Saving calorie settings failed.');
    }
    final onSaveSettings = this.onSaveSettings;
    if (onSaveSettings != null) {
      await onSaveSettings(settings);
    }

    _settings = settings;
    _controller.add(_settings);
  }

  Future<void> dispose() {
    return _controller.close();
  }
}

class FakeHealthConnectionService implements HealthConnectionService {
  new(this.status);

  final HealthConnectionStatus status;
  int requestAuthorizationCallCount = 0;
  int requestHistoryAuthorizationCallCount = 0;
  int installHealthConnectCallCount = 0;
  int openAppPermissionSettingsCallCount = 0;
  int openHealthPermissionSettingsCallCount = 0;
  int openHealthAppCallCount = 0;

  @override
  Future<HealthDisconnectResult> disconnect() async {
    return HealthDisconnectResult.disconnected;
  }

  @override
  Future<void> installHealthConnect() async {
    installHealthConnectCallCount += 1;
  }

  @override
  Future<void> openAppPermissionSettings() async {
    openAppPermissionSettingsCallCount += 1;
  }

  @override
  Future<void> openHealthPermissionSettings() async {
    openHealthPermissionSettingsCallCount += 1;
  }

  @override
  Future<void> openHealthApp() async {
    openHealthAppCallCount += 1;
  }

  @override
  Future<HealthConnectionStatus> loadStatus() async => status;

  @override
  Future<HealthConnectionStatus> requestAuthorization() async {
    requestAuthorizationCallCount += 1;
    return status;
  }

  @override
  Future<HealthConnectionStatus> requestHistoryAuthorization() async {
    requestHistoryAuthorizationCallCount += 1;
    return status;
  }
}

class FakeHealthWeightService implements HealthWeightService {
  new(this.samples);

  final List<HealthWeightSample> samples;
  final List<HealthWeightSample> deletedSamples = <HealthWeightSample>[];

  int get deleteWeightSampleCallCount => deletedSamples.length;

  @override
  Future<List<HealthWeightSample>> loadWeightSamples({
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) async {
    return samples
        .where(
          (sample) =>
              !sample.recordedAt.isBefore(startInclusive) &&
              sample.recordedAt.isBefore(endExclusive),
        )
        .toList(growable: false);
  }

  @override
  Future<bool> deleteWeightSample(HealthWeightSample sample) async {
    deletedSamples.add(sample);
    return true;
  }

  @override
  Future<bool> saveWeightSample({
    required DateTime recordedAt,
    required double weightKg,
  }) async {
    return true;
  }
}

class FakeManualHealthWeightRepository implements ManualHealthWeightRepository {
  new(this.entries, {this.ready});

  final List<ManualHealthWeightEntry> entries;

  /// Holds every read back until it completes, like a slow load.
  final Future<void>? ready;
  final List<ManualHealthWeightEntry> deletedEntries =
      <ManualHealthWeightEntry>[];

  /// Makes every delete throw.
  bool failDeletes = false;

  @override
  Future<void> deleteEntry(ManualHealthWeightEntry entry) async {
    if (failDeletes) {
      throw StateError('delete failed');
    }
    deletedEntries.add(entry);
    entries.removeWhere((existing) => existing.storageId == entry.storageId);
  }

  @override
  Future<ManualHealthWeightEntry> updateEntry(
    ManualHealthWeightEntry previous,
    ManualHealthWeightEntry next,
  ) async {
    entries.removeWhere((existing) => existing.storageId == previous.storageId);
    await saveEntry(next);
    return next;
  }

  @override
  Future<List<ManualHealthWeightEntry>> readEntries() async {
    await ready;
    return entries;
  }

  @override
  Future<bool> saveEntry(ManualHealthWeightEntry entry) async {
    entries
      ..removeWhere((existing) => existing.storageId == entry.storageId)
      ..add(entry)
      ..sort((left, right) => left.at.compareTo(right.at));
    return true;
  }
}

class FakeCalorieProductCacheRepository
    implements CalorieProductCacheRepositoryContract {
  final Map<String, CalorieProductProfile> global =
      <String, CalorieProductProfile>{};
  final Map<String, CalorieProductProfile> overrides =
      <String, CalorieProductProfile>{};
  final List<String> savedOverrideReasons = <String>[];
  int saveUserOverrideCallCount = 0;
  bool saveUserOverrideShouldFail = false;
  bool saveUserOverrideShouldThrow = false;

  @override
  Future<CalorieProductProfile?> readGlobalProduct(String barcode) async {
    return global[barcode];
  }

  @override
  Future<CalorieProductProfile?> readUserOverride(String barcode) async {
    return overrides[barcode];
  }

  @override
  Future<bool> saveGlobalProduct(CalorieProductProfile profile) async {
    global[profile.barcode] = profile;
    return true;
  }

  @override
  Future<bool> saveUserOverride({
    required CalorieProductProfile profile,
    required String reason,
  }) async {
    saveUserOverrideCallCount += 1;
    if (saveUserOverrideShouldThrow) {
      throw StateError('save override failed');
    }
    if (saveUserOverrideShouldFail) {
      return false;
    }
    overrides[profile.barcode] = profile;
    savedOverrideReasons.add(reason);
    return true;
  }
}

class FakeBurnWeekRunStateRepository implements BurnWeekRunStateRepository {
  new([this.state = const BurnWeekRunState.initial()]);

  BurnWeekRunState state;

  @override
  Future<BurnWeekRunState> readState() async => state;

  @override
  Future<bool> saveState(BurnWeekRunState nextState) async {
    state = nextState;
    return true;
  }
}
