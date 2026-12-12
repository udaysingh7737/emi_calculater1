import '../../core/format.dart';
import 'models.dart';

/// Either a parsed [value] or an [error] message for the user.
class ValidationResult<T> {
  const ValidationResult.valid(T this.value) : error = null;
  const ValidationResult.invalid(String this.error) : value = null;

  final T? value;
  final String? error;

  bool get isValid => error == null;
}

/// Turns what the user typed into checked numbers. Accepts `₹` and Indian
/// comma separators (`₹1,00,000`).
abstract final class LoanValidator {
  static const minAmount = 1000.0;
  static const maxAmount = 10000000.0; // ₹1 crore
  static const minRate = 0.0;
  static const maxRate = 36.0;
  static const minYears = 1;
  static const maxYears = 30;
  static const minMonths = 1;
  static const maxMonths = 360;

  static const requiredMessage = 'This field is required';
  static const invalidNumberMessage = 'Enter a valid number';

  static ValidationResult<double> amount(String text) {
    final parsed = _readNumber(text);
    final value = parsed.value;
    if (value == null) return parsed;
    if (value < minAmount) {
      return ValidationResult.invalid(
        'Minimum loan amount is ${formatInr(minAmount)}',
      );
    }
    if (value > maxAmount) {
      return ValidationResult.invalid(
        'Maximum loan amount is ${formatInr(maxAmount)}',
      );
    }
    return parsed;
  }

  static ValidationResult<double> rate(String text) {
    final parsed = _readNumber(text);
    final value = parsed.value;
    if (value == null) return parsed;
    if (value < minRate) {
      return const ValidationResult.invalid("Interest rate can't be negative");
    }
    if (value > maxRate) {
      return ValidationResult.invalid(
        "Interest rate can't be more than ${trimDecimals(maxRate)}%",
      );
    }
    return parsed;
  }

  /// Checks a tenure typed in [unit] and returns it in months.
  static ValidationResult<int> tenureMonths(String text, TenureUnit unit) {
    final parsed = _readNumber(text);
    final value = parsed.value;
    if (value == null) return ValidationResult.invalid(parsed.error!);

    final inYears = unit == TenureUnit.years;
    if (value != value.truncateToDouble()) {
      return ValidationResult.invalid(
        inYears ? 'Enter whole years' : 'Enter whole months',
      );
    }
    final count = value.toInt();
    final min = inYears ? minYears : minMonths;
    final max = inYears ? maxYears : maxMonths;
    final unitName = inYears ? 'year' : 'month';
    if (count < min) {
      return ValidationResult.invalid('Minimum tenure is $min $unitName');
    }
    if (count > max) {
      return ValidationResult.invalid('Maximum tenure is $max ${unitName}s');
    }
    return ValidationResult.valid(inYears ? count * 12 : count);
  }

  static ValidationResult<double> _readNumber(String text) {
    if (cleanNumberText(text).isEmpty) {
      return const ValidationResult.invalid(requiredMessage);
    }
    final value = parseNumber(text);
    return value == null
        ? const ValidationResult.invalid(invalidNumberMessage)
        : ValidationResult.valid(value);
  }
}
