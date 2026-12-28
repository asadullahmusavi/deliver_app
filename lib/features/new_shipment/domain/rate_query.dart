import '../../../core/error/app_exception.dart';

/// Snapshot of a single comparison, in server order. Only retain public fields.
/// In particular, a failed refresh must not describe the old cards as new.
class RateQuery {
  const RateQuery._(this.request, this.quotes, this.check, this.error, this.status);

  final Map<String, Object?> request;
  final List<Map<String, Object?>>? quotes;
  final Map<String, int>? check;
  final String? error;
  final int? status;

  factory RateQuery.result(Map<String, Object?> request, List<dynamic> rows,
      Object? metadata) {
    final check = switch (metadata) {
      {
        'matching_rows': int matches,
        'duplicate_groups': int duplicates,
        'other_options': int others,
      } when matches >= 0 && duplicates >= 0 && others >= 0 => {
        'matching_rows': matches,
        'duplicate_groups': duplicates,
        'other_options': others,
      },
      _ => null,
    };
    return RateQuery._(request, [
      for (final row in rows)
        _publicFields(row, const [
          'carrier_id', 'carrier', 'branch_id', 'service', 'price_omr',
          'price', 'pickup_fee_omr', 'eta_hours', 'cod_enabled'
        ])
    ], check, null, null);
  }

  factory RateQuery.failure(Map<String, Object?> request, Exception failure,
      {required bool receivedResponse}) {
    final http = failure is AppException ? failure.statusCode : null;
    return RateQuery._(request, null, null,
        receivedResponse ? 'rate_query_invalid' : 'rate_query_failed', http);
  }

  static Map<String, Object?> carrier(Object? row) => _publicFields(row,
      const ['id', 'name', 'home_delivery', 'branch_pickup']);

  static Map<String, Object?> _publicFields(Object? row, List<String> keys) {
    if (row is! Map<String, dynamic>) return {};
    return {
      for (final key in keys)
        if (row.containsKey(key) &&
            (row[key] == null || row[key] is String ||
             row[key] is bool || row[key] is num))
          key: row[key]
    };
  }
}
