import 'package:drift/drift.dart';
import 'package:overload_pro_app/features/exercise/data/drift_exercise_repository.dart';
import 'package:overload_pro_app/features/workout/domain/repositories/workout_repository.dart';
import 'package:overload_pro_app/product/database/app_database.dart';
import 'package:overload_pro_app/product/models/set_model.dart';
import 'package:uuid/uuid.dart';

/// [WorkoutRepository] backed by the Drift database.
class DriftWorkoutRepository implements WorkoutRepository {
  DriftWorkoutRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  @override
  Stream<List<SetModel>> watchSets() {
    final query =
        _db.select(_db.workoutSets).join([
          innerJoin(
            _db.exerciseLogs,
            _db.exerciseLogs.id.equalsExp(_db.workoutSets.logId),
          ),
          innerJoin(
            _db.exercises,
            _db.exercises.id.equalsExp(_db.exerciseLogs.exerciseId),
          ),
        ])..orderBy([
          OrderingTerm.desc(_db.workoutSets.completedAt),
          OrderingTerm.desc(_db.workoutSets.orderIndex),
        ]);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          _setFromRow(
            row.readTable(_db.workoutSets),
            row.readTable(_db.exercises),
          ),
      ],
    );
  }

  @override
  Future<void> addSet(SetModel set) => _db.transaction(() async {
    final logId = await _logFor(set.exercise.id, set.completedAt);
    await _db
        .into(_db.workoutSets)
        .insert(
          WorkoutSetsCompanion.insert(
            id: set.id,
            logId: logId,
            orderIndex: await _nextOrderIndex(logId),
            weightKg: set.weightKg,
            reps: set.reps,
            setType: set.setType,
            note: Value(set.note),
            completedAt: set.completedAt,
          ),
        );
  });

  @override
  Future<void> updateSet(SetModel set) => _db.transaction(() async {
    final current = await (_db.select(
      _db.workoutSets,
    )..where((s) => s.id.equals(set.id))).getSingle();
    final logId = await _logFor(set.exercise.id, set.completedAt);
    final moved = logId != current.logId;
    await (_db.update(
      _db.workoutSets,
    )..where((s) => s.id.equals(set.id))).write(
      WorkoutSetsCompanion(
        logId: Value(logId),
        orderIndex: moved
            ? Value(await _nextOrderIndex(logId))
            : const Value.absent(),
        weightKg: Value(set.weightKg),
        reps: Value(set.reps),
        setType: Value(set.setType),
        note: Value(set.note),
        completedAt: Value(set.completedAt),
      ),
    );
    if (moved) await _deleteLogIfEmpty(current.logId);
  });

  @override
  Future<void> deleteSet(String id) => _db.transaction(() async {
    final set = await (_db.select(
      _db.workoutSets,
    )..where((s) => s.id.equals(id))).getSingleOrNull();
    if (set == null) return;
    await (_db.delete(_db.workoutSets)..where((s) => s.id.equals(id))).go();
    await _deleteLogIfEmpty(set.logId);
  });

  /// Id of the log of [exerciseId] on the day of [at], created if missing.
  Future<String> _logFor(String exerciseId, DateTime at) async {
    final dayStart = DateTime(at.year, at.month, at.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    final existing =
        await (_db.select(_db.exerciseLogs)
              ..where(
                (l) =>
                    l.exerciseId.equals(exerciseId) &
                    l.performedAt.isBiggerOrEqualValue(dayStart) &
                    l.performedAt.isSmallerThanValue(dayEnd),
              )
              ..limit(1))
            .getSingleOrNull();
    if (existing != null) return existing.id;

    final id = _uuid.v4();
    await _db
        .into(_db.exerciseLogs)
        .insert(
          ExerciseLogsCompanion.insert(
            id: id,
            exerciseId: exerciseId,
            performedAt: at,
            createdAt: DateTime.now(),
          ),
        );
    return id;
  }

  Future<int> _nextOrderIndex(String logId) async {
    final max = _db.workoutSets.orderIndex.max();
    final row =
        await (_db.selectOnly(_db.workoutSets)
              ..addColumns([max])
              ..where(_db.workoutSets.logId.equals(logId)))
            .getSingle();
    return (row.read(max) ?? -1) + 1;
  }

  Future<void> _deleteLogIfEmpty(String logId) async {
    final count = _db.workoutSets.id.count();
    final row =
        await (_db.selectOnly(_db.workoutSets)
              ..addColumns([count])
              ..where(_db.workoutSets.logId.equals(logId)))
            .getSingle();
    if ((row.read(count) ?? 0) == 0) {
      await (_db.delete(
        _db.exerciseLogs,
      )..where((l) => l.id.equals(logId))).go();
    }
  }
}

SetModel _setFromRow(SetRow set, ExerciseRow exercise) => SetModel(
  id: set.id,
  exercise: exerciseFromRow(exercise),
  weightKg: set.weightKg,
  reps: set.reps,
  setType: set.setType,
  completedAt: set.completedAt,
  note: set.note,
);
