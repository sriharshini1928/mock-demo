import '../core/constants.dart';
import '../core/roof_materials.dart';
import '../models/rainwater_calculation.dart';

/// Output bundle for a rainwater harvesting computation.
class CalculationResult {
  const CalculationResult({
    required this.annualHarvestLiters,
    required this.effectiveCoefficient,
    required this.recommendedTankLiters,
    required this.estimatedAnnualSavings,
    required this.demandCoveragePercent,
    required this.monthlyBreakdown,
  });

  final double annualHarvestLiters;
  final double effectiveCoefficient;
  final int recommendedTankLiters;
  final double estimatedAnnualSavings;
  final double demandCoveragePercent;
  final List<MonthlyHarvest> monthlyBreakdown;

  double get averageMonthlyLiters => annualHarvestLiters / 12.0;
}

abstract final class RainwaterFormulas {
  /// Calculates annual harvest, tank recommendation, savings, and monthly yields.
  ///
  /// Core formula:
  ///   harvest (L) = roofArea (m²) × annualRainfall (mm) × runoffCoefficient × firstFlushFactor
  /// Because 1 mm of rain over 1 m² equals 1 liter.
  static CalculationResult compute({
    required double roofAreaSqM,
    required double annualRainfallMm,
    required String roofMaterialId,
    required String rainfallPresetId,
    required double dailyDemandLiters,
    required int drySeasonDays,
    required bool includeFirstFlush,
    required double waterTariffPerKl,
  }) {
    final safeArea = roofAreaSqM.clamp(1.0, 50000.0);
    final safeRain = annualRainfallMm.clamp(10.0, 12000.0);
    final safeDemand = dailyDemandLiters.clamp(10.0, 50000.0);
    final safeDryDays = drySeasonDays.clamp(5, 180);
    final safeTariff = waterTariffPerKl.clamp(0.0, 100.0);

    final material = RainwaterCatalog.materialById(roofMaterialId);
    final preset = RainwaterCatalog.rainfallById(rainfallPresetId);

    final firstFlushFactor = includeFirstFlush ? (1.0 - AppConstants.defaultFirstFlushFraction) : 1.0;
    final effectiveCoefficient = material.coefficient * firstFlushFactor;

    final annualHarvestLiters = safeArea * safeRain * effectiveCoefficient;
    final annualDemandLiters = safeDemand * 365.0;
    final demandCoveragePercent = ((annualHarvestLiters / annualDemandLiters) * 100.0).clamp(0.0, 100.0);

    // Tank sizing: cover dry season demand, capped at 35% of annual harvest, rounded up to a standard tank size.
    final rawDryNeed = safeDemand * safeDryDays;
    final sustainableCap = annualHarvestLiters * 0.35;
    final targetTank = rawDryNeed < sustainableCap ? rawDryNeed : sustainableCap;
    final recommendedTankLiters = _pickStandardTank(targetTank);

    // Savings based on usable harvested volume (capped at annual demand).
    final usableLiters = annualHarvestLiters < annualDemandLiters ? annualHarvestLiters : annualDemandLiters;
    final estimatedAnnualSavings = (usableLiters / 1000.0) * safeTariff;

    final monthlyBreakdown = _buildMonthlyBreakdown(
      annualRainfallMm: safeRain,
      roofAreaSqM: safeArea,
      effectiveCoefficient: effectiveCoefficient,
      weights: preset.monthlyWeights,
    );

    return CalculationResult(
      annualHarvestLiters: annualHarvestLiters,
      effectiveCoefficient: effectiveCoefficient,
      recommendedTankLiters: recommendedTankLiters,
      estimatedAnnualSavings: estimatedAnnualSavings,
      demandCoveragePercent: demandCoveragePercent,
      monthlyBreakdown: monthlyBreakdown,
    );
  }

  static int _pickStandardTank(double targetLiters) {
    final bounded = targetLiters < 500 ? 500.0 : targetLiters;
    for (final size in AppConstants.standardTankSizesLiters) {
      if (size >= bounded) return size;
    }
    return AppConstants.standardTankSizesLiters.last;
  }

  static List<MonthlyHarvest> _buildMonthlyBreakdown({
    required double annualRainfallMm,
    required double roofAreaSqM,
    required double effectiveCoefficient,
    required List<double> weights,
  }) {
    final sumWeights = weights.fold<double>(0.0, (acc, w) => acc + w);
    final norm = sumWeights > 0 ? sumWeights : 1.0;

    return List<MonthlyHarvest>.generate(12, (index) {
      final share = weights[index] / norm;
      final rainMm = annualRainfallMm * share;
      final liters = roofAreaSqM * rainMm * effectiveCoefficient;
      return MonthlyHarvest(
        monthIndex: index,
        label: AppConstants.monthLabels[index],
        rainfallMm: rainMm,
        liters: liters,
      );
    });
  }
}
