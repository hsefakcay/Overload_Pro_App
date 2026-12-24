import 'dart:convert';

import 'package:overload_pro_app/core/enums/equipment.dart';
import 'package:overload_pro_app/core/enums/muscle_group.dart';

/// Asset holding the built-in exercises.
const exerciseSeedAsset = 'assets/data/exercises_seed.json';

/// A built-in exercise as described in the seed file.
class SeedExercise {
  const SeedExercise({
    required this.slug,
    required this.nameEn,
    required this.nameTr,
    this.muscleGroup,
    this.equipment,
    this.imageAsset,
    this.legacyIds = const [],
  });

  factory SeedExercise.fromJson(Map<String, dynamic> json) => SeedExercise(
    slug: json['slug'] as String,
    nameEn: json['nameEn'] as String,
    nameTr: json['nameTr'] as String,
    muscleGroup: _byName(MuscleGroup.values, json['muscleGroup']),
    equipment: _byName(Equipment.values, json['equipment']),
    imageAsset: json['imageAsset'] as String?,
    legacyIds: [
      for (final id in json['legacyIds'] as List? ?? const []) id.toString(),
    ],
  );

  final String slug;
  final String nameEn;
  final String nameTr;
  final MuscleGroup? muscleGroup;
  final Equipment? equipment;
  final String? imageAsset;

  /// Ids this exercise had in the old sqflite database.
  final List<String> legacyIds;
}

/// Parses the seed file contents.
List<SeedExercise> parseExerciseSeed(String source) {
  final json = jsonDecode(source) as Map<String, dynamic>;
  return [
    for (final entry in json['exercises'] as List)
      SeedExercise.fromJson(entry as Map<String, dynamic>),
  ];
}

T? _byName<T extends Enum>(List<T> values, Object? name) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return null;
}
