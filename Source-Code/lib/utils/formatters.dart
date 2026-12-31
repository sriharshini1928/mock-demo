import '../models/app_settings.dart';
import 'unit_converter.dart';

abstract final class AppFormatters {
  static String formatNumber(double value, {int decimals = 0}) {
    final fixed = value.toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final buffer = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      final remaining = intPart.length - i;
      buffer.write(intPart[i]);
      if (remaining > 1 && remaining % 3 == 1 && intPart[i] != '-') {
        buffer.write(',');
      }
    }
    if (parts.length > 1 && decimals > 0) {
      return '${buffer.toString()}.${parts[1]}';
    }
    return buffer.toString();
  }

  static String formatVolume(double liters, UnitSystem unit, {bool compact = false}) {
    final displayVal = UnitConverter.litersToDisplayVolume(liters, unit);
    if (compact) {
      if (displayVal >= 1000000) {
        return '${(displayVal / 1000000).toStringAsFixed(1)}M ${unit.volumeUnit}';
      }
      if (displayVal >= 1000) {
        return '${(displayVal / 1000).toStringAsFixed(1)}k ${unit.volumeUnit}';
      }
    }
    return '${formatNumber(displayVal)} ${unit.volumeUnit}';
  }

  static String formatArea(double sqM, UnitSystem unit) {
    final displayVal = UnitConverter.sqMToDisplayArea(sqM, unit);
    return '${formatNumber(displayVal, decimals: displayVal % 1 == 0 ? 0 : 1)} ${unit.areaUnit}';
  }

  static String formatRainfall(double mm, UnitSystem unit) {
    final displayVal = UnitConverter.mmToDisplayRain(mm, unit);
    return '${formatNumber(displayVal, decimals: unit == UnitSystem.metric ? 0 : 1)} ${unit.rainUnit}';
  }

  static String formatCurrency(double amount, String symbol) {
    return '$symbol${formatNumber(amount, decimals: 2)}';
  }

  static String formatDate(DateTime date) {
    const months = [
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
    final m = months[(date.month - 1).clamp(0, 11)];
    final d = date.day.toString().padLeft(2, '0');
    return '$d $m ${date.year}';
  }
}
