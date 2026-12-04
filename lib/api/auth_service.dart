import 'dart:convert';
import 'package:athaar_app/home/tabs/tickets_tab/models/dev_credentials.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'api_exception.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  String? _token;
  String? get token => _token;

  Future<void> login(String email, String password) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/auth/login');
    final res = await http.post(
      uri,
      headers: ApiConfig.headers(),
      body: jsonEncode({'email': email, 'password': password}),
    );
    debugPrint('LOGIN URL: $uri');
    debugPrint('LOGIN STATUS: ${res.statusCode}');
    debugPrint(
        'LOGIN BODY: ${res.body.substring(0, res.body.length.clamp(0, 300))}');
    final data = jsonDecode(res.body);
    if (res.statusCode != 200 || data['token'] == null) {
      throw ApiException(
        (data is Map ? data['message'] : null)?.toString() ?? 'Login failed',
        statusCode: res.statusCode,
      );
    }
    _token = data['token'] as String;
  }

  /// 201 = اتعمل الحساب، 409 = موجود قبل كده (الاتنين تمام)
  Future<void> register(String name, String email, String password) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/auth/register');
    final res = await http.post(
      uri,
      headers: ApiConfig.headers(),
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
    debugPrint('REGISTER STATUS: ${res.statusCode}');
    debugPrint(
        'REGISTER BODY: ${res.body.substring(0, res.body.length.clamp(0, 300))}');
    if (res.statusCode != 201 && res.statusCode != 409) {
      String message = 'Register failed';
      try {
        final data = jsonDecode(res.body);
        if (data is Map && data['message'] != null) {
          message = data['message'].toString();
        }
      } catch (_) {}
      throw ApiException(message, statusCode: res.statusCode);
    }
  }

  /// لو مفيش توكن لسه: login، ولو الحساب مش موجود (401) نسجّله ونحاول تاني.
  /// (للتجربة بس لحد ما يبقى فيه شاشة login/sign up حقيقية على الـ API)
  Future<String> ensureToken() async {
    if (_token == null) {
      try {
        await login(DevCredentials.email, DevCredentials.password);
      } on ApiException catch (e) {
        if (e.statusCode != 401) rethrow;
        await register('Magdy', DevCredentials.email, DevCredentials.password);
        await login(DevCredentials.email, DevCredentials.password);
      }
    }
    return _token!;
  }

  Future<void> loadSavedToken() async {}
}

