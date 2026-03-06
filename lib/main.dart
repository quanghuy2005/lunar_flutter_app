import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'data/repositories/event_repository.dart';
import 'data/services/preferences_service.dart';
import 'data/services/notification_service.dart';
import 'data/services/auth_service.dart';
import 'logic/event/event_bloc.dart';
import 'logic/calendar/calendar_cubit.dart';
import 'logic/settings/settings_cubit.dart';
import 'logic/auth/auth_cubit.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await initializeDateFormatting('vi', null);
  await initializeDateFormatting('en', null);

  final preferencesService = await PreferencesService.init();
  final eventRepository = EventRepository();
  final authService = AuthService();

  final notificationService = NotificationService();
  await notificationService.init();
  await notificationService.requestPermission();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AuthCubit(authService: authService)..checkAuth(),
        ),
        BlocProvider(
          create: (_) => EventBloc(
            repository: eventRepository,
            notificationService: notificationService,
          ),
        ),
        BlocProvider(create: (_) => CalendarCubit()),
        BlocProvider(
          create: (_) => SettingsCubit(preferencesService: preferencesService),
        ),
      ],
      child: LunarProApp(preferencesService: preferencesService),
    ),
  );
}
