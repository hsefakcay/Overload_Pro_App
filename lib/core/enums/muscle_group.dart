import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/generated/l10n/app_localizations.dart';

/// Muscle groups in the order they are shown in lists and filters.
enum MuscleGroup {
  chest('muscleGroupChest', Color(0xFFE8A33D)),
  back('muscleGroupBack', Color(0xFFD9577A)),
  shoulders('muscleGroupShoulders', Color(0xFF4FA66A)),
  arms('muscleGroupArms', Color(0xFFE2704A)),
  legs('muscleGroupLegs', Color(0xFF4A8FD9)),
  glutes('muscleGroupGlutes', Color(0xFF9A7558)),
  abs('muscleGroupAbs', Color(0xFF9563C9));

  const MuscleGroup(this.key, this.color);

  /// Value stored on exercises and in the database (e.g. `muscleGroupChest`).
  final String key;

  /// Accent colour used for section markers and chips.
  final Color color;

  /// Returns the group for a stored [key], or `null` if it is unknown.
  static MuscleGroup? fromKey(String? key) {
    for (final group in values) {
      if (group.key == key) return group;
    }
    return null;
  }

  String label(AppLocalizations l10n) => switch (this) {
        MuscleGroup.chest => l10n.muscleGroupChest,
        MuscleGroup.back => l10n.muscleGroupBack,
        MuscleGroup.shoulders => l10n.muscleGroupShoulders,
        MuscleGroup.arms => l10n.muscleGroupArms,
        MuscleGroup.legs => l10n.muscleGroupLegs,
        MuscleGroup.glutes => l10n.muscleGroupGlutes,
        MuscleGroup.abs => l10n.muscleGroupAbs,
      };
}
