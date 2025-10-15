// lib/data/services/app_config_service.dart
import 'package:shared_preferences/shared_preferences.dart';

class AppConfigService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Theme Preferences
  static Future<bool> get isDarkMode async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    return prefs.getBool('isDarkMode') ?? true;
  }

  static Future<void> setDarkMode(bool isDark) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', isDark);
  }

  // Notification Preferences
  static Future<bool> get notificationsEnabled async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    return prefs.getBool('notificationsEnabled') ?? true;
  }

  static Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setBool('notificationsEnabled', enabled);
  }

  // First Launch
  static Future<bool> get isFirstLaunch async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    return prefs.getBool('isFirstLaunch') ?? true;
  }

  static Future<void> setFirstLaunch(bool isFirst) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setBool('isFirstLaunch', isFirst);
  }

  // User Preferences
  static Future<void> saveUserPreference(String key, dynamic value) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    if (value is String) {
      await prefs.setString(key, value);
    } else if (value is int) {
      await prefs.setInt(key, value);
    } else if (value is double) {
      await prefs.setDouble(key, value);
    } else if (value is bool) {
      await prefs.setBool(key, value);
    } else if (value is List<String>) {
      await prefs.setStringList(key, value);
    }
  }

  static dynamic getUserPreference(String key) {
    return _prefs?.get(key);
  }

  // Clear all preferences
  static Future<void> clearAllPreferences() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.clear();
  }
}