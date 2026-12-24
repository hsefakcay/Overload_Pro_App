import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/constants/app_icons.dart';
import 'package:overload_pro_app/core/enums/muscle_group.dart';
import 'package:overload_pro_app/core/extensions/context_extension.dart';
import 'package:overload_pro_app/core/generated/l10n/app_localizations.dart';
import 'package:overload_pro_app/core/widgets/search_field.dart';
import 'package:overload_pro_app/features/exercise/domain/exercise_grouping.dart';
import 'package:overload_pro_app/features/exercise/domain/exercise_repository.dart';
import 'package:overload_pro_app/features/exercise/widgets/exercise_image.dart';
import 'package:overload_pro_app/features/exercise/widgets/muscle_group_filter.dart';
import 'package:overload_pro_app/features/workout/presentation/pages/add_workout_page.dart';
import 'package:overload_pro_app/product/di/locator.dart';
import 'package:overload_pro_app/product/models/exercise_model.dart';

/// First step of logging a set: pick the exercise, then its set page opens
/// on top ([AddWorkoutPage]). Back from there returns here.
class SelectExercisePage extends StatefulWidget {
  const SelectExercisePage({super.key});

  @override
  State<SelectExercisePage> createState() => _SelectExercisePageState();
}

class _SelectExercisePageState extends State<SelectExercisePage> {
  late final Stream<List<ExerciseModel>> _exercises =
      locator<ExerciseRepository>().watchExercises();
  MuscleGroup? _selectedGroup;
  String _query = '';

  Map<MuscleGroup?, List<ExerciseModel>> _sections(
    List<ExerciseModel> exercises,
  ) => groupExercisesByMuscle(
    exercises.where(
      (e) =>
          (_selectedGroup == null || e.muscleGroup == _selectedGroup) &&
          exerciseMatchesQuery(e, _query),
    ),
    context.l10n.localeName,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.selectExercise)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: SearchField(
              hintText: context.l10n.searchExercise,
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          MuscleGroupFilter(
            selected: _selectedGroup,
            onChanged: (group) => setState(() => _selectedGroup = group),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: StreamBuilder(
              stream: _exercises,
              builder: (context, snapshot) {
                final exercises = snapshot.data;
                if (exercises == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                final sections = _sections(exercises);
                if (sections.isEmpty) {
                  return _EmptyResult(message: context.l10n.noExercisesFound);
                }
                return _SectionedList(
                  sections: sections,
                  onTap: (exercise) => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => AddWorkoutPage(exercise: exercise),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionedList extends StatelessWidget {
  const _SectionedList({required this.sections, required this.onTap});

  final Map<MuscleGroup?, List<ExerciseModel>> sections;
  final ValueChanged<ExerciseModel> onTap;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[
      for (final MapEntry(key: group, value: exercises)
          in sections.entries) ...[
        _SectionHeader(group: group, count: exercises.length),
        for (final exercise in exercises)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ExerciseTile(
              exercise: exercise,
              onTap: () => onTap(exercise),
            ),
          ),
      ],
    ];
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: rows.length,
      itemBuilder: (_, index) => rows[index],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.group, required this.count});

  final MuscleGroup? group;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = group?.label(AppLocalizations.of(context)) ?? '—';
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 10),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: group?.color ?? theme.colorScheme.outline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$count',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseTile extends StatelessWidget {
  const _ExerciseTile({required this.exercise, required this.onTap});

  final ExerciseModel exercise;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              ExerciseImage(
                imagePath: exercise.imageAsset,
                width: 88,
                height: 88,
                borderRadius: const BorderRadius.all(Radius.circular(12)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  exercise.nameIn(AppLocalizations.of(context).localeName),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                AppIcons.chevronRight,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyResult extends StatelessWidget {
  const _EmptyResult({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            AppIcons.search,
            size: 48,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
