import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:overload_pro_app/core/enums/equipment.dart';
import 'package:overload_pro_app/core/enums/muscle_group.dart';
import 'package:overload_pro_app/core/enums/set_type.dart';
import 'package:overload_pro_app/product/database/tables.dart';

part 'app_database.g.dart';

/// The app's SQLite database.
///
/// Schema changes bump [schemaVersion], add a step to [migration] and a
/// migration test. No migration may delete user data.
@DriftDatabase(
  tables: [Exercises, ExerciseLogs, WorkoutSets, UserProfiles, BodyWeights],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  static QueryExecutor _openConnection() => driftDatabase(name: 'overload_pro');
}
