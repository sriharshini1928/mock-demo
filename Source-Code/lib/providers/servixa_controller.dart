import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../models/service_address.dart';
import '../models/service_booking.dart';

/// State controller for Servixa (implemented in M1).
class ServixaController extends ChangeNotifier {
  AppSettings settings = const AppSettings();
  List<ServiceBooking> bookings = [];
  List<ServiceAddress> addresses = [];
}
