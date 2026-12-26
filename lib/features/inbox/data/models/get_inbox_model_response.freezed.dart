// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_inbox_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetInboxModelResponse {

 bool? get value; String? get message; InboxDataModel? get data;
/// Create a copy of GetInboxModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetInboxModelResponseCopyWith<GetInboxModelResponse> get copyWith => _$GetInboxModelResponseCopyWithImpl<GetInboxModelResponse>(this as GetInboxModelResponse, _$identity);

  /// Serializes this GetInboxModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetInboxModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetInboxModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetInboxModelResponse;
  return Object.hash(runtimeType,_this.value,_this.message,_this.data);
}

@override
String toString() {
  final _this = this as GetInboxModelResponse;
  return 'GetInboxModelResponse(value: ${_this.value}, message: ${_this.message}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $GetInboxModelResponseCopyWith<$Res>  {
  factory $GetInboxModelResponseCopyWith(GetInboxModelResponse value, $Res Function(GetInboxModelResponse) _then) = _$GetInboxModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, String? message, InboxDataModel? data
});


$InboxDataModelCopyWith<$Res>? get data;

}
/// @nodoc
class _$GetInboxModelResponseCopyWithImpl<$Res>
    implements $GetInboxModelResponseCopyWith<$Res> {
  _$GetInboxModelResponseCopyWithImpl(this._self, this._then);

  final GetInboxModelResponse _self;
  final $Res Function(GetInboxModelResponse) _then;

/// Create a copy of GetInboxModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? message = freezed,Object? data = freezed,}) {
  return _then(GetInboxModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as InboxDataModel?,
  ));
}
/// Create a copy of GetInboxModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InboxDataModelCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $InboxDataModelCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [GetInboxModelResponse].
extension GetInboxModelResponsePatterns on GetInboxModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetInboxModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetInboxModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetInboxModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetInboxModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetInboxModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetInboxModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  String? message,  InboxDataModel? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetInboxModelResponse() when $default != null:
return $default(_that.value,_that.message,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  String? message,  InboxDataModel? data)  $default,) {final _that = this;
switch (_that) {
case _GetInboxModelResponse():
return $default(_that.value,_that.message,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  String? message,  InboxDataModel? data)?  $default,) {final _that = this;
switch (_that) {
case _GetInboxModelResponse() when $default != null:
return $default(_that.value,_that.message,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetInboxModelResponse implements GetInboxModelResponse {
  const _GetInboxModelResponse({this.value, this.message, this.data});
  factory _GetInboxModelResponse.fromJson(Map<String, dynamic> json) => _$GetInboxModelResponseFromJson(json);

@override final  bool? value;
@override final  String? message;
@override final  InboxDataModel? data;

/// Create a copy of GetInboxModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetInboxModelResponseCopyWith<_GetInboxModelResponse> get copyWith => __$GetInboxModelResponseCopyWithImpl<_GetInboxModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetInboxModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetInboxModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.message, message) || other.message == message)&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,message,data);
}

@override
String toString() {
    return 'GetInboxModelResponse(value: $value, message: $message, data: $data)';
}


}

/// @nodoc
abstract mixin class _$GetInboxModelResponseCopyWith<$Res> implements $GetInboxModelResponseCopyWith<$Res> {
  factory _$GetInboxModelResponseCopyWith(_GetInboxModelResponse value, $Res Function(_GetInboxModelResponse) _then) = __$GetInboxModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, String? message, InboxDataModel? data
});


@override $InboxDataModelCopyWith<$Res>? get data;

}
/// @nodoc
class __$GetInboxModelResponseCopyWithImpl<$Res>
    implements _$GetInboxModelResponseCopyWith<$Res> {
  __$GetInboxModelResponseCopyWithImpl(this._self, this._then);

  final _GetInboxModelResponse _self;
  final $Res Function(_GetInboxModelResponse) _then;

/// Create a copy of GetInboxModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? message = freezed,Object? data = freezed,}) {
  return _then(_GetInboxModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as InboxDataModel?,
  ));
}

/// Create a copy of GetInboxModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InboxDataModelCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $InboxDataModelCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// @nodoc
mixin _$InboxDataModel {

 String? get filter;@JsonKey(fromJson: _inboxCountsFromJson, toJson: _inboxCountsToJson) InboxCountsModel? get counts;@JsonKey(name: 'section_counts') InboxSectionCountsModel? get sectionCounts;@JsonKey(name: 'total_unread', fromJson: _flexibleIntFromJson) int? get totalUnread;/// Optional localized chip titles from API, e.g. `{"all":"All","doctors":"Doctors"}`.
@JsonKey(name: 'filter_titles') Map<String, String>? get filterTitles;/// Optional section headers, e.g. `{"priority":"PRIORITY","earlier":"EARLIER"}`.
@JsonKey(name: 'section_titles') Map<String, String>? get sectionTitles; List<InboxItemModel>? get items; InboxPaginatorMetaModel? get meta;
/// Create a copy of InboxDataModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InboxDataModelCopyWith<InboxDataModel> get copyWith => _$InboxDataModelCopyWithImpl<InboxDataModel>(this as InboxDataModel, _$identity);

  /// Serializes this InboxDataModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InboxDataModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InboxDataModel&&(identical(other.filter, _this.filter) || other.filter == _this.filter)&&(identical(other.counts, _this.counts) || other.counts == _this.counts)&&(identical(other.sectionCounts, _this.sectionCounts) || other.sectionCounts == _this.sectionCounts)&&(identical(other.totalUnread, _this.totalUnread) || other.totalUnread == _this.totalUnread)&&const DeepCollectionEquality().equals(other.filterTitles, _this.filterTitles)&&const DeepCollectionEquality().equals(other.sectionTitles, _this.sectionTitles)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.meta, _this.meta) || other.meta == _this.meta));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InboxDataModel;
  return Object.hash(runtimeType,_this.filter,_this.counts,_this.sectionCounts,_this.totalUnread,const DeepCollectionEquality().hash(_this.filterTitles),const DeepCollectionEquality().hash(_this.sectionTitles),const DeepCollectionEquality().hash(_this.items),_this.meta);
}

@override
String toString() {
  final _this = this as InboxDataModel;
  return 'InboxDataModel(filter: ${_this.filter}, counts: ${_this.counts}, sectionCounts: ${_this.sectionCounts}, totalUnread: ${_this.totalUnread}, filterTitles: ${_this.filterTitles}, sectionTitles: ${_this.sectionTitles}, items: ${_this.items}, meta: ${_this.meta})';
}


}

/// @nodoc
abstract mixin class $InboxDataModelCopyWith<$Res>  {
  factory $InboxDataModelCopyWith(InboxDataModel value, $Res Function(InboxDataModel) _then) = _$InboxDataModelCopyWithImpl;
@useResult
$Res call({
 String? filter,@JsonKey(fromJson: _inboxCountsFromJson, toJson: _inboxCountsToJson) InboxCountsModel? counts,@JsonKey(name: 'section_counts') InboxSectionCountsModel? sectionCounts,@JsonKey(name: 'total_unread', fromJson: _flexibleIntFromJson) int? totalUnread,@JsonKey(name: 'filter_titles') Map<String, String>? filterTitles,@JsonKey(name: 'section_titles') Map<String, String>? sectionTitles, List<InboxItemModel>? items, InboxPaginatorMetaModel? meta
});


$InboxCountsModelCopyWith<$Res>? get counts;$InboxSectionCountsModelCopyWith<$Res>? get sectionCounts;$InboxPaginatorMetaModelCopyWith<$Res>? get meta;

}
/// @nodoc
class _$InboxDataModelCopyWithImpl<$Res>
    implements $InboxDataModelCopyWith<$Res> {
  _$InboxDataModelCopyWithImpl(this._self, this._then);

  final InboxDataModel _self;
  final $Res Function(InboxDataModel) _then;

/// Create a copy of InboxDataModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? filter = freezed,Object? counts = freezed,Object? sectionCounts = freezed,Object? totalUnread = freezed,Object? filterTitles = freezed,Object? sectionTitles = freezed,Object? items = freezed,Object? meta = freezed,}) {
  return _then(InboxDataModel(
filter: freezed == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as String?,counts: freezed == counts ? _self.counts : counts // ignore: cast_nullable_to_non_nullable
as InboxCountsModel?,sectionCounts: freezed == sectionCounts ? _self.sectionCounts : sectionCounts // ignore: cast_nullable_to_non_nullable
as InboxSectionCountsModel?,totalUnread: freezed == totalUnread ? _self.totalUnread : totalUnread // ignore: cast_nullable_to_non_nullable
as int?,filterTitles: freezed == filterTitles ? _self.filterTitles : filterTitles // ignore: cast_nullable_to_non_nullable
as Map<String, String>?,sectionTitles: freezed == sectionTitles ? _self.sectionTitles : sectionTitles // ignore: cast_nullable_to_non_nullable
as Map<String, String>?,items: freezed == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<InboxItemModel>?,meta: freezed == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as InboxPaginatorMetaModel?,
  ));
}
/// Create a copy of InboxDataModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InboxCountsModelCopyWith<$Res>? get counts {
    if (_self.counts == null) {
    return null;
  }

  return $InboxCountsModelCopyWith<$Res>(_self.counts!, (value) {
    return _then(_self.copyWith(counts: value));
  });
}/// Create a copy of InboxDataModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InboxSectionCountsModelCopyWith<$Res>? get sectionCounts {
    if (_self.sectionCounts == null) {
    return null;
  }

  return $InboxSectionCountsModelCopyWith<$Res>(_self.sectionCounts!, (value) {
    return _then(_self.copyWith(sectionCounts: value));
  });
}/// Create a copy of InboxDataModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InboxPaginatorMetaModelCopyWith<$Res>? get meta {
    if (_self.meta == null) {
    return null;
  }

  return $InboxPaginatorMetaModelCopyWith<$Res>(_self.meta!, (value) {
    return _then(_self.copyWith(meta: value));
  });
}
}


