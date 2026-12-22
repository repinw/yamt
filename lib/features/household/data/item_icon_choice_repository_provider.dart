import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/data/item_icon_choice_repository.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/household/application/household_key_session.dart';

part 'item_icon_choice_repository_provider.g.dart';

/// The own icon choices of the current household and user. It is not beside
/// the class, because `lib/core` cannot read the keys of the two.
@riverpod
ItemIconChoiceRepository itemIconChoiceRepository(Ref ref) {
  final household = ref.watch(householdCipherProvider);
  final user = ref.watch(userDataCipherProvider);
  return ItemIconChoiceRepository(
    firestore: ref.watch(firebaseFirestoreProvider),
    household: household == null
        ? null
        : (id: household.householdId, cipher: household.cipher),
    user: user == null ? null : (id: user.uid, cipher: user.cipher),
  );
}
