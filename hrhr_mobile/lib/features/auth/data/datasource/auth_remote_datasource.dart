import 'package:dio/dio.dart';
import '../../../../core/constants/api_config.dart';
import '../../../../core/networking/dio_client.dart';
import '../models/auth_response_model.dart';
import '../models/auth_user_model.dart';

/// Handles all raw HTTP calls for the auth feature.
///
/// Returns parsed models on success.
/// Throws [DioException] on any network / HTTP error — callers convert
/// these to [AppException] via [AppException.fromDioException].
class AuthRemoteDatasource {
  AuthRemoteDatasource({DioClient? client})
      : _dio = (client ?? DioClient()).dio;

  final Dio _dio;

  // ── Register ─────────────────────────────────────────────────────────

  /// POST /auth/register
  /// Backend accepts: { fullName, email, password, role }
  /// Returns: { token, user }
  Future<AuthResponseModel> register({
    required String fullName,
    required String email,
    required String password,
    String role = 'employee',
  }) async {
    final response = await _dio.post(
      ApiConfig.register,
      data: {
        'fullName': fullName,
        'email': email,
        'password': password,
        'role': role,
      },
    );
    return AuthResponseModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }

  // ── Login ─────────────────────────────────────────────────────────────

  /// POST /auth/login
  /// Backend accepts: { email, password }
  /// Returns: { token, user }
  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post(
      ApiConfig.login,
      data: {'email': email, 'password': password},
    );
    return AuthResponseModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }

  // ── Get current user ──────────────────────────────────────────────────

  /// GET /auth/me  (protected — requires Bearer token)
  /// Returns: user object
  Future<AuthUserModel> getMe() async {
    final response = await _dio.get(ApiConfig.getMe);
    return AuthUserModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }

  // ── Future endpoints (stubs, not connected yet) ───────────────────────

  Future<void> forgotPassword({required String email}) async {
    await _dio.post('/auth/forgot-password', data: {'email': email});
  }

  Future<void> verifyOtp({
    required String email,
    required String otp,
  }) async {
    await _dio.post('/auth/verify-otp', data: {'email': email, 'otp': otp});
  }

  Future<void> resendOtp({required String email}) async {
    await _dio.post('/auth/resend-otp', data: {'email': email});
  }
}
