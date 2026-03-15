import 'dart:io';
import 'package:dio/dio.dart';
import '../../core/constants/api_endpoints.dart';

/// خدمة الاتصال بالخادم
class ApiService {
  late final Dio _dio;
  String? _authToken;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 60),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (_authToken != null) {
            options.headers['Authorization'] = 'Bearer $_authToken';
          }
          return handler.next(options);
        },
        onError: (error, handler) {
          // يمكن إضافة منطق إعادة المحاولة هنا
          return handler.next(error);
        },
      ),
    );
  }

  void setAuthToken(String token) {
    _authToken = token;
  }

  void clearAuthToken() {
    _authToken = null;
  }

  // ======== المصادقة ========

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _dio.post(
      ApiEndpoints.login,
      data: {'email': email, 'password': password},
    );
    return response.data;
  }

  // ======== الإعلانات ========

  Future<List<Map<String, dynamic>>> getAds() async {
    final response = await _dio.get(ApiEndpoints.ads);
    return List<Map<String, dynamic>>.from(response.data);
  }

  Future<Map<String, dynamic>> createAd({
    required File imageFile,
    required String prompt,
    required String adType,
  }) async {
    final formData = FormData.fromMap({
      'image': await MultipartFile.fromFile(
        imageFile.path,
        filename: imageFile.path.split('/').last,
      ),
      'prompt': prompt,
      'ad_type': adType,
    });

    final response = await _dio.post(
      ApiEndpoints.createAd,
      data: formData,
      options: Options(
        headers: {'Content-Type': 'multipart/form-data'},
      ),
    );
    return response.data;
  }

  Future<Map<String, dynamic>> removeBackground(File imageFile) async {
    final formData = FormData.fromMap({
      'image': await MultipartFile.fromFile(
        imageFile.path,
        filename: imageFile.path.split('/').last,
      ),
    });

    final response = await _dio.post(
      ApiEndpoints.removeBackground,
      data: formData,
      options: Options(
        headers: {'Content-Type': 'multipart/form-data'},
      ),
    );
    return response.data;
  }

  // ======== العمال ========

  Future<List<Map<String, dynamic>>> getWorkers() async {
    final response = await _dio.get(ApiEndpoints.workers);
    return List<Map<String, dynamic>>.from(response.data);
  }

  Future<Map<String, dynamic>> addWorker({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.addWorker,
      data: {'name': name, 'email': email, 'password': password},
    );
    return response.data;
  }

  Future<void> deleteWorker(String workerId) async {
    await _dio.delete('${ApiEndpoints.deleteWorker}/$workerId');
  }

  // ======== سجل النشاط ========

  Future<List<Map<String, dynamic>>> getActivityLog() async {
    final response = await _dio.get(ApiEndpoints.activityLog);
    return List<Map<String, dynamic>>.from(response.data);
  }
}
