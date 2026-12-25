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
 String get profileName; String get currencyCode; int get periodStartDay; StarterTemplate get template;/// As typed. Blank is saved as [defaultIncomeName].
 String get incomeName; PayModel get payModel;/// The amount each month, or the daily rate. Required to finish.
 Money? get incomeAmount;/// How many times the user tried to finish without an amount. The error
/// stays hidden until the first one, and each one scrolls to it.
 int get missingAmountTries; bool get isSubmitting; bool get submitFailed;
/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingStateCopyWith<OnboardingState> get copyWith => _$OnboardingStateCopyWithImpl<OnboardingState>(this as OnboardingState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OnboardingState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingState&&(identical(other.step, _this.step) || other.step == _this.step)&&(identical(other.tourPage, _this.tourPage) || other.tourPage == _this.tourPage)&&(identical(other.profileName, _this.profileName) || other.profileName == _this.profileName)&&(identical(other.currencyCode, _this.currencyCode) || other.currencyCode == _this.currencyCode)&&(identical(other.periodStartDay, _this.periodStartDay) || other.periodStartDay == _this.periodStartDay)&&(identical(other.template, _this.template) || other.template == _this.template)&&(identical(other.incomeName, _this.incomeName) || other.incomeName == _this.incomeName)&&(identical(other.payModel, _this.payModel) || other.payModel == _this.payModel)&&(identical(other.incomeAmount, _this.incomeAmount) || other.incomeAmount == _this.incomeAmount)&&(identical(other.missingAmountTries, _this.missingAmountTries) || other.missingAmountTries == _this.missingAmountTries)&&(identical(other.isSubmitting, _this.isSubmitting) || other.isSubmitting == _this.isSubmitting)&&(identical(other.submitFailed, _this.submitFailed) || other.submitFailed == _this.submitFailed));
}


@override
int get hashCode {
  final _this = this as OnboardingState;
  return Object.hash(runtimeType,_this.step,_this.tourPage,_this.profileName,_this.currencyCode,_this.periodStartDay,_this.template,_this.incomeName,_this.payModel,_this.incomeAmount,_this.missingAmountTries,_this.isSubmitting,_this.submitFailed);
}

@override
String toString() {
  final _this = this as OnboardingState;
  return 'OnboardingState(step: ${_this.step}, tourPage: ${_this.tourPage}, profileName: ${_this.profileName}, currencyCode: ${_this.currencyCode}, periodStartDay: ${_this.periodStartDay}, template: ${_this.template}, incomeName: ${_this.incomeName}, payModel: ${_this.payModel}, incomeAmount: ${_this.incomeAmount}, missingAmountTries: ${_this.missingAmountTries}, isSubmitting: ${_this.isSubmitting}, submitFailed: ${_this.submitFailed})';
}


}

