import 'dart:math';

import 'package:flutter/foundation.dart';

/// كود التحقق (OTP) من 4 أرقام.
///
/// ⚠️ مؤقت: لسه مفيش endpoint في السيرفر يبعت الإيميل، فالكود بيتولّد هنا
/// في التطبيق نفسه (ومبيتبعتش لإيميل حقيقي). في وضع الـ debug بيظهر
/// الكود في الـ Console وفي النافذة عشان تجربي.
///
/// لما الـ backend يجهّز: غيّري `sendCode` و `verify` عشان ينادوا الـ API.
class OtpService {
  OtpService._();
  static final OtpService instance = OtpService._();

  String? _code;
  String? _email;
  DateTime? _expiresAt;

  /// بتبعت كود جديد للإيميل
  Future<void> sendCode(String email) async {
    // TODO: استبدليها بـ POST للسيرفر لما يبقى موجود
    await Future<void>.delayed(const Duration(milliseconds: 600));
    _email = email;
    _code = (1000 + Random().nextInt(9000)).toString();
    _expiresAt = DateTime.now().add(const Duration(minutes: 10));
    debugPrint('DEV OTP for $email: $_code');
  }

  /// بتتأكد إن الكود صح ولسه صالح
  bool verify(String email, String input) {
    if (_code == null || _email != email) return false;
    if (_expiresAt == null || DateTime.now().isAfter(_expiresAt!)) return false;
    return input == _code;
  }

  /// الكود الظاهر في وضع الـ debug بس (لا يظهر في النسخة النهائية)
  String? get debugCode => kDebugMode ? _code : null;
}