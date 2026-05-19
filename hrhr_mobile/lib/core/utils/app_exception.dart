import 'package:dio/dio.dart';

/// Normalises Dio errors + API envelope errors into a single type.
class AppException implements Exception {
  const AppException({required this.message, this.statusCode});

  final String message;
  final int? statusCode;

  factory AppException.fromDioException(DioException e) {
    final statusCode = e.response?.statusCode;
    final serverMessage = e.response?.data?['message'] as String?;

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return const AppException(
          message: 'Connection timed out. Check your internet and try again.',
        );
      case DioExceptionType.connectionError:
        return const AppException(
          message: 'No internet connection. Please try again.',
        );
      case DioExceptionType.badResponse:
        return AppException(
          message: serverMessage ?? _messageForStatus(statusCode),
          statusCode: statusCode,
        );
      default:
        return AppException(
          message: serverMessage ?? 'Something went wrong. Please try again.',
          statusCode: statusCode,
        );
    }
  }

  static String _messageForStatus(int? code) {
    switch (code) {
      case 400:
        return 'Invalid request. Please check your input.';
      case 401:
        return 'Session expired. Please sign in again.';
      case 403:
        return 'You do not have permission to do that.';
      case 404:
        return 'Resource not found.';
      case 409:
        return 'A conflict occurred. The record may already exist.';
      case 422:
        return 'Validation failed. Please check your input.';
      case 500:
        return 'Server error. Please try again later.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }

  @override
  String toString() => 'AppException($statusCode): $message';
}
