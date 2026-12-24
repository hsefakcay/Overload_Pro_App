import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:overload_pro_app/features/profile/bloc/profile_event.dart';
import 'package:overload_pro_app/features/profile/bloc/profile_state.dart';
import 'package:overload_pro_app/features/profile/domain/profile_repository.dart';
import 'package:overload_pro_app/product/models/user_profile_model.dart';
import 'package:overload_pro_app/product/models/weight_record_model.dart';
import 'package:overload_pro_app/product/services/app_files.dart';
import 'package:uuid/uuid.dart';

/// The user's profile and body weight history.
///
/// The state follows the database through [ProfileRepository.watchProfile];
/// write events go to the repository one at a time.
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc(this._repository, this._files) : super(const ProfileLoading()) {
    on<ProfileSubscriptionRequested>(
      (event, emit) => emit.forEach(
        _repository.watchProfile(),
        onData: ProfileLoaded.new,
        onError: (error, _) => ProfileError(error.toString()),
      ),
    );
    on<ProfileWriteEvent>(
      (event, emit) => switch (event) {
        ProfileSaved() => _onSaved(event),
        WeightRecordAdded() => _addWeight(event.weightKg, note: event.note),
        WeightRecordDeleted() => _repository.deleteWeight(event.id),
      },
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
  }

  final ProfileRepository _repository;
  final AppFiles _files;

  Future<void> _onSaved(ProfileSaved event) async {
    final current = switch (state) {
      ProfileLoaded(:final data) => data,
      _ => null,
    };
    final oldPhoto = current?.profile.photoPath;
    final newPhoto = event.newPhoto;
    final photoPath = newPhoto == null
        ? oldPhoto
        : await _files.saveProfilePhoto(newPhoto);

    await _repository.saveProfile(
      UserProfileModel(
        name: event.name,
        heightCm: event.heightCm,
        targetWeightKg: event.targetWeightKg,
        birthDate: current?.profile.birthDate,
        photoPath: photoPath,
      ),
    );
    if (newPhoto != null && oldPhoto != null) await _files.delete(oldPhoto);

    if (event.currentWeightKg != current?.currentWeightKg) {
      await _addWeight(event.currentWeightKg);
    }
  }

  Future<void> _addWeight(double weightKg, {String? note}) =>
      _repository.addWeight(
        WeightRecordModel(
          id: const Uuid().v4(),
          weightKg: weightKg,
          measuredAt: DateTime.now(),
          note: note,
        ),
      );
}
