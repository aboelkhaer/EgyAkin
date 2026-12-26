// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_response_of_search_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetResponseOfSearchModel {

 GetPostsCommunityDataModelResponse? get data;
/// Create a copy of GetResponseOfSearchModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetResponseOfSearchModelCopyWith<GetResponseOfSearchModel> get copyWith => _$GetResponseOfSearchModelCopyWithImpl<GetResponseOfSearchModel>(this as GetResponseOfSearchModel, _$identity);

  /// Serializes this GetResponseOfSearchModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetResponseOfSearchModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetResponseOfSearchModel&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetResponseOfSearchModel;
  return Object.hash(runtimeType,_this.data);
}

@override
String toString() {
  final _this = this as GetResponseOfSearchModel;
  return 'GetResponseOfSearchModel(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $GetResponseOfSearchModelCopyWith<$Res>  {
  factory $GetResponseOfSearchModelCopyWith(GetResponseOfSearchModel value, $Res Function(GetResponseOfSearchModel) _then) = _$GetResponseOfSearchModelCopyWithImpl;
@useResult
$Res call({
 GetPostsCommunityDataModelResponse? data
});


$GetPostsCommunityDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class _$GetResponseOfSearchModelCopyWithImpl<$Res>
    implements $GetResponseOfSearchModelCopyWith<$Res> {
  _$GetResponseOfSearchModelCopyWithImpl(this._self, this._then);

  final GetResponseOfSearchModel _self;
  final $Res Function(GetResponseOfSearchModel) _then;

/// Create a copy of GetResponseOfSearchModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = freezed,}) {
  return _then(GetResponseOfSearchModel(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetPostsCommunityDataModelResponse?,
  ));
}
/// Create a copy of GetResponseOfSearchModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetPostsCommunityDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GetPostsCommunityDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [GetResponseOfSearchModel].
extension GetResponseOfSearchModelPatterns on GetResponseOfSearchModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetResponseOfSearchModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetResponseOfSearchModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetResponseOfSearchModel value)  $default,){
final _that = this;
switch (_that) {
case _GetResponseOfSearchModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetResponseOfSearchModel value)?  $default,){
final _that = this;
switch (_that) {
case _GetResponseOfSearchModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GetPostsCommunityDataModelResponse? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetResponseOfSearchModel() when $default != null:
return $default(_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GetPostsCommunityDataModelResponse? data)  $default,) {final _that = this;
switch (_that) {
case _GetResponseOfSearchModel():
return $default(_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GetPostsCommunityDataModelResponse? data)?  $default,) {final _that = this;
switch (_that) {
case _GetResponseOfSearchModel() when $default != null:
return $default(_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetResponseOfSearchModel implements GetResponseOfSearchModel {
  const _GetResponseOfSearchModel({this.data});
  factory _GetResponseOfSearchModel.fromJson(Map<String, dynamic> json) => _$GetResponseOfSearchModelFromJson(json);

@override final  GetPostsCommunityDataModelResponse? data;

/// Create a copy of GetResponseOfSearchModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetResponseOfSearchModelCopyWith<_GetResponseOfSearchModel> get copyWith => __$GetResponseOfSearchModelCopyWithImpl<_GetResponseOfSearchModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetResponseOfSearchModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetResponseOfSearchModel&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'GetResponseOfSearchModel(data: $data)';
}


}

/// @nodoc
abstract mixin class _$GetResponseOfSearchModelCopyWith<$Res> implements $GetResponseOfSearchModelCopyWith<$Res> {
  factory _$GetResponseOfSearchModelCopyWith(_GetResponseOfSearchModel value, $Res Function(_GetResponseOfSearchModel) _then) = __$GetResponseOfSearchModelCopyWithImpl;
@override @useResult
$Res call({
 GetPostsCommunityDataModelResponse? data
});


@override $GetPostsCommunityDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class __$GetResponseOfSearchModelCopyWithImpl<$Res>
    implements _$GetResponseOfSearchModelCopyWith<$Res> {
  __$GetResponseOfSearchModelCopyWithImpl(this._self, this._then);

  final _GetResponseOfSearchModel _self;
  final $Res Function(_GetResponseOfSearchModel) _then;

/// Create a copy of GetResponseOfSearchModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,}) {
  return _then(_GetResponseOfSearchModel(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetPostsCommunityDataModelResponse?,
  ));
}

/// Create a copy of GetResponseOfSearchModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetPostsCommunityDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GetPostsCommunityDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

// dart format on
