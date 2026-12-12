// Pure Dart: no Flutter imports in the domain layer.

enum TenureUnit { years, months }

/// Starting values for common loan types. The user can change every field
/// after picking one.
enum LoanPreset {
  personal(amount: 300000, annualRate: 12, years: 3),
  car(amount: 800000, annualRate: 9.5, years: 5),
  home(amount: 3000000, annualRate: 8.5, years: 20);

  const LoanPreset({
    required this.amount,
    required this.annualRate,
    required this.years,
  });

  final double amount;
  final double annualRate;
  final int years;

  LoanInput get input => LoanInput(
    principal: amount,
    annualRate: annualRate,
    tenureMonths: years * 12,
  );
}

/// A valid loan to calculate.
class LoanInput {
  const LoanInput({
    required this.principal,
    required this.annualRate,
    required this.tenureMonths,
  });

  /// Loan amount in rupees.
  final double principal;

  /// Yearly interest rate in percent, e.g. `6.3` for 6.3% p.a.
  final double annualRate;

  final int tenureMonths;

  /// `r` in the EMI formula: 6.3% p.a. → 0.00525.
  double get monthlyRate => annualRate / 12 / 100;

  @override
  bool operator ==(Object other) =>
      other is LoanInput &&
      other.principal == principal &&
      other.annualRate == annualRate &&
      other.tenureMonths == tenureMonths;

  @override
  int get hashCode => Object.hash(principal, annualRate, tenureMonths);

  @override
  String toString() =>
      'LoanInput(principal: $principal, annualRate: $annualRate, '
      'tenureMonths: $tenureMonths)';
}

/// One month of the repayment schedule.
class AmortizationRow {
  const AmortizationRow({
    required this.period,
    required this.openingBalance,
    required this.payment,
    required this.principal,
    required this.interest,
    required this.closingBalance,
  });

  /// Installment number, starting at 1.
  final int period;

  /// Loan outstanding at the start of the period.
  final double openingBalance;

  /// Amount paid in the period: the EMI, plus any extra payment.
  final double payment;

  /// Part of [payment] that reduces the loan.
  final double principal;

  /// Part of [payment] that is interest.
  final double interest;

  /// Loan outstanding at the end of the period.
  final double closingBalance;
}

/// EMI, totals and month-by-month schedule for a loan.
class EmiResult {
  const EmiResult({
    required this.emi,
    required this.principal,
    required this.totalInterest,
    required this.schedule,
  });

  /// The regular monthly installment, unrounded.
  final double emi;
  final double principal;
  final double totalInterest;

  /// Monthly rows. Its length is the number of installments actually paid.
  final List<AmortizationRow> schedule;

  double get totalPayable => principal + totalInterest;

  /// Share of the total payable that is principal, from 0 to 1.
  double get principalShare => principal / totalPayable;

  /// Total interest as a percentage of the loan amount.
  double get interestPercentOfLoan => totalInterest / principal * 100;
}

enum SavingsTipKind { extraEmiEveryYear, emiStepUpEveryYear, extraEveryMonth }

/// A prepayment idea and what it would save on the current loan.
class SavingsTip {
  const SavingsTip({
    required this.kind,
    required this.interestSaved,
    required this.monthsSaved,
  });

  final SavingsTipKind kind;
  final double interestSaved;

  /// How many fewer installments the loan takes.
  final int monthsSaved;
}
