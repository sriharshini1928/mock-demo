/// Human-readable date, time, and relative timestamp formatters for Servixa.
abstract final class DateFormatter {
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = _months[(date.month - 1).clamp(0, 11)];
    return '$day $month ${date.year}';
  }

  static String formatTime(DateTime date) {
    final hour24 = date.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour12:$minute $period';
  }

  static String formatDateTime(DateTime date) {
    return '${formatDate(date)}, ${formatTime(date)}';
  }

  static String formatRelative(DateTime date, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final diff = reference.difference(date);

    if (diff.isNegative) {
      final ahead = date.difference(reference);
      if (ahead.inMinutes < 1) return 'In a moment';
      if (ahead.inMinutes < 60) return 'In ${ahead.inMinutes}m';
      if (ahead.inHours < 24) return 'In ${ahead.inHours}h';
      if (ahead.inDays == 1) return 'Tomorrow';
      if (ahead.inDays < 7) return 'In ${ahead.inDays}d';
      return formatDate(date);
    }

    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return formatDate(date);
  }
}
