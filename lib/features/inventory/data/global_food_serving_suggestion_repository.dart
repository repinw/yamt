import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/inventory/data/'
    'firestore_global_food_serving_suggestion_repository.dart';
import 'package:yamt/features/inventory/domain/'
    'global_food_serving_suggestion.dart';
import 'package:yamt/features/inventory/domain/'
    'global_food_serving_suggestion_repository_contract.dart';

export 'package:yamt/features/inventory/domain/'
    'global_food_serving_suggestion_repository_contract.dart';

part 'global_food_serving_suggestion_repository.g.dart';

/// The global food serving suggestion repository provider.
@riverpod
GlobalFoodServingSuggestionRepository globalFoodServingSuggestionRepository(
  Ref ref,
) {
  final firestore = ref.watch(firebaseFirestoreProvider);
  final currentUserId = ref.watch(authStateChangesProvider).asData?.value?.uid;
  if (firestore == null) {
    return const _UnavailableGlobalFoodServingSuggestionRepository();
  }
  return FirestoreGlobalFoodServingSuggestionRepository(
    firestore: firestore,
    currentUserId: currentUserId,
  );
}

class _UnavailableGlobalFoodServingSuggestionRepository
    implements GlobalFoodServingSuggestionRepository {
  const new();

  @override
  Future<GlobalFoodServingSuggestionSet> readSuggestions({
    required String foodFingerprint,
    String? globalFoodItemId,
    int limit = 5,
  }) async {
    return const GlobalFoodServingSuggestionSet.empty();
  }

  @override
  Future<List<ServingSizeSuggestion>> readOwnPortions({
    required String foodFingerprint,
  }) async => const [];

  @override
  Future<void> recordSelection({
    required String foodFingerprint,
    required double amount,
    required double totalAmount,
    required ConsumedUnit unit,
    required DateTime selectedAt,
    String? globalFoodItemId,
    String? label,
    bool share = true,
  }) async {}

  @override
  Future<void> saveOwnPortion({
    required String foodFingerprint,
    required double amount,
    required ConsumedUnit unit,
    required String label,
    required DateTime savedAt,
    String? globalFoodItemId,
  }) async {
    throw StateError('Firestore is unavailable.');
  }

  @override
  Future<void> deleteOwnPortion({
    required String foodFingerprint,
    required String label,
  }) async {
    throw StateError('Firestore is unavailable.');
  }
}
