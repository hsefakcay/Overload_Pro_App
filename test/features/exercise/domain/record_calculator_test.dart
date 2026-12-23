import 'package:flutter_test/flutter_test.dart';
import 'package:overload_pro_app/core/enums/set_type.dart';
import 'package:overload_pro_app/features/exercise/domain/record_calculator.dart';
import 'package:overload_pro_app/product/models/exercise_model.dart';
import 'package:overload_pro_app/product/models/set_model.dart';

SetModel _set(String id, double weight, int reps, DateTime at) => SetModel(
  id: id,
  exercise: const ExerciseModel(id: 'bench_press', nameEn: 'Bench Press'),
  weightKg: weight,
  reps: reps,
  setType: SetType.rir1_2,
  completedAt: at,
);

void main() {
  group('epleyOneRepMax', () {
    test('uses w × (1 + reps / 30)', () {
      expect(epleyOneRepMax(100, 10), closeTo(133.33, 0.01));
      expect(epleyOneRepMax(80, 5), closeTo(93.33, 0.01));
    });

    test('a single rep is its own max and zero reps estimate nothing', () {
      expect(epleyOneRepMax(120, 1), 120);
      expect(epleyOneRepMax(120, 0), 0);
    });
  });

  test('volumeOf sums weight × reps', () {
    final day = DateTime(2026, 12, 22);
    expect(volumeOf([_set('a', 60, 10, day), _set('b', 80, 5, day)]), 1000);
    expect(volumeOf(const []), 0);
  });

  group('RecordCalculator.of', () {
    test('is null without sets', () {
      expect(RecordCalculator.of(const []), isNull);
    });

    test('finds heaviest, most reps, best 1RM and best day volume', () {
      final monday = DateTime(2026, 12, 21, 18);
      final friday = DateTime(2026, 12, 25, 18);
      final records = RecordCalculator.of([
        _set('warm-up', 60, 12, monday),
        _set('top', 100, 3, monday),
        _set('volume', 90, 8, friday),
        _set('volume-2', 90, 8, friday.add(const Duration(minutes: 3))),
      ])!;

      expect(records.heaviestSet.id, 'top');
      expect(records.mostRepsSet.id, 'warm-up');
      // 90 × (1 + 8/30) = 114 beats 100 × 1.1 = 110.
      expect(records.bestOneRepMaxSet.id, 'volume');
      expect(records.bestOneRepMax, closeTo(114, 0.01));
      // Friday: 2 × 720 = 1440; Monday: 720 + 300 = 1020.
      expect(records.bestDayVolume, 1440);
    });
  });
}
