class MonthlyHarvest {
  const MonthlyHarvest({
    required this.monthIndex,
    required this.label,
    required this.rainfallMm,
    required this.liters,
  });

  final int monthIndex;
  final String label;
  final double rainfallMm;
  final double liters;
}

class RainwaterCalculation {
  const RainwaterCalculation({
    required this.id,
    required this.title,
    required this.roofAreaSqM,
    required this.annualRainfallMm,
    required this.roofMaterialId,
    required this.rainfallPresetId,
    required this.dailyDemandLiters,
    required this.drySeasonDays,
    required this.includeFirstFlush,
    required this.annualHarvestLiters,
    required this.recommendedTankLiters,
    required this.estimatedAnnualSavings,
    required this.demandCoveragePercent,
    required this.createdAt,
    this.notes = '',
  });

  final String id;
  final String title;
  final double roofAreaSqM;
  final double annualRainfallMm;
  final String roofMaterialId;
  final String rainfallPresetId;
  final double dailyDemandLiters;
  final int drySeasonDays;
  final bool includeFirstFlush;
  final double annualHarvestLiters;
  final int recommendedTankLiters;
  final double estimatedAnnualSavings;
  final double demandCoveragePercent;
  final DateTime createdAt;
  final String notes;

  double get averageMonthlyLiters => annualHarvestLiters / 12.0;

  RainwaterCalculation copyWith({
    String? id,
    String? title,
    double? roofAreaSqM,
    double? annualRainfallMm,
    String? roofMaterialId,
    String? rainfallPresetId,
    double? dailyDemandLiters,
    int? drySeasonDays,
    bool? includeFirstFlush,
    double? annualHarvestLiters,
    int? recommendedTankLiters,
    double? estimatedAnnualSavings,
    double? demandCoveragePercent,
    DateTime? createdAt,
    String? notes,
  }) {
    return RainwaterCalculation(
      id: id ?? this.id,
      title: title ?? this.title,
      roofAreaSqM: roofAreaSqM ?? this.roofAreaSqM,
      annualRainfallMm: annualRainfallMm ?? this.annualRainfallMm,
      roofMaterialId: roofMaterialId ?? this.roofMaterialId,
      rainfallPresetId: rainfallPresetId ?? this.rainfallPresetId,
      dailyDemandLiters: dailyDemandLiters ?? this.dailyDemandLiters,
      drySeasonDays: drySeasonDays ?? this.drySeasonDays,
      includeFirstFlush: includeFirstFlush ?? this.includeFirstFlush,
      annualHarvestLiters: annualHarvestLiters ?? this.annualHarvestLiters,
      recommendedTankLiters: recommendedTankLiters ?? this.recommendedTankLiters,
      estimatedAnnualSavings: estimatedAnnualSavings ?? this.estimatedAnnualSavings,
      demandCoveragePercent: demandCoveragePercent ?? this.demandCoveragePercent,
      createdAt: createdAt ?? this.createdAt,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'roofAreaSqM': roofAreaSqM,
        'annualRainfallMm': annualRainfallMm,
        'roofMaterialId': roofMaterialId,
        'rainfallPresetId': rainfallPresetId,
        'dailyDemandLiters': dailyDemandLiters,
        'drySeasonDays': drySeasonDays,
        'includeFirstFlush': includeFirstFlush,
        'annualHarvestLiters': annualHarvestLiters,
        'recommendedTankLiters': recommendedTankLiters,
        'estimatedAnnualSavings': estimatedAnnualSavings,
        'demandCoveragePercent': demandCoveragePercent,
        'createdAt': createdAt.toIso8601String(),
        'notes': notes,
      };

  factory RainwaterCalculation.fromJson(Map<String, dynamic> json) {
    return RainwaterCalculation(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Saved Calculation',
      roofAreaSqM: (json['roofAreaSqM'] as num?)?.toDouble() ?? 100.0,
      annualRainfallMm: (json['annualRainfallMm'] as num?)?.toDouble() ?? 900.0,
      roofMaterialId: json['roofMaterialId'] as String? ?? 'concrete',
      rainfallPresetId: json['rainfallPresetId'] as String? ?? 'moderate',
      dailyDemandLiters: (json['dailyDemandLiters'] as num?)?.toDouble() ?? 150.0,
      drySeasonDays: (json['drySeasonDays'] as num?)?.toInt() ?? 30,
      includeFirstFlush: json['includeFirstFlush'] as bool? ?? true,
      annualHarvestLiters: (json['annualHarvestLiters'] as num?)?.toDouble() ?? 0.0,
      recommendedTankLiters: (json['recommendedTankLiters'] as num?)?.toInt() ?? 1000,
      estimatedAnnualSavings: (json['estimatedAnnualSavings'] as num?)?.toDouble() ?? 0.0,
      demandCoveragePercent: (json['demandCoveragePercent'] as num?)?.toDouble() ?? 0.0,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      notes: json['notes'] as String? ?? '',
    );
  }
}
