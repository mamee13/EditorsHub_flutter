import 'package:dio/dio.dart';

class ApiError implements Exception {
  final String message;
  final int? statusCode;

  ApiError(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiService {
  static final ApiService _instance = ApiService._internal();

  factory ApiService() {
    return _instance;
  }

  ApiService._internal() {
    _initializeDio();
  }

  late Dio _dio;
  final List<String> _errorLog = [];
  String? _token;

  List<String> get errorLog => List.unmodifiable(_errorLog);

  void setToken(String? token) {
    _token = token;
    print("🔑 ApiService token set: ${token != null ? 'present' : 'null'}");
  }

  void _logError(String error) {
    _errorLog.add('${DateTime.now()}: $error');
    if (_errorLog.length > 10) {
      _errorLog.removeAt(0); // Keep only last 10 errors
    }
  }

  void _initializeDio() {
    // Use render.com URL directly for now
    const baseUrl = 'https://editorshub.onrender.com/api';
    print("🌐 API Base URL: $baseUrl");

    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        print("🌐 Making request to: ${options.method} ${options.path}");
        if (_token != null) {
          options.headers['Authorization'] = 'Bearer $_token';
          print("🔑 Added Authorization header");
        } else {
          print("⚠️ No token available for request");
        }
        print("📋 Headers: ${options.headers}");
        return handler.next(options);
      },
      onError: (error, handler) {
        String errorMessage = 'An unexpected error occurred';

        if (error.response != null) {
          final data = error.response!.data;
          if (data is Map && data.containsKey('message')) {
            errorMessage = data['message'];
          } else if (error.response!.statusCode == 401) {
            errorMessage = 'Invalid credentials';
          } else if (error.response!.statusCode == 404) {
            errorMessage = 'Resource not found';
          } else if (error.response!.statusCode == 500) {
            errorMessage = 'Server error. Please try again later.';
          }
        } else if (error.type == DioExceptionType.connectionTimeout) {
          errorMessage = 'Connection timeout. Please check your internet connection.';
        } else if (error.type == DioExceptionType.receiveTimeout) {
          errorMessage = 'Server took too long to respond.';
        } else if (error.type == DioExceptionType.connectionError) {
          errorMessage = 'Unable to connect to server. Please check your internet connection.';
        }

        _logError(errorMessage);
        throw ApiError(errorMessage, statusCode: error.response?.statusCode);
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
    print("📋 Jobs response data: ${response.data}");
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

  Future<List<dynamic>> getJobApplications(String jobId) async {
    final response = await _dio.get('/jobs/$jobId/applications');
    return response.data;
  }

  Future<Map<String, dynamic>> assignEditor(String jobId, String editorId) async {
    final response = await _dio.put('/jobs/$jobId/assign', data: {'editorId': editorId});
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