// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_all_notifications_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetAllNotificationsModelResponse {

 bool? get value; String? get unreadCount; List<NotificationsModel>? get todayRecords; RecentNotificationForPagenationModel? get recentRecords;
/// Create a copy of GetAllNotificationsModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetAllNotificationsModelResponseCopyWith<GetAllNotificationsModelResponse> get copyWith => _$GetAllNotificationsModelResponseCopyWithImpl<GetAllNotificationsModelResponse>(this as GetAllNotificationsModelResponse, _$identity);

  /// Serializes this GetAllNotificationsModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetAllNotificationsModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetAllNotificationsModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.unreadCount, _this.unreadCount) || other.unreadCount == _this.unreadCount)&&const DeepCollectionEquality().equals(other.todayRecords, _this.todayRecords)&&(identical(other.recentRecords, _this.recentRecords) || other.recentRecords == _this.recentRecords));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetAllNotificationsModelResponse;
  return Object.hash(runtimeType,_this.value,_this.unreadCount,const DeepCollectionEquality().hash(_this.todayRecords),_this.recentRecords);
}

@override
String toString() {
  final _this = this as GetAllNotificationsModelResponse;
  return 'GetAllNotificationsModelResponse(value: ${_this.value}, unreadCount: ${_this.unreadCount}, todayRecords: ${_this.todayRecords}, recentRecords: ${_this.recentRecords})';
}


}

/// @nodoc
abstract mixin class $GetAllNotificationsModelResponseCopyWith<$Res>  {
  factory $GetAllNotificationsModelResponseCopyWith(GetAllNotificationsModelResponse value, $Res Function(GetAllNotificationsModelResponse) _then) = _$GetAllNotificationsModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, String? unreadCount, List<NotificationsModel>? todayRecords, RecentNotificationForPagenationModel? recentRecords
});


$RecentNotificationForPagenationModelCopyWith<$Res>? get recentRecords;

}
/// @nodoc
class _$GetAllNotificationsModelResponseCopyWithImpl<$Res>
    implements $GetAllNotificationsModelResponseCopyWith<$Res> {
  _$GetAllNotificationsModelResponseCopyWithImpl(this._self, this._then);

  final GetAllNotificationsModelResponse _self;
  final $Res Function(GetAllNotificationsModelResponse) _then;

/// Create a copy of GetAllNotificationsModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? unreadCount = freezed,Object? todayRecords = freezed,Object? recentRecords = freezed,}) {
  return _then(GetAllNotificationsModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,unreadCount: freezed == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as String?,todayRecords: freezed == todayRecords ? _self.todayRecords : todayRecords // ignore: cast_nullable_to_non_nullable
as List<NotificationsModel>?,recentRecords: freezed == recentRecords ? _self.recentRecords : recentRecords // ignore: cast_nullable_to_non_nullable
as RecentNotificationForPagenationModel?,
  ));
}
/// Create a copy of GetAllNotificationsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecentNotificationForPagenationModelCopyWith<$Res>? get recentRecords {
    if (_self.recentRecords == null) {
    return null;
  }

  return $RecentNotificationForPagenationModelCopyWith<$Res>(_self.recentRecords!, (value) {
    return _then(_self.copyWith(recentRecords: value));
  });
}
}


/// Adds pattern-matching-related methods to [GetAllNotificationsModelResponse].
extension GetAllNotificationsModelResponsePatterns on GetAllNotificationsModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetAllNotificationsModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetAllNotificationsModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetAllNotificationsModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetAllNotificationsModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetAllNotificationsModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetAllNotificationsModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  String? unreadCount,  List<NotificationsModel>? todayRecords,  RecentNotificationForPagenationModel? recentRecords)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetAllNotificationsModelResponse() when $default != null:
return $default(_that.value,_that.unreadCount,_that.todayRecords,_that.recentRecords);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  String? unreadCount,  List<NotificationsModel>? todayRecords,  RecentNotificationForPagenationModel? recentRecords)  $default,) {final _that = this;
switch (_that) {
case _GetAllNotificationsModelResponse():
return $default(_that.value,_that.unreadCount,_that.todayRecords,_that.recentRecords);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  String? unreadCount,  List<NotificationsModel>? todayRecords,  RecentNotificationForPagenationModel? recentRecords)?  $default,) {final _that = this;
switch (_that) {
case _GetAllNotificationsModelResponse() when $default != null:
return $default(_that.value,_that.unreadCount,_that.todayRecords,_that.recentRecords);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetAllNotificationsModelResponse implements GetAllNotificationsModelResponse {
  const _GetAllNotificationsModelResponse({this.value, this.unreadCount,  List<NotificationsModel>? todayRecords, this.recentRecords}): _todayRecords = todayRecords;
  factory _GetAllNotificationsModelResponse.fromJson(Map<String, dynamic> json) => _$GetAllNotificationsModelResponseFromJson(json);

@override final  bool? value;
@override final  String? unreadCount;
 final  List<NotificationsModel>? _todayRecords;
@override List<NotificationsModel>? get todayRecords {
  final value = _todayRecords;
  if (value == null) return null;
  if (_todayRecords is EqualUnmodifiableListView) return _todayRecords;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  RecentNotificationForPagenationModel? recentRecords;

/// Create a copy of GetAllNotificationsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetAllNotificationsModelResponseCopyWith<_GetAllNotificationsModelResponse> get copyWith => __$GetAllNotificationsModelResponseCopyWithImpl<_GetAllNotificationsModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetAllNotificationsModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetAllNotificationsModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.unreadCount, unreadCount) || other.unreadCount == unreadCount)&&const DeepCollectionEquality().equals(other.todayRecords, _todayRecords)&&(identical(other.recentRecords, recentRecords) || other.recentRecords == recentRecords));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,unreadCount,const DeepCollectionEquality().hash(_todayRecords),recentRecords);
}

@override
String toString() {
    return 'GetAllNotificationsModelResponse(value: $value, unreadCount: $unreadCount, todayRecords: $todayRecords, recentRecords: $recentRecords)';
}


}

/// @nodoc
abstract mixin class _$GetAllNotificationsModelResponseCopyWith<$Res> implements $GetAllNotificationsModelResponseCopyWith<$Res> {
  factory _$GetAllNotificationsModelResponseCopyWith(_GetAllNotificationsModelResponse value, $Res Function(_GetAllNotificationsModelResponse) _then) = __$GetAllNotificationsModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, String? unreadCount, List<NotificationsModel>? todayRecords, RecentNotificationForPagenationModel? recentRecords
});


@override $RecentNotificationForPagenationModelCopyWith<$Res>? get recentRecords;

}
/// @nodoc
class __$GetAllNotificationsModelResponseCopyWithImpl<$Res>
    implements _$GetAllNotificationsModelResponseCopyWith<$Res> {
  __$GetAllNotificationsModelResponseCopyWithImpl(this._self, this._then);

  final _GetAllNotificationsModelResponse _self;
  final $Res Function(_GetAllNotificationsModelResponse) _then;

/// Create a copy of GetAllNotificationsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? unreadCount = freezed,Object? todayRecords = freezed,Object? recentRecords = freezed,}) {
  return _then(_GetAllNotificationsModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,unreadCount: freezed == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as String?,todayRecords: freezed == todayRecords ? _self._todayRecords : todayRecords // ignore: cast_nullable_to_non_nullable
as List<NotificationsModel>?,recentRecords: freezed == recentRecords ? _self.recentRecords : recentRecords // ignore: cast_nullable_to_non_nullable
as RecentNotificationForPagenationModel?,
  ));
}

