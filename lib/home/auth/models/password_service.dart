
import 'package:dio/dio.dart';

class PasswordApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? field;
  final int? retryAfter;
  final int? attemptsLeft;

  PasswordApiException({
    required this.message,
    this.statusCode,
    this.field,
    this.retryAfter,
    this.attemptsLeft,
  });

  @override
  String toString() => message;
}

class PasswordService {
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://dodge-bouncy-dominion.ngrok-free.dev',
      headers: {
        'ngrok-skip-browser-warning': 'true',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );

  static PasswordApiException _handleError(DioException error) {
    final data = error.response?.data;

    if (data is Map) {
      return PasswordApiException(
        message: data['message']?.toString() ??
            'Something went wrong. Please try again.',
        statusCode: error.response?.statusCode,
        field: data['field']?.toString(),
        retryAfter: data['retryAfter'] is num
            ? (data['retryAfter'] as num).toInt()
            : null,
        attemptsLeft: data['attemptsLeft'] is num
            ? (data['attemptsLeft'] as num).toInt()
            : null,
      );
    }

    return PasswordApiException(
      message: 'Unable to connect to the server. Check your internet.',
      statusCode: error.response?.statusCode,
    );
  }

  // STEP 1: Send OTP

  static Future<Map<String, dynamic>> sendOtp({
    required String email,
  }) async {
    try {
      final response = await _dio.post(
        '/api/auth/send-otp',
        data: {
          'email': email.trim().toLowerCase(),
        },
      );

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // STEP 2: Verify OTP

  static Future<Map<String, dynamic>> verifyOtp({
    required String email,
    required String code,
  }) async {
    try {
      final response = await _dio.post(
        '/api/auth/verify-otp',
        data: {
          'email': email.trim().toLowerCase(),
          'code': code,
        },
      );

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // STEP 3: Reset Password

  static Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String resetToken,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      final response = await _dio.post(
        '/api/auth/reset-password',
        data: {
          'email': email.trim().toLowerCase(),
          'resetToken': resetToken,
          'password': password,
          'confirmPassword': confirmPassword,
        },
      );

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }
}
