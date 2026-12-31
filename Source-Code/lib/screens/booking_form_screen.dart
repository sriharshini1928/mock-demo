import 'package:material_ui/material_ui.dart';

class BookingFormScreen extends StatelessWidget {
  const BookingFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New booking')),
      body: const Center(child: Text('Booking form (M4)')),
    );
  }
}
