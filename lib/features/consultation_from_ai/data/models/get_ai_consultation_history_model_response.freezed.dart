// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_ai_consultation_history_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetAiConsultationHistoryModelResponse {

 bool? get value; String? get message;@JsonKey(name: 'trial_count') int? get trialCount;@JsonKey(name: 'reset_date') String? get resetDate; ConsultationHistory? get history;
/// Create a copy of GetAiConsultationHistoryModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetAiConsultationHistoryModelResponseCopyWith<GetAiConsultationHistoryModelResponse> get copyWith => _$GetAiConsultationHistoryModelResponseCopyWithImpl<GetAiConsultationHistoryModelResponse>(this as GetAiConsultationHistoryModelResponse, _$identity);

  /// Serializes this GetAiConsultationHistoryModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetAiConsultationHistoryModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetAiConsultationHistoryModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.trialCount, _this.trialCount) || other.trialCount == _this.trialCount)&&(identical(other.resetDate, _this.resetDate) || other.resetDate == _this.resetDate)&&(identical(other.history, _this.history) || other.history == _this.history));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetAiConsultationHistoryModelResponse;
  return Object.hash(runtimeType,_this.value,_this.message,_this.trialCount,_this.resetDate,_this.history);
}

@override
String toString() {
  final _this = this as GetAiConsultationHistoryModelResponse;
  return 'GetAiConsultationHistoryModelResponse(value: ${_this.value}, message: ${_this.message}, trialCount: ${_this.trialCount}, resetDate: ${_this.resetDate}, history: ${_this.history})';
}


}

/// @nodoc
abstract mixin class $GetAiConsultationHistoryModelResponseCopyWith<$Res>  {
  factory $GetAiConsultationHistoryModelResponseCopyWith(GetAiConsultationHistoryModelResponse value, $Res Function(GetAiConsultationHistoryModelResponse) _then) = _$GetAiConsultationHistoryModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, String? message,@JsonKey(name: 'trial_count') int? trialCount,@JsonKey(name: 'reset_date') String? resetDate, ConsultationHistory? history
});


$ConsultationHistoryCopyWith<$Res>? get history;

}
/// @nodoc
class _$GetAiConsultationHistoryModelResponseCopyWithImpl<$Res>
    implements $GetAiConsultationHistoryModelResponseCopyWith<$Res> {
  _$GetAiConsultationHistoryModelResponseCopyWithImpl(this._self, this._then);

  final GetAiConsultationHistoryModelResponse _self;
  final $Res Function(GetAiConsultationHistoryModelResponse) _then;

/// Create a copy of GetAiConsultationHistoryModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? message = freezed,Object? trialCount = freezed,Object? resetDate = freezed,Object? history = freezed,}) {
  return _then(GetAiConsultationHistoryModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,trialCount: freezed == trialCount ? _self.trialCount : trialCount // ignore: cast_nullable_to_non_nullable
as int?,resetDate: freezed == resetDate ? _self.resetDate : resetDate // ignore: cast_nullable_to_non_nullable
as String?,history: freezed == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as ConsultationHistory?,
  ));
}
/// Create a copy of GetAiConsultationHistoryModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConsultationHistoryCopyWith<$Res>? get history {
    if (_self.history == null) {
    return null;
  }

  return $ConsultationHistoryCopyWith<$Res>(_self.history!, (value) {
    return _then(_self.copyWith(history: value));
  });
}
}


