import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'api_exception.dart';

/// كود التحقق (OTP) من 4 أرقام، بيتبعت على الإيميل من السيرفر.
///
/// بيستخدم:
///  - POST /api/auth/send-otp   : بيبعت الكود بالإيميل (صالح 5 دقايق)
///  - POST /api/auth/verify-otp : بيتأكد من الكود
class OtpService {
  OtpService._();
  static final OtpService instance = OtpService._();

  /// بتبعت كود جديد للإيميل. لو السيرفر رفض بترمي ApiException برسالته.
  Future<void> sendCode(String email) async {
    final res = await http
        .post(
      Uri.parse('${ApiConfig.baseUrl}/api/auth/send-otp'),
      headers: ApiConfig.headers(),
      body: jsonEncode({'email': email}),
    )
        .timeout(const Duration(seconds: 25));
    debugPrint('SEND-OTP STATUS: ${res.statusCode}');
    debugPrint('SEND-OTP BODY: ${_short(res.body)}');
    _throwIfFailed(res, 'Could not send the verification code');
  }

  /// بتتأكد من الكود عند السيرفر. لو غلط/منتهي بترمي ApiException.
  Future<void> verify(String email, String code) async {
    final res = await http
        .post(
      Uri.parse('${ApiConfig.baseUrl}/api/auth/verify-otp'),
      headers: ApiConfig.headers(),
      body: jsonEncode({'email': email, 'code': code}),
    )
        .timeout(const Duration(seconds: 25));
    debugPrint('VERIFY-OTP STATUS: ${res.statusCode}');
    debugPrint('VERIFY-OTP BODY: ${_short(res.body)}');
    _throwIfFailed(res, 'Incorrect or expired code');
  }

  void _throwIfFailed(http.Response res, String fallback) {
    if (res.statusCode >= 200 && res.statusCode < 300) return;
    String message = fallback;
    try {
      final data = jsonDecode(res.body);
      if (data is Map && data['message'] != null) {
        message = data['message'].toString();
        // الكود غلط: السيرفر بيقول فاضل كام محاولة (3 محاولات بس)
        final left = data['attemptsLeft'];
        if (left is num) {
          message = '$message ($left ${left == 1 ? 'attempt' : 'attempts'} left)';
        }
      }
    } catch (_) {}
    throw ApiException(message, statusCode: res.statusCode);
  }

  String _short(String s) => s.substring(0, s.length.clamp(0, 300));
}