/// Create a copy of GetAllNotificationsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecentNotificationForPagenationModelCopyWith<$Res>? get recentRecords {
    if (_self.recentRecords == null) {
    return null;
  }

  return $RecentNotificationForPagenationModelCopyWith<$Res>(_self.recentRecords!, (value) {
    return _then(_self.copyWith(recentRecords: value));
  });
}
}


/// @nodoc
mixin _$RecentNotificationForPagenationModel {

 List<NotificationsModel>? get data;@JsonKey(name: 'current_page') int? get currentPage;@JsonKey(name: 'first_page_url') String? get firstPageUrl; int? get from;@JsonKey(name: 'last_page') int? get lastPage;@JsonKey(name: 'last_page_url') String? get lastPageUrl; List<Link>? get links;@JsonKey(name: 'next_page_url') String? get nextPageUrl; String? get path; int? get perPage;@JsonKey(name: 'prev_page_url') String? get prevPageUrl; int? get to; int? get total;
/// Create a copy of RecentNotificationForPagenationModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecentNotificationForPagenationModelCopyWith<RecentNotificationForPagenationModel> get copyWith => _$RecentNotificationForPagenationModelCopyWithImpl<RecentNotificationForPagenationModel>(this as RecentNotificationForPagenationModel, _$identity);

  /// Serializes this RecentNotificationForPagenationModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecentNotificationForPagenationModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecentNotificationForPagenationModel&&const DeepCollectionEquality().equals(other.data, _this.data)&&(identical(other.currentPage, _this.currentPage) || other.currentPage == _this.currentPage)&&(identical(other.firstPageUrl, _this.firstPageUrl) || other.firstPageUrl == _this.firstPageUrl)&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.lastPage, _this.lastPage) || other.lastPage == _this.lastPage)&&(identical(other.lastPageUrl, _this.lastPageUrl) || other.lastPageUrl == _this.lastPageUrl)&&const DeepCollectionEquality().equals(other.links, _this.links)&&(identical(other.nextPageUrl, _this.nextPageUrl) || other.nextPageUrl == _this.nextPageUrl)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.perPage, _this.perPage) || other.perPage == _this.perPage)&&(identical(other.prevPageUrl, _this.prevPageUrl) || other.prevPageUrl == _this.prevPageUrl)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecentNotificationForPagenationModel;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.data),_this.currentPage,_this.firstPageUrl,_this.from,_this.lastPage,_this.lastPageUrl,const DeepCollectionEquality().hash(_this.links),_this.nextPageUrl,_this.path,_this.perPage,_this.prevPageUrl,_this.to,_this.total);
}

