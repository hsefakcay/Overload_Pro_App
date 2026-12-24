import 'dart:io';

sealed class ProfileEvent {
  const ProfileEvent();
}

/// Starts listening to the stored profile and weights.
final class ProfileSubscriptionRequested extends ProfileEvent {
  const ProfileSubscriptionRequested();
}

/// Events that write; they run one at a time, in order.
sealed class ProfileWriteEvent extends ProfileEvent {
  const ProfileWriteEvent();
}

/// The edit form was saved. A changed [currentWeightKg] adds a weight
/// record; [newPhoto] replaces the profile photo.
final class ProfileSaved extends ProfileWriteEvent {
  const ProfileSaved({
    required this.name,
    required this.heightCm,
    required this.targetWeightKg,
    required this.currentWeightKg,
    this.newPhoto,
  });

  final String name;
  final double heightCm;
  final double targetWeightKg;
  final double currentWeightKg;
  final File? newPhoto;
}

final class WeightRecordAdded extends ProfileWriteEvent {
  const WeightRecordAdded({required this.weightKg, this.note});

  final double weightKg;
  final String? note;
}

final class WeightRecordDeleted extends ProfileWriteEvent {
  const WeightRecordDeleted(this.id);

  final String id;
}
