import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/enums/set_type.dart';
import 'package:overload_pro_app/core/generated/l10n/app_localizations.dart';

void main() {
  test('every set type has a label in each language', () async {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = await AppLocalizations.delegate.load(locale);
      final labels = SetType.values.map((type) => type.label(l10n)).toList();
      expect(labels.every((label) => label.isNotEmpty), isTrue);
      expect(labels.toSet(), hasLength(labels.length), reason: '$locale');
    }
    final tr = await AppLocalizations.delegate.load(const Locale('tr'));
    expect(SetType.warmUp.label(tr), 'Isınma');
  });
}
