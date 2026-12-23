import 'package:equatable/equatable.dart';
import 'package:overload_pro_app/core/enums/equipment.dart';
import 'package:overload_pro_app/core/enums/muscle_group.dart';

/// An exercise from the built-in catalogue or added by the user.
class ExerciseModel extends Equatable {
  const ExerciseModel({
    required this.id,
    required this.nameEn,
    this._nameTr,
    this.muscleGroup,
    this.equipment,
    this.imageAsset,
    this.imagePath,
    this.isCustom = false,
    this.archivedAt,
  });

  final String id;
  final String nameEn;
  final String? _nameTr;
  final MuscleGroup? muscleGroup;
  final Equipment? equipment;

  /// Bundled image path, `assets/exercises/<slug>.webp`.
  final String? imageAsset;

  /// User image relative to the app documents directory.
  final String? imagePath;
  final bool isCustom;
  final DateTime? archivedAt;

  String get nameTr => _nameTr ?? nameEn;

  /// Name in the language of [languageCode] (`tr` or `en`).
  String nameIn(String languageCode) =>
      languageCode.startsWith('tr') ? nameTr : nameEn;

  @override
  List<Object?> get props => [
    id,
    nameEn,
    _nameTr,
    muscleGroup,
    equipment,
    imageAsset,
    imagePath,
    isCustom,
    archivedAt,
  ];
}
