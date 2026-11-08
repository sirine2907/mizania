/// Formats amounts the Tunisian way: space between thousands, comma before
/// the 3 millime digits, "DT" at the end. Example: 1245500 -> "1 245,500 DT".
///
/// Amounts are always stored as millimes (1 DT = 1000 millimes) so we never
/// have float rounding problems.
class MoneyFormat {
  MoneyFormat._();

  static const String currency = 'DT';

  /// "1 245,500 DT", or "-2,500 DT" for negative amounts.
  static String full(int millimes) {
    return '${dinars(millimes)}${millimesPart(millimes)}';
  }

  /// Only the dinars, with the sign: 1245500 -> "1 245", -2500 -> "-2".
  static String dinars(int millimes) {
    final sign = millimes < 0 ? '-' : '';
    final whole = millimes.abs() ~/ 1000;
    return '$sign${_groupThousands(whole)}';
  }

  /// The part after the dinars: 1245500 -> ",500 DT".
  static String millimesPart(int millimes) {
    final rest = millimes.abs() % 1000;
    return ',${rest.toString().padLeft(3, '0')} $currency';
  }

  static String _groupThousands(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final fromEnd = digits.length - i;
      if (i > 0 && fromEnd % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
