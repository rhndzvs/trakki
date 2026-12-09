/// Money helpers. All amounts are integer centavos (₱1.00 = 100).
library;

/// Converts a percentage (0–100, up to 2 decimals) to hundredths of a percent,
/// so percentage math stays in exact integers. `30` → `3000`, `12.5` → `1250`.
int percentToBasisPoints(double percent) => (percent * 100).round();

/// `percent` of `amountCentavos`, rounded down to a whole centavo.
///
/// Rounding down means splits never add up to more than the amount; the few
/// centavos left over end up in `unallocated`, which goes to Savings.
int percentOf(int amountCentavos, double percent) =>
    amountCentavos * percentToBasisPoints(percent) ~/ 10000;

/// Savings + Wants + Family percentages in hundredths of a percent.
/// `30, 20, 30` → `8000`.
int allocationBasisPoints(double savings, double wants, double family) =>
    percentToBasisPoints(savings) +
    percentToBasisPoints(wants) +
    percentToBasisPoints(family);

/// True when the three percentages add up to more than 100.
bool isOverAllocated(double savings, double wants, double family) =>
    allocationBasisPoints(savings, wants, family) > 10000;
