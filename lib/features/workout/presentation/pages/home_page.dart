import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/constants/app_icons.dart';
import 'package:overload_pro_app/core/enums/muscle_group.dart';
import 'package:overload_pro_app/core/extensions/context_extension.dart';
import 'package:overload_pro_app/core/mixins/localization_mixin.dart';
import 'package:overload_pro_app/features/exercise/widgets/muscle_group_filter.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_bloc.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_event.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_state.dart';
import 'package:overload_pro_app/features/workout/presentation/widgets/exercise_card.dart';
import 'package:overload_pro_app/product/models/set_model.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with LocalizationMixin {
  MuscleGroup? _selectedGroup;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildCategoryFilter(),
          Expanded(child: _buildWorkoutList()),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(title: Text(l10n.homeTitle));
  }

  Widget _buildCategoryFilter() {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: MuscleGroupFilter(
        selected: _selectedGroup,
        onChanged: (group) => setState(() => _selectedGroup = group),
      ),
    );
  }

  Widget _buildWorkoutList() {
    return BlocBuilder<WorkoutBloc, WorkoutState>(
      builder: (context, state) {
        if (state is WorkoutInitial) {
          context.read<WorkoutBloc>().add(LoadWorkouts());
          return const Center(child: CircularProgressIndicator());
        }

        if (state is WorkoutLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is WorkoutError) {
          return _buildErrorView(state.message);
        }

        if (state is WorkoutLoaded) {
          if (state.workoutSets.isEmpty) {
            return _buildEmptyView();
          }

          final exerciseGroups = _groupWorkoutsByExercise(state.workoutSets);

          if (exerciseGroups.isEmpty) {
            return _buildEmptyCategoryView();
          }

          final sortedExercises = _getSortedExercises(exerciseGroups);
          return _buildExerciseList(sortedExercises, exerciseGroups);
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildErrorView(String message) {
    return Center(
      child: Text(
        message,
        style: context.bodyMedium,
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            AppIcons.exercise,
            size: 64,
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.noWorkouts,
            style: context.bodyLarge.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCategoryView() {
    return Center(
      child: Padding(
        padding: context.paddingHigh,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              l10n.noCategoryWorkouts,
              style: context.titleMedium.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _selectedGroup != null
                  ? l10n.noCategoryWorkoutsDetail(_selectedGroup!.label(l10n))
                  : l10n.noWorkoutsDetail,
              style: context.bodyMedium.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Map<String, List<SetModel>> _groupWorkoutsByExercise(
    List<SetModel> workouts,
  ) {
    final exerciseGroups = <String, List<SetModel>>{};

    for (final workout in workouts) {
      if (_selectedGroup != null &&
          workout.exercise.muscleGroup != _selectedGroup!.key) {
        continue;
      }

      if (!exerciseGroups.containsKey(workout.exercise.name)) {
        exerciseGroups[workout.exercise.name] = [];
      }
      exerciseGroups[workout.exercise.name]!.add(workout);
    }

    return exerciseGroups;
  }

  List<String> _getSortedExercises(Map<String, List<SetModel>> exerciseGroups) {
    return exerciseGroups.keys.toList()
      ..sort((a, b) {
        final lastWorkoutA = exerciseGroups[a]!.reduce(
          (curr, next) =>
              curr.completedAt?.isAfter(next.completedAt ?? DateTime.now()) ??
                      false
                  ? curr
                  : next,
        );
        final lastWorkoutB = exerciseGroups[b]!.reduce(
          (curr, next) =>
              curr.completedAt?.isAfter(next.completedAt ?? DateTime.now()) ??
                      false
                  ? curr
                  : next,
        );
        return lastWorkoutB.completedAt
                ?.compareTo(lastWorkoutA.completedAt ?? DateTime.now()) ??
            0;
      });
  }

  Widget _buildExerciseList(
    List<String> sortedExercises,
    Map<String, List<SetModel>> exerciseGroups,
  ) {
    return ListView.builder(
      padding: context.paddingMedium,
      itemCount: sortedExercises.length,
      itemBuilder: (context, index) {
        final exerciseName = sortedExercises[index];
        final workouts = exerciseGroups[exerciseName]!;
        return ExerciseCard(
          exerciseName: exerciseName,
          workouts: workouts,
        );
      },
    );
  }
}
