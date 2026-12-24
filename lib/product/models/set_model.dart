import 'package:equatable/equatable.dart';
import 'package:overload_pro_app/core/enums/set_type.dart';
import 'package:overload_pro_app/product/models/exercise_model.dart';

/// One logged set of an exercise.
class SetModel extends Equatable {
  const SetModel({
    required this.id,
    required this.exercise,
    required this.weightKg,
    required this.reps,
    required this.setType,
    required this.completedAt,
    this.note,
  });

  final String id;
  final ExerciseModel exercise;

  /// Always kilograms; pounds are a display setting only.
  final double weightKg;
  final int reps;
  final SetType setType;
  final DateTime completedAt;
  final String? note;

  /// Copy with the given fields replaced. Pass `note: ''` to clear the note.
  SetModel copyWith({
    ExerciseModel? exercise,
    double? weightKg,
    int? reps,
    SetType? setType,
    DateTime? completedAt,
    String? note,
  }) => SetModel(
    id: id,
    exercise: exercise ?? this.exercise,
    weightKg: weightKg ?? this.weightKg,
    reps: reps ?? this.reps,
    setType: setType ?? this.setType,
    completedAt: completedAt ?? this.completedAt,
    note: note == null ? this.note : (note.isEmpty ? null : note),
  );

  @override
  List<Object?> get props => [
    id,
    exercise,
    weightKg,
    reps,
    setType,
    completedAt,
    note,
  ];
}
