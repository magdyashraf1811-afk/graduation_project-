import 'dart:convert';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'api_exception.dart';
import 'api_format.dart';
import 'auth_service.dart';

class BookingsService {
  /// بترجّع الأوقات اللي مقفولة بصيغة السيرفر (مثلاً {'09:00'})
  static Future<Set<String>> getUnavailableTimes({
    required int museumId,
    required DateTime date,
    required String tourType,
  }) async {
    final token = await AuthService.instance.ensureToken();
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/bookings/availability')
        .replace(queryParameters: {
      'museumId': '$museumId',
      'date': toApiDate(date),
      'tourType': tourType,
    });
    final res = await http.get(uri, headers: ApiConfig.headers(token: token));
    debugPrint('URL: $uri');
    debugPrint('STATUS: ${res.statusCode}');
    debugPrint('BODY: ${res.body}');
    final data = jsonDecode(res.body);
    if (res.statusCode != 200) {
      throw ApiException(_msg(data), statusCode: res.statusCode);
    }
    final times = (data['times'] as List?) ?? [];
    return times
        .where((t) => t['available'] == false)
        .map<String>((t) => t['time'].toString())
        .toSet();
  }

  /// بتحجز وبترجّع قيمة الـ qrCode من السيرفر
  static Future<String> createBooking({
    required int museumId,
    required DateTime date,
    required String uiTime, // '01:00 PM'
    required String tourType,
    required bool isEgyptian,
    required bool isStudent,
    required String tourLanguage,
  }) async {
    final token = await AuthService.instance.ensureToken();
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/api/bookings'),
      headers: ApiConfig.headers(token: token),
      body: jsonEncode({
        'museumId': museumId,
        'visitDate': toApiDate(date),
        'time': toApiTime(uiTime),
        'tourType': tourType,
        'nationality': isEgyptian ? 'egyptian' : 'foreigner',
        'isStudent': isStudent,
        'tourLanguage': tourLanguage,
      }),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 409) throw SlotFullException(_msg(data));
    if (res.statusCode != 201) {
      throw ApiException(_msg(data), statusCode: res.statusCode);
    }
    final booking = (data['booking'] ?? data) as Map;
    final qr = booking['qrCode'] ?? data['qrCode'];
    if (qr == null) throw ApiException('Server did not return a QR code');
    return qr.toString();
  }

  static String _msg(dynamic data) =>
      (data is Map ? data['message'] : null)?.toString() ?? 'Something went wrong';
}