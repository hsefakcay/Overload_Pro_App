import 'package:drift/drift.dart';
import 'package:overload_pro_app/features/profile/domain/profile_repository.dart';
import 'package:overload_pro_app/product/database/app_database.dart';
import 'package:overload_pro_app/product/models/user_profile_model.dart';
import 'package:overload_pro_app/product/models/weight_record_model.dart';

/// [ProfileRepository] backed by the Drift database.
class DriftProfileRepository implements ProfileRepository {
  DriftProfileRepository(this._db);

  final AppDatabase _db;

  /// The profile table holds one row with this id.
  static const profileRowId = 1;

  @override
  Stream<ProfileData> watchProfile() async* {
    yield await _load();
    yield* _db
        .tableUpdates(
          TableUpdateQuery.onAllTables([_db.userProfiles, _db.bodyWeights]),
        )
        .asyncMap((_) => _load());
  }

  Future<ProfileData> _load() async {
    final row = await (_db.select(
      _db.userProfiles,
    )..where((p) => p.id.equals(profileRowId))).getSingleOrNull();
    final weights = await (_db.select(
      _db.bodyWeights,
    )..orderBy([(w) => OrderingTerm.desc(w.measuredAt)])).get();
    return ProfileData(
      profile: UserProfileModel(
        name: row?.name,
        heightCm: row?.heightCm,
        targetWeightKg: row?.targetWeightKg,
        birthDate: row?.birthDate,
        photoPath: row?.photoPath,
      ),
      weights: [
        for (final w in weights)
          WeightRecordModel(
            id: w.id,
            weightKg: w.weightKg,
            measuredAt: w.measuredAt,
            note: w.note,
          ),
      ],
    );
  }

  @override
  Future<void> saveProfile(UserProfileModel profile) => _db
      .into(_db.userProfiles)
      .insertOnConflictUpdate(
        UserProfilesCompanion.insert(
          id: const Value(profileRowId),
          name: Value(profile.name),
          heightCm: Value(profile.heightCm),
          targetWeightKg: Value(profile.targetWeightKg),
          birthDate: Value(profile.birthDate),
          photoPath: Value(profile.photoPath),
        ),
      );

  @override
  Future<void> addWeight(WeightRecordModel record) => _db
      .into(_db.bodyWeights)
      .insert(
        BodyWeightsCompanion.insert(
          id: record.id,
          weightKg: record.weightKg,
          measuredAt: record.measuredAt,
          note: Value(record.note),
        ),
        mode: InsertMode.insertOrReplace,
      );

  @override
  Future<void> deleteWeight(String id) =>
      (_db.delete(_db.bodyWeights)..where((w) => w.id.equals(id))).go();
}
