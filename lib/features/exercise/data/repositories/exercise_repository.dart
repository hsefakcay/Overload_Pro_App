import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/generated/l10n/app_localizations.dart';
import 'package:overload_pro_app/product/models/exercise_model.dart';

@immutable
class ExerciseRepository {
  final List<ExerciseModel> _exercises = [
    // Chest Exercises
    const ExerciseModel(
      id: '1',
      name: 'Bench Press',
      muscleGroup: 'muscleGroupChest',
      imageUrl: 'assets/exercises/bench_press.webp',
    ),
    const ExerciseModel(
      id: '2',
      name: 'Incline Bench Press',
      muscleGroup: 'muscleGroupChest',
    ),
    const ExerciseModel(
      id: '3',
      name: 'Decline Bench Press',
      muscleGroup: 'muscleGroupChest',
    ),
    const ExerciseModel(
      id: '4',
      name: 'Dumbbell Fly',
      muscleGroup: 'muscleGroupChest',
    ),
    const ExerciseModel(
      id: '5',
      name: 'Cable Crossover',
      muscleGroup: 'muscleGroupChest',
      imageUrl: 'assets/exercises/cable_crossover.webp',
    ),

    // Back Exercises
    const ExerciseModel(
      id: '6',
      name: 'Lat Pulldown',
      muscleGroup: 'muscleGroupBack',
      imageUrl: 'assets/exercises/lat_pulldown.webp',
    ),
    const ExerciseModel(
      id: '7',
      name: 'Barbell Row',
      muscleGroup: 'muscleGroupBack',
      imageUrl: 'assets/exercises/barbell_row.webp',
    ),
    const ExerciseModel(
      id: '8',
      name: 'Seated Cable Row',
      muscleGroup: 'muscleGroupBack',
    ),
    const ExerciseModel(
      id: '9',
      name: 'Pull-up',
      muscleGroup: 'muscleGroupBack',
    ),
    const ExerciseModel(
      id: '10',
      name: 'T-Bar Row',
      muscleGroup: 'muscleGroupBack',
    ),

    // Leg Exercises
    const ExerciseModel(
      id: '11',
      name: 'Squat',
      muscleGroup: 'muscleGroupLegs',
    ),
    const ExerciseModel(
      id: '12',
      name: 'Leg Press',
      muscleGroup: 'muscleGroupLegs',
    ),
    const ExerciseModel(
      id: '13',
      name: 'Romanian Deadlift',
      muscleGroup: 'muscleGroupLegs',
    ),
    const ExerciseModel(
      id: '14',
      name: 'Leg Extension',
      muscleGroup: 'muscleGroupLegs',
    ),
    const ExerciseModel(
      id: '15',
      name: 'Leg Curl',
      muscleGroup: 'muscleGroupLegs',
    ),

    // Shoulder Exercises
    const ExerciseModel(
      id: '16',
      name: 'Military Press',
      muscleGroup: 'muscleGroupShoulders',
    ),
    const ExerciseModel(
      id: '17',
      name: 'Lateral Raise',
      muscleGroup: 'muscleGroupShoulders',
      imageUrl: 'assets/exercises/dumbbell_lateral_raise.webp',
    ),
    const ExerciseModel(
      id: '18',
      name: 'Front Raise',
      muscleGroup: 'muscleGroupShoulders',
    ),
    const ExerciseModel(
      id: '19',
      name: 'Face Pull',
      muscleGroup: 'muscleGroupShoulders',
    ),
    const ExerciseModel(
      id: '20',
      name: 'Reverse Fly',
      muscleGroup: 'muscleGroupShoulders',
    ),

    // Arm Exercises
    const ExerciseModel(
      id: '21',
      name: 'Barbell Curl',
      muscleGroup: 'muscleGroupArms',
      imageUrl: 'assets/exercises/barbell_curl.webp',
    ),
    const ExerciseModel(
      id: '22',
      name: 'Tricep Pushdown',
      muscleGroup: 'muscleGroupArms',
    ),
    const ExerciseModel(
      id: '23',
      name: 'Hammer Curl',
      muscleGroup: 'muscleGroupArms',
    ),
    const ExerciseModel(
      id: '24',
      name: 'Skull Crusher',
      muscleGroup: 'muscleGroupArms',
    ),
    const ExerciseModel(
      id: '25',
      name: 'Preacher Curl',
      muscleGroup: 'muscleGroupArms',
    ),

    // Abdominal Exercises
    const ExerciseModel(
      id: '26',
      name: 'Crunch',
      muscleGroup: 'muscleGroupAbs',
    ),
    const ExerciseModel(
      id: '27',
      name: 'Plank',
      muscleGroup: 'muscleGroupAbs',
    ),
    const ExerciseModel(
      id: '28',
      name: 'Russian Twist',
      muscleGroup: 'muscleGroupAbs',
    ),
    const ExerciseModel(
      id: '29',
      name: 'Leg Raise',
      muscleGroup: 'muscleGroupAbs',
    ),
    const ExerciseModel(
      id: '30',
      name: 'Cable Woodchopper',
      muscleGroup: 'muscleGroupAbs',
    ),

    // Glute Exercises
    const ExerciseModel(
      id: '31',
      name: 'Hip Thrust',
      muscleGroup: 'muscleGroupGlutes',
    ),
    const ExerciseModel(
      id: '32',
      name: 'Glute Bridge',
      muscleGroup: 'muscleGroupGlutes',
    ),
    const ExerciseModel(
      id: '33',
      name: 'Bulgarian Split Squat',
      muscleGroup: 'muscleGroupGlutes',
    ),
    const ExerciseModel(
      id: '34',
      name: 'Cable Kickback',
      muscleGroup: 'muscleGroupGlutes',
    ),
    const ExerciseModel(
      id: '35',
      name: 'Side Leg Raise',
      muscleGroup: 'muscleGroupGlutes',
    ),
    const ExerciseModel(
      id: '36',
      name: 'Incline Dumbbell Press',
      muscleGroup: 'muscleGroupChest',
      imageUrl: 'assets/exercises/incline_dumbbell_press.webp',
    ),
    const ExerciseModel(
      id: '37',
      name: 'Machine Chest Press',
      muscleGroup: 'muscleGroupChest',
      imageUrl: 'assets/exercises/machine_chest_press.webp',
    ),
    const ExerciseModel(
      id: '38',
      name: 'Pec Deck',
      muscleGroup: 'muscleGroupChest',
      imageUrl: 'assets/exercises/pec_deck.webp',
    ),
    const ExerciseModel(
      id: '39',
      name: 'Machine Shoulder Press',
      muscleGroup: 'muscleGroupShoulders',
      imageUrl: 'assets/exercises/machine_shoulder_press.webp',
    ),
  ];

