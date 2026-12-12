import 'dart:math' as math;

import 'models.dart';

/// Loan maths. Pure functions: same input, same output, no state.
///
/// Values are kept unrounded here. Rounding happens only when displaying.
abstract final class EmiCalculator {
  /// Savings tips that save this much or less are not shown.
  static const minimumSavingToShow = 500.0;

  /// The fixed amount used by the "pay extra every month" tip.
  static const extraPaymentPerMonth = 1000.0;

  /// The yearly EMI increase used by the "step-up" tip, in percent.
  static const emiStepUpPercent = 5.0;

  /// Below this, a remaining balance counts as fully paid (₹0.01).
  static const _paidOffTolerance = 0.01;

  /// `EMI = P × r × (1+r)^n / ((1+r)^n − 1)`, or `P / n` at 0% interest
  /// (the formula would divide 0 by 0 there).
  ///
  /// Throws [ArgumentError] for values that would give a meaningless result.
  static double monthlyEmi(LoanInput input) {
    _checkInput(input);
    final p = input.principal;
    final r = input.monthlyRate;
    final n = input.tenureMonths;
    if (r == 0) return p / n;
    final growth = math.pow(1 + r, n).toDouble();
    return p * r * growth / (growth - 1);
  }

  /// EMI, totals and the monthly schedule.
  static EmiResult calculate(LoanInput input) =>
      _resultFrom(input, monthlyEmi(input), _amortize(input));

  /// The loan repaid with extra payments on top of the EMI.
  ///
  /// Assumptions (also shown in the app):
  /// - Interest is charged monthly on the opening balance.
  /// - Extra money is paid together with that month's EMI and goes fully to
  ///   principal. The EMI is not reduced, so the loan closes sooner.
  /// - [extraEmiEveryYear]: one extra EMI with installments 12, 24, 36, …
  /// - [emiStepUpPercent]: the EMI rises by this percent at the start of each
  ///   loan year (installments 13, 25, …), compounding.
  /// - [extraEveryMonth]: added to every installment.
  static EmiResult simulatePrepayment(
    LoanInput input, {
    bool extraEmiEveryYear = false,
    double emiStepUpPercent = 0,
    double extraEveryMonth = 0,
  }) {
    if (emiStepUpPercent < 0 || extraEveryMonth < 0) {
      throw ArgumentError('Extra payments cannot be negative');
    }
    final emi = monthlyEmi(input);
    final schedule = _amortize(
      input,
      extraEmiEveryYear: extraEmiEveryYear,
      emiStepUpPercent: emiStepUpPercent,
      extraEveryMonth: extraEveryMonth,
    );
    return _resultFrom(input, emi, schedule);
  }

  /// Prepayment ideas that save more than [minimumSavingToShow], biggest
  /// saving first.
  static List<SavingsTip> savingsTips(LoanInput input, {EmiResult? base}) {
    final baseline = base ?? calculate(input);

    SavingsTip tip(SavingsTipKind kind, EmiResult simulated) => SavingsTip(
      kind: kind,
      interestSaved: baseline.totalInterest - simulated.totalInterest,
      monthsSaved: baseline.schedule.length - simulated.schedule.length,
    );

    return [
        tip(
          SavingsTipKind.extraEmiEveryYear,
          simulatePrepayment(input, extraEmiEveryYear: true),
        ),
        tip(
          SavingsTipKind.emiStepUpEveryYear,
          simulatePrepayment(input, emiStepUpPercent: emiStepUpPercent),
        ),
        tip(
          SavingsTipKind.extraEveryMonth,
          simulatePrepayment(input, extraEveryMonth: extraPaymentPerMonth),
        ),
      ].where((tip) => tip.interestSaved > minimumSavingToShow).toList()
      ..sort((a, b) => b.interestSaved.compareTo(a.interestSaved));
  }

  /// One loop for both the normal schedule and prepayment simulations, so
  /// they can never disagree. It runs at most `tenureMonths` times, so it
  /// always ends, and never past the original tenure.
  static List<AmortizationRow> _amortize(
    LoanInput input, {
    bool extraEmiEveryYear = false,
    double emiStepUpPercent = 0,
    double extraEveryMonth = 0,
  }) {
    final emi = monthlyEmi(input);
    final r = input.monthlyRate;
    final n = input.tenureMonths;
    final rows = <AmortizationRow>[];
    var balance = input.principal;

    for (var month = 1; month <= n && balance > 0; month++) {
      final interest = balance * r;
      final owed = balance + interest;
      final loanYear = (month - 1) ~/ 12; // 0 for installments 1–12

      var payment =
          emi * math.pow(1 + emiStepUpPercent / 100, loanYear) +
          extraEveryMonth;
      if (extraEmiEveryYear && month % 12 == 0) payment += emi;

      // Final installment: pay exactly what is left. This absorbs
      // floating-point leftovers in the last month and stops extra payments
      // from overshooting the balance.
      if (month == n || payment >= owed - _paidOffTolerance) payment = owed;

      rows.add(
        AmortizationRow(
          period: month,
          openingBalance: balance,
          payment: payment,
          principal: payment - interest,
          interest: interest,
          closingBalance: owed - payment,
        ),
      );
      balance = owed - payment;
    }
    return rows;
  }

  static EmiResult _resultFrom(
    LoanInput input,
    double emi,
    List<AmortizationRow> schedule,
  ) {
    return EmiResult(
      emi: emi,
      principal: input.principal,
      totalInterest: _sum(schedule, (row) => row.interest),
      schedule: schedule,
    );
  }

  static double _sum(
    List<AmortizationRow> rows,
    double Function(AmortizationRow row) value,
  ) => rows.fold(0.0, (sum, row) => sum + value(row));

  static void _checkInput(LoanInput input) {
    if (!input.principal.isFinite || input.principal <= 0) {
      throw ArgumentError.value(input.principal, 'principal', 'must be > 0');
    }
    if (!input.annualRate.isFinite || input.annualRate < 0) {
      throw ArgumentError.value(input.annualRate, 'annualRate', 'must be ≥ 0');
    }
    if (input.tenureMonths <= 0) {
      throw ArgumentError.value(
        input.tenureMonths,
        'tenureMonths',
        'must be > 0',
      );
    }
  }
}
