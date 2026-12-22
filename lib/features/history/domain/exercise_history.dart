import 'package:overload_pro_app/product/models/exercise_model.dart';
import 'package:overload_pro_app/product/models/set_model.dart';

/// All logged sets of one exercise, newest first.
class ExerciseHistory {
  ExerciseHistory({required this.exercise, required this.sets})
      : assert(sets.isNotEmpty, 'An exercise history needs at least one set');

  final ExerciseModel exercise;

  /// Sets ordered from the most recent to the oldest.
  final List<SetModel> sets;

  /// The most recently logged set.
  SetModel get lastSet => sets.first;

  /// Sets logged on the same day as [lastSet].
  List<SetModel> get lastSessionSets {
    final day = dayOf(lastSet);
    return sets.where((set) => dayOf(set) == day).toList();
  }

  /// Heaviest weight ever logged for this exercise.
  double get bestWeight =>
      sets.map((set) => set.weight).reduce((a, b) => a > b ? a : b);
}

/// One training day of an exercise.
class HistoryDay {
  const HistoryDay({required this.day, required this.sets});

  /// Midnight of the day.
  final DateTime day;

  /// Sets of the day in the order they were logged.
  final List<SetModel> sets;
}

/// Key used to group sets of the same exercise: its id, or its name for old
/// records saved without an id.
String exerciseKey(ExerciseModel exercise) =>
    exercise.id.isNotEmpty ? exercise.id : 'name:${exercise.name}';

/// Midnight of the day [set] was logged; sets without a date count as oldest.
DateTime dayOf(SetModel set) {
  final date = set.completedAt;
  if (date == null) return DateTime(0);
  return DateTime(date.year, date.month, date.day);
}

int _newestFirst(SetModel a, SetModel b) {
  final aDate = a.completedAt ?? DateTime(0);
  final bDate = b.completedAt ?? DateTime(0);
  return bDate.compareTo(aDate);
}

/// Groups [sets] by exercise. Exercises trained most recently come first.
List<ExerciseHistory> groupSetsByExercise(Iterable<SetModel> sets) {
  final byExercise = <String, List<SetModel>>{};
  for (final set in sets) {
    byExercise.putIfAbsent(exerciseKey(set.exercise), () => []).add(set);
  }
  final histories = [
    for (final group in byExercise.values)
      ExerciseHistory(
        exercise: group.first.exercise,
        sets: [...group]..sort(_newestFirst),
      ),
  ]..sort((a, b) => _newestFirst(a.lastSet, b.lastSet));
  return histories;
}

/// Splits [sets] into days, newest day first; sets inside a day stay in the
/// order they were logged.
List<HistoryDay> groupSetsByDay(Iterable<SetModel> sets) {
  final byDay = <DateTime, List<SetModel>>{};
  for (final set in sets) {
    byDay.putIfAbsent(dayOf(set), () => []).add(set);
  }
  return [
    for (final entry in byDay.entries)
      HistoryDay(
        day: entry.key,
        sets: [...entry.value]..sort((a, b) => _newestFirst(b, a)),
      ),
  ]..sort((a, b) => b.day.compareTo(a.day));
}