  List<ExerciseModel> getAllExercises() {
    return _exercises;
  }

  List<String?> getAllMuscleGroups(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final muscleGroups = _exercises.map((e) => e.muscleGroup).toSet().toList()
      ..sort();

    return muscleGroups.map((group) {
      switch (group) {
        case 'muscleGroupChest':
          return localizations.muscleGroupChest;
        case 'muscleGroupBack':
          return localizations.muscleGroupBack;
        case 'muscleGroupLegs':
          return localizations.muscleGroupLegs;
        case 'muscleGroupShoulders':
          return localizations.muscleGroupShoulders;
        case 'muscleGroupArms':
          return localizations.muscleGroupArms;
        case 'muscleGroupAbs':
          return localizations.muscleGroupAbs;
        case 'muscleGroupGlutes':
          return localizations.muscleGroupGlutes;
        default:
          return group;
      }
    }).toList();
  }

  String getMuscleGroupTranslation(BuildContext context, String muscleGroup) {
    final localizations = AppLocalizations.of(context)!;
    switch (muscleGroup) {
      case 'muscleGroupChest':
        return localizations.muscleGroupChest;
      case 'muscleGroupBack':
        return localizations.muscleGroupBack;
      case 'muscleGroupLegs':
        return localizations.muscleGroupLegs;
      case 'muscleGroupShoulders':
        return localizations.muscleGroupShoulders;
      case 'muscleGroupArms':
        return localizations.muscleGroupArms;
      case 'muscleGroupAbs':
        return localizations.muscleGroupAbs;
      case 'muscleGroupGlutes':
        return localizations.muscleGroupGlutes;
      default:
        return muscleGroup;
    }
  }

  String? getMuscleGroupIdentifier(
    BuildContext context,
    String translatedName,
  ) {
    final localizations = AppLocalizations.of(context)!;
    if (translatedName == localizations.muscleGroupChest) {
      return 'muscleGroupChest';
    }
    if (translatedName == localizations.muscleGroupBack) {
      return 'muscleGroupBack';
    }
    if (translatedName == localizations.muscleGroupLegs) {
      return 'muscleGroupLegs';
    }
    if (translatedName == localizations.muscleGroupShoulders) {
      return 'muscleGroupShoulders';
    }
    if (translatedName == localizations.muscleGroupArms) {
      return 'muscleGroupArms';
    }
    if (translatedName == localizations.muscleGroupAbs) return 'muscleGroupAbs';
    if (translatedName == localizations.muscleGroupGlutes) {
      return 'muscleGroupGlutes';
    }
    return null;
  }

  List<ExerciseModel> getExercisesByMuscleGroup(
    String muscleGroup, [
    BuildContext? context,
  ]) {
    // If context is provided, try to get the identifier from the
    // translated name.
    String? identifier;
    if (context != null) {
      identifier = getMuscleGroupIdentifier(context, muscleGroup);
    }

    // If identifier is not found, use the original muscleGroup value
    // This handles both translated names and direct identifier usage
    return _exercises
        .where(
          (exercise) => exercise.muscleGroup == (identifier ?? muscleGroup),
        )
        .toList();
  }

  ExerciseModel? getExerciseById(String id) {
    try {
      return _exercises.firstWhere((exercise) => exercise.id == id);
    } catch (e) {
      return null;
    }
  }
}
