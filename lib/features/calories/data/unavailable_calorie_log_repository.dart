import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/features/calories/data/calorie_log_repository_contract.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';

/// Calorie log used when Firestore is not available. It stores nothing.
class UnavailableCalorieLogRepository implements CalorieLogRepositoryContract {
  /// Creates an unavailable calorie log repository.
  const new();

  @override
  Stream<List<CalorieEntry>> watchEntriesForDay(DateTime day) {
    return Stream<List<CalorieEntry>>.value(const <CalorieEntry>[]);
  }

  @override
  Stream<List<CalorieEntry>> watchEntriesFrom(DateTime startInclusive) {
    return Stream<List<CalorieEntry>>.value(const <CalorieEntry>[]);
  }

  @override
  Future<List<CalorieEntry>> readEntriesForDay(DateTime day) async {
    return const <CalorieEntry>[];
  }

  @override
  Future<List<CalorieEntry>> readEntriesInRange({
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) async {
    return const <CalorieEntry>[];
  }

  @override
  Future<DateTime?> readFirstEntryDate() async {
    return null;
  }

  @override
  Future<void> saveEntry(CalorieEntry entry) => saveEntryForCurrentUser(entry);

  @override
  Future<void> saveEntryForCurrentUser(CalorieEntry entry) async {
    throw StateError('The calorie log is unavailable and stores nothing.');
  }

  @override
  Future<bool> updateEntryIcon(String entryId, ItemIconToStore icon) async {
    throw StateError('The calorie log is unavailable and stores nothing.');
  }

  @override
  Future<bool> deleteEntry(String entryId) async {
    return false;
  }

  @override
  Future<CalorieEntry?> getById(String entryId) async {
    return null;
  }

  @override
  CalorieEntry? cachedById(String entryId) => null;
}
