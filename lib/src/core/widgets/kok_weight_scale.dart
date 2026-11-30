enum KokWeightUnit {
  kilograms(1),
  pounds(2.2046226218);

  const KokWeightUnit(this.unitsPerKilogram);

  final double unitsPerKilogram;
}

/// Converts canonical kilograms to the active unit's tenth-unit tick grid.
final class KokWeightScale {
  KokWeightScale({
    required this.unit,
    required this.minimumKilograms,
    required this.maximumKilograms,
  }) : minimumIndex = (minimumKilograms * unit.unitsPerKilogram * 10 - 1e-9).ceil(),
       maximumIndex = (maximumKilograms * unit.unitsPerKilogram * 10 + 1e-9).floor();

  final KokWeightUnit unit;
  final double minimumKilograms;
  final double maximumKilograms;
  final int minimumIndex;
  final int maximumIndex;

  int clampIndex(int index) => index.clamp(minimumIndex, maximumIndex).toInt();

  int indexForKilograms(double kilograms) =>
      clampIndex((displayValue(kilograms) * 10).round());

  double displayValue(double kilograms) => kilograms * unit.unitsPerKilogram;

  double kilogramsAt(int index) => (clampIndex(index) / 10 / unit.unitsPerKilogram)
      .clamp(minimumKilograms, maximumKilograms)
      .toDouble();

  int? indexForEntry(String input) {
    final normalized = input.trim().replaceAllMapped(
      RegExp('[٠-٩۰-۹٫,]'),
      (match) {
        final character = match[0]!;
        const arabic = '٠١٢٣٤٥٦٧٨٩';
        const persian = '۰۱۲۳۴۵۶۷۸۹';
        final digit = arabic.indexOf(character);
        if (digit >= 0) return digit.toString();
        return character == '٫' || character == ','
            ? '.'
            : persian.indexOf(character).toString();
      },
    );
    if (!RegExp(r'^(?:[0-9]+(?:\.[0-9]*)?|\.[0-9]+)$').hasMatch(normalized)) {
      return null;
    }

    final value = double.tryParse(normalized);
    if (value == null || !value.isFinite ||
        value < minimumIndex / 10 || value > maximumIndex / 10) {
      return null;
    }
    return clampIndex((value * 10).round());
  }
}
