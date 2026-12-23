import 'package:equatable/equatable.dart';

/// One body weight measurement, in kilograms.
class WeightRecordModel extends Equatable {
  const WeightRecordModel({
    required this.id,
    required this.weightKg,
    required this.measuredAt,
    this.note,
  });

  final String id;
  final double weightKg;
  final DateTime measuredAt;
  final String? note;

  @override
  List<Object?> get props => [id, weightKg, measuredAt, note];
}
