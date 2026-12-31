import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../models/rainwater_calculation.dart';
import '../utils/formatters.dart';

class MonthlyBarChart extends StatelessWidget {
  const MonthlyBarChart({
    super.key,
    required this.breakdown,
    required this.unitSystem,
  });

  final List<MonthlyHarvest> breakdown;
  final UnitSystem unitSystem;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (breakdown.isEmpty) {
      return const SizedBox.shrink();
    }

    final maxLiters = breakdown.map((e) => e.liters).fold<double>(0.0, math.max);
    final peak = breakdown.reduce((a, b) => a.liters >= b.liters ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Monthly harvest profile',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Peak: ${peak.label} (${AppFormatters.formatVolume(peak.liters, unitSystem, compact: true)})',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 150,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: breakdown.map((month) {
                  final fraction = maxLiters > 0 ? (month.liters / maxLiters).clamp(0.06, 1.0) : 0.06;
                  final isPeak = month.monthIndex == peak.monthIndex;
                  return Expanded(
                    child: Tooltip(
                      message: '${month.label}: ${AppFormatters.formatVolume(month.liters, unitSystem)}',
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: fraction,
                                  widthFactor: 1.0,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: isPeak ? colors.primary : colors.primary.withValues(alpha: 0.45),
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              month.label.substring(0, 1),
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    fontWeight: isPeak ? FontWeight.w800 : FontWeight.w500,
                                    color: isPeak ? colors.primary : colors.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
