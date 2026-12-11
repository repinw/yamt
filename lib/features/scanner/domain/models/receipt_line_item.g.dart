// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'receipt_line_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReceiptLineItem _$ReceiptLineItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'discount',
      'quantity',
      'isDeposit',
      'isDiscount',
      'status',
      'isPrefilled',
      'candidates',
    ],
    disallowNullValues: const [
      'discount',
      'quantity',
      'isDeposit',
      'isDiscount',
      'status',
      'isPrefilled',
      'candidates',
      'suggestionsUnavailable',
    ],
  );
  return _ReceiptLineItem(
    id: json['id'] as String,
    rawName: json['rawName'] as String,
    totalPrice: (json['totalPrice'] as num).toDouble(),
    productName: json['productName'] as String?,
    discount: (json['discount'] as num?)?.toDouble() ?? 0.0,
    quantity: (json['quantity'] as num?)?.toDouble() ?? 1.0,
    unitPrice: (json['unitPrice'] as num?)?.toDouble(),
    unit: json['unit'] as String?,
    rawCategory: json['rawCategory'] as String?,
    rawBrand: json['rawBrand'] as String?,
    packageWeight: json['packageWeight'] as String?,
    isDeposit: json['isDeposit'] as bool? ?? false,
    isDiscount: json['isDiscount'] as bool? ?? false,
    status:
        $enumDecodeNullable(_$ReceiptItemStatusEnumMap, json['status']) ??
        ReceiptItemStatus.unmatched,
    matchedProduct: json['matchedProduct'] == null
        ? null
        : ProductCandidate.fromJson(
            json['matchedProduct'] as Map<String, dynamic>,
          ),
    isPrefilled: json['isPrefilled'] as bool? ?? false,
    candidates:
        (json['candidates'] as List<dynamic>?)
            ?.map((e) => ProductCandidate.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const <ProductCandidate>[],
    suggestionsUnavailable: json['suggestionsUnavailable'] as bool? ?? false,
  );
}

Map<String, dynamic> _$ReceiptLineItemToJson(_ReceiptLineItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'rawName': instance.rawName,
      'totalPrice': instance.totalPrice,
      'productName': instance.productName,
      'discount': instance.discount,
      'quantity': instance.quantity,
      'unitPrice': instance.unitPrice,
      'unit': instance.unit,
      'rawCategory': instance.rawCategory,
      'rawBrand': instance.rawBrand,
      'packageWeight': instance.packageWeight,
      'isDeposit': instance.isDeposit,
      'isDiscount': instance.isDiscount,
      'status': _$ReceiptItemStatusEnumMap[instance.status]!,
      'matchedProduct': instance.matchedProduct,
      'isPrefilled': instance.isPrefilled,
      'candidates': instance.candidates,
      'suggestionsUnavailable': instance.suggestionsUnavailable,
    };

const _$ReceiptItemStatusEnumMap = {
  ReceiptItemStatus.confirmed: 'confirmed',
  ReceiptItemStatus.suggested: 'suggested',
  ReceiptItemStatus.unmatched: 'unmatched',
  ReceiptItemStatus.ignored: 'ignored',
};
