// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'scanned_receipt.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ScannedReceipt {

/// Unique ID for this scan session.
 String get id;/// The draft that keeps this receipt on the phone until it is saved. The
/// draft store sets it; the stored JSON does not hold it.
@JsonKey(includeFromJson: false, includeToJson: false) String? get draftId;/// Recognized store name (e.g. "Lidl", "Rewe", "Aldi Süd").
 String? get storeName;/// Purchase date and time from the receipt.
 DateTime? get dateTime;/// Printed total amount on the receipt (e.g. 24.89).
 double? get printedTotal;/// File paths of original receipt files
/// (e.g. multiple photos for long receipts). The draft store sets them
/// to its own copies; the stored JSON does not hold them.
@JsonKey(includeFromJson: false, includeToJson: false) List<String> get sourceFilePaths;/// MIME type of the original receipts (e.g. 'image/jpeg' or 'application/pdf').
 String? get sourceMimeType;/// Overall OCR / parsing confidence score (0.0 to 1.0).
@JsonKey(required: true, disallowNullValue: true) double get confidenceScore;/// Currency (default: 'EUR').
@JsonKey(required: true, disallowNullValue: true) String get currency;/// All line items extracted from the receipt.
@JsonKey(required: true, disallowNullValue: true) List<ReceiptLineItem> get items;
/// Create a copy of ScannedReceipt
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScannedReceiptCopyWith<ScannedReceipt> get copyWith => _$ScannedReceiptCopyWithImpl<ScannedReceipt>(this as ScannedReceipt, _$identity);

  /// Serializes this ScannedReceipt to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ScannedReceipt;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScannedReceipt&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.draftId, _this.draftId) || other.draftId == _this.draftId)&&(identical(other.storeName, _this.storeName) || other.storeName == _this.storeName)&&(identical(other.dateTime, _this.dateTime) || other.dateTime == _this.dateTime)&&(identical(other.printedTotal, _this.printedTotal) || other.printedTotal == _this.printedTotal)&&const DeepCollectionEquality().equals(other.sourceFilePaths, _this.sourceFilePaths)&&(identical(other.sourceMimeType, _this.sourceMimeType) || other.sourceMimeType == _this.sourceMimeType)&&(identical(other.confidenceScore, _this.confidenceScore) || other.confidenceScore == _this.confidenceScore)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&const DeepCollectionEquality().equals(other.items, _this.items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ScannedReceipt;
  return Object.hash(runtimeType,_this.id,_this.draftId,_this.storeName,_this.dateTime,_this.printedTotal,const DeepCollectionEquality().hash(_this.sourceFilePaths),_this.sourceMimeType,_this.confidenceScore,_this.currency,const DeepCollectionEquality().hash(_this.items));
}

