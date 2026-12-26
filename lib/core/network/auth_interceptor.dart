import 'package:dio/dio.dart';
import 'api_endpoints.dart';
import '../error/app_exception.dart';
import '../storage/token_storage.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokenStorage, this.onExpired);

  final void Function()? onExpired;
  int _generation = 0;

  final TokenStorage _tokenStorage;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.path == ApiEndpoints.login ||
        options.path == ApiEndpoints.requestOtp ||
        options.path == ApiEndpoints.verifyOtp ||
        options.path == ApiEndpoints.register) {
      _generation++;
      handler.next(options);
      return;
    }
    options.extra['sessionGeneration'] = _generation;
    final String? token;
    try {
      token = await _tokenStorage.readToken();
    } catch (error) {
      handler.reject(DioException(requestOptions: options, error: error));
      return;
    }
    if (token != null &&
        token.trim().isNotEmpty &&
        token != 'demo_masar_session_token') {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final statusCode = err.response?.statusCode;
    final request = err.requestOptions;
    if (statusCode == 401 &&
        request.path != ApiEndpoints.logout &&
        request.extra['sessionGeneration'] == _generation &&
        request.headers.containsKey('Authorization')) {
      _generation++;
      onExpired?.call();
    }
    final message = _extractMessage(err);
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: AppException(
          message: message,
          statusCode: statusCode,
          code: err.type.name,
        ),
        message: message,
      ),
    );
  }

  String _extractMessage(DioException err) {
    final data = err.response?.data;
    if (data is Map<String, dynamic>) {
      final msg = data['message'] ?? data['error'];
      if (msg != null && msg.toString().trim().isNotEmpty) {
        return msg.toString();
      }
    }
    return err.message ?? 'Network request failed';
  }
}
