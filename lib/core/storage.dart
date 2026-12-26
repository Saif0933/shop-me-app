import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'catalog.dart';

abstract interface class Storage {
  Future<Json?> load();
  Future<void> write(Json data);
}

class DemoStorage implements Storage {
  final db = SharedPreferencesAsync();
  static const key = 'aurelle.demo.1';
  @override
  Future<Json?> load() async {
    final raw = await db.getString(key);
    return raw == null ? null : jsonDecode(raw) as Json;
  }

  @override
  Future<void> write(Json data) => db.setString(key, jsonEncode(data));
}
