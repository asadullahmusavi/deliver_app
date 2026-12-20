class AppException implements Exception {
  const AppException({
    required this.message,
    this.statusCode,
    this.code,
  });

  final String message;
  final int? statusCode;
  final String? code;

  @override
  String toString() => 'AppException(code: $code, status: $statusCode, message: $message)';
}