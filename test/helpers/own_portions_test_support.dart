import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:yamt/features/inventory/data/own_serving_portion_repository.dart';

/// An own-portion repository over an empty fake Firestore: the user named no
/// portion, and saving one works.
OwnServingPortionRepository emptyOwnPortions() => OwnServingPortionRepository(
  firestore: FakeFirebaseFirestore(),
  currentUserId: 'user-1',
);

/// Hands [emptyOwnPortions] to a container, for tests that fake only the
/// repository of the shared and last eaten amounts.
Override get noOwnPortions =>
    ownServingPortionRepositoryProvider.overrideWithValue(emptyOwnPortions());
