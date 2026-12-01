import 'dart:io';
import 'package:dio/dio.dart';

class PlantApiService {
  final Dio dio = Dio();

  static const String baseUrl = 'http://127.0.0.1:5000';
  Future<Map<String, dynamic>> predictPlant(File image) async {
    try {
      String fileName = image.path.split('/').last;

      FormData formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(image.path, filename: fileName),
      });

      final response = await dio.post('$baseUrl/predict', data: formData);

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? e.message ?? 'Connection error');
    }
  }
}
