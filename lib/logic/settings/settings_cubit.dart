import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/services/preferences_service.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  final PreferencesService _prefs;

  SettingsCubit({required PreferencesService preferencesService})
    : _prefs = preferencesService,
      super(SettingsState.initial()) {
    _loadSettings();
  }

  void _loadSettings() {
    emit(
      SettingsState(
        isDarkMode: _prefs.isDarkMode,
        language: _prefs.language,
        notificationsEnabled: _prefs.notificationsEnabled,
        defaultReminderMinutes: _prefs.defaultReminderMinutes,
      ),
    );
  }

  Future<void> toggleDarkMode() async {
    final newValue = !state.isDarkMode;
    await _prefs.setDarkMode(newValue);
    emit(state.copyWith(isDarkMode: newValue));
  }

  Future<void> setLanguage(String language) async {
    await _prefs.setLanguage(language);
    emit(state.copyWith(language: language));
  }

  Future<void> toggleNotifications() async {
    final newValue = !state.notificationsEnabled;
    await _prefs.setNotificationsEnabled(newValue);
    emit(state.copyWith(notificationsEnabled: newValue));
  }

  Future<void> setDefaultReminder(int minutes) async {
    await _prefs.setDefaultReminderMinutes(minutes);
    emit(state.copyWith(defaultReminderMinutes: minutes));
  }
}
