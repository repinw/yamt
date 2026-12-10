// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scanned_receipt.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ScannedReceipt _$ScannedReceiptFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['confidenceScore', 'currency', 'items'],
    disallowNullValues: const ['confidenceScore', 'currency', 'items'],
  );
  return _ScannedReceipt(
    id: json['id'] as String,
    storeName: json['storeName'] as String?,
    dateTime: json['dateTime'] == null
        ? null
        : DateTime.parse(json['dateTime'] as String),
    printedTotal: (json['printedTotal'] as num?)?.toDouble(),
    sourceMimeType: json['sourceMimeType'] as String?,
    confidenceScore: (json['confidenceScore'] as num?)?.toDouble() ?? 1.0,
    currency: json['currency'] as String? ?? 'EUR',
    items:
        (json['items'] as List<dynamic>?)
            ?.map((e) => ReceiptLineItem.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const <ReceiptLineItem>[],
  );
}

Map<String, dynamic> _$ScannedReceiptToJson(_ScannedReceipt instance) =>
    <String, dynamic>{
      'id': instance.id,
      'storeName': instance.storeName,
      'dateTime': instance.dateTime?.toIso8601String(),
      'printedTotal': instance.printedTotal,
      'sourceMimeType': instance.sourceMimeType,
      'confidenceScore': instance.confidenceScore,
      'currency': instance.currency,
      'items': instance.items,
    };
