/// A currency the user can pick. v1 supports only currencies with two
/// decimal places (ARCHITECTURE.md section 6).
class Currency {
  const Currency({
    required this.code,
    required this.symbol,
    required this.name,
  });

  /// ISO 4217 code, for example `PHP`. This is what settings store.
  final String code;
  final String symbol;
  final String name;
}

/// The fixed list offered at onboarding and in settings.
abstract final class Currencies {
  static const Currency php = Currency(
    code: 'PHP',
    symbol: '₱',
    name: 'Philippine peso',
  );
  static const Currency usd = Currency(
    code: 'USD',
    symbol: r'$',
    name: 'US dollar',
  );
  static const Currency eur = Currency(code: 'EUR', symbol: '€', name: 'Euro');
  static const Currency gbp = Currency(
    code: 'GBP',
    symbol: '£',
    name: 'British pound',
  );
  static const Currency sgd = Currency(
    code: 'SGD',
    symbol: r'S$',
    name: 'Singapore dollar',
  );

  /// PHP first, because it is the default.
  static const List<Currency> all = [php, usd, eur, gbp, sgd];

  /// Falls back to [php] so an unknown stored code never crashes a screen.
  static Currency byCode(String code) =>
      all.firstWhere((c) => c.code == code, orElse: () => php);
}
