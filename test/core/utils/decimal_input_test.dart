import 'package:flutter_test/flutter_test.dart';
import 'package:overload_pro_app/core/utils/decimal_input.dart';

void main() {
  group('parseDecimal', () {
    test('accepts a dot or a comma as the decimal separator', () {
      expect(parseDecimal('60.5'), 60.5);
      expect(parseDecimal('60,5'), 60.5);
      expect(parseDecimal(' 72 '), 72);
      expect(parseDecimal('60,'), 60);
      expect(parseDecimal(',5'), 0.5);
    });

    test('rejects text that is not a plain non-negative number', () {
      for (final input in ['', ' ', 'abc', '-5', '1.2.3', '1,2,3', '1e3']) {
        expect(parseDecimal(input), isNull, reason: input);
      }
      expect(parseDecimal('NaN'), isNull);
      expect(parseDecimal('Infinity'), isNull);
    });
  });

  test('formatDecimal uses the locale separator and drops trailing zeros', () {
    expect(formatDecimal(60, 'en'), '60');
    expect(formatDecimal(60.5, 'en'), '60.5');
    expect(formatDecimal(60.5, 'tr'), '60,5');
  });
}
