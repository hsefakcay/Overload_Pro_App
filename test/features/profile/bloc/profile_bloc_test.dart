import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:overload_pro_app/features/profile/bloc/profile_bloc.dart';
import 'package:overload_pro_app/features/profile/bloc/profile_event.dart';
import 'package:overload_pro_app/features/profile/bloc/profile_state.dart';
import 'package:overload_pro_app/features/profile/data/drift_profile_repository.dart';
import 'package:overload_pro_app/product/database/app_database.dart';
import 'package:overload_pro_app/product/services/app_files.dart';

import '../../../helpers/database.dart';

Future<ProfileLoaded> _loadedWhere(
  ProfileBloc bloc,
  bool Function(ProfileLoaded) test,
) async {
  final state = bloc.state;
  if (state is ProfileLoaded && test(state)) return state;
  return await bloc.stream.firstWhere((s) => s is ProfileLoaded && test(s))
      as ProfileLoaded;
}

void main() {
  late AppDatabase db;
  late Directory documents;
  late AppFiles files;
  late DriftProfileRepository repository;

  setUp(() {
    db = memoryDatabase();
    documents = Directory.systemTemp.createTempSync('profile_bloc');
    files = AppFiles(documents.path);
    repository = DriftProfileRepository(db);
  });

  tearDown(() async {
    await db.close();
    documents.deleteSync(recursive: true);
  });

  ProfileBloc newBloc() =>
      ProfileBloc(repository, files)..add(const ProfileSubscriptionRequested());

  test('starts empty, without made-up values', () async {
    final bloc = newBloc();
    final state = await _loadedWhere(bloc, (_) => true);
    expect(state.profile.name, isNull);
    expect(state.profile.heightCm, isNull);
    expect(state.weightRecords, isEmpty);
    await bloc.close();
  });

  test('ProfileSaved stores every field and the weight as a record', () async {
    final bloc = newBloc();
    await _loadedWhere(bloc, (_) => true);

    bloc.add(
      const ProfileSaved(
        name: 'Sefa',
        heightCm: 182,
        targetWeightKg: 80,
        currentWeightKg: 85.5,
      ),
    );
    final saved = await _loadedWhere(bloc, (s) => s.weightRecords.isNotEmpty);
    expect(saved.profile.name, 'Sefa');
    expect(saved.profile.heightCm, 182);
    expect(saved.profile.targetWeightKg, 80);
    expect(saved.weightRecords.single.weightKg, 85.5);
    await bloc.close();

    // A new bloc (the app reopened) reads the same data.
    final reopened = newBloc();
    final loaded = await _loadedWhere(reopened, (_) => true);
    expect(loaded.profile.name, 'Sefa');
    expect(loaded.data.currentWeightKg, 85.5);
    await reopened.close();
  });

  test('saving with the same weight adds no record', () async {
    final bloc = newBloc();
    await _loadedWhere(bloc, (_) => true);
    const save = ProfileSaved(
      name: 'Sefa',
      heightCm: 182,
      targetWeightKg: 80,
      currentWeightKg: 85.5,
    );
    bloc.add(save);
    await _loadedWhere(bloc, (s) => s.weightRecords.isNotEmpty);
    bloc.add(save);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect((bloc.state as ProfileLoaded).weightRecords, hasLength(1));
    await bloc.close();
  });

  test('a new photo is copied into the documents directory', () async {
    final picked = File('${documents.path}/picked.jpg')
      ..writeAsBytesSync([1, 2, 3]);
    final bloc = newBloc();
    await _loadedWhere(bloc, (_) => true);

    bloc.add(
      ProfileSaved(
        name: 'Sefa',
        heightCm: 182,
        targetWeightKg: 80,
        currentWeightKg: 85.5,
        newPhoto: picked,
      ),
    );
    final saved = await _loadedWhere(bloc, (s) => s.profile.photoPath != null);
    final path = saved.profile.photoPath!;
    expect(path, startsWith('profile/'));
    expect(files.resolve(path).readAsBytesSync(), [1, 2, 3]);
    await bloc.close();
  });

  test('weight records can be added and deleted', () async {
    final bloc = newBloc();
    await _loadedWhere(bloc, (_) => true);

    bloc.add(const WeightRecordAdded(weightKg: 82.5, note: 'Morning'));
    final added = await _loadedWhere(bloc, (s) => s.weightRecords.isNotEmpty);
    expect(added.weightRecords.single.note, 'Morning');

    bloc.add(WeightRecordDeleted(added.weightRecords.single.id));
    await _loadedWhere(bloc, (s) => s.weightRecords.isEmpty);
    await bloc.close();
  });
}
