// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../assets_store.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AssetsState {

 List<Asset> get items; bool get loading; String? get error; String get searchQuery;
/// Create a copy of AssetsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AssetsStateCopyWith<AssetsState> get copyWith => _$AssetsStateCopyWithImpl<AssetsState>(this as AssetsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AssetsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AssetsState&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.searchQuery, _this.searchQuery) || other.searchQuery == _this.searchQuery));
}


@override
int get hashCode {
  final _this = this as AssetsState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.loading,_this.error,_this.searchQuery);
}

@override
String toString() {
  final _this = this as AssetsState;
  return 'AssetsState(items: ${_this.items}, loading: ${_this.loading}, error: ${_this.error}, searchQuery: ${_this.searchQuery})';
}


}

/// @nodoc
abstract mixin class $AssetsStateCopyWith<$Res>  {
  factory $AssetsStateCopyWith(AssetsState value, $Res Function(AssetsState) _then) = _$AssetsStateCopyWithImpl;
@useResult
$Res call({
 List<Asset> items, bool loading, String? error, String searchQuery
});




}
/// @nodoc
class _$AssetsStateCopyWithImpl<$Res>
    implements $AssetsStateCopyWith<$Res> {
  _$AssetsStateCopyWithImpl(this._self, this._then);

  final AssetsState _self;
  final $Res Function(AssetsState) _then;

/// Create a copy of AssetsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? loading = null,Object? error = freezed,Object? searchQuery = null,}) {
  return _then(AssetsState(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<Asset>,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AssetsState].
extension AssetsStatePatterns on AssetsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AssetsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AssetsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AssetsState value)  $default,){
final _that = this;
switch (_that) {
case _AssetsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AssetsState value)?  $default,){
final _that = this;
switch (_that) {
case _AssetsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Asset> items,  bool loading,  String? error,  String searchQuery)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AssetsState() when $default != null:
return $default(_that.items,_that.loading,_that.error,_that.searchQuery);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Asset> items,  bool loading,  String? error,  String searchQuery)  $default,) {final _that = this;
switch (_that) {
case _AssetsState():
return $default(_that.items,_that.loading,_that.error,_that.searchQuery);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Asset> items,  bool loading,  String? error,  String searchQuery)?  $default,) {final _that = this;
switch (_that) {
case _AssetsState() when $default != null:
return $default(_that.items,_that.loading,_that.error,_that.searchQuery);case _:
  return null;

}
}

}

/// @nodoc


class _AssetsState extends AssetsState {
  const _AssetsState({ List<Asset> items = const <Asset>[], this.loading = true, this.error, this.searchQuery = ''}): _items = items,super._();
  

 final  List<Asset> _items;
@override@JsonKey() List<Asset> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override@JsonKey() final  bool loading;
@override final  String? error;
@override@JsonKey() final  String searchQuery;

/// Create a copy of AssetsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AssetsStateCopyWith<_AssetsState> get copyWith => __$AssetsStateCopyWithImpl<_AssetsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AssetsState&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.error, error) || other.error == error)&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),loading,error,searchQuery);
}

@override
String toString() {
    return 'AssetsState(items: $items, loading: $loading, error: $error, searchQuery: $searchQuery)';
}


}

/// @nodoc
abstract mixin class _$AssetsStateCopyWith<$Res> implements $AssetsStateCopyWith<$Res> {
  factory _$AssetsStateCopyWith(_AssetsState value, $Res Function(_AssetsState) _then) = __$AssetsStateCopyWithImpl;
@override @useResult
$Res call({
 List<Asset> items, bool loading, String? error, String searchQuery
});




}
/// @nodoc
class __$AssetsStateCopyWithImpl<$Res>
    implements _$AssetsStateCopyWith<$Res> {
  __$AssetsStateCopyWithImpl(this._self, this._then);

  final _AssetsState _self;
  final $Res Function(_AssetsState) _then;

/// Create a copy of AssetsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? loading = null,Object? error = freezed,Object? searchQuery = null,}) {
  return _then(_AssetsState(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<Asset>,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
