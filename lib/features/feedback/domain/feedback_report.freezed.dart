// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feedback_report.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FeedbackReport {

 String get id; String get text;/// The file names of the pictures in the folder of the report.
 List<String> get pictures;@JsonKey(name: 'created_at')@DateTimeJsonConverter() DateTime get createdAt; FeedbackStatus get status; String? get answer;@JsonKey(name: 'fixed_version') String? get fixedVersion;/// When we last answered or marked it as fixed.
@JsonKey(name: 'news_at')@DateTimeJsonConverter() DateTime? get newsAt;
/// Create a copy of FeedbackReport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedbackReportCopyWith<FeedbackReport> get copyWith => _$FeedbackReportCopyWithImpl<FeedbackReport>(this as FeedbackReport, _$identity);

  /// Serializes this FeedbackReport to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FeedbackReport;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedbackReport&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.text, _this.text) || other.text == _this.text)&&const DeepCollectionEquality().equals(other.pictures, _this.pictures)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.answer, _this.answer) || other.answer == _this.answer)&&(identical(other.fixedVersion, _this.fixedVersion) || other.fixedVersion == _this.fixedVersion)&&(identical(other.newsAt, _this.newsAt) || other.newsAt == _this.newsAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FeedbackReport;
  return Object.hash(runtimeType,_this.id,_this.text,const DeepCollectionEquality().hash(_this.pictures),_this.createdAt,_this.status,_this.answer,_this.fixedVersion,_this.newsAt);
}

@override
String toString() {
  final _this = this as FeedbackReport;
  return 'FeedbackReport(id: ${_this.id}, text: ${_this.text}, pictures: ${_this.pictures}, createdAt: ${_this.createdAt}, status: ${_this.status}, answer: ${_this.answer}, fixedVersion: ${_this.fixedVersion}, newsAt: ${_this.newsAt})';
}


}