@override
String toString() {
  final _this = this as ScannedReceipt;
  return 'ScannedReceipt(id: ${_this.id}, draftId: ${_this.draftId}, storeName: ${_this.storeName}, dateTime: ${_this.dateTime}, printedTotal: ${_this.printedTotal}, sourceFilePaths: ${_this.sourceFilePaths}, sourceMimeType: ${_this.sourceMimeType}, confidenceScore: ${_this.confidenceScore}, currency: ${_this.currency}, items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $ScannedReceiptCopyWith<$Res>  {
  factory $ScannedReceiptCopyWith(ScannedReceipt value, $Res Function(ScannedReceipt) _then) = _$ScannedReceiptCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(includeFromJson: false, includeToJson: false) String? draftId, String? storeName, DateTime? dateTime, double? printedTotal,@JsonKey(includeFromJson: false, includeToJson: false) List<String> sourceFilePaths, String? sourceMimeType,@JsonKey(required: true, disallowNullValue: true) double confidenceScore,@JsonKey(required: true, disallowNullValue: true) String currency,@JsonKey(required: true, disallowNullValue: true) List<ReceiptLineItem> items
});




}
/// @nodoc
class _$ScannedReceiptCopyWithImpl<$Res>
    implements $ScannedReceiptCopyWith<$Res> {
  _$ScannedReceiptCopyWithImpl(this._self, this._then);

  final ScannedReceipt _self;
  final $Res Function(ScannedReceipt) _then;

/// Create a copy of ScannedReceipt
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? draftId = freezed,Object? storeName = freezed,Object? dateTime = freezed,Object? printedTotal = freezed,Object? sourceFilePaths = null,Object? sourceMimeType = freezed,Object? confidenceScore = null,Object? currency = null,Object? items = null,}) {
  return _then(ScannedReceipt(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,draftId: freezed == draftId ? _self.draftId : draftId // ignore: cast_nullable_to_non_nullable
as String?,storeName: freezed == storeName ? _self.storeName : storeName // ignore: cast_nullable_to_non_nullable
as String?,dateTime: freezed == dateTime ? _self.dateTime : dateTime // ignore: cast_nullable_to_non_nullable
as DateTime?,printedTotal: freezed == printedTotal ? _self.printedTotal : printedTotal // ignore: cast_nullable_to_non_nullable
as double?,sourceFilePaths: null == sourceFilePaths ? _self.sourceFilePaths : sourceFilePaths // ignore: cast_nullable_to_non_nullable
as List<String>,sourceMimeType: freezed == sourceMimeType ? _self.sourceMimeType : sourceMimeType // ignore: cast_nullable_to_non_nullable
as String?,confidenceScore: null == confidenceScore ? _self.confidenceScore : confidenceScore // ignore: cast_nullable_to_non_nullable
as double,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<ReceiptLineItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [ScannedReceipt].
extension ScannedReceiptPatterns on ScannedReceipt {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScannedReceipt value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScannedReceipt() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScannedReceipt value)  $default,){
final _that = this;
switch (_that) {
case _ScannedReceipt():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScannedReceipt value)?  $default,){
final _that = this;
switch (_that) {
case _ScannedReceipt() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(includeFromJson: false, includeToJson: false)  String? draftId,  String? storeName,  DateTime? dateTime,  double? printedTotal, @JsonKey(includeFromJson: false, includeToJson: false)  List<String> sourceFilePaths,  String? sourceMimeType, @JsonKey(required: true, disallowNullValue: true)  double confidenceScore, @JsonKey(required: true, disallowNullValue: true)  String currency, @JsonKey(required: true, disallowNullValue: true)  List<ReceiptLineItem> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScannedReceipt() when $default != null:
return $default(_that.id,_that.draftId,_that.storeName,_that.dateTime,_that.printedTotal,_that.sourceFilePaths,_that.sourceMimeType,_that.confidenceScore,_that.currency,_that.items);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(includeFromJson: false, includeToJson: false)  String? draftId,  String? storeName,  DateTime? dateTime,  double? printedTotal, @JsonKey(includeFromJson: false, includeToJson: false)  List<String> sourceFilePaths,  String? sourceMimeType, @JsonKey(required: true, disallowNullValue: true)  double confidenceScore, @JsonKey(required: true, disallowNullValue: true)  String currency, @JsonKey(required: true, disallowNullValue: true)  List<ReceiptLineItem> items)  $default,) {final _that = this;
switch (_that) {
case _ScannedReceipt():
return $default(_that.id,_that.draftId,_that.storeName,_that.dateTime,_that.printedTotal,_that.sourceFilePaths,_that.sourceMimeType,_that.confidenceScore,_that.currency,_that.items);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(includeFromJson: false, includeToJson: false)  String? draftId,  String? storeName,  DateTime? dateTime,  double? printedTotal, @JsonKey(includeFromJson: false, includeToJson: false)  List<String> sourceFilePaths,  String? sourceMimeType, @JsonKey(required: true, disallowNullValue: true)  double confidenceScore, @JsonKey(required: true, disallowNullValue: true)  String currency, @JsonKey(required: true, disallowNullValue: true)  List<ReceiptLineItem> items)?  $default,) {final _that = this;
switch (_that) {
case _ScannedReceipt() when $default != null:
return $default(_that.id,_that.draftId,_that.storeName,_that.dateTime,_that.printedTotal,_that.sourceFilePaths,_that.sourceMimeType,_that.confidenceScore,_that.currency,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScannedReceipt extends ScannedReceipt {
  const _ScannedReceipt({required this.id, @JsonKey(includeFromJson: false, includeToJson: false) this.draftId, this.storeName, this.dateTime, this.printedTotal, @JsonKey(includeFromJson: false, includeToJson: false)  List<String> sourceFilePaths = const <String>[], this.sourceMimeType, @JsonKey(required: true, disallowNullValue: true) this.confidenceScore = 1.0, @JsonKey(required: true, disallowNullValue: true) this.currency = 'EUR', @JsonKey(required: true, disallowNullValue: true)  List<ReceiptLineItem> items = const <ReceiptLineItem>[]}): _sourceFilePaths = sourceFilePaths,_items = items,super._();
  factory _ScannedReceipt.fromJson(Map<String, dynamic> json) => _$ScannedReceiptFromJson(json);

/// Unique ID for this scan session.
@override final  String id;
/// The draft that keeps this receipt on the phone until it is saved. The
/// draft store sets it; the stored JSON does not hold it.
@override@JsonKey(includeFromJson: false, includeToJson: false) final  String? draftId;
/// Recognized store name (e.g. "Lidl", "Rewe", "Aldi Süd").
@override final  String? storeName;
/// Purchase date and time from the receipt.
@override final  DateTime? dateTime;
/// Printed total amount on the receipt (e.g. 24.89).
@override final  double? printedTotal;
/// File paths of original receipt files
/// (e.g. multiple photos for long receipts). The draft store sets them
/// to its own copies; the stored JSON does not hold them.
 final  List<String> _sourceFilePaths;
/// File paths of original receipt files
/// (e.g. multiple photos for long receipts). The draft store sets them
/// to its own copies; the stored JSON does not hold them.
@override@JsonKey(includeFromJson: false, includeToJson: false) List<String> get sourceFilePaths {
  if (_sourceFilePaths is EqualUnmodifiableListView) return _sourceFilePaths;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sourceFilePaths);
}

/// MIME type of the original receipts (e.g. 'image/jpeg' or 'application/pdf').
@override final  String? sourceMimeType;
/// Overall OCR / parsing confidence score (0.0 to 1.0).
@override@JsonKey(required: true, disallowNullValue: true) final  double confidenceScore;
/// Currency (default: 'EUR').
@override@JsonKey(required: true, disallowNullValue: true) final  String currency;
/// All line items extracted from the receipt.
 final  List<ReceiptLineItem> _items;
/// All line items extracted from the receipt.
@override@JsonKey(required: true, disallowNullValue: true) List<ReceiptLineItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of ScannedReceipt
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScannedReceiptCopyWith<_ScannedReceipt> get copyWith => __$ScannedReceiptCopyWithImpl<_ScannedReceipt>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScannedReceiptToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScannedReceipt&&(identical(other.id, id) || other.id == id)&&(identical(other.draftId, draftId) || other.draftId == draftId)&&(identical(other.storeName, storeName) || other.storeName == storeName)&&(identical(other.dateTime, dateTime) || other.dateTime == dateTime)&&(identical(other.printedTotal, printedTotal) || other.printedTotal == printedTotal)&&const DeepCollectionEquality().equals(other.sourceFilePaths, _sourceFilePaths)&&(identical(other.sourceMimeType, sourceMimeType) || other.sourceMimeType == sourceMimeType)&&(identical(other.confidenceScore, confidenceScore) || other.confidenceScore == confidenceScore)&&(identical(other.currency, currency) || other.currency == currency)&&const DeepCollectionEquality().equals(other.items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,draftId,storeName,dateTime,printedTotal,const DeepCollectionEquality().hash(_sourceFilePaths),sourceMimeType,confidenceScore,currency,const DeepCollectionEquality().hash(_items));
}

@override
String toString() {
    return 'ScannedReceipt(id: $id, draftId: $draftId, storeName: $storeName, dateTime: $dateTime, printedTotal: $printedTotal, sourceFilePaths: $sourceFilePaths, sourceMimeType: $sourceMimeType, confidenceScore: $confidenceScore, currency: $currency, items: $items)';
}


}

/// @nodoc
abstract mixin class _$ScannedReceiptCopyWith<$Res> implements $ScannedReceiptCopyWith<$Res> {
  factory _$ScannedReceiptCopyWith(_ScannedReceipt value, $Res Function(_ScannedReceipt) _then) = __$ScannedReceiptCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(includeFromJson: false, includeToJson: false) String? draftId, String? storeName, DateTime? dateTime, double? printedTotal,@JsonKey(includeFromJson: false, includeToJson: false) List<String> sourceFilePaths, String? sourceMimeType,@JsonKey(required: true, disallowNullValue: true) double confidenceScore,@JsonKey(required: true, disallowNullValue: true) String currency,@JsonKey(required: true, disallowNullValue: true) List<ReceiptLineItem> items
});




}
/// @nodoc
class __$ScannedReceiptCopyWithImpl<$Res>
    implements _$ScannedReceiptCopyWith<$Res> {
  __$ScannedReceiptCopyWithImpl(this._self, this._then);

  final _ScannedReceipt _self;
  final $Res Function(_ScannedReceipt) _then;

/// Create a copy of ScannedReceipt
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? draftId = freezed,Object? storeName = freezed,Object? dateTime = freezed,Object? printedTotal = freezed,Object? sourceFilePaths = null,Object? sourceMimeType = freezed,Object? confidenceScore = null,Object? currency = null,Object? items = null,}) {
  return _then(_ScannedReceipt(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,draftId: freezed == draftId ? _self.draftId : draftId // ignore: cast_nullable_to_non_nullable
as String?,storeName: freezed == storeName ? _self.storeName : storeName // ignore: cast_nullable_to_non_nullable
as String?,dateTime: freezed == dateTime ? _self.dateTime : dateTime // ignore: cast_nullable_to_non_nullable
as DateTime?,printedTotal: freezed == printedTotal ? _self.printedTotal : printedTotal // ignore: cast_nullable_to_non_nullable
as double?,sourceFilePaths: null == sourceFilePaths ? _self._sourceFilePaths : sourceFilePaths // ignore: cast_nullable_to_non_nullable
as List<String>,sourceMimeType: freezed == sourceMimeType ? _self.sourceMimeType : sourceMimeType // ignore: cast_nullable_to_non_nullable
as String?,confidenceScore: null == confidenceScore ? _self.confidenceScore : confidenceScore // ignore: cast_nullable_to_non_nullable
as double,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ReceiptLineItem>,
  ));
}


}

// dart format on
