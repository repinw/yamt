import 'package:yamt/core/domain/known_item_icons.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';

/// Defines calorie log repository contract.
abstract interface class CalorieLogRepositoryContract {
  /// Watch entries for day.
  Stream<List<CalorieEntry>> watchEntriesForDay(DateTime day);

  /// Watches every entry from [startInclusive] on. The first list comes from
  /// the local cache when it has one, later lists follow each change. A
  /// failed read is delivered as an error, never as an empty list.
  Stream<List<CalorieEntry>> watchEntriesFrom(DateTime startInclusive);

  /// Read entries for day.
  Future<List<CalorieEntry>> readEntriesForDay(DateTime day);

  /// Read entries in range. A failed read throws, never returns an empty list.
  Future<List<CalorieEntry>> readEntriesInRange({
    required DateTime startInclusive,
    required DateTime endExclusive,
  });

  /// Read first entry date, or `null` without entries. A failed read throws.
  Future<DateTime?> readFirstEntryDate();

  /// Saves the entry. Throws when it cannot be staged or while no user is
  /// signed in.
  Future<void> saveEntry(CalorieEntry entry);

  /// Saves the entry for the current user, ignoring any user id on the draft
  /// entry. Throws like [saveEntry].
  Future<void> saveEntryForCurrentUser(CalorieEntry entry);

  /// Delete entry. Does not wait for the server, so it also works offline.
  Future<bool> deleteEntry(String entryId);

  /// Gets the entry, or `null` when it does not exist or no user is signed
  /// in. A failed read throws.
  Future<CalorieEntry?> getById(String entryId);

  /// Stores the drawn icon [icon] on the entry [entryId] while it is still
  /// called like that and has no named icon. Saving an icon is no change of
  /// the user: nothing else changes, also not the time of the last update.
  /// It reads the entry again on the server, so false means the server does
  /// not have it (yet). Throws when that fails, as it does offline, and while
  /// signed out.
  Future<bool> updateEntryIcon(String entryId, ItemIconToStore icon);

  /// Last known copy of an entry that this repository read or wrote, or
  /// `null`. Never reaches the backend, so screens can open without waiting.
  CalorieEntry? cachedById(String entryId);
}