/// Adds pattern-matching-related methods to [InboxDataModel].
extension InboxDataModelPatterns on InboxDataModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InboxDataModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InboxDataModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InboxDataModel value)  $default,){
final _that = this;
switch (_that) {
case _InboxDataModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InboxDataModel value)?  $default,){
final _that = this;
switch (_that) {
case _InboxDataModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? filter, @JsonKey(fromJson: _inboxCountsFromJson, toJson: _inboxCountsToJson)  InboxCountsModel? counts, @JsonKey(name: 'section_counts')  InboxSectionCountsModel? sectionCounts, @JsonKey(name: 'total_unread', fromJson: _flexibleIntFromJson)  int? totalUnread, @JsonKey(name: 'filter_titles')  Map<String, String>? filterTitles, @JsonKey(name: 'section_titles')  Map<String, String>? sectionTitles,  List<InboxItemModel>? items,  InboxPaginatorMetaModel? meta)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InboxDataModel() when $default != null:
return $default(_that.filter,_that.counts,_that.sectionCounts,_that.totalUnread,_that.filterTitles,_that.sectionTitles,_that.items,_that.meta);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? filter, @JsonKey(fromJson: _inboxCountsFromJson, toJson: _inboxCountsToJson)  InboxCountsModel? counts, @JsonKey(name: 'section_counts')  InboxSectionCountsModel? sectionCounts, @JsonKey(name: 'total_unread', fromJson: _flexibleIntFromJson)  int? totalUnread, @JsonKey(name: 'filter_titles')  Map<String, String>? filterTitles, @JsonKey(name: 'section_titles')  Map<String, String>? sectionTitles,  List<InboxItemModel>? items,  InboxPaginatorMetaModel? meta)  $default,) {final _that = this;
switch (_that) {
case _InboxDataModel():
return $default(_that.filter,_that.counts,_that.sectionCounts,_that.totalUnread,_that.filterTitles,_that.sectionTitles,_that.items,_that.meta);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? filter, @JsonKey(fromJson: _inboxCountsFromJson, toJson: _inboxCountsToJson)  InboxCountsModel? counts, @JsonKey(name: 'section_counts')  InboxSectionCountsModel? sectionCounts, @JsonKey(name: 'total_unread', fromJson: _flexibleIntFromJson)  int? totalUnread, @JsonKey(name: 'filter_titles')  Map<String, String>? filterTitles, @JsonKey(name: 'section_titles')  Map<String, String>? sectionTitles,  List<InboxItemModel>? items,  InboxPaginatorMetaModel? meta)?  $default,) {final _that = this;
switch (_that) {
case _InboxDataModel() when $default != null:
return $default(_that.filter,_that.counts,_that.sectionCounts,_that.totalUnread,_that.filterTitles,_that.sectionTitles,_that.items,_that.meta);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InboxDataModel implements InboxDataModel {
  const _InboxDataModel({this.filter, @JsonKey(fromJson: _inboxCountsFromJson, toJson: _inboxCountsToJson) this.counts, @JsonKey(name: 'section_counts') this.sectionCounts, @JsonKey(name: 'total_unread', fromJson: _flexibleIntFromJson) this.totalUnread, @JsonKey(name: 'filter_titles')  Map<String, String>? filterTitles, @JsonKey(name: 'section_titles')  Map<String, String>? sectionTitles,  List<InboxItemModel>? items, this.meta}): _filterTitles = filterTitles,_sectionTitles = sectionTitles,_items = items;
  factory _InboxDataModel.fromJson(Map<String, dynamic> json) => _$InboxDataModelFromJson(json);

@override final  String? filter;
@override@JsonKey(fromJson: _inboxCountsFromJson, toJson: _inboxCountsToJson) final  InboxCountsModel? counts;
@override@JsonKey(name: 'section_counts') final  InboxSectionCountsModel? sectionCounts;
@override@JsonKey(name: 'total_unread', fromJson: _flexibleIntFromJson) final  int? totalUnread;
/// Optional localized chip titles from API, e.g. `{"all":"All","doctors":"Doctors"}`.
 final  Map<String, String>? _filterTitles;
/// Optional localized chip titles from API, e.g. `{"all":"All","doctors":"Doctors"}`.
@override@JsonKey(name: 'filter_titles') Map<String, String>? get filterTitles {
  final value = _filterTitles;
  if (value == null) return null;
  if (_filterTitles is EqualUnmodifiableMapView) return _filterTitles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

/// Optional section headers, e.g. `{"priority":"PRIORITY","earlier":"EARLIER"}`.
 final  Map<String, String>? _sectionTitles;
/// Optional section headers, e.g. `{"priority":"PRIORITY","earlier":"EARLIER"}`.
@override@JsonKey(name: 'section_titles') Map<String, String>? get sectionTitles {
  final value = _sectionTitles;
  if (value == null) return null;
  if (_sectionTitles is EqualUnmodifiableMapView) return _sectionTitles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

 final  List<InboxItemModel>? _items;
@override List<InboxItemModel>? get items {
  final value = _items;
  if (value == null) return null;
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  InboxPaginatorMetaModel? meta;

/// Create a copy of InboxDataModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InboxDataModelCopyWith<_InboxDataModel> get copyWith => __$InboxDataModelCopyWithImpl<_InboxDataModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InboxDataModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InboxDataModel&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.counts, counts) || other.counts == counts)&&(identical(other.sectionCounts, sectionCounts) || other.sectionCounts == sectionCounts)&&(identical(other.totalUnread, totalUnread) || other.totalUnread == totalUnread)&&const DeepCollectionEquality().equals(other.filterTitles, _filterTitles)&&const DeepCollectionEquality().equals(other.sectionTitles, _sectionTitles)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.meta, meta) || other.meta == meta));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,filter,counts,sectionCounts,totalUnread,const DeepCollectionEquality().hash(_filterTitles),const DeepCollectionEquality().hash(_sectionTitles),const DeepCollectionEquality().hash(_items),meta);
}

@override
String toString() {
    return 'InboxDataModel(filter: $filter, counts: $counts, sectionCounts: $sectionCounts, totalUnread: $totalUnread, filterTitles: $filterTitles, sectionTitles: $sectionTitles, items: $items, meta: $meta)';
}


}

/// @nodoc
abstract mixin class _$InboxDataModelCopyWith<$Res> implements $InboxDataModelCopyWith<$Res> {
  factory _$InboxDataModelCopyWith(_InboxDataModel value, $Res Function(_InboxDataModel) _then) = __$InboxDataModelCopyWithImpl;
@override @useResult
$Res call({
 String? filter,@JsonKey(fromJson: _inboxCountsFromJson, toJson: _inboxCountsToJson) InboxCountsModel? counts,@JsonKey(name: 'section_counts') InboxSectionCountsModel? sectionCounts,@JsonKey(name: 'total_unread', fromJson: _flexibleIntFromJson) int? totalUnread,@JsonKey(name: 'filter_titles') Map<String, String>? filterTitles,@JsonKey(name: 'section_titles') Map<String, String>? sectionTitles, List<InboxItemModel>? items, InboxPaginatorMetaModel? meta
});


@override $InboxCountsModelCopyWith<$Res>? get counts;@override $InboxSectionCountsModelCopyWith<$Res>? get sectionCounts;@override $InboxPaginatorMetaModelCopyWith<$Res>? get meta;

}
/// @nodoc
class __$InboxDataModelCopyWithImpl<$Res>
    implements _$InboxDataModelCopyWith<$Res> {
  __$InboxDataModelCopyWithImpl(this._self, this._then);

  final _InboxDataModel _self;
  final $Res Function(_InboxDataModel) _then;

/// Create a copy of InboxDataModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filter = freezed,Object? counts = freezed,Object? sectionCounts = freezed,Object? totalUnread = freezed,Object? filterTitles = freezed,Object? sectionTitles = freezed,Object? items = freezed,Object? meta = freezed,}) {
  return _then(_InboxDataModel(
filter: freezed == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as String?,counts: freezed == counts ? _self.counts : counts // ignore: cast_nullable_to_non_nullable
as InboxCountsModel?,sectionCounts: freezed == sectionCounts ? _self.sectionCounts : sectionCounts // ignore: cast_nullable_to_non_nullable
as InboxSectionCountsModel?,totalUnread: freezed == totalUnread ? _self.totalUnread : totalUnread // ignore: cast_nullable_to_non_nullable
as int?,filterTitles: freezed == filterTitles ? _self._filterTitles : filterTitles // ignore: cast_nullable_to_non_nullable
as Map<String, String>?,sectionTitles: freezed == sectionTitles ? _self._sectionTitles : sectionTitles // ignore: cast_nullable_to_non_nullable
as Map<String, String>?,items: freezed == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<InboxItemModel>?,meta: freezed == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as InboxPaginatorMetaModel?,
  ));
}

/// Create a copy of InboxDataModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InboxCountsModelCopyWith<$Res>? get counts {
    if (_self.counts == null) {
    return null;
  }

  return $InboxCountsModelCopyWith<$Res>(_self.counts!, (value) {
    return _then(_self.copyWith(counts: value));
  });
}/// Create a copy of InboxDataModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InboxSectionCountsModelCopyWith<$Res>? get sectionCounts {
    if (_self.sectionCounts == null) {
    return null;
  }

  return $InboxSectionCountsModelCopyWith<$Res>(_self.sectionCounts!, (value) {
    return _then(_self.copyWith(sectionCounts: value));
  });
}/// Create a copy of InboxDataModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InboxPaginatorMetaModelCopyWith<$Res>? get meta {
    if (_self.meta == null) {
    return null;
  }

  return $InboxPaginatorMetaModelCopyWith<$Res>(_self.meta!, (value) {
    return _then(_self.copyWith(meta: value));
  });
}
}

