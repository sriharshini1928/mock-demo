import 'package:material_ui/material_ui.dart';

import '../models/service_booking.dart';

class BookingDetailSheet extends StatelessWidget {
  const BookingDetailSheet({super.key, required this.booking});

  final ServiceBooking booking;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Text(booking.serviceTitle),
    );
  }
}
