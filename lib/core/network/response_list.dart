import '../error/app_exception.dart';

List<dynamic> responseList(Map<String, dynamic> json, String key) {
  final data = json[key] ?? json['items'] ?? json['data'];
  if (data is List<dynamic>) return data;
  if (data is Map<String, dynamic>) return responseList(data, key);
  throw const AppException(message: 'Expected a list');
}

String displayLine(dynamic item, List<String> fields) {
  if (item is String && item.trim().isNotEmpty) return item.trim();
  if (item is Map<String, dynamic>) {
    final parts = fields.map((key) => item[key]).whereType<String>()
        .map((part) => part.trim()).where((part) => part.isNotEmpty);
    if (parts.isNotEmpty) return parts.join(' · ');
  }
  throw const AppException(message: 'Missing display fields');
}
