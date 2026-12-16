import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:athaar_app/home/tabs/tickets_tab/models/booking_draft.dart';

import 'api_config.dart';
import 'api_exception.dart';
import 'auth_service.dart';

/// نتيجة الحجز من السيرفر
class BookingResult {
  final int? id;
  final String? qrCode;
  final String? qrUrl;
  const BookingResult({this.id, this.qrCode, this.qrUrl});
}

/// POST /api/bookings بالشكل الجديد (visitors + paymentMethod + contact)
class BookingApi {
  static Future<BookingResult> create(BookingDraft d) async {
    var token = await AuthService.instance.ensureToken();
    var res = await _post(d, token);

    // التوكن منتهي/مرفوض (401 أو 403): نسجّل دخول من جديد ونحاول مرة تانية
    if (res.statusCode == 401 || res.statusCode == 403) {
      await AuthService.instance.invalidateToken();
      token = await AuthService.instance.ensureToken();
      res = await _post(d, token);
    }

    debugPrint('BOOKING STATUS: ${res.statusCode}');
    debugPrint(
        'BOOKING BODY: ${res.body.substring(0, res.body.length.clamp(0, 400))}');

    Object? body;
    try {
      body = jsonDecode(res.body);
    } catch (_) {}

    if (res.statusCode != 201 && res.statusCode != 200) {
      final message = (body is Map ? body['message'] : null)?.toString() ??
          'Booking failed';
      // 409 = الوقت اتملى
      throw ApiException(message, statusCode: res.statusCode);
    }

    final map = body is Map ? body.cast<String, dynamic>() : <String, dynamic>{};
    final booking = (map['booking'] as Map?)?.cast<String, dynamic>() ?? {};
    return BookingResult(
      id: (booking['id'] as num?)?.toInt(),
      qrCode: (map['qrCode'] ?? booking['qrCode'])?.toString(),
      qrUrl: (map['qrUrl'] ?? booking['qrUrl'])?.toString(),
    );
  }

  static Future<http.Response> _post(BookingDraft d, String token) {
    final body = <String, dynamic>{
      'museumId': d.museumId,
      'visitDate': d.visitDate,
      'time': d.timeCode,
      'tourType': d.tourType,
      'nationality': d.category.apiCode,
      if (d.languageCode != null) 'tourLanguage': d.languageCode,
      'visitors': {
        'adult': d.adults,
        'child': d.children,
        'student': d.students,
      },
      'paymentMethod': d.paymentCode,
      'contact': {
        'name': d.fullName,
        'phone': d.phone,
        'email': d.email,
        'nationality': d.nationalityLabel,
      },
    };
    return http
        .post(
      Uri.parse('${ApiConfig.baseUrl}/api/bookings'),
      headers: ApiConfig.headers(token: token),
      body: jsonEncode(body),
    )
        .timeout(const Duration(seconds: 25));
  }
}