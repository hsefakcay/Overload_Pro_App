import 'package:overload_pro_app/core/enums/muscle_group.dart';
import 'package:overload_pro_app/product/models/exercise_model.dart';

/// Groups [exercises] by muscle group.
///
/// Groups follow [MuscleGroup] order, exercises inside a group are sorted by
/// their name in [languageCode], and exercises with no group are collected
/// under `null` at the end. Empty groups are omitted.
Map<MuscleGroup?, List<ExerciseModel>> groupExercisesByMuscle(
  Iterable<ExerciseModel> exercises,
  String languageCode,
) {
  final buckets = <MuscleGroup?, List<ExerciseModel>>{};
  for (final exercise in exercises) {
    (buckets[exercise.muscleGroup] ??= []).add(exercise);
  }

  int byName(ExerciseModel a, ExerciseModel b) => a
      .nameIn(languageCode)
      .toLowerCase()
      .compareTo(b.nameIn(languageCode).toLowerCase());

  return {
    for (final group in <MuscleGroup?>[...MuscleGroup.values, null])
      if (buckets[group] case final list?) group: list..sort(byName),
  };
}

/// Whether the English or Turkish name of [exercise] contains [query],
/// ignoring case.
bool exerciseMatchesQuery(ExerciseModel exercise, String query) {
  final q = query.trim().toLowerCase();
  return q.isEmpty ||
      exercise.nameEn.toLowerCase().contains(q) ||
      exercise.nameTr.toLowerCase().contains(q);
}