/// Adds pattern-matching-related methods to [GetAiConsultationHistoryModelResponse].
extension GetAiConsultationHistoryModelResponsePatterns on GetAiConsultationHistoryModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetAiConsultationHistoryModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetAiConsultationHistoryModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetAiConsultationHistoryModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetAiConsultationHistoryModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetAiConsultationHistoryModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetAiConsultationHistoryModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  String? message, @JsonKey(name: 'trial_count')  int? trialCount, @JsonKey(name: 'reset_date')  String? resetDate,  ConsultationHistory? history)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetAiConsultationHistoryModelResponse() when $default != null:
return $default(_that.value,_that.message,_that.trialCount,_that.resetDate,_that.history);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  String? message, @JsonKey(name: 'trial_count')  int? trialCount, @JsonKey(name: 'reset_date')  String? resetDate,  ConsultationHistory? history)  $default,) {final _that = this;
switch (_that) {
case _GetAiConsultationHistoryModelResponse():
return $default(_that.value,_that.message,_that.trialCount,_that.resetDate,_that.history);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  String? message, @JsonKey(name: 'trial_count')  int? trialCount, @JsonKey(name: 'reset_date')  String? resetDate,  ConsultationHistory? history)?  $default,) {final _that = this;
switch (_that) {
case _GetAiConsultationHistoryModelResponse() when $default != null:
return $default(_that.value,_that.message,_that.trialCount,_that.resetDate,_that.history);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetAiConsultationHistoryModelResponse implements GetAiConsultationHistoryModelResponse {
  const _GetAiConsultationHistoryModelResponse({this.value, this.message, @JsonKey(name: 'trial_count') this.trialCount, @JsonKey(name: 'reset_date') this.resetDate, this.history});
  factory _GetAiConsultationHistoryModelResponse.fromJson(Map<String, dynamic> json) => _$GetAiConsultationHistoryModelResponseFromJson(json);

@override final  bool? value;
@override final  String? message;
@override@JsonKey(name: 'trial_count') final  int? trialCount;
@override@JsonKey(name: 'reset_date') final  String? resetDate;
@override final  ConsultationHistory? history;

/// Create a copy of GetAiConsultationHistoryModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetAiConsultationHistoryModelResponseCopyWith<_GetAiConsultationHistoryModelResponse> get copyWith => __$GetAiConsultationHistoryModelResponseCopyWithImpl<_GetAiConsultationHistoryModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetAiConsultationHistoryModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetAiConsultationHistoryModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.message, message) || other.message == message)&&(identical(other.trialCount, trialCount) || other.trialCount == trialCount)&&(identical(other.resetDate, resetDate) || other.resetDate == resetDate)&&(identical(other.history, history) || other.history == history));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,message,trialCount,resetDate,history);
}

@override
String toString() {
    return 'GetAiConsultationHistoryModelResponse(value: $value, message: $message, trialCount: $trialCount, resetDate: $resetDate, history: $history)';
}


}

/// @nodoc
abstract mixin class _$GetAiConsultationHistoryModelResponseCopyWith<$Res> implements $GetAiConsultationHistoryModelResponseCopyWith<$Res> {
  factory _$GetAiConsultationHistoryModelResponseCopyWith(_GetAiConsultationHistoryModelResponse value, $Res Function(_GetAiConsultationHistoryModelResponse) _then) = __$GetAiConsultationHistoryModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, String? message,@JsonKey(name: 'trial_count') int? trialCount,@JsonKey(name: 'reset_date') String? resetDate, ConsultationHistory? history
});


@override $ConsultationHistoryCopyWith<$Res>? get history;

}
/// @nodoc
class __$GetAiConsultationHistoryModelResponseCopyWithImpl<$Res>
    implements _$GetAiConsultationHistoryModelResponseCopyWith<$Res> {
  __$GetAiConsultationHistoryModelResponseCopyWithImpl(this._self, this._then);

  final _GetAiConsultationHistoryModelResponse _self;
  final $Res Function(_GetAiConsultationHistoryModelResponse) _then;

/// Create a copy of GetAiConsultationHistoryModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? message = freezed,Object? trialCount = freezed,Object? resetDate = freezed,Object? history = freezed,}) {
  return _then(_GetAiConsultationHistoryModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,trialCount: freezed == trialCount ? _self.trialCount : trialCount // ignore: cast_nullable_to_non_nullable
as int?,resetDate: freezed == resetDate ? _self.resetDate : resetDate // ignore: cast_nullable_to_non_nullable
as String?,history: freezed == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as ConsultationHistory?,
  ));
}

/// Create a copy of GetAiConsultationHistoryModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConsultationHistoryCopyWith<$Res>? get history {
    if (_self.history == null) {
    return null;
  }

  return $ConsultationHistoryCopyWith<$Res>(_self.history!, (value) {
    return _then(_self.copyWith(history: value));
  });
}
}


