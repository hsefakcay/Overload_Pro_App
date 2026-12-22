import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/enums/muscle_group.dart';
import 'package:overload_pro_app/core/generated/l10n/app_localizations.dart';

/// Horizontally scrolling chips: "All" plus one chip per muscle group.
///
/// [selected] is `null` when "All" is active.
class MuscleGroupFilter extends StatelessWidget {
  const MuscleGroupFilter({
    required this.selected,
    required this.onChanged,
    this.groups = MuscleGroup.values,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    super.key,
  });

  final MuscleGroup? selected;
  final ValueChanged<MuscleGroup?> onChanged;
  final List<MuscleGroup> groups;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: groups.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final group = index == 0 ? null : groups[index - 1];
          final isSelected = group == selected;
          return ChoiceChip(
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (group != null) ...[
                  _Dot(color: isSelected ? Colors.white : group.color),
                  const SizedBox(width: 6),
                ],
                Text(group?.label(l10n) ?? l10n.muscleGroupAll),
              ],
            ),
            selected: isSelected,
            labelStyle: isSelected
                ? ChipTheme.of(context).secondaryLabelStyle
                : null,
            onSelected: (_) => onChanged(group),
          );
        },
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
