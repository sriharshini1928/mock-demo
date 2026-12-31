import 'package:flutter/services.dart';

import '../models/service_request.dart';
import '../utils/date_formatter.dart';

/// Formats and shares Servixa service request summaries across platforms.
class ShareService {
  const ShareService();

  String buildSummary(ServiceRequest request) {
    final buffer = StringBuffer()
      ..writeln('Servixa Request: ${request.title}')
      ..writeln('Category: ${request.category.label}')
      ..writeln('Status: ${request.status.label} | Priority: ${request.priority.label}')
      ..writeln('Location: ${request.location}');
    if (request.scheduledFor != null) {
      buffer.writeln('Target Date: ${DateFormatter.formatDate(request.scheduledFor!)}');
    }
    buffer
      ..writeln()
      ..writeln(request.description);
    return buffer.toString().trim();
  }

  /// Copies the formatted summary to the system clipboard for native sharing.
  Future<String> shareRequest(ServiceRequest request) async {
    final summary = buildSummary(request);
    await Clipboard.setData(ClipboardData(text: summary));
    return summary;
  }
}
