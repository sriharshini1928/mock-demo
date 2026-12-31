class ServiceItem {
  const ServiceItem({
    required this.id,
    required this.category,
    required this.title,
    required this.basePrice,
    required this.estimatedMinutes,
    required this.description,
    required this.iconKey,
  });

  final String id;
  final String category;
  final String title;
  final double basePrice;
  final int estimatedMinutes;
  final String description;
  final String iconKey;
}
