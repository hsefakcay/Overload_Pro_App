import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/constants/app_icons.dart';
import 'package:overload_pro_app/core/extensions/context_extension.dart';
import 'package:overload_pro_app/core/utils/date_labels.dart';
import 'package:overload_pro_app/core/utils/decimal_input.dart';
import 'package:overload_pro_app/features/exercise/widgets/exercise_image.dart';
import 'package:overload_pro_app/features/history/domain/exercise_history.dart';
import 'package:overload_pro_app/features/history/exercise_history_page.dart';
import 'package:overload_pro_app/features/history/widgets/set_type_chip.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_bloc.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_state.dart';

/// Workout history, one card per exercise with its last set.
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.historyTitle,
          style: context.titleLarge.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
      body: BlocBuilder<WorkoutBloc, WorkoutState>(
        builder: (context, state) {
          if (state is WorkoutError) {
            return Center(
              child: Text(state.message, style: context.bodyMedium),
            );
          }
          if (state is! WorkoutLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          final histories = groupSetsByExercise(state.workoutSets);
          if (histories.isEmpty) {
            return Center(
              child: Text(
                l10n.noHistory,
                style: context.bodyLarge.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            );
          }

          return ListView.separated(
            // Leaves room for the floating action button.
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: histories.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) =>
                _ExerciseHistoryCard(history: histories[index]),
          );
        },
      ),
    );
  }
}

class _ExerciseHistoryCard extends StatelessWidget {
  const _ExerciseHistoryCard({required this.history});

  final ExerciseHistory history;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final lastSet = history.lastSet;
    final date = lastSet.completedAt;
    final weight = formatDecimal(lastSet.weight, l10n.localeName);
    final mutedStyle = context.bodySmall.copyWith(
      color: colors.onSurfaceVariant,
    );

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => ExerciseHistoryPage(exercise: history.exercise),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ExerciseImage.forExercise(
                history.exercise,
                width: 72,
                height: 72,
                borderRadius: const BorderRadius.all(Radius.circular(12)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      history.exercise.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${l10n.lastSet}  ',
                            style: mutedStyle,
                          ),
                          TextSpan(
                            text: '$weight ${l10n.kg} × ${lastSet.reps}',
                            style: context.bodyLarge.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        SetTypeChip(setType: lastSet.setType),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            [
                              if (date != null) dayLabel(date, l10n),
                              l10n.setCount(history.lastSessionSets.length),
                            ].join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: mutedStyle,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(AppIcons.chevronRight, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
