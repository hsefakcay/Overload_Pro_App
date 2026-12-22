import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/constants/app_icons.dart';
import 'package:overload_pro_app/core/extensions/context_extension.dart';
import 'package:overload_pro_app/core/utils/date_labels.dart';
import 'package:overload_pro_app/core/utils/decimal_input.dart';
import 'package:overload_pro_app/features/exercise/widgets/exercise_image.dart';
import 'package:overload_pro_app/features/history/domain/exercise_history.dart';
import 'package:overload_pro_app/features/history/widgets/set_type_chip.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_bloc.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_event.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_state.dart';
import 'package:overload_pro_app/features/workout/presentation/pages/edit_workout_page.dart';
import 'package:overload_pro_app/product/models/exercise_model.dart';
import 'package:overload_pro_app/product/models/set_model.dart';

/// Every logged set of one exercise, grouped by day. A set is edited by
/// tapping it and deleted by swiping it away (with undo).
class ExerciseHistoryPage extends StatefulWidget {
  const ExerciseHistoryPage({required this.exercise, super.key});

  final ExerciseModel exercise;

  @override
  State<ExerciseHistoryPage> createState() => _ExerciseHistoryPageState();
}

class _ExerciseHistoryPageState extends State<ExerciseHistoryPage> {
  /// Sets swiped away but not yet removed by the bloc. A dismissed row has
  /// to leave the tree at once, before the delete finishes.
  final _hiddenIds = <String>{};

  void _delete(SetModel set) {
    setState(() => _hiddenIds.add(set.id));
    final bloc = context.read<WorkoutBloc>()..add(DeleteWorkout(set.id));
    final l10n = context.l10n;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          // A snack bar with an action stays until dismissed by default.
          // Undo is only offered for the default 4 seconds.
          persist: false,
          content: Text(l10n.setDeleted),
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () {
              bloc.add(AddWorkout(set));
              if (mounted) setState(() => _hiddenIds.remove(set.id));
            },
          ),
        ),
      );
  }

  void _edit(SetModel set) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => EditWorkoutPage(workout: set)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final key = exerciseKey(widget.exercise);
    return Scaffold(
      appBar: AppBar(title: Text(widget.exercise.name)),
      body: BlocBuilder<WorkoutBloc, WorkoutState>(
        builder: (context, state) {
          if (state is! WorkoutLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          final sets = state.workoutSets
              .where(
                (set) =>
                    exerciseKey(set.exercise) == key &&
                    !_hiddenIds.contains(set.id),
              )
              .toList();
          if (sets.isEmpty) {
            return Center(
              child: Text(l10n.noHistory, style: context.bodyLarge),
            );
          }

          final history = ExerciseHistory(
            exercise: widget.exercise,
            sets: groupSetsByExercise(sets).single.sets,
          );
          final days = groupSetsByDay(history.sets);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _Header(history: history),
              const SizedBox(height: 12),
              Text(
                l10n.historyHint,
                style: context.bodySmall.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              for (final day in days) ...[
                _DayHeader(day: day),
                for (final (index, set) in day.sets.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _SetTile(
                      key: ValueKey(set.id),
                      set: set,
                      number: index + 1,
                      isRecord: set.weight == history.bestWeight,
                      onTap: () => _edit(set),
                      onDelete: () => _delete(set),
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.history});

  final ExerciseHistory history;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final best = formatDecimal(history.bestWeight, l10n.localeName);
    return Row(
      children: [
        ExerciseImage.forExercise(
          history.exercise,
          width: 96,
          height: 96,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(AppIcons.record, size: 16, color: colors.primary),
                  const SizedBox(width: 6),
                  Text(
                    l10n.personalBest,
                    style: context.bodySmall.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '$best ${l10n.kg}',
                style: context.headlineSmall.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.setCount(history.sets.length),
                style: context.bodySmall.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day});

  final HistoryDay day;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Row(
        children: [
          Text(
            dayLabel(day.day, l10n),
            style: context.titleSmall.copyWith(fontWeight: FontWeight.w700),
          ),
          const Spacer(),
          Text(
            l10n.setCount(day.sets.length),
            style: context.bodySmall.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _SetTile extends StatelessWidget {
  const _SetTile({
    required this.set,
    required this.number,
    required this.isRecord,
    required this.onTap,
    required this.onDelete,
    super.key,
  });

  final SetModel set;
  final int number;
  final bool isRecord;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  static const _radius = BorderRadius.all(Radius.circular(14));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final weight = formatDecimal(set.weight, l10n.localeName);
    final notes = set.notes;

    return Dismissible(
      key: ValueKey('dismiss-${set.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: _radius,
        ),
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.delete,
                  style: context.bodyMedium.copyWith(
                    color: colors.onErrorContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(AppIcons.delete, color: colors.onErrorContainer),
              ],
            ),
          ),
        ),
      ),
      child: Material(
        color: colors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: _radius,
          side: BorderSide(color: colors.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: colors.surfaceContainerHighest,
                  child: Text(
                    '$number',
                    style: context.bodySmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '$weight ${l10n.kg} × ${set.reps}',
                            style: context.bodyLarge.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (isRecord) ...[
                            const SizedBox(width: 6),
                            Icon(
                              AppIcons.recordSelected,
                              size: 16,
                              color: colors.primary,
                            ),
                          ],
                        ],
                      ),
                      if (notes != null && notes.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          notes,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.bodySmall.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                SetTypeChip(setType: set.setType),
                const SizedBox(width: 4),
                Icon(
                  AppIcons.edit,
                  size: 18,
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
