import 'package:flutter_test/flutter_test.dart';
import 'package:overload_pro_app/core/enums/set_type.dart';
import 'package:overload_pro_app/features/exercise/domain/set_extremes.dart';
import 'package:overload_pro_app/product/models/exercise_model.dart';
import 'package:overload_pro_app/product/models/set_model.dart';

SetModel _set(String id, double weight, int reps, int day) => SetModel(
  id: id,
  weightKg: weight,
  reps: reps,
  setType: SetType.rir1_2,
  exercise: const ExerciseModel(
    id: 'cable_crossover',
    nameEn: 'Cable Crossover',
  ),
  completedAt: DateTime(2026, 12, day),
);

void main() {
  final sets = [
    _set('a', 30, 12, 18),
    _set('b', 25, 12, 19),
    _set('c', 35, 8, 20),
    _set('d', 35, 10, 21),
    _set('e', 25, 10, 22),
  ];

  test('heaviestSet prefers more reps on equal weight', () {
    expect(heaviestSet(sets).id, 'd');
  });

  test('lightestSet prefers fewer reps on equal weight', () {
    expect(lightestSet(sets).id, 'e');
  });

  test('equal weight and reps fall back to the newest set', () {
    final same = [_set('old', 20, 10, 1), _set('new', 20, 10, 2)];
    expect(heaviestSet(same).id, 'new');
    expect(lightestSet(same).id, 'new');
  });

  test('latestSet returns the newest set', () {
    expect(latestSet(sets).id, 'e');
  });

  test('topSetPerDay keeps the heaviest set of each day, oldest first', () {
    final week = [
      _set('warm', 60, 10, 15),
      _set('top', 82.5, 5, 15),
      _set('warm2', 60, 10, 19),
      _set('top2', 85, 5, 19),
      _set('back-off', 80, 8, 19),
    ];
    expect(topSetPerDay(week).map((s) => s.id), ['top', 'top2']);
  });
}
