import 'package:cloud_firestore/cloud_firestore.dart';

/// The data of every document the [queries] find, by document id.
///
/// A document that several queries find appears once, at the position of its
/// first hit, with the data of its last hit.
Future<Map<String, Map<String, dynamic>>> readDocumentsById(
  List<Future<QuerySnapshot<Map<String, dynamic>>>> queries,
) async {
  final snapshots = await Future.wait(queries);
  final dataById = <String, Map<String, dynamic>>{};
  for (final snapshot in snapshots) {
    for (final document in snapshot.docs) {
      dataById[document.id] = Map<String, dynamic>.from(document.data());
    }
  }
  return dataById;
}