@override
String toString() {
  final _this = this as RecentNotificationForPagenationModel;
  return 'RecentNotificationForPagenationModel(data: ${_this.data}, currentPage: ${_this.currentPage}, firstPageUrl: ${_this.firstPageUrl}, from: ${_this.from}, lastPage: ${_this.lastPage}, lastPageUrl: ${_this.lastPageUrl}, links: ${_this.links}, nextPageUrl: ${_this.nextPageUrl}, path: ${_this.path}, perPage: ${_this.perPage}, prevPageUrl: ${_this.prevPageUrl}, to: ${_this.to}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $RecentNotificationForPagenationModelCopyWith<$Res>  {
  factory $RecentNotificationForPagenationModelCopyWith(RecentNotificationForPagenationModel value, $Res Function(RecentNotificationForPagenationModel) _then) = _$RecentNotificationForPagenationModelCopyWithImpl;
@useResult
$Res call({
 List<NotificationsModel>? data,@JsonKey(name: 'current_page') int? currentPage,@JsonKey(name: 'first_page_url') String? firstPageUrl, int? from,@JsonKey(name: 'last_page') int? lastPage,@JsonKey(name: 'last_page_url') String? lastPageUrl, List<Link>? links,@JsonKey(name: 'next_page_url') String? nextPageUrl, String? path, int? perPage,@JsonKey(name: 'prev_page_url') String? prevPageUrl, int? to, int? total
});




}
/// @nodoc
class _$RecentNotificationForPagenationModelCopyWithImpl<$Res>
    implements $RecentNotificationForPagenationModelCopyWith<$Res> {
  _$RecentNotificationForPagenationModelCopyWithImpl(this._self, this._then);

  final RecentNotificationForPagenationModel _self;
  final $Res Function(RecentNotificationForPagenationModel) _then;

/// Create a copy of RecentNotificationForPagenationModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = freezed,Object? currentPage = freezed,Object? firstPageUrl = freezed,Object? from = freezed,Object? lastPage = freezed,Object? lastPageUrl = freezed,Object? links = freezed,Object? nextPageUrl = freezed,Object? path = freezed,Object? perPage = freezed,Object? prevPageUrl = freezed,Object? to = freezed,Object? total = freezed,}) {
  return _then(RecentNotificationForPagenationModel(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<NotificationsModel>?,currentPage: freezed == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int?,firstPageUrl: freezed == firstPageUrl ? _self.firstPageUrl : firstPageUrl // ignore: cast_nullable_to_non_nullable
as String?,from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as int?,lastPage: freezed == lastPage ? _self.lastPage : lastPage // ignore: cast_nullable_to_non_nullable
as int?,lastPageUrl: freezed == lastPageUrl ? _self.lastPageUrl : lastPageUrl // ignore: cast_nullable_to_non_nullable
as String?,links: freezed == links ? _self.links : links // ignore: cast_nullable_to_non_nullable
as List<Link>?,nextPageUrl: freezed == nextPageUrl ? _self.nextPageUrl : nextPageUrl // ignore: cast_nullable_to_non_nullable
as String?,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,perPage: freezed == perPage ? _self.perPage : perPage // ignore: cast_nullable_to_non_nullable
as int?,prevPageUrl: freezed == prevPageUrl ? _self.prevPageUrl : prevPageUrl // ignore: cast_nullable_to_non_nullable
as String?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as int?,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [RecentNotificationForPagenationModel].
extension RecentNotificationForPagenationModelPatterns on RecentNotificationForPagenationModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecentNotificationForPagenationModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecentNotificationForPagenationModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecentNotificationForPagenationModel value)  $default,){
final _that = this;
switch (_that) {
case _RecentNotificationForPagenationModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecentNotificationForPagenationModel value)?  $default,){
final _that = this;
switch (_that) {
case _RecentNotificationForPagenationModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<NotificationsModel>? data, @JsonKey(name: 'current_page')  int? currentPage, @JsonKey(name: 'first_page_url')  String? firstPageUrl,  int? from, @JsonKey(name: 'last_page')  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl,  List<Link>? links, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path,  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl,  int? to,  int? total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecentNotificationForPagenationModel() when $default != null:
return $default(_that.data,_that.currentPage,_that.firstPageUrl,_that.from,_that.lastPage,_that.lastPageUrl,_that.links,_that.nextPageUrl,_that.path,_that.perPage,_that.prevPageUrl,_that.to,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<NotificationsModel>? data, @JsonKey(name: 'current_page')  int? currentPage, @JsonKey(name: 'first_page_url')  String? firstPageUrl,  int? from, @JsonKey(name: 'last_page')  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl,  List<Link>? links, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path,  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl,  int? to,  int? total)  $default,) {final _that = this;
switch (_that) {
case _RecentNotificationForPagenationModel():
return $default(_that.data,_that.currentPage,_that.firstPageUrl,_that.from,_that.lastPage,_that.lastPageUrl,_that.links,_that.nextPageUrl,_that.path,_that.perPage,_that.prevPageUrl,_that.to,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<NotificationsModel>? data, @JsonKey(name: 'current_page')  int? currentPage, @JsonKey(name: 'first_page_url')  String? firstPageUrl,  int? from, @JsonKey(name: 'last_page')  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl,  List<Link>? links, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path,  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl,  int? to,  int? total)?  $default,) {final _that = this;
switch (_that) {
case _RecentNotificationForPagenationModel() when $default != null:
return $default(_that.data,_that.currentPage,_that.firstPageUrl,_that.from,_that.lastPage,_that.lastPageUrl,_that.links,_that.nextPageUrl,_that.path,_that.perPage,_that.prevPageUrl,_that.to,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecentNotificationForPagenationModel implements RecentNotificationForPagenationModel {
  const _RecentNotificationForPagenationModel({ List<NotificationsModel>? data, @JsonKey(name: 'current_page') this.currentPage, @JsonKey(name: 'first_page_url') this.firstPageUrl, this.from, @JsonKey(name: 'last_page') this.lastPage, @JsonKey(name: 'last_page_url') this.lastPageUrl,  List<Link>? links, @JsonKey(name: 'next_page_url') this.nextPageUrl, this.path, this.perPage, @JsonKey(name: 'prev_page_url') this.prevPageUrl, this.to, this.total}): _data = data,_links = links;
  factory _RecentNotificationForPagenationModel.fromJson(Map<String, dynamic> json) => _$RecentNotificationForPagenationModelFromJson(json);

 final  List<NotificationsModel>? _data;
@override List<NotificationsModel>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'current_page') final  int? currentPage;
@override@JsonKey(name: 'first_page_url') final  String? firstPageUrl;
@override final  int? from;
@override@JsonKey(name: 'last_page') final  int? lastPage;
@override@JsonKey(name: 'last_page_url') final  String? lastPageUrl;
 final  List<Link>? _links;
@override List<Link>? get links {
  final value = _links;
  if (value == null) return null;
  if (_links is EqualUnmodifiableListView) return _links;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'next_page_url') final  String? nextPageUrl;
@override final  String? path;
@override final  int? perPage;
@override@JsonKey(name: 'prev_page_url') final  String? prevPageUrl;
@override final  int? to;
@override final  int? total;

/// Create a copy of RecentNotificationForPagenationModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecentNotificationForPagenationModelCopyWith<_RecentNotificationForPagenationModel> get copyWith => __$RecentNotificationForPagenationModelCopyWithImpl<_RecentNotificationForPagenationModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecentNotificationForPagenationModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecentNotificationForPagenationModel&&const DeepCollectionEquality().equals(other.data, _data)&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&(identical(other.firstPageUrl, firstPageUrl) || other.firstPageUrl == firstPageUrl)&&(identical(other.from, from) || other.from == from)&&(identical(other.lastPage, lastPage) || other.lastPage == lastPage)&&(identical(other.lastPageUrl, lastPageUrl) || other.lastPageUrl == lastPageUrl)&&const DeepCollectionEquality().equals(other.links, _links)&&(identical(other.nextPageUrl, nextPageUrl) || other.nextPageUrl == nextPageUrl)&&(identical(other.path, path) || other.path == path)&&(identical(other.perPage, perPage) || other.perPage == perPage)&&(identical(other.prevPageUrl, prevPageUrl) || other.prevPageUrl == prevPageUrl)&&(identical(other.to, to) || other.to == to)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_data),currentPage,firstPageUrl,from,lastPage,lastPageUrl,const DeepCollectionEquality().hash(_links),nextPageUrl,path,perPage,prevPageUrl,to,total);
}

@override
String toString() {
    return 'RecentNotificationForPagenationModel(data: $data, currentPage: $currentPage, firstPageUrl: $firstPageUrl, from: $from, lastPage: $lastPage, lastPageUrl: $lastPageUrl, links: $links, nextPageUrl: $nextPageUrl, path: $path, perPage: $perPage, prevPageUrl: $prevPageUrl, to: $to, total: $total)';
}


}

/// @nodoc
abstract mixin class _$RecentNotificationForPagenationModelCopyWith<$Res> implements $RecentNotificationForPagenationModelCopyWith<$Res> {
  factory _$RecentNotificationForPagenationModelCopyWith(_RecentNotificationForPagenationModel value, $Res Function(_RecentNotificationForPagenationModel) _then) = __$RecentNotificationForPagenationModelCopyWithImpl;
@override @useResult
$Res call({
 List<NotificationsModel>? data,@JsonKey(name: 'current_page') int? currentPage,@JsonKey(name: 'first_page_url') String? firstPageUrl, int? from,@JsonKey(name: 'last_page') int? lastPage,@JsonKey(name: 'last_page_url') String? lastPageUrl, List<Link>? links,@JsonKey(name: 'next_page_url') String? nextPageUrl, String? path, int? perPage,@JsonKey(name: 'prev_page_url') String? prevPageUrl, int? to, int? total
});




}
/// @nodoc
class __$RecentNotificationForPagenationModelCopyWithImpl<$Res>
    implements _$RecentNotificationForPagenationModelCopyWith<$Res> {
  __$RecentNotificationForPagenationModelCopyWithImpl(this._self, this._then);

  final _RecentNotificationForPagenationModel _self;
  final $Res Function(_RecentNotificationForPagenationModel) _then;

/// Create a copy of RecentNotificationForPagenationModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,Object? currentPage = freezed,Object? firstPageUrl = freezed,Object? from = freezed,Object? lastPage = freezed,Object? lastPageUrl = freezed,Object? links = freezed,Object? nextPageUrl = freezed,Object? path = freezed,Object? perPage = freezed,Object? prevPageUrl = freezed,Object? to = freezed,Object? total = freezed,}) {
  return _then(_RecentNotificationForPagenationModel(
data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<NotificationsModel>?,currentPage: freezed == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int?,firstPageUrl: freezed == firstPageUrl ? _self.firstPageUrl : firstPageUrl // ignore: cast_nullable_to_non_nullable
as String?,from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as int?,lastPage: freezed == lastPage ? _self.lastPage : lastPage // ignore: cast_nullable_to_non_nullable
as int?,lastPageUrl: freezed == lastPageUrl ? _self.lastPageUrl : lastPageUrl // ignore: cast_nullable_to_non_nullable
as String?,links: freezed == links ? _self._links : links // ignore: cast_nullable_to_non_nullable
as List<Link>?,nextPageUrl: freezed == nextPageUrl ? _self.nextPageUrl : nextPageUrl // ignore: cast_nullable_to_non_nullable
as String?,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,perPage: freezed == perPage ? _self.perPage : perPage // ignore: cast_nullable_to_non_nullable
as int?,prevPageUrl: freezed == prevPageUrl ? _self.prevPageUrl : prevPageUrl // ignore: cast_nullable_to_non_nullable
as String?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as int?,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$NotificationsModel {

 int? get id; bool? get read; String? get type; String? get content;@JsonKey(name: 'is_open') bool? get isOpen;@JsonKey(name: 'type_id') int? get typeId;@JsonKey(name: 'created_at') String? get createdAt; PatientNotificationModel? get patient;@JsonKey(name: 'type_doctor') TypeDoctorForNotificationModel? get typeDoctor;/// The page a notice opens when its type does not tell it.
 String? get opens;/// The filter a notice falls under, a name of `NotificationCategory`.
 String? get category;
/// Create a copy of NotificationsModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationsModelCopyWith<NotificationsModel> get copyWith => _$NotificationsModelCopyWithImpl<NotificationsModel>(this as NotificationsModel, _$identity);

  /// Serializes this NotificationsModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NotificationsModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationsModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.read, _this.read) || other.read == _this.read)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.isOpen, _this.isOpen) || other.isOpen == _this.isOpen)&&(identical(other.typeId, _this.typeId) || other.typeId == _this.typeId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.patient, _this.patient) || other.patient == _this.patient)&&(identical(other.typeDoctor, _this.typeDoctor) || other.typeDoctor == _this.typeDoctor)&&(identical(other.opens, _this.opens) || other.opens == _this.opens)&&(identical(other.category, _this.category) || other.category == _this.category));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NotificationsModel;
  return Object.hash(runtimeType,_this.id,_this.read,_this.type,_this.content,_this.isOpen,_this.typeId,_this.createdAt,_this.patient,_this.typeDoctor,_this.opens,_this.category);
}

@override
String toString() {
  final _this = this as NotificationsModel;
  return 'NotificationsModel(id: ${_this.id}, read: ${_this.read}, type: ${_this.type}, content: ${_this.content}, isOpen: ${_this.isOpen}, typeId: ${_this.typeId}, createdAt: ${_this.createdAt}, patient: ${_this.patient}, typeDoctor: ${_this.typeDoctor}, opens: ${_this.opens}, category: ${_this.category})';
}


}

/// @nodoc
abstract mixin class $NotificationsModelCopyWith<$Res>  {
  factory $NotificationsModelCopyWith(NotificationsModel value, $Res Function(NotificationsModel) _then) = _$NotificationsModelCopyWithImpl;
@useResult
$Res call({
 int? id, bool? read, String? type, String? content,@JsonKey(name: 'is_open') bool? isOpen,@JsonKey(name: 'type_id') int? typeId,@JsonKey(name: 'created_at') String? createdAt, PatientNotificationModel? patient,@JsonKey(name: 'type_doctor') TypeDoctorForNotificationModel? typeDoctor, String? opens, String? category
});


$PatientNotificationModelCopyWith<$Res>? get patient;$TypeDoctorForNotificationModelCopyWith<$Res>? get typeDoctor;

}
/// @nodoc
class _$NotificationsModelCopyWithImpl<$Res>
    implements $NotificationsModelCopyWith<$Res> {
  _$NotificationsModelCopyWithImpl(this._self, this._then);

  final NotificationsModel _self;
  final $Res Function(NotificationsModel) _then;

/// Create a copy of NotificationsModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? read = freezed,Object? type = freezed,Object? content = freezed,Object? isOpen = freezed,Object? typeId = freezed,Object? createdAt = freezed,Object? patient = freezed,Object? typeDoctor = freezed,Object? opens = freezed,Object? category = freezed,}) {
  return _then(NotificationsModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,read: freezed == read ? _self.read : read // ignore: cast_nullable_to_non_nullable
as bool?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,isOpen: freezed == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool?,typeId: freezed == typeId ? _self.typeId : typeId // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,patient: freezed == patient ? _self.patient : patient // ignore: cast_nullable_to_non_nullable
as PatientNotificationModel?,typeDoctor: freezed == typeDoctor ? _self.typeDoctor : typeDoctor // ignore: cast_nullable_to_non_nullable
as TypeDoctorForNotificationModel?,opens: freezed == opens ? _self.opens : opens // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of NotificationsModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PatientNotificationModelCopyWith<$Res>? get patient {
    if (_self.patient == null) {
    return null;
  }

  return $PatientNotificationModelCopyWith<$Res>(_self.patient!, (value) {
    return _then(_self.copyWith(patient: value));
  });
}/// Create a copy of NotificationsModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TypeDoctorForNotificationModelCopyWith<$Res>? get typeDoctor {
    if (_self.typeDoctor == null) {
    return null;
  }

  return $TypeDoctorForNotificationModelCopyWith<$Res>(_self.typeDoctor!, (value) {
    return _then(_self.copyWith(typeDoctor: value));
  });
}
}


/// Adds pattern-matching-related methods to [NotificationsModel].
extension NotificationsModelPatterns on NotificationsModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationsModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationsModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationsModel value)  $default,){
final _that = this;
switch (_that) {
case _NotificationsModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationsModel value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationsModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  bool? read,  String? type,  String? content, @JsonKey(name: 'is_open')  bool? isOpen, @JsonKey(name: 'type_id')  int? typeId, @JsonKey(name: 'created_at')  String? createdAt,  PatientNotificationModel? patient, @JsonKey(name: 'type_doctor')  TypeDoctorForNotificationModel? typeDoctor,  String? opens,  String? category)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationsModel() when $default != null:
return $default(_that.id,_that.read,_that.type,_that.content,_that.isOpen,_that.typeId,_that.createdAt,_that.patient,_that.typeDoctor,_that.opens,_that.category);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  bool? read,  String? type,  String? content, @JsonKey(name: 'is_open')  bool? isOpen, @JsonKey(name: 'type_id')  int? typeId, @JsonKey(name: 'created_at')  String? createdAt,  PatientNotificationModel? patient, @JsonKey(name: 'type_doctor')  TypeDoctorForNotificationModel? typeDoctor,  String? opens,  String? category)  $default,) {final _that = this;
switch (_that) {
case _NotificationsModel():
return $default(_that.id,_that.read,_that.type,_that.content,_that.isOpen,_that.typeId,_that.createdAt,_that.patient,_that.typeDoctor,_that.opens,_that.category);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  bool? read,  String? type,  String? content, @JsonKey(name: 'is_open')  bool? isOpen, @JsonKey(name: 'type_id')  int? typeId, @JsonKey(name: 'created_at')  String? createdAt,  PatientNotificationModel? patient, @JsonKey(name: 'type_doctor')  TypeDoctorForNotificationModel? typeDoctor,  String? opens,  String? category)?  $default,) {final _that = this;
switch (_that) {
case _NotificationsModel() when $default != null:
return $default(_that.id,_that.read,_that.type,_that.content,_that.isOpen,_that.typeId,_that.createdAt,_that.patient,_that.typeDoctor,_that.opens,_that.category);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NotificationsModel implements NotificationsModel {
  const _NotificationsModel({this.id, this.read, this.type, this.content, @JsonKey(name: 'is_open') this.isOpen, @JsonKey(name: 'type_id') this.typeId, @JsonKey(name: 'created_at') this.createdAt, this.patient, @JsonKey(name: 'type_doctor') this.typeDoctor, this.opens, this.category});
  factory _NotificationsModel.fromJson(Map<String, dynamic> json) => _$NotificationsModelFromJson(json);

@override final  int? id;
@override final  bool? read;
@override final  String? type;
@override final  String? content;
@override@JsonKey(name: 'is_open') final  bool? isOpen;
@override@JsonKey(name: 'type_id') final  int? typeId;
@override@JsonKey(name: 'created_at') final  String? createdAt;
@override final  PatientNotificationModel? patient;
@override@JsonKey(name: 'type_doctor') final  TypeDoctorForNotificationModel? typeDoctor;
/// The page a notice opens when its type does not tell it.
@override final  String? opens;
/// The filter a notice falls under, a name of `NotificationCategory`.
@override final  String? category;

/// Create a copy of NotificationsModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationsModelCopyWith<_NotificationsModel> get copyWith => __$NotificationsModelCopyWithImpl<_NotificationsModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationsModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationsModel&&(identical(other.id, id) || other.id == id)&&(identical(other.read, read) || other.read == read)&&(identical(other.type, type) || other.type == type)&&(identical(other.content, content) || other.content == content)&&(identical(other.isOpen, isOpen) || other.isOpen == isOpen)&&(identical(other.typeId, typeId) || other.typeId == typeId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.patient, patient) || other.patient == patient)&&(identical(other.typeDoctor, typeDoctor) || other.typeDoctor == typeDoctor)&&(identical(other.opens, opens) || other.opens == opens)&&(identical(other.category, category) || other.category == category));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,read,type,content,isOpen,typeId,createdAt,patient,typeDoctor,opens,category);
}

@override
String toString() {
    return 'NotificationsModel(id: $id, read: $read, type: $type, content: $content, isOpen: $isOpen, typeId: $typeId, createdAt: $createdAt, patient: $patient, typeDoctor: $typeDoctor, opens: $opens, category: $category)';
}


}

/// @nodoc
abstract mixin class _$NotificationsModelCopyWith<$Res> implements $NotificationsModelCopyWith<$Res> {
  factory _$NotificationsModelCopyWith(_NotificationsModel value, $Res Function(_NotificationsModel) _then) = __$NotificationsModelCopyWithImpl;
@override @useResult
$Res call({
 int? id, bool? read, String? type, String? content,@JsonKey(name: 'is_open') bool? isOpen,@JsonKey(name: 'type_id') int? typeId,@JsonKey(name: 'created_at') String? createdAt, PatientNotificationModel? patient,@JsonKey(name: 'type_doctor') TypeDoctorForNotificationModel? typeDoctor, String? opens, String? category
});


@override $PatientNotificationModelCopyWith<$Res>? get patient;@override $TypeDoctorForNotificationModelCopyWith<$Res>? get typeDoctor;

}
/// @nodoc
class __$NotificationsModelCopyWithImpl<$Res>
    implements _$NotificationsModelCopyWith<$Res> {
  __$NotificationsModelCopyWithImpl(this._self, this._then);

  final _NotificationsModel _self;
  final $Res Function(_NotificationsModel) _then;

/// Create a copy of NotificationsModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? read = freezed,Object? type = freezed,Object? content = freezed,Object? isOpen = freezed,Object? typeId = freezed,Object? createdAt = freezed,Object? patient = freezed,Object? typeDoctor = freezed,Object? opens = freezed,Object? category = freezed,}) {
  return _then(_NotificationsModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,read: freezed == read ? _self.read : read // ignore: cast_nullable_to_non_nullable
as bool?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,isOpen: freezed == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool?,typeId: freezed == typeId ? _self.typeId : typeId // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,patient: freezed == patient ? _self.patient : patient // ignore: cast_nullable_to_non_nullable
as PatientNotificationModel?,typeDoctor: freezed == typeDoctor ? _self.typeDoctor : typeDoctor // ignore: cast_nullable_to_non_nullable
as TypeDoctorForNotificationModel?,opens: freezed == opens ? _self.opens : opens // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of NotificationsModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PatientNotificationModelCopyWith<$Res>? get patient {
    if (_self.patient == null) {
    return null;
  }

  return $PatientNotificationModelCopyWith<$Res>(_self.patient!, (value) {
    return _then(_self.copyWith(patient: value));
  });
}/// Create a copy of NotificationsModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TypeDoctorForNotificationModelCopyWith<$Res>? get typeDoctor {
    if (_self.typeDoctor == null) {
    return null;
  }

  return $TypeDoctorForNotificationModelCopyWith<$Res>(_self.typeDoctor!, (value) {
    return _then(_self.copyWith(typeDoctor: value));
  });
}
}


/// @nodoc
mixin _$TypeDoctorForNotificationModel {

 int? get id;@JsonKey(name: 'name') String? get firstName;@JsonKey(name: 'lname') String? get lastName; String? get workingplace; String? get image; String? get isSyndicateCardRequired;
/// Create a copy of TypeDoctorForNotificationModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TypeDoctorForNotificationModelCopyWith<TypeDoctorForNotificationModel> get copyWith => _$TypeDoctorForNotificationModelCopyWithImpl<TypeDoctorForNotificationModel>(this as TypeDoctorForNotificationModel, _$identity);

  /// Serializes this TypeDoctorForNotificationModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TypeDoctorForNotificationModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TypeDoctorForNotificationModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.workingplace, _this.workingplace) || other.workingplace == _this.workingplace)&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.isSyndicateCardRequired, _this.isSyndicateCardRequired) || other.isSyndicateCardRequired == _this.isSyndicateCardRequired));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TypeDoctorForNotificationModel;
  return Object.hash(runtimeType,_this.id,_this.firstName,_this.lastName,_this.workingplace,_this.image,_this.isSyndicateCardRequired);
}

@override
String toString() {
  final _this = this as TypeDoctorForNotificationModel;
  return 'TypeDoctorForNotificationModel(id: ${_this.id}, firstName: ${_this.firstName}, lastName: ${_this.lastName}, workingplace: ${_this.workingplace}, image: ${_this.image}, isSyndicateCardRequired: ${_this.isSyndicateCardRequired})';
}


}

/// @nodoc
abstract mixin class $TypeDoctorForNotificationModelCopyWith<$Res>  {
  factory $TypeDoctorForNotificationModelCopyWith(TypeDoctorForNotificationModel value, $Res Function(TypeDoctorForNotificationModel) _then) = _$TypeDoctorForNotificationModelCopyWithImpl;
@useResult
$Res call({
 int? id,@JsonKey(name: 'name') String? firstName,@JsonKey(name: 'lname') String? lastName, String? workingplace, String? image, String? isSyndicateCardRequired
});




}
/// @nodoc
class _$TypeDoctorForNotificationModelCopyWithImpl<$Res>
    implements $TypeDoctorForNotificationModelCopyWith<$Res> {
  _$TypeDoctorForNotificationModelCopyWithImpl(this._self, this._then);

  final TypeDoctorForNotificationModel _self;
  final $Res Function(TypeDoctorForNotificationModel) _then;

/// Create a copy of TypeDoctorForNotificationModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? firstName = freezed,Object? lastName = freezed,Object? workingplace = freezed,Object? image = freezed,Object? isSyndicateCardRequired = freezed,}) {
  return _then(TypeDoctorForNotificationModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,workingplace: freezed == workingplace ? _self.workingplace : workingplace // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,isSyndicateCardRequired: freezed == isSyndicateCardRequired ? _self.isSyndicateCardRequired : isSyndicateCardRequired // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TypeDoctorForNotificationModel].
extension TypeDoctorForNotificationModelPatterns on TypeDoctorForNotificationModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TypeDoctorForNotificationModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TypeDoctorForNotificationModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TypeDoctorForNotificationModel value)  $default,){
final _that = this;
switch (_that) {
case _TypeDoctorForNotificationModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TypeDoctorForNotificationModel value)?  $default,){
final _that = this;
switch (_that) {
case _TypeDoctorForNotificationModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'name')  String? firstName, @JsonKey(name: 'lname')  String? lastName,  String? workingplace,  String? image,  String? isSyndicateCardRequired)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TypeDoctorForNotificationModel() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.workingplace,_that.image,_that.isSyndicateCardRequired);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'name')  String? firstName, @JsonKey(name: 'lname')  String? lastName,  String? workingplace,  String? image,  String? isSyndicateCardRequired)  $default,) {final _that = this;
switch (_that) {
case _TypeDoctorForNotificationModel():
return $default(_that.id,_that.firstName,_that.lastName,_that.workingplace,_that.image,_that.isSyndicateCardRequired);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id, @JsonKey(name: 'name')  String? firstName, @JsonKey(name: 'lname')  String? lastName,  String? workingplace,  String? image,  String? isSyndicateCardRequired)?  $default,) {final _that = this;
switch (_that) {
case _TypeDoctorForNotificationModel() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.workingplace,_that.image,_that.isSyndicateCardRequired);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TypeDoctorForNotificationModel implements TypeDoctorForNotificationModel {
  const _TypeDoctorForNotificationModel({this.id, @JsonKey(name: 'name') this.firstName, @JsonKey(name: 'lname') this.lastName, this.workingplace, this.image, this.isSyndicateCardRequired});
  factory _TypeDoctorForNotificationModel.fromJson(Map<String, dynamic> json) => _$TypeDoctorForNotificationModelFromJson(json);

@override final  int? id;
@override@JsonKey(name: 'name') final  String? firstName;
@override@JsonKey(name: 'lname') final  String? lastName;
@override final  String? workingplace;
@override final  String? image;
@override final  String? isSyndicateCardRequired;

/// Create a copy of TypeDoctorForNotificationModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TypeDoctorForNotificationModelCopyWith<_TypeDoctorForNotificationModel> get copyWith => __$TypeDoctorForNotificationModelCopyWithImpl<_TypeDoctorForNotificationModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TypeDoctorForNotificationModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TypeDoctorForNotificationModel&&(identical(other.id, id) || other.id == id)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.workingplace, workingplace) || other.workingplace == workingplace)&&(identical(other.image, image) || other.image == image)&&(identical(other.isSyndicateCardRequired, isSyndicateCardRequired) || other.isSyndicateCardRequired == isSyndicateCardRequired));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,firstName,lastName,workingplace,image,isSyndicateCardRequired);
}

@override
String toString() {
    return 'TypeDoctorForNotificationModel(id: $id, firstName: $firstName, lastName: $lastName, workingplace: $workingplace, image: $image, isSyndicateCardRequired: $isSyndicateCardRequired)';
}


}