/// @nodoc
mixin _$ConsultationHistory {

@JsonKey(name: 'current_page') int? get currentPage; List<ConsultationData>? get data; int? get total;@JsonKey(name: 'last_page') int? get lastPage;
/// Create a copy of ConsultationHistory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConsultationHistoryCopyWith<ConsultationHistory> get copyWith => _$ConsultationHistoryCopyWithImpl<ConsultationHistory>(this as ConsultationHistory, _$identity);

  /// Serializes this ConsultationHistory to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ConsultationHistory;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConsultationHistory&&(identical(other.currentPage, _this.currentPage) || other.currentPage == _this.currentPage)&&const DeepCollectionEquality().equals(other.data, _this.data)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.lastPage, _this.lastPage) || other.lastPage == _this.lastPage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ConsultationHistory;
  return Object.hash(runtimeType,_this.currentPage,const DeepCollectionEquality().hash(_this.data),_this.total,_this.lastPage);
}

@override
String toString() {
  final _this = this as ConsultationHistory;
  return 'ConsultationHistory(currentPage: ${_this.currentPage}, data: ${_this.data}, total: ${_this.total}, lastPage: ${_this.lastPage})';
}


}

/// @nodoc
abstract mixin class $ConsultationHistoryCopyWith<$Res>  {
  factory $ConsultationHistoryCopyWith(ConsultationHistory value, $Res Function(ConsultationHistory) _then) = _$ConsultationHistoryCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'current_page') int? currentPage, List<ConsultationData>? data, int? total,@JsonKey(name: 'last_page') int? lastPage
});




}
/// @nodoc
class _$ConsultationHistoryCopyWithImpl<$Res>
    implements $ConsultationHistoryCopyWith<$Res> {
  _$ConsultationHistoryCopyWithImpl(this._self, this._then);

  final ConsultationHistory _self;
  final $Res Function(ConsultationHistory) _then;

/// Create a copy of ConsultationHistory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentPage = freezed,Object? data = freezed,Object? total = freezed,Object? lastPage = freezed,}) {
  return _then(ConsultationHistory(
currentPage: freezed == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<ConsultationData>?,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,lastPage: freezed == lastPage ? _self.lastPage : lastPage // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ConsultationHistory].
extension ConsultationHistoryPatterns on ConsultationHistory {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConsultationHistory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConsultationHistory() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConsultationHistory value)  $default,){
final _that = this;
switch (_that) {
case _ConsultationHistory():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConsultationHistory value)?  $default,){
final _that = this;
switch (_that) {
case _ConsultationHistory() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'current_page')  int? currentPage,  List<ConsultationData>? data,  int? total, @JsonKey(name: 'last_page')  int? lastPage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConsultationHistory() when $default != null:
return $default(_that.currentPage,_that.data,_that.total,_that.lastPage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'current_page')  int? currentPage,  List<ConsultationData>? data,  int? total, @JsonKey(name: 'last_page')  int? lastPage)  $default,) {final _that = this;
switch (_that) {
case _ConsultationHistory():
return $default(_that.currentPage,_that.data,_that.total,_that.lastPage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'current_page')  int? currentPage,  List<ConsultationData>? data,  int? total, @JsonKey(name: 'last_page')  int? lastPage)?  $default,) {final _that = this;
switch (_that) {
case _ConsultationHistory() when $default != null:
return $default(_that.currentPage,_that.data,_that.total,_that.lastPage);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ConsultationHistory implements ConsultationHistory {
  const _ConsultationHistory({@JsonKey(name: 'current_page') this.currentPage,  List<ConsultationData>? data, this.total, @JsonKey(name: 'last_page') this.lastPage}): _data = data;
  factory _ConsultationHistory.fromJson(Map<String, dynamic> json) => _$ConsultationHistoryFromJson(json);

@override@JsonKey(name: 'current_page') final  int? currentPage;
 final  List<ConsultationData>? _data;
@override List<ConsultationData>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  int? total;
@override@JsonKey(name: 'last_page') final  int? lastPage;

/// Create a copy of ConsultationHistory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConsultationHistoryCopyWith<_ConsultationHistory> get copyWith => __$ConsultationHistoryCopyWithImpl<_ConsultationHistory>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ConsultationHistoryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConsultationHistory&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&const DeepCollectionEquality().equals(other.data, _data)&&(identical(other.total, total) || other.total == total)&&(identical(other.lastPage, lastPage) || other.lastPage == lastPage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,currentPage,const DeepCollectionEquality().hash(_data),total,lastPage);
}

@override
String toString() {
    return 'ConsultationHistory(currentPage: $currentPage, data: $data, total: $total, lastPage: $lastPage)';
}


}

/// @nodoc
abstract mixin class _$ConsultationHistoryCopyWith<$Res> implements $ConsultationHistoryCopyWith<$Res> {
  factory _$ConsultationHistoryCopyWith(_ConsultationHistory value, $Res Function(_ConsultationHistory) _then) = __$ConsultationHistoryCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'current_page') int? currentPage, List<ConsultationData>? data, int? total,@JsonKey(name: 'last_page') int? lastPage
});




}
/// @nodoc
class __$ConsultationHistoryCopyWithImpl<$Res>
    implements _$ConsultationHistoryCopyWith<$Res> {
  __$ConsultationHistoryCopyWithImpl(this._self, this._then);

  final _ConsultationHistory _self;
  final $Res Function(_ConsultationHistory) _then;

/// Create a copy of ConsultationHistory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentPage = freezed,Object? data = freezed,Object? total = freezed,Object? lastPage = freezed,}) {
  return _then(_ConsultationHistory(
currentPage: freezed == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int?,data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<ConsultationData>?,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,lastPage: freezed == lastPage ? _self.lastPage : lastPage // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$ConsultationData {

 int? get id;@JsonKey(name: 'doctor_id') int? get doctorId;@JsonKey(name: 'patient_id') int? get patientId; String? get question; String? get response;/// The question the doctor typed (v4).
 String? get asked;@JsonKey(name: 'created_at') String? get createdAt;
/// Create a copy of ConsultationData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConsultationDataCopyWith<ConsultationData> get copyWith => _$ConsultationDataCopyWithImpl<ConsultationData>(this as ConsultationData, _$identity);

  /// Serializes this ConsultationData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ConsultationData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConsultationData&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.doctorId, _this.doctorId) || other.doctorId == _this.doctorId)&&(identical(other.patientId, _this.patientId) || other.patientId == _this.patientId)&&(identical(other.question, _this.question) || other.question == _this.question)&&(identical(other.response, _this.response) || other.response == _this.response)&&(identical(other.asked, _this.asked) || other.asked == _this.asked)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ConsultationData;
  return Object.hash(runtimeType,_this.id,_this.doctorId,_this.patientId,_this.question,_this.response,_this.asked,_this.createdAt);
}

@override
String toString() {
  final _this = this as ConsultationData;
  return 'ConsultationData(id: ${_this.id}, doctorId: ${_this.doctorId}, patientId: ${_this.patientId}, question: ${_this.question}, response: ${_this.response}, asked: ${_this.asked}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $ConsultationDataCopyWith<$Res>  {
  factory $ConsultationDataCopyWith(ConsultationData value, $Res Function(ConsultationData) _then) = _$ConsultationDataCopyWithImpl;
@useResult
$Res call({
 int? id,@JsonKey(name: 'doctor_id') int? doctorId,@JsonKey(name: 'patient_id') int? patientId, String? question, String? response, String? asked,@JsonKey(name: 'created_at') String? createdAt
});




}
/// @nodoc
class _$ConsultationDataCopyWithImpl<$Res>
    implements $ConsultationDataCopyWith<$Res> {
  _$ConsultationDataCopyWithImpl(this._self, this._then);

  final ConsultationData _self;
  final $Res Function(ConsultationData) _then;

/// Create a copy of ConsultationData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? doctorId = freezed,Object? patientId = freezed,Object? question = freezed,Object? response = freezed,Object? asked = freezed,Object? createdAt = freezed,}) {
  return _then(ConsultationData(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,doctorId: freezed == doctorId ? _self.doctorId : doctorId // ignore: cast_nullable_to_non_nullable
as int?,patientId: freezed == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int?,question: freezed == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String?,response: freezed == response ? _self.response : response // ignore: cast_nullable_to_non_nullable
as String?,asked: freezed == asked ? _self.asked : asked // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ConsultationData].
extension ConsultationDataPatterns on ConsultationData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConsultationData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConsultationData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConsultationData value)  $default,){
final _that = this;
switch (_that) {
case _ConsultationData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConsultationData value)?  $default,){
final _that = this;
switch (_that) {
case _ConsultationData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'doctor_id')  int? doctorId, @JsonKey(name: 'patient_id')  int? patientId,  String? question,  String? response,  String? asked, @JsonKey(name: 'created_at')  String? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConsultationData() when $default != null:
return $default(_that.id,_that.doctorId,_that.patientId,_that.question,_that.response,_that.asked,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'doctor_id')  int? doctorId, @JsonKey(name: 'patient_id')  int? patientId,  String? question,  String? response,  String? asked, @JsonKey(name: 'created_at')  String? createdAt)  $default,) {final _that = this;
switch (_that) {
case _ConsultationData():
return $default(_that.id,_that.doctorId,_that.patientId,_that.question,_that.response,_that.asked,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id, @JsonKey(name: 'doctor_id')  int? doctorId, @JsonKey(name: 'patient_id')  int? patientId,  String? question,  String? response,  String? asked, @JsonKey(name: 'created_at')  String? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _ConsultationData() when $default != null:
return $default(_that.id,_that.doctorId,_that.patientId,_that.question,_that.response,_that.asked,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ConsultationData implements ConsultationData {
  const _ConsultationData({this.id, @JsonKey(name: 'doctor_id') this.doctorId, @JsonKey(name: 'patient_id') this.patientId, this.question, this.response, this.asked, @JsonKey(name: 'created_at') this.createdAt});
  factory _ConsultationData.fromJson(Map<String, dynamic> json) => _$ConsultationDataFromJson(json);

@override final  int? id;
@override@JsonKey(name: 'doctor_id') final  int? doctorId;
@override@JsonKey(name: 'patient_id') final  int? patientId;
@override final  String? question;
@override final  String? response;
/// The question the doctor typed (v4).
@override final  String? asked;
@override@JsonKey(name: 'created_at') final  String? createdAt;

/// Create a copy of ConsultationData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConsultationDataCopyWith<_ConsultationData> get copyWith => __$ConsultationDataCopyWithImpl<_ConsultationData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ConsultationDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConsultationData&&(identical(other.id, id) || other.id == id)&&(identical(other.doctorId, doctorId) || other.doctorId == doctorId)&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.question, question) || other.question == question)&&(identical(other.response, response) || other.response == response)&&(identical(other.asked, asked) || other.asked == asked)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,doctorId,patientId,question,response,asked,createdAt);
}

@override
String toString() {
    return 'ConsultationData(id: $id, doctorId: $doctorId, patientId: $patientId, question: $question, response: $response, asked: $asked, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$ConsultationDataCopyWith<$Res> implements $ConsultationDataCopyWith<$Res> {
  factory _$ConsultationDataCopyWith(_ConsultationData value, $Res Function(_ConsultationData) _then) = __$ConsultationDataCopyWithImpl;
@override @useResult
$Res call({
 int? id,@JsonKey(name: 'doctor_id') int? doctorId,@JsonKey(name: 'patient_id') int? patientId, String? question, String? response, String? asked,@JsonKey(name: 'created_at') String? createdAt
});




}
/// @nodoc
class __$ConsultationDataCopyWithImpl<$Res>
    implements _$ConsultationDataCopyWith<$Res> {
  __$ConsultationDataCopyWithImpl(this._self, this._then);

  final _ConsultationData _self;
  final $Res Function(_ConsultationData) _then;

/// Create a copy of ConsultationData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? doctorId = freezed,Object? patientId = freezed,Object? question = freezed,Object? response = freezed,Object? asked = freezed,Object? createdAt = freezed,}) {
  return _then(_ConsultationData(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,doctorId: freezed == doctorId ? _self.doctorId : doctorId // ignore: cast_nullable_to_non_nullable
as int?,patientId: freezed == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int?,question: freezed == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String?,response: freezed == response ? _self.response : response // ignore: cast_nullable_to_non_nullable
as String?,asked: freezed == asked ? _self.asked : asked // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
