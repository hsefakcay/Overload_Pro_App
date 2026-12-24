import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:overload_pro_app/features/exercise/data/exercise_seed.dart';

void main() {
  final seed = parseExerciseSeed(File(exerciseSeedAsset).readAsStringSync());

  test('every exercise has a muscle group and equipment', () {
    expect(seed, isNotEmpty);
    for (final exercise in seed) {
      expect(exercise.muscleGroup, isNotNull, reason: exercise.slug);
      expect(exercise.equipment, isNotNull, reason: exercise.slug);
    }
  });

  test('slugs and legacy ids are unique and slugs are snake_case', () {
    final slugs = seed.map((e) => e.slug).toList();
    expect(slugs.toSet(), hasLength(slugs.length));
    expect(slugs, everyElement(matches(RegExp(r'^[a-z0-9]+(_[a-z0-9]+)*$'))));

    final legacyIds = seed.expand((e) => e.legacyIds).toList();
    expect(legacyIds.toSet(), hasLength(legacyIds.length));
  });

  test('image assets exist and are named after the slug', () {
    for (final exercise in seed) {
      final asset = exercise.imageAsset;
      if (asset == null) continue;
      expect(asset, 'assets/exercises/${exercise.slug}.webp');
      expect(File(asset).existsSync(), isTrue, reason: asset);
    }
  });
}
