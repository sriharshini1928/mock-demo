import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../models/checklist_item.dart';
import '../models/rainwater_calculation.dart';
import '../services/guide_repository.dart';
import '../services/storage_service.dart';

/// Holds active app state: saved calculations, settings, and maintenance checklist.
class RainwaterController extends ChangeNotifier {
  RainwaterController({StorageService? storageService})
      : _storage = storageService ?? StorageService() {
    _checklist = List<ChecklistItem>.from(GuideRepository.defaultChecklist);
  }

  final StorageService _storage;

  bool _isLoaded = false;
  AppSettings _settings = const AppSettings();
  List<RainwaterCalculation> _calculations = [];
  List<ChecklistItem> _checklist = [];
  RainwaterCalculation? _pendingEdit;

  bool get isLoaded => _isLoaded;
  AppSettings get settings => _settings;
  List<RainwaterCalculation> get calculations => List.unmodifiable(_calculations);
  List<ChecklistItem> get checklist => List.unmodifiable(_checklist);
  RainwaterCalculation? get pendingEdit => _pendingEdit;

  double get totalAnnualHarvestLiters =>
      _calculations.fold<double>(0.0, (sum, item) => sum + item.annualHarvestLiters);

  double get totalAnnualSavings =>
      _calculations.fold<double>(0.0, (sum, item) => sum + item.estimatedAnnualSavings);

  double get averageAnnualHarvestLiters =>
      _calculations.isEmpty ? 0.0 : totalAnnualHarvestLiters / _calculations.length;

  int get completedChecklistCount => _checklist.where((item) => item.isCompleted).length;

  double get checklistProgress =>
      _checklist.isEmpty ? 0.0 : completedChecklistCount / _checklist.length;

  Future<void> load() async {
    final loadedSettings = await _storage.loadSettings();
    final loadedCalculations = await _storage.loadCalculations();
    final checklistStates = await _storage.loadChecklistStates();

    _settings = loadedSettings;
    _calculations = loadedCalculations..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _checklist = GuideRepository.defaultChecklist
        .map((item) => item.copyWith(isCompleted: checklistStates[item.id] ?? false))
        .toList();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> saveCalculation(RainwaterCalculation calculation) async {
    final existingIdx = _calculations.indexWhere((c) => c.id == calculation.id);
    if (existingIdx >= 0) {
      _calculations[existingIdx] = calculation;
    } else {
      _calculations.insert(0, calculation);
    }
    _calculations.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
    await _storage.saveCalculations(_calculations);
  }

  Future<void> deleteCalculation(String id) async {
    _calculations.removeWhere((item) => item.id == id);
    notifyListeners();
    await _storage.saveCalculations(_calculations);
  }

  Future<void> restoreCalculation(RainwaterCalculation calculation) async {
    if (_calculations.any((item) => item.id == calculation.id)) return;
    _calculations.add(calculation);
    _calculations.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
    await _storage.saveCalculations(_calculations);
  }

  void stageCalculationForEdit(RainwaterCalculation calculation) {
    _pendingEdit = calculation;
    notifyListeners();
  }

  RainwaterCalculation? consumePendingEdit() {
    final item = _pendingEdit;
    _pendingEdit = null;
    return item;
  }

  Future<void> toggleChecklistItem(String id) async {
    _checklist = _checklist
        .map((item) => item.id == id ? item.copyWith(isCompleted: !item.isCompleted) : item)
        .toList();
    notifyListeners();
    await _storage.saveChecklistStates(_checklist);
  }

  Future<void> resetChecklist() async {
    _checklist = _checklist.map((item) => item.copyWith(isCompleted: false)).toList();
    notifyListeners();
    await _storage.saveChecklistStates(_checklist);
  }

  Future<void> updateSettings(AppSettings updated) async {
    _settings = updated;
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  Future<void> clearAllData() async {
    _calculations = [];
    _settings = const AppSettings();
    _checklist = List<ChecklistItem>.from(GuideRepository.defaultChecklist);
    _pendingEdit = null;
    notifyListeners();
    await _storage.clearAll();
  }
}
