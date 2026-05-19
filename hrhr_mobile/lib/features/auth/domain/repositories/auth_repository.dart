import '../../data/models/auth_user_model.dart';

/// Abstract contract for the auth repository.
/// Implementations live in `data/repositories/`.
abstract class AuthRepository {
  /// Authenticates with email + password.
  /// Persists the token and returns the user on success.
  Future<AuthUserModel> login({
    required String email,
    required String password,
  });

  /// Registers a new account with the given credentials.
  /// Persists the token and returns the user on success.
  /// [role] defaults to 'employee'.
  ///
  /// NOTE: step-2 fields (phone, jobTitle, etc.) are NOT sent here.
  /// They should later be sent to the employee profile update endpoint:
  /// PATCH /employees/me/profile  (TODO Phase 4+)
  Future<AuthUserModel> register({
    required String fullName,
    required String email,
    required String password,
    String role = 'employee',
  });

  /// Fetches the current authenticated user from the server.
  /// Used on app startup to verify the stored token is still valid.
  Future<AuthUserModel> getMe();

  /// Clears the stored token and session data.
  /// JWT strategy — no server-side logout call needed.
  Future<void> logout();

  // ── Future methods (stubs) ─────────────────────────────────────────────

  Future<void> forgotPassword({required String email});
  Future<void> verifyOtp({required String email, required String otp});
  Future<void> resendOtp({required String email});
}
