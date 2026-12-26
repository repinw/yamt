// F6: the Fassung the page opens with, from the last cookings and the
// Fassungen that are there.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/opening_version.dart';

import '../acceptance/f_last_time_harness.dart';
import '../acceptance/recipe_page_harness.dart';

void main() {
  final before = DateTime.utc(2026, 12, 20);
  final source = haehnchen(createdAt: before);
  final kept = haehnchen(id: 'v-kept', name: 'Fassung 2');

  test('F6: no cooking: the Original', () {
    expect(openingVersionId([], [source]), isNull);
  });

  test('F6: the newest cooking decides', () {
    final lastCooks = [
      lastCook(versionId: 'v-haehnchen', at: before),
      lastCook(id: 'cook-2'),
    ];

    expect(openingVersionId(lastCooks, [source]), isNull);
  });

  test('F6: "Wie letztes Mal", an own Fassung, a deleted one', () {
    expect(openingVersionId([sixCook()], [source]), lastCookId);
    expect(
      openingVersionId([lastCook(versionId: 'v-haehnchen')], [source]),
      'v-haehnchen',
    );
    expect(openingVersionId([lastCook(versionId: 'v-haehnchen')], []), isNull);
  });

  test('F6: the Fassung kept from a cooking has a record of the same time: '
      'the source wins, in any order', () {
    final records = [
      lastCook(versionId: 'v-haehnchen'),
      lastCook(versionId: 'v-kept'),
    ];

    expect(openingVersionId(records, [source, kept]), 'v-haehnchen');
    expect(
      openingVersionId(records.reversed.toList(), [kept, source]),
      'v-haehnchen',
    );
  });

  test('F6: the Original cooked and kept as "Fassung 2": the Original', () {
    final records = [lastCook(), lastCook(versionId: 'v-kept')];

    expect(openingVersionId(records, [kept]), isNull);
    expect(openingVersionId(records.reversed.toList(), [kept]), isNull);
  });

  test('F6: "Wie letztes Mal" cooked and kept: "Wie letztes Mal"', () {
    final records = [sixCook(), lastCook(versionId: 'v-kept', meals: 6)];

    expect(openingVersionId(records, [kept]), lastCookId);
  });
}
