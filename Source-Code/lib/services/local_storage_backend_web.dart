import 'package:web/web.dart' as web;

import 'local_storage_backend.dart';

/// Browser localStorage backend used on Flutter Web builds.
class WebLocalStorageBackend implements LocalStorageBackend {
  web.Storage get _storage => web.window.localStorage;

  @override
  Future<String?> getString(String key) async => _storage.getItem(key);

  @override
  Future<void> setString(String key, String value) async {
    _storage.setItem(key, value);
  }

  @override
  Future<void> remove(String key) async {
    _storage.removeItem(key);
  }

  @override
  Future<void> clear() async {
    _storage.clear();
  }
}

LocalStorageBackend createLocalStorageBackend() => WebLocalStorageBackend();
