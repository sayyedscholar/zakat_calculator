import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Exports and restores every value stored by [SharedPreferences] as a single
/// JSON document. This keeps backups portable without any platform-specific
/// file pickers: the user copies the text out or pastes it back in.
class BackupService {
  static const String appTag = 'zakat_calculator_backup';
  static const int version = 1;

  /// The lock hash is deliberately left out of backups: restoring a backup on
  /// another device must not silently lock the user out of their own data.
  static const String _pinKey = 'app_pin_hash';

  Future<String> exportToJson() async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> data = {};
    for (final key in prefs.getKeys()) {
      if (key == _pinKey) continue;
      final value = prefs.get(key);
      if (value is List) {
        data[key] = value.map((e) => e.toString()).toList();
      } else {
        data[key] = value;
      }
    }
    return const JsonEncoder.withIndent('  ').convert({
      'app': appTag,
      'version': version,
      'exportedAt': DateTime.now().toIso8601String(),
      'data': data,
    });
  }

  /// Returns true when the backup was parsed and written successfully.
  Future<bool> importFromJson(String raw) async {
    try {
      final decoded = json.decode(raw.trim());
      if (decoded is! Map<String, dynamic>) return false;
      if (decoded['app'] != appTag) return false;
      final data = decoded['data'];
      if (data is! Map<String, dynamic>) return false;

      final prefs = await SharedPreferences.getInstance();
      for (final entry in data.entries) {
        final value = entry.value;
        if (value is bool) {
          await prefs.setBool(entry.key, value);
        } else if (value is int) {
          await prefs.setInt(entry.key, value);
        } else if (value is double) {
          await prefs.setDouble(entry.key, value);
        } else if (value is String) {
          await prefs.setString(entry.key, value);
        } else if (value is List) {
          await prefs.setStringList(
              entry.key, value.map((e) => e.toString()).toList());
        }
      }
      return true;
    } catch (_) {
      return false;
    }
  }
}
