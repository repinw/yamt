import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/preferences/preference_key.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/household/application/household_key_session.dart';

part 'shopping_shelf_choice_repository.g.dart';

const _householdsCollection = 'households';
const _choicesCollection = 'shopping_shelf_choices';
const _choicesDocument = 'all';

/// The household whose stored shelf choices this device has deleted.
const _deletedFor = StringPreference('shopping_shelf_choices_deleted_for');

/// The stored shelf choices of the current household.
@riverpod
ShoppingShelfChoiceRepository shoppingShelfChoiceRepository(Ref ref) {
  ref.watch(authStateChangesProvider);
  return ShoppingShelfChoiceRepository(
    firestore: ref.watch(firebaseFirestoreProvider),
    householdCipher: ref.watch(householdCipherProvider),
  );
}

/// What is left of the shelves: the document in which a household stored which
/// shelf it chose per product, so that [deleteStoredChoices] can remove it.
class ShoppingShelfChoiceRepository {
  /// Creates an instance.
  new({
    required FirebaseFirestore? firestore,
    required HouseholdCipher? householdCipher,
  }) : _householdId = householdCipher?.householdId,
       _document = firestore == null || householdCipher == null
           ? null
           : firestore
                 .collection(_householdsCollection)
                 .doc(householdCipher.householdId)
                 .collection(_choicesCollection)
                 .doc(_choicesDocument);

  final String? _householdId;
  final DocumentReference<Map<String, dynamic>>? _document;

  /// Temporary migration, added in 3.12.0: removed in 3.15.0. Deletes the
  /// shelf choices the household stored, once per household on this device,
  /// which [preferences] remembers. Throws when nothing was deleted, also a
  /// [StateError] while signed out or without the household key. Offline it
  /// only returns once the server has answered, so the caller must not wait
  /// for it.
  Future<void> deleteStoredChoices(AppPreferences preferences) async {
    final document = _document;
    final householdId = _householdId;
    if (document == null || householdId == null) {
      throw StateError('No signed-in household to delete shelf choices of.');
    }
    if (await _deletedFor.read(preferences) == householdId) return;
    await document.delete();
    // A device that does not save this deletes nothing again next time.
    await _deletedFor.write(preferences, householdId);
  }
}
