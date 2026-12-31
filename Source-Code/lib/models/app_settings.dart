import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';

enum UnitSystem {
  metric,
  imperial;

  String get label => this == UnitSystem.metric ? 'Metric (m², mm, L)' : 'Imperial (ft², in, gal)';
  String get areaUnit => this == UnitSystem.metric ? 'm²' : 'ft²';
  String get rainUnit => this == UnitSystem.metric ? 'mm' : 'in';
  String get volumeUnit => this == UnitSystem.metric ? 'L' : 'gal';
}

enum AppThemePreference {
  system,
  light,
  dark;

  String get label => switch (this) {
        AppThemePreference.system => 'System',
        AppThemePreference.light => 'Light',
        AppThemePreference.dark => 'Dark',
      };

  ThemeMode get themeMode => switch (this) {
        AppThemePreference.system => ThemeMode.system,
        AppThemePreference.light => ThemeMode.light,
        AppThemePreference.dark => ThemeMode.dark,
      };
}

class AppSettings {
  const AppSettings({
    this.themePreference = AppThemePreference.system,
    this.unitSystem = UnitSystem.metric,
    this.waterTariffPerKl = AppConstants.defaultWaterTariffPerKl,
    this.currencySymbol = AppConstants.defaultCurrencySymbol,
    this.includeFirstFlushByDefault = true,
  });

  final AppThemePreference themePreference;
  final UnitSystem unitSystem;
  final double waterTariffPerKl;
  final String currencySymbol;
  final bool includeFirstFlushByDefault;

  AppSettings copyWith({
    AppThemePreference? themePreference,
    UnitSystem? unitSystem,
    double? waterTariffPerKl,
    String? currencySymbol,
    bool? includeFirstFlushByDefault,
  }) {
    return AppSettings(
      themePreference: themePreference ?? this.themePreference,
      unitSystem: unitSystem ?? this.unitSystem,
      waterTariffPerKl: waterTariffPerKl ?? this.waterTariffPerKl,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      includeFirstFlushByDefault: includeFirstFlushByDefault ?? this.includeFirstFlushByDefault,
    );
  }

  Map<String, dynamic> toJson() => {
        'themePreference': themePreference.name,
        'unitSystem': unitSystem.name,
        'waterTariffPerKl': waterTariffPerKl,
        'currencySymbol': currencySymbol,
        'includeFirstFlushByDefault': includeFirstFlushByDefault,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final themeName = json['themePreference'] as String? ?? 'system';
    final unitName = json['unitSystem'] as String? ?? 'metric';
    return AppSettings(
      themePreference: AppThemePreference.values.firstWhere(
        (e) => e.name == themeName,
        orElse: () => AppThemePreference.system,
      ),
      unitSystem: UnitSystem.values.firstWhere(
        (e) => e.name == unitName,
        orElse: () => UnitSystem.metric,
      ),
      waterTariffPerKl: (json['waterTariffPerKl'] as num?)?.toDouble() ?? AppConstants.defaultWaterTariffPerKl,
      currencySymbol: (json['currencySymbol'] as String?) ?? AppConstants.defaultCurrencySymbol,
      includeFirstFlushByDefault: (json['includeFirstFlushByDefault'] as bool?) ?? true,
    );
  }
}
