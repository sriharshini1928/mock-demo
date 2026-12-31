import 'dart:async';
import 'dart:convert';

import 'local_storage_backend.dart';
import 'local_storage_backend_stub.dart'
    if (dart.library.io) 'local_storage_backend_io.dart'
    if (dart.library.js_interop) 'local_storage_backend_web.dart';

/// Offline-first key-value store with a serialized transaction queue.
///
/// Guarantees read-modify-write operations execute strictly in FIFO order
/// across Android (SharedPreferences MethodChannel) and Web (localStorage).
class LocalStorageService {
  LocalStorageService({LocalStorageBackend? backend})
      : _backend = backend ?? createLocalStorageBackend();

  final LocalStorageBackend _backend;
  Future<void> _queue = Future<void>.value();

  /// Executes [action] sequentially so concurrent transactions never interleave.
  Future<T> runInTransaction<T>(Future<T> Function(LocalStorageBackend backend) action) {
    final completer = Completer<T>();
    _queue = _queue.then((_) async {
      try {
        final result = await action(_backend);
        completer.complete(result);
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  Future<String?> readString(String key) => runInTransaction((b) => b.getString(key));

  Future<void> writeString(String key, String value) =>
      runInTransaction((b) => b.setString(key, value));

  Future<Map<String, dynamic>?> readJsonMap(String key) {
    return runInTransaction((b) async {
      final raw = await b.getString(key);
      if (raw == null || raw.isEmpty) return null;
      try {
        final decoded = jsonDecode(raw);
        return decoded is Map<String, dynamic> ? decoded : null;
      } catch (_) {
        return null;
      }
    });
  }

  Future<void> writeJsonMap(String key, Map<String, dynamic> value) {
    return runInTransaction((b) => b.setString(key, jsonEncode(value)));
  }

  Future<List<Map<String, dynamic>>> readJsonList(String key) {
    return runInTransaction((b) async {
      final raw = await b.getString(key);
      if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
      try {
        final decoded = jsonDecode(raw);
        if (decoded is! List<dynamic>) return <Map<String, dynamic>>[];
        return decoded.whereType<Map<String, dynamic>>().toList();
      } catch (_) {
        return <Map<String, dynamic>>[];
      }
    });
  }

  Future<void> writeJsonList(String key, List<Map<String, dynamic>> items) {
    return runInTransaction((b) => b.setString(key, jsonEncode(items)));
  }

  Future<void> remove(String key) => runInTransaction((b) => b.remove(key));

  Future<void> clear() => runInTransaction((b) => b.clear());
}
