import 'dart:convert';
import 'dart:io';

import 'package:overload_pro_app/features/profile/domain/profile_repository.dart';
import 'package:overload_pro_app/product/database/app_database.dart';
import 'package:overload_pro_app/product/models/user_profile_model.dart';
import 'package:overload_pro_app/product/models/weight_record_model.dart';
import 'package:overload_pro_app/product/services/app_files.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// Moves the profile and weight records that older versions kept in
/// shared_preferences as JSON into the database.
///
/// Runs once and marks itself done with [doneKey]. The old keys are left in
/// place, so nothing is lost if the import has to be looked at again.
class LegacyProfileImporter {
  LegacyProfileImporter({
    required this.prefs,
    required this.db,
    required this.profiles,
    required this.files,
  });

  static const doneKey = 'profile_imported_to_db';
  static const _profileKey = 'user_profile';
  static const _weightRecordsKey = 'weight_records';

  final SharedPreferences prefs;
  final AppDatabase db;
  final ProfileRepository profiles;
  final AppFiles files;

  Future<void> run() async {
    if (prefs.getBool(doneKey) ?? false) return;

    final profileJson = prefs.getString(_profileKey);
    final recordsJson = prefs.getStringList(_weightRecordsKey) ?? const [];
    final profile = profileJson == null
        ? null
        : jsonDecode(profileJson) as Map<String, dynamic>;

    final records = [
      for (final record in recordsJson)
        _weightRecord(jsonDecode(record) as Map<String, dynamic>),
    ];
    final profileWeight = (profile?['weight'] as num?)?.toDouble();
    if (records.isEmpty && profileWeight != null && profileWeight > 0) {
      records.add(
        WeightRecordModel(
          id: const Uuid().v4(),
          weightKg: profileWeight,
          measuredAt: DateTime.now(),
        ),
      );
    }

    final photoPath = await _copyPhoto(profile?['photoUrl'] as String?);

    await db.transaction(() async {
      if (profile != null) {
        await profiles.saveProfile(
          UserProfileModel(
            name: _blankToNull(profile['name'] as String?),
            heightCm: _positive(profile['height']),
            targetWeightKg: _positive(profile['targetWeight']),
            birthDate: DateTime.tryParse('${profile['birthDate']}'),
            photoPath: photoPath,
          ),
        );
      }
      for (final record in records) {
        await profiles.addWeight(record);
      }
    });
    await prefs.setBool(doneKey, true);
  }

  /// Copies a photo saved under its absolute (often temporary) path into
  /// the documents directory; null when the file is gone.
  Future<String?> _copyPhoto(String? absolutePath) async {
    if (absolutePath == null || absolutePath.isEmpty) return null;
    final file = [
      File(absolutePath),
      ?_inCurrentContainer(absolutePath),
    ].where((f) => f.existsSync()).firstOrNull;
    if (file == null) return null;
    return files.saveProfilePhoto(file);
  }

  /// iOS moves the app to a new container directory (`…/Application/<id>/`)
  /// on updates, so an old absolute path points at a folder that is gone.
  /// The same file is looked up under the current container.
  File? _inCurrentContainer(String absolutePath) {
    final match = RegExp(r'/Application/[0-9A-Fa-f-]+/(.+)$')
        .firstMatch(absolutePath);
    if (match == null) return null;
    final container = Directory(files.documentsPath).parent.path;
    return File('$container/${match.group(1)}');
  }
}

WeightRecordModel _weightRecord(Map<String, dynamic> json) => WeightRecordModel(
  id: json['id'] as String,
  weightKg: (json['weight'] as num).toDouble(),
  measuredAt: DateTime.parse(json['date'] as String),
  note: _blankToNull(json['note'] as String?),
);

double? _positive(Object? value) {
  final number = (value as num?)?.toDouble();
  return number != null && number > 0 ? number : null;
}

String? _blankToNull(String? value) =>
    value == null || value.trim().isEmpty ? null : value.trim();
