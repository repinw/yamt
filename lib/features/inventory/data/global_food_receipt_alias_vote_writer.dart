import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yamt/features/inventory/data/global_catalog_created_by_field.dart';
import 'package:yamt/features/inventory/data/global_food_receipt_alias_firestore_values.dart';

/// Records that [currentUserId] saved each alias: creates missing aliases and
/// adds the user's vote (one per user and alias).
///
/// Throws a [StateError] without a signed-in user.
Future<void> saveReceiptAliasVotes(
  FirebaseFirestore firestore, {
  required String? currentUserId,
  required Map<String, Map<String, dynamic>> documentsById,
}) async {
  final userId = currentUserId?.trim();
  if (userId == null || userId.isEmpty) {
    throw StateError('Saving receipt aliases needs a signed-in user.');
  }
  final aliases = receiptAliasCollection(firestore);
  final votes = receiptAliasVoteCollection(firestore, userId);
  final entries = documentsById.entries.toList(growable: false);
  for (final chunk in chunkReceiptAliasEntries(entries)) {
    await firestore.runTransaction((transaction) async {
      final aliasSnapshots = <String, DocumentSnapshot<Map<String, dynamic>>>{};
      final voteSnapshots = <String, DocumentSnapshot<Map<String, dynamic>>>{};
      for (final entry in chunk) {
        aliasSnapshots[entry.key] = await transaction.get(
          aliases.doc(entry.key),
        );
        voteSnapshots[entry.key] = await transaction.get(votes.doc(entry.key));
      }

      for (final entry in chunk) {
        final aliasRef = aliases.doc(entry.key);
        final aliasSnapshot = aliasSnapshots[entry.key]!;
        final voteSnapshot = voteSnapshots[entry.key]!;
        final updatedAt = entry.value['updated_at'];
        if (!aliasSnapshot.exists) {
          transaction.set(aliasRef, <String, dynamic>{
            ...entry.value,
            'selection_count': 1,
            'unique_user_count': 1,
            ...globalCatalogCreatedBy(userId),
          });
        } else {
          final currentData = aliasSnapshot.data() ?? const <String, dynamic>{};
          // Older aliases have no user count and no votes; their author
          // counts as their one user.
          final currentUserCount = readReceiptAliasCount(
            currentData['unique_user_count'],
          );
          final alreadyCounted =
              voteSnapshot.exists ||
              currentData[globalCatalogCreatedByField] == userId;
          // Only the counters and the time: the rules keep a saved
          // alias's product and text fixed.
          transaction.update(aliasRef, <String, dynamic>{
            'selection_count':
                readReceiptAliasCount(currentData['selection_count']) + 1,
            'unique_user_count': currentUserCount + (alreadyCounted ? 0 : 1),
            'updated_at': updatedAt,
          });
        }
        transaction.set(votes.doc(entry.key), <String, dynamic>{
          'alias_id': entry.key,
          'lookup_key': entry.value['lookup_key'],
          'global_food_item_id': entry.value['global_food_item_id'],
          'created_at':
              voteSnapshot.data()?['created_at'] ?? entry.value['created_at'],
          'updated_at': updatedAt,
        });
      }
    });
  }
}
