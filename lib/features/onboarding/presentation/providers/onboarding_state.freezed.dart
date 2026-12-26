// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'onboarding_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OnboardingState {

 OnboardingStep get step;/// The intro tour page (0 to [tourPageCount] - 1). Kept while the user
/// is on the setup steps, so going back returns to the page they left.
/// Never saved: a new app start begins on page 1 again.
 int get tourPage;/// As typed. Optional: blank means no name.
 String get profileName; String get currencyCode; int get periodStartDay; StarterTemplate get template;/// Always valid, because the sheet accepts nothing else. The ids are only
/// for this flow: saving gives each account a real one.
 List<Account> get accounts;/// As typed. Blank is saved as [defaultIncomeName].
 String get incomeName; PayModel get payModel;/// The last valid paydays, and whether the fields hold valid ones now.
 Paydays get paydays; bool get paydaysValid;/// The amount each payday or month, or the daily rate. "Start tracking"
/// needs it.
 Money? get incomeAmount;/// Which of [accounts] the pay goes to. Null means none.
 String? get incomeAccountId;/// How many times the user tried to finish with a field that is not
/// valid. A missing amount shows no error until the first one, and each
/// one scrolls to the first error.
 int get blockedTries; bool get isSubmitting; bool get submitFailed;
/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingStateCopyWith<OnboardingState> get copyWith => _$OnboardingStateCopyWithImpl<OnboardingState>(this as OnboardingState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OnboardingState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingState&&(identical(other.step, _this.step) || other.step == _this.step)&&(identical(other.tourPage, _this.tourPage) || other.tourPage == _this.tourPage)&&(identical(other.profileName, _this.profileName) || other.profileName == _this.profileName)&&(identical(other.currencyCode, _this.currencyCode) || other.currencyCode == _this.currencyCode)&&(identical(other.periodStartDay, _this.periodStartDay) || other.periodStartDay == _this.periodStartDay)&&(identical(other.template, _this.template) || other.template == _this.template)&&const DeepCollectionEquality().equals(other.accounts, _this.accounts)&&(identical(other.incomeName, _this.incomeName) || other.incomeName == _this.incomeName)&&(identical(other.payModel, _this.payModel) || other.payModel == _this.payModel)&&(identical(other.paydays, _this.paydays) || other.paydays == _this.paydays)&&(identical(other.paydaysValid, _this.paydaysValid) || other.paydaysValid == _this.paydaysValid)&&(identical(other.incomeAmount, _this.incomeAmount) || other.incomeAmount == _this.incomeAmount)&&(identical(other.incomeAccountId, _this.incomeAccountId) || other.incomeAccountId == _this.incomeAccountId)&&(identical(other.blockedTries, _this.blockedTries) || other.blockedTries == _this.blockedTries)&&(identical(other.isSubmitting, _this.isSubmitting) || other.isSubmitting == _this.isSubmitting)&&(identical(other.submitFailed, _this.submitFailed) || other.submitFailed == _this.submitFailed));
}


@override
int get hashCode {
  final _this = this as OnboardingState;
  return Object.hash(runtimeType,_this.step,_this.tourPage,_this.profileName,_this.currencyCode,_this.periodStartDay,_this.template,const DeepCollectionEquality().hash(_this.accounts),_this.incomeName,_this.payModel,_this.paydays,_this.paydaysValid,_this.incomeAmount,_this.incomeAccountId,_this.blockedTries,_this.isSubmitting,_this.submitFailed);
}

@override
String toString() {
  final _this = this as OnboardingState;
  return 'OnboardingState(step: ${_this.step}, tourPage: ${_this.tourPage}, profileName: ${_this.profileName}, currencyCode: ${_this.currencyCode}, periodStartDay: ${_this.periodStartDay}, template: ${_this.template}, accounts: ${_this.accounts}, incomeName: ${_this.incomeName}, payModel: ${_this.payModel}, paydays: ${_this.paydays}, paydaysValid: ${_this.paydaysValid}, incomeAmount: ${_this.incomeAmount}, incomeAccountId: ${_this.incomeAccountId}, blockedTries: ${_this.blockedTries}, isSubmitting: ${_this.isSubmitting}, submitFailed: ${_this.submitFailed})';
}


}

