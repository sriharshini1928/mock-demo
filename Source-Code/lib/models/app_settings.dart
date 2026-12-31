import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';

enum AppThemePreference { system, light, dark }

class AppSettings {
  const AppSettings({
    this.themePreference = AppThemePreference.system,
    this.currencySymbol = AppConstants.defaultCurrencySymbol,
    this.defaultCity = '',
    this.remindersEnabled = true,
  });

  final AppThemePreference themePreference;
  final String currencySymbol;
  final String defaultCity;
  final bool remindersEnabled;

  ThemeMode get themeMode => switch (themePreference) {
        AppThemePreference.system => ThemeMode.system,
        AppThemePreference.light => ThemeMode.light,
        AppThemePreference.dark => ThemeMode.dark,
      };
}
