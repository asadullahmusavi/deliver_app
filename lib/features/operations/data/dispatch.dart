import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

class DispatchItem {
  DispatchItem._(Map<String, dynamic> row)
      : tracking = row['tracking_number'] as String,
        city = row['city'] as String,
        area = row['area'] as String,
        service = row['service'] as String? ?? '',
        options = (row['options'] as List?)?.cast<Map<String, dynamic>>(),
        branchId = row['branch_id'] as int? {
    if (tracking.trim().isEmpty || !row.containsKey('branch_id')) {
      throw const FormatException('Incomplete shipment');
    }
  }

  final String tracking, city, area, service;
  final int? branchId;
  final List<Map<String, dynamic>>? options;

  Map<int, String> eligibleDrivers(Map<int, String> drivers) {
    final choices = options;
    if (choices == null) return drivers;
    return {
      for (final option in choices)
        if (drivers.containsKey(option['id']))
          option['id'] as int: drivers[option['id']]!,
    };
  }

  Map<String, dynamic>? quoteFor(int? id) =>
      options?.where((option) => option['id'] == id).singleOrNull;

  Future<void> assign(ApiClient client,
      {required int driver, required int branch}) async {
    if (branchId != null && branchId != branch) {
      throw const FormatException('The requested pickup branch is fixed');
    }
    final result = await client.postJson(ApiEndpoints.assignDriver(tracking),
        data: {
          'driver_id': driver,
          'branch_id': branch,
          if (quoteFor(driver) case final quote?) 'expected_rate': quote['rate'],
        });
    if (result['status'] != 'assigned_to_driver' ||
        result['tracking_number'] != tracking) {
      throw const FormatException('Assignment not confirmed');
    }
  }
}

class DispatchPage {
  DispatchPage._(Map<String, dynamic> data)
      : items = (data['items'] as List)
            .map((row) => DispatchItem._(row as Map<String, dynamic>))
            .toList(),
        drivers = _options(data['drivers'] as List),
        branches = _options(data['branches'] as List),
        more = data['has_more'] as bool;

  final List<DispatchItem> items;
  final Map<int, String> drivers, branches;
  final bool more;

  // Disambiguate people and branches that share a display name.
  static Map<int, String> _options(List<dynamic> rows) {
    final names = <int, String>{};
    final seen = <String>{};
    final repeated = <String>{};
    for (final row in rows.cast<Map<String, dynamic>>()) {
      final name = (row['name'] as String).trim();
      if (name.isEmpty) continue;
      if (!seen.add(name)) repeated.add(name);
      names[row['id'] as int] = name;
    }
    names.updateAll(
        (id, name) => repeated.contains(name) ? '#$id · $name' : name);
    return names;
  }

  static Future<DispatchPage> load(ApiClient client, int page) async =>
      DispatchPage._(await client.getJson(ApiEndpoints.dispatchQueue,
          queryParameters: {'page': page}));
}
