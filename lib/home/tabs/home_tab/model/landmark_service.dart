
import 'package:athaar_app/home/tabs/home_tab/model/landmark_model.dart';
import 'package:dio/dio.dart';

class LandmarkService {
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

  // Get all landmarks
  static Future<List<LandmarkModel>> getLandmarks() async {
    try {
      final response = await _dio.get('/landmarks');

      final List landmarksJson = response.data['landmarks'];

      return landmarksJson
          .map((landmark) => LandmarkModel.fromJson(landmark))
          .toList();
    } catch (e) {
      throw Exception('Failed to load landmarks: $e');
    }
  }

  // Get only featured landmarks
  static Future<List<LandmarkModel>> getHomeFeaturedLandmarks() async {
    final allLandmarks = await getLandmarks();

    return allLandmarks
        .where((landmark) => landmark.isFeatured)
        .toList();
  }

  // Get landmark details
  static Future<LandmarkModel> getLandmarkDetails(int landmarkId) async {
    try {
      final response = await _dio.get('/landmarks/$landmarkId');

      final data = response.data;

      return LandmarkModel.fromJson(
        data is Map<String, dynamic> && data.containsKey('landmark')
            ? data['landmark']
            : data,
      );
    } catch (e) {
      throw Exception('Failed to load landmark details: $e');
    }
  }
}