/// @nodoc
abstract mixin class $OnboardingStateCopyWith<$Res>  {
  factory $OnboardingStateCopyWith(OnboardingState value, $Res Function(OnboardingState) _then) = _$OnboardingStateCopyWithImpl;
@useResult
$Res call({
 OnboardingStep step, int tourPage, String profileName, String currencyCode, int periodStartDay, StarterTemplate template, List<Account> accounts, String incomeName, PayModel payModel, Paydays paydays, bool paydaysValid, Money? incomeAmount, String? incomeAccountId, int blockedTries, bool isSubmitting, bool submitFailed
});




}
/// @nodoc
class _$OnboardingStateCopyWithImpl<$Res>
    implements $OnboardingStateCopyWith<$Res> {
  _$OnboardingStateCopyWithImpl(this._self, this._then);

  final OnboardingState _self;
  final $Res Function(OnboardingState) _then;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? step = null,Object? tourPage = null,Object? profileName = null,Object? currencyCode = null,Object? periodStartDay = null,Object? template = null,Object? accounts = null,Object? incomeName = null,Object? payModel = null,Object? paydays = null,Object? paydaysValid = null,Object? incomeAmount = freezed,Object? incomeAccountId = freezed,Object? blockedTries = null,Object? isSubmitting = null,Object? submitFailed = null,}) {
  return _then(OnboardingState(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as OnboardingStep,tourPage: null == tourPage ? _self.tourPage : tourPage // ignore: cast_nullable_to_non_nullable
as int,profileName: null == profileName ? _self.profileName : profileName // ignore: cast_nullable_to_non_nullable
as String,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,periodStartDay: null == periodStartDay ? _self.periodStartDay : periodStartDay // ignore: cast_nullable_to_non_nullable
as int,template: null == template ? _self.template : template // ignore: cast_nullable_to_non_nullable
as StarterTemplate,accounts: null == accounts ? _self.accounts : accounts // ignore: cast_nullable_to_non_nullable
as List<Account>,incomeName: null == incomeName ? _self.incomeName : incomeName // ignore: cast_nullable_to_non_nullable
as String,payModel: null == payModel ? _self.payModel : payModel // ignore: cast_nullable_to_non_nullable
as PayModel,paydays: null == paydays ? _self.paydays : paydays // ignore: cast_nullable_to_non_nullable
as Paydays,paydaysValid: null == paydaysValid ? _self.paydaysValid : paydaysValid // ignore: cast_nullable_to_non_nullable
as bool,incomeAmount: freezed == incomeAmount ? _self.incomeAmount : incomeAmount // ignore: cast_nullable_to_non_nullable
as Money?,incomeAccountId: freezed == incomeAccountId ? _self.incomeAccountId : incomeAccountId // ignore: cast_nullable_to_non_nullable
as String?,blockedTries: null == blockedTries ? _self.blockedTries : blockedTries // ignore: cast_nullable_to_non_nullable
as int,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,submitFailed: null == submitFailed ? _self.submitFailed : submitFailed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [OnboardingState].
extension OnboardingStatePatterns on OnboardingState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OnboardingState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OnboardingState value)  $default,){
final _that = this;
switch (_that) {
case _OnboardingState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OnboardingState value)?  $default,){
final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( OnboardingStep step,  int tourPage,  String profileName,  String currencyCode,  int periodStartDay,  StarterTemplate template,  List<Account> accounts,  String incomeName,  PayModel payModel,  Paydays paydays,  bool paydaysValid,  Money? incomeAmount,  String? incomeAccountId,  int blockedTries,  bool isSubmitting,  bool submitFailed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
return $default(_that.step,_that.tourPage,_that.profileName,_that.currencyCode,_that.periodStartDay,_that.template,_that.accounts,_that.incomeName,_that.payModel,_that.paydays,_that.paydaysValid,_that.incomeAmount,_that.incomeAccountId,_that.blockedTries,_that.isSubmitting,_that.submitFailed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( OnboardingStep step,  int tourPage,  String profileName,  String currencyCode,  int periodStartDay,  StarterTemplate template,  List<Account> accounts,  String incomeName,  PayModel payModel,  Paydays paydays,  bool paydaysValid,  Money? incomeAmount,  String? incomeAccountId,  int blockedTries,  bool isSubmitting,  bool submitFailed)  $default,) {final _that = this;
switch (_that) {
case _OnboardingState():
return $default(_that.step,_that.tourPage,_that.profileName,_that.currencyCode,_that.periodStartDay,_that.template,_that.accounts,_that.incomeName,_that.payModel,_that.paydays,_that.paydaysValid,_that.incomeAmount,_that.incomeAccountId,_that.blockedTries,_that.isSubmitting,_that.submitFailed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( OnboardingStep step,  int tourPage,  String profileName,  String currencyCode,  int periodStartDay,  StarterTemplate template,  List<Account> accounts,  String incomeName,  PayModel payModel,  Paydays paydays,  bool paydaysValid,  Money? incomeAmount,  String? incomeAccountId,  int blockedTries,  bool isSubmitting,  bool submitFailed)?  $default,) {final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
return $default(_that.step,_that.tourPage,_that.profileName,_that.currencyCode,_that.periodStartDay,_that.template,_that.accounts,_that.incomeName,_that.payModel,_that.paydays,_that.paydaysValid,_that.incomeAmount,_that.incomeAccountId,_that.blockedTries,_that.isSubmitting,_that.submitFailed);case _:
  return null;

}
}

}

/// @nodoc


class _OnboardingState extends OnboardingState {
  const _OnboardingState({this.step = OnboardingStep.tour, this.tourPage = 0, this.profileName = '', this.currencyCode = AppSettings.defaultCurrencyCode, this.periodStartDay = AppSettings.defaultPeriodStartDay, this.template = StarterTemplates.fiftyThirtyTwenty,  List<Account> accounts = const [OnboardingState.firstAccount], this.incomeName = '', this.payModel = PayModel.fixed, this.paydays = Paydays.none, this.paydaysValid = true, this.incomeAmount, this.incomeAccountId, this.blockedTries = 0, this.isSubmitting = false, this.submitFailed = false}): _accounts = accounts,super._();
  

@override@JsonKey() final  OnboardingStep step;
/// The intro tour page (0 to [tourPageCount] - 1). Kept while the user
/// is on the setup steps, so going back returns to the page they left.
/// Never saved: a new app start begins on page 1 again.
@override@JsonKey() final  int tourPage;
/// As typed. Optional: blank means no name.
@override@JsonKey() final  String profileName;
@override@JsonKey() final  String currencyCode;
@override@JsonKey() final  int periodStartDay;
@override@JsonKey() final  StarterTemplate template;
/// Always valid, because the sheet accepts nothing else. The ids are only
/// for this flow: saving gives each account a real one.
 final  List<Account> _accounts;
/// Always valid, because the sheet accepts nothing else. The ids are only
/// for this flow: saving gives each account a real one.
@override@JsonKey() List<Account> get accounts {
  if (_accounts is EqualUnmodifiableListView) return _accounts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_accounts);
}

/// As typed. Blank is saved as [defaultIncomeName].
@override@JsonKey() final  String incomeName;
@override@JsonKey() final  PayModel payModel;
/// The last valid paydays, and whether the fields hold valid ones now.
@override@JsonKey() final  Paydays paydays;
@override@JsonKey() final  bool paydaysValid;
/// The amount each payday or month, or the daily rate. "Start tracking"
/// needs it.
@override final  Money? incomeAmount;
/// Which of [accounts] the pay goes to. Null means none.
@override final  String? incomeAccountId;
/// How many times the user tried to finish with a field that is not
/// valid. A missing amount shows no error until the first one, and each
/// one scrolls to the first error.
@override@JsonKey() final  int blockedTries;
@override@JsonKey() final  bool isSubmitting;
@override@JsonKey() final  bool submitFailed;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OnboardingStateCopyWith<_OnboardingState> get copyWith => __$OnboardingStateCopyWithImpl<_OnboardingState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OnboardingState&&(identical(other.step, step) || other.step == step)&&(identical(other.tourPage, tourPage) || other.tourPage == tourPage)&&(identical(other.profileName, profileName) || other.profileName == profileName)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.periodStartDay, periodStartDay) || other.periodStartDay == periodStartDay)&&(identical(other.template, template) || other.template == template)&&const DeepCollectionEquality().equals(other.accounts, _accounts)&&(identical(other.incomeName, incomeName) || other.incomeName == incomeName)&&(identical(other.payModel, payModel) || other.payModel == payModel)&&(identical(other.paydays, paydays) || other.paydays == paydays)&&(identical(other.paydaysValid, paydaysValid) || other.paydaysValid == paydaysValid)&&(identical(other.incomeAmount, incomeAmount) || other.incomeAmount == incomeAmount)&&(identical(other.incomeAccountId, incomeAccountId) || other.incomeAccountId == incomeAccountId)&&(identical(other.blockedTries, blockedTries) || other.blockedTries == blockedTries)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting)&&(identical(other.submitFailed, submitFailed) || other.submitFailed == submitFailed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,step,tourPage,profileName,currencyCode,periodStartDay,template,const DeepCollectionEquality().hash(_accounts),incomeName,payModel,paydays,paydaysValid,incomeAmount,incomeAccountId,blockedTries,isSubmitting,submitFailed);
}

