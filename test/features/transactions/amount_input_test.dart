import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/features/transactions/presentation/quick_add/amount_input.dart';

AmountInput type(String keys) {
  var input = const AmountInput();
  for (final key in keys.split('')) {
    if (key == ',') {
      input = input.comma();
    } else if (key == '<') {
      input = input.backspace();
    } else {
      input = input.digit(int.parse(key));
    }
  }
  return input;
}

void main() {
  test('types dinars and millimes like the Figma example', () {
    final input = type('18,75');

    expect(input.value, 18750);
    expect(input.dinarsLabel, '18');
    expect(input.typedMillimes, '75');
    expect(input.missingMillimes, '0');
  });

  test('no comma means whole dinars', () {
    expect(type('1245').value, 1245000);
    expect(type('1245').dinarsLabel, '1 245');
  });

  test('ignores leading zeros and a second comma', () {
    expect(type('007').value, 7000);
    expect(type('2,5,5').value, 2550);
  });

  test('stops at 3 millime digits and 7 dinar digits', () {
    expect(type('1,2345').value, 1234);
    expect(type('123456789').dinars, '1234567');
  });

  test('backspace goes back through millimes, comma, then dinars', () {
    expect(type('18,7<').typedMillimes, '');
    expect(type('18,7<<').millimes, isNull);
    expect(type('18,7<<<').value, 1000);
    expect(type('<').isEmpty, isTrue);
  });

  test('",5" alone is 500 millimes', () {
    expect(type(',5').value, 500);
    expect(type(',5').dinarsLabel, '0');
  });

  test('starts from a saved amount when editing', () {
    final input = AmountInput.fromMillimes(-18750);
    expect(input.dinarsLabel, '18');
    expect(input.typedMillimes, '750');
    expect(input.value, 18750);

    expect(AmountInput.fromMillimes(12000).typedMillimes, '');
    expect(AmountInput.fromMillimes(12000).value, 12000);
    expect(AmountInput.fromMillimes(500).value, 500);
  });
}
