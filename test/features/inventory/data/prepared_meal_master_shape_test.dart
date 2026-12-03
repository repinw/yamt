import 'dart:convert';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/provider/session_shutdown_controller.dart';
import 'package:yamt/features/inventory/data/firestore_prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/firestore_prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_store.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_store.dart';

import '../../../support/prepared_meal_test_data.dart';

/// A meal as master stored it: the Vorrat item snapshot of each component
/// has no `never_stocked`.
Map<String, dynamic> masterShapeMeal() {
  final json = jsonDecode(
    jsonEncode(preparedMealTestData().toJson()),
  ) as Map<String, dynamic>;
  for (final component in json['components'] as List<dynamic>) {
    final snapshot =
        (component as Map<String, dynamic>)['source_item_snapshot']
            as Map<String, dynamic>;
    expect(snapshot.remove('never_stocked'), isNotNull, reason: 'was there');
  }
  return json;
}

// Source: hygiene.md "Models parse strictly" and the review blocker of the
// K77 migration (data safety): a prepared meal or template that master stored
// is read, not skipped, although its snapshots lack the new field.
void main() {
  test(
    'a meal stored in master shape is read by the meal repository',
    () async {
      final store = FirestorePreparedMealStore(
        firestore: FakeFirebaseFirestore(),
        cipher: PayloadCipher(await PayloadCipher.newDataKey()),
      );
      await store.save(
        householdId: 'household-1',
        id: 'meal-1',
        data: masterShapeMeal(),
      );
      final repository = FirestorePreparedMealRepository(
        household: (householdId: 'household-1', store: store),
        sessionShutdownSignal: SessionShutdownSignal(),
      );

      final meals = await repository.readAll();

      expect(meals.map((meal) => meal.id), ['meal-1']);
      final snapshot = meals.single.components.single.sourceItemSnapshot;
      expect(snapshot.name, 'Rice');
      expect(snapshot.neverStocked, isFalse);
    },
  );

  test('a template stored in master shape is read by the template '
      'repository', () async {
    final store = FirestorePreparedMealTemplateStore(
      firestore: FakeFirebaseFirestore(),
      cipher: PayloadCipher(await PayloadCipher.newDataKey()),
    );
    await store.save(
      householdId: 'household-1',
      id: 'template-1',
      data: masterShapeMeal()..remove('id'),
    );
    final repository = FirestorePreparedMealTemplateRepository(
      household: (householdId: 'household-1', store: store),
      sessionShutdownSignal: SessionShutdownSignal(),
    );

    final templates = await repository.readAll();

    expect(templates.map((template) => template.id), ['template-1']);
    final snapshot = templates.single.components.single.sourceItemSnapshot;
    expect(snapshot.neverStocked, isFalse);
  });
}
