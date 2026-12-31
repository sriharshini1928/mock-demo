class ServiceAddress {
  const ServiceAddress({
    required this.id,
    required this.label,
    required this.street,
    required this.city,
    required this.phone,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String street;
  final String city;
  final String phone;
  final bool isDefault;
}
