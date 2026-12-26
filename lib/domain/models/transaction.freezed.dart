// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transaction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Transaction {

 String get id; TransactionType get type;/// Always positive. [type] gives the direction.
 Money get amount;/// Calendar day only (`DateTime.utc(y, m, d)`). Decides the period.
 DateTime get occurredOn;/// Required for expenses, null for income.
 String? get categoryId;/// Set only on received pay (see [isPay]).
 String? get incomeSourceId;/// The payday this received pay settles. Null for pay from a source
/// with no set date, and for everything else.
 DateTime? get payday;/// The account an expense is paid from or income goes to. Null means it
/// moves no account. Always null for savings deposits.
 String? get accountId; String? get note;/// When it was saved. Orders the entries of one day in Activity.
 DateTime? get loggedAt;
/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionCopyWith<Transaction> get copyWith => _$TransactionCopyWithImpl<Transaction>(this as Transaction, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Transaction;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Transaction&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.occurredOn, _this.occurredOn) || other.occurredOn == _this.occurredOn)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.incomeSourceId, _this.incomeSourceId) || other.incomeSourceId == _this.incomeSourceId)&&(identical(other.payday, _this.payday) || other.payday == _this.payday)&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.loggedAt, _this.loggedAt) || other.loggedAt == _this.loggedAt));
}


@override
int get hashCode {
  final _this = this as Transaction;
  return Object.hash(runtimeType,_this.id,_this.type,_this.amount,_this.occurredOn,_this.categoryId,_this.incomeSourceId,_this.payday,_this.accountId,_this.note,_this.loggedAt);
}

@override
String toString() {
  final _this = this as Transaction;
  return 'Transaction(id: ${_this.id}, type: ${_this.type}, amount: ${_this.amount}, occurredOn: ${_this.occurredOn}, categoryId: ${_this.categoryId}, incomeSourceId: ${_this.incomeSourceId}, payday: ${_this.payday}, accountId: ${_this.accountId}, note: ${_this.note}, loggedAt: ${_this.loggedAt})';
}


}

