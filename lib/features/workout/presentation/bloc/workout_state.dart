import 'package:equatable/equatable.dart';
import 'package:overload_pro_app/product/models/set_model.dart';

sealed class WorkoutState extends Equatable {
  const WorkoutState();

  @override
  List<Object?> get props => [];
}

final class WorkoutLoading extends WorkoutState {
  const WorkoutLoading();
}

final class WorkoutLoaded extends WorkoutState {
  const WorkoutLoaded(this.sets);

  /// Every logged set, newest first.
  final List<SetModel> sets;

  @override
  List<Object?> get props => [sets];
}

final class WorkoutError extends WorkoutState {
  const WorkoutError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