/// @nodoc
abstract mixin class _$TypeDoctorForNotificationModelCopyWith<$Res> implements $TypeDoctorForNotificationModelCopyWith<$Res> {
  factory _$TypeDoctorForNotificationModelCopyWith(_TypeDoctorForNotificationModel value, $Res Function(_TypeDoctorForNotificationModel) _then) = __$TypeDoctorForNotificationModelCopyWithImpl;
@override @useResult
$Res call({
 int? id,@JsonKey(name: 'name') String? firstName,@JsonKey(name: 'lname') String? lastName, String? workingplace, String? image, String? isSyndicateCardRequired
});




}
/// @nodoc
class __$TypeDoctorForNotificationModelCopyWithImpl<$Res>
    implements _$TypeDoctorForNotificationModelCopyWith<$Res> {
  __$TypeDoctorForNotificationModelCopyWithImpl(this._self, this._then);

  final _TypeDoctorForNotificationModel _self;
  final $Res Function(_TypeDoctorForNotificationModel) _then;

/// Create a copy of TypeDoctorForNotificationModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? firstName = freezed,Object? lastName = freezed,Object? workingplace = freezed,Object? image = freezed,Object? isSyndicateCardRequired = freezed,}) {
  return _then(_TypeDoctorForNotificationModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,workingplace: freezed == workingplace ? _self.workingplace : workingplace // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,isSyndicateCardRequired: freezed == isSyndicateCardRequired ? _self.isSyndicateCardRequired : isSyndicateCardRequired // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PatientNotificationModel {

 String? get id; String? get name; String? get hospital; String? get governorate; DoctorModel? get doctor; SectionsNotificationDataModel? get sections;
/// Create a copy of PatientNotificationModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PatientNotificationModelCopyWith<PatientNotificationModel> get copyWith => _$PatientNotificationModelCopyWithImpl<PatientNotificationModel>(this as PatientNotificationModel, _$identity);

  /// Serializes this PatientNotificationModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PatientNotificationModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PatientNotificationModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.hospital, _this.hospital) || other.hospital == _this.hospital)&&(identical(other.governorate, _this.governorate) || other.governorate == _this.governorate)&&(identical(other.doctor, _this.doctor) || other.doctor == _this.doctor)&&(identical(other.sections, _this.sections) || other.sections == _this.sections));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PatientNotificationModel;
  return Object.hash(runtimeType,_this.id,_this.name,_this.hospital,_this.governorate,_this.doctor,_this.sections);
}

@override
String toString() {
  final _this = this as PatientNotificationModel;
  return 'PatientNotificationModel(id: ${_this.id}, name: ${_this.name}, hospital: ${_this.hospital}, governorate: ${_this.governorate}, doctor: ${_this.doctor}, sections: ${_this.sections})';
}


}

