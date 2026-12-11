/// Percentages are integer hundredths of a percent: `3000` is 30%,
/// `1250` is 12.5%. That keeps every split exact.
library;

/// 100% in hundredths.
const fullPercent = 10000;

/// [hundredths] of [amountCentavos], rounded down to a whole centavo, so
/// splits never add up to more than the amount.
int percentShare(int amountCentavos, int hundredths) =>
    amountCentavos * hundredths ~/ fullPercent;

/// 0% to 100%.
bool isPercentInRange(int hundredths) =>
    hundredths >= 0 && hundredths <= fullPercent;
