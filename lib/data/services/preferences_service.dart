import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const String _keyDarkMode = 'dark_mode';
  static const String _keyLanguage = 'language';
  static const String _keyNotifications = 'notifications_enabled';
  static const String _keyDefaultReminder = 'default_reminder';
  static const String _keyOnboarding = 'onboarding_complete';

  final SharedPreferences _prefs;

  PreferencesService(this._prefs);

  static Future<PreferencesService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return PreferencesService(prefs);
  }

  bool get isDarkMode => _prefs.getBool(_keyDarkMode) ?? true;
  Future<bool> setDarkMode(bool value) => _prefs.setBool(_keyDarkMode, value);

  String get language => _prefs.getString(_keyLanguage) ?? 'vi';
  Future<bool> setLanguage(String value) =>
      _prefs.setString(_keyLanguage, value);

  bool get notificationsEnabled => _prefs.getBool(_keyNotifications) ?? true;
  Future<bool> setNotificationsEnabled(bool value) =>
      _prefs.setBool(_keyNotifications, value);

  int get defaultReminderMinutes => _prefs.getInt(_keyDefaultReminder) ?? 15;
  Future<bool> setDefaultReminderMinutes(int value) =>
      _prefs.setInt(_keyDefaultReminder, value);

  bool get onboardingComplete => _prefs.getBool(_keyOnboarding) ?? false;
  Future<bool> setOnboardingComplete(bool value) =>
      _prefs.setBool(_keyOnboarding, value);
}
