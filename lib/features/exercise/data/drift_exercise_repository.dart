import 'package:drift/drift.dart';
import 'package:overload_pro_app/features/exercise/data/exercise_seed.dart';
import 'package:overload_pro_app/features/exercise/domain/exercise_repository.dart';
import 'package:overload_pro_app/product/database/app_database.dart';
import 'package:overload_pro_app/product/models/exercise_model.dart';

/// [ExerciseRepository] backed by the Drift database.
class DriftExerciseRepository implements ExerciseRepository {
  DriftExerciseRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<ExerciseModel>> watchExercises() {
    final query = _db.select(_db.exercises)
      ..where((e) => e.archivedAt.isNull());
    return query.watch().map((rows) => rows.map(exerciseFromRow).toList());
  }

  /// Adds new built-in exercises and refreshes the names, muscle group,
  /// equipment and image of existing ones. User data (favourites, archive
  /// state, logs) is left alone.
  Future<void> syncSeed(List<SeedExercise> seed, {DateTime? now}) async {
    final createdAt = now ?? DateTime.now();
    await _db.batch((batch) {
      for (final exercise in seed) {
        batch.insert(
          _db.exercises,
          ExercisesCompanion.insert(
            id: exercise.slug,
            slug: Value(exercise.slug),
            nameEn: exercise.nameEn,
            nameTr: exercise.nameTr,
            muscleGroup: Value(exercise.muscleGroup),
            equipment: Value(exercise.equipment),
            imageAsset: Value(exercise.imageAsset),
            createdAt: createdAt,
          ),
          onConflict: DoUpdate(
            (_) => ExercisesCompanion(
              nameEn: Value(exercise.nameEn),
              nameTr: Value(exercise.nameTr),
              muscleGroup: Value(exercise.muscleGroup),
              equipment: Value(exercise.equipment),
              imageAsset: Value(exercise.imageAsset),
            ),
          ),
        );
      }
    });
  }
}

/// Maps a database row to the domain model.
ExerciseModel exerciseFromRow(ExerciseRow row) => ExerciseModel(
  id: row.id,
  nameEn: row.nameEn,
  nameTr: row.nameTr,
  muscleGroup: row.muscleGroup,
  equipment: row.equipment,
  imageAsset: row.imageAsset,
  imagePath: row.imagePath,
  isCustom: row.isCustom,
  archivedAt: row.archivedAt,
);
