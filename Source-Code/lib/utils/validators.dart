/// Input validation helpers for Servixa forms and moderation flows.
abstract final class AppValidators {
  static final RegExp _emailPattern = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _phonePattern = RegExp(r'^\+?[0-9\-\s]{7,18}$');

  static String? requiredText(String? value, String field) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter $field';
    }
    return null;
  }

  static String? title(String? value, {int minLength = 4, int maxLength = 80}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter a request title';
    if (trimmed.length < minLength) {
      return 'Title must be at least $minLength characters';
    }
    if (trimmed.length > maxLength) {
      return 'Title must be $maxLength characters or fewer';
    }
    return null;
  }

  static String? description(String? value, {int minLength = 10, int maxLength = 1000}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter a description';
    if (trimmed.length < minLength) {
      return 'Description must be at least $minLength characters';
    }
    if (trimmed.length > maxLength) {
      return 'Description must be $maxLength characters or fewer';
    }
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter an email address';
    if (!_emailPattern.hasMatch(trimmed)) return 'Enter a valid email address';
    return null;
  }

  static String? phone(String? value, {bool required = false}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return required ? 'Enter a phone number' : null;
    if (!_phonePattern.hasMatch(trimmed)) return 'Enter a valid phone number';
    return null;
  }

  static String? location(String? value, {int minLength = 3}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter a location';
    if (trimmed.length < minLength) return 'Location is too short';
    return null;
  }

  static String? budget(String? value, {bool allowZero = true}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final parsed = double.tryParse(trimmed);
    if (parsed == null) return 'Enter a valid number';
    if (allowZero ? parsed < 0 : parsed <= 0) {
      return allowZero ? 'Budget cannot be negative' : 'Budget must be greater than zero';
    }
    return null;
  }

  static String? maxParticipants(String? value, {int min = 1, int max = 100}) {
    final trimmed = value?.trim() ?? '';
    final parsed = int.tryParse(trimmed);
    if (parsed == null) return 'Enter a whole number';
    if (parsed < min || parsed > max) {
      return 'Participants must be between $min and $max';
    }
    return null;
  }

  static String? comment(String? value, {int maxLength = 500}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter a comment';
    if (trimmed.length > maxLength) {
      return 'Comment must be $maxLength characters or fewer';
    }
    return null;
  }
}
