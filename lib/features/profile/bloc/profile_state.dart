import 'package:equatable/equatable.dart';
import 'package:overload_pro_app/features/profile/domain/profile_repository.dart';
import 'package:overload_pro_app/product/models/user_profile_model.dart';
import 'package:overload_pro_app/product/models/weight_record_model.dart';

sealed class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

final class ProfileLoaded extends ProfileState {
  const ProfileLoaded(this.data);

  final ProfileData data;

  UserProfileModel get profile => data.profile;

  /// Newest first.
  List<WeightRecordModel> get weightRecords => data.weights;

  @override
  List<Object?> get props => [data];
}

final class ProfileError extends ProfileState {
  const ProfileError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