/// @nodoc
mixin _$InboxCountsModel {

@JsonKey(fromJson: _flexibleIntFromJson) int? get all;@JsonKey(fromJson: _flexibleIntFromJson) int? get doctors;@JsonKey(fromJson: _flexibleIntFromJson) int? get people;@JsonKey(fromJson: _flexibleIntFromJson) int? get patients;@JsonKey(fromJson: _flexibleIntFromJson) int? get groups;@JsonKey(name: 'social_groups', fromJson: _flexibleIntFromJson) int? get socialGroups;@JsonKey(fromJson: _flexibleIntFromJson) int? get consults;
/// Create a copy of InboxCountsModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InboxCountsModelCopyWith<InboxCountsModel> get copyWith => _$InboxCountsModelCopyWithImpl<InboxCountsModel>(this as InboxCountsModel, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as InboxCountsModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InboxCountsModel&&(identical(other.all, _this.all) || other.all == _this.all)&&(identical(other.doctors, _this.doctors) || other.doctors == _this.doctors)&&(identical(other.people, _this.people) || other.people == _this.people)&&(identical(other.patients, _this.patients) || other.patients == _this.patients)&&(identical(other.groups, _this.groups) || other.groups == _this.groups)&&(identical(other.socialGroups, _this.socialGroups) || other.socialGroups == _this.socialGroups)&&(identical(other.consults, _this.consults) || other.consults == _this.consults));
}


@override
int get hashCode {
  final _this = this as InboxCountsModel;
  return Object.hash(runtimeType,_this.all,_this.doctors,_this.people,_this.patients,_this.groups,_this.socialGroups,_this.consults);
}

@override
String toString() {
  final _this = this as InboxCountsModel;
  return 'InboxCountsModel(all: ${_this.all}, doctors: ${_this.doctors}, people: ${_this.people}, patients: ${_this.patients}, groups: ${_this.groups}, socialGroups: ${_this.socialGroups}, consults: ${_this.consults})';
}


}

/// @nodoc
abstract mixin class $InboxCountsModelCopyWith<$Res>  {
  factory $InboxCountsModelCopyWith(InboxCountsModel value, $Res Function(InboxCountsModel) _then) = _$InboxCountsModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _flexibleIntFromJson) int? all,@JsonKey(fromJson: _flexibleIntFromJson) int? doctors,@JsonKey(fromJson: _flexibleIntFromJson) int? people,@JsonKey(fromJson: _flexibleIntFromJson) int? patients,@JsonKey(fromJson: _flexibleIntFromJson) int? groups,@JsonKey(name: 'social_groups', fromJson: _flexibleIntFromJson) int? socialGroups,@JsonKey(fromJson: _flexibleIntFromJson) int? consults
});




}
/// @nodoc
class _$InboxCountsModelCopyWithImpl<$Res>
    implements $InboxCountsModelCopyWith<$Res> {
  _$InboxCountsModelCopyWithImpl(this._self, this._then);

  final InboxCountsModel _self;
  final $Res Function(InboxCountsModel) _then;

/// Create a copy of InboxCountsModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? all = freezed,Object? doctors = freezed,Object? people = freezed,Object? patients = freezed,Object? groups = freezed,Object? socialGroups = freezed,Object? consults = freezed,}) {
  return _then(InboxCountsModel(
all: freezed == all ? _self.all : all // ignore: cast_nullable_to_non_nullable
as int?,doctors: freezed == doctors ? _self.doctors : doctors // ignore: cast_nullable_to_non_nullable
as int?,people: freezed == people ? _self.people : people // ignore: cast_nullable_to_non_nullable
as int?,patients: freezed == patients ? _self.patients : patients // ignore: cast_nullable_to_non_nullable
as int?,groups: freezed == groups ? _self.groups : groups // ignore: cast_nullable_to_non_nullable
as int?,socialGroups: freezed == socialGroups ? _self.socialGroups : socialGroups // ignore: cast_nullable_to_non_nullable
as int?,consults: freezed == consults ? _self.consults : consults // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [InboxCountsModel].
extension InboxCountsModelPatterns on InboxCountsModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InboxCountsModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InboxCountsModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InboxCountsModel value)  $default,){
final _that = this;
switch (_that) {
case _InboxCountsModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InboxCountsModel value)?  $default,){
final _that = this;
switch (_that) {
case _InboxCountsModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _flexibleIntFromJson)  int? all, @JsonKey(fromJson: _flexibleIntFromJson)  int? doctors, @JsonKey(fromJson: _flexibleIntFromJson)  int? people, @JsonKey(fromJson: _flexibleIntFromJson)  int? patients, @JsonKey(fromJson: _flexibleIntFromJson)  int? groups, @JsonKey(name: 'social_groups', fromJson: _flexibleIntFromJson)  int? socialGroups, @JsonKey(fromJson: _flexibleIntFromJson)  int? consults)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InboxCountsModel() when $default != null:
return $default(_that.all,_that.doctors,_that.people,_that.patients,_that.groups,_that.socialGroups,_that.consults);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _flexibleIntFromJson)  int? all, @JsonKey(fromJson: _flexibleIntFromJson)  int? doctors, @JsonKey(fromJson: _flexibleIntFromJson)  int? people, @JsonKey(fromJson: _flexibleIntFromJson)  int? patients, @JsonKey(fromJson: _flexibleIntFromJson)  int? groups, @JsonKey(name: 'social_groups', fromJson: _flexibleIntFromJson)  int? socialGroups, @JsonKey(fromJson: _flexibleIntFromJson)  int? consults)  $default,) {final _that = this;
switch (_that) {
case _InboxCountsModel():
return $default(_that.all,_that.doctors,_that.people,_that.patients,_that.groups,_that.socialGroups,_that.consults);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _flexibleIntFromJson)  int? all, @JsonKey(fromJson: _flexibleIntFromJson)  int? doctors, @JsonKey(fromJson: _flexibleIntFromJson)  int? people, @JsonKey(fromJson: _flexibleIntFromJson)  int? patients, @JsonKey(fromJson: _flexibleIntFromJson)  int? groups, @JsonKey(name: 'social_groups', fromJson: _flexibleIntFromJson)  int? socialGroups, @JsonKey(fromJson: _flexibleIntFromJson)  int? consults)?  $default,) {final _that = this;
switch (_that) {
case _InboxCountsModel() when $default != null:
return $default(_that.all,_that.doctors,_that.people,_that.patients,_that.groups,_that.socialGroups,_that.consults);case _:
  return null;

}
}

}

/// @nodoc


