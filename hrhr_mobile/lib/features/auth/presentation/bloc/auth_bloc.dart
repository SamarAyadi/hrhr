import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/auth_user_model.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../core/utils/app_exception.dart';

// ── Events ────────────────────────────────────────────────────────────────────

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class LoginRequested extends AuthEvent {
  const LoginRequested({required this.email, required this.password});
  final String email;
  final String password;
  @override
  List<Object?> get props => [email, password];
}

class RegisterRequested extends AuthEvent {
  const RegisterRequested({
    required this.fullName,
    required this.email,
    required this.password,
    this.role = 'employee',
  });
  final String fullName;
  final String email;
  final String password;
  final String role;
  @override
  List<Object?> get props => [fullName, email, password, role];
}

/// Dispatched on app startup (or when returning to the app) to verify
/// the stored token is still valid and restore the session.
class GetCurrentUserRequested extends AuthEvent {
  const GetCurrentUserRequested();
}

class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}

class ForgotPasswordRequested extends AuthEvent {
  const ForgotPasswordRequested({required this.email});
  final String email;
  @override
  List<Object?> get props => [email];
}

class OtpVerifyRequested extends AuthEvent {
  const OtpVerifyRequested({required this.email, required this.otp});
  final String email;
  final String otp;
  @override
  List<Object?> get props => [email, otp];
}

class ResendOtpRequested extends AuthEvent {
  const ResendOtpRequested({required this.email});
  final String email;
  @override
  List<Object?> get props => [email];
}

// ── States ────────────────────────────────────────────────────────────────────

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

/// Startup state before session restoration completes.
class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

/// User is authenticated. Carries enough user data for the UI.
class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({
    required this.userId,
    required this.role,
    required this.fullName,
    this.email,
    this.avatar,
  });
  final String userId;
  final String role;
  final String fullName;
  final String? email;
  final String? avatar;

  @override
  List<Object?> get props => [userId, role, fullName, email, avatar];
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthOtpSent extends AuthState {
  const AuthOtpSent({required this.email});
  final String email;
  @override
  List<Object?> get props => [email];
}

/// A transient failure state. The screen shows a SnackBar and the state
/// should not persist — screens reset to the previous stable state after
/// showing the error.
class AuthError extends AuthState {
  const AuthError({required this.message});
  final String message;
  @override
  List<Object?> get props => [message];
}

// ── BLoC ──────────────────────────────────────────────────────────────────────

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({AuthRepository? repository})
      : _repository = repository ?? AuthRepositoryImpl(),
        super(const AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
    on<RegisterRequested>(_onRegisterRequested);
    on<GetCurrentUserRequested>(_onGetCurrentUserRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<ForgotPasswordRequested>(_onForgotPasswordRequested);
    on<OtpVerifyRequested>(_onOtpVerifyRequested);
    on<ResendOtpRequested>(_onResendOtpRequested);
  }

  final AuthRepository _repository;

  // ── Helpers ───────────────────────────────────────────────────────────

  AuthAuthenticated _authenticated(AuthUserModel user) {
    return AuthAuthenticated(
      userId: user.id,
      role: user.role,
      fullName: user.fullName,
      email: user.email,
      avatar: user.avatar,
    );
  }

  // ── Login ─────────────────────────────────────────────────────────────

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await _repository.login(
        email: event.email,
        password: event.password,
      );
      emit(_authenticated(user));
    } on AppException catch (e) {
      emit(AuthError(message: e.message));
    } catch (_) {
      emit(const AuthError(
          message: 'Something went wrong. Please try again.'));
    }
  }

  // ── Register ──────────────────────────────────────────────────────────

  Future<void> _onRegisterRequested(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await _repository.register(
        fullName: event.fullName,
        email: event.email,
        password: event.password,
        role: event.role,
      );
      emit(_authenticated(user));
    } on AppException catch (e) {
      emit(AuthError(message: e.message));
    } catch (_) {
      emit(const AuthError(
          message: 'Something went wrong. Please try again.'));
    }
  }

  // ── Get current user (startup session restore) ────────────────────────

  Future<void> _onGetCurrentUserRequested(
    GetCurrentUserRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await _repository.getMe();
      emit(_authenticated(user));
    } on AppException {
      // Token is invalid or expired — clear session and force re-login
      await _repository.logout();
      emit(const AuthUnauthenticated());
    } catch (_) {
      await _repository.logout();
      emit(const AuthUnauthenticated());
    }
  }

  // ── Logout ────────────────────────────────────────────────────────────

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _repository.logout();
    emit(const AuthUnauthenticated());
  }

  // ── Forgot password (stub — Phase 4+) ────────────────────────────────

  Future<void> _onForgotPasswordRequested(
    ForgotPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _repository.forgotPassword(email: event.email);
      emit(AuthOtpSent(email: event.email));
    } on AppException catch (e) {
      emit(AuthError(message: e.message));
    } catch (_) {
      emit(const AuthError(message: 'Something went wrong.'));
    }
  }

  // ── OTP verify (stub — Phase 4+) ──────────────────────────────────────

  Future<void> _onOtpVerifyRequested(
    OtpVerifyRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _repository.verifyOtp(email: event.email, otp: event.otp);
      emit(const AuthUnauthenticated()); // placeholder — replace with reset flow
    } on AppException catch (e) {
      emit(AuthError(message: e.message));
    } catch (_) {
      emit(const AuthError(message: 'Something went wrong.'));
    }
  }

  // ── Resend OTP (stub — Phase 4+) ──────────────────────────────────────

  Future<void> _onResendOtpRequested(
    ResendOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _repository.resendOtp(email: event.email);
      emit(AuthOtpSent(email: event.email));
    } on AppException catch (e) {
      emit(AuthError(message: e.message));
    } catch (_) {
      emit(const AuthError(message: 'Something went wrong.'));
    }
  }
}
