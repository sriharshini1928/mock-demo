import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../utils/formatters.dart';
import '../utils/rainwater_formulas.dart';
import '../widgets/monthly_bar_chart.dart';

class CalculatorResultsView extends StatelessWidget {
  const CalculatorResultsView({
    super.key,
    required this.result,
    required this.settings,
  });

  final CalculationResult result;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final coverageRatio = (result.demandCoveragePercent / 100.0).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Estimated annual harvest',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                AppFormatters.formatVolume(result.annualHarvestLiters, settings.unitSystem),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                '${AppFormatters.formatVolume(result.averageMonthlyLiters, settings.unitSystem)} / month avg · '
                'Effective runoff ${(result.effectiveCoefficient * 100).toStringAsFixed(0)}%',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onPrimaryContainer.withValues(alpha: 0.85),
                    ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _StatPill(
                      icon: Icons.storage_outlined,
                      label: 'Recommended tank',
                      value: AppFormatters.formatVolume(
                        result.recommendedTankLiters.toDouble(),
                        settings.unitSystem,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatPill(
                      icon: Icons.savings_outlined,
                      label: 'Est. annual savings',
                      value: AppFormatters.formatCurrency(
                        result.estimatedAnnualSavings,
                        settings.currencySymbol,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Household demand coverage',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: colors.onPrimaryContainer,
                          ),
                    ),
                  ),
                  Text(
                    '${result.demandCoveragePercent.toStringAsFixed(0)}%',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: colors.onPrimaryContainer,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: coverageRatio,
                  minHeight: 8,
                  backgroundColor: colors.onPrimaryContainer.withValues(alpha: 0.16),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        MonthlyBarChart(
          breakdown: result.monthlyBreakdown,
          unitSystem: settings.unitSystem,
        ),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: colors.primary),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}