class _InboxCountsModel extends InboxCountsModel {
  const _InboxCountsModel({@JsonKey(fromJson: _flexibleIntFromJson) this.all, @JsonKey(fromJson: _flexibleIntFromJson) this.doctors, @JsonKey(fromJson: _flexibleIntFromJson) this.people, @JsonKey(fromJson: _flexibleIntFromJson) this.patients, @JsonKey(fromJson: _flexibleIntFromJson) this.groups, @JsonKey(name: 'social_groups', fromJson: _flexibleIntFromJson) this.socialGroups, @JsonKey(fromJson: _flexibleIntFromJson) this.consults}): super._();
  

@override@JsonKey(fromJson: _flexibleIntFromJson) final  int? all;
@override@JsonKey(fromJson: _flexibleIntFromJson) final  int? doctors;
@override@JsonKey(fromJson: _flexibleIntFromJson) final  int? people;
@override@JsonKey(fromJson: _flexibleIntFromJson) final  int? patients;
@override@JsonKey(fromJson: _flexibleIntFromJson) final  int? groups;
@override@JsonKey(name: 'social_groups', fromJson: _flexibleIntFromJson) final  int? socialGroups;
@override@JsonKey(fromJson: _flexibleIntFromJson) final  int? consults;

/// Create a copy of InboxCountsModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InboxCountsModelCopyWith<_InboxCountsModel> get copyWith => __$InboxCountsModelCopyWithImpl<_InboxCountsModel>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InboxCountsModel&&(identical(other.all, all) || other.all == all)&&(identical(other.doctors, doctors) || other.doctors == doctors)&&(identical(other.people, people) || other.people == people)&&(identical(other.patients, patients) || other.patients == patients)&&(identical(other.groups, groups) || other.groups == groups)&&(identical(other.socialGroups, socialGroups) || other.socialGroups == socialGroups)&&(identical(other.consults, consults) || other.consults == consults));
}


@override
int get hashCode {
    return Object.hash(runtimeType,all,doctors,people,patients,groups,socialGroups,consults);
}

@override
String toString() {
    return 'InboxCountsModel(all: $all, doctors: $doctors, people: $people, patients: $patients, groups: $groups, socialGroups: $socialGroups, consults: $consults)';
}


}

/// @nodoc
abstract mixin class _$InboxCountsModelCopyWith<$Res> implements $InboxCountsModelCopyWith<$Res> {
  factory _$InboxCountsModelCopyWith(_InboxCountsModel value, $Res Function(_InboxCountsModel) _then) = __$InboxCountsModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _flexibleIntFromJson) int? all,@JsonKey(fromJson: _flexibleIntFromJson) int? doctors,@JsonKey(fromJson: _flexibleIntFromJson) int? people,@JsonKey(fromJson: _flexibleIntFromJson) int? patients,@JsonKey(fromJson: _flexibleIntFromJson) int? groups,@JsonKey(name: 'social_groups', fromJson: _flexibleIntFromJson) int? socialGroups,@JsonKey(fromJson: _flexibleIntFromJson) int? consults
});




}
/// @nodoc
class __$InboxCountsModelCopyWithImpl<$Res>
    implements _$InboxCountsModelCopyWith<$Res> {
  __$InboxCountsModelCopyWithImpl(this._self, this._then);

  final _InboxCountsModel _self;
  final $Res Function(_InboxCountsModel) _then;

/// Create a copy of InboxCountsModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? all = freezed,Object? doctors = freezed,Object? people = freezed,Object? patients = freezed,Object? groups = freezed,Object? socialGroups = freezed,Object? consults = freezed,}) {
  return _then(_InboxCountsModel(
all: freezed == all ? _self.all : all // ignore: cast_nullable_to_non_nullable
as int?,doctors: freezed == doctors ? _self.doctors : doctors // ignore: cast_nullable_to_non_nullable
as int?,people: freezed == people ? _self.people : people // ignore: cast_nullable_to_non_nullable
as int?,patients: freezed == patients ? _self.patients : patients // ignore: cast_nullable_to_non_nullable
as int?,groups: freezed == groups ? _self.groups : groups // ignore: cast_nullable_to_non_nullable
as int?,socialGroups: freezed == socialGroups ? _self.socialGroups : socialGroups // ignore: cast_nullable_to_non_nullable
as int?,consults: freezed == consults ? _self.consults : consults // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$InboxSectionCountsModel {

@JsonKey(fromJson: _flexibleIntFromJson) int? get priority;@JsonKey(fromJson: _flexibleIntFromJson) int? get earlier;
/// Create a copy of InboxSectionCountsModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InboxSectionCountsModelCopyWith<InboxSectionCountsModel> get copyWith => _$InboxSectionCountsModelCopyWithImpl<InboxSectionCountsModel>(this as InboxSectionCountsModel, _$identity);

  /// Serializes this InboxSectionCountsModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InboxSectionCountsModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InboxSectionCountsModel&&(identical(other.priority, _this.priority) || other.priority == _this.priority)&&(identical(other.earlier, _this.earlier) || other.earlier == _this.earlier));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InboxSectionCountsModel;
  return Object.hash(runtimeType,_this.priority,_this.earlier);
}

@override
String toString() {
  final _this = this as InboxSectionCountsModel;
  return 'InboxSectionCountsModel(priority: ${_this.priority}, earlier: ${_this.earlier})';
}


}

/// @nodoc
abstract mixin class $InboxSectionCountsModelCopyWith<$Res>  {
  factory $InboxSectionCountsModelCopyWith(InboxSectionCountsModel value, $Res Function(InboxSectionCountsModel) _then) = _$InboxSectionCountsModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _flexibleIntFromJson) int? priority,@JsonKey(fromJson: _flexibleIntFromJson) int? earlier
});




}
/// @nodoc
class _$InboxSectionCountsModelCopyWithImpl<$Res>
    implements $InboxSectionCountsModelCopyWith<$Res> {
  _$InboxSectionCountsModelCopyWithImpl(this._self, this._then);

  final InboxSectionCountsModel _self;
  final $Res Function(InboxSectionCountsModel) _then;

/// Create a copy of InboxSectionCountsModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? priority = freezed,Object? earlier = freezed,}) {
  return _then(InboxSectionCountsModel(
priority: freezed == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as int?,earlier: freezed == earlier ? _self.earlier : earlier // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [InboxSectionCountsModel].
extension InboxSectionCountsModelPatterns on InboxSectionCountsModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InboxSectionCountsModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InboxSectionCountsModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InboxSectionCountsModel value)  $default,){
final _that = this;
switch (_that) {
case _InboxSectionCountsModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InboxSectionCountsModel value)?  $default,){
final _that = this;
switch (_that) {
case _InboxSectionCountsModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _flexibleIntFromJson)  int? priority, @JsonKey(fromJson: _flexibleIntFromJson)  int? earlier)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InboxSectionCountsModel() when $default != null:
return $default(_that.priority,_that.earlier);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _flexibleIntFromJson)  int? priority, @JsonKey(fromJson: _flexibleIntFromJson)  int? earlier)  $default,) {final _that = this;
switch (_that) {
case _InboxSectionCountsModel():
return $default(_that.priority,_that.earlier);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _flexibleIntFromJson)  int? priority, @JsonKey(fromJson: _flexibleIntFromJson)  int? earlier)?  $default,) {final _that = this;
switch (_that) {
case _InboxSectionCountsModel() when $default != null:
return $default(_that.priority,_that.earlier);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InboxSectionCountsModel implements InboxSectionCountsModel {
  const _InboxSectionCountsModel({@JsonKey(fromJson: _flexibleIntFromJson) this.priority, @JsonKey(fromJson: _flexibleIntFromJson) this.earlier});
  factory _InboxSectionCountsModel.fromJson(Map<String, dynamic> json) => _$InboxSectionCountsModelFromJson(json);

@override@JsonKey(fromJson: _flexibleIntFromJson) final  int? priority;
@override@JsonKey(fromJson: _flexibleIntFromJson) final  int? earlier;

/// Create a copy of InboxSectionCountsModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InboxSectionCountsModelCopyWith<_InboxSectionCountsModel> get copyWith => __$InboxSectionCountsModelCopyWithImpl<_InboxSectionCountsModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InboxSectionCountsModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InboxSectionCountsModel&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.earlier, earlier) || other.earlier == earlier));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,priority,earlier);
}

@override
String toString() {
    return 'InboxSectionCountsModel(priority: $priority, earlier: $earlier)';
}


}

/// @nodoc
abstract mixin class _$InboxSectionCountsModelCopyWith<$Res> implements $InboxSectionCountsModelCopyWith<$Res> {
  factory _$InboxSectionCountsModelCopyWith(_InboxSectionCountsModel value, $Res Function(_InboxSectionCountsModel) _then) = __$InboxSectionCountsModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _flexibleIntFromJson) int? priority,@JsonKey(fromJson: _flexibleIntFromJson) int? earlier
});




}
/// @nodoc
class __$InboxSectionCountsModelCopyWithImpl<$Res>
    implements _$InboxSectionCountsModelCopyWith<$Res> {
  __$InboxSectionCountsModelCopyWithImpl(this._self, this._then);

  final _InboxSectionCountsModel _self;
  final $Res Function(_InboxSectionCountsModel) _then;

/// Create a copy of InboxSectionCountsModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? priority = freezed,Object? earlier = freezed,}) {
  return _then(_InboxSectionCountsModel(
priority: freezed == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as int?,earlier: freezed == earlier ? _self.earlier : earlier // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$InboxItemModel {

 String? get source; int? get id;@JsonKey(name: 'chat_type') String? get chatType;@JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson) int? get contextId; String? get title; String? get subtitle; ChatUserModel? get counterpart; String? get image;@JsonKey(name: 'is_urgent', fromJson: _flexibleBoolFromJson) bool? get isUrgent;@JsonKey(name: 'unread_count', fromJson: _flexibleIntFromJson) int? get unreadCount; String? get section;@JsonKey(name: 'last_message') InboxLastMessageModel? get lastMessage;@JsonKey(name: 'is_open', fromJson: _flexibleBoolFromJson) bool? get isOpen; String? get direction;@JsonKey(name: 'last_activity_at') String? get lastActivityAt;/// For this doctor; null when the server doesn't say.
@JsonKey(name: 'is_pinned', fromJson: _flexibleBoolFromJson) bool? get isPinned;@JsonKey(name: 'is_muted', fromJson: _flexibleBoolFromJson) bool? get isMuted;
/// Create a copy of InboxItemModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InboxItemModelCopyWith<InboxItemModel> get copyWith => _$InboxItemModelCopyWithImpl<InboxItemModel>(this as InboxItemModel, _$identity);

  /// Serializes this InboxItemModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InboxItemModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InboxItemModel&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.chatType, _this.chatType) || other.chatType == _this.chatType)&&(identical(other.contextId, _this.contextId) || other.contextId == _this.contextId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.counterpart, _this.counterpart) || other.counterpart == _this.counterpart)&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.isUrgent, _this.isUrgent) || other.isUrgent == _this.isUrgent)&&(identical(other.unreadCount, _this.unreadCount) || other.unreadCount == _this.unreadCount)&&(identical(other.section, _this.section) || other.section == _this.section)&&(identical(other.lastMessage, _this.lastMessage) || other.lastMessage == _this.lastMessage)&&(identical(other.isOpen, _this.isOpen) || other.isOpen == _this.isOpen)&&(identical(other.direction, _this.direction) || other.direction == _this.direction)&&(identical(other.lastActivityAt, _this.lastActivityAt) || other.lastActivityAt == _this.lastActivityAt)&&(identical(other.isPinned, _this.isPinned) || other.isPinned == _this.isPinned)&&(identical(other.isMuted, _this.isMuted) || other.isMuted == _this.isMuted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InboxItemModel;
  return Object.hash(runtimeType,_this.source,_this.id,_this.chatType,_this.contextId,_this.title,_this.subtitle,_this.counterpart,_this.image,_this.isUrgent,_this.unreadCount,_this.section,_this.lastMessage,_this.isOpen,_this.direction,_this.lastActivityAt,_this.isPinned,_this.isMuted);
}

@override
String toString() {
  final _this = this as InboxItemModel;
  return 'InboxItemModel(source: ${_this.source}, id: ${_this.id}, chatType: ${_this.chatType}, contextId: ${_this.contextId}, title: ${_this.title}, subtitle: ${_this.subtitle}, counterpart: ${_this.counterpart}, image: ${_this.image}, isUrgent: ${_this.isUrgent}, unreadCount: ${_this.unreadCount}, section: ${_this.section}, lastMessage: ${_this.lastMessage}, isOpen: ${_this.isOpen}, direction: ${_this.direction}, lastActivityAt: ${_this.lastActivityAt}, isPinned: ${_this.isPinned}, isMuted: ${_this.isMuted})';
}


}

