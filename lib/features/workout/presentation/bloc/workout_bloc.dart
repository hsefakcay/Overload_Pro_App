import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:overload_pro_app/features/workout/domain/repositories/workout_repository.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_event.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_state.dart';

/// Logged sets for the whole app.
///
/// The state follows the database: writes go to the repository and the
/// updated list arrives through [WorkoutRepository.watchSets].
class WorkoutBloc extends Bloc<WorkoutEvent, WorkoutState> {
  WorkoutBloc(this._repository) : super(const WorkoutLoading()) {
    on<WorkoutSubscriptionRequested>(_onSubscriptionRequested);
    on<SetAdded>((event, _) => _repository.addSet(event.set));
    on<SetUpdated>((event, _) => _repository.updateSet(event.set));
    on<SetDeleted>((event, _) => _repository.deleteSet(event.id));
  }

  final WorkoutRepository _repository;

  Future<void> _onSubscriptionRequested(
    WorkoutSubscriptionRequested event,
    Emitter<WorkoutState> emit,
  ) => emit.forEach(
    _repository.watchSets(),
    onData: WorkoutLoaded.new,
    onError: (error, _) => WorkoutError(error.toString()),
  );
}
