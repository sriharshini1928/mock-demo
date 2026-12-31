import 'package:material_ui/material_ui.dart';

import '../core/roof_materials.dart';
import '../models/app_settings.dart';
import '../models/rainwater_calculation.dart';
import '../utils/formatters.dart';
import '../utils/rainwater_formulas.dart';
import '../widgets/monthly_bar_chart.dart';

class CalculationDetailSheet extends StatelessWidget {
  const CalculationDetailSheet({
    super.key,
    required this.calculation,
    required this.settings,
    required this.onEdit,
    required this.onDelete,
  });

  final RainwaterCalculation calculation;
  final AppSettings settings;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final material = RainwaterCatalog.materialById(calculation.roofMaterialId);
    final preset = RainwaterCatalog.rainfallById(calculation.rainfallPresetId);
    final computed = RainwaterFormulas.compute(
      roofAreaSqM: calculation.roofAreaSqM,
      annualRainfallMm: calculation.annualRainfallMm,
      roofMaterialId: calculation.roofMaterialId,
      rainfallPresetId: calculation.rainfallPresetId,
      dailyDemandLiters: calculation.dailyDemandLiters,
      drySeasonDays: calculation.drySeasonDays,
      includeFirstFlush: calculation.includeFirstFlush,
      waterTariffPerKl: settings.waterTariffPerKl,
    );

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              calculation.title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Saved on ${AppFormatters.formatDate(calculation.createdAt)}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _DetailRow(
                      label: 'Annual harvest',
                      value: AppFormatters.formatVolume(
                        calculation.annualHarvestLiters,
                        settings.unitSystem,
                      ),
                    ),
                    _DetailRow(
                      label: 'Recommended tank',
                      value: AppFormatters.formatVolume(
                        calculation.recommendedTankLiters.toDouble(),
                        settings.unitSystem,
                      ),
                    ),
                    _DetailRow(
                      label: 'Estimated savings',
                      value: '${AppFormatters.formatCurrency(calculation.estimatedAnnualSavings, settings.currencySymbol)} / yr',
                    ),
                    _DetailRow(
                      label: 'Demand coverage',
                      value: '${calculation.demandCoveragePercent.toStringAsFixed(0)}%',
                    ),
                    const Divider(height: 20),
                    _DetailRow(
                      label: 'Roof area',
                      value: AppFormatters.formatArea(calculation.roofAreaSqM, settings.unitSystem),
                    ),
                    _DetailRow(
                      label: 'Roof material',
                      value: '${material.name} (${(material.coefficient * 100).round()}%)',
                    ),
                    _DetailRow(
                      label: 'Annual rainfall',
                      value: '${AppFormatters.formatRainfall(calculation.annualRainfallMm, settings.unitSystem)} (${preset.name})',
                    ),
                    _DetailRow(
                      label: 'Dry-season reserve',
                      value: '${calculation.drySeasonDays} days',
                    ),
                    _DetailRow(
                      label: 'First-flush diverter',
                      value: calculation.includeFirstFlush ? 'Included (-5%)' : 'Not included',
                    ),
                  ],
                ),
              ),
            ),
            if (calculation.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notes',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(calculation.notes),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            MonthlyBarChart(
              breakdown: computed.monthlyBreakdown,
              unitSystem: settings.unitSystem,
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onDelete();
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onEdit();
                    },
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit in calculator'),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
