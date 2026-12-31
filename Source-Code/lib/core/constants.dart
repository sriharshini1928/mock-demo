/// Application-wide constants and default parameters for RainWater Calculator.
abstract final class AppConstants {
  static const String appName = 'RainWater';
  static const String appTitle = 'RainWater Calculator';
  static const String appVersion = '1.0.0';

  static const String storageCalculationsKey = 'rainwater_calculations_v1';
  static const String storageSettingsKey = 'rainwater_settings_v1';
  static const String storageChecklistKey = 'rainwater_checklist_v1';

  /// Conversion factors between metric and imperial systems.
  static const double sqFtToSqM = 0.09290304;
  static const double inchesToMm = 25.4;
  static const double litersToGallons = 0.2641720524;

  /// Default calculation parameters.
  static const double defaultRoofAreaSqM = 120.0;
  static const double defaultAnnualRainfallMm = 950.0;
  static const double defaultDailyDemandLiters = 180.0;
  static const int defaultDrySeasonDays = 30;
  static const double defaultFirstFlushFraction = 0.05;
  static const double defaultWaterTariffPerKl = 1.50;
  static const String defaultCurrencySymbol = r'$';

  /// Standard commercial storage tank sizes in liters.
  static const List<int> standardTankSizesLiters = [
    500,
    1000,
    2000,
    3000,
    5000,
    7500,
    10000,
    15000,
    20000,
    25000,
    30000,
    50000,
  ];

  /// Short month labels used in charts and breakdowns.
  static const List<String> monthLabels = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// Baseline normalized monthly rainfall weights (sums to 1.0).
  static const List<double> monsoonRainfallProfile = [
    0.02,
    0.02,
    0.03,
    0.05,
    0.08,
    0.16,
    0.20,
    0.18,
    0.12,
    0.08,
    0.04,
    0.02,
  ];

  static const List<double> evenRainfallProfile = [
    0.083,
    0.075,
    0.085,
    0.085,
    0.088,
    0.086,
    0.084,
    0.084,
    0.085,
    0.083,
    0.082,
    0.080,
  ];

  static const List<double> winterWetRainfallProfile = [
    0.15,
    0.13,
    0.11,
    0.07,
    0.04,
    0.02,
    0.01,
    0.02,
    0.04,
    0.09,
    0.15,
    0.17,
  ];
}
