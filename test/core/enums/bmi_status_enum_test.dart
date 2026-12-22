import 'package:flutter_test/flutter_test.dart';
import 'package:overload_pro_app/core/enums/bmi_status_enum.dart';

void main() {
  group('BMIStatus.fromBMI', () {
    test('returns underweight below 18.5', () {
      expect(BMIStatus.fromBMI(18.4), BMIStatus.underweight);
    });

    test('returns normal from 18.5 up to 25', () {
      expect(BMIStatus.fromBMI(18.5), BMIStatus.normal);
      expect(BMIStatus.fromBMI(24.9), BMIStatus.normal);
    });

    test('returns overweight from 25 up to 30', () {
      expect(BMIStatus.fromBMI(25), BMIStatus.overweight);
      expect(BMIStatus.fromBMI(29.9), BMIStatus.overweight);
    });

    test('returns obese from 30', () {
      expect(BMIStatus.fromBMI(30), BMIStatus.obese);
    });
  });
}