@override
String toString() {
    return 'OnboardingState(step: $step, tourPage: $tourPage, profileName: $profileName, currencyCode: $currencyCode, periodStartDay: $periodStartDay, template: $template, accounts: $accounts, incomeName: $incomeName, payModel: $payModel, paydays: $paydays, paydaysValid: $paydaysValid, incomeAmount: $incomeAmount, incomeAccountId: $incomeAccountId, blockedTries: $blockedTries, isSubmitting: $isSubmitting, submitFailed: $submitFailed)';
}


}

/// @nodoc
abstract mixin class _$OnboardingStateCopyWith<$Res> implements $OnboardingStateCopyWith<$Res> {
  factory _$OnboardingStateCopyWith(_OnboardingState value, $Res Function(_OnboardingState) _then) = __$OnboardingStateCopyWithImpl;
@override @useResult
$Res call({
 OnboardingStep step, int tourPage, String profileName, String currencyCode, int periodStartDay, StarterTemplate template, List<Account> accounts, String incomeName, PayModel payModel, Paydays paydays, bool paydaysValid, Money? incomeAmount, String? incomeAccountId, int blockedTries, bool isSubmitting, bool submitFailed
});




}
/// @nodoc
class __$OnboardingStateCopyWithImpl<$Res>
    implements _$OnboardingStateCopyWith<$Res> {
  __$OnboardingStateCopyWithImpl(this._self, this._then);

  final _OnboardingState _self;
  final $Res Function(_OnboardingState) _then;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? step = null,Object? tourPage = null,Object? profileName = null,Object? currencyCode = null,Object? periodStartDay = null,Object? template = null,Object? accounts = null,Object? incomeName = null,Object? payModel = null,Object? paydays = null,Object? paydaysValid = null,Object? incomeAmount = freezed,Object? incomeAccountId = freezed,Object? blockedTries = null,Object? isSubmitting = null,Object? submitFailed = null,}) {
  return _then(_OnboardingState(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as OnboardingStep,tourPage: null == tourPage ? _self.tourPage : tourPage // ignore: cast_nullable_to_non_nullable
as int,profileName: null == profileName ? _self.profileName : profileName // ignore: cast_nullable_to_non_nullable
as String,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,periodStartDay: null == periodStartDay ? _self.periodStartDay : periodStartDay // ignore: cast_nullable_to_non_nullable
as int,template: null == template ? _self.template : template // ignore: cast_nullable_to_non_nullable
as StarterTemplate,accounts: null == accounts ? _self._accounts : accounts // ignore: cast_nullable_to_non_nullable
as List<Account>,incomeName: null == incomeName ? _self.incomeName : incomeName // ignore: cast_nullable_to_non_nullable
as String,payModel: null == payModel ? _self.payModel : payModel // ignore: cast_nullable_to_non_nullable
as PayModel,paydays: null == paydays ? _self.paydays : paydays // ignore: cast_nullable_to_non_nullable
as Paydays,paydaysValid: null == paydaysValid ? _self.paydaysValid : paydaysValid // ignore: cast_nullable_to_non_nullable
as bool,incomeAmount: freezed == incomeAmount ? _self.incomeAmount : incomeAmount // ignore: cast_nullable_to_non_nullable
as Money?,incomeAccountId: freezed == incomeAccountId ? _self.incomeAccountId : incomeAccountId // ignore: cast_nullable_to_non_nullable
as String?,blockedTries: null == blockedTries ? _self.blockedTries : blockedTries // ignore: cast_nullable_to_non_nullable
as int,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,submitFailed: null == submitFailed ? _self.submitFailed : submitFailed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
