import 'package:dio/dio.dart';
import '../config/env.dart';
import '../error/app_exception.dart';
import '../storage/token_storage.dart';
import 'auth_interceptor.dart';

class ApiClient {
  ApiClient({
    required TokenStorage tokenStorage,
    Dio? dio,
    void Function()? onExpired,
  })
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppEnv.apiBaseUrl,
                connectTimeout: AppEnv.connectTimeout,
                receiveTimeout: AppEnv.receiveTimeout,
                headers: const <String, String>{
                  'Accept': 'application/json',
                  'Content-Type': 'application/json',
                },
              ),
            ) {
    _dio.interceptors.add(AuthInterceptor(tokenStorage, onExpired));
  }

  final Dio _dio;

  void close() => _dio.close(force: true);

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final Response<dynamic> response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );
      return _asMap(response.data);
    } on DioException catch (e) {
      throw _mapException(e);
    }
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Object? data,
  }) async {
    try {
      final Response<dynamic> response = await _dio.post<dynamic>(
        path,
        data: data,
        // OCR may take longer than an ordinary JSON request.
        options: data is FormData
            ? Options(
                contentType: Headers.multipartFormDataContentType,
                receiveTimeout: const Duration(seconds: 110),
                followRedirects: false,
              )
            : null,
      );
      return _asMap(response.data);
    } on DioException catch (e) {
      throw _mapException(e);
    }
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    return <String, dynamic>{'data': data};
  }

  AppException _mapException(DioException e) {
    final error = e.error;
    if (error is AppException) {
      return error;
    }
    return AppException(
      message: e.message ?? 'Unexpected network error',
      statusCode: e.response?.statusCode,
      code: e.type.name,
    );
  }
}
