import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:overload_pro_app/core/enums/muscle_group.dart';
import 'package:overload_pro_app/features/exercise/data/drift_exercise_repository.dart';
import 'package:overload_pro_app/features/exercise/data/exercise_seed.dart';
import 'package:overload_pro_app/product/database/app_database.dart';

/// Fresh in-memory database.
AppDatabase memoryDatabase() => AppDatabase(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

/// A small catalogue for tests.
const testSeed = [
  SeedExercise(
    slug: 'bench_press',
    nameEn: 'Bench Press',
    nameTr: 'Bench Press',
    muscleGroup: MuscleGroup.chest,
    imageAsset: 'assets/exercises/bench_press.webp',
    legacyIds: ['1'],
  ),
  SeedExercise(
    slug: 'pull_up',
    nameEn: 'Pull-up',
    nameTr: 'Barfiks',
    muscleGroup: MuscleGroup.back,
    legacyIds: ['9'],
  ),
];

/// In-memory database holding [testSeed].
Future<AppDatabase> seededDatabase() async {
  final db = memoryDatabase();
  await DriftExerciseRepository(db).syncSeed(testSeed);
  return db;
}
