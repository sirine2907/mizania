import 'package:flutter/services.dart';

import 'money_format.dart';

/// Text field formatter for whole dinars: keeps digits only and adds the
/// thousands space while typing ("1800" -> "1 800").
class ThousandsInputFormatter extends TextInputFormatter {
  final int maxDigits;

  ThousandsInputFormatter({this.maxDigits = 7});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    digits = digits.replaceFirst(RegExp(r'^0+'), '');
    if (digits.length > maxDigits) digits = digits.substring(0, maxDigits);

    if (digits.isEmpty) return const TextEditingValue();

    final text = MoneyFormat.dinars(int.parse(digits) * 1000);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  /// "1 800" -> 1800, "" -> 0.
  static int parse(String text) {
    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.isEmpty ? 0 : int.parse(digits);
  }
}
