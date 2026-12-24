import 'package:equatable/equatable.dart';
import 'package:overload_pro_app/product/models/user_profile_model.dart';
import 'package:overload_pro_app/product/models/weight_record_model.dart';

/// Profile with its body weight history.
class ProfileData extends Equatable {
  const ProfileData({required this.profile, required this.weights});

  final UserProfileModel profile;

  /// Newest first.
  final List<WeightRecordModel> weights;

  double? get currentWeightKg =>
      weights.isEmpty ? null : weights.first.weightKg;

  @override
  List<Object?> get props => [profile, weights];
}

abstract interface class ProfileRepository {
  /// The profile and weights, emitted again whenever either changes.
  Stream<ProfileData> watchProfile();

  Future<void> saveProfile(UserProfileModel profile);

  Future<void> addWeight(WeightRecordModel record);

  Future<void> deleteWeight(String id);
}
