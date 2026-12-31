/// Formatting helpers for Servixa.
abstract final class AppFormatters {
  static String currency(double amount, String symbol) => '$symbol${amount.toStringAsFixed(2)}';
}
