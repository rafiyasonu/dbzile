import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dbzile/utils/auth_user.dart';

class TranslationService {
  static final TranslationService _instance = TranslationService._internal();
  factory TranslationService() => _instance;
  TranslationService._internal();

  final AuthUser _authUser = AuthUser();
  Map<String, String> _translations = {};
  String _currentLanguageCode = 'en';

  // ValueNotifier to notify the app when language changes
  final ValueNotifier<String> languageNotifier = ValueNotifier<String>('en');

  String get currentLanguageCode => _currentLanguageCode;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLanguageCode = prefs.getString('app_language') ?? 'en';
    languageNotifier.value = _currentLanguageCode;

    // Load cached translations
    final cached = prefs.getString('cached_translations_$_currentLanguageCode');
    if (cached != null) {
      try {
        final Map<String, dynamic> decoded = jsonDecode(cached);
        _translations = decoded.map((key, value) => MapEntry(key, value.toString()));
      } catch (_) {}
    }
    
    // Always fetch latest translations asynchronously to keep cache fresh
    fetchTranslations(_currentLanguageCode).then((_) {
      languageNotifier.value = _currentLanguageCode;
    });
  }

  Future<bool> fetchTranslations(String langCode) async {
    try {
      final response = await _authUser.callApi(
        method: 'GET',
        api: 'get_all_language_key',
        extraQuery: {'originatesoft_lang': langCode},
        requireAuth: false,
      );

      if (response != null && response['status'].toString() == "1") {
        final Map<String, dynamic> data = response['data'] ?? {};
        _translations = data.map((key, value) => MapEntry(key, value.toString()));

        // Cache translations
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('cached_translations_$langCode', jsonEncode(_translations));
        return true;
      }
    } catch (e) {
      debugPrint("Error fetching translations for $langCode: $e");
    }
    return false;
  }

  Future<void> changeLanguage(String langCode) async {
    final success = await fetchTranslations(langCode);
    if (success) {
      _currentLanguageCode = langCode;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('app_language', langCode);
      languageNotifier.value = langCode;
    }
  }

  String translate(String key, {String? fallback}) {
    return _translations[key] ?? fallback ?? key;
  }
}

// Add an extension for easier usage in UI: 'my_key'.t()
extension TranslationExtension on String {
  String t({String? fallback}) {
    return TranslationService().translate(this, fallback: fallback);
  }
}
