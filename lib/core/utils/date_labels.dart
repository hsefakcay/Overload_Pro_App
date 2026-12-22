import 'package:intl/intl.dart';
import 'package:overload_pro_app/core/generated/l10n/app_localizations.dart';

/// Short label for a training day: "Today", "Yesterday", "Sat, Dec 20", or
/// "Dec 20, 2025" when it is not in the current year.
String dayLabel(DateTime date, AppLocalizations l10n, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final day = DateTime(date.year, date.month, date.day);
  final diff = DateTime(today.year, today.month, today.day).difference(day);
  if (diff.inDays == 0) return l10n.today;
  if (diff.inDays == 1) return l10n.yesterday;
  final format = day.year == today.year
      ? DateFormat.MMMEd(l10n.localeName)
      : DateFormat.yMMMd(l10n.localeName);
  return format.format(day);
}
