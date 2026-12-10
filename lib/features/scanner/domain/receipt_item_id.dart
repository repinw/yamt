import 'package:uuid/uuid.dart';

/// The id of the Vorrat item that line [lineId] of the receipt kept in draft
/// [draftId] becomes. The same line always gives the same id, so a save that
/// runs again finds the item it wrote before.
String receiptItemId(String draftId, String lineId) =>
    const Uuid().v5(Namespace.url.value, '$draftId/$lineId');
