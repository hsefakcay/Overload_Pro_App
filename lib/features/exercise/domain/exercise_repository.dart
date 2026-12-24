import 'package:overload_pro_app/product/models/exercise_model.dart';

/// Read access to the exercise catalogue.
// Custom exercises (Faz 2) add the write side.
// ignore: one_member_abstracts
abstract interface class ExerciseRepository {
  /// Exercises that are not archived, updated as the catalogue changes.
  Stream<List<ExerciseModel>> watchExercises();
}
