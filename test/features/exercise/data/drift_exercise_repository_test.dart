import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:overload_pro_app/core/enums/muscle_group.dart';
import 'package:overload_pro_app/features/exercise/data/drift_exercise_repository.dart';
import 'package:overload_pro_app/features/exercise/data/exercise_seed.dart';
import 'package:overload_pro_app/product/database/app_database.dart';

import '../../../helpers/database.dart';

void main() {
  late AppDatabase db;
  late DriftExerciseRepository repository;

  setUp(() async {
    db = await seededDatabase();
    repository = DriftExerciseRepository(db);
  });

  tearDown(() => db.close());

  test('watchExercises lists the seeded exercises', () async {
    final exercises = await repository.watchExercises().first;
    expect(
      exercises.map((e) => e.id),
      unorderedEquals(['bench_press', 'pull_up']),
    );
    final pullUp = exercises.firstWhere((e) => e.id == 'pull_up');
    expect(pullUp.nameIn('tr'), 'Barfiks');
    expect(pullUp.nameIn('en'), 'Pull-up');
    expect(pullUp.muscleGroup, MuscleGroup.back);
  });

  test('syncSeed updates names and keeps user data', () async {
    await (db.update(db.exercises)..where((e) => e.id.equals('pull_up'))).write(
      const ExercisesCompanion(isFavorite: Value(true)),
    );

    await repository.syncSeed(const [
      SeedExercise(
        slug: 'pull_up',
        nameEn: 'Pull-up',
        nameTr: 'Barfiks (geniş tutuş)',
        muscleGroup: MuscleGroup.back,
      ),
      SeedExercise(slug: 'squat', nameEn: 'Squat', nameTr: 'Squat'),
    ]);

    final rows = await db.select(db.exercises).get();
    final pullUp = rows.firstWhere((e) => e.id == 'pull_up');
    expect(pullUp.nameTr, 'Barfiks (geniş tutuş)');
    expect(pullUp.isFavorite, isTrue);
    expect(rows.map((e) => e.id), contains('squat'));
    // Exercises dropped from the seed are not deleted.
    expect(rows.map((e) => e.id), contains('bench_press'));
  });

  test('archived exercises are not listed', () async {
    await (db.update(db.exercises)..where((e) => e.id.equals('pull_up'))).write(
      ExercisesCompanion(archivedAt: Value(DateTime(2026))),
    );
    final exercises = await repository.watchExercises().first;
    expect(exercises.map((e) => e.id), ['bench_press']);
  });
}
