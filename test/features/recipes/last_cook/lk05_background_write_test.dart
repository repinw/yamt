// LK5: saving never fails or delays "Fertig".
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'last_cook_harness.dart';

void main() {
  test(
    'LK5: no network: record ends at once and the record is sent later',
    () async {
      final server = ServerFirestore()..gate = Completer<void>();
      final h = await LastCookHarness.open(firestore: server);
      final run = recipeRun();

      await h
          .record(run, [
            cookedMeal(
              mealIdOf(run, 'p'),
              portions: 4,
              foods: [const Food('a', 'A', kcal: 2800)],
            ),
          ])
          .timeout(
            const Duration(seconds: 2),
            onTimeout: () => fail('"Fertig" waited for the server'),
          );

      expect(server.commits, 1, reason: 'the write was started');
      expect(await h.documentCount(), 0, reason: 'not on the server yet');

      server.gate!.complete();
      await h.settle();

      expect(
        await h.documentCount(),
        1,
        reason: 'sent when the network is back',
      );
    },
  );

  test(
    'LK5: the server refuses: record neither throws nor leaves an error',
    () async {
      final server = ServerFirestore()
        ..refuse = FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
        );
      final h = await LastCookHarness.open(firestore: server);
      final run = recipeRun();

      await h.record(run, [
        cookedMeal(
          mealIdOf(run, 'p'),
          portions: 4,
          foods: [const Food('a', 'A', kcal: 2800)],
        ),
      ]);

      expect(server.commits, 1);
      expect(await h.documentCount(), 0, reason: 'not saved');
      expect(
        await h.own('linsensuppe'),
        isNull,
        reason: 'the recipe keeps its earlier values',
      );
    },
  );

  test(
    'LK5: the record of a refusal leaves an earlier last cooking alone',
    () async {
      final server = ServerFirestore();
      final h = await LastCookHarness.open(firestore: server);
      final first = recipeRun(startedAt: DateTime(2026, 12, 20, 18));
      await h.record(first, [
        cookedMeal(
          mealIdOf(first, 'p'),
          portions: 4,
          foods: [const Food('a', 'A', kcal: 2800)],
        ),
      ]);
      server.refuse = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      );
      final second = recipeRun(startedAt: DateTime(2026, 12, 23, 18));

      await h.record(second, [
        cookedMeal(
          mealIdOf(second, 'p'),
          portions: 4,
          foods: [const Food('a', 'A', kcal: 400)],
        ),
      ]);

      expect((await h.own('linsensuppe'))!.cookingId, first.cookingId);
    },
  );

  test(
    'LK5: record does not throw for a meal without foods or an odd run',
    () async {
      final h = await LastCookHarness.open();
      final run = recipeRun();

      await h.record(run, const []);

      expect(await h.documentCount(), lessThanOrEqualTo(1));
    },
  );
}
