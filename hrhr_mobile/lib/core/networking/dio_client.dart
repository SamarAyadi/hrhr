import 'package:dio/dio.dart';
import '../constants/api_config.dart';

/// Singleton Dio HTTP client pre-configured for the HRHR API.
///
/// Inject this via a service locator (get_it) or pass it down
/// to repository constructors.
class DioClient {
  DioClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        sendTimeout: ApiConfig.sendTimeout,
        headers: {
          'Content-Type': ApiConfig.contentType,
          'Accept': ApiConfig.contentType,
        },
      ),
    );

    _dio.interceptors.addAll([
      _AuthInterceptor(),
      // requestBody and responseBody are intentionally false:
      // logging binary multipart bodies (video uploads) floods the console
      // and can cause out-of-memory conditions on low-RAM Android devices.
      // Method, URL, status code, and headers are still logged.
      LogInterceptor(
        requestBody: false,
        responseBody: false,
        logPrint: (log) => debugPrint(log.toString()),
      ),
    ]);
  }

  static final DioClient _instance = DioClient._internal();
  factory DioClient() => _instance;

  late final Dio _dio;

  Dio get dio => _dio;

  /// Attach / refresh the bearer token after login.
  void setAuthToken(String token) {
    _dio.options.headers[ApiConfig.authorizationHeader] =
        '${ApiConfig.bearerPrefix} $token';
  }

  /// Remove the bearer token on logout.
  void clearAuthToken() {
    _dio.options.headers.remove(ApiConfig.authorizationHeader);
  }
}

/// Interceptor that reads the stored token from headers and handles 401s.
class _AuthInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      // TODO(Phase 2): refresh token or redirect to login
    }
    handler.next(err);
  }
}

// Avoids importing dart:developer just for logging.
void debugPrint(String message) {
  // ignore: avoid_print
  print(message);
}
