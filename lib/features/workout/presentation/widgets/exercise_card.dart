import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/constants/app_icons.dart';
import 'package:overload_pro_app/core/enums/set_type.dart';
import 'package:overload_pro_app/core/extensions/context_extension.dart';
import 'package:overload_pro_app/core/utils/decimal_input.dart';
import 'package:overload_pro_app/features/exercise/domain/set_extremes.dart';
import 'package:overload_pro_app/features/exercise/view/exercise_progress_view.dart';
import 'package:overload_pro_app/features/exercise/widgets/exercise_image.dart';
import 'package:overload_pro_app/features/history/domain/exercise_history.dart';

/// Home screen card of one exercise: its record, last day and set count.
class ExerciseCard extends StatelessWidget {
  const ExerciseCard({required this.history, super.key});

  final ExerciseHistory history;

  static Color _setTypeColor(SetType setType) => switch (setType) {
    SetType.failure => Colors.red,
    SetType.warmUp => Colors.orange,
    SetType.rir1_2 => Colors.green,
    SetType.dropSet => Colors.purple,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = context.bodySmall.copyWith(
      color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7),
    );
    final exercise = history.exercise;
    final best = heaviestSet(history.sets);
    final typeColor = _setTypeColor(best.setType);

    return Card(
      margin: EdgeInsets.only(bottom: context.lowValue),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: ExerciseImage.forExercise(
          exercise,
          width: 72,
          height: 72,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                exercise.nameIn(l10n.localeName),
                style: context.bodyMedium.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            Icon(AppIcons.lastSession, size: 14, color: muted.color),
            const SizedBox(width: 4),
            Text(
              DateFormat.yMMMd(l10n.localeName)
                  .format(history.lastSet.completedAt),
              style: muted,
            ),
          ],
        ),
        subtitle: Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: colors.secondary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(AppIcons.record, size: 16, color: colors.secondary),
                  const SizedBox(width: 4),
                  Text(
                    l10n.personalBest,
                    style: context.bodySmall.copyWith(
                      color: colors.secondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  _Pill(
                    color: colors.primary,
                    child: Text(
                      '${formatDecimal(best.weightKg, l10n.localeName)} '
                      '${l10n.kg} × ${best.reps}',
                      style: context.bodySmall.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _Pill(
                    color: typeColor,
                    child: Text(
                      best.setType.label(l10n),
                      style: context.bodySmall.copyWith(
                        color: typeColor,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(l10n.totalSets(history.sets.length), style: muted),
                ],
              ),
            ],
          ),
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => ExerciseProgressView(exercise: exercise),
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
    ),
    child: child,
  );
}