/// @nodoc
abstract mixin class $OnboardingStateCopyWith<$Res>  {
  factory $OnboardingStateCopyWith(OnboardingState value, $Res Function(OnboardingState) _then) = _$OnboardingStateCopyWithImpl;
@useResult
$Res call({
 OnboardingStep step, int tourPage, String profileName, String currencyCode, int periodStartDay, StarterTemplate template, String incomeName, PayModel payModel, Money? incomeAmount, int missingAmountTries, bool isSubmitting, bool submitFailed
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
@pragma('vm:prefer-inline') @override $Res call({Object? step = null,Object? tourPage = null,Object? profileName = null,Object? currencyCode = null,Object? periodStartDay = null,Object? template = null,Object? incomeName = null,Object? payModel = null,Object? incomeAmount = freezed,Object? missingAmountTries = null,Object? isSubmitting = null,Object? submitFailed = null,}) {
  return _then(OnboardingState(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as OnboardingStep,tourPage: null == tourPage ? _self.tourPage : tourPage // ignore: cast_nullable_to_non_nullable
as int,profileName: null == profileName ? _self.profileName : profileName // ignore: cast_nullable_to_non_nullable
as String,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,periodStartDay: null == periodStartDay ? _self.periodStartDay : periodStartDay // ignore: cast_nullable_to_non_nullable
as int,template: null == template ? _self.template : template // ignore: cast_nullable_to_non_nullable
as StarterTemplate,incomeName: null == incomeName ? _self.incomeName : incomeName // ignore: cast_nullable_to_non_nullable
as String,payModel: null == payModel ? _self.payModel : payModel // ignore: cast_nullable_to_non_nullable
as PayModel,incomeAmount: freezed == incomeAmount ? _self.incomeAmount : incomeAmount // ignore: cast_nullable_to_non_nullable
as Money?,missingAmountTries: null == missingAmountTries ? _self.missingAmountTries : missingAmountTries // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( OnboardingStep step,  int tourPage,  String profileName,  String currencyCode,  int periodStartDay,  StarterTemplate template,  String incomeName,  PayModel payModel,  Money? incomeAmount,  int missingAmountTries,  bool isSubmitting,  bool submitFailed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
return $default(_that.step,_that.tourPage,_that.profileName,_that.currencyCode,_that.periodStartDay,_that.template,_that.incomeName,_that.payModel,_that.incomeAmount,_that.missingAmountTries,_that.isSubmitting,_that.submitFailed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( OnboardingStep step,  int tourPage,  String profileName,  String currencyCode,  int periodStartDay,  StarterTemplate template,  String incomeName,  PayModel payModel,  Money? incomeAmount,  int missingAmountTries,  bool isSubmitting,  bool submitFailed)  $default,) {final _that = this;
switch (_that) {
case _OnboardingState():
return $default(_that.step,_that.tourPage,_that.profileName,_that.currencyCode,_that.periodStartDay,_that.template,_that.incomeName,_that.payModel,_that.incomeAmount,_that.missingAmountTries,_that.isSubmitting,_that.submitFailed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( OnboardingStep step,  int tourPage,  String profileName,  String currencyCode,  int periodStartDay,  StarterTemplate template,  String incomeName,  PayModel payModel,  Money? incomeAmount,  int missingAmountTries,  bool isSubmitting,  bool submitFailed)?  $default,) {final _that = this;
switch (_that) {
case _OnboardingState() when $default != null:
return $default(_that.step,_that.tourPage,_that.profileName,_that.currencyCode,_that.periodStartDay,_that.template,_that.incomeName,_that.payModel,_that.incomeAmount,_that.missingAmountTries,_that.isSubmitting,_that.submitFailed);case _:
  return null;

}
}

}

/// @nodoc


class _OnboardingState extends OnboardingState {
  const _OnboardingState({this.step = OnboardingStep.tour, this.tourPage = 0, this.profileName = '', this.currencyCode = AppSettings.defaultCurrencyCode, this.periodStartDay = AppSettings.defaultPeriodStartDay, this.template = StarterTemplates.fiftyThirtyTwenty, this.incomeName = '', this.payModel = PayModel.fixed, this.incomeAmount, this.missingAmountTries = 0, this.isSubmitting = false, this.submitFailed = false}): super._();
  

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
/// As typed. Blank is saved as [defaultIncomeName].
@override@JsonKey() final  String incomeName;
@override@JsonKey() final  PayModel payModel;
/// The amount each month, or the daily rate. Required to finish.
@override final  Money? incomeAmount;
/// How many times the user tried to finish without an amount. The error
/// stays hidden until the first one, and each one scrolls to it.
@override@JsonKey() final  int missingAmountTries;
@override@JsonKey() final  bool isSubmitting;
@override@JsonKey() final  bool submitFailed;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OnboardingStateCopyWith<_OnboardingState> get copyWith => __$OnboardingStateCopyWithImpl<_OnboardingState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OnboardingState&&(identical(other.step, step) || other.step == step)&&(identical(other.tourPage, tourPage) || other.tourPage == tourPage)&&(identical(other.profileName, profileName) || other.profileName == profileName)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.periodStartDay, periodStartDay) || other.periodStartDay == periodStartDay)&&(identical(other.template, template) || other.template == template)&&(identical(other.incomeName, incomeName) || other.incomeName == incomeName)&&(identical(other.payModel, payModel) || other.payModel == payModel)&&(identical(other.incomeAmount, incomeAmount) || other.incomeAmount == incomeAmount)&&(identical(other.missingAmountTries, missingAmountTries) || other.missingAmountTries == missingAmountTries)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting)&&(identical(other.submitFailed, submitFailed) || other.submitFailed == submitFailed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,step,tourPage,profileName,currencyCode,periodStartDay,template,incomeName,payModel,incomeAmount,missingAmountTries,isSubmitting,submitFailed);
}

@override
String toString() {
    return 'OnboardingState(step: $step, tourPage: $tourPage, profileName: $profileName, currencyCode: $currencyCode, periodStartDay: $periodStartDay, template: $template, incomeName: $incomeName, payModel: $payModel, incomeAmount: $incomeAmount, missingAmountTries: $missingAmountTries, isSubmitting: $isSubmitting, submitFailed: $submitFailed)';
}


}

/// @nodoc
abstract mixin class _$OnboardingStateCopyWith<$Res> implements $OnboardingStateCopyWith<$Res> {
  factory _$OnboardingStateCopyWith(_OnboardingState value, $Res Function(_OnboardingState) _then) = __$OnboardingStateCopyWithImpl;
@override @useResult
$Res call({
 OnboardingStep step, int tourPage, String profileName, String currencyCode, int periodStartDay, StarterTemplate template, String incomeName, PayModel payModel, Money? incomeAmount, int missingAmountTries, bool isSubmitting, bool submitFailed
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
@override @pragma('vm:prefer-inline') $Res call({Object? step = null,Object? tourPage = null,Object? profileName = null,Object? currencyCode = null,Object? periodStartDay = null,Object? template = null,Object? incomeName = null,Object? payModel = null,Object? incomeAmount = freezed,Object? missingAmountTries = null,Object? isSubmitting = null,Object? submitFailed = null,}) {
  return _then(_OnboardingState(
step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as OnboardingStep,tourPage: null == tourPage ? _self.tourPage : tourPage // ignore: cast_nullable_to_non_nullable
as int,profileName: null == profileName ? _self.profileName : profileName // ignore: cast_nullable_to_non_nullable
as String,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,periodStartDay: null == periodStartDay ? _self.periodStartDay : periodStartDay // ignore: cast_nullable_to_non_nullable
as int,template: null == template ? _self.template : template // ignore: cast_nullable_to_non_nullable
as StarterTemplate,incomeName: null == incomeName ? _self.incomeName : incomeName // ignore: cast_nullable_to_non_nullable
as String,payModel: null == payModel ? _self.payModel : payModel // ignore: cast_nullable_to_non_nullable
as PayModel,incomeAmount: freezed == incomeAmount ? _self.incomeAmount : incomeAmount // ignore: cast_nullable_to_non_nullable
as Money?,missingAmountTries: null == missingAmountTries ? _self.missingAmountTries : missingAmountTries // ignore: cast_nullable_to_non_nullable
as int,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,submitFailed: null == submitFailed ? _self.submitFailed : submitFailed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
