import 'package:overload_pro_app/features/history/domain/exercise_history.dart';
import 'package:overload_pro_app/product/models/set_model.dart';

int _byDate(SetModel a, SetModel b) => a.completedAt.compareTo(b.completedAt);

/// The heaviest set; on equal weight the one with more reps, then the newest.
SetModel heaviestSet(Iterable<SetModel> sets) => sets.reduce((best, set) {
  final byWeight = set.weightKg.compareTo(best.weightKg);
  if (byWeight != 0) return byWeight > 0 ? set : best;
  final byReps = set.reps.compareTo(best.reps);
  if (byReps != 0) return byReps > 0 ? set : best;
  return _byDate(set, best) > 0 ? set : best;
});

/// The lightest set; on equal weight the one with fewer reps, then the newest.
SetModel lightestSet(Iterable<SetModel> sets) => sets.reduce((low, set) {
  final byWeight = set.weightKg.compareTo(low.weightKg);
  if (byWeight != 0) return byWeight < 0 ? set : low;
  final byReps = set.reps.compareTo(low.reps);
  if (byReps != 0) return byReps < 0 ? set : low;
  return _byDate(set, low) > 0 ? set : low;
});

/// The newest set.
SetModel latestSet(Iterable<SetModel> sets) =>
    sets.reduce((latest, set) => _byDate(set, latest) > 0 ? set : latest);

/// The heaviest set of each training day, oldest day first.
///
/// Plotting every set would mix warm-ups with working sets; one point per
/// day shows whether the top set is going up.
List<SetModel> topSetPerDay(Iterable<SetModel> sets) => [
  for (final day in groupSetsByDay(sets).reversed) heaviestSet(day.sets),
];
