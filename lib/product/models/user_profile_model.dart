import 'package:equatable/equatable.dart';

/// What the user told about themselves. Every field is optional; the
/// current weight is the latest body weight record, not stored here.
class UserProfileModel extends Equatable {
  const UserProfileModel({
    this.name,
    this.heightCm,
    this.targetWeightKg,
    this.birthDate,
    this.photoPath,
  });

  final String? name;
  final double? heightCm;
  final double? targetWeightKg;
  final DateTime? birthDate;

  /// Photo relative to the app documents directory.
  final String? photoPath;

  @override
  List<Object?> get props => [
    name,
    heightCm,
    targetWeightKg,
    birthDate,
    photoPath,
  ];
}
