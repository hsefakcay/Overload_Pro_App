import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/constants/app_icons.dart';
import 'package:overload_pro_app/core/extensions/context_extension.dart';
import 'package:overload_pro_app/core/utils/decimal_input.dart';
import 'package:overload_pro_app/features/exercise/domain/set_extremes.dart';
import 'package:overload_pro_app/features/exercise/widgets/exercise_progress_chart.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_bloc.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_state.dart';
import 'package:overload_pro_app/product/models/exercise_model.dart';
import 'package:overload_pro_app/product/models/set_model.dart';

/// Progress chart and last set of one exercise.
class ExerciseProgressView extends StatelessWidget {
  const ExerciseProgressView({required this.exercise, super.key});

  final ExerciseModel exercise;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = exercise.nameIn(l10n.localeName);

    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: BlocBuilder<WorkoutBloc, WorkoutState>(
        builder: (context, state) {
          switch (state) {
            case WorkoutLoading():
              return const Center(child: CircularProgressIndicator());
            case WorkoutError(:final message):
              return Center(child: Text(message, style: context.bodyMedium));
            case WorkoutLoaded(:final sets):
              final exerciseSets = sets
                  .where((set) => set.exercise.id == exercise.id)
                  .toList();
              if (exerciseSets.isEmpty) {
                return Center(
                  child: Text(l10n.noWorkoutsDetail, style: context.bodyMedium),
                );
              }
              return ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  ExerciseProgressChart(
                    progressData: exerciseSets,
                    exerciseName: name,
                  ),
                  _LastSetCard(set: latestSet(exerciseSets)),
                ],
              );
          }
        },
      ),
    );
  }
}

class _LastSetCard extends StatelessWidget {
  const _LastSetCard({required this.set});

  final SetModel set;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: context.paddingMedium,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: colors.primary.withValues(alpha: 0.1),
              child: Padding(
                padding: context.paddingMedium,
                child: Row(
                  children: [
                    Icon(AppIcons.exercise, color: colors.primary),
                    const SizedBox(width: 8),
                    Text(
                      l10n.lastWorkoutDetails,
                      style: context.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: context.paddingMedium,
              child: Column(
                spacing: 12,
                children: [
                  _DetailRow(
                    label: l10n.weight,
                    value:
                        '${formatDecimal(set.weightKg, l10n.localeName)} '
                        '${l10n.kg}',
                    icon: AppIcons.weight,
                  ),
                  _DetailRow(
                    label: l10n.reps,
                    value: '${set.reps}',
                    icon: AppIcons.reps,
                  ),
                  _DetailRow(
                    label: l10n.setType,
                    value: set.setType.label(l10n),
                    icon: AppIcons.category,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: primary, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: context.bodySmall.copyWith(
                  color: theme.textTheme.bodySmall?.color?.withValues(
                    alpha: 0.7,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: context.bodyMedium.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
