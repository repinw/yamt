import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/inventory/data/firestore_global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository_contract.dart';

export 'firestore_global_food_item_repository.dart';
export 'global_food_item_repository_contract.dart';

part 'global_food_item_repository.g.dart';

/// Global food item repository.
@riverpod
GlobalFoodItemRepository globalFoodItemRepository(Ref ref) {
  final firestore = ref.watch(firebaseFirestoreProvider);
  final currentUserId = ref.watch(authStateChangesProvider).asData?.value?.uid;
  return FirestoreGlobalFoodItemRepository(
    firestore: firestore,
    currentUserId: currentUserId,
  );
}