/// @nodoc
abstract mixin class $TransactionCopyWith<$Res>  {
  factory $TransactionCopyWith(Transaction value, $Res Function(Transaction) _then) = _$TransactionCopyWithImpl;
@useResult
$Res call({
 String id, TransactionType type, Money amount, DateTime occurredOn, String? categoryId, String? incomeSourceId, DateTime? payday, String? accountId, String? note, DateTime? loggedAt
});




}
/// @nodoc
class _$TransactionCopyWithImpl<$Res>
    implements $TransactionCopyWith<$Res> {
  _$TransactionCopyWithImpl(this._self, this._then);

  final Transaction _self;
  final $Res Function(Transaction) _then;

/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? amount = null,Object? occurredOn = null,Object? categoryId = freezed,Object? incomeSourceId = freezed,Object? payday = freezed,Object? accountId = freezed,Object? note = freezed,Object? loggedAt = freezed,}) {
  return _then(Transaction(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransactionType,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Money,occurredOn: null == occurredOn ? _self.occurredOn : occurredOn // ignore: cast_nullable_to_non_nullable
as DateTime,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,incomeSourceId: freezed == incomeSourceId ? _self.incomeSourceId : incomeSourceId // ignore: cast_nullable_to_non_nullable
as String?,payday: freezed == payday ? _self.payday : payday // ignore: cast_nullable_to_non_nullable
as DateTime?,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,loggedAt: freezed == loggedAt ? _self.loggedAt : loggedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Transaction].
extension TransactionPatterns on Transaction {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Transaction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Transaction() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Transaction value)  $default,){
final _that = this;
switch (_that) {
case _Transaction():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Transaction value)?  $default,){
final _that = this;
switch (_that) {
case _Transaction() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  TransactionType type,  Money amount,  DateTime occurredOn,  String? categoryId,  String? incomeSourceId,  DateTime? payday,  String? accountId,  String? note,  DateTime? loggedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Transaction() when $default != null:
return $default(_that.id,_that.type,_that.amount,_that.occurredOn,_that.categoryId,_that.incomeSourceId,_that.payday,_that.accountId,_that.note,_that.loggedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  TransactionType type,  Money amount,  DateTime occurredOn,  String? categoryId,  String? incomeSourceId,  DateTime? payday,  String? accountId,  String? note,  DateTime? loggedAt)  $default,) {final _that = this;
switch (_that) {
case _Transaction():
return $default(_that.id,_that.type,_that.amount,_that.occurredOn,_that.categoryId,_that.incomeSourceId,_that.payday,_that.accountId,_that.note,_that.loggedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  TransactionType type,  Money amount,  DateTime occurredOn,  String? categoryId,  String? incomeSourceId,  DateTime? payday,  String? accountId,  String? note,  DateTime? loggedAt)?  $default,) {final _that = this;
switch (_that) {
case _Transaction() when $default != null:
return $default(_that.id,_that.type,_that.amount,_that.occurredOn,_that.categoryId,_that.incomeSourceId,_that.payday,_that.accountId,_that.note,_that.loggedAt);case _:
  return null;

}
}

}

/// @nodoc


class _Transaction extends Transaction {
  const _Transaction({required this.id, required this.type, required this.amount, required this.occurredOn, this.categoryId, this.incomeSourceId, this.payday, this.accountId, this.note, this.loggedAt}): super._();
  

@override final  String id;
@override final  TransactionType type;
/// Always positive. [type] gives the direction.
@override final  Money amount;
/// Calendar day only (`DateTime.utc(y, m, d)`). Decides the period.
@override final  DateTime occurredOn;
/// Required for expenses, null for income.
@override final  String? categoryId;
/// Set only on received pay (see [isPay]).
@override final  String? incomeSourceId;
/// The payday this received pay settles. Null for pay from a source
/// with no set date, and for everything else.
@override final  DateTime? payday;
/// The account an expense is paid from or income goes to. Null means it
/// moves no account. Always null for savings deposits.
@override final  String? accountId;
@override final  String? note;
/// When it was saved. Orders the entries of one day in Activity.
@override final  DateTime? loggedAt;

/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransactionCopyWith<_Transaction> get copyWith => __$TransactionCopyWithImpl<_Transaction>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Transaction&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.occurredOn, occurredOn) || other.occurredOn == occurredOn)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.incomeSourceId, incomeSourceId) || other.incomeSourceId == incomeSourceId)&&(identical(other.payday, payday) || other.payday == payday)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.note, note) || other.note == note)&&(identical(other.loggedAt, loggedAt) || other.loggedAt == loggedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,type,amount,occurredOn,categoryId,incomeSourceId,payday,accountId,note,loggedAt);
}

@override
String toString() {
    return 'Transaction(id: $id, type: $type, amount: $amount, occurredOn: $occurredOn, categoryId: $categoryId, incomeSourceId: $incomeSourceId, payday: $payday, accountId: $accountId, note: $note, loggedAt: $loggedAt)';
}


}

/// @nodoc
abstract mixin class _$TransactionCopyWith<$Res> implements $TransactionCopyWith<$Res> {
  factory _$TransactionCopyWith(_Transaction value, $Res Function(_Transaction) _then) = __$TransactionCopyWithImpl;
@override @useResult
$Res call({
 String id, TransactionType type, Money amount, DateTime occurredOn, String? categoryId, String? incomeSourceId, DateTime? payday, String? accountId, String? note, DateTime? loggedAt
});




}
/// @nodoc
class __$TransactionCopyWithImpl<$Res>
    implements _$TransactionCopyWith<$Res> {
  __$TransactionCopyWithImpl(this._self, this._then);

  final _Transaction _self;
  final $Res Function(_Transaction) _then;

/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? amount = null,Object? occurredOn = null,Object? categoryId = freezed,Object? incomeSourceId = freezed,Object? payday = freezed,Object? accountId = freezed,Object? note = freezed,Object? loggedAt = freezed,}) {
  return _then(_Transaction(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransactionType,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Money,occurredOn: null == occurredOn ? _self.occurredOn : occurredOn // ignore: cast_nullable_to_non_nullable
as DateTime,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,incomeSourceId: freezed == incomeSourceId ? _self.incomeSourceId : incomeSourceId // ignore: cast_nullable_to_non_nullable
as String?,payday: freezed == payday ? _self.payday : payday // ignore: cast_nullable_to_non_nullable
as DateTime?,accountId: freezed == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,loggedAt: freezed == loggedAt ? _self.loggedAt : loggedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
