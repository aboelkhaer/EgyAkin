// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'post_comments_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PostCommentsModelResponse {

 bool? get value; List<CommentModel>? get data;
/// Create a copy of PostCommentsModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PostCommentsModelResponseCopyWith<PostCommentsModelResponse> get copyWith => _$PostCommentsModelResponseCopyWithImpl<PostCommentsModelResponse>(this as PostCommentsModelResponse, _$identity);

  /// Serializes this PostCommentsModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PostCommentsModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PostCommentsModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&const DeepCollectionEquality().equals(other.data, _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PostCommentsModelResponse;
  return Object.hash(runtimeType,_this.value,const DeepCollectionEquality().hash(_this.data));
}

@override
String toString() {
  final _this = this as PostCommentsModelResponse;
  return 'PostCommentsModelResponse(value: ${_this.value}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $PostCommentsModelResponseCopyWith<$Res>  {
  factory $PostCommentsModelResponseCopyWith(PostCommentsModelResponse value, $Res Function(PostCommentsModelResponse) _then) = _$PostCommentsModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, List<CommentModel>? data
});




}
/// @nodoc
class _$PostCommentsModelResponseCopyWithImpl<$Res>
    implements $PostCommentsModelResponseCopyWith<$Res> {
  _$PostCommentsModelResponseCopyWithImpl(this._self, this._then);

  final PostCommentsModelResponse _self;
  final $Res Function(PostCommentsModelResponse) _then;

/// Create a copy of PostCommentsModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? data = freezed,}) {
  return _then(PostCommentsModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<CommentModel>?,
  ));
}

}


/// Adds pattern-matching-related methods to [PostCommentsModelResponse].
extension PostCommentsModelResponsePatterns on PostCommentsModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PostCommentsModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PostCommentsModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PostCommentsModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _PostCommentsModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PostCommentsModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PostCommentsModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  List<CommentModel>? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PostCommentsModelResponse() when $default != null:
return $default(_that.value,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  List<CommentModel>? data)  $default,) {final _that = this;
switch (_that) {
case _PostCommentsModelResponse():
return $default(_that.value,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  List<CommentModel>? data)?  $default,) {final _that = this;
switch (_that) {
case _PostCommentsModelResponse() when $default != null:
return $default(_that.value,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PostCommentsModelResponse implements PostCommentsModelResponse {
  const _PostCommentsModelResponse({this.value,  List<CommentModel>? data}): _data = data;
  factory _PostCommentsModelResponse.fromJson(Map<String, dynamic> json) => _$PostCommentsModelResponseFromJson(json);

@override final  bool? value;
 final  List<CommentModel>? _data;
@override List<CommentModel>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of PostCommentsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PostCommentsModelResponseCopyWith<_PostCommentsModelResponse> get copyWith => __$PostCommentsModelResponseCopyWithImpl<_PostCommentsModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PostCommentsModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PostCommentsModelResponse&&(identical(other.value, value) || other.value == value)&&const DeepCollectionEquality().equals(other.data, _data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,const DeepCollectionEquality().hash(_data));
}

@override
String toString() {
    return 'PostCommentsModelResponse(value: $value, data: $data)';
}


}

/// @nodoc
abstract mixin class _$PostCommentsModelResponseCopyWith<$Res> implements $PostCommentsModelResponseCopyWith<$Res> {
  factory _$PostCommentsModelResponseCopyWith(_PostCommentsModelResponse value, $Res Function(_PostCommentsModelResponse) _then) = __$PostCommentsModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, List<CommentModel>? data
});




}
/// @nodoc
class __$PostCommentsModelResponseCopyWithImpl<$Res>
    implements _$PostCommentsModelResponseCopyWith<$Res> {
  __$PostCommentsModelResponseCopyWithImpl(this._self, this._then);

  final _PostCommentsModelResponse _self;
  final $Res Function(_PostCommentsModelResponse) _then;

/// Create a copy of PostCommentsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? data = freezed,}) {
  return _then(_PostCommentsModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<CommentModel>?,
  ));
}


}


/// @nodoc
mixin _$CommentModel {

 int? get id; String? get content;@JsonKey(name: 'updated_at') String? get updatedAt; DoctorModel? get doctor;
/// Create a copy of CommentModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommentModelCopyWith<CommentModel> get copyWith => _$CommentModelCopyWithImpl<CommentModel>(this as CommentModel, _$identity);

  /// Serializes this CommentModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CommentModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommentModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.doctor, _this.doctor) || other.doctor == _this.doctor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CommentModel;
  return Object.hash(runtimeType,_this.id,_this.content,_this.updatedAt,_this.doctor);
}

