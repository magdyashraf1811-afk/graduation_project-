import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:athaar_app/home/tabs/tickets_tab/models/availability_info.dart';
import 'package:athaar_app/home/tabs/tickets_tab/models/ticket_type.dart';

import 'api_config.dart';
import 'api_exception.dart';
import 'api_format.dart';

/// نوع التذكرة بالشكل اللي السيرفر بيفهمه
String tourTypeToApi(TicketType type) {
  switch (type) {
    case TicketType.regular:
      return 'regular';
    case TicketType.robot:
      return 'robot';
    default:
      return 'self_guided';
  }
}

/// بيجيب المواعيد والأسعار واللغات والدول وطرق الدفع من السيرفر
class AvailabilityService {
  static Future<AvailabilityInfo> fetch({
    required int museumId,
    required DateTime date,
    required String tourType,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/bookings/availability')
        .replace(queryParameters: {
      'museumId': '$museumId',
      'date': toApiDate(date),
      'tourType': tourType,
    });

    final res = await http
        .get(uri, headers: ApiConfig.headers())
        .timeout(const Duration(seconds: 20));
    debugPrint('AVAILABILITY ${res.statusCode} $uri');

    Object? body;
    try {
      body = jsonDecode(res.body);
    } catch (_) {}

    if (res.statusCode != 200 || body is! Map) {
      final message =
          (body is Map ? body['message'] : null)?.toString() ??
              'Could not load available times';
      throw ApiException(message, statusCode: res.statusCode);
    }
    return AvailabilityInfo.fromJson(body.cast<String, dynamic>());
  }
}