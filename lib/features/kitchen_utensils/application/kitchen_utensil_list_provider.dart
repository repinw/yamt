import 'dart:async';

import 'package:riverpod/riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/household/application/household_key_session.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_repository.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil_rules.dart';

part 'kitchen_utensil_list_provider.g.dart';

/// Watches the saved kitchen utensils, newest first. It stays loading while
/// the household key loads, so a list read before stays its value.
@riverpod
Stream<List<KitchenUtensil>> kitchenUtensilList(Ref ref) {
  final repository = ref.watch(kitchenUtensilRepositoryProvider);
  // Until the household key is there the repository reads empty. This stream
  // never emits; the build for the settled key replaces it.
  if (ref.watch(householdKeySessionProvider.select((key) => key.isLoading))) {
    return Stream.fromFuture(Completer<List<KitchenUtensil>>().future);
  }
  return repository.watchAll().map(sortKitchenUtensils);
}
