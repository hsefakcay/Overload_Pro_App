import 'package:overload_pro_app/product/models/set_model.dart';

sealed class WorkoutEvent {
  const WorkoutEvent();
}

/// Starts listening to the stored sets.
final class WorkoutSubscriptionRequested extends WorkoutEvent {
  const WorkoutSubscriptionRequested();
}

final class SetAdded extends WorkoutEvent {
  const SetAdded(this.set);
  final SetModel set;
}

final class SetUpdated extends WorkoutEvent {
  const SetUpdated(this.set);
  final SetModel set;
}

final class SetDeleted extends WorkoutEvent {
  const SetDeleted(this.id);
  final String id;
}
