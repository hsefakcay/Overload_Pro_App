import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/extensions/context_extension.dart';
import 'package:overload_pro_app/features/exercise/widgets/exercise_image.dart';
import 'package:overload_pro_app/product/models/exercise_model.dart';

class ExerciseListItem extends StatelessWidget {
  const ExerciseListItem({
    required this.exercise,
    required this.isSelected,
    required this.onTap,
    super.key,
  });
  final ExerciseModel exercise;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: isSelected ? 8 : 2,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isSelected
            ? BorderSide(
                color: Theme.of(context).colorScheme.primary,
                width: 3,
              )
            : BorderSide(
                color: Theme.of(context).colorScheme.secondary,
                width: 0.5,
              ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Row(
          children: [
            Padding(
              padding: context.paddingLow,
              child: _buildExerciseImage(context),
            ),
            Expanded(
              child: _buildExerciseDetails(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExerciseImage(BuildContext context) {
    return Hero(
      tag: 'exercise_${exercise.id}',
      child: ExerciseImage(
        imagePath: exercise.imageUrl,
        width: context.dynamicWidth(0.25),
        height: context.dynamicWidth(0.2),
        borderRadius: const BorderRadius.horizontal(
          left: Radius.circular(12),
        ),
      ),
    );
  }

  Widget _buildExerciseDetails(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            exercise.name,
            style: context.titleMedium.copyWith(
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            exercise.muscleGroup ?? '',
            style: context.bodyMedium,
          ),
        ],
      ),
    );
  }
}
