enum FailureType {
  network,
  unauthorized,
  server,
  validation,
  unknown,
}

class Failure {
  const Failure({
    required this.type,
    required this.messageKey,
    this.statusCode,
  });

  final FailureType type;
  final String messageKey;
  final int? statusCode;
}