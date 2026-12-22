import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/constants/app_icons.dart';
import 'package:overload_pro_app/features/exercise/data/repositories/exercise_repository.dart';
import 'package:overload_pro_app/product/di/locator.dart';
import 'package:overload_pro_app/product/models/exercise_model.dart';

/// Square exercise thumbnail.
///
/// Shows the bundled asset at [imagePath] and falls back to a neutral
/// exercise icon when the path is empty or the asset cannot be loaded
/// (for example an exercise that has no image yet).
class ExerciseImage extends StatelessWidget {
  const ExerciseImage({
    required this.imagePath,
    this.width = 50,
    this.height = 50,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
    super.key,
  });

  /// Thumbnail of [exercise].
  ///
  /// Logged sets keep a copy of the exercise from when they were saved, so
  /// their image path can be outdated. The current catalogue entry wins; the
  /// saved path is the fallback (for example for custom exercises).
  ExerciseImage.forExercise(
    ExerciseModel exercise, {
    double width = 50,
    double height = 50,
    BorderRadius borderRadius = const BorderRadius.all(Radius.circular(8)),
    Key? key,
  }) : this(
          imagePath: _currentImagePath(exercise),
          width: width,
          height: height,
          borderRadius: borderRadius,
          key: key,
        );

  final String? imagePath;
  final double width;
  final double height;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final path = imagePath;
    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        width: width,
        height: height,
        child: path == null || path.isEmpty
            ? const _Placeholder()
            : Image.asset(
                path,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const _Placeholder(),
              ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainerHigh,
      child: Icon(
        AppIcons.exercise,
        color: colors.onSurfaceVariant.withValues(alpha: 0.6),
      ),
    );
  }
}

String? _currentImagePath(ExerciseModel exercise) {
  final catalogue = locator.isRegistered<ExerciseRepository>()
      ? locator<ExerciseRepository>().getExerciseById(exercise.id)
      : null;
  return catalogue?.imageUrl ?? exercise.imageUrl;
}
