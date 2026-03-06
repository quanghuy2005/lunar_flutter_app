import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'data/services/preferences_service.dart';
import 'logic/settings/settings_cubit.dart';
import 'logic/settings/settings_state.dart';
import 'ui/theme/app_theme.dart';
import 'ui/navigation/auth_wrapper.dart';

class LunarProApp extends StatelessWidget {
  final PreferencesService preferencesService;

  const LunarProApp({super.key, required this.preferencesService});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, settingsState) {
        return MaterialApp(
          title: 'Lunar Pro Manager',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: settingsState.isDarkMode
              ? ThemeMode.dark
              : ThemeMode.light,
          home: AuthWrapper(preferencesService: preferencesService),
        );
      },
    );
  }
}
