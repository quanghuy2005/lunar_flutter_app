import 'package:equatable/equatable.dart';

class SettingsState extends Equatable {
  final bool isDarkMode;
  final String language;
  final bool notificationsEnabled;
  final int defaultReminderMinutes;

  const SettingsState({
    required this.isDarkMode,
    required this.language,
    required this.notificationsEnabled,
    required this.defaultReminderMinutes,
  });

  factory SettingsState.initial() {
    return const SettingsState(
      isDarkMode: true,
      language: 'vi',
      notificationsEnabled: true,
      defaultReminderMinutes: 15,
    );
  }

  SettingsState copyWith({
    bool? isDarkMode,
    String? language,
    bool? notificationsEnabled,
    int? defaultReminderMinutes,
  }) {
    return SettingsState(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      language: language ?? this.language,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      defaultReminderMinutes:
          defaultReminderMinutes ?? this.defaultReminderMinutes,
    );
  }

  @override
  List<Object?> get props => [
    isDarkMode,
    language,
    notificationsEnabled,
    defaultReminderMinutes,
  ];
}
