import 'package:overload_pro_app/core/enums/muscle_group.dart';
import 'package:overload_pro_app/product/models/exercise_model.dart';

/// Groups [exercises] by muscle group.
///
/// Groups follow [MuscleGroup] order, exercises inside a group are sorted by
/// name, and exercises with an unknown group are collected under `null` at
/// the end. Empty groups are omitted.
Map<MuscleGroup?, List<ExerciseModel>> groupExercisesByMuscle(
  Iterable<ExerciseModel> exercises,
) {
  final buckets = <MuscleGroup?, List<ExerciseModel>>{};
  for (final exercise in exercises) {
    (buckets[MuscleGroup.fromKey(exercise.muscleGroup)] ??= []).add(exercise);
  }

  int byName(ExerciseModel a, ExerciseModel b) =>
      a.name.toLowerCase().compareTo(b.name.toLowerCase());

  return {
    for (final group in <MuscleGroup?>[...MuscleGroup.values, null])
      if (buckets[group] case final list?) group: list..sort(byName),
  };
}

/// Whether [exercise] matches the free-text [query] (case-insensitive).
bool exerciseMatchesQuery(ExerciseModel exercise, String query) {
  final q = query.trim().toLowerCase();
  return q.isEmpty || exercise.name.toLowerCase().contains(q);
}
