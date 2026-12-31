import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/app_settings.dart';
import '../providers/rainwater_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
  });

  final RainwaterController controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _tariffController;
  late final TextEditingController _currencyController;

  @override
  void initState() {
    super.initState();
    final s = widget.controller.settings;
    _tariffController = TextEditingController(text: s.waterTariffPerKl.toStringAsFixed(2));
    _currencyController = TextEditingController(text: s.currencySymbol);
  }

  @override
  void dispose() {
    _tariffController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  Future<void> _saveTariffAndCurrency() async {
    final parsed = double.tryParse(_tariffController.text.trim());
    if (parsed == null || parsed < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid non-negative water tariff.')),
      );
      return;
    }
    final symbol = _currencyController.text.trim().isEmpty
        ? AppConstants.defaultCurrencySymbol
        : _currencyController.text.trim();

    await widget.controller.updateSettings(
      widget.controller.settings.copyWith(
        waterTariffPerKl: parsed,
        currencySymbol: symbol,
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved billing preferences.')),
    );
  }

  Future<void> _confirmClearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all local data?'),
        content: const Text(
          'This removes all saved calculations, checklist progress, and custom preferences from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear data'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await widget.controller.clearAllData();
    if (!mounted) return;
    _tariffController.text = AppConstants.defaultWaterTariffPerKl.toStringAsFixed(2);
    _currencyController.text = AppConstants.defaultCurrencySymbol;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All local data has been reset.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final s = widget.controller.settings;
        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Text(
                'Appearance',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              SegmentedButton<AppThemePreference>(
                segments: AppThemePreference.values
                    .map(
                      (pref) => ButtonSegment(
                        value: pref,
                        label: Text(pref.label),
                      ),
                    )
                    .toList(),
                selected: {s.themePreference},
                onSelectionChanged: (selection) => widget.controller.updateSettings(
                  s.copyWith(themePreference: selection.first),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Default units',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    RadioListTile<UnitSystem>(
                      value: UnitSystem.metric,
                      groupValue: s.unitSystem,
                      title: Text(UnitSystem.metric.label),
                      onChanged: (value) {
                        if (value != null) {
                          widget.controller.updateSettings(s.copyWith(unitSystem: value));
                        }
                      },
                    ),
                    const Divider(height: 1),
                    RadioListTile<UnitSystem>(
                      value: UnitSystem.imperial,
                      groupValue: s.unitSystem,
                      title: Text(UnitSystem.imperial.label),
                      onChanged: (value) {
                        if (value != null) {
                          widget.controller.updateSettings(s.copyWith(unitSystem: value));
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Savings estimate defaults',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: _tariffController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Water tariff per 1,000 L',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _currencyController,
                              maxLength: 3,
                              decoration: const InputDecoration(
                                labelText: 'Symbol',
                                counterText: '',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('First-flush loss on by default'),
                        value: s.includeFirstFlushByDefault,
                        onChanged: (value) => widget.controller.updateSettings(
                          s.copyWith(includeFirstFlushByDefault: value),
                        ),
                      ),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        onPressed: _saveTariffAndCurrency,
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Save billing defaults'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Data & about',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: const Text(AppConstants.appTitle),
                      subtitle: const Text('Version ${AppConstants.appVersion} · Offline-first'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.delete_forever_outlined, color: Theme.of(context).colorScheme.error),
                      title: const Text('Clear all local data'),
                      subtitle: const Text('Reset saved plans, checklist, and preferences'),
                      onTap: _confirmClearAll,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
