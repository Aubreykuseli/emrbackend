import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/navigation/app_navigator.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/core/storage/secure_storage.dart';

class ApiClient {
  late final Dio _dio;
  final SecureStorage _secureStorage;

  // Coalesces concurrent token-refresh attempts — see _refreshToken() below
  // for why this matters.
  Future<bool>? _refreshInProgress;

  ApiClient({required SecureStorage secureStorage})
    : _secureStorage = secureStorage {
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

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _onRequest,
        onResponse: _onResponse,
        onError: _onError,
      ),
    );

    if (AppConfig.enableDebugLogging && kDebugMode) {
      _dio.interceptors.add(LoggingInterceptor());
    }
  }

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final skipAuthRefresh = options.extra['skipAuthRefresh'] == true;
      if (!skipAuthRefresh) {
        final token = await _secureStorage.getAccessToken();
        if (kDebugMode) print('[API] Adding token to request: ${token?.substring(0, 20)}...');
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        } else {
          if (kDebugMode) print('[API] No access token found in storage');
        }
      }
    } catch (e) {
      if (kDebugMode) print('Error getting token: $e');
    }
    return handler.next(options);
  }

  void _onResponse(Response response, ResponseInterceptorHandler handler) {
    return handler.next(response);
  }

  Future<void> _onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final exception = _handleError(error);
    final requestOptions = error.requestOptions;
    final hasAttemptedRefresh =
        requestOptions.extra['refresh_attempted'] == true;
    final skipAuthRefresh = requestOptions.extra['skipAuthRefresh'] == true;

    if (kDebugMode) {
      print('[API_ERROR] Status: ${error.response?.statusCode}, Path: ${requestOptions.path}');
      print('[API_ERROR] Has attempted refresh: $hasAttemptedRefresh');
    }

    if (error.response?.statusCode == 401 &&
        !hasAttemptedRefresh &&
        !skipAuthRefresh) {
      if (kDebugMode) print('[API_ERROR] Attempting token refresh...');
      final refreshed = await _refreshToken();
      if (kDebugMode) print('[API_ERROR] Token refresh result: $refreshed');
      
      if (refreshed) {
        if (kDebugMode) print('[API_ERROR] Retrying request after refresh');
        final retryOptions = Options(
          method: requestOptions.method,
          headers: requestOptions.headers,
          extra: {...requestOptions.extra, 'refresh_attempted': true},
        );

        return handler.resolve(
          await _dio.request(
            requestOptions.path,
            data: requestOptions.data,
            queryParameters: requestOptions.queryParameters,
            options: retryOptions,
          ),
        );
      } else {
        if (kDebugMode) print('[API_ERROR] Token refresh failed, rejecting request');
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

  /// FIX — "screens show content then go blank/Unknown after some time":
  /// this app routinely has several requests in flight at once (the
  /// Emergency/Encounters/Vitals/dashboard screens each load on their own,
  /// and the background SyncService is pulling in parallel). When the
  /// access token naturally expires mid-session, several of those
  /// in-flight requests get a 401 back around the same moment, and each
  /// one used to independently call _refreshToken().
  ///
  /// If the backend rotates refresh tokens (issues a new one and
  /// invalidates the old on every use — the correct, secure behavior),
  /// only the FIRST of those concurrent calls actually succeeds; every
  /// other one reads the same now-stale refresh token from storage before
  /// the first call's new one was saved, sends it, gets a 401 from the
  /// refresh endpoint itself, and — per the catch block below — wipes
  /// storage with `_secureStorage.clear()`. That clear happens *after*
  /// the first call already saved a perfectly valid new token pair,
  /// silently logging the user out and clearing every screen's data mid-
  /// session even though the session was fine.
  ///
  /// Coalescing every concurrent caller onto a single in-flight refresh
  /// (instead of letting each one race to the refresh endpoint
  /// separately) fixes this: only one request ever actually hits
  /// Endpoints.refresh at a time, and everyone else just awaits its
  /// result.
  Future<bool> _refreshToken() {
    return _refreshInProgress ??= _doRefreshToken().whenComplete(() {
      _refreshInProgress = null;
    });
  }

  Future<bool> _doRefreshToken() async {
    try {
      final refreshToken = await _secureStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        if (kDebugMode) print('No refresh token available');
        return false;
      }

      if (kDebugMode) print('Attempting to refresh access token...');

      final response = await _dio.post(
        Endpoints.refresh,
        data: {'refreshToken': refreshToken},
        options: Options(
          headers: {'Authorization': null},
          extra: {'skipAuthRefresh': true},
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data is Map
            ? response.data as Map
            : <dynamic, dynamic>{};
        
        // Extract tokens from nested response: { success, message, data: { accessToken, refreshToken } }
        final payload = data['data'] is Map ? data['data'] as Map : data;
        final newAccessToken =
            payload['accessToken'] ?? payload['access_token'];
        final newRefreshToken =
            payload['refreshToken'] ?? payload['refresh_token'];

        if (newAccessToken != null && newAccessToken.isNotEmpty) {
          await _secureStorage.saveAccessToken(newAccessToken);
          if (newRefreshToken != null && newRefreshToken.isNotEmpty) {
            await _secureStorage.saveRefreshToken(newRefreshToken);
          }
          if (kDebugMode) print('Access token refreshed successfully');
          return true;
        } else {
          if (kDebugMode) {
            print('No access token in refresh response: $data');
          }
          return false;
        }
      } else {
        if (kDebugMode) {
          print('Refresh endpoint returned ${response.statusCode}: ${response.data}');
        }
        return false;
      }
    } on DioException catch (e) {
      if (kDebugMode) {
        print('Token refresh failed: ${e.type} - ${e.message}');
        if (e.response != null) {
          print('Response: ${e.response?.statusCode} - ${e.response?.data}');
        }
      }
      // Only clear storage if it's a 401 from the refresh endpoint itself
      if (e.response?.statusCode == 401) {
        if (kDebugMode) print('Refresh token expired, clearing auth');
        await _secureStorage.clear();
        // FIX — "screens show content then go blank after some time": the
        // session genuinely ended here (refresh token rejected), but
        // nothing was ever redirecting the user back to Login when that
        // happened — every open screen just sat there with every further
        // API call silently 401'ing, which looks exactly like "the data
        // vanished" rather than "you were logged out". Force the redirect
        // here, once, at the one place that actually knows the session is
        // dead.
        _redirectToLogin();
      }
      return false;
    } catch (e) {
      if (kDebugMode) print('Unexpected error during token refresh: $e');
      return false;
    }
  }

  /// See the FIX comment above — forces navigation back to Login and lets
  /// the person know why, instead of leaving them on a screen that will
  /// never load data again until they figure out they need to log back in
  /// manually.
  void _redirectToLogin() {
    final navState = appNavigatorKey.currentState;
    if (navState == null) return;
    // '/login' mirrors AppRoutes.login — kept as a literal here rather than
    // importing routes.dart, which would create an import cycle
    // (routes.dart -> screens -> providers -> this file).
    navState.pushNamedAndRemoveUntil('/login', (route) => false);
    final ctx = navState.context;
    ScaffoldMessenger.maybeOf(ctx)?.showSnackBar(
      const SnackBar(
        content: Text('Your session has expired. Please log in again.'),
      ),
    );
  }

  NetworkException _handleError(DioException error) {
    switch (error.type) {
      // Fix: connectTimeout was removed in Dio 5.x; use connectionTimeout instead
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return TimeoutException(originalException: error);

      case DioExceptionType.badResponse:
        return _handleResponseError(error);

      case DioExceptionType.connectionError:
        return ConnectivityException(originalException: error);

      case DioExceptionType.cancel:
        return NetworkException(
          message: 'Request cancelled',
          originalException: error,
        );

      case DioExceptionType.unknown:
        // Fix: SocketException not available on web; check message string instead
        final errMsg = error.message ?? '';
        if (errMsg.contains('SocketException') ||
            errMsg.contains('connection')) {
          return ConnectivityException(originalException: error);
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
    }
  }

  /// Normalizes the two validation-error shapes this backend can return
  /// into one consistent `Map<String, dynamic>` (field name → message):
  ///   • Zod's `validate(schema)` middleware: `[{field, message}, ...]`
  ///   • Controller-level ValidationError: already `{field: message, ...}`
  /// Returns null if there's nothing usable, rather than throwing on an
  /// unexpected shape.
  Map<String, dynamic>? _normalizeValidationErrors(dynamic raw) {
    if (raw == null) return null;
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    if (raw is List) {
      final map = <String, dynamic>{};
      for (final entry in raw) {
        if (entry is Map) {
          final field = entry['field']?.toString() ?? 'field';
          final message = entry['message']?.toString() ?? entry.toString();
          map[field] = message;
        }
      }
      return map.isEmpty ? null : map;
    }
    return null;
  }

  NetworkException _handleResponseError(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;

    // FIX: the backend's real error shape (see middleware/errorHandler.js
    // formatErrorResponse) is:
    //   { success: false, error: { code, message, statusCode, details? } }
    // Previously this read `data['message'] ?? data['error']` — since
    // there is no top-level `message`, it always fell through to
    // `data['error']`, which is a Map, not a string. Every NetworkException
    // in the app ended up with `message` set to a stringified
    // {code, message, statusCode, timestamp} object instead of the actual
    // sentence the backend wrote, e.g. "Cannot cancel an appointment with
    // status 'completed'...". This unwraps the nested shape first, with
    // fallbacks for any endpoint that might return a flatter format.
    final errorField = data is Map ? data['error'] : null;
    final message = errorField is Map
        ? errorField['message']?.toString()
        : (data is Map ? data['message']?.toString() : null);
    final errorCode = errorField is Map
        ? errorField['code']?.toString()
        : (data is Map ? data['code']?.toString() : null);
    // Field-level validation details, when present. Two shapes exist in
    // this backend: the validate(schema) Zod middleware returns
    // `details: [{field, message}, ...]` (a List), while controller-level
    // ValidationError can pass a `details` Map directly. Normalize both
    // into a single Map<String, dynamic> so ValidationException.errors
    // always has one consistent shape regardless of which layer threw.
    final rawErrors = errorField is Map
        ? errorField['details'] ?? errorField['errors']
        : (data is Map ? data['errors'] : null);
    final errors = _normalizeValidationErrors(rawErrors);

    switch (statusCode) {
      case 400:
        return ValidationException(
          message: message ?? 'Invalid request',
          errors: errors,
          code: errorCode,
          originalException: error,
        );
      case 401:
        return UnauthorizedException(
          message: message ?? 'Unauthorized',
          code: errorCode,
          originalException: error,
        );
      case 403:
        return ForbiddenException(
          message: message ?? 'Forbidden',
          code: errorCode,
          originalException: error,
        );
      case 404:
        return NotFoundException(
          message: message ?? 'Not found',
          code: errorCode,
          originalException: error,
        );
      case 409:
        // See ConflictException doc comment — carries the `details` block
        // (serverVersion/yourVersion/serverState) straight through for the
        // sync engine, without changing the shape validation errors use.
        final detailsMap = errorField is Map && errorField['details'] is Map
            ? Map<String, dynamic>.from(errorField['details'] as Map)
            : (data is Map && data['details'] is Map
                ? Map<String, dynamic>.from(data['details'] as Map)
                : null);
        return ConflictException(
          message: message ?? 'This record was changed by someone else.',
          details: detailsMap,
          code: errorCode,
          originalException: error,
        );
      case 500:
      case 502:
      case 503:
      case 504:
        return ServerException(
          message: message ?? 'Server error',
          code: errorCode,
          originalException: error,
        );
      default:
        return NetworkException(
          message: message ?? 'An error occurred',
          code: errorCode ?? '$statusCode',
          originalException: error,
        );
    }
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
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
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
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
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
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
      return await _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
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
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }
}

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      print('>>> ${options.method.toUpperCase()} ${options.uri}');
      if (options.data != null) print('Body: ${options.data}');
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      print('<<< ${response.statusCode} ${response.requestOptions.path}');
    }
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      print('!!! ERROR ${err.type}: ${err.message}');
    }
    super.onError(err, handler);
  }
}
