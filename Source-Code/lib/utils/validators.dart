/// Input validation helpers for Servixa.
abstract final class AppValidators {
  static String? requiredText(String? value, String field) {
    return (value == null || value.trim().isEmpty) ? 'Enter $field' : null;
  }
}
