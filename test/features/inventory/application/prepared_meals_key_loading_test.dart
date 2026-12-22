import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/domain/user_profile.dart';
import 'package:yamt/features/household/application/household_key_session.dart';
import 'package:yamt/features/household/domain/household_key_state.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_quick_eat_data_providers.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/fake_signed_in_user.dart';
import '../../../support/prepared_meal_test_data.dart';

/// A household key whose load a test settles.
class _Key extends HouseholdKeySession {
  final _loading = Completer<HouseholdKeyState>();

  /// Settles the load with [state].
  void settle(HouseholdKeyState state) => _loading.complete(state);

  @override
  Future<HouseholdKeyState> build() => _loading.future;
}

/// Every read of the meals is a stream of its own that a test feeds.
class _Reads extends FakePreparedMealRepository {
  final reads = <StreamController<List<PreparedMeal>>>[];

  @override
  Stream<List<PreparedMeal>> watchAll() {
    final read = StreamController<List<PreparedMeal>>();
    reads.add(read);
    return read.stream;
  }
}

Future<void> _settle() async {
  for (var i = 0; i < 8; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late _Key key;
  late _Reads repository;
  late StreamController<UserProfile?> profile;
  late ProviderContainer container;

  UserProfile profileOf(String household) =>
      UserProfile(uid: 'u1', householdId: household, ownHouseholdId: 'h1');

  setUp(() {
    key = _Key();
    repository = _Reads();
    profile = StreamController<UserProfile?>();
    addTearDown(profile.close);
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        householdKeySessionProvider.overrideWith(() => key),
        preparedMealRepositoryProvider.overrideWithValue(repository),
        authStateChangesProvider.overrideWith(
          (ref) => Stream.value(FakeSignedInUser('u1')),
        ),
        userProfileProvider.overrideWith((ref) => profile.stream),
      ],
    );
    addTearDown(container.dispose);
    profile.add(profileOf('h1'));
  });

  AsyncValue<List<PreparedMeal>> meals() =>
      container.read(preparedMealsProvider);

  test('the meals stay loading while the household key loads', () async {
    addTearDown(container.listen(preparedMealsProvider, (_, _) {}).close);
    await _settle();

    expect(meals().isLoading, isTrue);
    expect(meals().hasValue, isFalse);
    expect(
      repository.reads,
      isEmpty,
      reason: 'no read of an empty household stands in for the Vorrat',
    );
  });

  for (final (label, state) in <(String, HouseholdKeyState)>[
    ('is unavailable', const HouseholdKeyUnavailable()),
    ('needs a restore', const HouseholdKeyRestoreRequired(householdId: 'h1')),
  ]) {
    test('a settled key that $label gives an empty list', () async {
      addTearDown(container.listen(preparedMealsProvider, (_, _) {}).close);
      await _settle();
      expect(meals().isLoading, isTrue);

      key.settle(state);
      await _settle();
      // The repository without a household reads empty at once.
      repository.reads.last.add(const []);
      await _settle();

      expect(meals().isLoading, isFalse);
      expect(meals().value, isEmpty);
      expect(meals().hasError, isFalse);
    });
  }

  test(
    'a known meal is not carried across a direct household switch',
    () async {
      key.settle(const HouseholdKeyUnavailable());
      final live = livePreparedMealProvider('m1');
      addTearDown(container.listen(live, (_, _) {}).close);
      await _settle();
      repository.reads.last.add([preparedMealTestData(id: 'm1', name: 'Soup')]);
      await _settle();
      expect(container.read(live).value?.name, 'Soup');

      profile.add(profileOf('h2'));
      await _settle();

      expect(repository.reads, hasLength(2), reason: 'h2 is read');
      expect(
        container.read(live).value,
        isNull,
        reason: 'the meal of h1 is not shown for h2',
      );
      expect(container.read(live).isLoading, isTrue);

      repository.reads.last.add(const []);
      await _settle();
      expect(container.read(live).value, isNull);
      expect(container.read(live).isLoading, isFalse, reason: 'gone for h2');
    },
  );
}
