/// Money stored as integer minor units (cents). Never use double for money:
/// 0.1 + 0.2 != 0.3 in floating point.
class Money implements Comparable<Money> {
  const Money(this.minorUnits, this.currency);

  /// Parses user input like "12.5" or "12.50". Returns null when invalid.
  static Money? tryParse(String input, String currency) {
    final match =
        RegExp(r'^(\d{1,9})(?:[.,](\d{1,2}))?$').firstMatch(input.trim());
    if (match == null) return null;
    final whole = int.parse(match.group(1)!);
    final fraction = (match.group(2) ?? '').padRight(2, '0');
    return Money(whole * 100 + int.parse(fraction), currency);
  }

  final int minorUnits;
  final String currency;

  bool get isPositive => minorUnits > 0;

  Money operator +(Money other) => Money(minorUnits + _same(other), currency);
  Money operator -(Money other) => Money(minorUnits - _same(other), currency);

  int _same(Money other) {
    if (other.currency != currency) {
      throw ArgumentError('Currency mismatch: $currency vs ${other.currency}');
    }
    return other.minorUnits;
  }

  @override
  int compareTo(Money other) => minorUnits.compareTo(_same(other));

  @override
  bool operator ==(Object other) =>
      other is Money &&
      other.minorUnits == minorUnits &&
      other.currency == currency;

  @override
  int get hashCode => Object.hash(minorUnits, currency);

  @override
  String toString() {
    final sign = minorUnits < 0 ? '-' : '';
    final abs = minorUnits.abs();
    return '$sign${abs ~/ 100}.${(abs % 100).toString().padLeft(2, '0')} $currency';
  }
}
