import 'package:overload_pro_app/core/generated/l10n/app_localizations.dart';

/// Kind of a logged set.
enum SetType {
  warmUp,
  rir1_2,
  failure,
  dropSet;

  /// Name shown to the user.
  String label(AppLocalizations l10n) => switch (this) {
        SetType.warmUp => l10n.setTypeWarmUp,
        SetType.rir1_2 => l10n.setTypeRir,
        SetType.failure => l10n.setTypeFailure,
        SetType.dropSet => l10n.setTypeDropSet,
      };
}
