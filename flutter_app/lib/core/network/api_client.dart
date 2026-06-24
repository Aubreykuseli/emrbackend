import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/core/storage/secure_storage.dart';

class ApiClient {
  late final Dio _dio;
  final SecureStorage _secureStorage;

  ApiClient({required SecureStorage secureStorage}) : _secureStorage = secureStorage {
    _initializeDio();
  }

  void _initializeDio() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: AppConfig.apiTimeout,
        receiveTimeout: AppConfig.apiTimeout,
        sendTimeout: AppConfig.apiTimeout,
        contentType: 'application/json',
        responseType: ResponseType.json,
      ),
    );

    // Add interceptors
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _onRequest,
        onResponse: _onResponse,
        onError: _onError,
      ),
    );

    // Add logging interceptor in debug mode
    if (AppConfig.enableDebugLogging && kDebugMode) {
      _dio.interceptors.add(
        LoggingInterceptor(),
      );
    }
  }

  /// Request interceptor - adds authentication token
  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final token = await _secureStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    } catch (e) {
      if (kDebugMode) print('Error getting token: $e');
    }

    if (kDebugMode) {
      print('REQUEST: ${options.method} ${options.path}');
      print('Headers: ${options.headers}');
      if (options.data != null) {
        print('Body: ${options.data}');
      }
    }

    return handler.next(options);
  }

  /// Response interceptor - handles successful responses
  void _onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) {
    if (kDebugMode) {
      print('RESPONSE: ${response.statusCode} ${response.requestOptions.path}');
      print('Data: ${response.data}');
    }
    return handler.next(response);
  }

  /// Error interceptor - handles errors and exceptions
  Future<void> _onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    if (kDebugMode) {
      print('ERROR: ${error.type} - ${error.message}');
      print('Status Code: ${error.response?.statusCode}');
      print('Response: ${error.response?.data}');
    }

    final exception = _handleError(error);

    // Handle 401 Unauthorized - refresh token
    if (error.response?.statusCode == 401) {
      final refreshed = await _refreshToken();
      if (refreshed) {
        // Retry the request
        return handler.resolve(await _dio.request(
          error.requestOptions.path,
          data: error.requestOptions.data,
          queryParameters: error.requestOptions.queryParameters,
          options: Options(method: error.requestOptions.method),
        ));
      }
    }

    return handler.reject(
      DioException(
        requestOptions: error.requestOptions,
        error: exception,
        type: error.type,
        response: error.response,
      ),
    );
  }

  /// Refresh access token using refresh token
  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await _secureStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        return false;
      }

      final response = await _dio.post(
        Endpoints.refresh,
        data: {'refreshToken': refreshToken},
        options: Options(
          headers: {'Authorization': null},
        ),
      );

      if (response.statusCode == 200) {
        final newAccessToken = response.data['accessToken'] ?? response.data['access_token'];
        if (newAccessToken != null) {
          await _secureStorage.saveAccessToken(newAccessToken);
          if (kDebugMode) print('Token refreshed successfully');
          return true;
        }
      }
      return false;
    } catch (e) {
      if (kDebugMode) print('Token refresh failed: $e');
      await _secureStorage.clear();
      return false;
    }
  }

  /// Convert Dio errors to custom exceptions
  NetworkException _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return TimeoutException(
          originalException: error,
        );

      case DioExceptionType.badResponse:
        return _handleResponseError(error);

      case DioExceptionType.connectionError:
        return ConnectivityException(
          originalException: error,
        );

      case DioExceptionType.cancel:
        return NetworkException(
          message: 'Request cancelled',
          originalException: error,
        );

      case DioExceptionType.unknown:
        if (error.error is SocketException) {
          return ConnectivityException(
            originalException: error,
          );
        }
        return NetworkException(
          message: error.message ?? 'Unknown error occurred',
          originalException: error,
        );

      case DioExceptionType.badCertificate:
        return NetworkException(
          message: 'Certificate validation failed',
          originalException: error,
        );

      case DioExceptionType.connectionTimeout:
        return TimeoutException(
          originalException: error,
        );
    }
  }

  /// Handle HTTP error responses
  NetworkException _handleResponseError(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;
    final message = data is Map ? data['message'] ?? data['error'] : null;
    final errors = data is Map ? data['errors'] : null;

    switch (statusCode) {
      case 400:
        return ValidationException(
          message: message ?? 'Invalid request',
          errors: errors is Map ? Map<String, dynamic>.from(errors) : null,
          code: data is Map ? data['code'] : null,
          originalException: error,
        );

      case 401:
        return UnauthorizedException(
          message: message ?? 'Unauthorized',
          code: data is Map ? data['code'] : null,
          originalException: error,
        );

      case 403:
        return ForbiddenException(
          message: message ?? 'Forbidden',
          code: data is Map ? data['code'] : null,
          originalException: error,
        );

      case 404:
        return NotFoundException(
          message: message ?? 'Not found',
          code: data is Map ? data['code'] : null,
          originalException: error,
        );

      case 500:
      case 502:
      case 503:
      case 504:
        return ServerException(
          message: message ?? 'Server error',
          code: data is Map ? data['code'] : null,
          originalException: error,
        );

      default:
        return NetworkException(
          message: message ?? 'An error occurred',
          code: '$statusCode',
          originalException: error,
        );
    }
  }

  // HTTP Methods
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return response;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }
}

/// Custom logging interceptor for debug mode
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      print('═══════════════════════════════════════════════════════');
      print('>>> REQUEST: ${options.method.toUpperCase()} ${options.path}');
      print('URL: ${options.uri}');
      print('Headers: ${options.headers}');
      if (options.data != null) print('Body: ${options.data}');
      print('═══════════════════════════════════════════════════════');
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      print('═══════════════════════════════════════════════════════');
      print('<<< RESPONSE: ${response.statusCode} ${response.requestOptions.path}');
      print('Data: ${response.data}');
      print('═══════════════════════════════════════════════════════');
    }
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      print('═══════════════════════════════════════════════════════');
      print('!!! ERROR: ${err.type} ${err.requestOptions.path}');
      print('Status Code: ${err.response?.statusCode}');
      print('Message: ${err.message}');
      print('Response: ${err.response?.data}');
      print('═══════════════════════════════════════════════════════');
    }
    super.onError(err, handler);
  }
}
