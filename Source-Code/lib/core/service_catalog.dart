import '../models/service_item.dart';

/// Offline-first seeded catalog of Servixa local services.
abstract final class ServiceCatalog {
  static const List<String> categories = [
    'All',
    'Plumbing',
    'Electrical',
    'Cleaning',
    'Appliance',
    'Painting',
    'Handyman',
  ];

  static const List<ServiceItem> items = <ServiceItem>[];
}
