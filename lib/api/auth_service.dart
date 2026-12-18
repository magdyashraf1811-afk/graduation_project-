import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'api_config.dart';
import 'api_exception.dart';
import 'dev_credentials.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  // مفاتيح التخزين في الموبايل
  static const _tokenKey = 'auth_token';
  static const _savedAtKey = 'auth_token_saved_at';

  /// التوكن صالح 30 يوم من السيرفر، فبنعتبره منتهي بعد 29 يوم عشان نكون آمنين
  static const _maxAge = Duration(days: 29);

  String? _token;
  String? get token => _token;

  /// بتحمّل التوكن المحفوظ في الموبايل (بتتنادى في main قبل runApp)
  Future<void> loadSavedToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_tokenKey);
      final savedAtMs = prefs.getInt(_savedAtKey);
      if (saved == null || savedAtMs == null) return;

      final age = DateTime.now().difference(
        DateTime.fromMillisecondsSinceEpoch(savedAtMs),
      );
      if (age > _maxAge) {
        await _clearSaved(); // التوكن قديم، هنسجّل دخول من جديد
        return;
      }
      _token = saved;
    } catch (e) {
      debugPrint('Could not load saved token: $e');
    }
  }

  Future<void> _saveToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      await prefs.setInt(_savedAtKey, DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      debugPrint('Could not save token: $e');
    }
  }

  Future<void> _clearSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_savedAtKey);
    } catch (e) {
      debugPrint('Could not clear saved token: $e');
    }
  }

  /// تسجيل الخروج: بيمسح التوكن من الذاكرة ومن الموبايل
  Future<void> logout() async {
    _token = null;
    await _clearSaved();
  }

  /// لو السيرفر رد 401 على توكن محفوظ (منتهي/مرفوض) نادي دي
  /// وبعدها ensureToken هتسجّل دخول من جديد.
  Future<void> invalidateToken() => logout();

  Future<void> login(String email, String password) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/auth/login');
    debugPrint('LOGIN LEN: ${email.length} / ${password.length}');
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
    await _saveToken(_token!); // نحفظه عشان مانسجّلش دخول كل مرة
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

  /// لو في توكن محفوظ بيرجعه على طول. لو مفيش: login، ولو الحساب مش موجود
  /// (401) نسجّله ونحاول تاني.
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
