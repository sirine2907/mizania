import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/utils/money_format.dart';

void main() {
  group('MoneyFormat', () {
    test('formats a full amount with thousands and millimes', () {
      expect(MoneyFormat.full(1245500), '1 245,500 DT');
      expect(MoneyFormat.full(1800000), '1 800,000 DT');
      expect(MoneyFormat.full(103790), '103,790 DT');
    });

    test('keeps the minus sign for expenses', () {
      expect(MoneyFormat.full(-2500), '-2,500 DT');
      expect(MoneyFormat.full(-33250), '-33,250 DT');
    });

    test('pads millimes to 3 digits', () {
      expect(MoneyFormat.full(5), '0,005 DT');
      expect(MoneyFormat.full(12050), '12,050 DT');
    });

    test('splits dinars and millimes for the big balance', () {
      expect(MoneyFormat.dinars(1245500), '1 245');
      expect(MoneyFormat.millimesPart(1245500), ',500 DT');
      expect(MoneyFormat.dinars(12345678000), '12 345 678');
    });
  });
}
