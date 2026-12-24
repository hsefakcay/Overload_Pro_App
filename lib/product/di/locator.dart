import 'dart:io';

import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:overload_pro_app/features/exercise/data/drift_exercise_repository.dart';
import 'package:overload_pro_app/features/exercise/data/exercise_seed.dart';
import 'package:overload_pro_app/features/exercise/domain/exercise_repository.dart';
import 'package:overload_pro_app/features/profile/data/drift_profile_repository.dart';
import 'package:overload_pro_app/features/profile/data/legacy_profile_import.dart';
import 'package:overload_pro_app/features/profile/domain/profile_repository.dart';
import 'package:overload_pro_app/features/workout/data/repositories/drift_workout_repository.dart';
import 'package:overload_pro_app/features/workout/domain/repositories/workout_repository.dart';
import 'package:overload_pro_app/product/database/app_database.dart';
import 'package:overload_pro_app/product/database/legacy_import.dart';
import 'package:overload_pro_app/product/services/app_files.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final locator = GetIt.instance;

/// Registers services and prepares the database: syncs the built-in
/// exercises and, once, imports data from the old sqflite database and the
/// profile kept in shared_preferences.
Future<void> setupLocator() async {
  final prefs = await SharedPreferences.getInstance();
  final files = await AppFiles.create();
  final db = AppDatabase();
  final exercises = DriftExerciseRepository(db);
  final workouts = DriftWorkoutRepository(db);
  final profiles = DriftProfileRepository(db);

  final seed = parseExerciseSeed(
    await rootBundle.loadString(exerciseSeedAsset),
  );
  await exercises.syncSeed(seed);
  await LegacyWorkoutImporter(
    db: db,
    workouts: workouts,
    seed: seed,
  ).importFrom(await _legacyDatabaseFile());
  await LegacyProfileImporter(
    prefs: prefs,
    db: db,
    profiles: profiles,
    files: files,
  ).run();

  locator
    ..registerSingleton(prefs)
    ..registerSingleton(files)
    ..registerSingleton(db, dispose: (db) => db.close())
    ..registerSingleton<ExerciseRepository>(exercises)
    ..registerSingleton<WorkoutRepository>(workouts)
    ..registerSingleton<ProfileRepository>(profiles);
}

/// Where sqflite kept `workout_database.db`: the documents directory on iOS,
/// the `databases` directory next to it on Android.
Future<File> _legacyDatabaseFile() async {
  final documents = await getApplicationDocumentsDirectory();
  final directory = Platform.isAndroid
      ? Directory('${documents.parent.path}/databases')
      : documents;
  return File('${directory.path}/workout_database.db');
}
