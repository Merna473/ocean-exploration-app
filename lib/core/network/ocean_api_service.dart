import 'dart:io';

import 'package:dio/dio.dart';

import 'dio_helper.dart';

class OceanApiService {
  // 1. استرجاع بيانات الأعماق والبيئة الحقيقية
  Future getDepthExploration({
    required double latitude,
    required double longitude,
    required double depthMeters,
  }) async {
    try {
      final response = await DioHelper.dio.get(
        '/api/v1/map/depth-exploration',
        queryParameters: {
          'latitude': latitude,
          'longitude': longitude,
          'depth_meters': depthMeters,
        },
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to fetch depth data: $e');
    }
  }

  // 2. الماسح الذكي لتحليل الصور ورفعها للباك إند
  Future scanSeafloor({
    required String userId,
    required double depthMeters,
    required File imageFile,
  }) async {
    try {
      String fileName = imageFile.path.split('/').last;
      FormData formData = FormData.fromMap({
        'user_id': userId,
        'depth_meters': depthMeters,
        'file': await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
        ),
      });

      final response = await DioHelper.postData(
        url: '/api/v1/scan',
        data: formData,
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to scan seafloor: $e');
    }
  }
}