/// @nodoc
abstract mixin class $FeedbackReportCopyWith<$Res>  {
  factory $FeedbackReportCopyWith(FeedbackReport value, $Res Function(FeedbackReport) _then) = _$FeedbackReportCopyWithImpl;
@useResult
$Res call({
 String id, String text, List<String> pictures,@JsonKey(name: 'created_at')@DateTimeJsonConverter() DateTime createdAt, FeedbackStatus status, String? answer,@JsonKey(name: 'fixed_version') String? fixedVersion,@JsonKey(name: 'news_at')@DateTimeJsonConverter() DateTime? newsAt
});




}
/// @nodoc
class _$FeedbackReportCopyWithImpl<$Res>
    implements $FeedbackReportCopyWith<$Res> {
  _$FeedbackReportCopyWithImpl(this._self, this._then);

  final FeedbackReport _self;
  final $Res Function(FeedbackReport) _then;

/// Create a copy of FeedbackReport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? text = null,Object? pictures = null,Object? createdAt = null,Object? status = null,Object? answer = freezed,Object? fixedVersion = freezed,Object? newsAt = freezed,}) {
  return _then(FeedbackReport(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,pictures: null == pictures ? _self.pictures : pictures // ignore: cast_nullable_to_non_nullable
as List<String>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as FeedbackStatus,answer: freezed == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as String?,fixedVersion: freezed == fixedVersion ? _self.fixedVersion : fixedVersion // ignore: cast_nullable_to_non_nullable
as String?,newsAt: freezed == newsAt ? _self.newsAt : newsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [FeedbackReport].
extension FeedbackReportPatterns on FeedbackReport {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeedbackReport value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeedbackReport() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeedbackReport value)  $default,){
final _that = this;
switch (_that) {
case _FeedbackReport():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeedbackReport value)?  $default,){
final _that = this;
switch (_that) {
case _FeedbackReport() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String text,  List<String> pictures, @JsonKey(name: 'created_at')@DateTimeJsonConverter()  DateTime createdAt,  FeedbackStatus status,  String? answer, @JsonKey(name: 'fixed_version')  String? fixedVersion, @JsonKey(name: 'news_at')@DateTimeJsonConverter()  DateTime? newsAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FeedbackReport() when $default != null:
return $default(_that.id,_that.text,_that.pictures,_that.createdAt,_that.status,_that.answer,_that.fixedVersion,_that.newsAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String text,  List<String> pictures, @JsonKey(name: 'created_at')@DateTimeJsonConverter()  DateTime createdAt,  FeedbackStatus status,  String? answer, @JsonKey(name: 'fixed_version')  String? fixedVersion, @JsonKey(name: 'news_at')@DateTimeJsonConverter()  DateTime? newsAt)  $default,) {final _that = this;
switch (_that) {
case _FeedbackReport():
return $default(_that.id,_that.text,_that.pictures,_that.createdAt,_that.status,_that.answer,_that.fixedVersion,_that.newsAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String text,  List<String> pictures, @JsonKey(name: 'created_at')@DateTimeJsonConverter()  DateTime createdAt,  FeedbackStatus status,  String? answer, @JsonKey(name: 'fixed_version')  String? fixedVersion, @JsonKey(name: 'news_at')@DateTimeJsonConverter()  DateTime? newsAt)?  $default,) {final _that = this;
switch (_that) {
case _FeedbackReport() when $default != null:
return $default(_that.id,_that.text,_that.pictures,_that.createdAt,_that.status,_that.answer,_that.fixedVersion,_that.newsAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FeedbackReport implements FeedbackReport {
  const _FeedbackReport({required this.id, required this.text, required  List<String> pictures, @JsonKey(name: 'created_at')@DateTimeJsonConverter() required this.createdAt, required this.status, this.answer, @JsonKey(name: 'fixed_version') this.fixedVersion, @JsonKey(name: 'news_at')@DateTimeJsonConverter() this.newsAt}): _pictures = pictures;
  factory _FeedbackReport.fromJson(Map<String, dynamic> json) => _$FeedbackReportFromJson(json);

@override final  String id;
@override final  String text;
/// The file names of the pictures in the folder of the report.
 final  List<String> _pictures;
/// The file names of the pictures in the folder of the report.
@override List<String> get pictures {
  if (_pictures is EqualUnmodifiableListView) return _pictures;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pictures);
}

@override@JsonKey(name: 'created_at')@DateTimeJsonConverter() final  DateTime createdAt;
@override final  FeedbackStatus status;
@override final  String? answer;
@override@JsonKey(name: 'fixed_version') final  String? fixedVersion;
/// When we last answered or marked it as fixed.
@override@JsonKey(name: 'news_at')@DateTimeJsonConverter() final  DateTime? newsAt;

/// Create a copy of FeedbackReport
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeedbackReportCopyWith<_FeedbackReport> get copyWith => __$FeedbackReportCopyWithImpl<_FeedbackReport>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FeedbackReportToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeedbackReport&&(identical(other.id, id) || other.id == id)&&(identical(other.text, text) || other.text == text)&&const DeepCollectionEquality().equals(other.pictures, _pictures)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.answer, answer) || other.answer == answer)&&(identical(other.fixedVersion, fixedVersion) || other.fixedVersion == fixedVersion)&&(identical(other.newsAt, newsAt) || other.newsAt == newsAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,text,const DeepCollectionEquality().hash(_pictures),createdAt,status,answer,fixedVersion,newsAt);
}

@override
String toString() {
    return 'FeedbackReport(id: $id, text: $text, pictures: $pictures, createdAt: $createdAt, status: $status, answer: $answer, fixedVersion: $fixedVersion, newsAt: $newsAt)';
}


}

/// @nodoc
abstract mixin class _$FeedbackReportCopyWith<$Res> implements $FeedbackReportCopyWith<$Res> {
  factory _$FeedbackReportCopyWith(_FeedbackReport value, $Res Function(_FeedbackReport) _then) = __$FeedbackReportCopyWithImpl;
@override @useResult
$Res call({
 String id, String text, List<String> pictures,@JsonKey(name: 'created_at')@DateTimeJsonConverter() DateTime createdAt, FeedbackStatus status, String? answer,@JsonKey(name: 'fixed_version') String? fixedVersion,@JsonKey(name: 'news_at')@DateTimeJsonConverter() DateTime? newsAt
});




}
/// @nodoc
class __$FeedbackReportCopyWithImpl<$Res>
    implements _$FeedbackReportCopyWith<$Res> {
  __$FeedbackReportCopyWithImpl(this._self, this._then);

  final _FeedbackReport _self;
  final $Res Function(_FeedbackReport) _then;

/// Create a copy of FeedbackReport
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? text = null,Object? pictures = null,Object? createdAt = null,Object? status = null,Object? answer = freezed,Object? fixedVersion = freezed,Object? newsAt = freezed,}) {
  return _then(_FeedbackReport(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,pictures: null == pictures ? _self._pictures : pictures // ignore: cast_nullable_to_non_nullable
as List<String>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as FeedbackStatus,answer: freezed == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as String?,fixedVersion: freezed == fixedVersion ? _self.fixedVersion : fixedVersion // ignore: cast_nullable_to_non_nullable
as String?,newsAt: freezed == newsAt ? _self.newsAt : newsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
