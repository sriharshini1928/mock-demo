import 'dart:io';

import 'package:flutter/services.dart';

import 'local_storage_backend.dart';

/// Native backend using the Android SharedPreferences MethodChannel in MainActivity.kt.
class MethodChannelStorageBackend implements LocalStorageBackend {
  MethodChannelStorageBackend({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel(channelName);

  static const String channelName = 'com.servixa/storage';

  final MethodChannel _channel;
  final MemoryStorageBackend _fallback = MemoryStorageBackend();

  @override
  Future<String?> getString(String key) async {
    if (!Platform.isAndroid) return _fallback.getString(key);
    try {
      return await _channel.invokeMethod<String>('getString', {'key': key});
    } on MissingPluginException {
      return _fallback.getString(key);
    }
  }

  @override
  Future<void> setString(String key, String value) async {
    if (!Platform.isAndroid) {
      await _fallback.setString(key, value);
      return;
    }
    try {
      await _channel.invokeMethod<bool>('setString', {'key': key, 'value': value});
    } on MissingPluginException {
      await _fallback.setString(key, value);
    }
  }

  @override
  Future<void> remove(String key) async {
    if (!Platform.isAndroid) {
      await _fallback.remove(key);
      return;
    }
    try {
      await _channel.invokeMethod<bool>('remove', {'key': key});
    } on MissingPluginException {
      await _fallback.remove(key);
    }
  }

  @override
  Future<void> clear() async {
    if (!Platform.isAndroid) {
      await _fallback.clear();
      return;
    }
    try {
      await _channel.invokeMethod<bool>('clear');
    } on MissingPluginException {
      await _fallback.clear();
    }
  }
}

LocalStorageBackend createLocalStorageBackend() => MethodChannelStorageBackend();