/// @nodoc
abstract mixin class $PatientNotificationModelCopyWith<$Res>  {
  factory $PatientNotificationModelCopyWith(PatientNotificationModel value, $Res Function(PatientNotificationModel) _then) = _$PatientNotificationModelCopyWithImpl;
@useResult
$Res call({
 String? id, String? name, String? hospital, String? governorate, DoctorModel? doctor, SectionsNotificationDataModel? sections
});


$DoctorModelCopyWith<$Res>? get doctor;$SectionsNotificationDataModelCopyWith<$Res>? get sections;

}
/// @nodoc
class _$PatientNotificationModelCopyWithImpl<$Res>
    implements $PatientNotificationModelCopyWith<$Res> {
  _$PatientNotificationModelCopyWithImpl(this._self, this._then);

  final PatientNotificationModel _self;
  final $Res Function(PatientNotificationModel) _then;

/// Create a copy of PatientNotificationModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,Object? hospital = freezed,Object? governorate = freezed,Object? doctor = freezed,Object? sections = freezed,}) {
  return _then(PatientNotificationModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,hospital: freezed == hospital ? _self.hospital : hospital // ignore: cast_nullable_to_non_nullable
as String?,governorate: freezed == governorate ? _self.governorate : governorate // ignore: cast_nullable_to_non_nullable
as String?,doctor: freezed == doctor ? _self.doctor : doctor // ignore: cast_nullable_to_non_nullable
as DoctorModel?,sections: freezed == sections ? _self.sections : sections // ignore: cast_nullable_to_non_nullable
as SectionsNotificationDataModel?,
  ));
}
/// Create a copy of PatientNotificationModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DoctorModelCopyWith<$Res>? get doctor {
    if (_self.doctor == null) {
    return null;
  }

  return $DoctorModelCopyWith<$Res>(_self.doctor!, (value) {
    return _then(_self.copyWith(doctor: value));
  });
}/// Create a copy of PatientNotificationModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SectionsNotificationDataModelCopyWith<$Res>? get sections {
    if (_self.sections == null) {
    return null;
  }

  return $SectionsNotificationDataModelCopyWith<$Res>(_self.sections!, (value) {
    return _then(_self.copyWith(sections: value));
  });
}
}


