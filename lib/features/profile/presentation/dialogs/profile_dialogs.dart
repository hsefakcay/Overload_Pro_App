import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/extensions/context_extension.dart';

class ProfileDialogs {
  static Future<void> showBMIInfoDialog(BuildContext context, double bmi) {
    return showDialog<void>(
      context: context,
      builder: (context) {
        final l10n = context.l10n;
        final bmiText = NumberFormat('0.0', l10n.localeName).format(bmi);
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            l10n.bmiInfoTitle,
            style: context.titleMedium.copyWith(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.bmiValue(bmiText),
                style: context.titleSmall.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildBMIRangeInfo(
                context,
                l10n.bmiRangeUnderweight,
                l10n.bmiUnderweight,
                Colors.orange,
              ),
              _buildBMIRangeInfo(
                context,
                l10n.bmiRangeNormal,
                l10n.bmiNormal,
                Colors.green,
              ),
              _buildBMIRangeInfo(
                context,
                l10n.bmiRangeOverweight,
                l10n.bmiOverweight,
                Colors.orange,
              ),
              _buildBMIRangeInfo(
                context,
                l10n.bmiRangeObese,
                l10n.bmiObese,
                Colors.red,
              ),
            ],
          ),
          actions: [
            Center(
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.close),
              ),
            ),
          ],
        );
      },
    );
  }

  static Widget _buildBMIRangeInfo(
    BuildContext context,
    String range,
    String status,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            range,
            style: context.bodyMedium,
          ),
          const Spacer(),
          Text(
            status,
            style: context.bodyMedium.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