/// @nodoc
abstract mixin class $InboxItemModelCopyWith<$Res>  {
  factory $InboxItemModelCopyWith(InboxItemModel value, $Res Function(InboxItemModel) _then) = _$InboxItemModelCopyWithImpl;
@useResult
$Res call({
 String? source, int? id,@JsonKey(name: 'chat_type') String? chatType,@JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson) int? contextId, String? title, String? subtitle, ChatUserModel? counterpart, String? image,@JsonKey(name: 'is_urgent', fromJson: _flexibleBoolFromJson) bool? isUrgent,@JsonKey(name: 'unread_count', fromJson: _flexibleIntFromJson) int? unreadCount, String? section,@JsonKey(name: 'last_message') InboxLastMessageModel? lastMessage,@JsonKey(name: 'is_open', fromJson: _flexibleBoolFromJson) bool? isOpen, String? direction,@JsonKey(name: 'last_activity_at') String? lastActivityAt,@JsonKey(name: 'is_pinned', fromJson: _flexibleBoolFromJson) bool? isPinned,@JsonKey(name: 'is_muted', fromJson: _flexibleBoolFromJson) bool? isMuted
});


$ChatUserModelCopyWith<$Res>? get counterpart;$InboxLastMessageModelCopyWith<$Res>? get lastMessage;

}
/// @nodoc
class _$InboxItemModelCopyWithImpl<$Res>
    implements $InboxItemModelCopyWith<$Res> {
  _$InboxItemModelCopyWithImpl(this._self, this._then);

  final InboxItemModel _self;
  final $Res Function(InboxItemModel) _then;

/// Create a copy of InboxItemModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? source = freezed,Object? id = freezed,Object? chatType = freezed,Object? contextId = freezed,Object? title = freezed,Object? subtitle = freezed,Object? counterpart = freezed,Object? image = freezed,Object? isUrgent = freezed,Object? unreadCount = freezed,Object? section = freezed,Object? lastMessage = freezed,Object? isOpen = freezed,Object? direction = freezed,Object? lastActivityAt = freezed,Object? isPinned = freezed,Object? isMuted = freezed,}) {
  return _then(InboxItemModel(
source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String?,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,chatType: freezed == chatType ? _self.chatType : chatType // ignore: cast_nullable_to_non_nullable
as String?,contextId: freezed == contextId ? _self.contextId : contextId // ignore: cast_nullable_to_non_nullable
as int?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,counterpart: freezed == counterpart ? _self.counterpart : counterpart // ignore: cast_nullable_to_non_nullable
as ChatUserModel?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,isUrgent: freezed == isUrgent ? _self.isUrgent : isUrgent // ignore: cast_nullable_to_non_nullable
as bool?,unreadCount: freezed == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int?,section: freezed == section ? _self.section : section // ignore: cast_nullable_to_non_nullable
as String?,lastMessage: freezed == lastMessage ? _self.lastMessage : lastMessage // ignore: cast_nullable_to_non_nullable
as InboxLastMessageModel?,isOpen: freezed == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool?,direction: freezed == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as String?,lastActivityAt: freezed == lastActivityAt ? _self.lastActivityAt : lastActivityAt // ignore: cast_nullable_to_non_nullable
as String?,isPinned: freezed == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool?,isMuted: freezed == isMuted ? _self.isMuted : isMuted // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}
/// Create a copy of InboxItemModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatUserModelCopyWith<$Res>? get counterpart {
    if (_self.counterpart == null) {
    return null;
  }

  return $ChatUserModelCopyWith<$Res>(_self.counterpart!, (value) {
    return _then(_self.copyWith(counterpart: value));
  });
}/// Create a copy of InboxItemModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InboxLastMessageModelCopyWith<$Res>? get lastMessage {
    if (_self.lastMessage == null) {
    return null;
  }

  return $InboxLastMessageModelCopyWith<$Res>(_self.lastMessage!, (value) {
    return _then(_self.copyWith(lastMessage: value));
  });
}
}


