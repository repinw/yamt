// The stored shape of a cook run next to its encrypted payload.
//
// App 3.11.1 refuses a cooking whose payload has a key it does not know and
// writes only the payload, so [CookRun.versionId] and [CookRun.notWeighed]
// are plaintext fields of their own, which its writes keep. A field of the
// wrong type makes the run unreadable.

import 'package:collection/collection.dart';
import 'package:yamt/core/data/firestore_json_normalizer.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

const _versionField = 'version_id';
const _notWeighedField = 'not_weighed';

/// The run of the decrypted payload [data] and the plaintext fields of its
/// document [stored].
CookRun cookRunFromStored(
  Map<String, dynamic> data,
  Map<String, dynamic> stored,
) {
  final run = CookRun.fromJson(normalizeFirestoreJson(data));
  return CookRun(
    id: run.id,
    kind: run.kind,
    step: run.step,
    recipeId: run.recipeId,
    name: run.name,
    imageAssetId: run.imageAssetId,
    imageUrl: run.imageUrl,
    basePortions: run.basePortions,
    portions: run.portions,
    steps: run.steps,
    startedBy: run.startedBy,
    startedByName: run.startedByName,
    startedAt: run.startedAt,
    lines: run.lines,
    pots: run.pots,
    withGuide: run.withGuide,
    guideStep: run.guideStep,
    timers: run.timers,
    meals: run.meals,
    toCookbook: run.toCookbook,
    droppedItemIds: run.droppedItemIds,
    versionId: stored.containsKey(_versionField)
        ? stored[_versionField] as String
        : null,
    // Temporary compatibility, added in 3.11.2: a document without
    // `not_weighed`, of 3.11.1 or left out by [cookRunPlaintextFields];
    // remove both together, past min_version.
    notWeighed: stored.containsKey(_notWeighedField)
        ? Set<String>.from(stored[_notWeighedField] as List<dynamic>)
        : null,
  );
}

/// The plaintext fields of [run] next to its payload, on a document that
/// holds [stored]; `null` for a new one.
///
/// `version_id` is left out for the Original. `not_weighed` is left out while
/// the document has none and the set is what a missing field means
/// ([CookRun.notWeighedByText]), so an ordinary cooking has only the fields of
/// 3.11.1; once stored it is always written.
///
/// Temporary compatibility, added in 3.11.2: that omission, so an ordinary
/// cooking works with rules without the field; it goes together with the read
/// of a missing field in [cookRunFromStored].
Map<String, Object> cookRunPlaintextFields(
  CookRun run, {
  required Map<String, dynamic>? stored,
}) => {
  _versionField: ?run.versionId,
  if ((stored?.containsKey(_notWeighedField) ?? false) ||
      !const SetEquality<String>().equals(run.notWeighed, run.notWeighedByText))
    _notWeighedField: [...run.notWeighed],
};
