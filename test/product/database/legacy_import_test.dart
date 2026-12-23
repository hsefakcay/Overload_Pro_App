import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:overload_pro_app/core/enums/muscle_group.dart';
import 'package:overload_pro_app/core/enums/set_type.dart';
import 'package:overload_pro_app/features/workout/data/repositories/drift_workout_repository.dart';
import 'package:overload_pro_app/product/database/app_database.dart';
import 'package:overload_pro_app/product/database/legacy_import.dart';

import '../../helpers/database.dart';

/// Writes a database shaped like the old sqflite one (version 3).
Future<void> _createLegacyDatabase(File file, List<String> inserts) async {
  final db = _RawDatabase(NativeDatabase(file));
  await db.customStatement('''
    CREATE TABLE workouts(
      id TEXT PRIMARY KEY,
      exerciseId TEXT NOT NULL,
      exerciseName TEXT NOT NULL,
      exerciseDescription TEXT,
      exerciseImageUrl TEXT,
      exerciseVideoUrl TEXT,
      exerciseMuscleGroup TEXT,
      exerciseEquipment TEXT,
      exerciseIsCustom INTEGER NOT NULL DEFAULT 0,
      weight REAL NOT NULL,
      sets INTEGER NOT NULL,
      reps INTEGER NOT NULL,
      date TEXT NOT NULL,
      notes TEXT,
      setType INTEGER NOT NULL DEFAULT 0
    )''');
  for (final insert in inserts) {
    await db.customStatement(insert);
  }
  await db.close();
}

class _RawDatabase extends GeneratedDatabase {
  _RawDatabase(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  Iterable<TableInfo<Table, dynamic>> get allTables => const [];
}

String _row(
  String id,
  String exerciseId,
  String name,
  double weight,
  int reps,
  String date, {
  int setType = 1,
  String? notes,
  String muscle = 'muscleGroupChest',
}) =>
    'INSERT INTO workouts (id, exerciseId, exerciseName, exerciseMuscleGroup, '
    "weight, sets, reps, date, notes, setType) VALUES ('$id', '$exerciseId', "
    "'$name', '$muscle', $weight, $reps, $reps, '$date', "
    "${notes == null ? 'NULL' : "'$notes'"}, $setType)";

void main() {
  late Directory temp;
  late AppDatabase db;
  late LegacyWorkoutImporter importer;

  setUp(() async {
    temp = Directory.systemTemp.createTempSync('legacy_import');
    db = await seededDatabase();
    importer = LegacyWorkoutImporter(
      db: db,
      workouts: DriftWorkoutRepository(db),
      seed: testSeed,
    );
  });

  tearDown(() async {
    await db.close();
    temp.deleteSync(recursive: true);
  });

  test('does nothing when there is no old database', () async {
    expect(await importer.importFrom(File('${temp.path}/missing.db')), 0);
    expect(await db.select(db.workoutSets).get(), isEmpty);
  });

  test('imports every set and keeps the old file renamed', () async {
    final file = File('${temp.path}/workout_database.db');
    await _createLegacyDatabase(file, [
      _row(
        'a',
        '1',
        'Bench Press',
        60,
        10,
        '2026-12-21T18:00:00.000',
        setType: 0,
      ),
      _row(
        'b',
        '1',
        'Bench Press',
        85,
        5,
        '2026-12-21T18:10:00.000',
        setType: 2,
        notes: 'Pause at the bottom',
      ),
      _row(
        'c',
        '9',
        'Pull-up',
        0,
        8,
        '2026-12-22T19:00:00.000',
        muscle: 'muscleGroupBack',
      ),
      _row(
        'd',
        '1',
        'Bench Press',
        87.5,
        5,
        '2026-12-22T18:00:00.000',
        notes: '  ',
      ),
    ]);

    expect(await importer.importFrom(file), 4);

    expect(file.existsSync(), isFalse);
    expect(File('${file.path}.imported').existsSync(), isTrue);

    final sets = await DriftWorkoutRepository(db).watchSets().first;
    expect(sets.map((s) => s.id), ['c', 'd', 'b', 'a']);
    final b = sets.firstWhere((s) => s.id == 'b');
    expect(b.exercise.id, 'bench_press');
    expect(b.weightKg, 85);
    expect(b.setType, SetType.failure);
    expect(b.note, 'Pause at the bottom');
    expect(b.completedAt, DateTime(2026, 12, 21, 18, 10));
    expect(sets.firstWhere((s) => s.id == 'a').setType, SetType.warmUp);
    expect(sets.firstWhere((s) => s.id == 'd').note, isNull);
    expect(sets.firstWhere((s) => s.id == 'c').exercise.id, 'pull_up');

    // Bench press on Dec 21 and 22, pull-up on Dec 22.
    expect(await db.select(db.exerciseLogs).get(), hasLength(3));
  });

  test('turns exercises missing from the catalogue into custom ones', () async {
    final file = File('${temp.path}/workout_database.db');
    await _createLegacyDatabase(file, [
      _row(
        'x',
        '99',
        'Zercher Squat',
        70,
        6,
        '2026-12-20T10:00:00.000',
        muscle: 'muscleGroupLegs',
      ),
      _row(
        'y',
        '99',
        'Zercher Squat',
        75,
        5,
        '2026-12-21T10:00:00.000',
        muscle: 'muscleGroupLegs',
      ),
    ]);

    await importer.importFrom(file);

    final custom = await (db.select(
      db.exercises,
    )..where((e) => e.isCustom.equals(true))).get();
    expect(custom, hasLength(1));
    expect(custom.single.nameEn, 'Zercher Squat');
    expect(custom.single.muscleGroup, MuscleGroup.legs);
    final sets = await DriftWorkoutRepository(db).watchSets().first;
    expect(sets.map((s) => s.exercise.id).toSet(), {custom.single.id});
  });

  test('a failed import leaves the database and the old file alone', () async {
    final file = File('${temp.path}/workout_database.db');
    await _createLegacyDatabase(file, [
      _row('a', '1', 'Bench Press', 60, 10, '2026-12-21T18:00:00.000'),
      _row('b', '1', 'Bench Press', 60, 10, 'not a date'),
    ]);

    await expectLater(importer.importFrom(file), throwsFormatException);

    expect(await db.select(db.workoutSets).get(), isEmpty);
    expect(file.existsSync(), isTrue);
  });
}
