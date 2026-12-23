import 'package:overload_pro_app/features/exercise/domain/set_extremes.dart';
import 'package:overload_pro_app/features/history/domain/exercise_history.dart';
import 'package:overload_pro_app/product/models/set_model.dart';

/// Estimated one-rep max with the Epley formula: `w × (1 + reps / 30)`.
///
/// A single rep is its own max; zero reps estimate nothing.
double epleyOneRepMax(double weightKg, int reps) {
  if (reps <= 0) return 0;
  if (reps == 1) return weightKg;
  return weightKg * (1 + reps / 30);
}

/// Total load of [sets]: the sum of weight × reps.
double volumeOf(Iterable<SetModel> sets) =>
    sets.fold(0, (sum, set) => sum + set.weightKg * set.reps);

/// Personal records of one exercise.
class ExerciseRecords {
  const ExerciseRecords({
    required this.heaviestSet,
    required this.mostRepsSet,
    required this.bestOneRepMaxSet,
    required this.bestOneRepMax,
    required this.bestDayVolume,
  });

  /// Heaviest set; more reps wins on equal weight.
  final SetModel heaviestSet;

  /// Set with the most reps; heavier wins on equal reps.
  final SetModel mostRepsSet;

  /// Set with the highest estimated one-rep max.
  final SetModel bestOneRepMaxSet;
  final double bestOneRepMax;

  /// Highest volume reached in a single day.
  final double bestDayVolume;
}

/// Works out records from logged sets. Pure Dart, no I/O.
abstract final class RecordCalculator {
  /// Records of [sets], which belong to one exercise; null when empty.
  static ExerciseRecords? of(Iterable<SetModel> sets) {
    if (sets.isEmpty) return null;

    final mostReps = sets.reduce((best, set) {
      if (set.reps != best.reps) return set.reps > best.reps ? set : best;
      return set.weightKg > best.weightKg ? set : best;
    });
    final bestOneRm = sets.reduce(
      (best, set) =>
          epleyOneRepMax(set.weightKg, set.reps) >
              epleyOneRepMax(best.weightKg, best.reps)
          ? set
          : best,
    );
    final bestDayVolume = groupSetsByDay(sets)
        .map((day) => volumeOf(day.sets))
        .reduce((a, b) => a > b ? a : b);

    return ExerciseRecords(
      heaviestSet: heaviestSet(sets),
      mostRepsSet: mostReps,
      bestOneRepMaxSet: bestOneRm,
      bestOneRepMax: epleyOneRepMax(bestOneRm.weightKg, bestOneRm.reps),
      bestDayVolume: bestDayVolume,
    );
  }
}
