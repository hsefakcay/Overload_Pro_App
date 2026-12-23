import 'package:flutter_test/flutter_test.dart';
import 'package:overload_pro_app/core/enums/muscle_group.dart';
import 'package:overload_pro_app/features/exercise/domain/exercise_grouping.dart';
import 'package:overload_pro_app/product/models/exercise_model.dart';

ExerciseModel _ex(
  String id,
  String name,
  MuscleGroup? group, {
  String? nameTr,
}) => ExerciseModel(id: id, nameEn: name, nameTr: nameTr, muscleGroup: group);

void main() {
  group('groupExercisesByMuscle', () {
    test('keeps muscle group order and sorts names inside a group', () {
      final result = groupExercisesByMuscle([
        _ex('1', 'Lat Pulldown', MuscleGroup.back),
        _ex('2', 'Pec Deck', MuscleGroup.chest),
        _ex('3', 'Bench Press', MuscleGroup.chest),
      ], 'en');

      expect(result.keys, [MuscleGroup.chest, MuscleGroup.back]);
      expect(result[MuscleGroup.chest]!.map((e) => e.nameEn), [
        'Bench Press',
        'Pec Deck',
      ]);
    });

    test('sorts by the name in the given language', () {
      final result = groupExercisesByMuscle([
        _ex('1', 'Crunch', MuscleGroup.abs, nameTr: 'Mekik'),
        _ex('2', 'Leg Raise', MuscleGroup.abs, nameTr: 'Bacak Kaldırma'),
      ], 'tr');

      expect(result[MuscleGroup.abs]!.map((e) => e.nameTr), [
        'Bacak Kaldırma',
        'Mekik',
      ]);
    });

    test('puts exercises without a group last under null', () {
      final result = groupExercisesByMuscle([
        _ex('1', 'Mystery', null),
        _ex('2', 'Crunch', MuscleGroup.abs),
      ], 'en');

      expect(result.keys, [MuscleGroup.abs, null]);
    });
  });

  group('exerciseMatchesQuery', () {
    test('matches case-insensitively and ignores surrounding spaces', () {
      final exercise = _ex('1', 'Bench Press', MuscleGroup.chest);

      expect(exerciseMatchesQuery(exercise, '  bench '), isTrue);
      expect(exerciseMatchesQuery(exercise, 'squat'), isFalse);
      expect(exerciseMatchesQuery(exercise, ''), isTrue);
    });

    test('matches the Turkish name too', () {
      final exercise = _ex('1', 'Pull-up', MuscleGroup.back, nameTr: 'Barfiks');

      expect(exerciseMatchesQuery(exercise, 'barf'), isTrue);
      expect(exerciseMatchesQuery(exercise, 'pull'), isTrue);
    });
  });
}
