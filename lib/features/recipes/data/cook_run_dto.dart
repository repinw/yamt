// The stored shape of a cook run next to its encrypted payload.
//
// App 3.11.1 refuses a cooking whose payload has a key it does not know and
// writes only the payload, so what it does not know is stored in fields of
// their own, which its writes keep: [CookRun.versionId] and
// [CookRun.notWeighed] in plaintext, and [CookRun.swaps] and
// [CookRun.originals], which name foods, encrypted in `details`. A field of
// the wrong type, or `details` that do not open, make the run unreadable.

import 'package:collection/collection.dart';
import 'package:yamt/core/data/encrypted_payload.dart';
import 'package:yamt/core/data/firestore_json_normalizer.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

const _versionField = 'version_id';
const _notWeighedField = 'not_weighed';
const _detailsField = 'details';
const _swapsKey = 'swaps';
const _originalsKey = 'originals';

/// The additional authenticated data of the field `details` of the run
/// document at [path], so it cannot be exchanged with the payload.
String cookRunDetailsAad(String path) =>
    EncryptedDocumentField(path, _detailsField).aad;

/// The run of the decrypted payload [data] and the other fields of its
/// document [stored] at [path], whose `details` [cipher] opens.
Future<CookRun> cookRunFromStored(
  Map<String, dynamic> data,
  Map<String, dynamic> stored, {
  required String path,
  required PayloadCipher cipher,
}) async {
  final run = CookRun.fromJson(normalizeFirestoreJson(data));
  final details = stored.containsKey(_detailsField)
      ? await cipher.decryptJson(
          stored[_detailsField] as String,
          aad: cookRunDetailsAad(path),
        )
      : null;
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
    swaps: details == null
        ? const {}
        : Map<String, String>.from(details[_swapsKey] as Map<String, dynamic>),
    originals: details == null
        ? const {}
        : Map<String, String?>.from(
            details[_originalsKey] as Map<String, dynamic>,
          ),
  );
}

/// The field `details` of [run] next to its payload, on the document [stored]
/// at [path] that was read as [before]; both `null` for a new one.
///
/// It is left out while there is nothing to say and the document has none.
/// Once stored it is always sent, so that the sent fields are the whole
/// document: the same text when nothing in it changed, else sealed again with
/// the keys that a later app version added.
Future<Map<String, Object>> cookRunDetailsFields(
  CookRun run, {
  required CookRun? before,
  required Map<String, dynamic>? stored,
  required String path,
  required PayloadCipher cipher,
}) async {
  final old = stored?[_detailsField] as String?;
  if (old == null && run.swaps.isEmpty && run.originals.isEmpty) {
    return const {};
  }
  const equality = MapEquality<String, String?>();
  if (old != null &&
      equality.equals(run.swaps, before?.swaps) &&
      equality.equals(run.originals, before?.originals)) {
    return {_detailsField: old};
  }
  final aad = cookRunDetailsAad(path);
  return {
    _detailsField: await cipher.encryptJson({
      if (old != null) ...await cipher.decryptJson(old, aad: aad),
      _swapsKey: run.swaps,
      _originalsKey: run.originals,
    }, aad: aad),
  };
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
