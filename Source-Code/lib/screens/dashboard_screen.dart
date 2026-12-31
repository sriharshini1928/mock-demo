import 'package:material_ui/material_ui.dart';

import '../core/roof_materials.dart';
import '../providers/rainwater_controller.dart';
import '../utils/formatters.dart';
import '../widgets/calculation_card.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/metric_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onStartCalculation,
    required this.onApplyPreset,
    required this.onOpenHistory,
    required this.onOpenGuide,
    required this.onOpenSettings,
  });

  final RainwaterController controller;
  final VoidCallback onStartCalculation;
  final ValueChanged<PropertyPreset> onApplyPreset;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenGuide;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final settings = controller.settings;
    final recent = controller.calculations.take(3).toList();
    final checklistDone = controller.completedChecklistCount;
    final checklistTotal = controller.checklist.length;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RainWater',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Harvesting & tank planner',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Settings',
                onPressed: onOpenSettings,
                icon: const Icon(Icons.settings_outlined),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colors.primary, colors.tertiary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'READY TO PLAN?',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.white70,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Estimate your rainwater potential',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Calculate annual yield, ideal tank size, and water-bill savings offline.',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: onStartCalculation,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: colors.primary,
                      ),
                      icon: const Icon(Icons.calculate),
                      label: const Text('Start calculation'),
                    ),
                    OutlinedButton.icon(
                      onPressed: onOpenGuide,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                      ),
                      icon: const Icon(Icons.menu_book_outlined),
                      label: const Text('Read guide'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.32,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              MetricCard(
                label: 'Saved yield',
                value: AppFormatters.formatVolume(
                  controller.totalAnnualHarvestLiters,
                  settings.unitSystem,
                  compact: true,
                ),
                subtitle: '${controller.calculations.length} saved plans',
                icon: Icons.water_drop_outlined,
                accentColor: colors.primary,
              ),
              MetricCard(
                label: 'Avg. plan / yr',
                value: AppFormatters.formatVolume(
                  controller.averageAnnualHarvestLiters,
                  settings.unitSystem,
                  compact: true,
                ),
                subtitle: 'Per saved property',
                icon: Icons.analytics_outlined,
                accentColor: colors.tertiary,
              ),
              MetricCard(
                label: 'Est. savings',
                value: AppFormatters.formatCurrency(
                  controller.totalAnnualSavings,
                  settings.currencySymbol,
                ),
                subtitle: 'Annual water bill',
                icon: Icons.savings_outlined,
                accentColor: colors.secondary,
              ),
              MetricCard(
                label: 'Checklist',
                value: '$checklistDone / $checklistTotal',
                subtitle: '${(controller.checklistProgress * 100).round()}% ready',
                icon: Icons.checklist_rounded,
                accentColor: colors.primary,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Quick-start presets',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: RainwaterCatalog.propertyPresets.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final preset = RainwaterCatalog.propertyPresets[index];
                return SizedBox(
                  width: 210,
                  child: Card(
                    child: InkWell(
                      onTap: () => onApplyPreset(preset),
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.home_work_outlined, size: 18, color: colors.primary),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    preset.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              preset.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                            ),
                            Text(
                              'Load preset →',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Recent calculations',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              if (controller.calculations.isNotEmpty)
                TextButton(
                  onPressed: onOpenHistory,
                  child: const Text('See all'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (recent.isEmpty)
            Card(
              child: EmptyStateView(
                icon: Icons.water_outlined,
                title: 'No saved calculations yet',
                description: 'Run your first estimate or tap a quick-start preset above to save a plan.',
                actionLabel: 'New calculation',
                onAction: onStartCalculation,
              ),
            )
          else
            ...recent.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: CalculationCard(
                  calculation: item,
                  settings: settings,
                  onTap: onOpenHistory,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
