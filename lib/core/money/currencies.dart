/// A currency the user can pick. v1 supports only currencies with two
/// decimal places (ARCHITECTURE.md section 6).
class Currency {
  const Currency({
    required this.code,
    required this.symbol,
    required this.name,
    required this.flag,
  });

  /// ISO 4217 code, for example `PHP`. This is what settings store.
  final String code;

  /// Shown before amounts. Never the same as another currency's. It is the
  /// plain code where there is no symbol people would recognize.
  final String symbol;
  final String name;

  /// An emoji flag, drawn by the phone's own emoji font. Decoration only.
  final String flag;

  /// `PHP · ₱`, or just `AED` when the symbol is the code itself.
  String get codeAndSymbol => symbol == code ? code : '$code · $symbol';
}

/// The fixed list offered at onboarding and in settings.
abstract final class Currencies {
  static const Currency php = Currency(
    code: 'PHP',
    symbol: '₱',
    name: 'Philippine Peso',
    flag: '🇵🇭',
  );
  static const Currency usd = Currency(
    code: 'USD',
    symbol: r'$',
    name: 'US Dollar',
    flag: '🇺🇸',
  );
  static const Currency eur = Currency(
    code: 'EUR',
    symbol: '€',
    name: 'Euro',
    flag: '🇪🇺',
  );
  static const Currency gbp = Currency(
    code: 'GBP',
    symbol: '£',
    name: 'British Pound',
    flag: '🇬🇧',
  );
  static const Currency sgd = Currency(
    code: 'SGD',
    symbol: r'S$',
    name: 'Singapore Dollar',
    flag: '🇸🇬',
  );
  static const Currency aud = Currency(
    code: 'AUD',
    symbol: r'A$',
    name: 'Australian Dollar',
    flag: '🇦🇺',
  );
  static const Currency cad = Currency(
    code: 'CAD',
    symbol: r'C$',
    name: 'Canadian Dollar',
    flag: '🇨🇦',
  );
  static const Currency hkd = Currency(
    code: 'HKD',
    symbol: r'HK$',
    name: 'Hong Kong Dollar',
    flag: '🇭🇰',
  );
  static const Currency nzd = Currency(
    code: 'NZD',
    symbol: r'NZ$',
    name: 'New Zealand Dollar',
    flag: '🇳🇿',
  );
  static const Currency aed = Currency(
    code: 'AED',
    symbol: 'AED',
    name: 'UAE Dirham',
    flag: '🇦🇪',
  );
  static const Currency sar = Currency(
    code: 'SAR',
    symbol: 'SAR',
    name: 'Saudi Riyal',
    flag: '🇸🇦',
  );
  static const Currency qar = Currency(
    code: 'QAR',
    symbol: 'QAR',
    name: 'Qatari Riyal',
    flag: '🇶🇦',
  );
  static const Currency chf = Currency(
    code: 'CHF',
    symbol: 'CHF',
    name: 'Swiss Franc',
    flag: '🇨🇭',
  );
  static const Currency myr = Currency(
    code: 'MYR',
    symbol: 'RM',
    name: 'Malaysian Ringgit',
    flag: '🇲🇾',
  );
  static const Currency cny = Currency(
    code: 'CNY',
    symbol: '¥',
    name: 'Chinese Yuan',
    flag: '🇨🇳',
  );

  /// In the order they are offered. PHP first, because it is the default.
  static const List<Currency> all = [
    php,
    usd,
    eur,
    gbp,
    sgd,
    aud,
    cad,
    hkd,
    nzd,
    aed,
    sar,
    qar,
    chf,
    myr,
    cny,
  ];

  /// Falls back to [php] so an unknown stored code never crashes a screen.
  static Currency byCode(String code) =>
      all.firstWhere((c) => c.code == code, orElse: () => php);
}
