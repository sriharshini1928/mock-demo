import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../models/app_settings.dart';
import '../models/checklist_item.dart';
import '../models/rainwater_calculation.dart';

/// Offline-first persistence layer backed by SharedPreferences.
class StorageService {
  StorageService({SharedPreferences? prefs}) : _prefsOverride = prefs;

  final SharedPreferences? _prefsOverride;
  SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async {
    return _prefs ??= _prefsOverride ?? await SharedPreferences.getInstance();
  }

  Future<List<RainwaterCalculation>> loadCalculations() async {
    final prefs = await _instance();
    final raw = prefs.getString(AppConstants.storageCalculationsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(RainwaterCalculation.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCalculations(List<RainwaterCalculation> items) async {
    final prefs = await _instance();
    final encoded = jsonEncode(items.map((item) => item.toJson()).toList());
    await prefs.setString(AppConstants.storageCalculationsKey, encoded);
  }

  Future<AppSettings> loadSettings() async {
    final prefs = await _instance();
    final raw = prefs.getString(AppConstants.storageSettingsKey);
    if (raw == null || raw.isEmpty) return const AppSettings();
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return AppSettings.fromJson(decoded);
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await _instance();
    await prefs.setString(AppConstants.storageSettingsKey, jsonEncode(settings.toJson()));
  }

  Future<Map<String, bool>> loadChecklistStates() async {
    final prefs = await _instance();
    final raw = prefs.getString(AppConstants.storageChecklistKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((key, value) => MapEntry(key, value == true));
    } catch (_) {
      return {};
    }
  }

  Future<void> saveChecklistStates(List<ChecklistItem> items) async {
    final prefs = await _instance();
    final map = {for (final item in items) item.id: item.isCompleted};
    await prefs.setString(AppConstants.storageChecklistKey, jsonEncode(map));
  }

  Future<void> clearAll() async {
    final prefs = await _instance();
    await prefs.remove(AppConstants.storageCalculationsKey);
    await prefs.remove(AppConstants.storageSettingsKey);
    await prefs.remove(AppConstants.storageChecklistKey);
  }
}
