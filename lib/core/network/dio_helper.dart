import 'package:dio/dio.dart';

class DioHelper {
  static late Dio dio;

  static void init() {
    dio = Dio(
      BaseOptions(
        baseUrl: 'http://192.168.1.3:8000', // العنوان المحلي مع الـ adb reverse
        receiveDataWhenStatusError: true,
        headers: {'Content-Type': 'application/json'},
      ),
    );
  }

  static Future<Response> postData({
    required String url,
    required dynamic data, // تم التعديل لتقبل Map أو FormData
    Map<String, dynamic>? query,
    String? token,
  }) async {
    dio.options.headers = {
      'Authorization': token != null ? 'Bearer $token' : '',
    };
    return await dio.post(url, data: data, queryParameters: query);
  }
}
