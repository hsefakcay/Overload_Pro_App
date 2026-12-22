import 'package:flutter_test/flutter_test.dart';
import 'package:overload_pro_app/core/enums/muscle_group.dart';
import 'package:overload_pro_app/features/exercise/domain/exercise_grouping.dart';
import 'package:overload_pro_app/product/models/exercise_model.dart';

ExerciseModel _ex(String id, String name, String? group) =>
    ExerciseModel(id: id, name: name, muscleGroup: group);

void main() {
  group('groupExercisesByMuscle', () {
    test('keeps muscle group order and sorts names inside a group', () {
      final result = groupExercisesByMuscle([
        _ex('1', 'Lat Pulldown', 'muscleGroupBack'),
        _ex('2', 'Pec Deck', 'muscleGroupChest'),
        _ex('3', 'Bench Press', 'muscleGroupChest'),
      ]);

      expect(result.keys, [MuscleGroup.chest, MuscleGroup.back]);
      expect(result[MuscleGroup.chest]!.map((e) => e.name), [
        'Bench Press',
        'Pec Deck',
      ]);
    });

    test('puts unknown groups last under null', () {
      final result = groupExercisesByMuscle([
        _ex('1', 'Mystery', null),
        _ex('2', 'Crunch', 'muscleGroupAbs'),
      ]);

      expect(result.keys, [MuscleGroup.abs, null]);
    });
  });

  group('exerciseMatchesQuery', () {
    test('matches case-insensitively and ignores surrounding spaces', () {
      final exercise = _ex('1', 'Bench Press', 'muscleGroupChest');

      expect(exerciseMatchesQuery(exercise, '  bench '), isTrue);
      expect(exerciseMatchesQuery(exercise, 'squat'), isFalse);
      expect(exerciseMatchesQuery(exercise, ''), isTrue);
    });
  });
}
