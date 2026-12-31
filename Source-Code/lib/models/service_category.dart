/// The nine supported service categories in Servixa.
enum ServiceCategory {
  plumbing('Plumbing'),
  electrical('Electrical'),
  cleaning('Cleaning'),
  carpentry('Carpentry'),
  painting('Painting'),
  applianceRepair('Appliance Repair'),
  gardening('Gardening'),
  itSupport('IT Support'),
  communityHelp('Community Help');

  const ServiceCategory(this.label);
  final String label;

  static ServiceCategory fromName(String? value) {
    return ServiceCategory.values.firstWhere(
      (item) => item.name == value,
      orElse: () => ServiceCategory.communityHelp,
    );
  }
}
