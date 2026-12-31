import 'package:material_ui/material_ui.dart';

import '../screens/booking_form_screen.dart';

abstract final class AppRoutes {
  static Future<void> openBookingForm(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const BookingFormScreen()),
    );
  }
}
