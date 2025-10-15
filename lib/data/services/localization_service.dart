// lib/data/services/localization_service.dart
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalizationService {
  static final LocalizationService _instance = LocalizationService._internal();
  factory LocalizationService() => _instance;
  LocalizationService._internal();

  static const String _defaultLanguage = 'en';
  Map<String, String> _localizedStrings = {};

  String get currentLanguage => _currentLanguage;
  String _currentLanguage = _defaultLanguage;

  Future<void> loadLanguage(String languageCode) async {
    _currentLanguage = languageCode;
    
    try {
      String jsonString = await rootBundle.loadString('assets/locales/$languageCode.json');
      Map<String, dynamic> jsonMap = json.decode(jsonString);
      
      _localizedStrings = jsonMap.map((key, value) {
        return MapEntry(key, value.toString());
      });

      // Save preference
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('language', languageCode);
    } catch (e) {
      // Fallback to default language
      await loadLanguage(_defaultLanguage);
    }
  }

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    String? savedLanguage = prefs.getString('language');
    
    if (savedLanguage != null) {
      await loadLanguage(savedLanguage);
    } else {
      await loadLanguage(_defaultLanguage);
    }
  }

  String translate(String key) {
    return _localizedStrings[key] ?? key;
  }

  // Supported languages
  static final Map<String, String> supportedLanguages = {
    'en': 'English',
    'es': 'Español',
    'fr': 'Français',
    'de': 'Deutsch',
    'zh': '中文',
    'ja': '日本語',
    'ko': '한국어',
    'ar': 'العربية',
  };
}

// Extension for easy translation
extension StringExtension on String {
  String get tr {
    return LocalizationService().translate(this);
  }
}