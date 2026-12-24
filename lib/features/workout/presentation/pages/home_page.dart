import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/constants/app_icons.dart';
import 'package:overload_pro_app/core/enums/muscle_group.dart';
import 'package:overload_pro_app/core/extensions/context_extension.dart';
import 'package:overload_pro_app/core/mixins/localization_mixin.dart';
import 'package:overload_pro_app/features/exercise/widgets/muscle_group_filter.dart';
import 'package:overload_pro_app/features/history/domain/exercise_history.dart';
import 'package:overload_pro_app/features/workout/presentation/bloc/workout_bloc.dart';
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
      builder: (context, state) => switch (state) {
        WorkoutLoading() => const Center(child: CircularProgressIndicator()),
        WorkoutError(:final message) => _buildErrorView(message),
        WorkoutLoaded(:final sets) when sets.isEmpty => _buildEmptyView(),
        WorkoutLoaded(:final sets) => _buildExerciseList(sets),
      },
    );
  }

  Widget _buildExerciseList(List<SetModel> sets) {
    final histories = groupSetsByExercise(
      _selectedGroup == null
          ? sets
          : sets.where((set) => set.exercise.muscleGroup == _selectedGroup),
    );
    if (histories.isEmpty) return _buildEmptyCategoryView();

    return ListView.builder(
      padding: context.paddingMedium,
      itemCount: histories.length,
      itemBuilder: (context, index) {
        final history = histories[index];
        return ExerciseCard(
          key: ValueKey(history.exercise.id),
          history: history,
        );
      },
    );
  }

  Widget _buildErrorView(String message) {
    return Center(child: Text(message, style: context.bodyMedium));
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
                color: Theme.of(context).colorScheme.onSurface
                    .withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