/// Adds pattern-matching-related methods to [PatientNotificationModel].
extension PatientNotificationModelPatterns on PatientNotificationModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PatientNotificationModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PatientNotificationModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PatientNotificationModel value)  $default,){
final _that = this;
switch (_that) {
case _PatientNotificationModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PatientNotificationModel value)?  $default,){
final _that = this;
switch (_that) {
case _PatientNotificationModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? name,  String? hospital,  String? governorate,  DoctorModel? doctor,  SectionsNotificationDataModel? sections)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PatientNotificationModel() when $default != null:
return $default(_that.id,_that.name,_that.hospital,_that.governorate,_that.doctor,_that.sections);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? name,  String? hospital,  String? governorate,  DoctorModel? doctor,  SectionsNotificationDataModel? sections)  $default,) {final _that = this;
switch (_that) {
case _PatientNotificationModel():
return $default(_that.id,_that.name,_that.hospital,_that.governorate,_that.doctor,_that.sections);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? name,  String? hospital,  String? governorate,  DoctorModel? doctor,  SectionsNotificationDataModel? sections)?  $default,) {final _that = this;
switch (_that) {
case _PatientNotificationModel() when $default != null:
return $default(_that.id,_that.name,_that.hospital,_that.governorate,_that.doctor,_that.sections);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PatientNotificationModel implements PatientNotificationModel {
  const _PatientNotificationModel({this.id, this.name, this.hospital, this.governorate, this.doctor, this.sections});
  factory _PatientNotificationModel.fromJson(Map<String, dynamic> json) => _$PatientNotificationModelFromJson(json);

@override final  String? id;
@override final  String? name;
@override final  String? hospital;
@override final  String? governorate;
@override final  DoctorModel? doctor;
@override final  SectionsNotificationDataModel? sections;

/// Create a copy of PatientNotificationModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PatientNotificationModelCopyWith<_PatientNotificationModel> get copyWith => __$PatientNotificationModelCopyWithImpl<_PatientNotificationModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PatientNotificationModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PatientNotificationModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.hospital, hospital) || other.hospital == hospital)&&(identical(other.governorate, governorate) || other.governorate == governorate)&&(identical(other.doctor, doctor) || other.doctor == doctor)&&(identical(other.sections, sections) || other.sections == sections));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,hospital,governorate,doctor,sections);
}

@override
String toString() {
    return 'PatientNotificationModel(id: $id, name: $name, hospital: $hospital, governorate: $governorate, doctor: $doctor, sections: $sections)';
}


}

/// @nodoc
abstract mixin class _$PatientNotificationModelCopyWith<$Res> implements $PatientNotificationModelCopyWith<$Res> {
  factory _$PatientNotificationModelCopyWith(_PatientNotificationModel value, $Res Function(_PatientNotificationModel) _then) = __$PatientNotificationModelCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? name, String? hospital, String? governorate, DoctorModel? doctor, SectionsNotificationDataModel? sections
});


