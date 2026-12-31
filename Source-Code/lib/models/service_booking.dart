enum BookingStatus { pending, confirmed, inProgress, completed, cancelled }

class ServiceBooking {
  const ServiceBooking({
    required this.id,
    required this.serviceId,
    required this.serviceTitle,
    required this.providerName,
    required this.scheduledAt,
    required this.address,
    required this.status,
    required this.estimatedCost,
    required this.priority,
    required this.createdAt,
    this.notes = '',
  });

  final String id;
  final String serviceId;
  final String serviceTitle;
  final String providerName;
  final DateTime scheduledAt;
  final String address;
  final BookingStatus status;
  final double estimatedCost;
  final String priority;
  final DateTime createdAt;
  final String notes;
}
