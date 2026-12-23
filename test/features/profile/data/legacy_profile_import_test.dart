import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:overload_pro_app/features/profile/data/drift_profile_repository.dart';
import 'package:overload_pro_app/features/profile/data/legacy_profile_import.dart';
import 'package:overload_pro_app/product/database/app_database.dart';
import 'package:overload_pro_app/product/services/app_files.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/database.dart';

void main() {
  late AppDatabase db;
  late Directory documents;
  late DriftProfileRepository profiles;

  setUp(() {
    db = memoryDatabase();
    documents = Directory.systemTemp.createTempSync('profile_import');
    profiles = DriftProfileRepository(db);
  });

  tearDown(() async {
    await db.close();
    documents.deleteSync(recursive: true);
  });

  Future<SharedPreferences> runWith(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    final prefs = await SharedPreferences.getInstance();
    await LegacyProfileImporter(
      prefs: prefs,
      db: db,
      profiles: profiles,
      files: AppFiles(documents.path),
    ).run();
    return prefs;
  }

  test('moves profile, weights and photo, and keeps the old keys', () async {
    final tmpPhoto = File('${documents.path}/../image_picker_test.png')
      ..writeAsBytesSync([9, 9, 9]);
    addTearDown(() => tmpPhoto.existsSync() ? tmpPhoto.deleteSync() : null);

    final profileJson = jsonEncode({
      'id': 'a6288ff4',
      'name': 'Sefa',
      'height': 180.0,
      'targetWeight': 78.0,
      'weight': 82.5,
      'birthDate': '1990-01-01T00:00:00.000',
      'photoUrl': tmpPhoto.path,
    });
    final prefs = await runWith({
      'user_profile': profileJson,
      'weight_records': [
        jsonEncode({
          'id': 'w2',
          'weight': 82.5,
          'date': '2026-12-22T20:25:25.834510',
          'note': null,
        }),
        jsonEncode({
          'id': 'w1',
          'weight': 75.0,
          'date': '2026-12-22T20:17:59.421366',
          'note': '',
        }),
      ],
    });

    final data = await profiles.watchProfile().first;
    expect(data.profile.name, 'Sefa');
    expect(data.profile.heightCm, 180);
    expect(data.profile.targetWeightKg, 78);
    expect(data.profile.birthDate, DateTime(1990));
    expect(data.weights.map((w) => w.id), ['w2', 'w1']);
    expect(data.weights.last.note, isNull);

    final photo = data.profile.photoPath!;
    expect(photo, startsWith('profile/'));
    expect(File('${documents.path}/$photo').readAsBytesSync(), [9, 9, 9]);

    expect(prefs.getBool(LegacyProfileImporter.doneKey), isTrue);
    expect(prefs.getString('user_profile'), profileJson);
  });

  test('finds a photo whose app container has moved', () async {
    // documents = <container>/Documents; the photo sits in <container>/tmp.
    final docs = Directory('${documents.path}/Documents')..createSync();
    File('${documents.path}/tmp/image_picker_1.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync([7]);

    SharedPreferences.setMockInitialValues({
      'user_profile': jsonEncode({
        'name': 'Sefa',
        'photoUrl':
            '/Users/me/CoreSimulator/Devices/X/data/Containers/Data/'
            'Application/BE294AFF-65C8-4062-AD44-19317EF77EA8/tmp/'
            'image_picker_1.png',
      }),
    });
    await LegacyProfileImporter(
      prefs: await SharedPreferences.getInstance(),
      db: db,
      profiles: profiles,
      files: AppFiles(docs.path),
    ).run();

    final photo = (await profiles.watchProfile().first).profile.photoPath!;
    expect(File('${docs.path}/$photo').readAsBytesSync(), [7]);
  });

  test('a missing photo file is dropped, the rest is kept', () async {
    await runWith({
      'user_profile': jsonEncode({
        'name': 'Sefa',
        'height': 180.0,
        'targetWeight': 78.0,
        'weight': 82.5,
        'photoUrl': '/gone/tmp/image.png',
      }),
    });
    final data = await profiles.watchProfile().first;
    expect(data.profile.name, 'Sefa');
    expect(data.profile.photoPath, isNull);
    // No weight records were kept: the profile weight becomes one.
    expect(data.weights.single.weightKg, 82.5);
  });

  test('runs only once', () async {
    await runWith({LegacyProfileImporter.doneKey: true, 'user_profile': '{}'});
    final data = await profiles.watchProfile().first;
    expect(data.profile.name, isNull);
    expect(data.weights, isEmpty);
  });

  test('nothing to import still marks it done', () async {
    final prefs = await runWith({});
    expect(prefs.getBool(LegacyProfileImporter.doneKey), isTrue);
    expect((await profiles.watchProfile().first).weights, isEmpty);
  });
}
