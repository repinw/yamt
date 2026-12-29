import 'package:riverpod/riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/auth/data/auth_service.dart';

part 'household_scope_provider.g.dart';

/// The household that the profile names as active, or `null` while signed
/// out or before the own household exists.
@riverpod
String? householdDataOwnerUserId(Ref ref) {
  final user = ref.watch(authStateChangesProvider).asData?.value;
  if (user == null) {
    return null;
  }
  return ref.watch(
    userProfileProvider.select((profile) => profile.asData?.value?.householdId),
  );
}

/// The own household of the signed-in user, or `null` while signed out or
/// before it exists.
@riverpod
String? ownHouseholdId(Ref ref) {
  final user = ref.watch(authStateChangesProvider).asData?.value;
  if (user == null) {
    return null;
  }
  return ref.watch(
    userProfileProvider.select(
      (profile) => profile.asData?.value?.ownHouseholdId,
    ),
  );
}

/// The id of the household whose data the user sees now: the one that the
/// profile names, or `null` while there is none.
@riverpod
String? activeHouseholdId(Ref ref) {
  final householdId = ref.watch(householdDataOwnerUserIdProvider)?.trim();
  return householdId == null || householdId.isEmpty ? null : householdId;
}

/// Waits until the signed-in user's profile has resolved before household
/// scoped data controllers choose a household.
///
/// Firebase sends a new `User` with every new sign-in token. Only another
/// account, or a profile that loads, builds the caller again: its list would
/// load anew and be gone for a moment.
///
/// Must only be called directly inside a provider's build method to correctly
/// register dependencies.
Future<void> waitForHouseholdDataOwnerProfile(Ref ref) async {
  final uid = ref.watch(
    authStateChangesProvider.select((auth) => auth.asData?.value?.uid),
  );
  if (uid == null) {
    return;
  }

  final isLoading = ref.watch(
    userProfileProvider.select((profile) => profile.isLoading),
  );
  if (!isLoading) {
    return;
  }

  // Only while it loads: the build that finds it loaded does not watch this.
  await ref.watch(userProfileProvider.future);
}
