import 'package:equatable/equatable.dart';

import '../../../../core/utils/money_format.dart';

/// What has been typed on the Quick add keypad, kept as text so "18,7"
/// stays "18,7" while typing (and not 18,700).
class AmountInput extends Equatable {
  /// Digits before the comma, without leading zeros. Empty means 0.
  final String dinars;

  /// Digits after the comma (0 to 3). Null while no comma was typed.
  final String? millimes;

  const AmountInput({this.dinars = '', this.millimes});

  /// Starts from a saved amount when editing: -18750 -> "18" and "750".
  factory AmountInput.fromMillimes(int millimes) {
    final value = millimes.abs();
    final whole = value ~/ 1000;
    final rest = value % 1000;
    return AmountInput(
      dinars: whole == 0 ? '' : whole.toString(),
      millimes: rest == 0 ? null : rest.toString().padLeft(3, '0'),
    );
  }

  /// Up to 9 999 999 DT, more than enough for a daily expense.
  static const int maxDinarDigits = 7;

  AmountInput digit(int value) {
    assert(value >= 0 && value <= 9);
    final typedMillimes = millimes;

    if (typedMillimes != null) {
      if (typedMillimes.length >= 3) return this;
      return AmountInput(dinars: dinars, millimes: '$typedMillimes$value');
    }

    if (dinars.length >= maxDinarDigits) return this;
    if (dinars.isEmpty && value == 0) return this;
    return AmountInput(dinars: '$dinars$value');
  }

  AmountInput comma() {
    if (millimes != null) return this;
    return AmountInput(dinars: dinars, millimes: '');
  }

  AmountInput backspace() {
    final typedMillimes = millimes;
    if (typedMillimes != null) {
      if (typedMillimes.isEmpty) return AmountInput(dinars: dinars);
      return AmountInput(
        dinars: dinars,
        millimes: typedMillimes.substring(0, typedMillimes.length - 1),
      );
    }
    if (dinars.isEmpty) return this;
    return AmountInput(dinars: dinars.substring(0, dinars.length - 1));
  }

  /// The amount in millimes: "18,75" -> 18750.
  int get value {
    final whole = int.tryParse(dinars) ?? 0;
    final rest = int.parse((millimes ?? '').padRight(3, '0'));
    return whole * 1000 + rest;
  }

  bool get isEmpty => value == 0;

  /// Big part of the display: "18", "1 245".
  String get dinarsLabel =>
      MoneyFormat.dinars((int.tryParse(dinars) ?? 0) * 1000);

  /// Millimes digits typed so far ("75" for 18,75).
  String get typedMillimes => millimes ?? '';

  /// Zeros still missing to reach 3 digits, shown lighter ("0" for 18,75).
  String get missingMillimes => '0' * (3 - typedMillimes.length);

  @override
  List<Object?> get props => [dinars, millimes];
}
