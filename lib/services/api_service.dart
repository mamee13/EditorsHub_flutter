import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiService {
  late Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: dotenv.env['API_BASE_URL'] ?? 'http://localhost:5000/api',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        // Add auth token if available
        // This will be handled by individual methods
        return handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          // Handle unauthorized
        }
        return handler.next(error);
      },
    ));
  }

  // Auth endpoints
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _dio.post('/users/login', data: {
      'email': email,
      'password': password,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    final response = await _dio.post('/users/register', data: userData);
    return response.data;
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await _dio.get('/users/me');
    return response.data;
  }

  Future<Map<String, dynamic>> updateProfile(String userId, Map<String, dynamic> profileData) async {
    final response = await _dio.put('/users/$userId/profile', data: profileData);
    return response.data;
  }

  Future<Map<String, dynamic>> verifyEmail(String email, String code) async {
    final response = await _dio.post('/users/verify-email', data: {
      'email': email,
      'code': code,
    });
    return response.data;
  }

  // Job endpoints
  Future<List<dynamic>> getJobs({String? status}) async {
    final response = await _dio.get('/jobs', queryParameters: status != null ? {'status': status} : null);
    return response.data;
  }

  Future<Map<String, dynamic>> createJob(Map<String, dynamic> jobData) async {
    final response = await _dio.post('/jobs', data: jobData);
    return response.data;
  }

  Future<Map<String, dynamic>> getJob(String jobId) async {
    final response = await _dio.get('/jobs/$jobId');
    return response.data;
  }

  Future<Map<String, dynamic>> applyForJob(String jobId, String message) async {
    final response = await _dio.post('/jobs/$jobId/apply', data: {'message': message});
    return response.data;
  }

  // Message endpoints
  Future<List<dynamic>> getMessages(String jobId) async {
    final response = await _dio.get('/messages/$jobId');
    return response.data;
  }

  Future<Map<String, dynamic>> sendMessage(String jobId, String content, {List<String>? attachments}) async {
    final response = await _dio.post('/messages', data: {
      'jobId': jobId,
      'content': content,
      'attachments': attachments,
    });
    return response.data;
  }

  // Notification endpoints
  Future<List<dynamic>> getNotifications() async {
    final response = await _dio.get('/notifications');
    return response.data;
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    await _dio.put('/notifications/$notificationId/read');
  }
}