/// Adds pattern-matching-related methods to [InboxItemModel].
extension InboxItemModelPatterns on InboxItemModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InboxItemModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InboxItemModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InboxItemModel value)  $default,){
final _that = this;
switch (_that) {
case _InboxItemModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InboxItemModel value)?  $default,){
final _that = this;
switch (_that) {
case _InboxItemModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? source,  int? id, @JsonKey(name: 'chat_type')  String? chatType, @JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson)  int? contextId,  String? title,  String? subtitle,  ChatUserModel? counterpart,  String? image, @JsonKey(name: 'is_urgent', fromJson: _flexibleBoolFromJson)  bool? isUrgent, @JsonKey(name: 'unread_count', fromJson: _flexibleIntFromJson)  int? unreadCount,  String? section, @JsonKey(name: 'last_message')  InboxLastMessageModel? lastMessage, @JsonKey(name: 'is_open', fromJson: _flexibleBoolFromJson)  bool? isOpen,  String? direction, @JsonKey(name: 'last_activity_at')  String? lastActivityAt, @JsonKey(name: 'is_pinned', fromJson: _flexibleBoolFromJson)  bool? isPinned, @JsonKey(name: 'is_muted', fromJson: _flexibleBoolFromJson)  bool? isMuted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InboxItemModel() when $default != null:
return $default(_that.source,_that.id,_that.chatType,_that.contextId,_that.title,_that.subtitle,_that.counterpart,_that.image,_that.isUrgent,_that.unreadCount,_that.section,_that.lastMessage,_that.isOpen,_that.direction,_that.lastActivityAt,_that.isPinned,_that.isMuted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? source,  int? id, @JsonKey(name: 'chat_type')  String? chatType, @JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson)  int? contextId,  String? title,  String? subtitle,  ChatUserModel? counterpart,  String? image, @JsonKey(name: 'is_urgent', fromJson: _flexibleBoolFromJson)  bool? isUrgent, @JsonKey(name: 'unread_count', fromJson: _flexibleIntFromJson)  int? unreadCount,  String? section, @JsonKey(name: 'last_message')  InboxLastMessageModel? lastMessage, @JsonKey(name: 'is_open', fromJson: _flexibleBoolFromJson)  bool? isOpen,  String? direction, @JsonKey(name: 'last_activity_at')  String? lastActivityAt, @JsonKey(name: 'is_pinned', fromJson: _flexibleBoolFromJson)  bool? isPinned, @JsonKey(name: 'is_muted', fromJson: _flexibleBoolFromJson)  bool? isMuted)  $default,) {final _that = this;
switch (_that) {
case _InboxItemModel():
return $default(_that.source,_that.id,_that.chatType,_that.contextId,_that.title,_that.subtitle,_that.counterpart,_that.image,_that.isUrgent,_that.unreadCount,_that.section,_that.lastMessage,_that.isOpen,_that.direction,_that.lastActivityAt,_that.isPinned,_that.isMuted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? source,  int? id, @JsonKey(name: 'chat_type')  String? chatType, @JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson)  int? contextId,  String? title,  String? subtitle,  ChatUserModel? counterpart,  String? image, @JsonKey(name: 'is_urgent', fromJson: _flexibleBoolFromJson)  bool? isUrgent, @JsonKey(name: 'unread_count', fromJson: _flexibleIntFromJson)  int? unreadCount,  String? section, @JsonKey(name: 'last_message')  InboxLastMessageModel? lastMessage, @JsonKey(name: 'is_open', fromJson: _flexibleBoolFromJson)  bool? isOpen,  String? direction, @JsonKey(name: 'last_activity_at')  String? lastActivityAt, @JsonKey(name: 'is_pinned', fromJson: _flexibleBoolFromJson)  bool? isPinned, @JsonKey(name: 'is_muted', fromJson: _flexibleBoolFromJson)  bool? isMuted)?  $default,) {final _that = this;
switch (_that) {
case _InboxItemModel() when $default != null:
return $default(_that.source,_that.id,_that.chatType,_that.contextId,_that.title,_that.subtitle,_that.counterpart,_that.image,_that.isUrgent,_that.unreadCount,_that.section,_that.lastMessage,_that.isOpen,_that.direction,_that.lastActivityAt,_that.isPinned,_that.isMuted);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InboxItemModel implements InboxItemModel {
  const _InboxItemModel({this.source, this.id, @JsonKey(name: 'chat_type') this.chatType, @JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson) this.contextId, this.title, this.subtitle, this.counterpart, this.image, @JsonKey(name: 'is_urgent', fromJson: _flexibleBoolFromJson) this.isUrgent, @JsonKey(name: 'unread_count', fromJson: _flexibleIntFromJson) this.unreadCount, this.section, @JsonKey(name: 'last_message') this.lastMessage, @JsonKey(name: 'is_open', fromJson: _flexibleBoolFromJson) this.isOpen, this.direction, @JsonKey(name: 'last_activity_at') this.lastActivityAt, @JsonKey(name: 'is_pinned', fromJson: _flexibleBoolFromJson) this.isPinned, @JsonKey(name: 'is_muted', fromJson: _flexibleBoolFromJson) this.isMuted});
  factory _InboxItemModel.fromJson(Map<String, dynamic> json) => _$InboxItemModelFromJson(json);

@override final  String? source;
@override final  int? id;
@override@JsonKey(name: 'chat_type') final  String? chatType;
@override@JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson) final  int? contextId;
@override final  String? title;
@override final  String? subtitle;
@override final  ChatUserModel? counterpart;
@override final  String? image;
@override@JsonKey(name: 'is_urgent', fromJson: _flexibleBoolFromJson) final  bool? isUrgent;
@override@JsonKey(name: 'unread_count', fromJson: _flexibleIntFromJson) final  int? unreadCount;
@override final  String? section;
@override@JsonKey(name: 'last_message') final  InboxLastMessageModel? lastMessage;
@override@JsonKey(name: 'is_open', fromJson: _flexibleBoolFromJson) final  bool? isOpen;
@override final  String? direction;
@override@JsonKey(name: 'last_activity_at') final  String? lastActivityAt;
/// For this doctor; null when the server doesn't say.
@override@JsonKey(name: 'is_pinned', fromJson: _flexibleBoolFromJson) final  bool? isPinned;
@override@JsonKey(name: 'is_muted', fromJson: _flexibleBoolFromJson) final  bool? isMuted;

/// Create a copy of InboxItemModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InboxItemModelCopyWith<_InboxItemModel> get copyWith => __$InboxItemModelCopyWithImpl<_InboxItemModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InboxItemModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InboxItemModel&&(identical(other.source, source) || other.source == source)&&(identical(other.id, id) || other.id == id)&&(identical(other.chatType, chatType) || other.chatType == chatType)&&(identical(other.contextId, contextId) || other.contextId == contextId)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.counterpart, counterpart) || other.counterpart == counterpart)&&(identical(other.image, image) || other.image == image)&&(identical(other.isUrgent, isUrgent) || other.isUrgent == isUrgent)&&(identical(other.unreadCount, unreadCount) || other.unreadCount == unreadCount)&&(identical(other.section, section) || other.section == section)&&(identical(other.lastMessage, lastMessage) || other.lastMessage == lastMessage)&&(identical(other.isOpen, isOpen) || other.isOpen == isOpen)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.lastActivityAt, lastActivityAt) || other.lastActivityAt == lastActivityAt)&&(identical(other.isPinned, isPinned) || other.isPinned == isPinned)&&(identical(other.isMuted, isMuted) || other.isMuted == isMuted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,source,id,chatType,contextId,title,subtitle,counterpart,image,isUrgent,unreadCount,section,lastMessage,isOpen,direction,lastActivityAt,isPinned,isMuted);
}

@override
String toString() {
    return 'InboxItemModel(source: $source, id: $id, chatType: $chatType, contextId: $contextId, title: $title, subtitle: $subtitle, counterpart: $counterpart, image: $image, isUrgent: $isUrgent, unreadCount: $unreadCount, section: $section, lastMessage: $lastMessage, isOpen: $isOpen, direction: $direction, lastActivityAt: $lastActivityAt, isPinned: $isPinned, isMuted: $isMuted)';
}


}

/// @nodoc
abstract mixin class _$InboxItemModelCopyWith<$Res> implements $InboxItemModelCopyWith<$Res> {
  factory _$InboxItemModelCopyWith(_InboxItemModel value, $Res Function(_InboxItemModel) _then) = __$InboxItemModelCopyWithImpl;
@override @useResult
$Res call({
 String? source, int? id,@JsonKey(name: 'chat_type') String? chatType,@JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson) int? contextId, String? title, String? subtitle, ChatUserModel? counterpart, String? image,@JsonKey(name: 'is_urgent', fromJson: _flexibleBoolFromJson) bool? isUrgent,@JsonKey(name: 'unread_count', fromJson: _flexibleIntFromJson) int? unreadCount, String? section,@JsonKey(name: 'last_message') InboxLastMessageModel? lastMessage,@JsonKey(name: 'is_open', fromJson: _flexibleBoolFromJson) bool? isOpen, String? direction,@JsonKey(name: 'last_activity_at') String? lastActivityAt,@JsonKey(name: 'is_pinned', fromJson: _flexibleBoolFromJson) bool? isPinned,@JsonKey(name: 'is_muted', fromJson: _flexibleBoolFromJson) bool? isMuted
});


@override $ChatUserModelCopyWith<$Res>? get counterpart;@override $InboxLastMessageModelCopyWith<$Res>? get lastMessage;

}
/// @nodoc
class __$InboxItemModelCopyWithImpl<$Res>
    implements _$InboxItemModelCopyWith<$Res> {
  __$InboxItemModelCopyWithImpl(this._self, this._then);

  final _InboxItemModel _self;
  final $Res Function(_InboxItemModel) _then;

/// Create a copy of InboxItemModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? source = freezed,Object? id = freezed,Object? chatType = freezed,Object? contextId = freezed,Object? title = freezed,Object? subtitle = freezed,Object? counterpart = freezed,Object? image = freezed,Object? isUrgent = freezed,Object? unreadCount = freezed,Object? section = freezed,Object? lastMessage = freezed,Object? isOpen = freezed,Object? direction = freezed,Object? lastActivityAt = freezed,Object? isPinned = freezed,Object? isMuted = freezed,}) {
  return _then(_InboxItemModel(
source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String?,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,chatType: freezed == chatType ? _self.chatType : chatType // ignore: cast_nullable_to_non_nullable
as String?,contextId: freezed == contextId ? _self.contextId : contextId // ignore: cast_nullable_to_non_nullable
as int?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,counterpart: freezed == counterpart ? _self.counterpart : counterpart // ignore: cast_nullable_to_non_nullable
as ChatUserModel?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,isUrgent: freezed == isUrgent ? _self.isUrgent : isUrgent // ignore: cast_nullable_to_non_nullable
as bool?,unreadCount: freezed == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int?,section: freezed == section ? _self.section : section // ignore: cast_nullable_to_non_nullable
as String?,lastMessage: freezed == lastMessage ? _self.lastMessage : lastMessage // ignore: cast_nullable_to_non_nullable
as InboxLastMessageModel?,isOpen: freezed == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool?,direction: freezed == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as String?,lastActivityAt: freezed == lastActivityAt ? _self.lastActivityAt : lastActivityAt // ignore: cast_nullable_to_non_nullable
as String?,isPinned: freezed == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool?,isMuted: freezed == isMuted ? _self.isMuted : isMuted // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

/// Create a copy of InboxItemModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatUserModelCopyWith<$Res>? get counterpart {
    if (_self.counterpart == null) {
    return null;
  }

  return $ChatUserModelCopyWith<$Res>(_self.counterpart!, (value) {
    return _then(_self.copyWith(counterpart: value));
  });
}/// Create a copy of InboxItemModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InboxLastMessageModelCopyWith<$Res>? get lastMessage {
    if (_self.lastMessage == null) {
    return null;
  }

  return $InboxLastMessageModelCopyWith<$Res>(_self.lastMessage!, (value) {
    return _then(_self.copyWith(lastMessage: value));
  });
}
}


