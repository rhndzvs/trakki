// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'allocation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Allocation {

 String get id; String get periodKey; String get categoryId; AllocationMode get mode;/// Basis points if [mode] is percent, centavos if fixed.
 int get value;/// Quantity for rate × quantity categories, for example onsite days.
 int? get units;/// This period's price per unit, for rate × quantity categories only.
/// The category's own rate is just the default for new allocations.
 Money? get unitRate;
/// Create a copy of Allocation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AllocationCopyWith<Allocation> get copyWith => _$AllocationCopyWithImpl<Allocation>(this as Allocation, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Allocation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Allocation&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.periodKey, _this.periodKey) || other.periodKey == _this.periodKey)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.units, _this.units) || other.units == _this.units)&&(identical(other.unitRate, _this.unitRate) || other.unitRate == _this.unitRate));
}


@override
int get hashCode {
  final _this = this as Allocation;
  return Object.hash(runtimeType,_this.id,_this.periodKey,_this.categoryId,_this.mode,_this.value,_this.units,_this.unitRate);
}

@override
String toString() {
  final _this = this as Allocation;
  return 'Allocation(id: ${_this.id}, periodKey: ${_this.periodKey}, categoryId: ${_this.categoryId}, mode: ${_this.mode}, value: ${_this.value}, units: ${_this.units}, unitRate: ${_this.unitRate})';
}


}

/// @nodoc
abstract mixin class $AllocationCopyWith<$Res>  {
  factory $AllocationCopyWith(Allocation value, $Res Function(Allocation) _then) = _$AllocationCopyWithImpl;
@useResult
$Res call({
 String id, String periodKey, String categoryId, AllocationMode mode, int value, int? units, Money? unitRate
});




}
/// @nodoc
class _$AllocationCopyWithImpl<$Res>
    implements $AllocationCopyWith<$Res> {
  _$AllocationCopyWithImpl(this._self, this._then);

  final Allocation _self;
  final $Res Function(Allocation) _then;

/// Create a copy of Allocation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? periodKey = null,Object? categoryId = null,Object? mode = null,Object? value = null,Object? units = freezed,Object? unitRate = freezed,}) {
  return _then(Allocation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,periodKey: null == periodKey ? _self.periodKey : periodKey // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AllocationMode,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as int,units: freezed == units ? _self.units : units // ignore: cast_nullable_to_non_nullable
as int?,unitRate: freezed == unitRate ? _self.unitRate : unitRate // ignore: cast_nullable_to_non_nullable
as Money?,
  ));
}

}


/// Adds pattern-matching-related methods to [Allocation].
extension AllocationPatterns on Allocation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Allocation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Allocation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Allocation value)  $default,){
final _that = this;
switch (_that) {
case _Allocation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Allocation value)?  $default,){
final _that = this;
switch (_that) {
case _Allocation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String periodKey,  String categoryId,  AllocationMode mode,  int value,  int? units,  Money? unitRate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Allocation() when $default != null:
return $default(_that.id,_that.periodKey,_that.categoryId,_that.mode,_that.value,_that.units,_that.unitRate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String periodKey,  String categoryId,  AllocationMode mode,  int value,  int? units,  Money? unitRate)  $default,) {final _that = this;
switch (_that) {
case _Allocation():
return $default(_that.id,_that.periodKey,_that.categoryId,_that.mode,_that.value,_that.units,_that.unitRate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String periodKey,  String categoryId,  AllocationMode mode,  int value,  int? units,  Money? unitRate)?  $default,) {final _that = this;
switch (_that) {
case _Allocation() when $default != null:
return $default(_that.id,_that.periodKey,_that.categoryId,_that.mode,_that.value,_that.units,_that.unitRate);case _:
  return null;

}
}

}

/// @nodoc


class _Allocation extends Allocation {
  const _Allocation({required this.id, required this.periodKey, required this.categoryId, required this.mode, required this.value, this.units, this.unitRate}): super._();
  

@override final  String id;
@override final  String periodKey;
@override final  String categoryId;
@override final  AllocationMode mode;
/// Basis points if [mode] is percent, centavos if fixed.
@override final  int value;
/// Quantity for rate × quantity categories, for example onsite days.
@override final  int? units;
/// This period's price per unit, for rate × quantity categories only.
/// The category's own rate is just the default for new allocations.
@override final  Money? unitRate;

/// Create a copy of Allocation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AllocationCopyWith<_Allocation> get copyWith => __$AllocationCopyWithImpl<_Allocation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Allocation&&(identical(other.id, id) || other.id == id)&&(identical(other.periodKey, periodKey) || other.periodKey == periodKey)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.value, value) || other.value == value)&&(identical(other.units, units) || other.units == units)&&(identical(other.unitRate, unitRate) || other.unitRate == unitRate));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,periodKey,categoryId,mode,value,units,unitRate);
}

@override
String toString() {
    return 'Allocation(id: $id, periodKey: $periodKey, categoryId: $categoryId, mode: $mode, value: $value, units: $units, unitRate: $unitRate)';
}


}

/// @nodoc
abstract mixin class _$AllocationCopyWith<$Res> implements $AllocationCopyWith<$Res> {
  factory _$AllocationCopyWith(_Allocation value, $Res Function(_Allocation) _then) = __$AllocationCopyWithImpl;
@override @useResult
$Res call({
 String id, String periodKey, String categoryId, AllocationMode mode, int value, int? units, Money? unitRate
});




}
/// @nodoc
class __$AllocationCopyWithImpl<$Res>
    implements _$AllocationCopyWith<$Res> {
  __$AllocationCopyWithImpl(this._self, this._then);

  final _Allocation _self;
  final $Res Function(_Allocation) _then;

/// Create a copy of Allocation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? periodKey = null,Object? categoryId = null,Object? mode = null,Object? value = null,Object? units = freezed,Object? unitRate = freezed,}) {
  return _then(_Allocation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,periodKey: null == periodKey ? _self.periodKey : periodKey // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AllocationMode,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as int,units: freezed == units ? _self.units : units // ignore: cast_nullable_to_non_nullable
as int?,unitRate: freezed == unitRate ? _self.unitRate : unitRate // ignore: cast_nullable_to_non_nullable
as Money?,
  ));
}


}

// dart format on
