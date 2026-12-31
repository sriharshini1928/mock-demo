import 'package:material_ui/material_ui.dart';

import '../core/roof_materials.dart';
import '../models/rainwater_calculation.dart';
import '../providers/rainwater_controller.dart';
import '../utils/formatters.dart';
import '../widgets/calculation_card.dart';
import '../widgets/calculation_detail_sheet.dart';
import '../widgets/empty_state_view.dart';

enum _HistorySort { newest, highestYield, highestSavings }

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.controller,
    required this.onStartNew,
    required this.onEditCalculation,
  });

  final RainwaterController controller;
  final VoidCallback onStartNew;
  final ValueChanged<RainwaterCalculation> onEditCalculation;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _searchController = TextEditingController();
  String _materialFilter = 'all';
  _HistorySort _sort = _HistorySort.newest;
  bool _compareMode = false;
  final List<String> _selectedIds = [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<RainwaterCalculation> _filteredItems() {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = widget.controller.calculations.where((item) {
      final matchesMaterial = _materialFilter == 'all' || item.roofMaterialId == _materialFilter;
      final matchesQuery = query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.notes.toLowerCase().contains(query);
      return matchesMaterial && matchesQuery;
    }).toList();

    switch (_sort) {
      case _HistorySort.newest:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case _HistorySort.highestYield:
        filtered.sort((a, b) => b.annualHarvestLiters.compareTo(a.annualHarvestLiters));
      case _HistorySort.highestSavings:
        filtered.sort((a, b) => b.estimatedAnnualSavings.compareTo(a.estimatedAnnualSavings));
    }
    return filtered;
  }

  void _toggleCompareSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else if (_selectedIds.length < 2) {
        _selectedIds.add(id);
      } else {
        _selectedIds
          ..removeAt(0)
          ..add(id);
      }
    });
  }

  Future<void> _deleteWithUndo(RainwaterCalculation item) async {
    await widget.controller.deleteCalculation(item.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted "${item.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => widget.controller.restoreCalculation(item),
        ),
      ),
    );
  }

  void _openDetail(RainwaterCalculation item) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      builder: (_) => CalculationDetailSheet(
        calculation: item,
        settings: widget.controller.settings,
        onEdit: () => widget.onEditCalculation(item),
        onDelete: () => _deleteWithUndo(item),
      ),
    );
  }

  void _showComparisonDialog() {
    if (_selectedIds.length != 2) return;
    final items = widget.controller.calculations
        .where((c) => _selectedIds.contains(c.id))
        .toList();
    if (items.length != 2) return;
    final a = items[0];
    final b = items[1];
    final s = widget.controller.settings;

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Compare plans'),
        content: SingleChildScrollView(
          child: Table(
            columnWidths: const {
              0: FlexColumnWidth(1.2),
              1: FlexColumnWidth(1),
              2: FlexColumnWidth(1),
            },
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              _compareRow('Metric', a.title, b.title, isHeader: true),
              _compareRow(
                'Harvest/yr',
                AppFormatters.formatVolume(a.annualHarvestLiters, s.unitSystem, compact: true),
                AppFormatters.formatVolume(b.annualHarvestLiters, s.unitSystem, compact: true),
              ),
              _compareRow(
                'Tank',
                AppFormatters.formatVolume(a.recommendedTankLiters.toDouble(), s.unitSystem, compact: true),
                AppFormatters.formatVolume(b.recommendedTankLiters.toDouble(), s.unitSystem, compact: true),
              ),
              _compareRow(
                'Savings/yr',
                AppFormatters.formatCurrency(a.estimatedAnnualSavings, s.currencySymbol),
                AppFormatters.formatCurrency(b.estimatedAnnualSavings, s.currencySymbol),
              ),
              _compareRow(
                'Coverage',
                '${a.demandCoveragePercent.round()}%',
                '${b.demandCoveragePercent.round()}%',
              ),
              _compareRow(
                'Roof area',
                AppFormatters.formatArea(a.roofAreaSqM, s.unitSystem),
                AppFormatters.formatArea(b.roofAreaSqM, s.unitSystem),
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  TableRow _compareRow(String metric, String first, String second, {bool isHeader = false}) {
    final style = TextStyle(
      fontSize: 12,
      fontWeight: isHeader ? FontWeight.w800 : FontWeight.w500,
    );
    return TableRow(
      children: [
        Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(metric, style: style)),
        Padding(padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4), child: Text(first, style: style)),
        Padding(padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4), child: Text(second, style: style)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems();
    final canCompare = widget.controller.calculations.length >= 2;

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          if (canCompare)
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _compareMode = !_compareMode;
                  if (!_compareMode) _selectedIds.clear();
                });
              },
              icon: Icon(_compareMode ? Icons.close : Icons.compare_arrows),
              label: Text(_compareMode ? 'Cancel' : 'Compare'),
            ),
          PopupMenuButton<_HistorySort>(
            tooltip: 'Sort calculations',
            initialValue: _sort,
            onSelected: (value) => setState(() => _sort = value),
            itemBuilder: (_) => const [
              PopupMenuItem(value: _HistorySort.newest, child: Text('Newest first')),
              PopupMenuItem(value: _HistorySort.highestYield, child: Text('Highest yield')),
              PopupMenuItem(value: _HistorySort.highestSavings, child: Text('Highest savings')),
            ],
            icon: const Icon(Icons.sort),
          ),
        ],
      ),
      floatingActionButton: _compareMode && _selectedIds.length == 2
          ? FloatingActionButton.extended(
              onPressed: _showComparisonDialog,
              icon: const Icon(Icons.compare),
              label: const Text('Compare 2 plans'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search saved plans...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear),
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('All'),
                    selected: _materialFilter == 'all',
                    onSelected: (_) => setState(() => _materialFilter = 'all'),
                  ),
                ),
                ...RainwaterCatalog.roofMaterials.map(
                  (material) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(material.name),
                      selected: _materialFilter == material.id,
                      onSelected: (_) => setState(() => _materialFilter = material.id),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_compareMode)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Text(
                'Select 2 calculations to compare (${_selectedIds.length}/2 selected).',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          Expanded(
            child: items.isEmpty
                ? EmptyStateView(
                    icon: Icons.history_toggle_off,
                    title: widget.controller.calculations.isEmpty
                        ? 'No saved calculations'
                        : 'No matching plans',
                    description: widget.controller.calculations.isEmpty
                        ? 'Save a calculation to review, edit, or compare properties here.'
                        : 'Try clearing your search text or selecting a different roof material filter.',
                    actionLabel: widget.controller.calculations.isEmpty ? 'Start calculating' : null,
                    onAction: widget.controller.calculations.isEmpty ? widget.onStartNew : null,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 90),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return CalculationCard(
                        calculation: item,
                        settings: widget.controller.settings,
                        showCompareIndicator: _compareMode,
                        isSelected: _selectedIds.contains(item.id),
                        onTap: _compareMode
                            ? () => _toggleCompareSelection(item.id)
                            : () => _openDetail(item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
