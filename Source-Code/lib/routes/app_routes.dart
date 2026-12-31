import 'package:material_ui/material_ui.dart';

import '../providers/rainwater_controller.dart';
import '../screens/settings_screen.dart';

abstract final class AppRoutes {
  static Future<void> openSettings(
    BuildContext context,
    RainwaterController controller,
  ) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(controller: controller),
      ),
    );
  }
}
