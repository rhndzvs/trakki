import 'package:freezed_annotation/freezed_annotation.dart';

import 'app_theme_mode.dart';

part 'app_settings.freezed.dart';

/// App-wide preferences. There is only ever one.
@freezed
abstract class AppSettings with _$AppSettings {
  const factory AppSettings({
    required String currencyCode,
    required int periodStartDay,
    required bool onboardingDone,

    /// Trimmed and never blank. Null when the user gave no name.
    String? profileName,
    @Default(AppThemeMode.system) AppThemeMode themeMode,
  }) = _AppSettings;

  static const String defaultCurrencyCode = 'PHP';
  static const int defaultPeriodStartDay = 1;
  static const int minPeriodStartDay = 1;

  /// Capped at 28 so every month has the start day, February included.
  static const int maxPeriodStartDay = 28;
}
