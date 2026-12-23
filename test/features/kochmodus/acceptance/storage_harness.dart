import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/sealed_collection.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../../recipes/cook_run_version_fixtures.dart';
import '../application/cook_services_harness.dart';

/// The plaintext fields of a stored cooking in app version 3.11.1 and later:
/// the encrypted payload and the generation.
const fieldsOf3111 = {'payload', 'generation'};

/// A cooking that uses everything the stored form can say, started with the
/// Fassung `v-1`: a line "zählt nicht mit" (`line-2`, which was waiting for
/// the shopping), a changed amount, a line added while cooking, a line with
/// every optional key, pots, a timer and meals.
CookRun versionedRun() {
  final base = fullCookRun();
  final added = CookRunLine(
    id: 'line-9',
    text: '1 Zwiebel',
    origin: CookLineOrigin.cooking,
    conversion: null,
    amount: 2,
    amountPortions: 4,
    amountUnit: TemplateIngredientUnit.piece,
    settlement: const LineOpen(),
    weighed: null,
    potId: null,
    addedItemIds: const [],
    roughWeight: const CookRoughWeight(
      amount: 20,
      unit: TemplateIngredientUnit.gram,
    ),
  );
  final changed = base
      .withNotWeighed('line-2')
      .withAmount('line-0', 300)
      .addLine(added);
  return cookRunWith(
    changed,
    versionId: 'v-1',
    notWeighed: changed.notWeighed,
  );
}

/// Stores the generation and the two new plaintext fields next to the sealed
/// [run], as the new app writes them.
Future<void> seedVersioned(
  CookHarness household,
  CookRun run, {
  String? versionId,
  List<String>? notWeighed,
  String? generation,
}) async {
  final reference = household.firestore
      .collection('households')
      .doc('h1')
      .collection('cook_runs');
  final sealed = await SealedCollection(
    reference,
    cipher: household.cipher,
  ).seal(run.id, run.toJson());
  await reference.doc(run.id).set({
    ...sealed,
    'generation': ?generation,
    'version_id': ?versionId,
    'not_weighed': ?notWeighed,
  });
}

/// The decrypted payload of the stored cooking [id].
Future<Map<String, dynamic>> storedPayload(
  CookHarness household,
  String id,
) async {
  final reference = household.firestore
      .collection('households')
      .doc('h1')
      .collection('cook_runs');
  final data = await SealedCollection(
    reference,
    cipher: household.cipher,
  ).open(await reference.doc(id).get());
  return data!;
}

/// Replaces the payload of the stored cooking [id] as app version 3.11.1
/// does: only `payload` is sent, every other field stays.
Future<void> updateLike3111(
  CookHarness household,
  String id,
  Map<String, dynamic> payload,
) async {
  final reference = household.firestore
      .collection('households')
      .doc('h1')
      .collection('cook_runs');
  final sealed = await SealedCollection(
    reference,
    cipher: household.cipher,
  ).seal(id, payload);
  await reference.doc(id).update({'payload': sealed['payload']});
}

// What app version 3.11.1 reads: `allowedKeys` and `requiredKeys` of the
// generated readers in v3.11.1 (cook_run.g.dart, cook_run_line.g.dart,
// cook_run_parts.g.dart, cook_line_settlement.g.dart). An unknown key makes
// that app drop the cooking out of "Läuft".
const _runKeys = {
  'id',
  'kind',
  'step',
  'recipe_id',
  'name',
  'image_asset_id',
  'image_url',
  'base_portions',
  'portions',
  'steps',
  'started_by',
  'started_by_name',
  'started_at',
  'lines',
  'pots',
  'with_guide',
  'guide_step',
  'timers',
  'meals',
  'to_cookbook',
  'dropped_item_ids',
};
const _lineKeys = {
  'id',
  'text',
  'origin',
  'conversion',
  'amount',
  'amount_portions',
  'amount_unit',
  'settlement',
  'weighed',
  'pot_id',
  'added_item_ids',
  'rough_weight',
};
const _lineOptionalKeys = {'amount_unit', 'rough_weight'};
const _conversionKeys = {'amount_per_piece', 'unit'};
const _roughWeightKeys = {'amount', 'unit'};
const _takeKeys = {'item_id', 'amount'};
const _potKeys = {'id', 'name', 'empty_weight', 'image_storage_path'};
const _timerKeys = {'id', 'label', 'ends_at', 'device_id'};
const _mealKeys = {'pot_id', 'name', 'count', 'in_pieces', 'gross_weight'};

void _keys(Object? json, Set<String> allowed, String where, {Set<String>? optional}) {
  expect(json, isA<Map<String, dynamic>>(), reason: where);
  final keys = (json! as Map<String, dynamic>).keys.toSet();
  expect(keys.difference(allowed), isEmpty, reason: 'unknown key at $where');
  expect(
    allowed.difference(keys).difference(optional ?? const {}),
    isEmpty,
    reason: 'missing key at $where',
  );
}

/// Expects that [payload] has exactly the keys that app version 3.11.1 knows,
/// at every level, and that its settlements have the shapes of that app.
void expectKeysOf3111(Map<String, dynamic> payload) {
  _keys(payload, _runKeys, 'run');
  for (final line in payload['lines'] as List<dynamic>) {
    final id = (line as Map<String, dynamic>)['id'];
    _keys(line, _lineKeys, 'line $id', optional: _lineOptionalKeys);
    if (line['conversion'] != null) {
      _keys(line['conversion'], _conversionKeys, 'conversion of $id');
    }
    if (line['rough_weight'] != null) {
      _keys(line['rough_weight'], _roughWeightKeys, 'rough weight of $id');
    }
    final settlement = line['settlement'] as Map<String, dynamic>;
    switch (settlement['type']) {
      case 'open' || 'shopping' || 'ignored':
        expect(settlement.keys, ['type'], reason: 'settlement of $id');
      case 'assigned':
        _keys(settlement, {'type', 'takes'}, 'settlement of $id');
        for (final take in settlement['takes'] as List<dynamic>) {
          _keys(take, _takeKeys, 'take of $id');
        }
      default:
        fail('unknown settlement ${settlement['type']} of $id');
    }
  }
  switch (payload['pots']) {
    case null:
      break;
    case final Map<String, dynamic> pots when pots['type'] == 'counted':
      expect(pots.keys, ['type'], reason: 'pots');
    case final Map<String, dynamic> pots:
      _keys(pots, {'type', 'pots', 'in_cans'}, 'pots');
      for (final pot in pots['pots'] as List<dynamic>) {
        _keys(pot, _potKeys, 'pot');
      }
  }
  for (final timer in payload['timers'] as List<dynamic>) {
    _keys(timer, _timerKeys, 'timer');
  }
  for (final meal in payload['meals'] as List<dynamic>) {
    _keys(meal, _mealKeys, 'meal');
  }
}

/// A taken amount, to assign a line.
final assignedByOldApp = LineAssigned(const [ItemTake(itemId: 'i1', amount: 50)]);
