import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/auth/domain/user_profile.dart';
import 'package:yamt/features/inventory/application/inventory_quick_eat_data_providers.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/fake_signed_in_user.dart';
import '../../../support/prepared_meal_test_data.dart';

/// Every read of the Vorrat meals is a stream of its own, so a test says
/// when a read delivers and whether it fails.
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
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late _Reads repository;
  late ProviderContainer container;
  late List<AsyncValue<PreparedMeal?>> seen;
  late StreamController<FakeSignedInUser?> auth;

  UserProfile profileOf({String? displayName}) => UserProfile(
    uid: 'u1',
    householdId: 'h1',
    ownHouseholdId: 'h1',
    displayName: displayName,
  );

  setUp(() async {
    repository = _Reads();
    auth = StreamController<FakeSignedInUser?>();
    addTearDown(auth.close);
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        preparedMealRepositoryProvider.overrideWithValue(repository),
        authStateChangesProvider.overrideWith((ref) => auth.stream),
        // A new name in the account loads the profile again.
        userProfileProvider.overrideWith((ref) {
          final name = ref.watch(
            authStateChangesProvider.select(
              (user) => user.asData?.value?.displayName,
            ),
          );
          return Stream.value(profileOf(displayName: name));
        }),
      ],
    );
    addTearDown(container.dispose);
    auth.add(FakeSignedInUser('u1'));
    seen = [];
    addTearDown(
      container
          .listen(
            livePreparedMealProvider('m1'),
            (_, next) => seen.add(next),
            fireImmediately: true,
          )
          .close,
    );
    await _settle();
  });

  AsyncValue<PreparedMeal?> live() =>
      container.read(livePreparedMealProvider('m1'));

  /// The Vorrat is refreshed: the list is `AsyncData` while it loads.
  Future<void> reread() async {
    container.invalidate(preparedMealsProvider);
    await _settle();
  }

  /// The profile loads again: the list reloads as `AsyncLoading` that still
  /// carries the earlier list, which is what a new display name does.
  Future<void> rereadByProfile() async {
    auth.add(FakeSignedInUser('u1', displayName: 'Anna'));
    await _settle();
  }

  Future<void> deliver(
    int read,
    List<PreparedMeal> meals, {
    String? name,
  }) async {
    repository.reads[read].add(meals);
    await _settle();
  }

  PreparedMeal meal({String name = 'Soup'}) =>
      preparedMealTestData(id: 'm1', name: name);

  test('the first load is loading, then the meal is the data', () async {
    expect(live().isLoading, isTrue);
    expect(live().hasValue, isFalse);

    await deliver(0, [meal()]);

    expect(live().value?.name, 'Soup');
    expect(live().isLoading, isFalse);
  });

  test('a known meal stays the data while the list is read again, and the '
      'new list replaces it', () async {
    await deliver(0, [meal()]);
    seen.clear();

    await reread();
    expect(repository.reads, hasLength(2), reason: 'the list is read again');
    expect(live().value?.name, 'Soup');
    expect(live().isLoading, isFalse, reason: 'no loading in between');
    expect(live().hasError, isFalse);

    await deliver(1, [meal(name: 'Stew')]);
    expect(live().value?.name, 'Stew');
    expect(
      seen.where((state) => state.value == null),
      isEmpty,
      reason: 'the meal is never null or loading on the way',
    );
  });

  test('a known meal stays the data while a new display name reloads '
      'the list', () async {
    await deliver(0, [meal()]);
    seen.clear();

    await rereadByProfile();
    expect(repository.reads, hasLength(2), reason: 'the list is read again');
    expect(
      container.read(preparedMealsProvider).isLoading,
      isTrue,
      reason: 'the list itself is loading',
    );
    expect(live().value?.name, 'Soup');
    expect(live().hasError, isFalse);

    await deliver(1, [meal(name: 'Stew')]);
    expect(live().value?.name, 'Stew');
    expect(live().isLoading, isFalse);
    expect(
      seen.where((state) => state.value == null),
      isEmpty,
      reason: 'the meal is never null on the way',
    );
  });

  test('a meal the old list did not have is not reported gone before the '
      'new list is there', () async {
    await deliver(0, const []);
    expect(live().value, isNull);
    expect(live().hasValue, isTrue, reason: 'the list says: not there');

    await reread();
    expect(
      live().isLoading,
      isTrue,
      reason: 'still loading, not a settled "no such meal"',
    );
    expect(live().hasError, isFalse);

    await deliver(1, [meal()]);
    expect(live().isLoading, isFalse);
    expect(live().value?.name, 'Soup');
  });

  test('a known meal that the new list lacks is gone only when that list is '
      'there', () async {
    await deliver(0, [meal()]);
    await reread();
    expect(live().value?.name, 'Soup');

    await deliver(1, const []);

    expect(live().hasValue, isTrue);
    expect(live().value, isNull);
    expect(live().isLoading, isFalse);
  });

  test('a failed first load is an error', () async {
    repository.reads[0].addError(StateError('offline'));
    await _settle();

    expect(live().hasError, isTrue);
    expect(live().value, isNull);
  });

  test('a failed re-read is an error, also for a known meal', () async {
    await deliver(0, [meal()]);

    await reread();
    repository.reads[1].addError(StateError('offline'));
    await _settle();

    expect(live().hasError, isTrue);
  });
}
