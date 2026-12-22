import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/data/sealed_collection.dart';
import 'package:yamt/core/domain/known_item_icons.dart';

const _choicesCollection = 'item_icon_choices';
const _choicesDocument = 'all';
const _choicesField = 'choices';

/// Who owns a document of choices: the household or the user, with the cipher
/// of its data.
typedef ItemIconChoiceOwner = ({String id, PayloadCipher cipher});

/// Stores the icon the user chose per food name (#967): one document of the
/// household, encrypted with its key, and one of the private list, encrypted
/// with the key of the user.
///
/// Without an owner it holds no choices and a save throws a [StateError].
class ItemIconChoiceRepository {
  /// Creates an instance.
  new({
    required FirebaseFirestore? firestore,
    ItemIconChoiceOwner? household,
    ItemIconChoiceOwner? user,
  }) : _household = _choicesOf(firestore, 'households', household),
       _private = _choicesOf(firestore, 'users', user);

  final SealedCollection? _household;
  final SealedCollection? _private;

  static SealedCollection? _choicesOf(
    FirebaseFirestore? firestore,
    String ownerCollection,
    ItemIconChoiceOwner? owner,
  ) => firestore == null || owner == null
      ? null
      : SealedCollection(
          firestore
              .collection(ownerCollection)
              .doc(owner.id)
              .collection(_choicesCollection),
          cipher: owner.cipher,
        );

  /// Whether [other] holds the choices of the same household and user.
  bool hasSameOwners(ItemIconChoiceRepository? other) =>
      other != null &&
      other._household?.reference.path == _household?.reference.path &&
      other._private?.reference.path == _private?.reference.path;

  /// Watches the choices of the household, or with [isPrivate] those of the
  /// private list, by [KnownItemIcons.keyOf] the name. A missing document
  /// holds none; read errors pass on.
  Stream<Map<String, String>> watchChoices({required bool isPrivate}) {
    final collection = isPrivate ? _private : _household;
    if (collection == null) return Stream.value(const {});
    // Takes a first answer from the cache too, so nothing waits for the
    // server to start asking for names.
    return collection.reference.doc(_choicesDocument).snapshots().asyncMap((
      snapshot,
    ) async {
      final data = await collection.open(snapshot);
      return data == null
          ? const <String, String>{}
          : Map<String, String>.from(data[_choicesField] as Map);
    });
  }

  /// Saves [icon] as the choice for [name] in a transaction, so a choice for
  /// another name that is saved at the same time stays. Throws a [StateError]
  /// without the owner, and passes on read and write errors; offline nothing
  /// is queued.
  Future<void> saveChoice(
    String name,
    String icon, {
    required bool isPrivate,
  }) async {
    final collection = isPrivate ? _private : _household;
    if (collection == null) {
      throw StateError('Icon choices are not available while signed out.');
    }
    final document = collection.reference.doc(_choicesDocument);
    await collection.reference.firestore.runTransaction((transaction) async {
      final stored = await collection.open(await transaction.get(document));
      transaction.set(
        document,
        await collection.seal(_choicesDocument, {
          _choicesField: {
            ...?(stored?[_choicesField] as Map?)?.cast<String, Object?>(),
            KnownItemIcons.keyOf(name): icon,
          },
        }),
      );
    });
  }
}