@override $DoctorModelCopyWith<$Res>? get doctor;@override $SectionsNotificationDataModelCopyWith<$Res>? get sections;

}
/// @nodoc
class __$PatientNotificationModelCopyWithImpl<$Res>
    implements _$PatientNotificationModelCopyWith<$Res> {
  __$PatientNotificationModelCopyWithImpl(this._self, this._then);

  final _PatientNotificationModel _self;
  final $Res Function(_PatientNotificationModel) _then;

/// Create a copy of PatientNotificationModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,Object? hospital = freezed,Object? governorate = freezed,Object? doctor = freezed,Object? sections = freezed,}) {
  return _then(_PatientNotificationModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,hospital: freezed == hospital ? _self.hospital : hospital // ignore: cast_nullable_to_non_nullable
as String?,governorate: freezed == governorate ? _self.governorate : governorate // ignore: cast_nullable_to_non_nullable
as String?,doctor: freezed == doctor ? _self.doctor : doctor // ignore: cast_nullable_to_non_nullable
as DoctorModel?,sections: freezed == sections ? _self.sections : sections // ignore: cast_nullable_to_non_nullable
as SectionsNotificationDataModel?,
  ));
}

/// Create a copy of PatientNotificationModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DoctorModelCopyWith<$Res>? get doctor {
    if (_self.doctor == null) {
    return null;
  }

  return $DoctorModelCopyWith<$Res>(_self.doctor!, (value) {
    return _then(_self.copyWith(doctor: value));
  });
}/// Create a copy of PatientNotificationModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SectionsNotificationDataModelCopyWith<$Res>? get sections {
    if (_self.sections == null) {
    return null;
  }

  return $SectionsNotificationDataModelCopyWith<$Res>(_self.sections!, (value) {
    return _then(_self.copyWith(sections: value));
  });
}
}


/// @nodoc
mixin _$SectionsNotificationDataModel {

 int? get id;@JsonKey(name: 'submit_status') bool? get submitStatus;@JsonKey(name: 'outcome_status') bool? get outcomeStatus; String? get workingplace;
/// Create a copy of SectionsNotificationDataModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SectionsNotificationDataModelCopyWith<SectionsNotificationDataModel> get copyWith => _$SectionsNotificationDataModelCopyWithImpl<SectionsNotificationDataModel>(this as SectionsNotificationDataModel, _$identity);

  /// Serializes this SectionsNotificationDataModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SectionsNotificationDataModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SectionsNotificationDataModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.submitStatus, _this.submitStatus) || other.submitStatus == _this.submitStatus)&&(identical(other.outcomeStatus, _this.outcomeStatus) || other.outcomeStatus == _this.outcomeStatus)&&(identical(other.workingplace, _this.workingplace) || other.workingplace == _this.workingplace));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SectionsNotificationDataModel;
  return Object.hash(runtimeType,_this.id,_this.submitStatus,_this.outcomeStatus,_this.workingplace);
}

@override
String toString() {
  final _this = this as SectionsNotificationDataModel;
  return 'SectionsNotificationDataModel(id: ${_this.id}, submitStatus: ${_this.submitStatus}, outcomeStatus: ${_this.outcomeStatus}, workingplace: ${_this.workingplace})';
}


}

