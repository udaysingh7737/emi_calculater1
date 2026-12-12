import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/format.dart';
import '../domain/emi_calculator.dart';
import '../domain/loan_validator.dart';
import '../domain/models.dart';

@immutable
class EmiState {
  const EmiState({
    required this.amountText,
    required this.rateText,
    required this.tenureText,
    required this.tenureUnit,
    this.amountError,
    this.rateError,
    this.tenureError,
    this.amount,
    this.rate,
    this.tenureMonths,
    this.result,
    this.tips = const [],
  });

  // Exactly what each field shows, kept even when it is invalid.
  final String amountText;
  final String rateText;
  final String tenureText;
  final TenureUnit tenureUnit;

  final String? amountError;
  final String? rateError;
  final String? tenureError;

  // Parsed value of each field, or null while that field is invalid.
  final double? amount;
  final double? rate;
  final int? tenureMonths;

  /// Null whenever any field is invalid, so an old result is never shown
  /// next to inputs it doesn't belong to.
  final EmiResult? result;
  final List<SavingsTip> tips;

  bool get isValid => result != null;

  LoanInput? get input => isValid
      ? LoanInput(
          principal: amount!,
          annualRate: rate!,
          tenureMonths: tenureMonths!,
        )
      : null;

  /// The preset matching the current inputs, if any.
  LoanPreset? get activePreset {
    final current = input;
    for (final preset in LoanPreset.values) {
      if (preset.input == current) return preset;
    }
    return null;
  }
}

/// Holds the calculator's state. Every change re-validates all three fields
/// and recalculates, which is cheap (well under a millisecond, even with the
/// savings tips).
///
/// Savings tips run on the UI isolate on purpose: they take ~15 µs, far less
/// than the cost of starting an isolate on Android, and on Web `compute()`
/// runs on the same thread anyway.
class EmiCubit extends Cubit<EmiState> {
  EmiCubit({LoanPreset preset = LoanPreset.home})
    : super(
        _evaluate(
          amountText: formatAmountInput(preset.amount),
          rateText: trimDecimals(preset.annualRate),
          tenureText: '${preset.years}',
          tenureUnit: TenureUnit.years,
        ),
      );

  void amountChanged(String text) {
    if (text == state.amountText) return;
    emit(_update(amountText: text));
  }

  void rateChanged(String text) {
    if (text == state.rateText) return;
    emit(_update(rateText: text));
  }

  /// [text] is in the current [EmiState.tenureUnit].
  void tenureChanged(String text) {
    if (text == state.tenureText) return;
    emit(_update(tenureText: text));
  }

  /// Converts a valid tenure to the new unit. Months that aren't whole years
  /// are rounded to the nearest year (at least 1). Invalid text is kept as it
  /// is and checked again against the new unit.
  void tenureUnitChanged(TenureUnit unit) {
    if (unit == state.tenureUnit) return;
    final months = state.tenureMonths;
    final text = months == null
        ? state.tenureText
        : unit == TenureUnit.months
        ? '$months'
        : '${math.max(1, (months / 12).round())}';
    emit(_update(tenureText: text, tenureUnit: unit));
  }

  void presetSelected(LoanPreset preset) {
    emit(
      _update(
        amountText: formatAmountInput(preset.amount),
        rateText: trimDecimals(preset.annualRate),
        tenureText: state.tenureUnit == TenureUnit.years
            ? '${preset.years}'
            : '${preset.years * 12}',
      ),
    );
  }

  EmiState _update({
    String? amountText,
    String? rateText,
    String? tenureText,
    TenureUnit? tenureUnit,
  }) {
    return _evaluate(
      amountText: amountText ?? state.amountText,
      rateText: rateText ?? state.rateText,
      tenureText: tenureText ?? state.tenureText,
      tenureUnit: tenureUnit ?? state.tenureUnit,
    );
  }

  static EmiState _evaluate({
    required String amountText,
    required String rateText,
    required String tenureText,
    required TenureUnit tenureUnit,
  }) {
    final amount = LoanValidator.amount(amountText);
    final rate = LoanValidator.rate(rateText);
    final tenure = LoanValidator.tenureMonths(tenureText, tenureUnit);

    EmiResult? result;
    var tips = const <SavingsTip>[];
    if (amount.isValid && rate.isValid && tenure.isValid) {
      final input = LoanInput(
        principal: amount.value!,
        annualRate: rate.value!,
        tenureMonths: tenure.value!,
      );
      result = EmiCalculator.calculate(input);
      tips = EmiCalculator.savingsTips(input, base: result);
    }

    return EmiState(
      amountText: amountText,
      rateText: rateText,
      tenureText: tenureText,
      tenureUnit: tenureUnit,
      amountError: amount.error,
      rateError: rate.error,
      tenureError: tenure.error,
      amount: amount.value,
      rate: rate.value,
      tenureMonths: tenure.value,
      result: result,
      tips: tips,
    );
  }
}
