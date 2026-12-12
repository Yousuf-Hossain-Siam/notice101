import 'package:material_ui/material_ui.dart';

class LocalizationService {
  static const supportedLocales = [Locale('en', 'US'), Locale('bn', 'BD')];
  static const fallbackLocale = Locale('en', 'US');
  static const path = 'l10n';
}
