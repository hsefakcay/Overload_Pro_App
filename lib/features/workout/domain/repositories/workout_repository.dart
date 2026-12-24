import 'package:overload_pro_app/product/models/set_model.dart';

/// Logged sets.
///
/// Sets of one exercise on one day are stored under a shared exercise log;
/// callers work with sets only.
abstract interface class WorkoutRepository {
  /// Every logged set with its exercise, newest first.
  Stream<List<SetModel>> watchSets();

  /// Saves [set] under the log of its exercise on its day.
  Future<void> addSet(SetModel set);

  /// Replaces the stored set with the same id.
  Future<void> updateSet(SetModel set);

  /// Deletes the set, and its log when no set is left in it.
  Future<void> deleteSet(String id);
}
