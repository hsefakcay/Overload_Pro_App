import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/constants/app_icons.dart';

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
