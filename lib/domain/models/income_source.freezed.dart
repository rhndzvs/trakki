// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'income_source.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$IncomeSource {

 String get id; String get name; PayModel get payModel;/// Amount per payday for [PayModel.fixed] (paid `paydays.timesPaid` times
/// a period), daily rate for [PayModel.perDay].
 Money get amount; bool get archived;/// The first period (`YYYY-MM`) the source earns in.
 String get startsInPeriod;/// The last period it earns in. Set when archived, null while active.
 String? get endsInPeriod; Paydays get paydays;/// Where the pay goes when it is received. Null means not chosen.
 String? get accountId;/// The first day the app may ask about: when the paydays were set or
/// changed, or the source was restored. Null without paydays.
 DateTime? get paydaysFrom;
/// Create a copy of IncomeSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IncomeSourceCopyWith<IncomeSource> get copyWith => _$IncomeSourceCopyWithImpl<IncomeSource>(this as IncomeSource, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as IncomeSource;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IncomeSource&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.payModel, _this.payModel) || other.payModel == _this.payModel)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.archived, _this.archived) || other.archived == _this.archived)&&(identical(other.startsInPeriod, _this.startsInPeriod) || other.startsInPeriod == _this.startsInPeriod)&&(identical(other.endsInPeriod, _this.endsInPeriod) || other.endsInPeriod == _this.endsInPeriod)&&(identical(other.paydays, _this.paydays) || other.paydays == _this.paydays)&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.paydaysFrom, _this.paydaysFrom) || other.paydaysFrom == _this.paydaysFrom));
}


@override
int get hashCode {
  final _this = this as IncomeSource;
  return Object.hash(runtimeType,_this.id,_this.name,_this.payModel,_this.amount,_this.archived,_this.startsInPeriod,_this.endsInPeriod,_this.paydays,_this.accountId,_this.paydaysFrom);
}

@override
String toString() {
  final _this = this as IncomeSource;
  return 'IncomeSource(id: ${_this.id}, name: ${_this.name}, payModel: ${_this.payModel}, amount: ${_this.amount}, archived: ${_this.archived}, startsInPeriod: ${_this.startsInPeriod}, endsInPeriod: ${_this.endsInPeriod}, paydays: ${_this.paydays}, accountId: ${_this.accountId}, paydaysFrom: ${_this.paydaysFrom})';
}


}

/// @nodoc
abstract mixin class $IncomeSourceCopyWith<$Res>  {
  factory $IncomeSourceCopyWith(IncomeSource value, $Res Function(IncomeSource) _then) = _$IncomeSourceCopyWithImpl;
@useResult
$Res call({
 String id, String name, PayModel payModel, Money amount, bool archived, String startsInPeriod, String? endsInPeriod, Paydays paydays, String? accountId, DateTime? paydaysFrom
});




}
/// @nodoc
class _$IncomeSourceCopyWithImpl<$Res>
    implements $IncomeSourceCopyWith<$Res> {
  _$IncomeSourceCopyWithImpl(this._self, this._then);

  final IncomeSource _self;
  final $Res Function(IncomeSource) _then;

/// Create a copy of IncomeSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? payModel = null,Object? amount = null,Object? archived = null,Object? startsInPeriod = null,Object? endsInPeriod = freezed,Object? paydays = null,Object? accountId = freezed,Object? paydaysFrom = freezed,}) {
  return _then(IncomeSource(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,payModel: null == payModel ? _self.payModel : payModel // ignore: cast_nullable_to_non_nullable
as PayModel,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Money,archived: null == archived ? _self.archived : archived // ignore: cast_nullable_to_non_nullable
as bool,startsInPeriod: null == startsInPeriod ? _self.startsInPeriod : startsInPeriod // ignore: cast_nullable_to_non_nullable
as String,endsInPeriod: freezed == endsInPeriod ? _self.endsInPeriod : endsInPeriod // ignore: cast_nullable_to_non_nullable
as String?,paydays: null == paydays ? _self.paydays : paydays // ignore: cast_nullable_to_non_nullable
as Paydays,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String?,paydaysFrom: freezed == paydaysFrom ? _self.paydaysFrom : paydaysFrom // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [IncomeSource].
extension IncomeSourcePatterns on IncomeSource {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IncomeSource value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IncomeSource() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IncomeSource value)  $default,){
final _that = this;
switch (_that) {
case _IncomeSource():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IncomeSource value)?  $default,){
final _that = this;
switch (_that) {
case _IncomeSource() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  PayModel payModel,  Money amount,  bool archived,  String startsInPeriod,  String? endsInPeriod,  Paydays paydays,  String? accountId,  DateTime? paydaysFrom)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IncomeSource() when $default != null:
return $default(_that.id,_that.name,_that.payModel,_that.amount,_that.archived,_that.startsInPeriod,_that.endsInPeriod,_that.paydays,_that.accountId,_that.paydaysFrom);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  PayModel payModel,  Money amount,  bool archived,  String startsInPeriod,  String? endsInPeriod,  Paydays paydays,  String? accountId,  DateTime? paydaysFrom)  $default,) {final _that = this;
switch (_that) {
case _IncomeSource():
return $default(_that.id,_that.name,_that.payModel,_that.amount,_that.archived,_that.startsInPeriod,_that.endsInPeriod,_that.paydays,_that.accountId,_that.paydaysFrom);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  PayModel payModel,  Money amount,  bool archived,  String startsInPeriod,  String? endsInPeriod,  Paydays paydays,  String? accountId,  DateTime? paydaysFrom)?  $default,) {final _that = this;
switch (_that) {
case _IncomeSource() when $default != null:
return $default(_that.id,_that.name,_that.payModel,_that.amount,_that.archived,_that.startsInPeriod,_that.endsInPeriod,_that.paydays,_that.accountId,_that.paydaysFrom);case _:
  return null;

}
}

}

