import 'package:flutter_test/flutter_test.dart';
import 'package:overload_pro_app/core/enums/set_type.dart';
import 'package:overload_pro_app/features/history/domain/exercise_history.dart';
import 'package:overload_pro_app/product/models/exercise_model.dart';
import 'package:overload_pro_app/product/models/set_model.dart';

const _bench = ExerciseModel(id: '1', name: 'Bench Press');
const _cable = ExerciseModel(id: '2', name: 'Cable Crossover');

SetModel _set(
  String id,
  ExerciseModel exercise,
  DateTime at, {
  double weight = 60,
}) =>
    SetModel(
      id: id,
      weight: weight,
      reps: 8,
      setType: SetType.rir1_2,
      exercise: exercise,
      completedAt: at,
    );

void main() {
  final sets = [
    _set('a', _bench, DateTime(2026, 12, 20, 18), weight: 80),
    _set('b', _cable, DateTime(2026, 12, 21, 18, 5)),
    _set('c', _bench, DateTime(2026, 12, 21, 18), weight: 70),
    _set('d', _bench, DateTime(2026, 12, 21, 18, 10), weight: 75),
  ];

  group('groupSetsByExercise', () {
    final histories = groupSetsByExercise(sets);

    test('puts the most recently trained exercise first', () {
      expect(histories.map((h) => h.exercise.name), [
        'Bench Press',
        'Cable Crossover',
      ]);
    });

    test('exposes the last set, the last session and the best weight', () {
      final bench = histories.first;
      expect(bench.lastSet.id, 'd');
      expect(bench.lastSessionSets.map((s) => s.id), ['d', 'c']);
      expect(bench.bestWeight, 80);
    });

    test('groups old records without an id by name', () {
      const unnamed = ExerciseModel(id: '', name: 'Squat');
      final grouped = groupSetsByExercise([
        _set('x', unnamed, DateTime(2026)),
        _set('y', unnamed, DateTime(2026, 2)),
      ]);
      expect(grouped, hasLength(1));
      expect(grouped.single.sets.map((s) => s.id), ['y', 'x']);
    });
  });

  test('groupSetsByDay lists newest day first, sets in logged order', () {
    final days = groupSetsByDay(sets.where((s) => s.exercise == _bench));
    expect(
      days.map((d) => d.day),
      [DateTime(2026, 12, 21), DateTime(2026, 12, 20)],
    );
    expect(days.first.sets.map((s) => s.id), ['c', 'd']);
  });
}
