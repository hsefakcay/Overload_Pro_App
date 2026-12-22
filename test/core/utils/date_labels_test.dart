import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/generated/l10n/app_localizations.dart';
import 'package:overload_pro_app/core/utils/date_labels.dart';

void main() {
  final now = DateTime(2026, 12, 22, 9);

  // The app gets this from flutter_localizations.
  setUpAll(initializeDateFormatting);

  test('dayLabel names today and yesterday, otherwise the date', () async {
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    expect(dayLabel(DateTime(2026, 12, 22, 20), en, now: now), 'Today');
    expect(dayLabel(DateTime(2026, 12, 21, 23), en, now: now), 'Yesterday');
    expect(dayLabel(DateTime(2026, 12, 20), en, now: now), 'Sun, Dec 20');
    expect(dayLabel(DateTime(2025, 12, 20), en, now: now), 'Dec 20, 2025');
  });

  test('dayLabel uses the Turkish names and date format', () async {
    final tr = await AppLocalizations.delegate.load(const Locale('tr'));
    expect(dayLabel(DateTime(2026, 12, 21), tr, now: now), 'Dün');
    expect(dayLabel(DateTime(2026, 12, 20), tr, now: now), '20 Ara Paz');
  });
}
