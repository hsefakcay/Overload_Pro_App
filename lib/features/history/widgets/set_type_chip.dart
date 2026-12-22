import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/enums/set_type.dart';
import 'package:overload_pro_app/core/extensions/context_extension.dart';

/// Small pill showing a set's type.
class SetTypeChip extends StatelessWidget {
  const SetTypeChip({required this.setType, super.key});

  final SetType setType;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        setType.label(context.l10n),
        style: context.bodySmall.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
