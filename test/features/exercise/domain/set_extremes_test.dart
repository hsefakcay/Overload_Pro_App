import 'package:flutter_test/flutter_test.dart';
import 'package:overload_pro_app/core/enums/set_type.dart';
import 'package:overload_pro_app/features/exercise/domain/set_extremes.dart';
import 'package:overload_pro_app/product/models/exercise_model.dart';
import 'package:overload_pro_app/product/models/set_model.dart';

SetModel _set(String id, double weight, int reps, int day) => SetModel(
      id: id,
      weight: weight,
      reps: reps,
      setType: SetType.rir1_2,
      exercise: const ExerciseModel(id: '5', name: 'Cable Crossover'),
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
}
