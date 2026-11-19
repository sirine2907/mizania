import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/utils/thousands_input_formatter.dart';

void main() {
  final formatter = ThousandsInputFormatter();

  String type(String text) {
    return formatter
        .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: text))
        .text;
  }

  test('adds the thousands space while typing', () {
    expect(type('1800'), '1 800');
    expect(type('1234567'), '1 234 567');
    expect(type('950'), '950');
  });

  test('keeps digits only and drops leading zeros', () {
    expect(type('1.800,5 DT'), '18 005');
    expect(type('0012'), '12');
    expect(type('0'), '');
  });

  test('stops at 7 digits', () {
    expect(type('123456789'), '1 234 567');
  });

  test('parse reads the grouped text back', () {
    expect(ThousandsInputFormatter.parse('1 800'), 1800);
    expect(ThousandsInputFormatter.parse(''), 0);
  });
}
