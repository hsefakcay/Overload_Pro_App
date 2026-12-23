import 'package:flutter_test/flutter_test.dart';
import 'package:overload_pro_app/features/profile/data/drift_profile_repository.dart';
import 'package:overload_pro_app/product/database/app_database.dart';
import 'package:overload_pro_app/product/models/user_profile_model.dart';
import 'package:overload_pro_app/product/models/weight_record_model.dart';

import '../../../helpers/database.dart';

void main() {
  late AppDatabase db;
  late DriftProfileRepository repository;

  setUp(() {
    db = memoryDatabase();
    repository = DriftProfileRepository(db);
  });

  tearDown(() => db.close());

  test('saveProfile keeps a single row', () async {
    await repository.saveProfile(const UserProfileModel(name: 'A'));
    await repository.saveProfile(
      const UserProfileModel(name: 'B', heightCm: 180),
    );
    expect(await db.select(db.userProfiles).get(), hasLength(1));
    final data = await repository.watchProfile().first;
    expect(data.profile.name, 'B');
    expect(data.profile.heightCm, 180);
  });

  test('weights come newest first; current weight is the newest', () async {
    await repository.addWeight(
      WeightRecordModel(id: 'old', weightKg: 85, measuredAt: DateTime(2026)),
    );
    await repository.addWeight(
      WeightRecordModel(id: 'new', weightKg: 82, measuredAt: DateTime(2026, 6)),
    );
    final data = await repository.watchProfile().first;
    expect(data.weights.map((w) => w.id), ['new', 'old']);
    expect(data.currentWeightKg, 82);
  });

  test('watchProfile emits when the profile or a weight changes', () async {
    final names = repository.watchProfile().map(
      (d) => '${d.profile.name}/${d.weights.length}',
    );
    final expectation = expectLater(
      names,
      emitsInOrder(['null/0', 'Sefa/0', 'Sefa/1']),
    );
    await pumpEventQueue();
    await repository.saveProfile(const UserProfileModel(name: 'Sefa'));
    await pumpEventQueue();
    await repository.addWeight(
      WeightRecordModel(id: 'w', weightKg: 80, measuredAt: DateTime(2026)),
    );
    await expectation;
  });
}