/// @nodoc


class _IncomeSource extends IncomeSource {
  const _IncomeSource({required this.id, required this.name, required this.payModel, required this.amount, required this.archived, required this.startsInPeriod, this.endsInPeriod, this.paydays = Paydays.none, this.accountId, this.paydaysFrom}): super._();
  

@override final  String id;
@override final  String name;
@override final  PayModel payModel;
/// Amount per payday for [PayModel.fixed] (paid `paydays.timesPaid` times
/// a period), daily rate for [PayModel.perDay].
@override final  Money amount;
@override final  bool archived;
/// The first period (`YYYY-MM`) the source earns in.
@override final  String startsInPeriod;
/// The last period it earns in. Set when archived, null while active.
@override final  String? endsInPeriod;
@override@JsonKey() final  Paydays paydays;
/// Where the pay goes when it is received. Null means not chosen.
@override final  String? accountId;
/// The first day the app may ask about: when the paydays were set or
/// changed, or the source was restored. Null without paydays.
@override final  DateTime? paydaysFrom;

/// Create a copy of IncomeSource
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IncomeSourceCopyWith<_IncomeSource> get copyWith => __$IncomeSourceCopyWithImpl<_IncomeSource>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _IncomeSource&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.payModel, payModel) || other.payModel == payModel)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.archived, archived) || other.archived == archived)&&(identical(other.startsInPeriod, startsInPeriod) || other.startsInPeriod == startsInPeriod)&&(identical(other.endsInPeriod, endsInPeriod) || other.endsInPeriod == endsInPeriod)&&(identical(other.paydays, paydays) || other.paydays == paydays)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.paydaysFrom, paydaysFrom) || other.paydaysFrom == paydaysFrom));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,payModel,amount,archived,startsInPeriod,endsInPeriod,paydays,accountId,paydaysFrom);
}

@override
String toString() {
    return 'IncomeSource(id: $id, name: $name, payModel: $payModel, amount: $amount, archived: $archived, startsInPeriod: $startsInPeriod, endsInPeriod: $endsInPeriod, paydays: $paydays, accountId: $accountId, paydaysFrom: $paydaysFrom)';
}


}

/// @nodoc
abstract mixin class _$IncomeSourceCopyWith<$Res> implements $IncomeSourceCopyWith<$Res> {
  factory _$IncomeSourceCopyWith(_IncomeSource value, $Res Function(_IncomeSource) _then) = __$IncomeSourceCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, PayModel payModel, Money amount, bool archived, String startsInPeriod, String? endsInPeriod, Paydays paydays, String? accountId, DateTime? paydaysFrom
});




}
/// @nodoc
class __$IncomeSourceCopyWithImpl<$Res>
    implements _$IncomeSourceCopyWith<$Res> {
  __$IncomeSourceCopyWithImpl(this._self, this._then);

  final _IncomeSource _self;
  final $Res Function(_IncomeSource) _then;

/// Create a copy of IncomeSource
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? payModel = null,Object? amount = null,Object? archived = null,Object? startsInPeriod = null,Object? endsInPeriod = freezed,Object? paydays = null,Object? accountId = freezed,Object? paydaysFrom = freezed,}) {
  return _then(_IncomeSource(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,payModel: null == payModel ? _self.payModel : payModel // ignore: cast_nullable_to_non_nullable
as PayModel,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Money,archived: null == archived ? _self.archived : archived // ignore: cast_nullable_to_non_nullable
as bool,startsInPeriod: null == startsInPeriod ? _self.startsInPeriod : startsInPeriod // ignore: cast_nullable_to_non_nullable
as String,endsInPeriod: freezed == endsInPeriod ? _self.endsInPeriod : endsInPeriod // ignore: cast_nullable_to_non_nullable
as String?,paydays: null == paydays ? _self.paydays : paydays // ignore: cast_nullable_to_non_nullable
as Paydays,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String?,paydaysFrom: freezed == paydaysFrom ? _self.paydaysFrom : paydaysFrom // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
