import 'package:equatable/equatable.dart';
import '../../data/services/auth_service.dart';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  registered,
  otpSent,
  forgotPasswordSuccess,
  error,
}

class AuthState extends Equatable {
  final AuthStatus status;
  final UserModel? user;
  final String? errorMessage;
  final String? successMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
    this.successMessage,
  });

  const AuthState.initial() : this(status: AuthStatus.initial);

  const AuthState.loading() : this(status: AuthStatus.loading);

  const AuthState.authenticated(UserModel user)
    : this(status: AuthStatus.authenticated, user: user);

  const AuthState.unauthenticated() : this(status: AuthStatus.unauthenticated);

  const AuthState.registered() : this(status: AuthStatus.registered);

  const AuthState.otpSent(String email)
    : this(status: AuthStatus.otpSent, successMessage: email);

  const AuthState.forgotPasswordSuccess(String message)
    : this(status: AuthStatus.forgotPasswordSuccess, successMessage: message);

  const AuthState.error(String message)
    : this(status: AuthStatus.error, errorMessage: message);

  @override
  List<Object?> get props => [status, user, errorMessage, successMessage];
}
