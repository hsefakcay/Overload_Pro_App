import 'package:overload_pro_app/product/models/set_model.dart';

int _byDate(SetModel a, SetModel b) =>
    (a.completedAt ?? DateTime(0)).compareTo(b.completedAt ?? DateTime(0));

/// The heaviest set; on equal weight the one with more reps, then the newest.
SetModel heaviestSet(Iterable<SetModel> sets) => sets.reduce((best, set) {
      final byWeight = set.weight.compareTo(best.weight);
      if (byWeight != 0) return byWeight > 0 ? set : best;
      final byReps = set.reps.compareTo(best.reps);
      if (byReps != 0) return byReps > 0 ? set : best;
      return _byDate(set, best) > 0 ? set : best;
    });

/// The lightest set; on equal weight the one with fewer reps, then the newest.
SetModel lightestSet(Iterable<SetModel> sets) => sets.reduce((low, set) {
      final byWeight = set.weight.compareTo(low.weight);
      if (byWeight != 0) return byWeight < 0 ? set : low;
      final byReps = set.reps.compareTo(low.reps);
      if (byReps != 0) return byReps < 0 ? set : low;
      return _byDate(set, low) > 0 ? set : low;
    });
