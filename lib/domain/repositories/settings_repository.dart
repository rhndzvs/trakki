import '../models/app_settings.dart';
import '../models/app_theme_mode.dart';

abstract interface class SettingsRepository {
  /// Emits the settings now and after every change. Creates the default row
  /// on first use.
  Stream<AppSettings> watch();

  Future<AppSettings> get();

  /// Changes only the fields that are given. Throws [RangeError] if
  /// [periodStartDay] is outside 1 to 28, and [ArgumentError] if
  /// [currencyCode] is not three capital letters (ISO 4217 style).
  Future<AppSettings> update({
    String? currencyCode,
    int? periodStartDay,
    bool? onboardingDone,
    AppThemeMode? themeMode,
  });

  /// Saves the trimmed [name]. Null or blank clears it, which is why this is
  /// not part of [update], where null means "leave it as it is". Throws
  /// [ArgumentError] if the name is too long (`ProfileValidator`).
  Future<AppSettings> setProfileName(String? name);
}
