import 'dart:convert';
import 'package:egy_akin/app/constants/local_storage_key.dart';
import 'package:egy_akin/app/services/session_vault.dart';
import 'package:egy_akin/app/services/site_arrival.dart';
import 'package:egy_akin/app/utilities/page_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalizationService {
  static const String _languageKey = 'selected_language';
  static const String _defaultLanguage = 'en';

  /// True once the person picked a language in the app, false when the saved
  /// one came from the website; missing in installs from before it existed.
  static const String _chosenKey = 'language_chosen';
  
  static final LocalizationService _instance = LocalizationService._internal();
  factory LocalizationService() => _instance;
  LocalizationService._internal();

  static LocalizationService get instance => _instance;

  Locale _currentLocale = const Locale('en');
  Map<String, dynamic> _translations = {};
  bool _isInitialized = false;

  Locale get currentLocale => _currentLocale;
  bool get isInitialized => _isInitialized;

  // Supported locales
  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('ar'),
  ];

  // Initialize the service
  Future<void> initialize() async {
    if (_isInitialized) return;

    // Load saved language preference
    await _loadSavedLanguage();
    
    // Load translations for current language
    await _loadTranslations(_currentLocale.languageCode);
    
    _isInitialized = true;
    setPageLanguage(_currentLocale.languageCode);
  }

  // Load saved language from SharedPreferences
  Future<void> _loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLanguage = prefs.getString(_languageKey);
      
      if (savedLanguage != null) {
        _currentLocale = Locale(savedLanguage);
      } else {
        // Use device locale if no saved preference
        final deviceLocale = WidgetsBinding.instance.platformDispatcher.locale;
        if (await _usedBefore(prefs)) {
          // Phones report a country too (ar_EG), which never matched, so a
          // doctor who already uses the app has it in English: keep that.
          _currentLocale = supportedLocales.contains(deviceLocale)
              ? deviceLocale
              : const Locale(_defaultLanguage);
        } else {
          _currentLocale = supportedLocales.firstWhere(
            (locale) => locale.languageCode == deviceLocale.languageCode,
            orElse: () => const Locale(_defaultLanguage),
          );
          await prefs.setString(_languageKey, _currentLocale.languageCode);
        }
      }
      await _followWebsite(prefs, savedLanguage);
    } catch (e) {
      _currentLocale = const Locale(_defaultLanguage);
    }
  }

  /// Someone who comes from the website keeps the language of the page they
  /// were on, unless they picked another one in the app.
  Future<void> _followWebsite(SharedPreferences prefs, String? saved) async {
    final language = SiteArrival.language;
    if (language == null) return;
    final device = WidgetsBinding.instance.platformDispatcher.locale;
    final deviceLanguage = device.languageCode == 'ar' ? 'ar' : _defaultLanguage;
    // Before the choice was marked, a saved language other than the device's
    // could only have been picked.
    final chosen =
        prefs.getBool(_chosenKey) ?? (saved != null && saved != deviceLanguage);
    if (chosen) return;
    _currentLocale = Locale(language);
    await prefs.setString(_languageKey, language);
    await prefs.setBool(_chosenKey, false);
  }

  /// Whether someone already passed the welcome screens or signed in here.
  Future<bool> _usedBefore(SharedPreferences prefs) async =>
      (prefs.getBool(AppLocalStrings.isWelcomed) ?? false) ||
      (await SessionVault.peek(prefs, AppLocalStrings.keyToken) ?? '')
          .isNotEmpty;

  /// Lets a test start the service again.
  @visibleForTesting
  void resetForTest() => _isInitialized = false;

  // Load translations from JSON file
  Future<void> _loadTranslations(String languageCode) async {
    try {
      final jsonString = await rootBundle.loadString('assets/translations/$languageCode.json');
      _translations = json.decode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      // Fallback to English if translation file not found
      if (languageCode != 'en') {
        await _loadTranslations('en');
      }
    }
  }

  // Change language
  Future<void> changeLanguage(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_chosenKey, true);
    if (_currentLocale.languageCode == languageCode) return;

    _currentLocale = Locale(languageCode);
    
    // Save language preference
    await prefs.setString(_languageKey, languageCode);
    
    // Load new translations
    await _loadTranslations(languageCode);
    setPageLanguage(languageCode);
  }

  /// A language was picked before sign-in in this run: the account signed in
  /// next gets it too.
  bool pickedSignedOut = false;

  // Get translated string
  String translate(String key) {
    if (!_isInitialized) {
      return key; // Return key if not initialized
    }
    
    return _translations[key] ?? key;
  }

  // Get current language code
  String get currentLanguageCode => _currentLocale.languageCode;

  // Check if current language is RTL
  bool get isRTL => _currentLocale.languageCode == 'ar';

  // Get text direction
  TextDirection get textDirection => isRTL ? TextDirection.rtl : TextDirection.ltr;
} 