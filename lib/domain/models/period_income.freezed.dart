// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'period_income.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PeriodIncome {

 String get id; String get periodKey; String get incomeSourceId;/// The fixed amount for each payday, or the daily rate for per-day
/// sources.
 Money get amount;/// How many times a fixed [amount] is paid in this period: 1 or 2. A
/// snapshot, like [amount]. Not used for per-day sources.
 int get timesPaid;/// Workdays for per-day sources. Null for fixed sources, or not entered
/// yet.
 int? get units;
/// Create a copy of PeriodIncome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PeriodIncomeCopyWith<PeriodIncome> get copyWith => _$PeriodIncomeCopyWithImpl<PeriodIncome>(this as PeriodIncome, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PeriodIncome;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PeriodIncome&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.periodKey, _this.periodKey) || other.periodKey == _this.periodKey)&&(identical(other.incomeSourceId, _this.incomeSourceId) || other.incomeSourceId == _this.incomeSourceId)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.timesPaid, _this.timesPaid) || other.timesPaid == _this.timesPaid)&&(identical(other.units, _this.units) || other.units == _this.units));
}


@override
int get hashCode {
  final _this = this as PeriodIncome;
  return Object.hash(runtimeType,_this.id,_this.periodKey,_this.incomeSourceId,_this.amount,_this.timesPaid,_this.units);
}

@override
String toString() {
  final _this = this as PeriodIncome;
  return 'PeriodIncome(id: ${_this.id}, periodKey: ${_this.periodKey}, incomeSourceId: ${_this.incomeSourceId}, amount: ${_this.amount}, timesPaid: ${_this.timesPaid}, units: ${_this.units})';
}


}

/// @nodoc
abstract mixin class $PeriodIncomeCopyWith<$Res>  {
  factory $PeriodIncomeCopyWith(PeriodIncome value, $Res Function(PeriodIncome) _then) = _$PeriodIncomeCopyWithImpl;
@useResult
$Res call({
 String id, String periodKey, String incomeSourceId, Money amount, int timesPaid, int? units
});




}
/// @nodoc
class _$PeriodIncomeCopyWithImpl<$Res>
    implements $PeriodIncomeCopyWith<$Res> {
  _$PeriodIncomeCopyWithImpl(this._self, this._then);

  final PeriodIncome _self;
  final $Res Function(PeriodIncome) _then;

/// Create a copy of PeriodIncome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? periodKey = null,Object? incomeSourceId = null,Object? amount = null,Object? timesPaid = null,Object? units = freezed,}) {
  return _then(PeriodIncome(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,periodKey: null == periodKey ? _self.periodKey : periodKey // ignore: cast_nullable_to_non_nullable
as String,incomeSourceId: null == incomeSourceId ? _self.incomeSourceId : incomeSourceId // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Money,timesPaid: null == timesPaid ? _self.timesPaid : timesPaid // ignore: cast_nullable_to_non_nullable
as int,units: freezed == units ? _self.units : units // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [PeriodIncome].
extension PeriodIncomePatterns on PeriodIncome {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PeriodIncome value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PeriodIncome() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PeriodIncome value)  $default,){
final _that = this;
switch (_that) {
case _PeriodIncome():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PeriodIncome value)?  $default,){
final _that = this;
switch (_that) {
case _PeriodIncome() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String periodKey,  String incomeSourceId,  Money amount,  int timesPaid,  int? units)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PeriodIncome() when $default != null:
return $default(_that.id,_that.periodKey,_that.incomeSourceId,_that.amount,_that.timesPaid,_that.units);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String periodKey,  String incomeSourceId,  Money amount,  int timesPaid,  int? units)  $default,) {final _that = this;
switch (_that) {
case _PeriodIncome():
return $default(_that.id,_that.periodKey,_that.incomeSourceId,_that.amount,_that.timesPaid,_that.units);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String periodKey,  String incomeSourceId,  Money amount,  int timesPaid,  int? units)?  $default,) {final _that = this;
switch (_that) {
case _PeriodIncome() when $default != null:
return $default(_that.id,_that.periodKey,_that.incomeSourceId,_that.amount,_that.timesPaid,_that.units);case _:
  return null;

}
}

}

/// @nodoc


class _PeriodIncome implements PeriodIncome {
  const _PeriodIncome({required this.id, required this.periodKey, required this.incomeSourceId, required this.amount, this.timesPaid = 1, this.units});
  

@override final  String id;
@override final  String periodKey;
@override final  String incomeSourceId;
/// The fixed amount for each payday, or the daily rate for per-day
/// sources.
@override final  Money amount;
/// How many times a fixed [amount] is paid in this period: 1 or 2. A
/// snapshot, like [amount]. Not used for per-day sources.
@override@JsonKey() final  int timesPaid;
/// Workdays for per-day sources. Null for fixed sources, or not entered
/// yet.
@override final  int? units;

/// Create a copy of PeriodIncome
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PeriodIncomeCopyWith<_PeriodIncome> get copyWith => __$PeriodIncomeCopyWithImpl<_PeriodIncome>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PeriodIncome&&(identical(other.id, id) || other.id == id)&&(identical(other.periodKey, periodKey) || other.periodKey == periodKey)&&(identical(other.incomeSourceId, incomeSourceId) || other.incomeSourceId == incomeSourceId)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.timesPaid, timesPaid) || other.timesPaid == timesPaid)&&(identical(other.units, units) || other.units == units));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,periodKey,incomeSourceId,amount,timesPaid,units);
}

@override
String toString() {
    return 'PeriodIncome(id: $id, periodKey: $periodKey, incomeSourceId: $incomeSourceId, amount: $amount, timesPaid: $timesPaid, units: $units)';
}


}

/// @nodoc
abstract mixin class _$PeriodIncomeCopyWith<$Res> implements $PeriodIncomeCopyWith<$Res> {
  factory _$PeriodIncomeCopyWith(_PeriodIncome value, $Res Function(_PeriodIncome) _then) = __$PeriodIncomeCopyWithImpl;
@override @useResult
$Res call({
 String id, String periodKey, String incomeSourceId, Money amount, int timesPaid, int? units
});




}
/// @nodoc
class __$PeriodIncomeCopyWithImpl<$Res>
    implements _$PeriodIncomeCopyWith<$Res> {
  __$PeriodIncomeCopyWithImpl(this._self, this._then);

  final _PeriodIncome _self;
  final $Res Function(_PeriodIncome) _then;

/// Create a copy of PeriodIncome
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? periodKey = null,Object? incomeSourceId = null,Object? amount = null,Object? timesPaid = null,Object? units = freezed,}) {
  return _then(_PeriodIncome(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,periodKey: null == periodKey ? _self.periodKey : periodKey // ignore: cast_nullable_to_non_nullable
as String,incomeSourceId: null == incomeSourceId ? _self.incomeSourceId : incomeSourceId // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Money,timesPaid: null == timesPaid ? _self.timesPaid : timesPaid // ignore: cast_nullable_to_non_nullable
as int,units: freezed == units ? _self.units : units // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
