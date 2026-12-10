import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  StorageService(this.preferences);
  final SharedPreferences preferences;
  Future<void> _pending = Future.value();
  List<Map<String, dynamic>> readList(String key) {
    final raw = preferences.getString(key);
    return raw == null
        ? []
        : (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  }

  Map<String, dynamic>? readMap(String key) {
    final raw = preferences.getString(key);
    return raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
  }

  void write(String key, Object value) {
    final snapshot = jsonEncode(value);
    _pending = _pending
        .then((_) async {
          if (!await preferences.setString(key, snapshot))
            throw StateError('Save failed');
        })
        .catchError((Object error) {
          debugPrint('Local save failed for $key');
        });
  }

  Future<void> flush() => _pending;
}
