// P41, P40: the names of the Fassungen cannot be read when "Als neue Fassung"
// is tapped: the sheet shows the failure and stays open, nothing is saved.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/data/recipe_version_repository.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import 'p33_harness.dart';

// A Kochbuch whose Fassungen read fine until [breakReading] is called, then
// the open read fails, as when the connection breaks.
class _Breaking extends RecipeVersionRepository {
  new({required super.scope});

  final _broken = StreamController<void>();

  bool _unreadable = false;

  /// From now on every read fails, also one of a fresh subscriber.
  void breakReading() {
    _unreadable = true;
    _broken.add(null);
  }

  @override
  Future<List<RecipeVersion>> readAll() =>
      _unreadable ? Future.error(StateError('unreadable')) : super.readAll();

  @override
  Stream<List<RecipeVersion>> watchAll() async* {
    if (_unreadable) {
      yield* Stream<List<RecipeVersion>>.error(StateError('unreadable'));
      return;
    }
    yield await readAll();
    await for (final _ in _broken.stream) {
      yield* Stream<List<RecipeVersion>>.error(StateError('unreadable'));
    }
  }
}

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  testWidgets('P41: the names cannot be read when saving: the sheet says '
      'it could not save, stays open, nothing is saved', (tester) async {
    final repository = _Breaking(scope: scopeOf(harness));
    harness.extraOverrides = [
      recipeVersionRepositoryProvider.overrideWithValue(repository),
    ];
    await openEnd(tester, harness, changedRun());
    await finishCooking(tester, harness);
    await tapAndIdle(tester, harness, find.byKey(versionKeepKey));
    expect(find.byKey(saveSheetKey), findsOneWidget);

    repository.breakReading();
    await harness.idle(tester);
    await tapAndIdle(tester, harness, find.text('Als neue Fassung'));

    expect(
      find.descendant(
        of: find.byKey(saveSheetKey),
        matching: find.text('Wir konnten die Fassung nicht speichern.'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(saveSheetKey), findsOneWidget);
    expect(await storedVersions(tester, harness), isEmpty);
    expect(find.byKey(versionSavedKey), findsNothing);
  });
}
