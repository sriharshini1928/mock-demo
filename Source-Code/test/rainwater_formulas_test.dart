import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/models/app_settings.dart';
import 'package:rainwater_calculator/models/rainwater_calculation.dart';
import 'package:rainwater_calculator/utils/formatters.dart';
import 'package:rainwater_calculator/utils/rainwater_formulas.dart';
import 'package:rainwater_calculator/utils/unit_converter.dart';

void main() {
  group('RainwaterFormulas', () {
    test('computes accurate annual yield with and without first-flush', () {
      final withoutFlush = RainwaterFormulas.compute(
        roofAreaSqM: 100,
        annualRainfallMm: 1000,
        roofMaterialId: 'metal',
        rainfallPresetId: 'moderate',
        dailyDemandLiters: 200,
        drySeasonDays: 30,
        includeFirstFlush: false,
        waterTariffPerKl: 2.0,
      );
      expect(withoutFlush.annualHarvestLiters, closeTo(90000, 0.01));
      expect(withoutFlush.monthlyBreakdown.length, 12);

      final withFlush = RainwaterFormulas.compute(
        roofAreaSqM: 100,
        annualRainfallMm: 1000,
        roofMaterialId: 'metal',
        rainfallPresetId: 'moderate',
        dailyDemandLiters: 200,
        drySeasonDays: 30,
        includeFirstFlush: true,
        waterTariffPerKl: 2.0,
      );
      expect(withFlush.annualHarvestLiters, closeTo(85500, 0.01));
      expect(withFlush.demandCoveragePercent, closeTo(100.0, 0.01));
      expect(withFlush.recommendedTankLiters, greaterThanOrEqualTo(500));
    });
  });

  group('UnitConverter', () {
    test('round-trips area, rainfall, and volume cleanly', () {
      final sqFt = UnitConverter.sqMToDisplayArea(100, UnitSystem.imperial);
      expect(UnitConverter.displayAreaToSqM(sqFt, UnitSystem.imperial), closeTo(100, 0.001));

      final inches = UnitConverter.mmToDisplayRain(1000, UnitSystem.imperial);
      expect(UnitConverter.displayRainToMm(inches, UnitSystem.imperial), closeTo(1000, 0.001));

      final gal = UnitConverter.litersToDisplayVolume(500, UnitSystem.imperial);
      expect(UnitConverter.displayVolumeToLiters(gal, UnitSystem.imperial), closeTo(500, 0.001));
    });
  });

  group('Models & Formatters', () {
    test('RainwaterCalculation JSON round-trip preserves values', () {
      final original = RainwaterCalculation(
        id: 'calc_1',
        title: 'Test Roof',
        roofAreaSqM: 120,
        annualRainfallMm: 950,
        roofMaterialId: 'tile',
        rainfallPresetId: 'monsoon',
        dailyDemandLiters: 180,
        drySeasonDays: 45,
        includeFirstFlush: true,
        annualHarvestLiters: 92055,
        recommendedTankLiters: 10000,
        estimatedAnnualSavings: 98.55,
        demandCoveragePercent: 100,
        createdAt: DateTime(2026, 12, 31),
        notes: 'South terrace',
      );
      final restored = RainwaterCalculation.fromJson(original.toJson());
      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.annualHarvestLiters, original.annualHarvestLiters);
      expect(restored.notes, original.notes);
    });

    test('AppFormatters formats compact volume and currency', () {
      expect(AppFormatters.formatVolume(12500, UnitSystem.metric, compact: true), '12.5k L');
      expect(AppFormatters.formatCurrency(1234.5, r'$'), r'$1,234.50');
    });
  });
}
