import '../core/constants.dart';
import '../models/app_settings.dart';

abstract final class UnitConverter {
  static double displayAreaToSqM(double value, UnitSystem unit) {
    return unit == UnitSystem.metric ? value : value * AppConstants.sqFtToSqM;
  }

  static double sqMToDisplayArea(double sqM, UnitSystem unit) {
    return unit == UnitSystem.metric ? sqM : sqM / AppConstants.sqFtToSqM;
  }

  static double displayRainToMm(double value, UnitSystem unit) {
    return unit == UnitSystem.metric ? value : value * AppConstants.inchesToMm;
  }

  static double mmToDisplayRain(double mm, UnitSystem unit) {
    return unit == UnitSystem.metric ? mm : mm / AppConstants.inchesToMm;
  }

  static double displayVolumeToLiters(double value, UnitSystem unit) {
    return unit == UnitSystem.metric ? value : value / AppConstants.litersToGallons;
  }

  static double litersToDisplayVolume(double liters, UnitSystem unit) {
    return unit == UnitSystem.metric ? liters : liters * AppConstants.litersToGallons;
  }
}
