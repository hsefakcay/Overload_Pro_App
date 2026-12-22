import 'package:flutter_test/flutter_test.dart';
import 'package:overload_pro_app/features/profile/bloc/profile_bloc.dart';
import 'package:overload_pro_app/features/profile/bloc/profile_event.dart';
import 'package:overload_pro_app/features/profile/bloc/profile_state.dart';
import 'package:overload_pro_app/features/profile/repositories/profile_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProfileLoaded> _nextLoaded(ProfileBloc bloc) =>
    bloc.stream.firstWhere((s) => s is ProfileLoaded).then((s) {
      return s as ProfileLoaded;
    });

void main() {
  late ProfileRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repository = ProfileRepository(await SharedPreferences.getInstance());
  });

  test('UpdateProfile saves every field, not only the weight', () async {
    final bloc = ProfileBloc(repository)..add(LoadProfile());
    await _nextLoaded(bloc);

    bloc.add(
      const UpdateProfile(
        name: 'Sefa',
        height: 182,
        targetWeight: 80,
        weight: 85.5,
      ),
    );
    final updated = await _nextLoaded(bloc);
    expect(updated.profile.name, 'Sefa');
    expect(updated.profile.height, 182);
    expect(updated.profile.targetWeight, 80);
    expect(updated.weightRecords.first.weight, 85.5);
    await bloc.close();

    // A fresh bloc (e.g. after reopening the app) reads the saved profile.
    final reopened = ProfileBloc(repository)..add(LoadProfile());
    final loaded = await _nextLoaded(reopened);
    expect(loaded.profile.name, 'Sefa');
    expect(loaded.profile.height, 182);
    expect(loaded.profile.targetWeight, 80);
    await reopened.close();
  });

  test('a reload right after UpdateProfile keeps the new values', () async {
    final bloc = ProfileBloc(repository)..add(LoadProfile());
    await _nextLoaded(bloc);

    bloc
      ..add(
        const UpdateProfile(
          name: 'Sefa',
          height: 182,
          targetWeight: 80,
          weight: 85.5,
        ),
      )
      ..add(LoadProfile());
    await Future<void>.delayed(const Duration(milliseconds: 200));

    final state = bloc.state as ProfileLoaded;
    expect(state.profile.name, 'Sefa');
    expect(state.profile.targetWeight, 80);
    expect((await repository.getProfile())?.name, 'Sefa');
    await bloc.close();
  });
}
