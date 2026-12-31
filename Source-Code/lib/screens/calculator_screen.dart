import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../core/roof_materials.dart';
import '../models/app_settings.dart';
import '../models/rainwater_calculation.dart';
import '../providers/rainwater_controller.dart';
import '../utils/formatters.dart';
import '../utils/rainwater_formulas.dart';
import '../utils/unit_converter.dart';
import '../widgets/calculator_results_view.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({
    super.key,
    required this.controller,
    required this.onSaved,
  });

  final RainwaterController controller;
  final VoidCallback onSaved;

  @override
  State<CalculatorScreen> createState() => CalculatorScreenState();
}

class CalculatorScreenState extends State<CalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _areaController = TextEditingController();
  final _rainfallController = TextEditingController();
  final _demandController = TextEditingController();
  final _notesController = TextEditingController();

  String _roofMaterialId = 'concrete';
  String _rainfallPresetId = 'moderate';
  int _drySeasonDays = AppConstants.defaultDrySeasonDays;
  bool _includeFirstFlush = true;
  late UnitSystem _activeUnit;
  String? _editingId;

  @override
  void initState() {
    super.initState();
    _activeUnit = widget.controller.settings.unitSystem;
    _includeFirstFlush = widget.controller.settings.includeFirstFlushByDefault;
    _populateDefaults();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _areaController.dispose();
    _rainfallController.dispose();
    _demandController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _populateDefaults() {
    _editingId = null;
    _titleController.text = 'My Home Plan';
    _areaController.text = _formatInput(
      UnitConverter.sqMToDisplayArea(AppConstants.defaultRoofAreaSqM, _activeUnit),
    );
    _rainfallController.text = _formatInput(
      UnitConverter.mmToDisplayRain(AppConstants.defaultAnnualRainfallMm, _activeUnit),
    );
    _demandController.text = _formatInput(
      UnitConverter.litersToDisplayVolume(AppConstants.defaultDailyDemandLiters, _activeUnit),
    );
    _notesController.clear();
  }

  void loadPreset(PropertyPreset preset) {
    setState(() {
      _editingId = null;
      _titleController.text = preset.title;
      _roofMaterialId = preset.roofMaterialId;
      _rainfallPresetId = preset.rainfallPresetId;
      _drySeasonDays = preset.drySeasonDays;
      _areaController.text = _formatInput(
        UnitConverter.sqMToDisplayArea(preset.roofAreaSqM, _activeUnit),
      );
      final rainPreset = RainwaterCatalog.rainfallById(preset.rainfallPresetId);
      _rainfallController.text = _formatInput(
        UnitConverter.mmToDisplayRain(rainPreset.annualRainfallMm, _activeUnit),
      );
      _demandController.text = _formatInput(
        UnitConverter.litersToDisplayVolume(preset.dailyDemandLiters, _activeUnit),
      );
      _notesController.clear();
    });
  }

  void loadCalculation(RainwaterCalculation item) {
    setState(() {
      _editingId = item.id;
      _titleController.text = item.title;
      _roofMaterialId = item.roofMaterialId;
      _rainfallPresetId = item.rainfallPresetId;
      _drySeasonDays = item.drySeasonDays;
      _includeFirstFlush = item.includeFirstFlush;
      _areaController.text = _formatInput(
        UnitConverter.sqMToDisplayArea(item.roofAreaSqM, _activeUnit),
      );
      _rainfallController.text = _formatInput(
        UnitConverter.mmToDisplayRain(item.annualRainfallMm, _activeUnit),
      );
      _demandController.text = _formatInput(
        UnitConverter.litersToDisplayVolume(item.dailyDemandLiters, _activeUnit),
      );
      _notesController.text = item.notes;
    });
  }

  String _formatInput(double value) {
    return value >= 100 ? value.round().toString() : value.toStringAsFixed(1);
  }

  void _switchUnit(UnitSystem next) {
    if (_activeUnit == next) return;
    final areaSqM = _parseAreaSqM() ?? AppConstants.defaultRoofAreaSqM;
    final rainMm = _parseRainMm() ?? AppConstants.defaultAnnualRainfallMm;
    final demandL = _parseDemandLiters() ?? AppConstants.defaultDailyDemandLiters;

    setState(() {
      _activeUnit = next;
      _areaController.text = _formatInput(UnitConverter.sqMToDisplayArea(areaSqM, next));
      _rainfallController.text = _formatInput(UnitConverter.mmToDisplayRain(rainMm, next));
      _demandController.text = _formatInput(UnitConverter.litersToDisplayVolume(demandL, next));
    });
  }

  double? _parseAreaSqM() {
    final v = double.tryParse(_areaController.text.trim());
    if (v == null || v <= 0) return null;
    return UnitConverter.displayAreaToSqM(v, _activeUnit);
  }

  double? _parseRainMm() {
    final v = double.tryParse(_rainfallController.text.trim());
    if (v == null || v <= 0) return null;
    return UnitConverter.displayRainToMm(v, _activeUnit);
  }

  double? _parseDemandLiters() {
    final v = double.tryParse(_demandController.text.trim());
    if (v == null || v <= 0) return null;
    return UnitConverter.displayVolumeToLiters(v, _activeUnit);
  }

  CalculationResult _computeCurrent() {
    return RainwaterFormulas.compute(
      roofAreaSqM: _parseAreaSqM() ?? AppConstants.defaultRoofAreaSqM,
      annualRainfallMm: _parseRainMm() ?? AppConstants.defaultAnnualRainfallMm,
      roofMaterialId: _roofMaterialId,
      rainfallPresetId: _rainfallPresetId,
      dailyDemandLiters: _parseDemandLiters() ?? AppConstants.defaultDailyDemandLiters,
      drySeasonDays: _drySeasonDays,
      includeFirstFlush: _includeFirstFlush,
      waterTariffPerKl: widget.controller.settings.waterTariffPerKl,
    );
  }

  Future<void> _savePlan() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final areaSqM = _parseAreaSqM()!;
    final rainMm = _parseRainMm()!;
    final demandL = _parseDemandLiters()!;
    final result = _computeCurrent();
    final title = _titleController.text.trim().isEmpty
        ? 'RainWater Plan'
        : _titleController.text.trim();

    final record = RainwaterCalculation(
      id: _editingId ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      roofAreaSqM: areaSqM,
      annualRainfallMm: rainMm,
      roofMaterialId: _roofMaterialId,
      rainfallPresetId: _rainfallPresetId,
      dailyDemandLiters: demandL,
      drySeasonDays: _drySeasonDays,
      includeFirstFlush: _includeFirstFlush,
      annualHarvestLiters: result.annualHarvestLiters,
      recommendedTankLiters: result.recommendedTankLiters,
      estimatedAnnualSavings: result.estimatedAnnualSavings,
      demandCoveragePercent: result.demandCoveragePercent,
      createdAt: DateTime.now(),
      notes: _notesController.text.trim(),
    );

    final wasEditing = _editingId != null;
    await widget.controller.saveCalculation(record);
    if (!mounted) return;
    setState(() => _editingId = null);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          wasEditing
              ? 'Updated "$title" (${AppFormatters.formatVolume(result.annualHarvestLiters, _activeUnit, compact: true)}/yr)'
              : 'Saved "$title" (${AppFormatters.formatVolume(result.annualHarvestLiters, _activeUnit, compact: true)}/yr)',
        ),
      ),
    );
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final result = _computeCurrent();
    final previewSettings = widget.controller.settings.copyWith(unitSystem: _activeUnit);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_editingId == null ? 'Rainwater calculator' : 'Edit calculation'),
        actions: [
          IconButton(
            tooltip: 'Reset fields',
            onPressed: () => setState(_populateDefaults),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            SegmentedButton<UnitSystem>(
              segments: const [
                ButtonSegment(
                  value: UnitSystem.metric,
                  label: Text('Metric (m², mm)'),
                  icon: Icon(Icons.straighten),
                ),
                ButtonSegment(
                  value: UnitSystem.imperial,
                  label: Text('Imperial (ft², in)'),
                  icon: Icon(Icons.square_foot),
                ),
              ],
              selected: {_activeUnit},
              onSelectionChanged: (selection) => _switchUnit(selection.first),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Plan name',
                hintText: 'e.g., Main House Roof',
                prefixIcon: Icon(Icons.label_outline),
              ),
              validator: (value) =>
                  (value == null || value.trim().isEmpty) ? 'Enter a plan name' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _areaController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Roof area (${_activeUnit.areaUnit})',
                      prefixIcon: const Icon(Icons.roofing_outlined),
                    ),
                    validator: (v) {
                      final parsed = double.tryParse(v?.trim() ?? '');
                      if (parsed == null || parsed <= 0) return 'Invalid area';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _rainfallController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Rainfall (${_activeUnit.rainUnit}/yr)',
                      prefixIcon: const Icon(Icons.cloud_outlined),
                    ),
                    validator: (v) {
                      final parsed = double.tryParse(v?.trim() ?? '');
                      if (parsed == null || parsed <= 0) return 'Invalid rain';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Roof material',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: RainwaterCatalog.roofMaterials.map((material) {
                final selected = material.id == _roofMaterialId;
                return ChoiceChip(
                  label: Text('${material.name} (${(material.coefficient * 100).round()}%)'),
                  selected: selected,
                  onSelected: (_) => setState(() => _roofMaterialId = material.id),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(
              'Rainfall climate preset',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: RainwaterCatalog.rainfallPresets.map((preset) {
                final selected = preset.id == _rainfallPresetId;
                return ChoiceChip(
                  label: Text(preset.name),
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      _rainfallPresetId = preset.id;
                      _rainfallController.text = _formatInput(
                        UnitConverter.mmToDisplayRain(preset.annualRainfallMm, _activeUnit),
                      );
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _demandController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Daily demand (${_activeUnit.volumeUnit}/day)',
                hintText: 'Water used for gardening, flushing, cleaning',
                prefixIcon: const Icon(Icons.water_damage_outlined),
              ),
              validator: (v) {
                final parsed = double.tryParse(v?.trim() ?? '');
                if (parsed == null || parsed <= 0) return 'Enter a valid daily demand';
                return null;
              },
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Dry-season reserve',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                        Text(
                          '$_drySeasonDays days',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _drySeasonDays.toDouble(),
                      min: 5,
                      max: 120,
                      divisions: 23,
                      label: '$_drySeasonDays days',
                      onChanged: (value) => setState(() => _drySeasonDays = value.round()),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Include first-flush loss (5%)'),
                      subtitle: const Text('Accounts for discarding initial dusty roof runoff'),
                      value: _includeFirstFlush,
                      onChanged: (value) => setState(() => _includeFirstFlush = value),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                hintText: 'Tank location, downpipe notes, or budget thoughts',
                prefixIcon: Icon(Icons.notes_outlined),
              ),
            ),
            const SizedBox(height: 20),
            CalculatorResultsView(
              result: result,
              settings: previewSettings,
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _savePlan,
              icon: Icon(_editingId == null ? Icons.bookmark_add_outlined : Icons.check),
              label: Text(_editingId == null ? 'Save calculation' : 'Update calculation'),
            ),
          ],
        ),
      ),
    );
  }
}
