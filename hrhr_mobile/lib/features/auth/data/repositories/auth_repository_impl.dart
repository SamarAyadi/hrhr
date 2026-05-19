import 'package:dio/dio.dart';
import '../../../../core/networking/dio_client.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/utils/app_exception.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasource/auth_remote_datasource.dart';
import '../models/auth_user_model.dart';

/// Concrete implementation of [AuthRepository].
/// Wires the remote datasource with local storage.
///
/// All [DioException]s are converted to [AppException] here so that
/// the Bloc layer only ever catches [AppException].
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    AuthRemoteDatasource? datasource,
    StorageService? storage,
    DioClient? client,
  })  : _datasource = datasource ?? AuthRemoteDatasource(),
        _storage = storage ?? StorageService(),
        _client = client ?? DioClient();

  final AuthRemoteDatasource _datasource;
  final StorageService _storage;
  final DioClient _client;

  // ── Helper: persist session after login / register ────────────────────

  Future<void> _persistSession(String token, AuthUserModel user) async {
    _client.setAuthToken(token);
    await Future.wait([
      _storage.setAccessToken(token),
      _storage.setUserId(user.id),
      _storage.setUserRole(user.role),
      _storage.setUserJson(user.toJsonString()),
    ]);
  }

  // ── Login ─────────────────────────────────────────────────────────────

  @override
  Future<AuthUserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final model =
          await _datasource.login(email: email, password: password);
      await _persistSession(model.token, model.user);
      return model.user;
    } on DioException catch (e) {
      throw AppException.fromDioException(e);
    }
  }

  // ── Register ──────────────────────────────────────────────────────────

  @override
  Future<AuthUserModel> register({
    required String fullName,
    required String email,
    required String password,
    String role = 'employee',
  }) async {
    try {
      final model = await _datasource.register(
        fullName: fullName,
        email: email,
        password: password,
        role: role,
      );
      await _persistSession(model.token, model.user);
      return model.user;
    } on DioException catch (e) {
      throw AppException.fromDioException(e);
    }
  }

  // ── Get current user ──────────────────────────────────────────────────

  @override
  Future<AuthUserModel> getMe() async {
    try {
      final user = await _datasource.getMe();
      // Keep cached JSON in sync
      await _storage.setUserJson(user.toJsonString());
      return user;
    } on DioException catch (e) {
      throw AppException.fromDioException(e);
    }
  }

  // ── Logout ────────────────────────────────────────────────────────────

  /// JWT logout is client-side only — there is no server-side logout endpoint.
  @override
  Future<void> logout() async {
    _client.clearAuthToken();
    await _storage.clearSession();
  }

  // ── Stubs ─────────────────────────────────────────────────────────────

  @override
  Future<void> forgotPassword({required String email}) async {
    try {
      await _datasource.forgotPassword(email: email);
    } on DioException catch (e) {
      throw AppException.fromDioException(e);
    }
  }

  @override
  Future<void> verifyOtp({
    required String email,
    required String otp,
  }) async {
    try {
      await _datasource.verifyOtp(email: email, otp: otp);
    } on DioException catch (e) {
      throw AppException.fromDioException(e);
    }
  }

  @override
  Future<void> resendOtp({required String email}) async {
    try {
      await _datasource.resendOtp(email: email);
    } on DioException catch (e) {
      throw AppException.fromDioException(e);
    }
  }
}
