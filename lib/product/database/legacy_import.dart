import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:overload_pro_app/core/enums/muscle_group.dart';
import 'package:overload_pro_app/core/enums/set_type.dart';
import 'package:overload_pro_app/features/exercise/data/exercise_seed.dart';
import 'package:overload_pro_app/features/workout/domain/repositories/workout_repository.dart';
import 'package:overload_pro_app/product/database/app_database.dart';
import 'package:overload_pro_app/product/models/exercise_model.dart';
import 'package:overload_pro_app/product/models/set_model.dart';

/// Moves sets from the old sqflite database (one flat `workouts` table) into
/// the Drift database.
///
/// Runs once: on success the old file is renamed to `*.imported`, never
/// deleted, so nothing is lost if something goes wrong. The import is one
/// transaction; a failure leaves the Drift database untouched and the old
/// file in place for the next start.
class LegacyWorkoutImporter {
  LegacyWorkoutImporter({
    required this._db,
    required this._workouts,
    required List<SeedExercise> seed,
  }) : _slugByLegacyId = {
         for (final exercise in seed)
           for (final id in exercise.legacyIds) id: exercise.slug,
       };

  final AppDatabase _db;
  final WorkoutRepository _workouts;
  final Map<String, String> _slugByLegacyId;

  /// Imports [legacyFile] if it exists; returns the number of sets imported.
  Future<int> importFrom(File legacyFile) async {
    if (!legacyFile.existsSync()) return 0;

    final legacy = _LegacyDatabase(NativeDatabase(legacyFile));
    final List<QueryRow> rows;
    try {
      rows = await legacy.customSelect('SELECT * FROM workouts').get();
    } finally {
      await legacy.close();
    }

    await _db.transaction(() async {
      for (final row in rows) {
        final exercise = await _exerciseFor(row);
        await _workouts.addSet(
          SetModel(
            id: row.read<String>('id'),
            exercise: exercise,
            weightKg: row.read<double>('weight'),
            reps: row.read<int>('reps'),
            setType: _setType(row.readNullable<int>('setType')),
            completedAt: DateTime.parse(row.read<String>('date')),
            note: _blankToNull(row.readNullable<String>('notes')),
          ),
        );
      }
    });

    await legacyFile.rename('${legacyFile.path}.imported');
    return rows.length;
  }

  /// The catalogue exercise for the row, or a custom exercise built from the
  /// copy stored in the row when the id is unknown.
  Future<ExerciseModel> _exerciseFor(QueryRow row) async {
    final legacyId = row.read<String>('exerciseId');
    final slug = _slugByLegacyId[legacyId];
    if (slug != null) return ExerciseModel(id: slug, nameEn: slug);

    final name = row.read<String>('exerciseName');
    final id = 'legacy-$legacyId-${name.hashCode.toUnsigned(32)}';
    await _db
        .into(_db.exercises)
        .insert(
          ExercisesCompanion.insert(
            id: id,
            nameEn: name,
            nameTr: name,
            muscleGroup: Value(
              MuscleGroup.fromKey(
                row.readNullable<String>('exerciseMuscleGroup'),
              ),
            ),
            isCustom: const Value(true),
            createdAt: DateTime.now(),
          ),
          mode: InsertMode.insertOrIgnore,
        );
    return ExerciseModel(id: id, nameEn: name);
  }
}

SetType _setType(int? index) =>
    index != null && index >= 0 && index < SetType.values.length
    ? SetType.values[index]
    : SetType.rir1_2;

String? _blankToNull(String? value) =>
    value == null || value.trim().isEmpty ? null : value;

/// Read-only view of the old database. Its version matches the old sqflite
/// version (3), so opening it runs no migration.
class _LegacyDatabase extends GeneratedDatabase {
  _LegacyDatabase(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  Iterable<TableInfo<Table, dynamic>> get allTables => const [];

  @override
  MigrationStrategy get migration =>
      MigrationStrategy(onCreate: (_) async {}, onUpgrade: (_, _, _) async {});
}