@override
String toString() {
  final _this = this as CommentModel;
  return 'CommentModel(id: ${_this.id}, content: ${_this.content}, updatedAt: ${_this.updatedAt}, doctor: ${_this.doctor})';
}


}

/// @nodoc
abstract mixin class $CommentModelCopyWith<$Res>  {
  factory $CommentModelCopyWith(CommentModel value, $Res Function(CommentModel) _then) = _$CommentModelCopyWithImpl;
@useResult
$Res call({
 int? id, String? content,@JsonKey(name: 'updated_at') String? updatedAt, DoctorModel? doctor
});


$DoctorModelCopyWith<$Res>? get doctor;

}
/// @nodoc
class _$CommentModelCopyWithImpl<$Res>
    implements $CommentModelCopyWith<$Res> {
  _$CommentModelCopyWithImpl(this._self, this._then);

  final CommentModel _self;
  final $Res Function(CommentModel) _then;

/// Create a copy of CommentModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? content = freezed,Object? updatedAt = freezed,Object? doctor = freezed,}) {
  return _then(CommentModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,doctor: freezed == doctor ? _self.doctor : doctor // ignore: cast_nullable_to_non_nullable
as DoctorModel?,
  ));
}
/// Create a copy of CommentModel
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
}
}


/// Adds pattern-matching-related methods to [CommentModel].
extension CommentModelPatterns on CommentModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CommentModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CommentModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CommentModel value)  $default,){
final _that = this;
switch (_that) {
case _CommentModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CommentModel value)?  $default,){
final _that = this;
switch (_that) {
case _CommentModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String? content, @JsonKey(name: 'updated_at')  String? updatedAt,  DoctorModel? doctor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CommentModel() when $default != null:
return $default(_that.id,_that.content,_that.updatedAt,_that.doctor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String? content, @JsonKey(name: 'updated_at')  String? updatedAt,  DoctorModel? doctor)  $default,) {final _that = this;
switch (_that) {
case _CommentModel():
return $default(_that.id,_that.content,_that.updatedAt,_that.doctor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String? content, @JsonKey(name: 'updated_at')  String? updatedAt,  DoctorModel? doctor)?  $default,) {final _that = this;
switch (_that) {
case _CommentModel() when $default != null:
return $default(_that.id,_that.content,_that.updatedAt,_that.doctor);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CommentModel implements CommentModel {
  const _CommentModel({this.id, this.content, @JsonKey(name: 'updated_at') this.updatedAt, this.doctor});
  factory _CommentModel.fromJson(Map<String, dynamic> json) => _$CommentModelFromJson(json);

@override final  int? id;
@override final  String? content;
@override@JsonKey(name: 'updated_at') final  String? updatedAt;
@override final  DoctorModel? doctor;

/// Create a copy of CommentModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommentModelCopyWith<_CommentModel> get copyWith => __$CommentModelCopyWithImpl<_CommentModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CommentModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommentModel&&(identical(other.id, id) || other.id == id)&&(identical(other.content, content) || other.content == content)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.doctor, doctor) || other.doctor == doctor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,content,updatedAt,doctor);
}

@override
String toString() {
    return 'CommentModel(id: $id, content: $content, updatedAt: $updatedAt, doctor: $doctor)';
}


}

/// @nodoc
abstract mixin class _$CommentModelCopyWith<$Res> implements $CommentModelCopyWith<$Res> {
  factory _$CommentModelCopyWith(_CommentModel value, $Res Function(_CommentModel) _then) = __$CommentModelCopyWithImpl;
@override @useResult
$Res call({
 int? id, String? content,@JsonKey(name: 'updated_at') String? updatedAt, DoctorModel? doctor
});


@override $DoctorModelCopyWith<$Res>? get doctor;

}
/// @nodoc
class __$CommentModelCopyWithImpl<$Res>
    implements _$CommentModelCopyWith<$Res> {
  __$CommentModelCopyWithImpl(this._self, this._then);

  final _CommentModel _self;
  final $Res Function(_CommentModel) _then;

/// Create a copy of CommentModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? content = freezed,Object? updatedAt = freezed,Object? doctor = freezed,}) {
  return _then(_CommentModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,doctor: freezed == doctor ? _self.doctor : doctor // ignore: cast_nullable_to_non_nullable
as DoctorModel?,
  ));
}

/// Create a copy of CommentModel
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
}
}

// dart format on
