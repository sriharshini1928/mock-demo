import 'package:material_ui/material_ui.dart';

import '../models/service_item.dart';

class ServiceCard extends StatelessWidget {
  const ServiceCard({super.key, required this.service});

  final ServiceItem service;

  @override
  Widget build(BuildContext context) {
    return Card(child: ListTile(title: Text(service.title)));
  }
}
