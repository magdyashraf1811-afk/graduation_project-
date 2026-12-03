
import 'package:athaar_app/home/tabs/home_tab/model/museum_details_model.dart';
import 'package:athaar_app/home/tabs/home_tab/model/museum_model.dart';
import 'package:dio/dio.dart';

class MuseumService {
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

  // Get all museums
  static Future<List<MuseumModel>> getMuseums() async {
    try {
      final response = await _dio.get('/home');

      final List museumsJson = response.data['museums'];

      return museumsJson
          .map((museum) => MuseumModel.fromJson(museum))
          .toList();
    } catch (e) {
      throw Exception('Failed to load museums: $e');
    }
  }

  // Get only the 3 featured museums
  static Future<List<MuseumModel>> getHomeFeaturedMuseums() async {
    final allMuseums = await getMuseums();

    const requiredIds = [1, 10, 7];

    return allMuseums
        .where((museum) => requiredIds.contains(museum.id))
        .toList()
      ..sort(
            (a, b) => requiredIds
            .indexOf(a.id)
            .compareTo(requiredIds.indexOf(b.id)),
      );
  }

  // Get museum details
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