/// @nodoc
mixin _$InboxLastMessageModel {

 int? get id; String? get type; String? get content;@JsonKey(name: 'sender_id', fromJson: _flexibleIntFromJson) int? get senderId;@JsonKey(name: 'is_mine', fromJson: _flexibleBoolFromJson) bool? get isMine; String? get status;@JsonKey(name: 'created_at') String? get createdAt; List<ChatAttachmentModel>? get attachments;
/// Create a copy of InboxLastMessageModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InboxLastMessageModelCopyWith<InboxLastMessageModel> get copyWith => _$InboxLastMessageModelCopyWithImpl<InboxLastMessageModel>(this as InboxLastMessageModel, _$identity);

  /// Serializes this InboxLastMessageModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InboxLastMessageModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InboxLastMessageModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.senderId, _this.senderId) || other.senderId == _this.senderId)&&(identical(other.isMine, _this.isMine) || other.isMine == _this.isMine)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&const DeepCollectionEquality().equals(other.attachments, _this.attachments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InboxLastMessageModel;
  return Object.hash(runtimeType,_this.id,_this.type,_this.content,_this.senderId,_this.isMine,_this.status,_this.createdAt,const DeepCollectionEquality().hash(_this.attachments));
}

@override
String toString() {
  final _this = this as InboxLastMessageModel;
  return 'InboxLastMessageModel(id: ${_this.id}, type: ${_this.type}, content: ${_this.content}, senderId: ${_this.senderId}, isMine: ${_this.isMine}, status: ${_this.status}, createdAt: ${_this.createdAt}, attachments: ${_this.attachments})';
}


}

/// @nodoc
abstract mixin class $InboxLastMessageModelCopyWith<$Res>  {
  factory $InboxLastMessageModelCopyWith(InboxLastMessageModel value, $Res Function(InboxLastMessageModel) _then) = _$InboxLastMessageModelCopyWithImpl;
@useResult
$Res call({
 int? id, String? type, String? content,@JsonKey(name: 'sender_id', fromJson: _flexibleIntFromJson) int? senderId,@JsonKey(name: 'is_mine', fromJson: _flexibleBoolFromJson) bool? isMine, String? status,@JsonKey(name: 'created_at') String? createdAt, List<ChatAttachmentModel>? attachments
});




}
/// @nodoc
class _$InboxLastMessageModelCopyWithImpl<$Res>
    implements $InboxLastMessageModelCopyWith<$Res> {
  _$InboxLastMessageModelCopyWithImpl(this._self, this._then);

  final InboxLastMessageModel _self;
  final $Res Function(InboxLastMessageModel) _then;

/// Create a copy of InboxLastMessageModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? type = freezed,Object? content = freezed,Object? senderId = freezed,Object? isMine = freezed,Object? status = freezed,Object? createdAt = freezed,Object? attachments = freezed,}) {
  return _then(InboxLastMessageModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,senderId: freezed == senderId ? _self.senderId : senderId // ignore: cast_nullable_to_non_nullable
as int?,isMine: freezed == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,attachments: freezed == attachments ? _self.attachments : attachments // ignore: cast_nullable_to_non_nullable
as List<ChatAttachmentModel>?,
  ));
}

}


/// Adds pattern-matching-related methods to [InboxLastMessageModel].
extension InboxLastMessageModelPatterns on InboxLastMessageModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InboxLastMessageModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InboxLastMessageModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InboxLastMessageModel value)  $default,){
final _that = this;
switch (_that) {
case _InboxLastMessageModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InboxLastMessageModel value)?  $default,){
final _that = this;
switch (_that) {
case _InboxLastMessageModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String? type,  String? content, @JsonKey(name: 'sender_id', fromJson: _flexibleIntFromJson)  int? senderId, @JsonKey(name: 'is_mine', fromJson: _flexibleBoolFromJson)  bool? isMine,  String? status, @JsonKey(name: 'created_at')  String? createdAt,  List<ChatAttachmentModel>? attachments)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InboxLastMessageModel() when $default != null:
return $default(_that.id,_that.type,_that.content,_that.senderId,_that.isMine,_that.status,_that.createdAt,_that.attachments);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String? type,  String? content, @JsonKey(name: 'sender_id', fromJson: _flexibleIntFromJson)  int? senderId, @JsonKey(name: 'is_mine', fromJson: _flexibleBoolFromJson)  bool? isMine,  String? status, @JsonKey(name: 'created_at')  String? createdAt,  List<ChatAttachmentModel>? attachments)  $default,) {final _that = this;
switch (_that) {
case _InboxLastMessageModel():
return $default(_that.id,_that.type,_that.content,_that.senderId,_that.isMine,_that.status,_that.createdAt,_that.attachments);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String? type,  String? content, @JsonKey(name: 'sender_id', fromJson: _flexibleIntFromJson)  int? senderId, @JsonKey(name: 'is_mine', fromJson: _flexibleBoolFromJson)  bool? isMine,  String? status, @JsonKey(name: 'created_at')  String? createdAt,  List<ChatAttachmentModel>? attachments)?  $default,) {final _that = this;
switch (_that) {
case _InboxLastMessageModel() when $default != null:
return $default(_that.id,_that.type,_that.content,_that.senderId,_that.isMine,_that.status,_that.createdAt,_that.attachments);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InboxLastMessageModel implements InboxLastMessageModel {
  const _InboxLastMessageModel({this.id, this.type, this.content, @JsonKey(name: 'sender_id', fromJson: _flexibleIntFromJson) this.senderId, @JsonKey(name: 'is_mine', fromJson: _flexibleBoolFromJson) this.isMine, this.status, @JsonKey(name: 'created_at') this.createdAt,  List<ChatAttachmentModel>? attachments}): _attachments = attachments;
  factory _InboxLastMessageModel.fromJson(Map<String, dynamic> json) => _$InboxLastMessageModelFromJson(json);

@override final  int? id;
@override final  String? type;
@override final  String? content;
@override@JsonKey(name: 'sender_id', fromJson: _flexibleIntFromJson) final  int? senderId;
@override@JsonKey(name: 'is_mine', fromJson: _flexibleBoolFromJson) final  bool? isMine;
@override final  String? status;
@override@JsonKey(name: 'created_at') final  String? createdAt;
 final  List<ChatAttachmentModel>? _attachments;
@override List<ChatAttachmentModel>? get attachments {
  final value = _attachments;
  if (value == null) return null;
  if (_attachments is EqualUnmodifiableListView) return _attachments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of InboxLastMessageModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InboxLastMessageModelCopyWith<_InboxLastMessageModel> get copyWith => __$InboxLastMessageModelCopyWithImpl<_InboxLastMessageModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InboxLastMessageModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InboxLastMessageModel&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.content, content) || other.content == content)&&(identical(other.senderId, senderId) || other.senderId == senderId)&&(identical(other.isMine, isMine) || other.isMine == isMine)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&const DeepCollectionEquality().equals(other.attachments, _attachments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,content,senderId,isMine,status,createdAt,const DeepCollectionEquality().hash(_attachments));
}

@override
String toString() {
    return 'InboxLastMessageModel(id: $id, type: $type, content: $content, senderId: $senderId, isMine: $isMine, status: $status, createdAt: $createdAt, attachments: $attachments)';
}


}

