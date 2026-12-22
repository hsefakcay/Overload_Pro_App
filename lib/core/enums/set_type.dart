/// Kind of a logged set.
enum SetType {
  warmUp,
  rir1_2,
  failure,
  dropSet,
}

extension SetTypeExtension on SetType {
  String get displayName {
    switch (this) {
      case SetType.warmUp:
        return 'Warm Up';
      case SetType.rir1_2:
        return 'RIR 1-2';
      case SetType.failure:
        return 'Failure';
      case SetType.dropSet:
        return 'Drop Set';
    }
  }
}
