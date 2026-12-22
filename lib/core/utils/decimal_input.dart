import 'package:intl/intl.dart';

final _decimalPattern = RegExp(r'^(\d+([.,]\d*)?|[.,]\d+)$');

/// Parses a non-negative decimal typed by the user.
///
/// Accepts both `.` and `,` as the decimal separator, since Turkish keyboards
/// type `60,5`. Returns null for anything else, including the `NaN`,
/// `Infinity` and exponent forms that [double.tryParse] would accept.
double? parseDecimal(String input) {
  final text = input.trim();
  if (!_decimalPattern.hasMatch(text)) return null;
  return double.parse(text.replaceAll(',', '.'));
}

/// Formats [value] for an input field in [locale], without trailing zeros
/// (`60`, `60.5` in English, `60,5` in Turkish).
String formatDecimal(double value, String locale) =>
    NumberFormat('0.##', locale).format(value);
