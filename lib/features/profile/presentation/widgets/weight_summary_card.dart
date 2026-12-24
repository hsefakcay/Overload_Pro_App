import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/constants/app_icons.dart';
import 'package:overload_pro_app/core/enums/bmi_status_enum.dart';
import 'package:overload_pro_app/core/extensions/context_extension.dart';
import 'package:overload_pro_app/core/generated/l10n/app_localizations.dart';
import 'package:overload_pro_app/core/utils/decimal_input.dart';
import 'package:overload_pro_app/product/models/user_profile_model.dart';
import 'package:overload_pro_app/product/models/weight_record_model.dart';

class WeightSummaryCard extends StatelessWidget {
  const WeightSummaryCard({
    required this.profile,
    required this.weightRecords,
    required this.onBMITap,
    super.key,
  });
  final UserProfileModel profile;
  final List<WeightRecordModel> weightRecords;

  final ValueChanged<double> onBMITap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    String kg(double? value) =>
        value == null ? '–' : '${formatDecimal(value, locale)} ${l10n.kg}';
    final latestWeight = weightRecords.isEmpty
        ? null
        : weightRecords.first.weightKg;
    final heightCm = profile.heightCm;
    final bmi = latestWeight != null && heightCm != null
        ? latestWeight / ((heightCm / 100) * (heightCm / 100))
        : null;
    final weightChange = weightRecords.length >= 2
        ? weightRecords[0].weightKg - weightRecords[1].weightKg
        : null;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: context.paddingMedium,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                GestureDetector(
                  child: _buildWeightStat(
                    context,
                    l10n.currentWeight,
                    kg(latestWeight),
                    AppIcons.weight,
                    weightChange,
                    l10n,
                  ),
                ),
                GestureDetector(
                  child: _buildWeightStat(
                    context,
                    l10n.targetWeight,
                    kg(profile.targetWeightKg),
                    AppIcons.targetWeight,
                    null,
                    l10n,
                  ),
                ),
                GestureDetector(
                  child: _buildWeightStat(
                    context,
                    l10n.height,
                    heightCm == null
                        ? '–'
                        : '${formatDecimal(heightCm, locale)} cm',
                    AppIcons.height,
                    null,
                    l10n,
                  ),
                ),
              ],
            ),
            if (bmi != null) ...[
              const SizedBox(height: 16),
              _BmiChip(bmi: bmi, onTap: () => onBMITap(bmi)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildWeightStat(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    double? change,
    AppLocalizations l10n,
  ) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary, size: 24),
        const SizedBox(height: 8),
        Text(label, style: context.bodySmall),
        const SizedBox(height: 4),
        Text(
          value,
          style: context.titleMedium.copyWith(fontWeight: FontWeight.bold),
        ),
        if (change != null) ...[
          const SizedBox(height: 4),
          _buildWeightChange(context, change, l10n),
        ],
      ],
    );
  }

  Widget _buildWeightChange(
    BuildContext context,
    double change,
    AppLocalizations l10n,
  ) {
    final isPositive = change > 0;
    final color = isPositive ? Colors.red : Colors.green;
    final icon = isPositive ? AppIcons.increase : AppIcons.decrease;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color),
        Text(
          '${change.abs().toStringAsFixed(1)} ${l10n.kg}',
          style: context.bodySmall.copyWith(color: color),
        ),
      ],
    );
  }
}

class _BmiChip extends StatelessWidget {
  const _BmiChip({required this.bmi, required this.onTap});

  final double bmi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = BMIStatus.fromBMI(bmi);
    final color = status.getColor();
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.bmi, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              '${l10n.bmi}: '
              '${NumberFormat('0.0', l10n.localeName).format(bmi)}',
              style: context.titleSmall.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              status.getLocalizedName(l10n),
              style: context.bodySmall.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