/// @nodoc
abstract mixin class _$InboxLastMessageModelCopyWith<$Res> implements $InboxLastMessageModelCopyWith<$Res> {
  factory _$InboxLastMessageModelCopyWith(_InboxLastMessageModel value, $Res Function(_InboxLastMessageModel) _then) = __$InboxLastMessageModelCopyWithImpl;
@override @useResult
$Res call({
 int? id, String? type, String? content,@JsonKey(name: 'sender_id', fromJson: _flexibleIntFromJson) int? senderId,@JsonKey(name: 'is_mine', fromJson: _flexibleBoolFromJson) bool? isMine, String? status,@JsonKey(name: 'created_at') String? createdAt, List<ChatAttachmentModel>? attachments
});




}
/// @nodoc
class __$InboxLastMessageModelCopyWithImpl<$Res>
    implements _$InboxLastMessageModelCopyWith<$Res> {
  __$InboxLastMessageModelCopyWithImpl(this._self, this._then);

  final _InboxLastMessageModel _self;
  final $Res Function(_InboxLastMessageModel) _then;

/// Create a copy of InboxLastMessageModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? type = freezed,Object? content = freezed,Object? senderId = freezed,Object? isMine = freezed,Object? status = freezed,Object? createdAt = freezed,Object? attachments = freezed,}) {
  return _then(_InboxLastMessageModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,senderId: freezed == senderId ? _self.senderId : senderId // ignore: cast_nullable_to_non_nullable
as int?,isMine: freezed == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,attachments: freezed == attachments ? _self._attachments : attachments // ignore: cast_nullable_to_non_nullable
as List<ChatAttachmentModel>?,
  ));
}


}


/// @nodoc
mixin _$InboxPaginatorMetaModel {

@JsonKey(name: 'current_page', fromJson: _flexibleIntFromJson) int? get currentPage;@JsonKey(name: 'per_page', fromJson: _flexibleIntFromJson) int? get perPage;@JsonKey(fromJson: _flexibleIntFromJson) int? get total;@JsonKey(name: 'last_page', fromJson: _flexibleIntFromJson) int? get lastPage;
/// Create a copy of InboxPaginatorMetaModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InboxPaginatorMetaModelCopyWith<InboxPaginatorMetaModel> get copyWith => _$InboxPaginatorMetaModelCopyWithImpl<InboxPaginatorMetaModel>(this as InboxPaginatorMetaModel, _$identity);

  /// Serializes this InboxPaginatorMetaModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InboxPaginatorMetaModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InboxPaginatorMetaModel&&(identical(other.currentPage, _this.currentPage) || other.currentPage == _this.currentPage)&&(identical(other.perPage, _this.perPage) || other.perPage == _this.perPage)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.lastPage, _this.lastPage) || other.lastPage == _this.lastPage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InboxPaginatorMetaModel;
  return Object.hash(runtimeType,_this.currentPage,_this.perPage,_this.total,_this.lastPage);
}

@override
String toString() {
  final _this = this as InboxPaginatorMetaModel;
  return 'InboxPaginatorMetaModel(currentPage: ${_this.currentPage}, perPage: ${_this.perPage}, total: ${_this.total}, lastPage: ${_this.lastPage})';
}


}

/// @nodoc
abstract mixin class $InboxPaginatorMetaModelCopyWith<$Res>  {
  factory $InboxPaginatorMetaModelCopyWith(InboxPaginatorMetaModel value, $Res Function(InboxPaginatorMetaModel) _then) = _$InboxPaginatorMetaModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'current_page', fromJson: _flexibleIntFromJson) int? currentPage,@JsonKey(name: 'per_page', fromJson: _flexibleIntFromJson) int? perPage,@JsonKey(fromJson: _flexibleIntFromJson) int? total,@JsonKey(name: 'last_page', fromJson: _flexibleIntFromJson) int? lastPage
});




}
/// @nodoc
class _$InboxPaginatorMetaModelCopyWithImpl<$Res>
    implements $InboxPaginatorMetaModelCopyWith<$Res> {
  _$InboxPaginatorMetaModelCopyWithImpl(this._self, this._then);

  final InboxPaginatorMetaModel _self;
  final $Res Function(InboxPaginatorMetaModel) _then;

/// Create a copy of InboxPaginatorMetaModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentPage = freezed,Object? perPage = freezed,Object? total = freezed,Object? lastPage = freezed,}) {
  return _then(InboxPaginatorMetaModel(
currentPage: freezed == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int?,perPage: freezed == perPage ? _self.perPage : perPage // ignore: cast_nullable_to_non_nullable
as int?,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,lastPage: freezed == lastPage ? _self.lastPage : lastPage // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [InboxPaginatorMetaModel].
extension InboxPaginatorMetaModelPatterns on InboxPaginatorMetaModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InboxPaginatorMetaModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InboxPaginatorMetaModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InboxPaginatorMetaModel value)  $default,){
final _that = this;
switch (_that) {
case _InboxPaginatorMetaModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InboxPaginatorMetaModel value)?  $default,){
final _that = this;
switch (_that) {
case _InboxPaginatorMetaModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'current_page', fromJson: _flexibleIntFromJson)  int? currentPage, @JsonKey(name: 'per_page', fromJson: _flexibleIntFromJson)  int? perPage, @JsonKey(fromJson: _flexibleIntFromJson)  int? total, @JsonKey(name: 'last_page', fromJson: _flexibleIntFromJson)  int? lastPage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InboxPaginatorMetaModel() when $default != null:
return $default(_that.currentPage,_that.perPage,_that.total,_that.lastPage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'current_page', fromJson: _flexibleIntFromJson)  int? currentPage, @JsonKey(name: 'per_page', fromJson: _flexibleIntFromJson)  int? perPage, @JsonKey(fromJson: _flexibleIntFromJson)  int? total, @JsonKey(name: 'last_page', fromJson: _flexibleIntFromJson)  int? lastPage)  $default,) {final _that = this;
switch (_that) {
case _InboxPaginatorMetaModel():
return $default(_that.currentPage,_that.perPage,_that.total,_that.lastPage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'current_page', fromJson: _flexibleIntFromJson)  int? currentPage, @JsonKey(name: 'per_page', fromJson: _flexibleIntFromJson)  int? perPage, @JsonKey(fromJson: _flexibleIntFromJson)  int? total, @JsonKey(name: 'last_page', fromJson: _flexibleIntFromJson)  int? lastPage)?  $default,) {final _that = this;
switch (_that) {
case _InboxPaginatorMetaModel() when $default != null:
return $default(_that.currentPage,_that.perPage,_that.total,_that.lastPage);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InboxPaginatorMetaModel implements InboxPaginatorMetaModel {
  const _InboxPaginatorMetaModel({@JsonKey(name: 'current_page', fromJson: _flexibleIntFromJson) this.currentPage, @JsonKey(name: 'per_page', fromJson: _flexibleIntFromJson) this.perPage, @JsonKey(fromJson: _flexibleIntFromJson) this.total, @JsonKey(name: 'last_page', fromJson: _flexibleIntFromJson) this.lastPage});
  factory _InboxPaginatorMetaModel.fromJson(Map<String, dynamic> json) => _$InboxPaginatorMetaModelFromJson(json);

@override@JsonKey(name: 'current_page', fromJson: _flexibleIntFromJson) final  int? currentPage;
@override@JsonKey(name: 'per_page', fromJson: _flexibleIntFromJson) final  int? perPage;
@override@JsonKey(fromJson: _flexibleIntFromJson) final  int? total;
@override@JsonKey(name: 'last_page', fromJson: _flexibleIntFromJson) final  int? lastPage;

/// Create a copy of InboxPaginatorMetaModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InboxPaginatorMetaModelCopyWith<_InboxPaginatorMetaModel> get copyWith => __$InboxPaginatorMetaModelCopyWithImpl<_InboxPaginatorMetaModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InboxPaginatorMetaModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InboxPaginatorMetaModel&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&(identical(other.perPage, perPage) || other.perPage == perPage)&&(identical(other.total, total) || other.total == total)&&(identical(other.lastPage, lastPage) || other.lastPage == lastPage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,currentPage,perPage,total,lastPage);
}

@override
String toString() {
    return 'InboxPaginatorMetaModel(currentPage: $currentPage, perPage: $perPage, total: $total, lastPage: $lastPage)';
}


}

/// @nodoc
abstract mixin class _$InboxPaginatorMetaModelCopyWith<$Res> implements $InboxPaginatorMetaModelCopyWith<$Res> {
  factory _$InboxPaginatorMetaModelCopyWith(_InboxPaginatorMetaModel value, $Res Function(_InboxPaginatorMetaModel) _then) = __$InboxPaginatorMetaModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'current_page', fromJson: _flexibleIntFromJson) int? currentPage,@JsonKey(name: 'per_page', fromJson: _flexibleIntFromJson) int? perPage,@JsonKey(fromJson: _flexibleIntFromJson) int? total,@JsonKey(name: 'last_page', fromJson: _flexibleIntFromJson) int? lastPage
});




}
/// @nodoc
class __$InboxPaginatorMetaModelCopyWithImpl<$Res>
    implements _$InboxPaginatorMetaModelCopyWith<$Res> {
  __$InboxPaginatorMetaModelCopyWithImpl(this._self, this._then);

  final _InboxPaginatorMetaModel _self;
  final $Res Function(_InboxPaginatorMetaModel) _then;

/// Create a copy of InboxPaginatorMetaModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentPage = freezed,Object? perPage = freezed,Object? total = freezed,Object? lastPage = freezed,}) {
  return _then(_InboxPaginatorMetaModel(
currentPage: freezed == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int?,perPage: freezed == perPage ? _self.perPage : perPage // ignore: cast_nullable_to_non_nullable
as int?,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,lastPage: freezed == lastPage ? _self.lastPage : lastPage // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
