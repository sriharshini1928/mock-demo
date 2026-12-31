import 'package:material_ui/material_ui.dart';

import '../models/service_booking.dart';

class BookingCard extends StatelessWidget {
  const BookingCard({super.key, required this.booking});

  final ServiceBooking booking;

  @override
  Widget build(BuildContext context) {
    return Card(child: ListTile(title: Text(booking.serviceTitle)));
  }
}
