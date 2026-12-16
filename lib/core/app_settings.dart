import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings extends ChangeNotifier {
  AppSettings._();
  static final AppSettings instance = AppSettings._();

  late SharedPreferences _prefs;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// 'auto' أو رمز اللغة مثل 'ar'
  String get langPref => _prefs.getString('lang') ?? 'auto';

  /// null يعني: اتبع لغة الجهاز
  Locale? get locale => langPref == 'auto' ? null : Locale(langPref);

  bool get isPro => _prefs.getBool('pro') ?? false;

  Future<void> setLang(String code) async {
    await _prefs.setString('lang', code);
    notifyListeners();
  }

  Future<void> setPro(bool value) async {
    await _prefs.setBool('pro', value);
    notifyListeners();
  }
}

const Map<String, String> kLanguageNames = {
  'ar': 'العربية',
  'en': 'English',
  'fr': 'Français',
  'es': 'Español',
  'de': 'Deutsch',
  'tr': 'Türkçe',
  'ur': 'اردو',
  'zh': '中文',
  'pt': 'Português',
  'id': 'Bahasa Indonesia',
};
