import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/generated/l10n/app_localizations.dart';

mixin LocalizationMixin<T extends StatefulWidget> on State<T> {
  AppLocalizations get l10n => AppLocalizations.of(context)!;
}
