import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/auth/auth_cubit.dart';
import '../../logic/auth/auth_state.dart';
import '../../data/services/preferences_service.dart';
import '../screens/login_screen.dart';
import '../screens/onboarding_screen.dart';
import 'app_shell.dart';

class AuthWrapper extends StatefulWidget {
  final PreferencesService preferencesService;

  const AuthWrapper({super.key, required this.preferencesService});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  late bool _showOnboarding;

  @override
  void initState() {
    super.initState();
    _showOnboarding = !widget.preferencesService.onboardingComplete;
  }

  void _completeOnboarding() async {
    await widget.preferencesService.setOnboardingComplete(true);
    setState(() => _showOnboarding = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_showOnboarding) {
      return OnboardingScreen(onComplete: _completeOnboarding);
    }

    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        switch (state.status) {
          case AuthStatus.initial:
          case AuthStatus.loading:
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation(Color(0xFFD4A843)),
                ),
              ),
            );
          case AuthStatus.authenticated:
            return const AppShell();
          case AuthStatus.unauthenticated:
          case AuthStatus.error:
          case AuthStatus.registered:
          case AuthStatus.otpSent:
          case AuthStatus.forgotPasswordSuccess:
            return const LoginScreen();
        }
      },
    );
  }
}
