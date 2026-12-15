// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'budget_period.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BudgetPeriod {

 String get key; DateTime get start; DateTime get end; int get startDay;
/// Create a copy of BudgetPeriod
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BudgetPeriodCopyWith<BudgetPeriod> get copyWith => _$BudgetPeriodCopyWithImpl<BudgetPeriod>(this as BudgetPeriod, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BudgetPeriod;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BudgetPeriod&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end)&&(identical(other.startDay, _this.startDay) || other.startDay == _this.startDay));
}


@override
int get hashCode {
  final _this = this as BudgetPeriod;
  return Object.hash(runtimeType,_this.key,_this.start,_this.end,_this.startDay);
}

@override
String toString() {
  final _this = this as BudgetPeriod;
  return 'BudgetPeriod(key: ${_this.key}, start: ${_this.start}, end: ${_this.end}, startDay: ${_this.startDay})';
}


}

/// @nodoc
abstract mixin class $BudgetPeriodCopyWith<$Res>  {
  factory $BudgetPeriodCopyWith(BudgetPeriod value, $Res Function(BudgetPeriod) _then) = _$BudgetPeriodCopyWithImpl;
@useResult
$Res call({
 String key, DateTime start, DateTime end, int startDay
});




}
/// @nodoc
class _$BudgetPeriodCopyWithImpl<$Res>
    implements $BudgetPeriodCopyWith<$Res> {
  _$BudgetPeriodCopyWithImpl(this._self, this._then);

  final BudgetPeriod _self;
  final $Res Function(BudgetPeriod) _then;

/// Create a copy of BudgetPeriod
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? start = null,Object? end = null,Object? startDay = null,}) {
  return _then(BudgetPeriod(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,startDay: null == startDay ? _self.startDay : startDay // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [BudgetPeriod].
extension BudgetPeriodPatterns on BudgetPeriod {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BudgetPeriod value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BudgetPeriod() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BudgetPeriod value)  $default,){
final _that = this;
switch (_that) {
case _BudgetPeriod():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BudgetPeriod value)?  $default,){
final _that = this;
switch (_that) {
case _BudgetPeriod() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  DateTime start,  DateTime end,  int startDay)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BudgetPeriod() when $default != null:
return $default(_that.key,_that.start,_that.end,_that.startDay);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  DateTime start,  DateTime end,  int startDay)  $default,) {final _that = this;
switch (_that) {
case _BudgetPeriod():
return $default(_that.key,_that.start,_that.end,_that.startDay);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  DateTime start,  DateTime end,  int startDay)?  $default,) {final _that = this;
switch (_that) {
case _BudgetPeriod() when $default != null:
return $default(_that.key,_that.start,_that.end,_that.startDay);case _:
  return null;

}
}

}

/// @nodoc


class _BudgetPeriod extends BudgetPeriod {
  const _BudgetPeriod({required this.key, required this.start, required this.end, required this.startDay}): super._();
  

@override final  String key;
@override final  DateTime start;
@override final  DateTime end;
@override final  int startDay;

/// Create a copy of BudgetPeriod
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BudgetPeriodCopyWith<_BudgetPeriod> get copyWith => __$BudgetPeriodCopyWithImpl<_BudgetPeriod>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BudgetPeriod&&(identical(other.key, key) || other.key == key)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.startDay, startDay) || other.startDay == startDay));
}


@override
int get hashCode {
    return Object.hash(runtimeType,key,start,end,startDay);
}

@override
String toString() {
    return 'BudgetPeriod(key: $key, start: $start, end: $end, startDay: $startDay)';
}


}

/// @nodoc
abstract mixin class _$BudgetPeriodCopyWith<$Res> implements $BudgetPeriodCopyWith<$Res> {
  factory _$BudgetPeriodCopyWith(_BudgetPeriod value, $Res Function(_BudgetPeriod) _then) = __$BudgetPeriodCopyWithImpl;
@override @useResult
$Res call({
 String key, DateTime start, DateTime end, int startDay
});




}
/// @nodoc
class __$BudgetPeriodCopyWithImpl<$Res>
    implements _$BudgetPeriodCopyWith<$Res> {
  __$BudgetPeriodCopyWithImpl(this._self, this._then);

  final _BudgetPeriod _self;
  final $Res Function(_BudgetPeriod) _then;

/// Create a copy of BudgetPeriod
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? start = null,Object? end = null,Object? startDay = null,}) {
  return _then(_BudgetPeriod(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,startDay: null == startDay ? _self.startDay : startDay // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
