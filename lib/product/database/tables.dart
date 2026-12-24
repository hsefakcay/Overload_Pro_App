import 'package:drift/drift.dart';
import 'package:overload_pro_app/core/enums/equipment.dart';
import 'package:overload_pro_app/core/enums/muscle_group.dart';
import 'package:overload_pro_app/core/enums/set_type.dart';

/// Built-in and custom exercises.
///
/// Built-in exercises use their [slug] as id; the slug never changes, so
/// logs keep pointing at the right exercise across seed updates.
@DataClassName('ExerciseRow')
class Exercises extends Table {
  TextColumn get id => text()();
  TextColumn get slug => text().nullable().unique()();
  TextColumn get nameEn => text()();
  TextColumn get nameTr => text()();
  TextColumn get muscleGroup => textEnum<MuscleGroup>().nullable()();
  TextColumn get equipment => textEnum<Equipment>().nullable()();

  /// Bundled image, `assets/exercises/<slug>.webp`.
  TextColumn get imageAsset => text().nullable()();

  /// User image relative to the documents directory.
  TextColumn get imagePath => text().nullable()();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();

  /// Set instead of deleting an exercise that has logs.
  DateTimeColumn get archivedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// One exercise on one day; groups the sets done that day.
@DataClassName('ExerciseLogRow')
@TableIndex(
  name: 'exercise_logs_exercise_date',
  columns: {#exerciseId, #performedAt},
)
class ExerciseLogs extends Table {
  TextColumn get id => text()();
  TextColumn get exerciseId => text().references(Exercises, #id)();
  DateTimeColumn get performedAt => dateTime()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A single set. Weight is always stored in kilograms.
@DataClassName('SetRow')
@TableIndex(name: 'sets_log', columns: {#logId})
class WorkoutSets extends Table {
  @override
  String get tableName => 'sets';

  TextColumn get id => text()();
  TextColumn get logId =>
      text().references(ExerciseLogs, #id, onDelete: KeyAction.cascade)();
  IntColumn get orderIndex => integer()();
  RealColumn get weightKg => real()();
  IntColumn get reps => integer()();
  TextColumn get setType => textEnum<SetType>()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get completedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The user's profile; holds a single row with id 1.
@DataClassName('UserProfileRow')
class UserProfiles extends Table {
  @override
  String get tableName => 'user_profile';

  IntColumn get id => integer()();
  TextColumn get name => text().nullable()();
  RealColumn get heightCm => real().nullable()();
  RealColumn get targetWeightKg => real().nullable()();
  DateTimeColumn get birthDate => dateTime().nullable()();

  /// Photo relative to the documents directory.
  TextColumn get photoPath => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Body weight measurements.
@DataClassName('BodyWeightRow')
class BodyWeights extends Table {
  TextColumn get id => text()();
  RealColumn get weightKg => real()();
  DateTimeColumn get measuredAt => dateTime()();
  TextColumn get note => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