/// @nodoc
abstract mixin class $SectionsNotificationDataModelCopyWith<$Res>  {
  factory $SectionsNotificationDataModelCopyWith(SectionsNotificationDataModel value, $Res Function(SectionsNotificationDataModel) _then) = _$SectionsNotificationDataModelCopyWithImpl;
@useResult
$Res call({
 int? id,@JsonKey(name: 'submit_status') bool? submitStatus,@JsonKey(name: 'outcome_status') bool? outcomeStatus, String? workingplace
});




}
/// @nodoc
class _$SectionsNotificationDataModelCopyWithImpl<$Res>
    implements $SectionsNotificationDataModelCopyWith<$Res> {
  _$SectionsNotificationDataModelCopyWithImpl(this._self, this._then);

  final SectionsNotificationDataModel _self;
  final $Res Function(SectionsNotificationDataModel) _then;

/// Create a copy of SectionsNotificationDataModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? submitStatus = freezed,Object? outcomeStatus = freezed,Object? workingplace = freezed,}) {
  return _then(SectionsNotificationDataModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,submitStatus: freezed == submitStatus ? _self.submitStatus : submitStatus // ignore: cast_nullable_to_non_nullable
as bool?,outcomeStatus: freezed == outcomeStatus ? _self.outcomeStatus : outcomeStatus // ignore: cast_nullable_to_non_nullable
as bool?,workingplace: freezed == workingplace ? _self.workingplace : workingplace // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SectionsNotificationDataModel].
extension SectionsNotificationDataModelPatterns on SectionsNotificationDataModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SectionsNotificationDataModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SectionsNotificationDataModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SectionsNotificationDataModel value)  $default,){
final _that = this;
switch (_that) {
case _SectionsNotificationDataModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SectionsNotificationDataModel value)?  $default,){
final _that = this;
switch (_that) {
case _SectionsNotificationDataModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'submit_status')  bool? submitStatus, @JsonKey(name: 'outcome_status')  bool? outcomeStatus,  String? workingplace)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SectionsNotificationDataModel() when $default != null:
return $default(_that.id,_that.submitStatus,_that.outcomeStatus,_that.workingplace);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'submit_status')  bool? submitStatus, @JsonKey(name: 'outcome_status')  bool? outcomeStatus,  String? workingplace)  $default,) {final _that = this;
switch (_that) {
case _SectionsNotificationDataModel():
return $default(_that.id,_that.submitStatus,_that.outcomeStatus,_that.workingplace);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id, @JsonKey(name: 'submit_status')  bool? submitStatus, @JsonKey(name: 'outcome_status')  bool? outcomeStatus,  String? workingplace)?  $default,) {final _that = this;
switch (_that) {
case _SectionsNotificationDataModel() when $default != null:
return $default(_that.id,_that.submitStatus,_that.outcomeStatus,_that.workingplace);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SectionsNotificationDataModel implements SectionsNotificationDataModel {
  const _SectionsNotificationDataModel({this.id, @JsonKey(name: 'submit_status') this.submitStatus, @JsonKey(name: 'outcome_status') this.outcomeStatus, this.workingplace});
  factory _SectionsNotificationDataModel.fromJson(Map<String, dynamic> json) => _$SectionsNotificationDataModelFromJson(json);

@override final  int? id;
@override@JsonKey(name: 'submit_status') final  bool? submitStatus;
@override@JsonKey(name: 'outcome_status') final  bool? outcomeStatus;
@override final  String? workingplace;

/// Create a copy of SectionsNotificationDataModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SectionsNotificationDataModelCopyWith<_SectionsNotificationDataModel> get copyWith => __$SectionsNotificationDataModelCopyWithImpl<_SectionsNotificationDataModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SectionsNotificationDataModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SectionsNotificationDataModel&&(identical(other.id, id) || other.id == id)&&(identical(other.submitStatus, submitStatus) || other.submitStatus == submitStatus)&&(identical(other.outcomeStatus, outcomeStatus) || other.outcomeStatus == outcomeStatus)&&(identical(other.workingplace, workingplace) || other.workingplace == workingplace));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,submitStatus,outcomeStatus,workingplace);
}

@override
String toString() {
    return 'SectionsNotificationDataModel(id: $id, submitStatus: $submitStatus, outcomeStatus: $outcomeStatus, workingplace: $workingplace)';
}


}

/// @nodoc
abstract mixin class _$SectionsNotificationDataModelCopyWith<$Res> implements $SectionsNotificationDataModelCopyWith<$Res> {
  factory _$SectionsNotificationDataModelCopyWith(_SectionsNotificationDataModel value, $Res Function(_SectionsNotificationDataModel) _then) = __$SectionsNotificationDataModelCopyWithImpl;
@override @useResult
$Res call({
 int? id,@JsonKey(name: 'submit_status') bool? submitStatus,@JsonKey(name: 'outcome_status') bool? outcomeStatus, String? workingplace
});




}
/// @nodoc
class __$SectionsNotificationDataModelCopyWithImpl<$Res>
    implements _$SectionsNotificationDataModelCopyWith<$Res> {
  __$SectionsNotificationDataModelCopyWithImpl(this._self, this._then);

  final _SectionsNotificationDataModel _self;
  final $Res Function(_SectionsNotificationDataModel) _then;

/// Create a copy of SectionsNotificationDataModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? submitStatus = freezed,Object? outcomeStatus = freezed,Object? workingplace = freezed,}) {
  return _then(_SectionsNotificationDataModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,submitStatus: freezed == submitStatus ? _self.submitStatus : submitStatus // ignore: cast_nullable_to_non_nullable
as bool?,outcomeStatus: freezed == outcomeStatus ? _self.outcomeStatus : outcomeStatus // ignore: cast_nullable_to_non_nullable
as bool?,workingplace: freezed == workingplace ? _self.workingplace : workingplace // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$Link {

 dynamic get url; String get label; bool get active;
/// Create a copy of Link
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinkCopyWith<Link> get copyWith => _$LinkCopyWithImpl<Link>(this as Link, _$identity);

  /// Serializes this Link to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Link;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Link&&const DeepCollectionEquality().equals(other.url, _this.url)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.active, _this.active) || other.active == _this.active));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Link;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.url),_this.label,_this.active);
}

@override
String toString() {
  final _this = this as Link;
  return 'Link(url: ${_this.url}, label: ${_this.label}, active: ${_this.active})';
}


}

/// @nodoc
abstract mixin class $LinkCopyWith<$Res>  {
  factory $LinkCopyWith(Link value, $Res Function(Link) _then) = _$LinkCopyWithImpl;
@useResult
$Res call({
 dynamic url, String label, bool active
});




}
/// @nodoc
class _$LinkCopyWithImpl<$Res>
    implements $LinkCopyWith<$Res> {
  _$LinkCopyWithImpl(this._self, this._then);

  final Link _self;
  final $Res Function(Link) _then;

/// Create a copy of Link
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = freezed,Object? label = null,Object? active = null,}) {
  return _then(Link(
url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as dynamic,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Link].
extension LinkPatterns on Link {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Link value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Link() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Link value)  $default,){
final _that = this;
switch (_that) {
case _Link():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Link value)?  $default,){
final _that = this;
switch (_that) {
case _Link() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( dynamic url,  String label,  bool active)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Link() when $default != null:
return $default(_that.url,_that.label,_that.active);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( dynamic url,  String label,  bool active)  $default,) {final _that = this;
switch (_that) {
case _Link():
return $default(_that.url,_that.label,_that.active);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( dynamic url,  String label,  bool active)?  $default,) {final _that = this;
switch (_that) {
case _Link() when $default != null:
return $default(_that.url,_that.label,_that.active);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Link implements Link {
  const _Link({required this.url, required this.label, required this.active});
  factory _Link.fromJson(Map<String, dynamic> json) => _$LinkFromJson(json);

@override final  dynamic url;
@override final  String label;
@override final  bool active;

/// Create a copy of Link
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LinkCopyWith<_Link> get copyWith => __$LinkCopyWithImpl<_Link>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Link&&const DeepCollectionEquality().equals(other.url, url)&&(identical(other.label, label) || other.label == label)&&(identical(other.active, active) || other.active == active));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(url),label,active);
}

@override
String toString() {
    return 'Link(url: $url, label: $label, active: $active)';
}


}

/// @nodoc
abstract mixin class _$LinkCopyWith<$Res> implements $LinkCopyWith<$Res> {
  factory _$LinkCopyWith(_Link value, $Res Function(_Link) _then) = __$LinkCopyWithImpl;
@override @useResult
$Res call({
 dynamic url, String label, bool active
});




}
/// @nodoc
class __$LinkCopyWithImpl<$Res>
    implements _$LinkCopyWith<$Res> {
  __$LinkCopyWithImpl(this._self, this._then);

  final _Link _self;
  final $Res Function(_Link) _then;

/// Create a copy of Link
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = freezed,Object? label = null,Object? active = null,}) {
  return _then(_Link(
url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as dynamic,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
