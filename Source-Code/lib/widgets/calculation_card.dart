import 'package:material_ui/material_ui.dart';

import '../core/roof_materials.dart';
import '../models/app_settings.dart';
import '../models/rainwater_calculation.dart';
import '../utils/formatters.dart';

class CalculationCard extends StatelessWidget {
  const CalculationCard({
    super.key,
    required this.calculation,
    required this.settings,
    required this.onTap,
    this.isSelected = false,
    this.showCompareIndicator = false,
  });

  final RainwaterCalculation calculation;
  final AppSettings settings;
  final VoidCallback onTap;
  final bool isSelected;
  final bool showCompareIndicator;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final material = RainwaterCatalog.materialById(calculation.roofMaterialId);

    return Card(
      color: isSelected ? colors.primaryContainer.withValues(alpha: 0.45) : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (showCompareIndicator) ...[
                    Icon(
                      isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: isSelected ? colors.primary : colors.onSurfaceVariant,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      calculation.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  Text(
                    AppFormatters.formatDate(calculation.createdAt),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${AppFormatters.formatArea(calculation.roofAreaSqM, settings.unitSystem)} · '
                '${material.name} · '
                '${AppFormatters.formatRainfall(calculation.annualRainfallMm, settings.unitSystem)}/yr',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _Badge(
                    icon: Icons.water_drop_outlined,
                    label: '${AppFormatters.formatVolume(calculation.annualHarvestLiters, settings.unitSystem, compact: true)}/yr',
                    color: colors.primary,
                  ),
                  _Badge(
                    icon: Icons.storage_outlined,
                    label: AppFormatters.formatVolume(calculation.recommendedTankLiters.toDouble(), settings.unitSystem, compact: true),
                    color: colors.tertiary,
                  ),
                  _Badge(
                    icon: Icons.savings_outlined,
                    label: '${AppFormatters.formatCurrency(calculation.estimatedAnnualSavings, settings.currencySymbol)}/yr',
                    color: colors.secondary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
