import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/email_service.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthService _authService;
  String? _pendingOtp;
  String? _pendingEmail;

  AuthCubit({required AuthService authService})
    : _authService = authService,
      super(const AuthState.initial());

  Future<void> checkAuth() async {
    emit(const AuthState.loading());
    final user = await _authService.getCurrentUser();
    if (user != null) {
      emit(AuthState.authenticated(user));
    } else {
      emit(const AuthState.unauthenticated());
    }
  }

  Future<void> login({required String email, required String password}) async {
    emit(const AuthState.loading());
    final result = await _authService.login(email: email, password: password);
    if (result.success && result.user != null) {
      emit(AuthState.authenticated(result.user!));
    } else {
      emit(AuthState.error(result.error ?? 'Đăng nhập thất bại'));
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    emit(const AuthState.loading());
    final result = await _authService.register(
      name: name,
      email: email,
      password: password,
    );
    if (result.success) {
      await _authService.logout();
      emit(const AuthState.registered());
    } else {
      emit(AuthState.error(result.error ?? 'Đăng ký thất bại'));
    }
  }

  Future<void> sendOtp({required String email}) async {
    emit(const AuthState.loading());

    final exists = await _authService.checkEmailExists(email: email);
    if (!exists) {
      emit(const AuthState.error('Email không tồn tại trong hệ thống'));
      return;
    }

    _pendingOtp = _authService.generateOtp();
    _pendingEmail = email;

    final sent = await EmailService.sendOtpEmail(
      toEmail: email,
      otpCode: _pendingOtp!,
    );

    if (sent) {
      emit(AuthState.otpSent(email));
    } else {
      _pendingOtp = null;
      _pendingEmail = null;
      emit(const AuthState.error('Không thể gửi email. Vui lòng thử lại.'));
    }
  }

  Future<void> verifyOtpAndResetPassword({
    required String otp,
    required String newPassword,
  }) async {
    emit(const AuthState.loading());

    if (_pendingOtp == null || _pendingEmail == null) {
      emit(const AuthState.error('Phiên đã hết hạn. Vui lòng thử lại.'));
      return;
    }

    if (otp != _pendingOtp) {
      emit(const AuthState.error('Mã OTP không chính xác'));
      return;
    }

    final result = await _authService.resetPasswordWithNew(
      email: _pendingEmail!,
      newPassword: newPassword,
    );

    _pendingOtp = null;
    _pendingEmail = null;

    if (result.success) {
      emit(const AuthState.forgotPasswordSuccess('Đổi mật khẩu thành công!'));
    } else {
      emit(AuthState.error(result.error ?? 'Lỗi đặt lại mật khẩu'));
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    emit(const AuthState.unauthenticated());
  }
}
