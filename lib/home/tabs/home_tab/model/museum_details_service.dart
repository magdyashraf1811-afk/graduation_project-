
import 'package:dio/dio.dart';

import 'museum_details_model.dart';

class MuseumDetailsService {
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://dodge-bouncy-dominion.ngrok-free.dev/api',
      headers: {
        'ngrok-skip-browser-warning': 'true',
      },
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );

  static Future<MuseumDetailsModel> getMuseumDetails(
      int museumId,
      ) async {
    try {
      final response = await _dio.get('/museums/$museumId');

      return MuseumDetailsModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to load museum details: $e');
    }
  }
}
