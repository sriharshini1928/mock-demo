import 'constants.dart';

/// Represents a roof catchment surface with its standard runoff coefficient.
class RoofMaterial {
  const RoofMaterial({
    required this.id,
    required this.name,
    required this.coefficient,
    required this.description,
  });

  final String id;
  final String name;
  final double coefficient;
  final String description;
}

/// Represents a regional climate/rainfall preset.
class RainfallPreset {
  const RainfallPreset({
    required this.id,
    required this.name,
    required this.annualRainfallMm,
    required this.monthlyWeights,
    required this.regionNote,
  });

  final String id;
  final String name;
  final double annualRainfallMm;
  final List<double> monthlyWeights;
  final String regionNote;
}

/// Quick-start property templates shown on the Dashboard.
class PropertyPreset {
  const PropertyPreset({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.roofAreaSqM,
    required this.roofMaterialId,
    required this.rainfallPresetId,
    required this.dailyDemandLiters,
    required this.drySeasonDays,
  });

  final String id;
  final String title;
  final String subtitle;
  final double roofAreaSqM;
  final String roofMaterialId;
  final String rainfallPresetId;
  final double dailyDemandLiters;
  final int drySeasonDays;
}

abstract final class RainwaterCatalog {
  static const List<RoofMaterial> roofMaterials = [
    RoofMaterial(
      id: 'metal',
      name: 'Metal / Sheet',
      coefficient: 0.90,
      description: 'Smooth galvanized or color-coated sheets with highest yield.',
    ),
    RoofMaterial(
      id: 'tile',
      name: 'Clay / Concrete Tile',
      coefficient: 0.85,
      description: 'Durable residential pitched tiles with good water quality.',
    ),
    RoofMaterial(
      id: 'concrete',
      name: 'Flat Concrete (RCC)',
      coefficient: 0.80,
      description: 'Common terrace slab; ensure clean slopes and waterproof coat.',
    ),
    RoofMaterial(
      id: 'asphalt',
      name: 'Asphalt Shingle',
      coefficient: 0.75,
      description: 'Moderate runoff; ideal for non-potable garden and flushing use.',
    ),
    RoofMaterial(
      id: 'green',
      name: 'Gravel / Green Roof',
      coefficient: 0.55,
      description: 'High absorption slows peaks and reduces direct harvest volume.',
    ),
  ];

  static const List<RainfallPreset> rainfallPresets = [
    RainfallPreset(
      id: 'moderate',
      name: 'Moderate',
      annualRainfallMm: 950,
      monthlyWeights: AppConstants.evenRainfallProfile,
      regionNote: 'Balanced year-round rainfall (~950 mm/yr).',
    ),
    RainfallPreset(
      id: 'monsoon',
      name: 'Monsoon',
      annualRainfallMm: 1450,
      monthlyWeights: AppConstants.monsoonRainfallProfile,
      regionNote: 'Concentrated June–September wet season (~1,450 mm/yr).',
    ),
    RainfallPreset(
      id: 'coastal',
      name: 'Coastal Wet',
      annualRainfallMm: 2200,
      monthlyWeights: AppConstants.monsoonRainfallProfile,
      regionNote: 'High-volume coastal rainfall (~2,200 mm/yr).',
    ),
    RainfallPreset(
      id: 'semi_arid',
      name: 'Semi-Arid',
      annualRainfallMm: 480,
      monthlyWeights: AppConstants.winterWetRainfallProfile,
      regionNote: 'Low rainfall needing careful tank sizing (~480 mm/yr).',
    ),
    RainfallPreset(
      id: 'temperate',
      name: 'Temperate',
      annualRainfallMm: 780,
      monthlyWeights: AppConstants.evenRainfallProfile,
      regionNote: 'Steady light-to-moderate showers (~780 mm/yr).',
    ),
  ];

  static const List<PropertyPreset> propertyPresets = [
    PropertyPreset(
      id: 'urban_flat',
      title: 'Urban Flat',
      subtitle: '65 m² RCC terrace · Moderate rain',
      roofAreaSqM: 65,
      roofMaterialId: 'concrete',
      rainfallPresetId: 'moderate',
      dailyDemandLiters: 120,
      drySeasonDays: 25,
    ),
    PropertyPreset(
      id: 'suburban_home',
      title: 'Suburban Home',
      subtitle: '140 m² tile roof · Monsoon climate',
      roofAreaSqM: 140,
      roofMaterialId: 'tile',
      rainfallPresetId: 'monsoon',
      dailyDemandLiters: 220,
      drySeasonDays: 45,
    ),
    PropertyPreset(
      id: 'farmhouse',
      title: 'Farmhouse',
      subtitle: '280 m² metal roof · Coastal wet',
      roofAreaSqM: 280,
      roofMaterialId: 'metal',
      rainfallPresetId: 'coastal',
      dailyDemandLiters: 400,
      drySeasonDays: 60,
    ),
  ];

  static RoofMaterial materialById(String id) {
    return roofMaterials.firstWhere(
      (item) => item.id == id,
      orElse: () => roofMaterials.first,
    );
  }

  static RainfallPreset rainfallById(String id) {
    return rainfallPresets.firstWhere(
      (item) => item.id == id,
      orElse: () => rainfallPresets.first,
    );
  }
}
