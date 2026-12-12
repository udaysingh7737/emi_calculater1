// Pure Dart on purpose: the domain layer imports this file, so it must not
// depend on Flutter. Text-field input formatters live in the UI layer.
import 'dart:async';
import 'dart:math' as math;

/// Groups a plain digit string the Indian way: `1234567` → `12,34,567`.
String groupIndian(String digits) {
  if (digits.length <= 3) return digits;
  final head = digits.substring(0, digits.length - 3);
  final tail = digits.substring(digits.length - 3);
  final groups = <String>[];
  for (var end = head.length; end > 0; end -= 2) {
    groups.insert(0, head.substring(math.max(0, end - 2), end));
  }
  return '${groups.join(',')},$tail';
}

/// `₹12,34,567` (whole rupees), or with [decimals] places: `₹1,947.26`.
String formatInr(num value, {int decimals = 0}) {
  if (!value.isFinite) return '₹—';
  final fixed = value.abs().toStringAsFixed(decimals);
  final dot = fixed.indexOf('.');
  final whole = dot == -1 ? fixed : fixed.substring(0, dot);
  final fraction = dot == -1 ? '' : fixed.substring(dot);
  final sign = value < 0 && double.parse(fixed) != 0 ? '-' : '';
  return '$sign₹${groupIndian(whole)}$fraction';
}

/// Short form for large amounts: `₹6.17 L`, `₹1 Cr`. Below one lakh it is
/// the same as [formatInr].
String formatInrCompact(num value) {
  if (!value.isFinite) return '₹—';
  final abs = value.abs();
  final sign = value < 0 ? '-' : '';
  if (abs >= 1e7) return '$sign₹${trimDecimals(abs / 1e7)} Cr';
  if (abs >= 1e5) return '$sign₹${trimDecimals(abs / 1e5)} L';
  return formatInr(value);
}

/// The text an amount field shows: `3000000` → `30,00,000`.
String formatAmountInput(num value) => groupIndian(value.round().toString());

/// `8.50` → `8.5`, `9.0` → `9`, `8.125` → `8.13` (with [maxDecimals] = 2).
String trimDecimals(num value, [int maxDecimals = 2]) {
  var text = value.toStringAsFixed(maxDecimals);
  if (text.contains('.')) {
    text = text.replaceFirst(RegExp(r'0+$'), '');
    if (text.endsWith('.')) text = text.substring(0, text.length - 1);
  }
  return text;
}

/// `240` → `20 yrs`, `39` → `3 yrs 3 mo`, `1` → `1 mo`.
String formatTenure(int months) {
  final years = months ~/ 12;
  final rest = months % 12;
  final parts = [
    if (years > 0) '$years ${years == 1 ? 'yr' : 'yrs'}',
    if (rest > 0) '$rest mo',
  ];
  return parts.isEmpty ? '0 mo' : parts.join(' ');
}

/// Removes the rupee sign, comma separators and spaces:
/// `₹1,00,000` → `100000`.
String cleanNumberText(String text) => text.replaceAll(RegExp(r'[₹,\s]'), '');

// Digits with at most one decimal point. Deliberately stricter than
// double.tryParse, which also accepts "1e5", "-3", "NaN" and "Infinity".
final _plainNumber = RegExp(r'^(\d+\.?\d*|\.\d+)$');

/// Reads a number typed or pasted by the user (`₹1,00,000`, `6.3`).
/// Returns null when the text is empty or is not a plain non-negative number.
double? parseNumber(String text) {
  final cleaned = cleanNumberText(text);
  if (!_plainNumber.hasMatch(cleaned)) return null;
  return double.parse(cleaned);
}

/// Runs only the last action passed to [run], once [delay] has passed with no
/// newer call. Used so dragging a slider doesn't recalculate on every frame.
class Debouncer {
  Debouncer({this.delay = const Duration(milliseconds: 150)});

  final Duration delay;
  Timer? _timer;
  void Function()? _pending;

  void run(void Function() action) {
    _timer?.cancel();
    _pending = action;
    _timer = Timer(delay, flush);
  }

  /// Runs the waiting action now, if there is one.
  void flush() {
    _timer?.cancel();
    _timer = null;
    final action = _pending;
    _pending = null;
    action?.call();
  }

  /// Drops the waiting action without running it.
  void cancel() {
    _timer?.cancel();
    _timer = null;
    _pending = null;
  }

  void dispose() => cancel();
}
