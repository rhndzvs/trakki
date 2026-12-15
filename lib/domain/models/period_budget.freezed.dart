// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'period_budget.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PeriodBudget {

 String get id; String get periodKey; bool get addUnallocatedToSavings;
/// Create a copy of PeriodBudget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PeriodBudgetCopyWith<PeriodBudget> get copyWith => _$PeriodBudgetCopyWithImpl<PeriodBudget>(this as PeriodBudget, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PeriodBudget;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PeriodBudget&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.periodKey, _this.periodKey) || other.periodKey == _this.periodKey)&&(identical(other.addUnallocatedToSavings, _this.addUnallocatedToSavings) || other.addUnallocatedToSavings == _this.addUnallocatedToSavings));
}


@override
int get hashCode {
  final _this = this as PeriodBudget;
  return Object.hash(runtimeType,_this.id,_this.periodKey,_this.addUnallocatedToSavings);
}

@override
String toString() {
  final _this = this as PeriodBudget;
  return 'PeriodBudget(id: ${_this.id}, periodKey: ${_this.periodKey}, addUnallocatedToSavings: ${_this.addUnallocatedToSavings})';
}


}

/// @nodoc
abstract mixin class $PeriodBudgetCopyWith<$Res>  {
  factory $PeriodBudgetCopyWith(PeriodBudget value, $Res Function(PeriodBudget) _then) = _$PeriodBudgetCopyWithImpl;
@useResult
$Res call({
 String id, String periodKey, bool addUnallocatedToSavings
});




}
/// @nodoc
class _$PeriodBudgetCopyWithImpl<$Res>
    implements $PeriodBudgetCopyWith<$Res> {
  _$PeriodBudgetCopyWithImpl(this._self, this._then);

  final PeriodBudget _self;
  final $Res Function(PeriodBudget) _then;

/// Create a copy of PeriodBudget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? periodKey = null,Object? addUnallocatedToSavings = null,}) {
  return _then(PeriodBudget(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,periodKey: null == periodKey ? _self.periodKey : periodKey // ignore: cast_nullable_to_non_nullable
as String,addUnallocatedToSavings: null == addUnallocatedToSavings ? _self.addUnallocatedToSavings : addUnallocatedToSavings // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PeriodBudget].
extension PeriodBudgetPatterns on PeriodBudget {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PeriodBudget value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PeriodBudget() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PeriodBudget value)  $default,){
final _that = this;
switch (_that) {
case _PeriodBudget():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PeriodBudget value)?  $default,){
final _that = this;
switch (_that) {
case _PeriodBudget() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String periodKey,  bool addUnallocatedToSavings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PeriodBudget() when $default != null:
return $default(_that.id,_that.periodKey,_that.addUnallocatedToSavings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String periodKey,  bool addUnallocatedToSavings)  $default,) {final _that = this;
switch (_that) {
case _PeriodBudget():
return $default(_that.id,_that.periodKey,_that.addUnallocatedToSavings);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String periodKey,  bool addUnallocatedToSavings)?  $default,) {final _that = this;
switch (_that) {
case _PeriodBudget() when $default != null:
return $default(_that.id,_that.periodKey,_that.addUnallocatedToSavings);case _:
  return null;

}
}

}

/// @nodoc


class _PeriodBudget implements PeriodBudget {
  const _PeriodBudget({required this.id, required this.periodKey, required this.addUnallocatedToSavings});
  

@override final  String id;
@override final  String periodKey;
@override final  bool addUnallocatedToSavings;

/// Create a copy of PeriodBudget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PeriodBudgetCopyWith<_PeriodBudget> get copyWith => __$PeriodBudgetCopyWithImpl<_PeriodBudget>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PeriodBudget&&(identical(other.id, id) || other.id == id)&&(identical(other.periodKey, periodKey) || other.periodKey == periodKey)&&(identical(other.addUnallocatedToSavings, addUnallocatedToSavings) || other.addUnallocatedToSavings == addUnallocatedToSavings));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,periodKey,addUnallocatedToSavings);
}

@override
String toString() {
    return 'PeriodBudget(id: $id, periodKey: $periodKey, addUnallocatedToSavings: $addUnallocatedToSavings)';
}


}

/// @nodoc
abstract mixin class _$PeriodBudgetCopyWith<$Res> implements $PeriodBudgetCopyWith<$Res> {
  factory _$PeriodBudgetCopyWith(_PeriodBudget value, $Res Function(_PeriodBudget) _then) = __$PeriodBudgetCopyWithImpl;
@override @useResult
$Res call({
 String id, String periodKey, bool addUnallocatedToSavings
});




}
/// @nodoc
class __$PeriodBudgetCopyWithImpl<$Res>
    implements _$PeriodBudgetCopyWith<$Res> {
  __$PeriodBudgetCopyWithImpl(this._self, this._then);

  final _PeriodBudget _self;
  final $Res Function(_PeriodBudget) _then;

/// Create a copy of PeriodBudget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? periodKey = null,Object? addUnallocatedToSavings = null,}) {
  return _then(_PeriodBudget(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,periodKey: null == periodKey ? _self.periodKey : periodKey // ignore: cast_nullable_to_non_nullable
as String,addUnallocatedToSavings: null == addUnallocatedToSavings ? _self.addUnallocatedToSavings : addUnallocatedToSavings // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
