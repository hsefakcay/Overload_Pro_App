import 'package:flutter_test/flutter_test.dart';
import 'package:overload_pro_app/core/enums/set_type.dart';
import 'package:overload_pro_app/features/workout/data/repositories/drift_workout_repository.dart';
import 'package:overload_pro_app/product/database/app_database.dart';
import 'package:overload_pro_app/product/models/exercise_model.dart';
import 'package:overload_pro_app/product/models/set_model.dart';

import '../../../helpers/database.dart';

const _bench = ExerciseModel(id: 'bench_press', nameEn: 'Bench Press');
const _pullUp = ExerciseModel(id: 'pull_up', nameEn: 'Pull-up');

SetModel _set(
  String id,
  DateTime at, {
  ExerciseModel exercise = _bench,
  double weight = 80,
  String? note,
}) => SetModel(
  id: id,
  exercise: exercise,
  weightKg: weight,
  reps: 5,
  setType: SetType.failure,
  completedAt: at,
  note: note,
);

void main() {
  late AppDatabase db;
  late DriftWorkoutRepository repository;
  final monday = DateTime(2026, 12, 21, 18);
  final tuesday = DateTime(2026, 12, 22, 18);

  setUp(() async {
    db = await seededDatabase();
    repository = DriftWorkoutRepository(db);
  });

  tearDown(() => db.close());

  test('sets of one exercise on one day share a log', () async {
    await repository.addSet(_set('a', monday));
    await repository.addSet(_set('b', monday.add(const Duration(minutes: 5))));
    await repository.addSet(_set('c', tuesday));
    await repository.addSet(_set('d', monday, exercise: _pullUp));

    final logs = await db.select(db.exerciseLogs).get();
    expect(logs, hasLength(3));
    final sets = await db.select(db.workoutSets).get();
    final a = sets.firstWhere((s) => s.id == 'a');
    final b = sets.firstWhere((s) => s.id == 'b');
    expect(b.logId, a.logId);
    expect([a.orderIndex, b.orderIndex], [0, 1]);
  });

  test('watchSets returns sets with their exercise, newest first', () async {
    await repository.addSet(_set('old', monday, note: 'Pause'));
    await repository.addSet(_set('new', tuesday, exercise: _pullUp));

    final sets = await repository.watchSets().first;
    expect(sets.map((s) => s.id), ['new', 'old']);
    expect(sets.first.exercise.nameTr, 'Barfiks');
    expect(sets.first.exercise.imageAsset, isNull);
    expect(sets.last.exercise.imageAsset, 'assets/exercises/bench_press.webp');
    expect(sets.last.note, 'Pause');
    expect(sets.last.completedAt, monday);
  });

  test('watchSets emits again after a change', () async {
    final emissions = repository.watchSets().map((s) => s.length);
    final expectation = expectLater(emissions, emitsInOrder([0, 1, 0]));
    await pumpEventQueue();
    await repository.addSet(_set('a', monday));
    await pumpEventQueue();
    await repository.deleteSet('a');
    await expectation;
  });

  test('updateSet changes values and moves the set to another day', () async {
    await repository.addSet(_set('a', monday));
    await repository.addSet(_set('b', monday));

    await repository.updateSet(
      _set('a', tuesday, weight: 82.5, note: 'Felt easy'),
    );

    final sets = await repository.watchSets().first;
    final a = sets.firstWhere((s) => s.id == 'a');
    expect(a.weightKg, 82.5);
    expect(a.note, 'Felt easy');
    expect(a.completedAt, tuesday);
    expect(await db.select(db.exerciseLogs).get(), hasLength(2));
  });

  test('deleteSet removes the log once it is empty', () async {
    await repository.addSet(_set('a', monday));
    await repository.addSet(_set('b', monday));

    await repository.deleteSet('a');
    expect(await db.select(db.exerciseLogs).get(), hasLength(1));

    await repository.deleteSet('b');
    expect(await db.select(db.exerciseLogs).get(), isEmpty);
  });

  test('a deleted set can be added back (undo)', () async {
    final set = _set('a', monday, note: 'Pause');
    await repository.addSet(set);
    await repository.deleteSet('a');
    await repository.addSet(set);

    final sets = await repository.watchSets().first;
    expect(sets.single.id, set.id);
    expect(sets.single.note, 'Pause');
  });
}
