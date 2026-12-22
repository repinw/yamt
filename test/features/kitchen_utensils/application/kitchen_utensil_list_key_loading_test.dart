import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/household/application/household_key_session.dart';
import 'package:yamt/features/household/domain/household_key_state.dart';
import 'package:yamt/features/kitchen_utensils/application/'
    'kitchen_utensil_list_provider.dart';
import 'package:yamt/features/kitchen_utensils/data/'
    'kitchen_utensil_repository.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';

import '../../../helpers/fake_kitchen_utensil_repository.dart';

/// A household key whose loads a test settles one by one.
class _Key extends HouseholdKeySession {
  final loads = <Completer<HouseholdKeyState>>[];

  @override
  Future<HouseholdKeyState> build() {
    final load = Completer<HouseholdKeyState>();
    loads.add(load);
    return load.future;
  }
}

final _topf = KitchenUtensil(
  id: 'u-1',
  name: 'Topf',
  weightGrams: 500,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

Future<void> _settle() async {
  for (var i = 0; i < 8; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late _Key key;
  late FakeKitchenUtensilRepository repository;
  late ProviderContainer container;

  setUp(() {
    key = _Key();
    repository = FakeKitchenUtensilRepository([_topf]);
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        householdKeySessionProvider.overrideWith(() => key),
        kitchenUtensilRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(container.listen(householdKeySessionProvider, (_, _) {}).close);
    addTearDown(container.listen(kitchenUtensilListProvider, (_, _) {}).close);
  });

  AsyncValue<List<KitchenUtensil>> list() =>
      container.read(kitchenUtensilListProvider);

  test('the list stays loading while the household key loads', () async {
    await _settle();

    expect(list().isLoading, isTrue);
    expect(list().hasValue, isFalse);
  });

  test('an earlier list stays the value while the key loads again', () async {
    await _settle();
    key.loads.last.complete(const HouseholdKeyUnavailable());
    await _settle();
    expect(list().value?.map((u) => u.id), ['u-1']);
    expect(list().isLoading, isFalse);

    // The key loads again, and the repository meanwhile reads empty.
    repository.utensils = const [];
    container.invalidate(householdKeySessionProvider);
    await _settle();

    expect(list().isLoading, isTrue, reason: 'loading, not settled empty');
    expect(list().value?.map((u) => u.id), [
      'u-1',
    ], reason: 'the earlier list stays the value');
  });

  for (final (label, state) in <(String, HouseholdKeyState)>[
    ('is unavailable', const HouseholdKeyUnavailable()),
    ('needs a restore', const HouseholdKeyRestoreRequired(householdId: 'h1')),
  ]) {
    test('a settled key that $label gives an empty list', () async {
      repository.utensils = const [];
      await _settle();
      expect(list().isLoading, isTrue);

      key.loads.last.complete(state);
      await _settle();

      expect(list().isLoading, isFalse);
      expect(list().hasError, isFalse);
      expect(list().value, isEmpty);
    });
  }
}
