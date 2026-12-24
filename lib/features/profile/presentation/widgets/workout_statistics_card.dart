import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/enums/muscle_group.dart';
import 'package:overload_pro_app/core/extensions/context_extension.dart';
import 'package:overload_pro_app/core/mixins/localization_mixin.dart';
import 'package:overload_pro_app/core/utils/decimal_input.dart';
import 'package:overload_pro_app/product/models/set_model.dart';

class WorkoutStatisticsCard extends StatefulWidget {
  const WorkoutStatisticsCard({required this.sets, super.key});

  final List<SetModel> sets;

  @override
  State<WorkoutStatisticsCard> createState() => _WorkoutStatisticsCardState();
}

class _WorkoutStatisticsCardState extends State<WorkoutStatisticsCard>
    with LocalizationMixin {
  @override
  Widget build(BuildContext context) {
    final exerciseStats = _calculateExerciseStats(widget.sets);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: context.paddingMedium,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMostFrequentExercises(context, exerciseStats),
            const SizedBox(height: 16),
            _buildHighestWeights(context, exerciseStats),
            const SizedBox(height: 16),
            _buildMuscleGroupDistribution(context, exerciseStats),
          ],
        ),
      ),
    );
  }

  Widget _buildMostFrequentExercises(
    BuildContext context,
    Map<String, ExerciseStats> exerciseStats,
  ) {
    final sortedExercises = exerciseStats.values.toList()
      ..sort((a, b) => b.totalSets.compareTo(a.totalSets));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.mostUsedExercise,
          style: context.titleSmall.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...sortedExercises
            .take(3)
            .map(
              (stats) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        stats.exerciseName,
                        style: context.bodyMedium,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        l10n.setCount(stats.totalSets),
                        style: context.bodySmall.copyWith(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }

  Widget _buildHighestWeights(
    BuildContext context,
    Map<String, ExerciseStats> exerciseStats,
  ) {
    final sortedExercises = exerciseStats.values.toList()
      ..sort((a, b) => b.highestWeight.compareTo(a.highestWeight));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.maxWeight,
          style: context.titleSmall.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...sortedExercises
            .take(3)
            .map(
              (stats) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        stats.exerciseName,
                        style: context.bodyMedium,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.secondary
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${formatDecimal(stats.highestWeight, l10n.localeName)}'
                        ' ${l10n.kg}',
                        style: context.bodySmall.copyWith(
                          color: Theme.of(context).colorScheme.secondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }

  Widget _buildMuscleGroupDistribution(
    BuildContext context,
    Map<String, ExerciseStats> exerciseStats,
  ) {
    final muscleGroupStats = <String, int>{};
    for (final stats in exerciseStats.values) {
      final muscleGroup = stats.muscleGroup;
      if (muscleGroup == null) continue;
      final label = muscleGroup.label(l10n);
      muscleGroupStats[label] =
          (muscleGroupStats[label] ?? 0) + stats.totalSets;
    }

    final sortedMuscleGroups = muscleGroupStats.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.categoryLabel,
          style: context.titleSmall.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...sortedMuscleGroups
            .take(3)
            .map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(child: Text(entry.key, style: context.bodyMedium)),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.tertiary
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        l10n.setCount(entry.value),
                        style: context.bodySmall.copyWith(
                          color: Theme.of(context).colorScheme.tertiary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }

  Map<String, ExerciseStats> _calculateExerciseStats(List<SetModel> sets) {
    final exerciseStats = <String, ExerciseStats>{};

    for (final set in sets) {
      final stats = exerciseStats.putIfAbsent(
        set.exercise.id,
        () => ExerciseStats(
          exerciseName: set.exercise.nameIn(l10n.localeName),
          muscleGroup: set.exercise.muscleGroup,
        ),
      );
      stats.totalSets++;
      if (set.weightKg > stats.highestWeight) {
        stats.highestWeight = set.weightKg;
      }
    }

    return exerciseStats;
  }
}

class ExerciseStats {
  ExerciseStats({required this.exerciseName, required this.muscleGroup});

  final String exerciseName;
  final MuscleGroup? muscleGroup;
  int totalSets = 0;
  double highestWeight = 0;
}
